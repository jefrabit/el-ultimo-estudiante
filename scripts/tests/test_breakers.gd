extends Node
## Panel de breakers del data center (S9; GDD 6.8 ruta de tiempo, 8.2 paso 4; mobiliario-y-misiones T2 y S4.6).
## Un solo panel pegado a la pared reemplaza los interruptores sueltos. El esquema pegado al panel dice qué circuitos
## encender; el jugador lo deduce y escribe el estado de los 4 breakers (1 arriba, 0 abajo) con la entrada del panel.
## Ejecutar desde juego/:  godot --headless res://scenes/tests/test_breakers.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se leen con call()/get() para que una prueba en
## rojo falle con un mensaje, no con un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const BREAKER_SCRIPT := "res://scripts/missions/breaker_panel.gd"
const STEP := "p2_coordinacion_herramienta"
const NEXT_STEP := "p1_aula_herramienta"
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 1200

var _failures := 0
var _main: Node3D
var _student: Student


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	Game.tools_collected = 1
	Game.difficulty = Game.Difficulty.NORMAL
	_test_pure_rules()
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.hud != null and _main._missions.size() == 6)
	_check(ready_ok, "la partida arranca con sus 6 misiones")
	if ready_ok:
		_student = _main.student
		await _frames(SETTLE_FRAMES)
		await _test_panel_in_world()
		await _test_panel_interaction()
	_finish()


## Lógica pura: el esquema deduce el patrón, la entrada se compara entera y la ventana de 45 s vence.
func _test_pure_rules() -> void:
	print("Panel de breakers: esquema y ventana (lógica pura)")
	var script: Script = load(BREAKER_SCRIPT) as Script
	_check(script != null, "existe el panel de breakers (breaker_panel.gd)")
	if script == null:
		return
	_check(bool(script.call("is_prime", 2)) and bool(script.call("is_prime", 3)) and not bool(script.call("is_prime", 1)) and not bool(script.call("is_prime", 4)), "el esquema usa números primos (2 y 3 sí; 1 y 4 no)")
	_check(str(script.call("target_pattern", 4)) == "0110", "el esquema deduce 0110 para 4 breakers (%s)" % str(script.call("target_pattern", 4)))
	_check(bool(script.call("pattern_ok", " 0110 ", "0110")), "la entrada se compara ignorando espacios de los extremos")
	_check(not bool(script.call("pattern_ok", "1111", "0110")), "1111 no es el patrón del esquema")
	_check(not bool(script.call("pattern_ok", "011", "0110")), "una entrada de 3 dígitos no es el patrón")
	_check(not bool(script.call("pattern_ok", "01a0", "0110")), "un carácter que no es 0 ni 1 no es el patrón")
	var window: Object = script.new() as Object
	window.call("open_window")
	_check(bool(window.call("is_running")), "abrir el panel abre la ventana")
	_check(not bool(window.call("tick", 30.0)) and bool(window.call("is_running")), "a los 30 s la ventana sigue abierta")
	_check(bool(window.call("tick", 16.0)) and not bool(window.call("is_running")), "a los 46 s la ventana vence y se cierra")


## La mesa es un solo panel pegado a la pared de la sala del data center, con su esquema a la vista.
func _test_panel_in_world() -> void:
	print("Panel de breakers: una sola pieza pegada a la pared, con su esquema")
	var m: Object = _mission(STEP)
	_check(m != null, "la misión del data center existe")
	if m == null:
		return
	var parts: Array = m.get("parts")
	_check(parts.size() == 1, "el data center tiene un solo panel (piezas: %d)" % parts.size())
	if parts.size() != 1:
		return
	var panel := parts[0] as Node3D
	var room: Vector3 = _main._walkable(_main._demo_pos(STEP))
	var d := Vector2(panel.global_position.x - room.x, panel.global_position.z - room.z).length()
	_check(d <= 4.5, "el panel está en la sala del paso (%.2f m del punto de la ruta)" % d)
	var body_center := _body_center(panel)
	var gap := _gap_behind(panel)
	_check(gap >= 0.0 and gap <= 0.12, "el panel está pegado a la pared (hueco %.2f m)" % gap)
	var labels := panel.find_children("*", "Label3D", true, false)
	_check(labels.size() >= 1, "el panel lleva un esquema en texto (Label3D)")
	if labels.size() >= 1:
		var text := str((labels[0] as Label3D).text)
		_check(text.contains("primo"), "el esquema del panel dice la regla (%s)" % text.replace("\n", " / "))
		_check(str(m.call("target_pattern")) == "0110", "el patrón objetivo es 0110 (%s)" % str(m.call("target_pattern")))
	var floor_y: float = room.y - 1.0
	var h := body_center.y - floor_y
	_check(h >= 0.9 and h <= 1.8, "el panel queda a altura de la vista (%.2f m del piso)" % h)


## Interacción pública: E abre la entrada; un patrón equivocado no completa; el correcto completa el paso.
func _test_panel_interaction() -> void:
	print("Panel de breakers: E abre la entrada; solo el patrón correcto completa el paso")
	_advance_to(STEP)
	var m: Object = _mission(STEP)
	if m == null or (m.get("parts") as Array).size() != 1:
		_check(false, "el panel del data center existe para interactuar")
		return
	var panel := (m.get("parts") as Array)[0] as Interactable
	await _go(panel.global_position)
	_check(Game.next_step_id() == STEP, "el data center es el paso actual")

	panel.interact(_student)
	_check(bool(m.call("is_open")), "E sobre el panel abre la entrada de breakers")
	_main.hud.text_answered.emit("1111")
	_check(Game.next_step_id() == STEP, "un patrón equivocado (1111) no completa el paso")
	_check(bool(m.call("is_open")), "tras un patrón equivocado el panel sigue abierto")
	_main.hud.text_answered.emit("011")
	_check(Game.next_step_id() == STEP, "una entrada incompleta (011) no completa el paso")

	m._process(46.0) ## la ventana de 45 s vence sin patrón correcto
	_check(not bool(m.call("is_open")), "a los 45 s el panel se cierra sin completar")
	_check(Game.next_step_id() == STEP, "al vencer la ventana el paso sigue pendiente")

	panel.interact(_student)
	_check(bool(m.call("is_open")), "E vuelve a abrir el panel tras vencer la ventana")
	_main.hud.text_answered.emit("0110")
	_check(Game.next_step_id() == NEXT_STEP, "el patrón correcto (0110) completa el data center")
	_check(not bool(m.call("is_open")), "al completar el paso el panel se cierra")


## Lleva la ruta hasta el paso dado completando los anteriores y entrega la llave que el paso necesita.
func _advance_to(step_id: String) -> void:
	Game.give_key(Game.DEAN_KEY)
	while Game.next_step_id() != "" and Game.next_step_id() != step_id:
		Game.complete_step(Game.next_step_id())


## Centro del cuerpo del panel (su colisión) en el mundo. La pieza puede estar en el piso frente a la pared.
func _body_center(panel: Node3D) -> Vector3:
	var col := _first_child_of(panel, "CollisionShape3D") as CollisionShape3D
	if col == null:
		return panel.global_position
	return panel.to_global(col.position)


## Distancia desde el centro del cuerpo del panel hasta la pared que tiene detrás (-Z local), o -1 si no hay pared.
func _gap_behind(panel: Node3D) -> float:
	var col := _first_child_of(panel, "CollisionShape3D") as CollisionShape3D
	if col == null or not (col.shape is BoxShape3D):
		return -1.0
	var depth := (col.shape as BoxShape3D).size.z
	var back := -panel.global_transform.basis.z
	var from := _body_center(panel)
	var to := from + back * (depth * 0.5 + 0.5)
	var excluded: Array[RID] = [panel.get_rid()]
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, excluded)
	var hit := _main.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return -1.0
	var normal: Vector3 = hit["normal"]
	if normal.dot(-back) < 0.9:
		return -1.0
	return from.distance_to(hit["position"]) - depth * 0.5


func _first_child_of(node: Node, type_name: String) -> Node:
	for child in node.get_children():
		if child.is_class(type_name):
			return child
	return null


func _mission(step_id: String) -> Object:
	for m in _main._missions:
		if m.step_id == step_id:
			return m
	return null


func _go(pos: Vector3) -> void:
	_student.global_position = pos + Vector3(0, 1.0, 0)
	_student.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


func _wait_until(cond: Callable, max_frames: int = WAIT_LIMIT) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _check(ok: bool, text: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		_failures += 1


func _finish() -> void:
	if _failures == 0:
		print("RESULTADO: OK")
		get_tree().quit(0)
	else:
		print("RESULTADO: FALLO (%d)" % _failures)
		get_tree().quit(1)
