extends Node
## Prueba headless del mobiliario (T2, S2). Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_furniture.tscn
## Comprueba: populate devuelve piezas, cada sala de la ruta recibe al menos 3, ninguna pieza
## solapa una pared (capa 1) y todas las piezas van en la capa de colisión 2 sin máscara.
## T1 (S1, L3): en la partida real, el mobiliario y los props tienen tamaño real (AABB mundial de cada nodo), el
## ajedrez descansa sobre una mesa a más de 0.6 m del piso y el tablero no se duplica.

const MAP_SCENE := "res://scenes/mapa/poli_bloco_c.tscn"
const FURNITURE_SCRIPT := "res://scripts/world/furniture.gd"
const SPAWN_ROOM := Vector3(15.5, 11.0, 6.37)
const ROOMS := [
	["estudio", Vector3(15.5, 7.6, 6.37)],
	["laboratorio", Vector3(4.3, 4.24, 17.2)],
	["aula", Vector3(0.0, 0.0, 0.0)],
	["deposito", Vector3(-6.5, 0.0, -6.3)],
]
const STAIR_RAMPS := preload("res://scripts/world/stair_ramps.gd")
const WALL_LAYER_MASK := 1
const FURNITURE_LAYER_MASK := 2 ## capa de los muebles (furniture.gd, FURNITURE_LAYER)
const MAIN_SCENE := "res://scenes/main.tscn"
const WALK_STEP_M := 0.5 ## separación entre muestras de cada camino (A3)
## Salas de la ruta en el orden de main.gd ROUTE_ROOM_KINDS (el índice es la metadata "sala" de cada mueble).
const ROUTE_ROOM_NAMES := ["estudio", "Lab. Física C4", "CAEC", "Lab. Sistemas", "planta baja", "depósito"]
## T1: rangos de tamaño real (m) por tipo de mueble: altura de la AABB y lado horizontal mayor.
const REAL_SIZE_RULES := {
	"Mueble_desk": {"height": [0.70, 0.80], "long": [1.2, 1.6]},
	"Mueble_chair": {"height": [0.80, 1.00], "long": [0.35, 0.50]},
	"Mueble_table": {"height": [0.70, 0.80], "long": [1.5, 2.1]},
	"Mueble_bookcase": {"height": [1.7, 2.0], "long": [0.7, 1.0]},
}

## S3 (F1, F2): piezas de pared; su cara trasera debe quedar a 0.1 m o menos de un muro (medido desde la cara, no el centro).
const WALL_PIECES := ["bookcase", "shelf", "rack", "archivador"]
const WALL_BACK_MAX_M := 0.1
const STAIR_CLEAR_M := 3.0 ## S3: ningún mueble a menos de 3 m de una escalera
const SEATS_AULA_MIN := 20 ## S3 (F7, GDD 8.1): aula llena de pupitres (aforo 40 como máximo, 20 como mínimo)
const RACKS_DC_MIN := 4 ## S3 (F4, GDD 8.1): data center con racks en filas
const SUPPORT_MAX_M := 1.6 ## un escondite (B2 / GDD 6.6) tiene detrás una pieza con colisión a esta distancia
var _failures := 0
var _walk_main: Node3D = null ## partida de A3, se libera antes de comparar semillas (T6 R1)


func _ready() -> void:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	add_child(map)
	await get_tree().process_frame
	for i in 3:
		await get_tree().physics_frame
	var nav_map: RID = _world3d().navigation_map
	for i in 180:
		var probe := NavigationServer3D.map_get_closest_point(nav_map, SPAWN_ROOM)
		if NavigationServer3D.map_get_regions(nav_map).size() > 0 and probe != Vector3.ZERO \
				and probe.distance_to(SPAWN_ROOM) > 0.01:
			break
		await get_tree().physics_frame
	# Dos cuadros de física más para que las formas del mapa estén registradas.
	await get_tree().physics_frame
	await get_tree().physics_frame

	var script_res := load(FURNITURE_SCRIPT) as GDScript
	if script_res == null:
		_check(false, "existe %s" % FURNITURE_SCRIPT)
		_finish()
		return
	_check(true, "existe %s" % FURNITURE_SCRIPT)

	var holder := Node3D.new()
	holder.name = "Holder"
	add_child(holder)
	var total: int = script_res.call("populate", holder, ROOMS, Callable(self, "_walkable"))
	_check(total > 0, "populate devuelve piezas colocadas (%d)" % total)

	var bodies: Array[StaticBody3D] = []
	for child in holder.get_children():
		if child is StaticBody3D:
			bodies.append(child)
	_check(bodies.size() == total, "el número devuelto (%d) coincide con los cuerpos creados (%d)" % [total, bodies.size()])

	for room_index in ROOMS.size():
		var count := 0
		for body in bodies:
			if int(body.get_meta("sala", -1)) == room_index:
				count += 1
		_check(count >= 3, "sala %d (%s) recibe al menos 3 piezas (%d)" % [room_index, ROOMS[room_index][0], count])

	var wall_hits := 0
	var space: PhysicsDirectSpaceState3D = _world3d().direct_space_state
	for body in bodies:
		if _overlaps_wall(space, body):
			wall_hits += 1
	_check(wall_hits == 0, "ninguna pieza solapa una pared (%d con solape)" % wall_hits)

	var layer_bad := 0
	for body in bodies:
		if body.collision_layer != 2 or body.collision_mask != 0:
			layer_bad += 1
	_check(layer_bad == 0, "todas las piezas tienen collision_layer 2 y mask 0 (%d incorrectas)" % layer_bad)

	# A3 mide solo el mobiliario de main.gd: se libera el mapa y el mobiliario de esta prueba para que no compartan mundo.
	holder.queue_free()
	map.queue_free()
	for i in 5:
		await get_tree().physics_frame
	await _check_walk_paths()
	await _check_seed_independence()
	_finish()


## T6 R1 (determinismo): el mobiliario y los escondites no dependen de la semilla de la llave final. Con semillas 1 y 7 (sitios
## distintos: laboratorio y sótano) deben salir las mismas piezas por sala y el mismo número de escondites por zona.
func _check_seed_independence() -> void:
	if _walk_main != null:
		_walk_main.queue_free()
		_walk_main = null
	for i in 3:
		await get_tree().process_frame
	var a: Dictionary = await _layout_for_seed(1)
	var b: Dictionary = await _layout_for_seed(7)
	print("     semilla 1: %s" % str(a))
	print("     semilla 7: %s" % str(b))
	_check(not a.is_empty() and a == b, "con semillas 1 y 7 el mobiliario y los escondites son iguales (piezas y escondites por sala)")


## Monta la partida real con una semilla de llave final, cuenta piezas por sala y escondites por zona, y la libera.
func _layout_for_seed(seed_value: int) -> Dictionary:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	Game.set("final_key_seed", seed_value)
	var main: Node3D = (load(MAIN_SCENE) as PackedScene).instantiate()
	add_child(main)
	var ok := false
	for i in 1200:
		if main.hud != null and main._missions.size() == 6:
			ok = true
			break
		await get_tree().physics_frame
	for i in 30:
		await get_tree().physics_frame
	var out := {}
	if ok:
		for f in main.find_children("Mueble_*", "StaticBody3D", true, false):
			var k := "pieza_sala_%s" % str(f.get_meta("sala", -1))
			out[k] = int(out.get(k, 0)) + 1
		for s in get_tree().get_nodes_in_group("hide_spots"):
			if main.is_ancestor_of(s):
				var z := "escondites_%s" % str(s.get("zone_id"))
				out[z] = int(out.get(z, 0)) + 1
	main.queue_free()
	for i in 5:
		await get_tree().physics_frame
	return out


## Resuelve el punto caminable más cercano igual que main.gd `_walkable`.
func _walkable(point: Vector3) -> Vector3:
	var nav_map: RID = _world3d().navigation_map
	var on_nav: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, point)
	if on_nav == Vector3.ZERO and point.length() > 1.0:
		return _snap_to_floor(point)
	return _snap_to_floor(on_nav)


func _snap_to_floor(point: Vector3) -> Vector3:
	var space: PhysicsDirectSpaceState3D = _world3d().direct_space_state
	var from := Vector3(point.x, point.y + 3.0, point.z)
	var to := Vector3(point.x, point.y - 3.0, point.z)
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
	if hit.is_empty():
		return point
	return hit["position"] + Vector3(0, 1.0, 0)


## Consulta de forma: la huella de la pieza a media altura, contra la capa de paredes.
func _overlaps_wall(space: PhysicsDirectSpaceState3D, body: StaticBody3D) -> bool:
	var shape_node: CollisionShape3D = null
	for child in body.get_children():
		if child is CollisionShape3D:
			shape_node = child
	if shape_node == null or not (shape_node.shape is BoxShape3D):
		return false
	var size: Vector3 = (shape_node.shape as BoxShape3D).size
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, 0.3, size.z)
	var center := body.global_position + shape_node.position
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	# La caja va girada igual que la pieza (furniture.gd gira las piezas de pared hacia la sala).
	query.transform = Transform3D(Basis(Vector3.UP, body.rotation.y), Vector3(center.x, body.global_position.y + 0.5, center.z))
	query.collision_mask = WALL_LAYER_MASK
	query.exclude = [body.get_rid()]
	return not space.intersect_shape(query, 1).is_empty()


func _world3d() -> World3D:
	return get_viewport().world_3d


func _check(ok: bool, text: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		_failures += 1


## A3 (S2, GDD 6.11): el mobiliario real de main.gd no cierra ningún camino de A2. Se recorre cada camino
## desde el spawn hasta cada pieza, cada zona segura y la salida, cada 0.5 m, con una cápsula de radio 0.35 m
## y altura 1.8 m contra la capa 2.
func _check_walk_paths() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	var main: Node3D = (load(MAIN_SCENE) as PackedScene).instantiate()
	add_child(main)
	_walk_main = main
	var ready_ok := false
	for i in 1200:
		if main.hud != null and main._missions.size() == 6:
			ready_ok = true
			break
		await get_tree().physics_frame
	_check(ready_ok, "main.gd arranca la partida con el mobiliario real")
	if not ready_ok:
		return
	for i in 30:
		await get_tree().physics_frame

	var furniture: Array[Node] = main.find_children("Mueble_*", "StaticBody3D", true, false)
	var per_room := {}
	for f in furniture:
		var room := str(f.get_meta("sala", -1))
		per_room[room] = int(per_room.get(room, 0)) + 1
	print("     mobiliario de main.gd por sala: %s" % str(per_room))
	_check(furniture.size() > 0, "main.gd coloca mobiliario real para medir (%d piezas)" % furniture.size())

	# D2: cada sala de la ruta tiene mobiliario propio tras empezar la partida (índices de main.gd ROUTE_ROOM_KINDS).
	for room_index in ROUTE_ROOM_NAMES.size():
		var in_room := int(per_room.get(str(room_index), 0))
		_check(in_room >= 4, "sala %d (%s) tiene al menos 4 muebles en la partida real (%d)" % [room_index, ROUTE_ROOM_NAMES[room_index], in_room])
	_check_whiteboard_rows(main, furniture)
	_check_real_sizes(furniture)
	_check_props(main)
	_check_wall_pieces(furniture)
	_check_no_overlaps(furniture)
	_check_signatures(main, furniture)
	_check_entrances(main)
	_check_hide_spots()
	_check_stairs(furniture)

	var nav_map: RID = main.get_world_3d().navigation_map
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var student: Student = main.student
	# Los muebles (capa 2) tienen que frenar al estudiante: si no, los atraviesa.
	_check(student.collision_mask & 2 != 0, "el estudiante choca con los muebles (máscara %d incluye la capa 2)" % student.collision_mask)
	var start: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, student.global_position)
	var destinations: Array[Vector3] = []
	for m: Mission in main._missions:
		for part: Interactable in m.parts:
			destinations.append(part.global_position)
	for zone: SafeZone in main.find_children("*", "SafeZone", true, false):
		destinations.append(zone.global_position)
	var exit_point: Interactable = main._anchor("p1_hall_salida")
	destinations.append(exit_point.global_position)

	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = FURNITURE_LAYER_MASK
	var samples := 0
	var overlaps := 0
	var unreachable := 0
	for raw in destinations:
		var dest: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, raw)
		var path: PackedVector3Array = NavigationServer3D.map_get_path(nav_map, start, dest, true)
		if path.is_empty() or path[path.size() - 1].distance_to(dest) > 0.5:
			unreachable += 1
			continue
		for p in _sample_path(path, WALK_STEP_M):
			samples += 1
			# La cápsula del jugador tiene su centro a 0.9 m sobre el piso del camino.
			query.transform = Transform3D(Basis(), p + Vector3(0, 0.9, 0))
			var hits := space.intersect_shape(query, 1)
			if not hits.is_empty():
				overlaps += 1
				print("FAIL - la cápsula en %s choca con %s" % [str(p), str(hits[0]["collider"].name)])
	_check(unreachable == 0, "los destinos de A2 son alcanzables antes de medir el mobiliario (%d sin camino)" % unreachable)
	_check(overlaps == 0, "ningún punto de los caminos se solapa con un mueble (%d muestras, %d solapes)" % [samples, overlaps])


## D2: la sala de estudio (0) y el aula de planta baja (4) tienen una pizarra en pared. Las filas van paralelas a
## la pizarra: cada silla mira hacia ella (su +Z local es la normal de la pizarra al revés) y cada pupitre da la
## espalda (su +Z local apunta al lado del alumno, lejos de la pizarra).
func _check_whiteboard_rows(main: Node3D, furniture: Array[Node]) -> void:
	var boards: Array[Node] = main.find_children("Pizarra_*", "Node3D", true, false)
	for room_index in [0, 4]:
		var board: Node3D = null
		for b in boards:
			if int(b.get_meta("sala", -1)) == room_index:
				board = b
		_check(board != null, "sala %d (%s) tiene una pizarra" % [room_index, ROUTE_ROOM_NAMES[room_index]])
		if board == null:
			continue
		# La pizarra mira hacia la sala con su +Z: hacia ella (desde la sala) va el -Z.
		var toward := -board.global_transform.basis.z
		toward.y = 0.0
		toward = toward.normalized()
		var chairs := 0
		var chairs_ok := 0
		var desks := 0
		var desks_ok := 0
		for f in furniture:
			if int(f.get_meta("sala", -1)) != room_index:
				continue
			var forward: Vector3 = (f as Node3D).global_transform.basis.z
			forward.y = 0.0
			forward = forward.normalized()
			if str(f.name).begins_with("Mueble_chair"):
				chairs += 1
				if forward.dot(toward) > 0.9:
					chairs_ok += 1
			elif str(f.name).begins_with("Mueble_desk"):
				desks += 1
				if forward.dot(-toward) > 0.9:
					desks_ok += 1
		_check(chairs > 0 and chairs_ok == chairs, "sala %d: todas las sillas miran a la pizarra (%d de %d)" % [room_index, chairs_ok, chairs])
		_check(desks > 0 and desks_ok == desks, "sala %d: los pupitres dan la espalda a la pizarra (%d de %d)" % [room_index, desks_ok, desks])


## T1: el mobiliario de la partida real tiene tamaño real. Se mide la AABB mundial de cada pieza (sus mallas).
func _check_real_sizes(furniture: Array[Node]) -> void:
	for prefix in REAL_SIZE_RULES:
		var rule: Dictionary = REAL_SIZE_RULES[prefix]
		var total := 0
		var bad := 0
		var h_min := INF
		var h_max := 0.0
		var l_min := INF
		var l_max := 0.0
		for f in furniture:
			if not str(f.name).begins_with(prefix):
				continue
			total += 1
			var box := _world_aabb(f as Node3D)
			var h := box.size.y
			var l := maxf(box.size.x, box.size.z)
			h_min = minf(h_min, h)
			h_max = maxf(h_max, h)
			l_min = minf(l_min, l)
			l_max = maxf(l_max, l)
			var h_ok: bool = h >= rule["height"][0] and h <= rule["height"][1]
			var l_ok: bool = l >= rule["long"][0] and l <= rule["long"][1]
			if not (h_ok and l_ok):
				bad += 1
		if total == 0:
			_check(false, "la partida real coloca piezas %s" % prefix)
			continue
		print("     %s (n=%d): alto %.2f-%.2f m, largo %.2f-%.2f m" % [prefix, total, h_min, h_max, l_min, l_max])
		_check(bad == 0, "%s miden alto %s m y largo %s m (%d de %d fuera de rango)" % [prefix, str(rule["height"]), str(rule["long"]), bad, total])


## T1 (S1, L3): props de C4 a tamaño real; el ajedrez sobre una mesa; un solo tablero. S2: sin ping-pong.
func _check_props(main: Node3D) -> void:
	var boards := 0
	for mi in main.find_children("*", "MeshInstance3D", true, false):
		if mi.name == "Board" or mi.name == "chess_board":
			boards += 1
	_check(boards == 1, "hay un solo tablero de ajedrez en la escena (%d)" % boards)
	var table := main.find_child("Prop_mesa_ajedrez", true, false) as StaticBody3D
	var chess := main.find_child("Prop_ajedrez", true, false) as Node3D
	_check(table != null and chess != null, "existen la mesa y el ajedrez del sótano (Prop_mesa_ajedrez, Prop_ajedrez)")
	if table != null and chess != null:
		var t := _world_aabb(table)
		var c := _world_aabb(chess)
		var on_top := absf(c.position.y - (t.position.y + t.size.y)) < 0.02
		_check(on_top and c.position.y - t.position.y > 0.6, "el ajedrez descansa sobre la mesa, %.2f m sobre el piso (más de 0.6)" % (c.position.y - t.position.y))
		# El piso bajo la mesa del sótano (T3a: antes en C4): rayo solo contra el mapa (capa 1), sin muebles ni el navmesh.
		var under: Vector3 = table.global_position
		var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
		var floor_hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(under + Vector3(0, 3, 0), under - Vector3(0, 3, 0), WALL_LAYER_MASK))
		var floor_y: float = (floor_hit["position"] as Vector3).y if not floor_hit.is_empty() else -INF
		_check(absf(t.position.y - floor_y) < 0.1, "la mesa del sótano apoya en el piso bajo ella (%.2f frente a %.2f)" % [t.position.y, floor_y])
		_check(not _overlaps_wall(space, table), "la mesa del sótano no solapa una pared")
		print("     mesa del sótano: %.2f x %.2f x %.2f m" % [t.size.x, t.size.y, t.size.z])
	# S2 (usuario): "nada de ping pong ni ajedrez". La mesa de ping-pong sale de los props de main.gd.
	var pong := main.find_child("Prop_pingpong", true, false) as Node3D
	_check(pong == null, "no hay mesa de ping-pong en la escena (S2; Prop_pingpong ausente)")


## AABB mundial de un nodo: une las AABB de sus mallas, ya transformadas.
func _world_aabb(node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var part: AABB = m.global_transform * m.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


func _sample_path(path: PackedVector3Array, step: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in range(path.size() - 1):
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var n: int = maxi(1, ceili(a.distance_to(b) / step))
		for k in n:
			out.append(a.lerp(b, float(k) / float(n)))
	if not path.is_empty():
		out.append(path[path.size() - 1])
	return out


## S3 (F1, F2, GDD 10): las piezas de pared (estanterías, archivadores, racks) apoyan la cara trasera en un muro.
func _check_wall_pieces(furniture: Array[Node]) -> void:
	var space := _world3d().direct_space_state
	var total := 0
	var flush := 0
	var worst := 0.0
	for f in furniture:
		if _kind_of(f) not in WALL_PIECES:
			continue
		total += 1
		var body := f as StaticBody3D
		var depth := _body_half_depth(body)
		var facing := body.global_transform.basis.z
		var from := body.global_position - facing * depth + facing * 0.01
		from.y = body.global_position.y + 0.5
		var query := PhysicsRayQueryParameters3D.create(from, from - facing * 0.5, WALL_LAYER_MASK, [body.get_rid()])
		var hit := space.intersect_ray(query)
		var dist := 9.9 if hit.is_empty() else from.distance_to(hit["position"])
		worst = maxf(worst, dist)
		if dist <= WALL_BACK_MAX_M:
			flush += 1
	_check(total > 0 and flush == total, "las piezas de pared tienen la cara trasera a %.1f m o menos de un muro (%d de %d; peor %.2f m)" % [WALL_BACK_MAX_M, flush, total, worst])


## Medio fondo (z) de la caja de colisión de un cuerpo de mobiliario.
func _body_half_depth(body: StaticBody3D) -> float:
	for child in body.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
			return ((child as CollisionShape3D).shape as BoxShape3D).size.z * 0.5
	return 0.0


## S3 (F3): ningún mueble solapa a otro: AABB mundial de cada pieza, solape > 2 cm en los tres ejes.
func _check_no_overlaps(furniture: Array[Node]) -> void:
	var boxes: Array[AABB] = []
	for f in furniture:
		boxes.append(_world_aabb(f as Node3D))
	var pairs := 0
	var example := ""
	for i in boxes.size():
		for j in range(i + 1, boxes.size()):
			var inter := boxes[i].intersection(boxes[j])
			if inter.size.x > 0.02 and inter.size.y > 0.02 and inter.size.z > 0.02:
				pairs += 1
				if example == "":
					example = "%s / %s" % [furniture[i].name, furniture[j].name]
	_check(pairs == 0, "ningún mueble solapa a otro (%d pares%s)" % [pairs, "" if example == "" else ", p. ej. " + example])


## S3 (F4, F5, F6, F7, F14, GDD 8.1 y 10): cada sala de la ruta tiene su mobiliario propio.
## Índices de sala = orden de ROUTE_ROOM_NAMES: 0 estudio, 1 lab C4, 2 CAEC (secretaría), 3 data center, 4 aula, 5 depósito.
func _check_signatures(main: Node3D, furniture: Array[Node]) -> void:
	var by_room := {}
	for f in furniture:
		var room := int(f.get_meta("sala", -1))
		var kind := _kind_of(f)
		if not by_room.has(room):
			by_room[room] = {}
		by_room[room][kind] = int(by_room[room].get(kind, 0)) + 1
	var aula: Dictionary = by_room.get(4, {})
	var seats := int(aula.get("chair", 0))
	_check(seats >= SEATS_AULA_MIN and seats <= 40, "aula 01 tiene entre %d y 40 pupitres con silla (%d)" % [SEATS_AULA_MIN, seats])
	var dc: Dictionary = by_room.get(3, {})
	_check(int(dc.get("rack", 0)) >= RACKS_DC_MIN, "data center tiene al menos %d racks (%d)" % [RACKS_DC_MIN, int(dc.get("rack", 0))])
	var sec: Dictionary = by_room.get(2, {})
	_check(int(sec.get("desk", 0)) >= 1 and int(sec.get("screen", 0)) >= 1 and int(sec.get("chair", 0)) >= 1,
		"secretaría tiene escritorio con computadora y silla (escritorios %d, pantallas %d, sillas %d)" % [int(sec.get("desk", 0)), int(sec.get("screen", 0)), int(sec.get("chair", 0))])
	_check(int(sec.get("archivador", 0)) >= 2, "secretaría tiene al menos 2 archivadores contra la pared (%d)" % int(sec.get("archivador", 0)))
	var plates := 0
	for label in main.find_children("Placa", "Label3D", true, false):
		if str((label as Label3D).text).begins_with("Ing. ") and _room_of(label) == 2:
			plates += 1
	_check(plates >= 3, "secretaría tiene cubículos de docentes con placa de nombre (%d placas)" % plates)
	var lab: Dictionary = by_room.get(1, {})
	_check(int(lab.get("table", 0)) >= 4 and int(lab.get("screen", 0)) >= 4, "laboratorio C4 tiene 4 o más mesas con computadora (mesas %d, pantallas %d)" % [int(lab.get("table", 0)), int(lab.get("screen", 0))])
	var study: Dictionary = by_room.get(0, {})
	_check(int(study.get("screen", 0)) >= 4 and int(study.get("bookcase", 0)) >= 2, "sala de investigación tiene 4 o más computadoras y 2 o más estanterías (pantallas %d, estanterías %d)" % [int(study.get("screen", 0)), int(study.get("bookcase", 0))])
	var store: Dictionary = by_room.get(5, {})
	_check(int(store.get("shelf", 0)) + int(store.get("bookcase", 0)) >= 2 and int(store.get("box", 0)) + int(store.get("box_open", 0)) >= 2, "sótano tiene estanterías y cajas (estanterías %d, cajas %d)" % [int(store.get("shelf", 0)) + int(store.get("bookcase", 0)), int(store.get("box", 0)) + int(store.get("box_open", 0))])


## Tipo de una pieza: su metadata "pieza" o, si no la tiene, el nombre "Mueble_<tipo>_<n>" sin el número final.
func _kind_of(node: Node) -> String:
	if node.has_meta("pieza"):
		return str(node.get_meta("pieza"))
	var base := str(node.name).trim_prefix("Mueble_")
	var cut := base.rfind("_")
	if cut > 0 and base.substr(cut + 1).is_valid_int():
		return base.substr(0, cut)
	return base


## Sala (índice de sala del mobiliario) de un nodo: la del antepasado que tiene metadata "sala"; -1 si no hay.
func _room_of(node: Node) -> int:
	var n := node
	while n != null:
		if n.has_meta("sala"):
			return int(n.get_meta("sala"))
		n = n.get_parent()
	return -1


## S3 (F10, F11): la puerta de salida y el ascensor están a 0.3 m o menos de un muro (la cara de la pieza va contra él).
func _check_entrances(main: Node3D) -> void:
	var space := _world3d().direct_space_state
	for node_name in ["PuertaSalida", "Ascensor"]:
		var node := main.find_child(node_name, true, false) as Node3D
		if node == null:
			_check(false, "existe %s" % node_name)
			continue
		var from := node.global_position
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from - node.global_transform.basis.z * 3.0, WALL_LAYER_MASK))
		var dist := 9.9 if hit.is_empty() else from.distance_to(hit["position"])
		_check(dist <= 0.3, "%s está a 0.3 m o menos de un muro (%.2f m)" % [node_name, dist])


## S3 (F8, GDD 6.6): cada escondite tiene detrás una pieza con colisión (pizarra móvil, mesa o cubículo).
func _check_hide_spots() -> void:
	var spots := get_tree().get_nodes_in_group("hide_spots")
	var ok := 0
	var bad := []
	for s in spots:
		var node := s as Node3D
		var apoyo := str(node.get("apoyo"))
		var support := _support_of(node, apoyo)
		if support != null and support.collision_layer != 0:
			ok += 1
		else:
			bad.append("%s:%s" % [node.name, apoyo])
	_check(spots.size() >= 12 and ok == spots.size(), "cada escondite tiene detrás una pizarra móvil, una mesa o un cubículo con colisión (%d de %d; fuera: %s)" % [ok, spots.size(), str(bad)])


## Pieza de apoyo de un escondite: la más cercana del tipo que indica `apoyo` ("pizarra", "mesa", "cubiculo").
func _support_of(spot: Node3D, apoyo: String) -> StaticBody3D:
	var want := {"pizarra": ["free_board"], "mesa": ["table", "desk"], "cubiculo": ["desk"]}
	if not want.has(apoyo):
		return null
	var best: StaticBody3D = null
	var best_d := SUPPORT_MAX_M
	for body in _world3d_furniture():
		var kind := str(body.get_meta("pieza", ""))
		if kind not in want[apoyo]:
			continue
		var d := Vector2(body.global_position.x - spot.global_position.x, body.global_position.z - spot.global_position.z).length()
		if d < best_d:
			if apoyo == "cubiculo" and not _has_panel_near(body):
				continue
			best_d = d
			best = body
	return best


func _world3d_furniture() -> Array:
	return get_tree().root.find_children("Mueble_*", "StaticBody3D", true, false)


func _has_panel_near(body: Node3D) -> bool:
	for other in get_tree().root.find_children("Mueble_*", "StaticBody3D", true, false):
		if str(other.get_meta("pieza", "")) == "panel" and Vector2(other.global_position.x - body.global_position.x, other.global_position.z - body.global_position.z).length() < 1.2:
			return true
	return false


## S3 ("stairs clear"): ningún mueble a menos de 3 m de la huella de una escalera de su mismo piso (un tramo cuyo pie o
## nosing está a la altura del piso de la pieza, ±0.6 m; furniture.gd `_stairs_clear`). Un tramo sobre otra planta no cuenta.
func _check_stairs(furniture: Array[Node]) -> void:
	var near := []
	for f in furniture:
		var p := (f as Node3D).global_position
		for flight in STAIR_RAMPS.FLIGHTS:
			var bottom: Vector3 = flight[1]
			var top: Vector3 = flight[2]
			if absf(bottom.y - p.y) > 0.6 and absf(top.y - p.y) > 0.6:
				continue
			if STAIR_RAMPS.footprint_distance_xz(flight, p) < STAIR_CLEAR_M:
				near.append(str(f.name))
				break
	_check(near.is_empty(), "ningún mueble está a menos de %.0f m de una escalera (%d: %s)" % [STAIR_CLEAR_M, near.size(), str(near.slice(0, 4))])


func _finish() -> void:
	if _failures == 0:
		print("RESULTADO: OK")
		get_tree().quit(0)
	else:
		print("RESULTADO: FALLO (%d)" % _failures)
		get_tree().quit(1)
