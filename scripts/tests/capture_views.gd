extends Node
## Capturas de verificación visual (D5, GDD 15; prompt D5). Corre CON ventana, no en headless:
##   DISPLAY=:1 godot --path . res://scenes/tests/capture_views.tscn
## Cada vista pone al estudiante en una pose fija, espera unos cuadros y guarda el cuadro completo en
## user://capturas/<nombre>.png. Imprime la altura de la cámara sobre el piso para comprobar la altura de ojos.

const MAIN := preload("res://scenes/main.tscn")
const OUT_DIR := "user://capturas"
const SETTLE_FRAMES := 30
const VIEW_BACK_M := 3.0 ## la cámara de cada sala queda a 3 m del centro, del lado contrario a la pizarra
const GHOST_VIEW_M := 8.0 ## distancia del fantasma en la captura de oscuridad (C2)
## Salas de la ruta: [nombre de archivo, paso de main.gd que marca su centro].
const ROOMS := [
	["sala_estudio", "p3_sala_estudio_llave"],
	["lab_fisica_c4", "p3_laboratorio_herramienta"],
	["caec", "p4_secretaria_herramienta"],
	["lab_sistemas", "p2_coordinacion_herramienta"],
	["planta_baja", "p1_aula_herramienta"],
	["deposito", "subsuelo_almacen_herramienta"],
]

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

	for room in ROOMS:
		await _room_view(room[0], room[1])
	await _corridor_view()
	await _ghost_dark_view()
	await _phone_view()
	await _object_view("tablero_breakers", "p2_coordinacion_herramienta_panel", false)
	await _object_view("circuito_logica", "CircuitoPizarra", false)
	await _object_view("opcional_examen", "Opcional_opc_p1_examen_hall", true)
	await _door_view()

	print("CAPTURAS guardadas: %s" % ", ".join(_saved))
	get_tree().quit(0)


## Vista de sala: desde un punto a VIEW_BACK_M del centro, con línea de visión libre a la pizarra (si la sala
## tiene una) o al centro, mirando hacia ese punto.
func _room_view(file_name: String, step_id: String) -> void:
	var center: Vector3 = _main._walkable(_main._demo_pos(step_id))
	var target := _target_of(center)
	var cam := _room_camera(center, target)
	await _pose(cam, target - cam)
	await _shot(file_name)


## Punto de la sala a mirar: la pizarra de la sala si la tiene (a 1.5 m de altura), o su centro.
func _target_of(center: Vector3) -> Vector3:
	var index := _room_index_near(center)
	for board in _main.find_children("Pizarra_*", "Node3D", true, false):
		if int(board.get_meta("sala", -2)) == index:
			return (board as Node3D).global_position
	return center + Vector3(0.0, 1.0, 0.0)


## true si el punto está a menos de 1.8 m de una pieza de misión: su luz de cerca quema la imagen.
func _on_marker(point: Vector3) -> bool:
	for node in _main.find_children("*", "Interactable", true, false):
		if _flat(point, (node as Node3D).global_position) < 1.8:
			return true
	return false


## Punto de cámara dentro de la sala: caminable a 3 o 4.5 m del centro, con línea de visión libre hasta `target`,
## lejos de las marcas de misión, y el que más muebles deja a la vista (dentro de un cono de unos 37° hacia `target`).
func _room_camera(center: Vector3, target: Vector3) -> Vector3:
	var best := center
	var best_score := -1.0
	for radius in [VIEW_BACK_M, 4.5]:
		for k in 16:
			var angle := TAU * float(k) / 16.0
			var dir := Vector3(cos(angle), 0.0, sin(angle))
			var cand: Vector3 = _main._walkable(center + dir * radius)
			if absf(_flat(cand, center) - radius) > 1.0 or absf(cand.y - center.y) > 0.3:
				continue
			if not _clear_line(cand + Vector3(0, 1.6, 0), target) or _on_marker(cand):
				continue
			var score := float(_furniture_in_view(cand, target - cand)) + 0.01 * _flat(cand, target)
			if score > best_score:
				best_score = score
				best = cand
	return best


## Muebles a la vista desde `cand` mirando en `look`: a menos de 8 m y dentro de un cono de unos 37°.
func _furniture_in_view(cand: Vector3, look: Vector3) -> int:
	var flat_look := Vector3(look.x, 0.0, look.z).normalized()
	var n := 0
	for node in _main.find_children("Mueble_*", "StaticBody3D", true, false):
		var v := (node as Node3D).global_position - cand
		v.y = 0.0
		var d := v.length()
		if d > 1.5 and d < 8.0 and v.normalized().dot(flat_look) > 0.8:
			n += 1
	return n


## Pasillo: un punto a un tercio del camino entre la sala de estudio y el laboratorio C4, mirando hacia adelante.
func _corridor_view() -> void:
	var nav: RID = _main.get_world_3d().navigation_map
	var a: Vector3 = _main._walkable(_main._demo_pos("p3_sala_estudio_llave"))
	var b: Vector3 = _main._walkable(_main._demo_pos("p3_laboratorio_herramienta"))
	var path: PackedVector3Array = NavigationServer3D.map_get_path(nav, a, b, true)
	var i := maxi(1, path.size() / 3)
	var look: Vector3 = path[mini(i + 3, path.size() - 1)] - path[i]
	await _pose(path[i], look)
	await _shot("pasillo")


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


## Vista de un objeto de la escena por su nombre (panel de breakers, circuito lógico, opcional): cámara a 3 o 4.5 m con línea de visión libre.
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


## Encuadra `target` desde un punto caminable cercano a él, a 3 o 4.5 m, con línea de visión libre; guarda la foto.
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
