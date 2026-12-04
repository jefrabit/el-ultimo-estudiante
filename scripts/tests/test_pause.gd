extends Node
## Prueba del menú de pausa (D1, GDD 11). Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_pause.tscn
## Comprueba: Esc abre la pausa (árbol pausado, ratón visible), el reloj de la noche no avanza en pausa,
## Continuar reanuda y captura el ratón, Esc con un panel abierto cierra el panel sin pausar, y el menú
## tiene Continuar, Reiniciar, Opciones y Menú principal.

const MAIN := preload("res://scenes/main.tscn")
const PAUSE_BUTTONS := ["Continuar", "Reiniciar", "Opciones", "Menú principal"]

var _failures := 0


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	var main := MAIN.instantiate()
	add_child(main)
	for i in 300:
		await get_tree().physics_frame

	var hud = main.get("hud")
	var pause = main.get("_pause")
	_check(pause != null, "main.gd crea el menú de pausa (_pause)")
	if pause == null:
		_finish()
		return

	# Esc abre la pausa: árbol pausado, ratón visible, menú visible.
	await _press_esc()
	_check(get_tree().paused, "Esc abre la pausa (árbol pausado)")
	# Headless no cambia el cursor real (Input.mouse_mode se queda en VISIBLE): se comprueba el modo pedido.
	_check(pause.requested_mouse == Input.MOUSE_MODE_VISIBLE, "en pausa el ratón se pide visible")
	_check((pause as CanvasLayer).visible, "el menú de pausa se ve")

	var labels: Array[String] = []
	for b in pause.find_children("*", "Button", true, false):
		labels.append((b as Button).text)
	_check(labels == PAUSE_BUTTONS, "el menú de pausa tiene %s (tiene %s)" % [str(PAUSE_BUTTONS), str(labels)])

	# El reloj de la noche no avanza mientras está en pausa.
	var frozen_at := Game.game_minutes
	for i in 120:
		await get_tree().physics_frame
	_check(Game.game_minutes == frozen_at, "en pausa Game.game_minutes no avanza (%.4f -> %.4f)" % [frozen_at, Game.game_minutes])

	# Continuar reanuda, captura el ratón y el reloj vuelve a correr.
	_press_button(pause, "Continuar")
	await get_tree().process_frame
	_check(not get_tree().paused, "Continuar quita la pausa")
	_check(pause.requested_mouse == Input.MOUSE_MODE_CAPTURED, "Continuar vuelve a pedir el ratón capturado")
	for i in 60:
		await get_tree().physics_frame
	_check(Game.game_minutes > frozen_at, "tras Continuar el reloj vuelve a avanzar")

	# Esc con un panel abierto cierra el panel y no abre la pausa.
	hud.ask_code()
	await get_tree().process_frame
	await _press_esc()
	_check(not get_tree().paused, "Esc con el panel de código abierto no abre la pausa")
	var panel_open: bool = hud.is_panel_open() if hud.has_method("is_panel_open") else true
	_check(not panel_open, "Esc cierra el panel de código abierto")
	_check(not main.student.input_locked, "al cerrar el panel el estudiante vuelve a moverse")

	# Esc de nuevo (sin panel) abre la pausa; Esc la cierra.
	await _press_esc()
	_check(get_tree().paused, "Esc sin panel abre la pausa otra vez")
	await _press_esc()
	_check(not get_tree().paused, "Esc con la pausa abierta la cierra")
	_check(pause.requested_mouse == Input.MOUSE_MODE_CAPTURED, "al cerrar la pausa se pide el ratón capturado")
	_finish()


func _press_esc() -> void:
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	await get_tree().process_frame


func _press_button(root: Node, text: String) -> void:
	for b in root.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	_check(false, "existe el botón '%s'" % text)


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
