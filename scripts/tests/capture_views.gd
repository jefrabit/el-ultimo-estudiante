extends Node
## Capturas de verificación visual (D5, GDD 15; S7 de edificio-ambientado). Corre CON ventana, no en headless:
##   DISPLAY=:1 godot --path . res://scenes/tests/capture_views.tscn
## Vistas de sala: una por recinto de la ruta, con el nombre de su código (N3-SALATRABAJO.png). La cámara va al punto
## caminable del recinto más alejado de sus muros (a 2-9 m del centroide, con línea de vista libre) y mira al centroide a
## 1.6 m de altura. El hall (N1-HALL.png) mira al letrero dorado. Además: escalera, fachada desde 25 m, dos pasillos,
## fantasma en oscuridad, teléfono, objetos y puerta de servicio. Cada vista guarda el cuadro completo en
## user://capturas/<nombre>.png; imprime la lista y la altura de ojos para comprobarla.

const MAIN := preload("res://scenes/main.tscn")
const OUT_DIR := "user://capturas"
const SETTLE_FRAMES := 30
const EYE_M := 1.6 ## altura de ojos sobre el piso (la pose coloca el cuerpo para que la cámara quede aquí)
const GHOST_VIEW_M := 8.0 ## distancia del fantasma en la captura de oscuridad (C2)
const ROOM_DIST_M := [2.0, 9.0] ## distancia aceptada entre la cámara y su objetivo (m); la pasada relajada baja a 1.0
const WALL_CLEAR_M := 0.6 ## distancia mínima de la cámara a un muro (m); la pasada relajada usa 0.4
const MARKER_CLEAR_M := 1.2 ## distancia mínima a una marca de misión (su luz de cerca quema la foto); la pasada relajada no la mira
const SAMPLE_M := 0.5 ## rejilla de muestras dentro de cada recinto (m)
const SIGN_NAME := "Letrero_N1-HALL" ## letrero dorado del vestíbulo (building_builder.gd, _nodos_letrero)
const FACADE_M := 25.0 ## distancia de la cámara exterior a la puerta principal (m)
const ENTRANCE_DOOR := "N1-P07" ## puerta principal del hall (ROUTE_PLACES, paso 8)
## Pasillos: pares de recintos entre los que se toma un punto del camino de navegación.
const CORRIDORS := [["N3-SALATRABAJO", "N3-R01"], ["N1-AULA01", "N1-HALL"]]

var _main
var _student
var _ghost
var _saved: Array[String] = []


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0 # 00:00 a. m.: el fantasma ya está activo (GDD 5)
	_main = MAIN.instantiate()
	add_child(_main)
	for i in 1200:
		if _main.student != null and _main._missions.size() == 6:
			break
		await get_tree().physics_frame
	await get_tree().physics_frame
	_student = _main.student
	_ghost = _main.ghost
	_student.input_locked = true # las vistas fijan la pose: el estudiante no camina
	_ghost.set_physics_process(false)
	_ghost.visible = true

	for code in _route_codes():
		await _room_view(code)
	await _stair_view()
	await _facade_view()
	for pair in CORRIDORS:
		await _corridor_view(pair[0], pair[1])
	await _ghost_dark_view()
	await _phone_view()
	await _object_view("tablero_breakers", "p2_coordinacion_herramienta_panel", false)
	await _object_view("circuito_logica", "CircuitoPizarra", false)
	await _object_view("opcional_examen", "Opcional_opc_p1_examen_hall", true)
	await _door_view()

	print("CAPTURAS guardadas (%d): %s" % [_saved.size(), ", ".join(_saved)])
	get_tree().quit(0)


## Códigos de recinto de la ruta, sin repetir, en el orden de los pasos (ROUTE_PLACES de main.gd).
func _route_codes() -> Array[String]:
	var out: Array[String] = []
	for entry in _main.ROUTE_PLACES:
		var code := String(entry[2])
		if not out.has(code):
			out.append(code)
	return out


## Vista de sala por código de recinto. El hall mira al letrero dorado; las demás, al centroide del recinto.
func _room_view(code: String) -> void:
	var center: Vector3 = _main._walkable(_main._edificio.room_center(code))
	var target := center
	var sign_node := _sign()
	if code == "N1-HALL" and sign_node != null:
		target = sign_node.global_position
	var cam := _interior_spot(code, target)
	print("SALA %s: cámara a %.2f m del objetivo, muro más cercano %.2f m" % [code, _flat(cam, target), _wall_clear_at(cam, code)])
	await _pose(cam, target - cam)
	await _shot(code)


func _sign() -> Node3D:
	return _main.find_child(SIGN_NAME, true, false) as Node3D


## Punto caminable del recinto con más distancia a sus muros, a ROOM_DIST_M del objetivo, con línea de vista libre a él.
## Mira a los muros con un margen: se prueban muestras en rejilla dentro del polígono del recinto. Si no hay ninguna
## con el margen estricto, se relaja (salas pequeñas).
func _interior_spot(code: String, target: Vector3) -> Vector3:
	var poly: PackedVector2Array = _main._mundo_xz(_main._edificio.room_polygon(code))
	if poly.size() < 3:
		print("AVISO - el recinto %s no tiene polígono" % code)
		return target
	var floor_y := _floor_of(code)
	var nav: RID = _main.get_world_3d().navigation_map
	var lo := poly[0]
	var hi := poly[0]
	for v in poly:
		lo = lo.min(v)
		hi = hi.max(v)
	var markers := _points_of("*", "Interactable")
	var muebles := _points_of("Mueble_*", "StaticBody3D")
	for pass_index in 2:
		var strict := pass_index == 0
		var min_clear: float = WALL_CLEAR_M if strict else 0.4
		var d_min: float = ROOM_DIST_M[0] if strict else 1.0
		var marker_r: float = MARKER_CLEAR_M if strict else 0.0
		var best := Vector3.ZERO
		var best_score := -INF
		var x := lo.x
		while x <= hi.x:
			var z := lo.y
			while z <= hi.y:
				var s := Vector2(x, z)
				if Geometry2D.is_point_in_polygon(s, poly) and _wall_clear(s, poly) >= min_clear:
					# Punto de la malla de navegación (el piso), no un rayo: el rayo de _walkable cae sobre el mobiliario.
					var on_nav := NavigationServer3D.map_get_closest_point(nav, Vector3(x, floor_y + 0.5, z))
					var walk := Vector3(on_nav.x, floor_y + 1.0, on_nav.z)
					var d := _flat(walk, target)
					var ok := absf(on_nav.y - floor_y) < 0.3 and _flat(on_nav, Vector3(x, on_nav.y, z)) < 0.3
					ok = ok and d >= d_min and d <= ROOM_DIST_M[1]
					ok = ok and (marker_r <= 0.0 or not _near_any(walk, markers, marker_r))
					ok = ok and _clear_line(walk + Vector3(0, EYE_M - 1.0, 0), _short_of(target, walk, 0.6)) # ojos a 1.6 m; el rayo se corta antes del objetivo (su marca tiene colisión)
					if ok:
						var score := minf(_wall_clear(s, poly), 3.0) + 0.25 * minf(float(_count_in_view(walk, target - walk, muebles)), 8.0) - 0.1 * absf(d - 4.0)
						if score > best_score:
							best_score = score
							best = walk
				z += SAMPLE_M
			x += SAMPLE_M
		if best_score > -INF:
			return best
	print("AVISO - sin posición de cámara en %s; se usa el centro" % code)
	return _main._walkable(_main._edificio.room_center(code))


## Punto `dist` metros antes de `target` en la dirección de `from` (para que el rayo no choque con la marca del objetivo).
func _short_of(target: Vector3, from: Vector3, dist: float) -> Vector3:
	var v := from - target
	v.y = 0.0
	if v.length() < 0.01:
		return target
	return target + v.normalized() * minf(dist, v.length())


## Altura del piso de un recinto: la del nivel del constructor (level_y), igual que el punto caminable de sus salas (piso + 1 m).
func _floor_of(code: String) -> float:
	return float(_main._edificio.level_y(String(_main._edificio.room_level(code))))


## Distancia (plano) de un punto al muro más cercano del polígono.
func _wall_clear(s: Vector2, poly: PackedVector2Array) -> float:
	var best := INF
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		best = minf(best, Geometry2D.get_closest_point_to_segment(s, a, b).distance_to(s))
	return best


func _wall_clear_at(p: Vector3, code: String) -> float:
	var poly: PackedVector2Array = _main._mundo_xz(_main._edificio.room_polygon(code))
	return _wall_clear(Vector2(p.x, p.z), poly) if poly.size() >= 3 else -1.0


## Recinto que contiene el punto (en el mismo piso); "" si ninguno.
func _code_at(p: Vector3) -> String:
	var best := ""
	var best_dy := INF
	for code in _main._edificio.room_codes():
		var poly: PackedVector2Array = _main._mundo_xz(_main._edificio.room_polygon(code))
		if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), poly):
			var dy := absf(float(_main._edificio.room_center(code).y) - p.y)
			if dy < best_dy:
				best_dy = dy
				best = code
	return best


## Posiciones (en el mundo) de los nodos que cumplen el patrón de nombre y la clase.
func _points_of(name_pattern: String, class_name_str: String) -> Array:
	var out: Array = []
	for node in _main.find_children(name_pattern, class_name_str, true, false):
		out.append((node as Node3D).global_position)
	return out


func _near_any(p: Vector3, points: Array, radius: float) -> bool:
	for q in points:
		if _flat(p, q) < radius:
			return true
	return false


## Piezas a la vista desde `cand` mirando en `look`: a menos de 8 m y dentro de un cono de unos 37°.
func _count_in_view(cand: Vector3, look: Vector3, muebles: Array) -> int:
	var flat_look := Vector3(look.x, 0.0, look.z).normalized()
	var n := 0
	for m in muebles:
		var v: Vector3 = m - cand
		v.y = 0.0
		var d := v.length()
		if d > 1.5 and d < 8.0 and v.normalized().dot(flat_look) > 0.8:
			n += 1
	return n


## Vista de escalera: desde la mitad de la ruta de subida de N1 a N2, mirando hacia arriba.
func _stair_view() -> void:
	var route: PackedVector3Array = _main._edificio.stair_route("N1")
	if route.size() < 4:
		print("AVISO - no hay ruta de escalera desde N1; se omite la vista de escalera")
		return
	var i := route.size() / 2
	var walk: Vector3 = _main._walkable(route[i])
	var look: Vector3 = route[mini(i + 3, route.size() - 1)] - route[i]
	print("ESCALERA: punto %s, piso %.2f" % [str(walk), walk.y])
	await _pose(walk, look)
	await _shot("escalera_N1-N2")


## Fachada desde fuera: cámara a FACADE_M de la puerta principal, hacia fuera del edificio, a 1.6 m sobre el suelo
## exterior (suelo por rayo). Cámara propia (no la del estudiante): se restaura al terminar.
func _facade_view() -> void:
	var door := _door_point("N1-HALL", ENTRANCE_DOOR)
	var c := _building_center()
	var out := Vector2(door.x - c.x, door.z - c.z).normalized()
	var cam_xz := Vector2(door.x, door.z) + out * FACADE_M
	var space: PhysicsDirectSpaceState3D = _main.get_world_3d().direct_space_state
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(cam_xz.x, 80.0, cam_xz.y), Vector3(cam_xz.x, -20.0, cam_xz.y)))
	var ground: float = float(hit["position"].y) if not hit.is_empty() else door.y
	var pos := Vector3(cam_xz.x, ground + EYE_M, cam_xz.y)
	var target := Vector3(c.x, ground + 6.0, c.z)
	var cam := Camera3D.new()
	add_child(cam)
	cam.global_position = pos
	cam.look_at(target, Vector3.UP)
	cam.make_current()
	print("FACHADA: cámara %s, a %.1f m de la puerta, suelo %.2f" % [str(pos), _flat(pos, door), ground])
	await _settle()
	await _shot("fachada_exterior_25m")
	_student.camera.make_current()
	cam.queue_free()


## Punto de un vano del recinto (centro sobre el piso), o el centro del recinto si no existe.
func _door_point(code: String, door_id: String) -> Vector3:
	for d in _main._edificio.doors_of(code):
		if String(d["id"]) == door_id:
			return d["centro"]
	return _main._edificio.room_center(code)


## Centro horizontal del edificio: el de la caja que cubren todos los recintos (mundo).
func _building_center() -> Vector3:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for code in _main._edificio.room_codes():
		for v in _main._mundo_xz(_main._edificio.room_polygon(code)):
			lo = lo.min(v)
			hi = hi.max(v)
	var mid := (lo + hi) * 0.5
	return Vector3(mid.x, 0.0, mid.y)


## Pasillo: un punto a un tercio del camino de navegación entre dos recintos, mirando hacia adelante.
func _corridor_view(code_a: String, code_b: String) -> void:
	var nav: RID = _main.get_world_3d().navigation_map
	var a: Vector3 = _main._walkable(_main._edificio.room_center(code_a))
	var b: Vector3 = _main._walkable(_main._edificio.room_center(code_b))
	var path: PackedVector3Array = NavigationServer3D.map_get_path(nav, a, b, true)
	if path.size() < 3:
		print("AVISO - sin camino de navegación entre %s y %s; se omite el pasillo" % [code_a, code_b])
		return
	var i := path.size() / 3
	var walk: Vector3 = _main._walkable(path[i])
	var look: Vector3 = path[mini(i + 3, path.size() - 1)] - path[i]
	await _pose(walk, look)
	await _shot("pasillo_%s_%s" % [code_a, code_b])


## Fantasma a 8 m en el depósito, sin linterna: silueta contra la oscuridad (C2). Sin linterna, todo el resto
## queda a oscuras; se guarda también la misma vista con la linterna encendida (C3).
func _ghost_dark_view() -> void:
	var center: Vector3 = _main._walkable(_main._demo_pos("subsuelo_almacen_herramienta"))
	# La cámara no se pone sobre la marca de búsqueda: su luz de cerca quema el piso (la foto se vuelve blanca).
	var cam := _room_camera(center, center + Vector3(0.0, 0.0, 8.0))
	var look: Vector3 = Vector3.FORWARD
	var g: Vector3 = cam
	var found := false
	# Dirección en la que hay un punto caminable a GHOST_VIEW_M con la línea de visión libre.
	for k in 90:
		var angle := TAU * float(k) / 90.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var cand: Vector3 = _main._walkable(cam + dir * GHOST_VIEW_M)
		if absf(_flat(cand, cam) - GHOST_VIEW_M) > 0.25 or absf(cand.y - cam.y) > 0.3:
			continue
		if _clear_line(cam + Vector3(0, 1.6, 0), cand + Vector3(0, 0.9, 0)):
			look = dir
			g = cand
			found = true
			break
	if not found:
		print("AVISO - no hay punto a %.1f m con línea de visión libre en el depósito" % GHOST_VIEW_M)
	_ghost.global_position = Vector3(g.x, g.y - 1.0 + 0.9, g.z)
	print("CAPTURA fantasma: distancia real %.2f m (cámara %s, fantasma %s)" % [_flat(_ghost.global_position, cam), str(cam), str(_ghost.global_position)])
	await _pose(cam, look)
	_student.flashlight.visible = false
	await _shot("fantasma_8m_oscuridad")
	_student.flashlight.visible = true
	await _shot("deposito_con_linterna")
	_student.flashlight.visible = false


## Teléfono subido en la sala de estudio: pantalla y cuerpo en primer plano.
func _phone_view() -> void:
	var center: Vector3 = _main._walkable(_main._demo_pos("p3_sala_estudio_llave"))
	var target := _target_of(center)
	var cam := _room_camera(center, target)
	await _pose(cam, target - cam)
	print("TELEFONO antes de subirlo: %s" % str(_student.phone_view.position))
	_student.phone_view.set_raised(true)
	# La subida es una animación de 0.25 s: se espera a que el teléfono llegue a su posición.
	for i in 600:
		await get_tree().process_frame
		if _student.phone_view.position.distance_to(PhoneView.RAISED_POS) < 0.002:
			break
	for i in 120:
		await get_tree().process_frame
	print("TELEFONO subido: %s (raised %s)" % [str(_student.phone_view.position), str(_student.phone_view.is_raised())])
	await _shot("telefono_subido")
	_student.phone_view.set_raised(false)


## Punto de la sala a mirar: la pizarra de la sala si la tiene (a 1.5 m de altura), o su centro.
func _target_of(center: Vector3) -> Vector3:
	var index := _room_index_near(center)
	for board in _main.find_children("Pizarra_*", "Node3D", true, false):
		if int(board.get_meta("sala", -2)) == index:
			return (board as Node3D).global_position
	return center + Vector3(0.0, 1.0, 0.0)


## Cámara para un objetivo dentro del recinto que contiene `center` (misma regla que las vistas de sala).
func _room_camera(center: Vector3, target: Vector3) -> Vector3:
	var code := _code_at(center)
	if code == "":
		return center
	return _interior_spot(code, target)


## Vista de un objeto de la escena por su nombre (panel de breakers, circuito lógico, opcional): cámara en la sala.
func _object_view(file_name: String, node_name: String, anchor_of_node: bool) -> void:
	var node := _main.find_child(node_name, true, false) as Node3D
	if node == null:
		print("AVISO - no existe el nodo %s para la captura %s" % [node_name, file_name])
		return
	var origin := node.global_position
	if anchor_of_node: # una misión opcional está en el origen; su pieza E es el punto que se mira
		var pts := node.find_children("*", "Interactable", true, false)
		if pts.is_empty():
			print("AVISO - la misión %s no tiene pieza para la captura %s" % [node_name, file_name])
			return
		origin = (pts[0] as Node3D).global_position
	await _frame_view(file_name, origin + Vector3(0.0, 0.9, 0.0)) ## a la altura del pecho: un panel, una pizarra o una puerta


## Encuadra `target` desde un punto caminable de su recinto; guarda la foto.
func _frame_view(file_name: String, target: Vector3) -> void:
	var center: Vector3 = _main._walkable(target)
	var cam := _room_camera(center, target)
	print("CAPTURA %s: objetivo %s, camara %s, distancia %.2f m" % [file_name, str(target), str(cam), _flat(cam, target)])
	await _pose(cam, target - cam)
	await _shot(file_name)


## Puerta de servicio abierta (GDD 6.11): con la llave final y dentro de su tramo (12:00 a. m.); la hoja gira y el aviso dice la hora.
func _door_view() -> void:
	var door := _main.find_child("PuertaServicio", true, false) as Node3D
	if door == null:
		print("AVISO - no existe la puerta de servicio para la captura")
		return
	Game.give_key(Game.FINAL_KEY)
	Game.game_minutes = 120.0
	await _frame_view("puerta_servicio", door.global_position + Vector3(0.0, 1.0, 0.0))


## Pone al estudiante en `walk` (punto caminable) mirando en la dirección `look`, a la altura de ojos.
func _pose(walk: Vector3, look: Vector3) -> void:
	var flat := Vector3(look.x, 0.0, look.z)
	if flat.length() < 0.001:
		flat = Vector3.FORWARD
	flat = flat.normalized()
	var floor_y := walk.y - 1.0
	_student.global_position = Vector3(walk.x, floor_y + 0.9, walk.z)
	_student.velocity = Vector3.ZERO
	_student.rotation.y = atan2(-flat.x, -flat.z)
	_student.camera.rotation.x = 0.0
	await _settle()
	print("ALTURA ojos sobre el piso: %.2f m (cámara %.2f, piso %.2f)" % [_student.camera.global_position.y - floor_y, _student.camera.global_position.y, floor_y])


func _settle() -> void:
	for i in SETTLE_FRAMES:
		await get_tree().process_frame


## Guarda el cuadro que acaba de dibujarse.
func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := "%s/%s.png" % [OUT_DIR, file_name]
	image.save_png(path)
	_saved.append(path)


func _room_index_near(center: Vector3) -> int:
	for i in _main.ROUTE_ROOM_KINDS.size():
		var w: Vector3 = _main._walkable(_main._demo_pos(_main.ROUTE_ROOM_KINDS[i][0]))
		if _flat(w, center) < 0.01:
			return i
	return -1


## true si no hay ningún muro (capa 1) entre a y b.
func _clear_line(a: Vector3, b: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = _main.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(a, b, 1)
	return space.intersect_ray(query).is_empty()


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
