extends Node
## Prueba del teléfono, el pulso y la resistencia del estudiante (T5; GDD 6.1, 6.3, 6.12, 6.13, 11). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_telefono.tscn
## Batería: sin efectos sobre 50 %; entre 50 % y 10 % la pantalla tiembla y el sonido se distorsiona (más cuanto menos);
## bajo 10 % el efecto es más fuerte; «reducir parpadeos» atenúa el temblor. Registro: lista la ruta con sus salas del GDD,
## las herramientas por nombre y las llaves; la pista de la llave final depende del preset (GDD 6.12: solo Novato la da en el
## teléfono, con la sala; Normal la pone la pantalla del data center, y Pesadilla no da pista en pantalla). En Pesadilla la nota
## de la sala de investigación lleva la pista escrita.
## Resistencia: correr gasta resistencia, a 0 no se puede correr y se recupera al caminar o estar quieto.
## Las API nuevas se llaman por nombre con guarda de existencia: una API que falta da FAIL, no un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const NARRATIVA := preload("res://scripts/narrative/narrative_data.gd")
const PHONE_PATH := "res://scripts/game/phone.gd"
const PHONE_VIEW_PATH := "res://scripts/player/phone_view.gd"
const BATTERY_AUDIO_PATH := "res://scripts/audio/battery_audio.gd"
const MISSION_LOG_PATH := "res://scripts/hud/mission_log.gd"
const STUDY_STEP := "p3_sala_estudio_llave"
const STUDY_NOTE_ID := "nota_piso3_estudio"
const FINAL_SEED := 42 ## semilla fija de la partida de prueba (la sala de la pista depende de ella)
const SETTLE_FRAMES := 30
const WAIT_LIMIT := 900
const STAMINA_START := 100.0
const WALK_SPEED := 2.2 ## igual que Student.WALK_SPEED (GDD 6.1)
const RUN_SPEED := 3.6
const ROUTE_STEPS := 8

var _failures := 0


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.set("final_key_seed", FINAL_SEED)
	Game.game_minutes = 120.0
	await _check_battery_levels()
	await _check_battery_effects_live()
	_check_mission_log_pure()
	await _check_main_pesadilla()
	await _check_stamina()
	_check_endings()
	_finish()


## Intensidad del efecto por batería (6.13): 0 sobre 50 %; >0 entre 50 % y 10 %; más fuerte bajo 10 %.
func _check_battery_levels() -> void:
	print("Batería: efecto 0 sobre 50 %, temblor y distorsión entre 50 % y 10 %, más fuerte bajo 10 % (GDD 6.13)")
	var phone := _script(PHONE_PATH)
	var l100 := _num(_static(phone, "distortion_level", [100.0]))
	var l60 := _num(_static(phone, "distortion_level", [60.0]))
	var l50 := _num(_static(phone, "distortion_level", [50.0]))
	var l30 := _num(_static(phone, "distortion_level", [30.0]))
	var l10 := _num(_static(phone, "distortion_level", [10.0]))
	var l5 := _num(_static(phone, "distortion_level", [5.0]))
	var l0 := _num(_static(phone, "distortion_level", [0.0]))
	_check(l100 == 0.0 and l60 == 0.0, "sobre 50%% no hay efecto (100%%: %.2f, 60%%: %.2f)" % [l100, l60])
	_check(l50 > 0.0 and l30 > 0.0 and l10 > 0.0, "entre 50 %% y 10 %% hay efecto (50: %.2f, 30: %.2f, 10: %.2f)" % [l50, l30, l10])
	_check(l30 > l50 and l10 > l30, "el efecto crece al bajar la batería entre 50 %% y 10 %% (%.2f < %.2f < %.2f)" % [l50, l30, l10])
	_check(l5 > l10 and l0 > l5, "bajo 10 %% el efecto es más fuerte (10: %.2f, 5: %.2f, 0: %.2f)" % [l10, l5, l0])

	var view_script := _script(PHONE_VIEW_PATH)
	var full := _num(_static(view_script, "shake_amplitude_m", [l30, false]))
	var none := _num(_static(view_script, "shake_amplitude_m", [0.0, false]))
	var strong := _num(_static(view_script, "shake_amplitude_m", [l5, false]))
	var calm := _num(_static(view_script, "shake_amplitude_m", [l5, true]))
	_check(none == 0.0 and full > 0.0, "el temblor de la pantalla es 0 sin efecto y >0 con efecto (0: %.4f, 30 %%: %.4f)" % [none, full])
	_check(strong > full, "el temblor es mayor bajo 10 %% que entre 10 y 50 %% (%.4f > %.4f)" % [strong, full])
	_check(calm > 0.0 and calm < strong, "«reducir parpadeos» atenúa el temblor sin quitarlo (%.4f < %.4f)" % [calm, strong])


## Efectos en vivo: la vista del teléfono y el bus de audio siguen la batería del estudiante.
func _check_battery_effects_live() -> void:
	print("Batería en vivo: la vista del teléfono tiembla y el bus de sonido se distorsiona según la batería")
	var student = _build_student()
	add_child(student)
	await _frames(SETTLE_FRAMES)
	var phone = student.get("phone")
	var view = student.get_node("Head/Camera/PhoneView") if student.has_node("Head/Camera/PhoneView") else null
	_check(view != null, "la vista del teléfono existe bajo la cámara del estudiante")

	phone.set_value(80.0)
	await _frames(2)
	_check(_num(_call(view, "effect_level")) == 0.0 and _num(_call(view, "current_shake_m")) == 0.0, "con 80 % la pantalla no tiembla")
	var audio := _script(BATTERY_AUDIO_PATH)
	_check(not _state_on(audio), "con 80 % el bus de sonido no está distorsionado")

	phone.set_value(30.0)
	await _frames(2)
	_check(_num(_call(view, "effect_level")) > 0.0 and _num(_call(view, "current_shake_m")) > 0.0, "con 30%% la pantalla tiembla (%.4f m)" % _num(_call(view, "current_shake_m")))
	_check(_state_on(audio), "con 30 % el bus de sonido se distorsiona")
	var drive_30 := _state_num(audio, "drive")
	var cutoff_30 := _state_num(audio, "cutoff")

	phone.set_value(5.0)
	await _frames(2)
	_check(_num(_call(view, "current_shake_m")) > 0.0 and _num(_call(view, "current_shake_m")) > _shake_for(30.0), "con 5 % el temblor es mayor que con 30 %")
	_check(_state_num(audio, "drive") > drive_30 and _state_num(audio, "cutoff") < cutoff_30, "con 5 %% la distorsión es más fuerte y el filtro corta más agudos (drive %.2f > %.2f, corte %.0f < %.0f Hz)" % [_state_num(audio, "drive"), drive_30, _state_num(audio, "cutoff"), cutoff_30])

	phone.set_value(Phone.MAX)
	await _frames(2)
	_check(not _state_on(audio), "al recuperar batería el sonido vuelve a la normalidad")
	# Al salir de la escena la distorsión se apaga: no debe quedar sonido tocado para el resto de la prueba.
	student.queue_free()
	await _frames(3)
	_check(not _state_on(audio), "al quitar el teléfono la distorsión se apaga")


## Registro de misiones (11, 6.12) con datos de Game: sin pistas en el teléfono cuando el preset es Pesadilla.
func _check_mission_log_pure() -> void:
	print("Registro de misiones: ruta con salas del GDD, herramientas por nombre, llaves y pista según el preset (GDD 6.12, 11)")
	var log_script := _script(MISSION_LOG_PATH)
	Game.reset()
	Game.difficulty = Game.Difficulty.NORMAL
	var text := _log_text(log_script)
	_check(text.contains("Sala de investigación") and text.contains("Hall"), "el registro nombra las salas de la ruta con el GDD")
	# T6: el registro también lista las 8 opcionales como "[ ] Opcional" (GDD 6.8); esta prueba cuenta solo las de la ruta.
	_check((text.count("[ ]") - text.count("[ ] Opcional")) == ROUTE_STEPS and text.count("[x]") == 0, "al empezar, las 8 misiones de la ruta aparecen pendientes")
	_check(text.contains("Herramientas: ninguna (0/5)"), "sin herramientas el registro dice «ninguna» (0/5)")

	Game.complete_step(STUDY_STEP)
	Game.complete_step("p3_laboratorio_herramienta")
	text = _log_text(log_script)
	_check(text.contains("[x] Sala de investigación") and text.contains("[x] Laboratorio"), "las misiones cumplidas se marcan como hechas")
	_check(text.contains("Herramientas: cable (1/5)"), "la herramienta conseguida aparece por su nombre (cable)")

	Game.give_key("decano")
	text = _log_text(log_script)
	_check(text.contains("llave del decano"), "las llaves que tiene el estudiante aparecen en el registro")

	Game.difficulty = Game.Difficulty.NOVATO
	var novato_hint := str(Game.final_key_hint_for(Game.Difficulty.NOVATO))
	text = _log_text(log_script)
	_check(novato_hint != "" and text.contains(novato_hint), "Novato: el teléfono muestra la pista con la sala («%s»)" % novato_hint)

	# GDD 6.12: en Normal la pista va en la pantalla del data center (piso 2), no en el teléfono (test_accesos la comprueba).
	Game.difficulty = Game.Difficulty.NORMAL
	var normal_hint := str(Game.final_key_hint_for(Game.Difficulty.NORMAL))
	text = _log_text(log_script)
	_check(normal_hint != "" and not text.contains(normal_hint) and not text.contains("Pista"), "Normal: el teléfono no da la pista del piso (va en la pantalla del data center)")

	Game.difficulty = Game.Difficulty.PESADILLA
	text = _log_text(log_script)
	_check(not text.contains("Pista") and not text.contains("llave está en"), "Pesadilla: el teléfono no muestra ninguna pista")

	Game.difficulty = Game.Difficulty.NOVATO
	Game.give_key("final")
	text = _log_text(log_script)
	_check(not text.contains("Pista:") and text.contains("llave de la puerta principal"), "con la llave final ya no hay pista en el registro")
	Game.reset()
	Game.difficulty = Game.Difficulty.NORMAL


## Pesadilla en la partida real: el HUD y el teléfono no dan pista; la nota de la sala de investigación sí.
func _check_main_pesadilla() -> void:
	print("Pesadilla en la partida: sin pista en el teléfono ni en el HUD; la nota de la sala de investigación la lleva (GDD 6.12)")
	Game.reset()
	Game.set("final_key_seed", FINAL_SEED)
	Game.game_minutes = 120.0
	Game.difficulty = Game.Difficulty.PESADILLA
	var main := MAIN.instantiate()
	add_child(main)
	await _wait_until(func() -> bool: return main.get("student") != null and main.get("hud") != null)
	await _frames(SETTLE_FRAMES)
	var student = main.get("student")
	var hud = main.get("hud")
	if student == null or hud == null:
		_check(false, "la partida de Pesadilla arranca con estudiante y HUD")
		await _discard(main)
		return

	var note = _study_note()
	_check(note != null, "existe la nota de la sala de investigación (grupo notas)")
	var clue := str(_static(NARRATIVA, "note_clue", [STUDY_NOTE_ID, Game.Difficulty.PESADILLA]))
	_check(clue != "" and note != null and str(note.get("note_body")).contains(clue), "en Pesadilla la nota lleva la pista escrita (%s)" % clue)
	var anchor = main.call("_anchor", STUDY_STEP) if main.has_method("_anchor") else null
	var flat := Vector2(note.global_position.x - anchor.global_position.x, note.global_position.z - anchor.global_position.z).length() if note != null and anchor != null else 99.0
	_check(flat <= 4.0 and note != null and anchor != null and absf(note.global_position.y - anchor.global_position.y) < 1.0, "la nota está en la sala de investigación (%.1f m del punto de la sala)" % flat)

	student.phone_view.set_raised(true)
	await _frames(3)
	var log_text := _call_str(hud, "mission_log_text")
	_check(_call_bool(hud, "mission_log_visible"), "con el teléfono subido aparece el registro de misiones en el HUD")
	_check(log_text.contains("Sala de investigación") and not log_text.contains("Pista") and not log_text.contains("llave está en"), "el registro de Pesadilla no da pista")
	_check(not _call_str(hud, "objective_text").contains("llave está en"), "la objetivo del HUD no da pista en Pesadilla")
	var ratio := _call_num(hud, "stamina_bar_ratio")
	_check(absf(ratio - _num(student.get("stamina")) / STAMINA_START) < 0.01, "la barra de resistencia del HUD sigue a la resistencia del estudiante (%.2f)" % ratio)
	student.phone_view.set_raised(false)
	await _discard(main)
	Game.difficulty = Game.Difficulty.NORMAL


## Resistencia al correr (6.1): gasta al correr, a 0 no deja correr y se recupera al caminar o quedarse quieto.
func _check_stamina() -> void:
	print("Resistencia: correr gasta, a 0 no se corre y se recupera (GDD 6.1)")
	var student = _build_student()
	add_child(student)
	await _frames(SETTLE_FRAMES)
	_check(is_equal_approx(_num(student.get("stamina")), STAMINA_START), "la resistencia empieza al máximo (100)")

	Input.action_press("move_forward")
	Input.action_press("run")
	await _physics_frames(30)
	_check(_num(student.get("stamina")) < STAMINA_START - 5.0, "correr gasta resistencia (%.1f tras 0.5 s)" % _num(student.get("stamina")))
	_check(_speed(student) > WALK_SPEED + 0.5, "corriendo se va más rápido que caminando (%.2f m/s)" % _speed(student))

	var guard := 0
	while _num(student.get("stamina")) > 0.0 and guard < 900:
		await _physics_frames(1)
		guard += 1
	_check(_num(student.get("stamina")) <= 0.0001 and _num(student.get("stamina")) >= 0.0, "la resistencia llega a 0 y no baja de 0 (%.2f)" % _num(student.get("stamina")))
	await _physics_frames(15)
	_check(_speed(student) <= WALK_SPEED + 0.05, "a 0 de resistencia no se puede correr (%.2f m/s)" % _speed(student))

	Input.action_release("run")
	await _physics_frames(120)
	var recovered := _num(student.get("stamina"))
	_check(recovered > 0.0, "al caminar la resistencia se recupera (%.1f tras 2 s)" % recovered)

	Input.action_press("run")
	await _physics_frames(120)
	Input.action_release("move_forward")
	await _physics_frames(10)
	var standing_a := _num(student.get("stamina"))
	await _physics_frames(60)
	var standing_b := _num(student.get("stamina"))
	_check(standing_b > standing_a or standing_b >= STAMINA_START, "quieto, la resistencia sube (%.1f -> %.1f)" % [standing_a, standing_b])

	Input.action_release("run")
	Input.action_release("move_forward")
	student.queue_free()
	await _frames(3)


## Pantallas de muerte, derrota y victoria con su texto narrativo (GDD 11; T1).
func _check_endings() -> void:
	print("Pantallas: muerte, derrota y victoria tienen su texto narrativo (GDD 11)")
	_check(str(NARRATIVA.DEATH_TEXT).strip_edges() != "", "la pantalla de muerte tiene su texto (fundido y texto corto, GDD 6.10)")
	_check(str(NARRATIVA.ENDING_DEFEAT_TITLE) != "" and str(NARRATIVA.ENDING_DEFEAT) != "", "la pantalla de derrota (3:00 a. m.) tiene título y texto")
	_check(str(NARRATIVA.ENDING_VICTORY_TITLE) != "" and str(NARRATIVA.ENDING_VICTORY) != "", "la pantalla de victoria tiene título y texto")


func _finish() -> void:
	Input.action_release("move_forward")
	Input.action_release("run")
	Game.reset()
	Game.difficulty = Game.Difficulty.NORMAL
	print("RESULTADO: %s" % ("OK" if _failures == 0 else "FALLO (%d)" % _failures))
	get_tree().quit(0 if _failures == 0 else 1)


func _check(ok: bool, message: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", message])
	if not ok:
		_failures += 1


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _wait_until(condition: Callable) -> void:
	var guard := 0
	while not condition.call() and guard < WAIT_LIMIT:
		await get_tree().process_frame
		guard += 1


func _discard(node: Node) -> void:
	node.queue_free()
	await _frames(3)


func _script(path: String) -> Script:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Script


## Llama un método estático de un script si existe; null si falta.
func _static(script: Script, method: String, args: Array) -> Variant:
	if script == null or not script.has_method(method):
		return null
	return script.callv(method, args)


## Llama un método de instancia si existe; null si falta.
func _call(obj, method: String) -> Variant:
	if obj == null or not obj.has_method(method):
		return null
	return obj.call(method)


func _call_str(obj, method: String) -> String:
	return str(_call(obj, method)) if _call(obj, method) != null else ""


func _call_bool(obj, method: String) -> bool:
	var v = _call(obj, method)
	return v != null and bool(v)


func _call_num(obj, method: String) -> float:
	return _num(_call(obj, method))


func _num(v: Variant) -> float:
	if v == null:
		return -1.0
	return float(v)


func _state_on(audio: Script) -> bool:
	var st = _static(audio, "state", [])
	return st is Dictionary and bool(st.get("on", false))


func _state_num(audio: Script, key: String) -> float:
	var st = _static(audio, "state", [])
	return float(st.get(key, -1.0)) if st is Dictionary else -1.0


## Amplitud del temblor para una batería dada (la misma fórmula que usa la vista, sin reducir parpadeos).
func _shake_for(value: float) -> float:
	var level := _num(_static(_script(PHONE_PATH), "distortion_level", [value]))
	return _num(_static(_script(PHONE_VIEW_PATH), "shake_amplitude_m", [level, false]))


func _log_text(log_script: Script) -> String:
	var text = _static(log_script, "text", [])
	return str(text) if text != null else ""


func _study_note():
	for node in get_tree().get_nodes_in_group("notas"):
		if str(node.get("note_id")) == STUDY_NOTE_ID:
			return node
	return null


func _speed(student) -> float:
	var v: Vector3 = student.get("velocity")
	return Vector2(v.x, v.z).length()


## Copia de main.gd `_build_student()` (como test_phone_view): el estudiante se construye igual que en la partida.
func _build_student() -> Node:
	var body := Student.new()
	body.name = "Student"
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	col.shape = capsule
	body.add_child(col)

	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 1.6, 0)
	body.add_child(head)

	var cam := Camera3D.new()
	cam.name = "Camera"
	head.add_child(cam)

	var light := SpotLight3D.new()
	light.name = "Flashlight"
	light.spot_range = 14.0
	light.spot_angle = 30.0
	light.light_energy = 3.0
	cam.add_child(light)

	var phone := Phone.new()
	phone.name = "Phone"
	body.add_child(phone)
	return body
