extends Node
## Prueba de la narrativa (T1, GDD 6.10, 7, 8.1, 8.2 y 11). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_narrativa.tscn
## Comprueba en la partida real: la introducción aparece al pulsar Jugar, se avanza con Espacio, se salta con Esc y
## mientras dura no hay control ni pausa; hay al menos una nota legible por piso de la ruta y su texto aparece en el
## HUD; la leyenda "Falta un dato" está completa entre las notas; las pantallas de victoria, derrota y muerte muestran
## su texto narrativo; y el objetivo del HUD usa los nombres de sala del GDD (sala de investigación, Aula 01).

const MAIN := preload("res://scenes/main.tscn")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 900 ## cuadros máximos para esperar un evento (~15 s)
const NOTE_GROUP := "notas" ## grupo de las notas de la historia (scripts/narrative/note.gd)
## Alturas de piso de la ruta (GDD 8.2) del edificio real (building_builder level_y, como test_smoke): piso = altura de la nota - 0.6 m.
const ROUTE_FLOORS := {"piso 3": 10.5, "piso 4": 14.0, "piso 2": 7.0, "piso 1": 3.5, "sótano": 0.0}
const FLOOR_TOL_M := 0.5

var _failures := 0
var _student: Student ## estudiante de la partida de la prueba de notas


func _ready() -> void:
	await _intro_flow()
	await _notes_flow()
	await _endings_flow()
	_finish()


## Intro (GDD 7): tras Jugar aparece la premisa; Espacio avanza; Esc salta; sin control ni pausa durante ella.
func _intro_flow() -> void:
	Game.show_menu_on_load = true
	Game.reset()
	var main := MAIN.instantiate()
	add_child(main)
	await _frames(5)
	var menu = main.get("menu")
	var play := _find_button(menu, "Jugar")
	_check(play != null, "el menú principal tiene el botón Jugar")
	if play == null:
		await _discard(main)
		return
	play.pressed.emit()
	await _frames(3)

	var intro = main.get("_intro")
	var playing := _intro_playing(main)
	_check(playing, "tras pulsar Jugar aparece la introducción")
	_check(playing and _call_str(intro, "current_text").contains("10:00 p. m."), "la primera pantalla da la premisa de la noche (10:00 p. m.)")

	await _wait_until(func() -> bool: return main.get("student") != null)
	await _frames(SETTLE_FRAMES)
	var student = main.get("student")
	_check(student != null and student.input_locked, "durante la introducción el estudiante no tiene control")

	var before := _call_str(intro, "current_text")
	await _press("ui_accept")
	var after := _call_str(intro, "current_text")
	_check(_intro_playing(main) and after != before, "Espacio pasa a la pantalla siguiente de la introducción")

	await _press("ui_cancel")
	_check(not _intro_playing(main) and intro != null, "Esc salta la introducción")
	await _frames(3)
	_check(student != null and not student.input_locked, "al saltar la introducción el estudiante recupera el control")
	_check(not main.get_tree().paused, "Esc durante la introducción no abre la pausa")

	await _discard(main)


## Notas (GDD 7, 8.2): una nota legible por piso de la ruta, con su texto en el HUD; leyenda completa; objetivo con nombres del GDD.
func _notes_flow() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0 ## 00:00 a. m.: el fantasma ya está activo (GDD 5)
	var main := MAIN.instantiate()
	add_child(main)
	await _wait_until(func() -> bool: return main.get("hud") != null and main.get("_missions").size() == 6 and main.get("student") != null)
	await _frames(SETTLE_FRAMES)
	var student = main.get("student")
	_student = student
	var hud = main.get("hud")

	var notes: Array = get_tree().get_nodes_in_group(NOTE_GROUP)
	var all_text := ""
	for note in notes:
		all_text += str(note.get("note_body")) + "\n"
	for floor_name in ROUTE_FLOORS.keys():
		var floor_y: float = ROUTE_FLOORS[floor_name]
		var on_floor: Array = []
		for note in notes:
			if absf((note as Node3D).global_position.y - 0.6 - floor_y) < FLOOR_TOL_M:
				on_floor.append(note)
		_check(on_floor.size() >= 1, "hay al menos una nota legible en el %s de la ruta (hay %d)" % [floor_name, on_floor.size()])
		if on_floor.is_empty():
			continue
		var note = on_floor[0]
		_check(str(note.get("prompt")).contains("[E]"), "la nota del %s se lee con E (su aviso es «%s»)" % [floor_name, str(note.get("prompt"))])
		await _go((note as Node3D).global_position)
		note.interact(student)
		await _frames(3)
		var body := str(note.get("note_body"))
		var shown := _call_str(hud, "reading_text")
		_check(body != "" and shown == body, "leer la nota del %s muestra su texto en el HUD" % floor_name)
		await _press("ui_cancel")
		_check(not _call_bool(hud, "is_reading"), "Esc cierra la nota del %s y devuelve el control" % floor_name)

	_check(all_text.contains("Falta un dato") and all_text.contains("Vuelvo en 5 minutos"), "las notas cuentan la leyenda «Falta un dato» con «Vuelvo en 5 minutos»")

	var objective := _objective_text(main)
	_check(objective.to_lower().contains("sala de trabajo para estudiantes"), "el objetivo inicial nombra la Sala de Trabajo para estudiantes del edificio (hay «%s»)" % objective)
	for step_id in ["p3_sala_estudio_llave", "p3_laboratorio_herramienta", "p4_secretaria_herramienta", "p2_coordinacion_herramienta"]:
		Game.complete_step(step_id)
	await _frames(3)
	objective = _objective_text(main)
	_check(objective.to_lower().contains("aula 01"), "el objetivo del paso 5 nombra el Aula 01 del edificio (hay «%s»)" % objective)

	await _discard(main)


## Finales (GDD 6.10, 11): victoria, derrota a las 3:00 a. m. y muerte muestran su texto narrativo.
func _endings_flow() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	var main := MAIN.instantiate()
	add_child(main)
	await _wait_until(func() -> bool: return main.get("student") != null and main.get("_missions").size() == 6)
	await _frames(SETTLE_FRAMES)
	Game.night_ended.emit(true)
	await _frames(3)
	_check(_has_text(main.get("menu"), "sigue cerrada desde dentro"), "la pantalla de victoria muestra el final narrativo")
	_check(_find_button(main.get("menu"), "Reintentar") != null and _find_button(main.get("menu"), "Menú principal") != null, "la pantalla de victoria conserva Reintentar y Menú principal")
	await _discard(main)

	Game.reset()
	Game.game_minutes = 299.9 ## a 3:00 a. m. el reloj de Game da por perdida la noche
	main = MAIN.instantiate()
	add_child(main)
	await _wait_until(func() -> bool: return main.get("student") != null and main.get("_missions").size() == 6)
	var defeat := await _wait_until(func() -> bool: return _has_text(main.get("menu"), "Ahora te toca a ti quedarte"))
	_check(defeat, "a las 3:00 a. m. la pantalla de derrota muestra el final narrativo")
	await _discard(main)

	Game.reset()
	Game.game_minutes = 120.0
	main = MAIN.instantiate()
	add_child(main)
	await _wait_until(func() -> bool: return main.get("student") != null and main.get("_missions").size() == 6)
	await _frames(SETTLE_FRAMES)
	Game.on_player_died()
	var death := await _wait_until(func() -> bool: return _has_text(main, "Despiertas en la última zona segura", true), 600)
	_check(death, "la pantalla de muerte (fundido y texto corto) muestra el texto narrativo")
	await _discard(main)


## Libera la partida y deja un cuadro de margen antes de la siguiente.
func _discard(main: Node) -> void:
	main.queue_free()
	await _frames(5)


func _intro_playing(main: Node) -> bool:
	var intro = main.get("_intro")
	return intro != null and intro.has_method("is_playing") and intro.is_playing()


func _objective_text(main: Node) -> String:
	var hud = main.get("hud")
	if hud == null:
		return ""
	var label := hud.get("_objective") as Label
	return label.text if label != null else ""


func _find_button(root: Node, text: String) -> Button:
	if root == null:
		return null
	for node in root.find_children("*", "Button", true, false):
		if (node as Button).text == text:
			return node as Button
	return null


## true si algún Label bajo root contiene el texto (y, con visible_only, se ve en pantalla).
func _has_text(root: Node, snippet: String, visible_only := false) -> bool:
	if root == null:
		return false
	for node in root.find_children("*", "Label", true, false):
		var label := node as Label
		if label.text.contains(snippet) and (not visible_only or label.is_visible_in_tree()):
			return true
	return false


func _call_str(obj: Object, method: String) -> String:
	if obj == null or not obj.has_method(method):
		return ""
	return str(obj.call(method))


func _call_bool(obj: Object, method: String) -> bool:
	if obj == null or not obj.has_method(method):
		return false
	return bool(obj.call(method))


## Pulsa una acción de entrada (Espacio = ui_accept, E = interact, Esc = ui_cancel) y deja pasar dos cuadros.
func _press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	await get_tree().process_frame


## Teletransporta al estudiante junto a un punto y espera a que caiga sobre el piso.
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
	print("%s - %s" % ["ok   " if ok else "FAIL ", text])
	if not ok:
		_failures += 1


func _finish() -> void:
	if _failures == 0:
		print("RESULTADO: OK")
		get_tree().quit(0)
	else:
		print("RESULTADO: FALLO (%d)" % _failures)
		get_tree().quit(1)
