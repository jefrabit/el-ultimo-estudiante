extends Node
## Prueba headless del mobiliario (T2, S2). Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_furniture.tscn
## Comprueba: populate devuelve piezas, cada sala de la ruta recibe al menos 3, ninguna pieza
## solapa una pared (capa 1) y todas las piezas van en la capa de colisión 2 sin máscara.
## T1 (S1, L3): en la partida real, el mobiliario y los props tienen tamaño real (medida propia de cada pieza), el
## ajedrez descansa sobre una mesa a más de 0.6 m del piso y el tablero no se duplica.

const MAP_SCENE := "res://scenes/mapa/edificio_real.tscn"
const FURNITURE_SCRIPT := "res://scripts/world/furniture.gd"
const FURNITURE := preload("res://scripts/world/furniture.gd")
## Salas de prueba: tipo de sala (furniture.gd) y código del recinto real (building_builder.gd). El punto de spawn de la prueba es el aula.
const ROOM_KINDS := [
	["aula", "N1-AULA01"],
	["laboratorio", "N3-R01"],
	["estudio", "N3-SALATRABAJO"],
	["datacenter", "N2-DATACENTER"],
]
const SPAWN_ROOM_CODE := "N1-AULA01"
const WALL_LAYER_MASK := 1
const FURNITURE_LAYER_MASK := 2 ## capa de los muebles (furniture.gd, FURNITURE_LAYER)
const MAIN_SCENE := "res://scenes/main.tscn"
const WALK_STEP_M := 0.5 ## separación entre muestras de cada camino (A3)
## Salas de la ruta en el orden de main.gd ROUTE_ROOM_KINDS (el índice es la metadata "sala" de cada mueble).
const ROUTE_ROOM_NAMES := ["estudio", "Lab. Física C4", "CAEC", "Lab. Sistemas", "planta baja", "depósito"]
## T1: rangos de tamaño real (m) por tipo de mueble: altura de la AABB y lado horizontal mayor.
const REAL_SIZE_RULES := {
	"Mueble_pupitre": {"height": [0.70, 0.80], "long": [0.55, 0.65]}, ## carpeta de aula 0.60 × 0.45 m (T1)
	"Mueble_desk": {"height": [0.70, 0.80], "long": [1.2, 2.0]}, ## escritorio de oficina (modelo Poly Haven, T6: 1.9 m real)
	"Mueble_chair": {"height": [0.80, 1.00], "long": [0.40, 0.65]}, ## silla escolar (modelo Poly Haven, T6: 0.59 m de fondo)
	"Mueble_table": {"height": [0.70, 0.80], "long": [1.5, 2.1]},
	"Mueble_bookcase": {"height": [1.7, 2.0], "long": [0.7, 1.0]},
}

## S3 (F1, F2): piezas de pared; su cara trasera debe quedar a 0.1 m o menos de un muro (medido desde la cara, no el centro).
const WALL_PIECES := ["bookcase", "shelf", "rack", "archivador", "free_board"] ## T1: la pizarra móvil también va contra un muro
const WALL_BACK_MAX_M := 0.1
const STAIR_CLEAR_M := 3.0 ## S3: ningún mueble a menos de 3 m de una escalera
const SEATS_AULA_MAX := 40 ## S3 (F7, GDD 8.1): aforo del aula
## S10 (usuario: "Ajustar las cifras al tamaño real"): las cifras mínimas de aula, laboratorio e investigación no son fijas. Salen del
## área útil medida en la sala (suelo caminable menos escaleras, piezas de misión, escondites y puntos opcionales) y de la densidad
## por tipo de pieza. Medidas de la partida real con furniture._half (media huella ya escalada): pupitre 1.43 × 0.77 m, silla
## 0.75 × 0.75 m, mesa de laboratorio 1.93 × 1.03 m, estantería 0.89 m de largo.
const DENSITY_GRID_M := 0.25 ## rejilla con la que se mide el área útil (celdas de 0.0625 m²)
const DENSITY_EDGE_FILL := 0.8 ## fracción del área útil que ocupa mobiliario: el 20 % se pierde en pasos junto a muros, esquinas y la pizarra
const DENSITY_SEAT_M2 := 1.12 ## pupitre con silla y su paso (T1, tamaño real): 0.70 m de ancho (0.60 + 0.10) × 1.60 m de fila (SEAT_ROW_M)
const DENSITY_TABLE_M2 := 3.69 ## mesa de laboratorio con computadora y su paso (T1, tamaño real): 1.80 m de ancho × 2.05 m de fondo (mesa 0.70 + silla 0.75 + paso 0.6)
const DENSITY_SHELF_M := 0.9 ## una estantería contra un muro libre: 0.89 m de largo medidos más 1 cm
const RESERVE_STAIR_M := 3.0 ## franja de escalera que no se amuebla (STAIR_CLEAR_M de furniture.gd, regla S3)
const RESERVE_KEEP_M := 1.0 ## radio alrededor de piezas de misión, escondites, zonas seguras y notas (KEEP_CLEAR_M)
const RESERVE_OPTIONAL_M := 0.6 ## radio alrededor de puntos opcionales de 0.8 m (SOFT_CLEAR_M)
const RESERVE_FLOOR_M := 0.3 ## el piso bajo cada celda debe estar a esta altura del piso de la sala (FLOOR_MATCH_M de furniture.gd)
const RESERVE_BOARD_M := 1.2 ## media pizarra (2.4 m) contra el muro
const HIDE_PER_ROOM := 2 ## escondites por sala de la ruta por definición (GDD 6.6, B2: 12 escondites, dos por sala); se reservan aunque haya más
const HIDE_SPOT_M2 := 3.55 ## espacio de un escondite por definición: su volumen 1.3 × 1.2 m (B2) más la pieza que lo tapa, una mesa de 1.93 × 1.03 m
const DESK_HALF := Vector2(0.7165, 0.3827) ## media huella de un pupitre (furniture._half, medida en la partida): la pieza que mide la distancia de keep
const WALL_RUN_CELL_M := 0.5 ## distancia al muro (m) a la que se mide un tramo libre para una estantería (celda a 0.5 m del muro)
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
	var spawn_room: Vector3 = map.call("room_center", SPAWN_ROOM_CODE)
	var rooms: Array = []
	for entry: Array in ROOM_KINDS:
		rooms.append([entry[0], map.call("room_center", entry[1]), entry[1]])
	var nav_map: RID = _world3d().navigation_map
	for i in 180:
		var probe := NavigationServer3D.map_get_closest_point(nav_map, spawn_room)
		if NavigationServer3D.map_get_regions(nav_map).size() > 0 and probe != Vector3.ZERO \
				and probe.distance_to(spawn_room) > 0.01:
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
	var total: int = script_res.call("populate", holder, rooms, Callable(self, "_walkable"))
	_check(total > 0, "populate devuelve piezas colocadas (%d)" % total)

	var bodies: Array[StaticBody3D] = []
	for child in holder.get_children():
		if child is StaticBody3D:
			bodies.append(child)
	_check(bodies.size() == total, "el número devuelto (%d) coincide con los cuerpos creados (%d)" % [total, bodies.size()])

	for room_index in rooms.size():
		var count := 0
		for body in bodies:
			if int(body.get_meta("sala", -1)) == room_index:
				count += 1
		_check(count >= 3, "sala %d (%s) recibe al menos 3 piezas (%d)" % [room_index, rooms[room_index][0], count])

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
	_check_stairs(furniture, main._stair_flights())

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
			elif str(f.name).begins_with("Mueble_desk") or str(f.name).begins_with("Mueble_pupitre"):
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
			var box := _own_aabb(f as Node3D)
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


## T1 (S1, L3) y S7: sin ajedrez ni ping-pong en la escena (la mesa y el tablero del ajedrez salieron con su misión).
func _check_props(main: Node3D) -> void:
	var boards := 0
	for mi in main.find_children("*", "MeshInstance3D", true, false):
		if mi.name == "Board" or mi.name == "chess_board":
			boards += 1
	_check(boards == 0, "no hay tablero de ajedrez en la escena (%d; S7)" % boards)
	_check(main.find_child("Prop_mesa_ajedrez", true, false) == null and main.find_child("Prop_ajedrez", true, false) == null, "no hay mesa ni piezas de ajedrez en el sótano (S7)")
	# S2 (usuario): "nada de ping pong ni ajedrez". La mesa de ping-pong sale de los props de main.gd.
	var pong := main.find_child("Prop_pingpong", true, false) as Node3D
	_check(pong == null, "no hay mesa de ping-pong en la escena (S2; Prop_pingpong ausente)")



## Medida propia de una pieza: AABB de sus mallas en su propio marco (sin su giro en el mundo), así una silla girada mide 0.45 m.
func _own_aabb(node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	var inv := node.global_transform.affine_inverse()
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var part: AABB = (inv * m.global_transform) * m.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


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


## S3 (F3): ningún mueble solapa a otro: huella orientada de cada pieza (su caja de colisión girada) más su altura; solape > 2 cm
## en planta y en altura. La AABB mundial sobrestima las piezas giradas (una mesa a 45° ocupa más de lo que es).
func _check_no_overlaps(furniture: Array[Node]) -> void:
	var pairs := 0
	var example := ""
	for i in furniture.size():
		for j in range(i + 1, furniture.size()):
			if _oriented_overlap(furniture[i] as Node3D, furniture[j] as Node3D):
				pairs += 1
				if example == "":
					example = "%s / %s" % [furniture[i].name, furniture[j].name]
	_check(pairs == 0, "ningún mueble solapa a otro (%d pares%s)" % [pairs, "" if example == "" else ", p. ej. " + example])


## true si dos piezas se solapan en planta (SAT entre sus huellas orientadas, > 2 cm) y en altura (> 2 cm).
func _oriented_overlap(a: Node3D, b: Node3D) -> bool:
	var ca := _collision_box(a)
	var cb := _collision_box(b)
	if ca.size == Vector3.ZERO or cb.size == Vector3.ZERO:
		return false
	var za := a.global_position.y + ca.position.y
	var zb := b.global_position.y + cb.position.y
	var ha := ca.size.y * 0.5
	var hb := cb.size.y * 0.5
	if minf(za + ha, zb + hb) - maxf(za - ha, zb - hb) <= 0.02:
		return false
	var ua := Vector2(cos(a.rotation.y), -sin(a.rotation.y))
	var va := Vector2(sin(a.rotation.y), cos(a.rotation.y))
	var ub := Vector2(cos(b.rotation.y), -sin(b.rotation.y))
	var vb := Vector2(sin(b.rotation.y), cos(b.rotation.y))
	var ha2 := Vector2(ca.size.x, ca.size.z) * 0.5
	var hb2 := Vector2(cb.size.x, cb.size.z) * 0.5
	var d := Vector2(b.global_position.x - a.global_position.x, b.global_position.z - a.global_position.z)
	for axis in [ua, va, ub, vb]:
		var ra := ha2.x * absf(ua.dot(axis)) + ha2.y * absf(va.dot(axis))
		var rb := hb2.x * absf(ub.dot(axis)) + hb2.y * absf(vb.dot(axis))
		if absf(d.dot(axis)) > ra + rb - 0.02:
			return false
	return true


## Caja de colisión (tamaño y centro local) de un cuerpo de mobiliario.
func _collision_box(body: Node3D) -> AABB:
	for child in body.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
			var col := child as CollisionShape3D
			return AABB(col.position - ((col.shape as BoxShape3D).size * 0.5), (col.shape as BoxShape3D).size)
	return AABB()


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
	var req := _density_requirements(main)
	var aula: Dictionary = by_room.get(4, {})
	var seats := int(aula.get("chair", 0))
	var seats_need := int(req[4]["seats"])
	_check(seats >= seats_need and seats <= SEATS_AULA_MAX, "aula 01 tiene %d o más pupitres con silla, por su área útil de %.1f m² (%d; aforo %d)" % [seats_need, req[4]["area"], seats, SEATS_AULA_MAX])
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
	var tables_need := int(req[1]["tables"])
	_check(int(lab.get("table", 0)) >= tables_need and int(lab.get("screen", 0)) >= tables_need, "laboratorio C4 tiene %d o más mesas con computadora, por su área útil de %.1f m² (mesas %d, pantallas %d)" % [tables_need, req[1]["area"], int(lab.get("table", 0)), int(lab.get("screen", 0))])
	var study: Dictionary = by_room.get(0, {})
	var pcs_need := int(req[0]["seats"])
	var shelves_need := int(req[0]["shelves"])
	_check(int(study.get("screen", 0)) >= pcs_need and int(study.get("bookcase", 0)) >= shelves_need, "sala de investigación tiene %d o más computadoras y %d o más estanterías contra muro libre, por su área útil de %.1f m² (pantallas %d, estanterías %d)" % [pcs_need, shelves_need, req[0]["area"], int(study.get("screen", 0)), int(study.get("bookcase", 0))])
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
	var want := {"pizarra": ["free_board"], "mesa": ["table", "desk"], "cubiculo": ["desk"], "armario": ["archivador", "bookcase", "rack"]}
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


## S10: requisitos por sala derivados del área útil medida en la partida real (ver DENSITY_*). Claves = índice de sala de main.gd
## ROUTE_ROOM_KINDS: 0 estudio, 1 laboratorio, 4 aula. Devuelve {sala: {"area": m², "seats", "tables", "shelves"}}.
func _density_requirements(main: Node3D) -> Dictionary:
	var out := {}
	var seeds: Array[Vector3] = []
	for entry in main.ROUTE_ROOM_KINDS:
		seeds.append(main._walkable(main._room_pos(str(entry[0]))))
	seeds.append(main._walkable(main._room_pos("p1_hall_salida")))
	for room_index in [0, 1, 4]:
		var origin: Vector3 = seeds[room_index]
		var others: Array[Vector3] = []
		for i in seeds.size():
			if i != room_index:
				others.append(seeds[i])
		var m := _free_floor(main, origin, others)
		var area: float = m["area"]
		var pieces := int(floor(area * DENSITY_EDGE_FILL / DENSITY_SEAT_M2))
		var tables := int(floor(area * DENSITY_EDGE_FILL / DENSITY_TABLE_M2))
		out[room_index] = {"area": area, "seats": pieces, "tables": tables, "shelves": int(m["shelves"]), "runs": m["runs"]}
		print("     sala %d (%s): área útil %.1f m² (medida %.1f, escondites %d × %.2f m²), mín. %d pupitres/PC, %d mesas, %d estanterías; tramos libres contra muro %s" % [room_index, ROUTE_ROOM_NAMES[room_index], area, float(m["measured"]), HIDE_PER_ROOM, HIDE_SPOT_M2, pieces, tables, int(m["shelves"]), str(m["runs"])])
	return out


## S10: área útil de una sala desde su origen caminable. Relleno desde el origen por celdas de DENSITY_GRID_M que son piso caminable
## del mismo nivel y que no cruzan un muro (el paso entre dos celdas vecinas no toca la capa de muros). Se detiene en los otros
## puntos de sala (Voronoi: una celda es de esta sala si está más cerca de su origen que de cualquier otra sala o del hall), así que
## el piso de otra sala o del pasillo no cuenta aunque se vea por una puerta. Se resta la franja de escaleras (RESERVE_STAIR_M), el
## radio de piezas de misión, escondites y notas (RESERVE_KEEP_M, medido desde la huella de un pupitre), la de puntos opcionales
## (RESERVE_OPTIONAL_M) y la de la pizarra. Los escondites no se miden donde están: se reservan HIDE_PER_ROOM × HIDE_SPOT_M2 por
## definición (GDD 6.6), así que perder un escondite no agranda el área. Devuelve también los tramos libres contra cada muro.
func _free_floor(main: Node3D, origin: Vector3, others: Array[Vector3]) -> Dictionary:
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var nav: RID = main.get_world_3d().navigation_map
	var floor_y := origin.y - 1.0
	var eye := Vector3(origin.x, floor_y + 1.0, origin.z)
	var exclude: Array[RID] = []
	if main.student != null:
		exclude.append(main.student.get_rid())
	if main.ghost != null:
		exclude.append(main.ghost.get_rid())
	var dirs := {"+x": Vector3.RIGHT, "-x": Vector3.LEFT, "+z": Vector3.BACK, "-z": Vector3.FORWARD}
	var reach := {}
	for side in dirs:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + (dirs[side] as Vector3) * 12.0, WALL_LAYER_MASK, exclude))
		reach[side] = 12.0 if hit.is_empty() else eye.distance_to(hit["position"])
	var hide_at: Array[Vector3] = []
	for h in get_tree().get_nodes_in_group("hide_spots"):
		hide_at.append((h as Node3D).global_position)
	var keep: Array[Vector3] = []
	for p in main._keep_clear_points():
		if absf(p.y - floor_y) < 1.0 and not _near_any(p, hide_at):
			keep.append(p)
	var optional: Array[Vector3] = []
	for p in main._optional_part_points():
		if absf(p.y - floor_y) < 1.0:
			optional.append(p)
	var boards: Array[Vector3] = []
	for b in main.find_children("Pizarra_*", "Node3D", true, false):
		var bp := (b as Node3D).global_position
		if absf(bp.y - floor_y) < 2.0 and Vector2(bp.x - origin.x, bp.z - origin.z).length() < 12.0:
			boards.append(bp)
	# Relleno acotado a 14 m del origen; cada celda vecina se prueba una vez.
	var reach_cells := int(ceil(14.0 / DENSITY_GRID_M))
	var walk_cache := {}
	var visited := {Vector2i(0, 0): true}
	var queue: Array[Vector2i] = [Vector2i(0, 0)]
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if absi(n.x) > reach_cells or absi(n.y) > reach_cells or visited.has(n):
				continue
			visited[n] = true
			if not _walkable_cell(space, nav, origin, floor_y, n, walk_cache, exclude):
				continue
			var pc := _cell_point(origin, floor_y, c)
			var pn := _cell_point(origin, floor_y, n)
			var wall_between := space.intersect_ray(PhysicsRayQueryParameters3D.create(pc + Vector3(0, 1.0, 0), pn + Vector3(0, 1.0, 0), WALL_LAYER_MASK, exclude))
			if not wall_between.is_empty():
				continue
			queue.append(n)
	var flights: Array = main._stair_flights()
	var usable := {}
	for c in queue:
		var p := _cell_point(origin, floor_y, c)
		if not _nearest_is_origin(p, origin, others):
			continue
		if _reserved(p, floor_y, keep, optional, boards, flights):
			continue
		usable[c] = true
	var measured := usable.size() * DENSITY_GRID_M * DENSITY_GRID_M
	var area := maxf(0.0, measured - HIDE_PER_ROOM * HIDE_SPOT_M2)
	var ix0 := -int(ceil(float(reach["-x"]) / DENSITY_GRID_M))
	var ix1 := int(ceil(float(reach["+x"]) / DENSITY_GRID_M))
	var iz0 := -int(ceil(float(reach["-z"]) / DENSITY_GRID_M))
	var iz1 := int(ceil(float(reach["+z"]) / DENSITY_GRID_M))
	var shelves := 0
	var runs := {}
	for side in dirs:
		var run_m := _wall_run_total(usable, side, reach, ix0, ix1, iz0, iz1)
		runs[side] = snappedf(run_m, 0.01)
		shelves += int(run_m / DENSITY_SHELF_M)
	return {"area": area, "measured": measured, "shelves": shelves, "runs": runs}


## S10: punto de celda (Vector2i) en el piso de la sala.
func _cell_point(origin: Vector3, floor_y: float, c: Vector2i) -> Vector3:
	return Vector3(origin.x + c.x * DENSITY_GRID_M, floor_y, origin.z + c.y * DENSITY_GRID_M)


## S10: true si la celda es piso caminable del nivel de la sala (malla de navegación y piso bajo ella a FLOOR_MATCH de la sala).
func _walkable_cell(space: PhysicsDirectSpaceState3D, nav: RID, origin: Vector3, floor_y: float, c: Vector2i, cache: Dictionary, exclude: Array[RID]) -> bool:
	if cache.has(c):
		return bool(cache[c])
	var p := _cell_point(origin, floor_y, c)
	var ok := true
	var near := NavigationServer3D.map_get_closest_point(nav, p)
	if absf(near.y - origin.y) > 1.0 or Vector2(near.x - p.x, near.z - p.z).length() > 0.5:
		ok = false
	if ok:
		var down := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.0, 0), p + Vector3(0, -0.6, 0), WALL_LAYER_MASK, exclude))
		ok = not down.is_empty() and absf((down["position"] as Vector3).y - floor_y) <= RESERVE_FLOOR_M
	cache[c] = ok
	return ok


## S10: true si `p` está más cerca de `origin` que de cualquier otro origen de sala (límite entre salas).
func _nearest_is_origin(p: Vector3, origin: Vector3, others: Array[Vector3]) -> bool:
	var d0 := Vector2(p.x - origin.x, p.z - origin.z).length()
	for o in others:
		if Vector2(p.x - o.x, p.z - o.z).length() < d0:
			return false
	return true


func _near_any(p: Vector3, list: Array[Vector3]) -> bool:
	for q in list:
		if Vector2(q.x - p.x, q.z - p.z).length() < 0.01:
			return true
	return false


## S10: distancia horizontal de `p` a la huella de un pupitre (DESK_HALF, sin giro) centrada en `c`: 0 si cae dentro.
func _desk_footprint_distance(p: Vector3, c: Vector3) -> float:
	return Vector2(maxf(absf(p.x - c.x) - DESK_HALF.x, 0.0), maxf(absf(p.z - c.z) - DESK_HALF.y, 0.0)).length()


## S10: true si el punto cae en una franja reservada: escalera del mismo piso (huella de sus recintos), radio de una pieza de misión
## o nota (huella de pupitre < RESERVE_KEEP_M), punto opcional (huella < RESERVE_OPTIONAL_M) o pizarra (radio RESERVE_BOARD_M).
func _reserved(p: Vector3, floor_y: float, keep: Array[Vector3], optional: Array[Vector3], boards: Array[Vector3], flights: Array) -> bool:
	for flight: Dictionary in flights:
		var bottom: Vector3 = flight["bottom"]
		var top: Vector3 = flight["top"]
		if absf(bottom.y - floor_y) > 0.6 and absf(top.y - floor_y) > 0.6:
			continue
		if FURNITURE.poly_distance_xz(flight["polys"], p) < RESERVE_STAIR_M:
			return true
	for k in keep:
		if _desk_footprint_distance(k, p) < RESERVE_KEEP_M:
			return true
	for k in optional:
		if _desk_footprint_distance(k, p) < RESERVE_OPTIONAL_M:
			return true
	for k in boards:
		if Vector2(k.x - p.x, k.z - p.z).length() < RESERVE_BOARD_M:
			return true
	return false


## S10: metros de tramo libre contra un muro (lado `side`): celdas usables a WALL_RUN_CELL_M de ese muro.
func _wall_run_total(usable: Dictionary, side: String, reach: Dictionary, ix0: int, ix1: int, iz0: int, iz1: int) -> float:
	var g := DENSITY_GRID_M
	var hi := int(floor(WALL_RUN_CELL_M / g))
	var cells: Array[Vector2i] = []
	if side == "+x":
		for iz in range(iz0, iz1 + 1):
			cells.append(Vector2i(int(floor(float(reach[side]) / g)) - hi, iz))
	elif side == "-x":
		for iz in range(iz0, iz1 + 1):
			cells.append(Vector2i(-int(floor(float(reach[side]) / g)) + hi, iz))
	elif side == "+z":
		for ix in range(ix0, ix1 + 1):
			cells.append(Vector2i(ix, int(floor(float(reach[side]) / g)) - hi))
	else:
		for ix in range(ix0, ix1 + 1):
			cells.append(Vector2i(ix, -int(floor(float(reach[side]) / g)) + hi))
	var total := 0.0
	var run := 0
	for c in cells:
		if usable.has(c):
			run += 1
		else:
			total += run * g
			run = 0
	total += run * g
	return total


## S3 ("stairs clear"): ningún mueble a menos de 3 m de la huella de una escalera de su mismo piso (un tramo cuyo pie o
## nosing está a la altura del piso de la pieza, ±0.6 m; furniture.gd `_stairs_clear`). Un tramo sobre otra planta no cuenta.
func _check_stairs(furniture: Array[Node], flights: Array) -> void:
	var near := []
	for f in furniture:
		var p := (f as Node3D).global_position
		for flight: Dictionary in flights:
			var bottom: Vector3 = flight["bottom"]
			var top: Vector3 = flight["top"]
			if absf(bottom.y - p.y) > 0.6 and absf(top.y - p.y) > 0.6:
				continue
			if FURNITURE.poly_distance_xz(flight["polys"], p) < STAIR_CLEAR_M:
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
