extends Node
## Prueba de partida completa (A1, GDD 8.2): resuelve los 8 pasos en orden con la API pública de cada
## misión, sin llamar a Game.complete_step directamente, y comprueba que la noche termina en victoria.
## Ejecutar desde juego/:  godot --headless res://scenes/tests/test_full_run.tscn

const MAIN := preload("res://scenes/main.tscn")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 1200 ## cuadros máximos para esperar un evento (~20 s)

var _failures := 0
var _night_ended := false
var _victory := false
var _main: Node3D
var _student: Student


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0 ## 00:00 a. m.: el fantasma ya está activo (GDD 5)
	Game.night_ended.connect(_on_night_ended)
	_main = MAIN.instantiate()
	add_child(_main)
	await _run()
	_finish()


func _run() -> void:
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.hud != null and _main._missions.size() == 6)
	_check(ready_ok, "la partida arranca con sus 6 misiones")
	if not ready_ok:
		return
	_student = _main.student
	await _frames(SETTLE_FRAMES)

	var before := Game.completed_steps.size()
	var early := Game.complete_step("p1_hall_salida")
	_check(not early and Game.completed_steps.size() == before, "un paso fuera de orden no se completa")

	await _solve_search_study()
	if not _step_done("p3_sala_estudio_llave"):
		return
	await _solve_lab_puzzle()
	if not _step_done("p3_laboratorio_herramienta"):
		return
	await _solve_sneak()
	if not _step_done("p4_secretaria_herramienta"):
		return
	await _solve_switches()
	if not _step_done("p2_coordinacion_herramienta"):
		return
	await _solve_whiteboard()
	if not _step_done("p1_aula_herramienta"):
		return
	await _solve_storage()
	if not _step_done("subsuelo_almacen_herramienta"):
		return
	await _solve_code()
	if not _step_done("p3_pizarra_codigo"):
		return
	await _solve_final_key()
	await _solve_exit()
	await _wait_until(func() -> bool: return _night_ended)

	_check(_night_ended and _victory, "Game.night_ended emite true (victoria)")
	_check(Game.tools_collected == Game.TOOLS_REQUIRED, "Game.tools_collected == 5 (hay %d)" % Game.tools_collected)
	_check(Game.completed_steps.size() == 8, "Game.completed_steps.size() == 8 (hay %d)" % Game.completed_steps.size())


## Paso 1 (S4.1): búsqueda de la tarjeta entre 4 puntos; el objeto da un post-it con la clave. La terminal de la sala la pide
## y entrega la llave del laboratorio.
func _solve_search_study() -> void:
	var m := _mission("p3_sala_estudio_llave") as SearchMission
	await _go(m.parts[m.target].global_position)
	m.start_search(m.target, false)
	m.finish_search(m.target)
	var terminal: Interactable = _main._anchor("p3_sala_estudio_llave")
	await _go(terminal.global_position)
	terminal.interact(_student)
	m.answer_password(m.password)


## Paso 2 (S4.2): el programa del laboratorio; se escribe lo que imprime (la respuesta de la ronda abierta por el anclaje).
func _solve_lab_puzzle() -> void:
	var m := _mission("p3_laboratorio_herramienta") as AlgorithmMission
	var anchor: Interactable = _main._anchor("p3_laboratorio_herramienta")
	await _go(anchor.global_position)
	anchor.interact(_student)
	var program: Dictionary = m._round
	m.answer_text(str(int(program["answer"])))


## Paso 3: sigilo. Con el fantasma en VIGILIA, el estudiante llega a la marca dorada.
func _solve_sneak() -> void:
	var m := _mission("p4_secretaria_herramienta") as SneakMission
	var anchor: Interactable = _main._anchor("p4_secretaria_herramienta")
	await _go(anchor.global_position)
	var ghost: Ghost = _main.ghost
	ghost.global_position = ghost.home_position
	anchor.interact(_student)
	ghost.state = Ghost.State.VIGILIA
	await _go(m.goal())
	# S4.3: llegar a la PC no basta; E en la PC copia el archivo.
	var copy: Interactable = m.parts[0]
	await _go(copy.global_position)
	copy.interact(_student)
	await _wait_until(func() -> bool: return Game.completed_steps.has("p4_secretaria_herramienta"), 300)


## Paso 4 (S9): el panel de breakers del data center. E lo abre y se escribe el esquema deducido (circuitos de número
## primo arriba: 0110) dentro de la ventana de 45 s.
func _solve_switches() -> void:
	var m := _mission("p2_coordinacion_herramienta") as SwitchMission
	var panel: Interactable = m.parts[0]
	await _go(panel.global_position)
	panel.interact(_student)
	m.answer_pattern("0110")


## Paso 5 (S4.5): circuito de la pizarra. E en la entrada A y en la B (arriba) y E en la salida: S = 1 completa el paso.
func _solve_whiteboard() -> void:
	var m := _mission("p1_aula_herramienta") as CircuitMission
	if m == null:
		return
	await _go(m.parts[0].global_position)
	m.parts[0].interact(_student)
	await _go(m.parts[1].global_position)
	m.parts[1].interact(_student)
	await _go(m.parts[3].global_position)
	m.parts[3].interact(_student)



## Paso 6 (S4.6, GDD 8.2 paso 6): búsqueda con linterna entre cajas del almacén; la caja de la carpeta completa el paso.
func _solve_storage() -> void:
	var m := _mission("subsuelo_almacen_herramienta") as SearchMission
	if m == null:
		return
	var target: int = m.target
	await _go(m.parts[target].global_position)
	m.start_search(target, true)
	m.finish_search(target)



## Paso 7: escribir el código de 4 dígitos en la pizarra de la sala de estudio.
func _solve_code() -> void:
	var point := _main._anchor("p3_pizarra_codigo") as Interactable
	await _go(point.global_position)
	point.interact(_student)
	point.submit_code(Game.secret_code)


## Llave final (GDD 6.11, 8.2 paso 7): tras el código aparece en su sitio; el estudiante la toma con E. La salida la exige.
func _solve_final_key() -> void:
	var key := _main.find_child("LlaveFinal", true, false) as Interactable
	_check(key != null and key.visible, "tras el código aparece la llave final")
	if key == null:
		return
	await _go(key.global_position)
	key.interact(_student)
	_check(Game.has_key("final"), "la llave final se toma y queda en el inventario")


## Paso 8: salida por la puerta principal (exige las herramientas, el código y la llave final).
func _solve_exit() -> void:
	var point := _main._anchor("p1_hall_salida") as Interactable
	await _go(point.global_position)
	point.interact(_student)


func _on_night_ended(victory: bool) -> void:
	_night_ended = true
	_victory = victory


## Teletransporta al estudiante junto a un punto y espera a que caiga sobre el piso.
func _go(pos: Vector3) -> void:
	_student.global_position = pos + Vector3(0, 1.0, 0)
	_student.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


func _mission(step_id: String) -> Mission:
	for m in _main._missions:
		if m.step_id == step_id:
			return m
	return null


func _step_done(step_id: String) -> bool:
	var ok := Game.completed_steps.has(step_id)
	_check(ok, "paso %s completado" % step_id)
	return ok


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
