extends Node
## Prueba de opciones y accesibilidad (D3, GDD 11). Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_opciones.tscn
## Comprueba: la sensibilidad se limita a 0.001-0.005; cambiar una opción, guardarla en ConfigFile, recargarla
## da el mismo valor; el volumen general llega al bus Master; el menú de opciones tiene sus controles; el
## susurro del fantasma muestra su subtítulo solo si está activado.

const MAIN := preload("res://scenes/main.tscn")
const CHANGED := {"sens": 0.004, "vol": 0.5, "flicker": true, "subs": false}

var _failures := 0


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	# Límites de la sensibilidad.
	_check(is_equal_approx(OptionsStore.clamp_sensitivity(0.9), 0.005), "una sensibilidad de 0.9 se limita a 0.005")
	_check(is_equal_approx(OptionsStore.clamp_sensitivity(0.0), 0.001), "una sensibilidad de 0 se sube a 0.001")
	_check(is_equal_approx(OptionsStore.clamp_sensitivity(0.003), 0.003), "una sensibilidad de 0.003 no cambia")

	# Guardar, recargar y obtener el mismo valor.
	var path := "user://test_opciones_%d.cfg" % randi()
	_set_defaults()
	Game.mouse_sensitivity = CHANGED["sens"]
	Game.master_volume = CHANGED["vol"]
	Game.reduce_flicker = CHANGED["flicker"]
	Game.subtitles = CHANGED["subs"]
	_check(OptionsStore.save_file(path) == OK, "las opciones se guardan en ConfigFile")
	_set_defaults()
	_check(OptionsStore.load_file(path), "las opciones se cargan del archivo guardado")
	_check(is_equal_approx(Game.mouse_sensitivity, CHANGED["sens"]), "la sensibilidad sobrevive a guardar y recargar (%.4f)" % Game.mouse_sensitivity)
	_check(is_equal_approx(Game.master_volume, CHANGED["vol"]), "el volumen general sobrevive a guardar y recargar (%.2f)" % Game.master_volume)
	_check(Game.reduce_flicker == CHANGED["flicker"], "reducir parpadeos sobrevive a guardar y recargar")
	_check(Game.subtitles == CHANGED["subs"], "los subtítulos sobreviven a guardar y recargar")
	var cfg := ConfigFile.new()
	_check(cfg.load(path) == OK and is_equal_approx(float(cfg.get_value("opciones", "sensibilidad_raton", 0.0)), CHANGED["sens"]), "el archivo tiene la sección [opciones] con la sensibilidad")

	# Sin archivo: no carga y deja los valores por defecto.
	_set_defaults()
	_check(not OptionsStore.load_file("user://no_existe_%d.cfg" % randi()), "sin archivo, load_file no carga nada")
	_check(is_equal_approx(Game.mouse_sensitivity, Game.DEFAULT_MOUSE_SENSITIVITY), "sin archivo queda la sensibilidad por defecto")

	# El volumen general llega al bus Master.
	Game.master_volume = 0.5
	OptionsStore.apply()
	var bus := AudioServer.get_bus_index("Master")
	_check(is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(0.5)), "el volumen 50 %% se aplica al bus Master (%.2f dB)" % AudioServer.get_bus_volume_db(bus))
	_set_defaults()
	OptionsStore.apply()

	# Menú de opciones: desde el menú principal, con sus controles y el botón Volver.
	var menu := Menu.new()
	add_child(menu)
	menu.show_main_menu()
	await get_tree().process_frame
	_press(menu, "Opciones")
	await get_tree().process_frame
	var sliders := menu.find_children("*", "HSlider", true, false).size()
	var checks := menu.find_children("*", "CheckBox", true, false).size()
	_check(sliders == 2, "el menú de opciones tiene 2 deslizadores: sensibilidad y volumen (%d)" % sliders)
	_check(checks == 2, "el menú de opciones tiene 2 casillas: reducir parpadeos y subtítulos (%d)" % checks)
	_check(_has_button(menu, "Volver"), "el menú de opciones tiene el botón Volver")
	menu.queue_free()

	# Subtítulo del susurro: aparece solo con la opción activada.
	var main := MAIN.instantiate()
	add_child(main)
	for i in 240:
		await get_tree().physics_frame
	var ghost = main.get("ghost")
	var hud = main.get("hud")
	Game.subtitles = true
	ghost.state = Ghost.State.VIGILIA
	ghost.whisper_left = 0.0
	ghost._update_voice(0.0)
	_check(hud.subtitle_text().contains("(susurro)"), "con subtítulos activados, el susurro muestra su texto (\"%s\")" % hud.subtitle_text())
	Game.subtitles = false
	hud.show_subtitle("")
	ghost.whisper_left = 0.0
	ghost._update_voice(0.0)
	_check(hud.subtitle_text() == "", "con subtítulos desactivados, el susurro no muestra texto")

	# Limpieza del archivo de prueba (creado por esta prueba en user://).
	DirAccess.remove_absolute(path)
	_set_defaults()
	_finish()


func _set_defaults() -> void:
	Game.mouse_sensitivity = Game.DEFAULT_MOUSE_SENSITIVITY
	Game.master_volume = 1.0
	Game.reduce_flicker = false
	Game.subtitles = true


func _press(root: Node, text: String) -> void:
	for b in root.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return


func _has_button(root: Node, text: String) -> bool:
	for b in root.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			return true
	return false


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
