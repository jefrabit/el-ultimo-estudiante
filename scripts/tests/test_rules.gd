extends Node
## Pruebas de reglas del GDD. Ejecutar:
##   godot --headless res://scenes/tests/test_rules.tscn
## Sale con código 0 si todo pasa, 1 si algo falla.

var failures := 0
var G: Node
const PhoneScript := preload("res://scripts/game/phone.gd")


func _ready() -> void:
	G = get_node("/root/Game")
	_test_phone_drain_and_dead()
	_test_phone_music_cooldown()
	_test_phone_scare_gap()
	_test_hiding_needs_spot()
	_test_route_order()
	_test_clock_text()
	_test_difficulty_presets()
	_test_code_and_next_step()
	_test_ghost_tiers()
	_test_tier_change_signal()
	_test_mission_rules()
	_test_switch_timer()
	_test_mission_gates()
	_test_lost_minutes()
	_test_wall_clock()
	_test_night_length()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALLOS" % failures))
	get_tree().quit(1 if failures > 0 else 0)


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   - " + msg)
	else:
		print("  FAIL - " + msg)
		failures += 1


func _new_phone() -> Node:
	var p: Node = PhoneScript.new()
	add_child(p)
	return p


func _test_phone_drain_and_dead() -> void:
	print("Batería: drenaje y apagado")
	G.difficulty = G.Difficulty.NORMAL
	var p := _new_phone()
	p.set_value(10.0)
	p.set_value(0.0)
	_check(not p.is_alive(), "con batería 0 el teléfono no está vivo")
	_check(not p.toggle_music(), "con batería 0 no se puede poner música")
	_check(not p.toggle_flashlight(), "con batería 0 no se puede usar la linterna")
	_check(not p.set_hiding(true), "con batería 0 no se puede esconder")
	p.queue_free()


func _test_phone_music_cooldown() -> void:
	print("Música: uso y enfriamiento")
	var p := _new_phone()
	_check(p.toggle_music(), "la música se enciende con batería")
	_check(p.toggle_music(), "la música se apaga")
	_check(not p.toggle_music(), "no se puede volver a encender durante el enfriamiento")
	p.queue_free()


func _test_phone_scare_gap() -> void:
	print("Susto: golpe y pausa mínima")
	var p := _new_phone()
	p.set_value(100.0)
	_check(p.take_scare(), "un susto quita batería")
	_check(not p.take_scare(), "dos sustos seguidos no suman (pausa de 2 s)")
	_check(is_equal_approx(p.value, 85.0), "el susto quita 15 %% (queda %.1f)" % p.value)
	p.queue_free()


func _test_hiding_needs_spot() -> void:
	print("Escondite: solo dentro de un HideSpot (GDD 6.6)")
	var p := _new_phone()
	p.set_value(100.0)
	p.in_hide_spot = false
	_check(not p.set_hiding(true), "fuera de un escondite set_hiding no cambia el estado")
	_check(not p.hiding, "fuera de un escondite el teléfono no se esconde")
	p.in_hide_spot = true
	_check(p.set_hiding(true) and p.hiding, "dentro de un escondite sí se esconde")
	p.in_hide_spot = false
	p._process(0.1)
	_check(not p.hiding, "al salir del escondite el teléfono deja de esconderse")
	p.in_hide_spot = true
	p.set_hiding(true)
	p.set_value(0.0)
	_check(not p.hiding and not p.set_hiding(true), "con batería 0 no se esconde, ni dentro de un escondite")
	p.queue_free()


func _test_route_order() -> void:
	print("Ruta de la demo: orden obligatorio")
	G.completed_steps.clear()
	G.tools_collected = 0
	G.finished = false
	_check(not G.complete_step("p3_laboratorio_herramienta"), "no se puede saltar el primer paso")
	_check(G.complete_step("p3_sala_estudio_llave"), "el primer paso se completa")
	_check(G.complete_step("p3_laboratorio_herramienta"), "el segundo paso se completa en orden")
	_check(G.tools_collected == 1, "la herramienta suma una pieza")
	_check(not G.complete_step("p3_laboratorio_herramienta"), "un paso no se repite")
	_check(not G.can_open_final_door(), "la puerta final no se abre sin las 5 herramientas")
	G.completed_steps.clear()
	G.tools_collected = 0


func _test_clock_text() -> void:
	print("Reloj: 10:00 p. m. a 3:00 a. m.")
	G.game_minutes = 0.0
	G.lost_minutes = 0.0
	_check(G.clock_text() == "10:00 p. m.", "minuto 0 = 10:00 p. m. (%s)" % G.clock_text())
	G.game_minutes = 300.0
	_check(G.clock_text() == "3:00 a. m.", "minuto 300 = 3:00 a. m. (%s)" % G.clock_text())
	G.game_minutes = 0.0


func _test_difficulty_presets() -> void:
	print("Dificultad: presets del GDD 6.12")
	G.difficulty = G.Difficulty.PESADILLA
	_check(G.preset()["detection_m"] == 10.0, "pesadilla detecta a 10 m")
	_check(G.preset()["lost_minutes_on_death"] == 45.0, "pesadilla pierde 45 min al morir")
	G.difficulty = G.Difficulty.NORMAL


func _test_code_and_next_step() -> void:
	print("Pizarra: código y paso siguiente")
	G.reset()
	_check(G.secret_code.length() == 4, "el código tiene 4 dígitos (%s)" % G.secret_code)
	_check(G.next_step_id() == "p3_sala_estudio_llave", "el primer objetivo es la sala de estudio")
	var point := Interactable.new()
	point.step_id = "p3_sala_estudio_llave"
	add_child(point)
	var wrong := "9999" if G.secret_code != "9999" else "0000"
	G.secret_code = G.secret_code
	_check(not point.submit_code(wrong), "un código incorrecto no completa el paso")
	_check(G.completed_steps.is_empty(), "el código incorrecto no cambia el progreso")
	_check(point.submit_code(G.secret_code), "el código correcto completa el paso")
	_check(G.next_step_id() == "p3_laboratorio_herramienta", "el objetivo avanza al laboratorio")
	point.queue_free()
	G.reset()


## S8 (respuesta del usuario, "Por reloj, como el GDD"): el tramo sale del reloj de la noche (GDD 5, 6.9), no de las herramientas.
## Tramos: 10:00-11:00 p. m. ausente; 11:00 p. m.-1:00 a. m. apariciones iniciales; 1:00-2:00 a. m. frecuentes; 2:00-3:00 a. m. máximo.
## Sustituye la decisión S5 (tramos por herramientas), que el usuario revirtió.
func _test_ghost_tiers() -> void:
	print("Fantasma: tramos por reloj: 10-11 p. m., 11 p. m.-1 a. m., 1-2 a. m., 2-3 a. m. (S8, GDD 5, 6.9)")
	G.reset()
	_check(G.ghost_tier() == 0 and G.ghost_tier_multiplier() == 0.0, "a las 10:00 p. m. el fantasma está ausente")
	G.game_minutes = 59.0
	_check(G.ghost_tier() == 0, "a las 10:59 p. m. sigue el tramo 0 (%d)" % G.ghost_tier())
	G.game_minutes = 60.0
	_check(G.ghost_tier() == 1 and G.ghost_tier_multiplier() == 1.0, "a las 11:00 p. m. entra el tramo 1 a velocidad normal")
	G.game_minutes = 179.0
	_check(G.ghost_tier() == 1, "a la 0:59 a. m. sigue el tramo 1 (%d)" % G.ghost_tier())
	G.game_minutes = 180.0
	_check(G.ghost_tier() == 2 and is_equal_approx(G.ghost_tier_multiplier(), 1.15), "a la 1:00 a. m. entra el tramo 2 (x1.15)")
	G.game_minutes = 240.0
	_check(G.ghost_tier() == 3 and is_equal_approx(G.ghost_tier_multiplier(), 1.3), "a las 2:00 a. m. entra el tramo 3, el máximo (x1.3)")
	G.game_minutes = 299.0
	_check(G.ghost_tier() == 3, "a las 2:59 a. m. sigue el tramo 3 (%d)" % G.ghost_tier())
	G.tools_collected = 0
	G.game_minutes = 0.0
	G.tools_collected = 5
	_check(G.ghost_tier() == 0 and G.ghost_tier_multiplier() == 0.0, "las 5 herramientas no adelantan el tramo: a las 10:00 p. m. sigue ausente")
	G.tools_collected = 0
	# Morir suma minutos perdidos al reloj (6.10): cuentan para el tramo.
	G.game_minutes = 30.0
	G.lost_minutes = 30.0
	_check(G.ghost_tier() == 1, "30 min de juego más 30 perdidos (11:00 p. m.) activan el tramo 1 (%d)" % G.ghost_tier())
	G.game_minutes = 0.0
	G.lost_minutes = 0.0
	G.reset()


## S8: cada cambio de tramo (también el que llega por minutos perdidos) avisa una sola vez (GDD 6.9).
func _test_tier_change_signal() -> void:
	print("Fantasma: el cambio de tramo avisa por reloj, también tras morir (S8, GDD 6.9)")
	G.reset()
	var seen: Array = []
	var listener := func(tier: int) -> void: seen.append(tier)
	G.ghost_tier_changed.connect(listener)
	G.game_minutes = 59.5
	G.add_lost_minutes(0.25)
	_check(seen.is_empty(), "antes de las 11:00 p. m. no hay aviso")
	G.add_lost_minutes(1.0)
	_check(seen == [1], "al morir y cruzar las 11:00 p. m. avisa el tramo 1 (%s)" % str(seen))
	G.ghost_tier_changed.disconnect(listener)
	G.reset()


func _advance_to(step_id: String) -> void:
	while G.next_step_id() != "" and G.next_step_id() != step_id:
		G.complete_step(G.next_step_id())


func _test_mission_rules() -> void:
	print("Misiones: reglas puras (búsqueda, puzzles, binario, sigilo)")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := {}
	for i in 200:
		seen[MissionRules.pick_index(4, rng)] = true
	_check(seen.size() == 4, "elegir punto de búsqueda cubre los 4 puntos")
	_check(MissionRules.binary_to_int("101010") == 42, "101010 en binario vale 42")
	var bin_round := {"bits": "101010", "answer": 42}
	_check(MissionRules.binary_answer_ok(bin_round, "42"), "42 es la respuesta correcta")
	_check(MissionRules.binary_answer_ok(bin_round, " 42 "), "los espacios alrededor se ignoran")
	_check(not MissionRules.binary_answer_ok(bin_round, "24"), "24 no es la respuesta")
	_check(not MissionRules.binary_answer_ok(bin_round, "cuarenta y dos"), "un texto no numérico se rechaza")
	var generated: Dictionary = MissionRules.binary_round(rng)
	_check(MissionRules.binary_to_int(generated["bits"]) == generated["answer"], "el problema generado tiene su respuesta correcta")
	var round_data: Dictionary = MissionRules.make_round(rng)
	var options: Array = round_data["options"]
	_check(options.size() >= 3 and options.size() <= 4, "el puzzle tiene de 3 a 4 opciones")
	_check(MissionRules.answer_correct(round_data, round_data["correct"]), "la opción correcta se acepta")
	var wrong_rejected := true
	for i in options.size():
		if i != round_data["correct"] and MissionRules.answer_correct(round_data, i):
			wrong_rejected = false
	_check(wrong_rejected, "las demás opciones se rechazan")
	_check(not MissionRules.answer_correct(round_data, -1) and not MissionRules.answer_correct(round_data, 99), "índices fuera de rango se rechazan")
	var offset: Vector3 = MissionRules.goal_offset(rng)
	_check(offset.length() >= 6.0 and offset.length() <= 10.0, "la marca del sigilo queda a 6-10 m (%.2f)" % offset.length())
	_check(MissionRules.goal_distance_ok(Vector3.ZERO, Vector3(8.0, 0.0, 0.0)), "8 m es una distancia válida para la marca")
	_check(not MissionRules.goal_distance_ok(Vector3.ZERO, Vector3(3.0, 0.0, 0.0)), "3 m es demasiado cerca para la marca")


func _test_switch_timer() -> void:
	print("Ruta de tiempo: interruptores en ventana de 45 s")
	var sp := SwitchPuzzle.new(3, 45.0)
	_check(sp.press(0) == SwitchPuzzle.Result.STARTED, "el primer interruptor abre la ventana")
	_check(sp.press(1) == SwitchPuzzle.Result.PROGRESS, "el segundo interruptor suma")
	_check(sp.press(2) == SwitchPuzzle.Result.SOLVED, "los tres dentro de la ventana resuelven")
	var sp2 := SwitchPuzzle.new(3, 45.0)
	sp2.press(0)
	sp2.press(1)
	_check(not sp2.tick(30.0), "a los 30 s la ventana sigue abierta")
	_check(sp2.tick(16.0), "a los 46 s la ventana vence")
	_check(not sp2.is_on(0) and not sp2.is_on(1), "al vencer, los interruptores se reinician")
	_check(sp2.press(2) == SwitchPuzzle.Result.STARTED, "tras el reinicio, un nuevo interruptor abre otra ventana")
	_check(sp2.press(2) == SwitchPuzzle.Result.IGNORED, "pulsar dos veces el mismo interruptor no cuenta")


func _test_mission_gates() -> void:
	print("Misiones: no completan el paso hasta resolverlo")
	G.reset()
	_advance_to("p2_coordinacion_herramienta")
	var sw := SwitchMission.new()
	sw.setup("p2_coordinacion_herramienta", null, null, null, null, Callable())
	sw.build_switches([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(2, 0, 0)])
	sw.press(0)
	sw.press(1)
	_check(G.next_step_id() == "p2_coordinacion_herramienta", "dos interruptores no completan el paso")
	sw.press(2)
	_check(G.next_step_id() == "p1_aula_herramienta", "tres interruptores en ventana completan el paso")
	sw.free()

	G.reset()
	_advance_to("p3_sala_estudio_llave")
	var se := SearchMission.new()
	se.setup("p3_sala_estudio_llave", null, null, null, null, Callable())
	se.build_spots([Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)], false, "[E] Revisar")
	se.target = 2
	_check(not se.finish_search(0), "revisar un punto vacío no encuentra la tarjeta")
	_check(G.next_step_id() == "p3_sala_estudio_llave", "el paso sigue pendiente tras un punto vacío")
	_check(se.finish_search(2), "encontrar la tarjeta completa el paso")
	_check(G.next_step_id() == "p3_laboratorio_herramienta", "el objetivo avanza al laboratorio")
	se.free()

	G.reset()
	_advance_to("subsuelo_almacen_herramienta")
	var dark := SearchMission.new()
	dark.setup("subsuelo_almacen_herramienta", null, null, null, null, Callable())
	dark.needs_light = true
	dark.build_spots([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(2, 0, 0), Vector3(3, 0, 0), Vector3(4, 0, 0)], true, "[E] Revisar")
	_check(dark.start_search(0, false) == SearchMission.Start.DARK, "sin linterna la caja no se revisa (está oscuro)")
	_check(not dark.is_searching(), "sin linterna no empieza la espera")
	_check(dark.start_search(1, true) == SearchMission.Start.STARTED, "con linterna la revisión empieza")
	dark.free()

	G.reset()
	var plain := Interactable.new()
	plain.step_id = "p3_sala_estudio_llave"
	plain.interact(null)
	_check(G.next_step_id() == "p3_laboratorio_herramienta", "un punto sin misión sigue completando su paso al pulsar E")
	plain.free()
	G.reset()
	_advance_to("p3_laboratorio_herramienta")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var pz := PuzzleMission.new()
	pz.setup("p3_laboratorio_herramienta", null, null, null, null, Callable())
	var r: Dictionary = MissionRules.make_round(rng)
	pz.open_with(r)
	var wrong: int = (int(r["correct"]) + 1) % (r["options"] as Array).size()
	var before: float = G.lost_minutes
	_check(not pz.answer(wrong), "una respuesta incorrecta no completa el paso")
	_check(is_equal_approx(G.lost_minutes - before, 10.0), "la respuesta incorrecta quita 10 min de juego")
	_check(G.next_step_id() == "p3_laboratorio_herramienta", "el paso sigue pendiente tras fallar")
	_check(pz.answer(int(r["correct"])), "la respuesta correcta completa el paso")
	_check(G.next_step_id() == "p4_secretaria_herramienta", "el objetivo avanza a la secretar\u00eda")
	pz.free()

	G.reset()
	_advance_to("p1_aula_herramienta")
	var cb := CircuitMission.new()
	cb.setup("p1_aula_herramienta", null, null, null, null, Callable())
	cb.build_circuit([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(2, 0, 0)], Vector3(3, 0, 0))
	_check(not cb.confirm(), "con las entradas abajo la salida es 0 y no completa el paso")
	_check(G.next_step_id() == "p1_aula_herramienta", "el paso del aula sigue pendiente tras fallar")
	cb.toggle_input(0)
	cb.toggle_input(1)
	_check(cb.confirm(), "con A y B arriba la salida es 1 y completa el paso")
	_check(G.next_step_id() == "subsuelo_almacen_herramienta", "el objetivo avanza al subsuelo")
	cb.free()
	G.reset()


## B5 (GDD 6.9): aguja horaria a las 10 en el minuto 0 y a las 3 en el minuto 300; una campanada por cambio de tramo.
func _test_wall_clock() -> void:
	print("Reloj de pared: agujas y campanada (GDD 6.9)")
	var clock_script: Script = load("res://scripts/world/wall_clock.gd")
	if clock_script == null:
		_check(false, "existe res://scripts/world/wall_clock.gd")
		return
	_check(is_equal_approx(float(clock_script.call("hour_angle_deg", 0.0)), 300.0), "minuto 0 (10:00 p. m.): la aguja horaria apunta a las 10")
	_check(is_equal_approx(float(clock_script.call("hour_angle_deg", 300.0)), 90.0), "minuto 300 (3:00 a. m.): la aguja horaria apunta a las 3")
	_check(is_equal_approx(float(clock_script.call("minute_angle_deg", 0.0)), 0.0), "minuto 0: la minutera apunta al 12")

	var clock: Node3D = clock_script.new()
	add_child(clock)
	clock.set("follow_game", false)
	clock.set_minutes(0.0)
	clock.set_minutes(59.0)
	_check(int(clock.get("chimes_played")) == 0, "antes de las 11:00 p. m. no hay campanada")
	clock.set_minutes(60.0)
	clock.set_minutes(61.0)
	_check(int(clock.get("chimes_played")) == 1, "a las 11:00 p. m. suena una sola campanada (%d)" % int(clock.get("chimes_played")))
	clock.set_minutes(180.0)
	clock.set_minutes(181.0)
	_check(int(clock.get("chimes_played")) == 2, "a la 1:00 a. m. suena una campanada más (%d)" % int(clock.get("chimes_played")))
	clock.set_minutes(240.0)
	clock.set_minutes(300.0)
	_check(int(clock.get("chimes_played")) == 3, "a las 2:00 a. m. suena otra campanada y no se repite (%d)" % int(clock.get("chimes_played")))
	clock.set_minutes(60.0)
	_check(int(clock.get("chimes_played")) == 3, "volver atrás en el tiempo no hace sonar la campanada")
	clock.queue_free()


func _test_lost_minutes() -> void:
	print("Reloj: minutos perdidos por errores")
	G.reset()
	G.add_lost_minutes(10.0)
	_check(is_equal_approx(G.lost_minutes, 10.0), "add_lost_minutes suma minutos de juego")
	_check(G.clock_text() == "10:10 p. m.", "el reloj refleja los minutos perdidos (%s)" % G.clock_text())
	G.reset()


func _test_night_length() -> void:
	print("Duración de la noche: 20 a 40 min reales en cada dificultad (GDD 18)")
	var saved: int = G.difficulty
	for level in [0, 1, 2]:
		G.difficulty = level
		var full_min: float = G.NIGHT_LENGTH_MIN * G.REAL_SECONDS_PER_GAME_MINUTE / 60.0
		var after_death_min: float = (G.NIGHT_LENGTH_MIN - float(G.preset()["lost_minutes_on_death"])) * G.REAL_SECONDS_PER_GAME_MINUTE / 60.0
		_check(full_min >= 20.0 and full_min <= 40.0, "dificultad %d: noche sin muertes = %.1f min reales (20 a 40)" % [level, full_min])
		_check(after_death_min >= 20.0 and after_death_min <= 40.0, "dificultad %d: noche con una muerte = %.1f min reales (20 a 40)" % [level, after_death_min])
	G.difficulty = saved
