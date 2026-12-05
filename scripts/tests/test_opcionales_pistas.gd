extends Node
## Opcionales rediseñadas (mobiliario-y-misiones T5, GDD 6.8): 8 mecánicas de los tipos del GDD (búsqueda con linterna, sigilo,
## académico de binario y de programa, ruta de tiempo y búsqueda), por la interacción pública (mirar, E, escribir en el panel
## del HUD). Cada una: un intento malo no la completa; el bueno la completa y entrega su pista en el HUD y en el registro.
## Las pistas ayudan a la ruta (no revelan la llave final ni son recompensas de batería). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_opcionales_pistas.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se leen con call()/get() para que una prueba en rojo falle
## con un mensaje y no con un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const LOG_PATH := "res://scripts/hud/mission_log.gd"
const SETTLE_FRAMES := 30
const WAIT_LIMIT := 900
## id del catálogo -> tipo de mecánica esperado
const EXPECTED := {
	"opc_p1_examen_hall": "search_light",
	"opc_p1_sigilo_planta": "sneak",
	"opc_p2_binario_data_center": "whiteboard",
	"opc_p2_script_servidor": "algorithm",
	"opc_p3_ruta_pasillo": "switch",
	"opc_p3_estadistica": "algorithm",
	"opc_p4_post_it": "search",
	"opc_p4_sigilo_pasillo": "sneak",
}
const FLOOR_OF := {
	"opc_p1_examen_hall": 1, "opc_p1_sigilo_planta": 1,
	"opc_p2_binario_data_center": 2, "opc_p2_script_servidor": 2,
	"opc_p3_ruta_pasillo": 3, "opc_p3_estadistica": 3,
	"opc_p4_post_it": 4, "opc_p4_sigilo_pasillo": 4,
}

var _failures := 0
var _main: Node3D
var _student: Student
var _hud
var _ghost: Ghost


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.set("final_key_seed", 42)
	Game.game_minutes = 0.0
	Game.difficulty = Game.Difficulty.NORMAL
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.get("hud") != null and _main.get("_missions").size() == 6)
	_check(ready_ok, "la partida arranca con sus misiones")
	if ready_ok:
		_student = _main.student
		_hud = _main.hud
		_ghost = _main.ghost
		await _frames(SETTLE_FRAMES)
		_check(_main.get("_optional_missions").size() == 8, "hay 8 opcionales en el mapa")
		for id: String in EXPECTED:
			var m := _optional(id)
			_check(m != null, "existe la opcional %s" % id)
			if m == null:
				continue
			_check(_floor_ok(m, FLOOR_OF[id]), "%s está en su piso (%d)" % [id, FLOOR_OF[id]])
			_check(_reward_is_hint(id), "%s da una pista (recompensa hint, sin ubicación de la llave final)" % id)
		_check_hint_facts()
		await _test_search_light()
		await _test_search_plain()
		await _test_sneak("opc_p1_sigilo_planta")
		await _test_whiteboard()
		await _test_algorithm("opc_p2_script_servidor")
		await _test_switch_route()
		await _test_algorithm("opc_p3_estadistica")
		await _test_sneak("opc_p4_sigilo_pasillo")
	_finish()


## Las pistas dicen lo que el juego hace: cada dato que citan se compara con la regla real (o con la misión de la ruta).
## Pista de programa (O4, O6): enseña una construcción que usa un programa de la ruta (AlgorithmMission.PROGRAMS).
func _check_hint_facts() -> void:
	_check(LogicCircuit.solved([0, 0, 1]), "O1: el ejemplo del circuito de la pista (A=0, B=0, C=1 da S=1) es cierto")
	_check(CodeClue.ORDER == ["p3_laboratorio_herramienta", "p2_coordinacion_herramienta", "p1_aula_herramienta", "subsuelo_almacen_herramienta"] and _hint_text("opc_p1_sigilo_planta").contains("piso 3, piso 2, piso 1 y sótano"), "O2: la pista del orden del código es el orden real (piso 3, 2, 1 y sótano)")
	_check(BreakerPanel.target_pattern() == "0110" and _hint_text("opc_p2_binario_data_center").contains("0110"), "O3: el patrón de la pista (0110) es el del panel de breakers")
	_check(_hint_text("opc_p3_ruta_pasillo").contains("3 dígitos") and _route_search_parts() == 4, "O5: la clave de la pista tiene 3 dígitos y el post-it de la ruta está en uno de 4 puntos")
	_check(Game.tier_for_minutes(240.0) == 3 and Game.tier_for_minutes(239.0) == 2 and _hint_text("opc_p4_sigilo_pasillo").contains("2:00 a. m."), "O8: a las 2:00 a. m. empieza el tramo de máxima presión, como dice la pista")
	_check(_program_has("range(") and _hint_text("opc_p2_script_servidor").contains("range("), "O4: la pista enseña range(), que usa un programa de la ruta")
	_check(_program_has("a[-1]") and _hint_text("opc_p3_estadistica").contains("a[-1]") and _hint_text("opc_p3_estadistica").contains("//"), "O6: la pista enseña // y a[-1], que usa un programa de la ruta")


## Cantidad de puntos de la búsqueda de la ruta (sala de investigación, paso 1) y si su terminal pide la clave del post-it.
func _route_search_parts() -> int:
	for m in _main.get("_missions"):
		if String(m.step_id) == "p3_sala_estudio_llave" and m is SearchMission:
			return (m as SearchMission).parts.size() if (m as SearchMission).clue_terminal else -1
	return -1


## true si algún programa de la ruta (AlgorithmMission.PROGRAMS) contiene el texto.
func _program_has(text: String) -> bool:
	for p in AlgorithmMission.PROGRAMS:
		if String(p["code"]).contains(text):
			return true
	return false


## O1: búsqueda con linterna. A oscuras no se revisa; con linterna, un punto vacío no completa; el objeto completa y da la pista.
func _test_search_light() -> void:
	print("O1 opc_p1_examen_hall (búsqueda con linterna): a oscuras no; un punto vacío no; el examen completa y da la pista")
	var m := _optional("opc_p1_examen_hall") as SearchMission
	if m == null:
		return
	var target: int = m.get("target")
	var empty := (target + 1) % m.parts.size()
	Game.game_minutes = 0.0
	_student.phone.flashlight_on = false
	await _face(m.parts[target], 1.2)
	_student._try_interact()
	await _frames(2)
	_check(not m.is_searching() and not _done("opc_p1_examen_hall"), "sin linterna no se revisa el punto (a oscuras)")
	_check(str(_hud.get("_message").text).contains("oscuro"), "a oscuras el HUD lo dice")
	_student.phone.toggle_flashlight()
	await _face(m.parts[empty], 1.2)
	_student._try_interact()
	await _wait_until(func() -> bool: return not m.is_searching(), 600)
	_check(not _done("opc_p1_examen_hall"), "con linterna, un punto vacío no completa la opcional")
	await _face(m.parts[target], 1.2)
	_student._try_interact()
	await _wait_until(func() -> bool: return _done("opc_p1_examen_hall") or not m.is_searching(), 600)
	_check(_done("opc_p1_examen_hall"), "con linterna, el examen completa la opcional")
	_check_hint_delivered("opc_p1_examen_hall")
	_student.phone.toggle_flashlight()


## O7: búsqueda sin linterna en el cubículo. Un punto vacío no completa; el post-it completa y da la pista.
func _test_search_plain() -> void:
	print("O7 opc_p4_post_it (búsqueda): un punto vacío no completa; el post-it completa y da la pista")
	var m := _optional("opc_p4_post_it") as SearchMission
	if m == null:
		return
	var target: int = m.get("target")
	var empty := (target + 1) % m.parts.size()
	Game.game_minutes = 0.0
	await _face(m.parts[empty], 1.2)
	_student._try_interact()
	await _wait_until(func() -> bool: return not m.is_searching(), 600)
	_check(not _done("opc_p4_post_it"), "un punto vacío no completa la búsqueda del cubículo")
	await _face(m.parts[target], 1.2)
	_student._try_interact()
	await _wait_until(func() -> bool: return _done("opc_p4_post_it") or not m.is_searching(), 600)
	_check(_done("opc_p4_post_it"), "el post-it del cubículo completa la opcional")
	_check_hint_delivered("opc_p4_post_it")


## O2 y O8: sigilo. Si el fantasma persigue, falla sin completar; llegar a la marca sin ser visto completa y da la pista.
func _test_sneak(id: String) -> void:
	print("%s (sigilo): perseguido no completa; llegar a la marca completa y da la pista" % id)
	var m := _optional(id) as SneakMission
	if m == null:
		return
	Game.game_minutes = 120.0 ## tramo 1: el fantasma está activo (GDD 5)
	await _face(m.anchor, 1.2)
	_student._try_interact()
	await _frames(3)
	_check(m.is_active(), "%s: E en la marca de inicio empieza el sigilo" % id)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(3)
	_check(not m.is_active() and not _done(id), "%s: si el fantasma persigue, el sigilo falla y no completa" % id)
	await _face(m.anchor, 1.2)
	_student._try_interact()
	await _frames(3)
	_ghost.global_position = _ghost.home_position
	_ghost.state = Ghost.State.VIGILIA
	await _go(m.goal())
	await _wait_until(func() -> bool: return _done(id), 300)
	_check(_done(id), "%s: llegar a la marca sin ser visto completa la opcional" % id)
	_check_hint_delivered(id)
	Game.game_minutes = 0.0


## O3: académico de binario en la pizarra. Un número errado no completa; el bueno completa y da la pista.
func _test_whiteboard() -> void:
	print("O3 opc_p2_binario_data_center (binario): un número errado no completa; el correcto completa y da la pista")
	var m := _optional("opc_p2_binario_data_center") as WhiteboardMission
	if m == null:
		return
	await _face(m.anchor, 1.2)
	_student._try_interact()
	await _frames(2)
	var answer := int(m.get("_round").get("answer", -1))
	_type(str(answer + 1))
	await _frames(2)
	_check(not _done("opc_p2_binario_data_center"), "una respuesta errónea no completa la pizarra")
	_type(str(answer))
	await _frames(2)
	_check(_done("opc_p2_binario_data_center"), "la respuesta correcta completa la pizarra")
	_check_hint_delivered("opc_p2_binario_data_center")


## O4 y O6: académico de programa (la opcional tiene su propio programa). Un error no completa y no cuesta tiempo; el bueno completa.
func _test_algorithm(id: String) -> void:
	print("%s (programa): un error no completa y no cuesta tiempo; lo que imprime completa y da la pista" % id)
	var m := _optional(id)
	if m == null:
		return
	Game.game_minutes = 0.0
	var lost := Game.lost_minutes
	await _face(m.anchor, 1.2)
	_student._try_interact()
	await _frames(2)
	_check(_hud.is_panel_open(), "%s: E en la pantalla abre el programa" % id)
	var answer := int(m.get("_round").get("answer", -1))
	_type(str(answer + 1))
	await _frames(2)
	_check(not _done(id) and is_equal_approx(Game.lost_minutes, lost), "%s: un error no completa ni cuesta minutos" % id)
	_type(str(answer))
	await _frames(2)
	_check(_done(id), "%s: lo que imprime el programa completa la opcional" % id)
	_check_hint_delivered(id)


## O5: ruta de tiempo con 4 interruptores en 45 s. Una ventana vencida reinicia y no completa; los cuatro a tiempo completan.
func _test_switch_route() -> void:
	print("O5 opc_p3_ruta_pasillo (ruta de tiempo): ventana vencida no completa; los 4 interruptores a tiempo completan")
	var m := _optional("opc_p3_ruta_pasillo") as SwitchMission
	if m == null or m.parts.size() != 4:
		_check(false, "la ruta de tiempo tiene 4 interruptores")
		return
	Game.game_minutes = 0.0
	for i in 2:
		await _face(m.parts[i], 1.2)
		_student._try_interact()
		await _frames(2)
	m.call("_process", 50.0)
	await _frames(2)
	_check(not _done("opc_p3_ruta_pasillo") and not m.puzzle.is_on(0), "vencidos los 45 s se reinician los interruptores y no completa")
	for i in 4:
		await _face(m.parts[i], 1.2)
		_student._try_interact()
		await _frames(2)
	_check(_done("opc_p3_ruta_pasillo"), "encender los 4 interruptores a tiempo completa la opcional")
	_check_hint_delivered("opc_p3_ruta_pasillo")


## Pista entregada: en el HUD (mensaje) y en el registro del teléfono.
func _check_hint_delivered(id: String) -> void:
	var hint := _hint_text(id)
	_check(hint != "" and str(_hud.get("_message").text).contains(hint), "%s: el HUD muestra la pista" % id)
	_check(_log_text().contains(hint), "%s: la pista queda en el registro del teléfono" % id)


## Piso de cada pieza por el nivel más cercano (como test_opcionales: punto = piso + 0.6 m).
func _floor_ok(m: Mission, floor_n: int) -> bool:
	if m.parts.is_empty():
		return false
	for part in m.parts:
		var y: float = (part as Node3D).global_position.y
		var best := -1
		var best_d := INF
		for f in [0, 1, 2, 3, 4]:
			var d := absf((y - 0.6) - _level(f))
			if d < best_d:
				best_d = d
				best = f
		if best != floor_n:
			return false
	return true


func _level(floor_n: int) -> float:
	return {0: -1.89, 1: 0.03, 2: 2.94, 3: 6.74, 4: 21.90}[floor_n]


func _reward_is_hint(id: String) -> bool:
	var d := _def(id)
	if d.is_empty():
		return false
	var reward: Dictionary = d.get("reward", {})
	return String(reward.get("kind", "")) == "hint" and String(reward.get("text", "")) != "" and not String(reward.get("text", "")).contains("llave final")


func _hint_text(id: String) -> String:
	return String(_def(id).get("reward", {}).get("text", ""))


func _def(id: String) -> Dictionary:
	var script := load("res://scripts/missions/optional_missions.gd") as GDScript
	if script == null:
		return {}
	for d in script.get_script_constant_map().get("DEFS", []):
		if String(d["id"]) == id:
			return d
	return {}


func _optional(id: String) -> Mission:
	for m in _main.get("_optional_missions"):
		if String(m.step_id) == id:
			return m
	return null


func _done(id: String) -> bool:
	return Game.optional_done.has(id)


func _log_text() -> String:
	var log_script := load(LOG_PATH)
	return str(log_script.text()) if log_script != null else ""


## Mira la pieza desde 1,2 m (como test_bloque_c y test_misiones_1_4). Prueba los cuatro lados: una pieza vecina puede tapar
## el rayo desde uno de ellos. Solo sigue cuando el foco del jugador es esta pieza; si no lo logra, la prueba falla (no pulsa E
## sobre otra cosa).
func _face(piece: Node3D, d: float) -> void:
	for side in [Vector3(0.0, 0.0, d), Vector3(0.0, 0.0, -d), Vector3(d, 0.0, 0.0), Vector3(-d, 0.0, 0.0)]:
		await _go(piece.global_position + Vector3(0.0, -0.6, 0.0) + side)
		var eye := _student.camera.global_position
		var dir := piece.global_position - eye
		_student.rotation.y = atan2(-dir.x, -dir.z)
		_student.camera.rotation.x = atan2(dir.y, Vector2(dir.x, dir.z).length())
		await _frames(3)
		if await _wait_until(func() -> bool: return _student.focused == piece, 30):
			return
	_check(false, "el jugador puede mirar %s desde 1,2 m" % piece.name)


func _go(pos: Vector3) -> void:
	_student.global_position = pos + Vector3(0, 1.0, 0)
	_student.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


## Escribe en el campo del panel del HUD y pulsa Enviar (la vía del jugador).
func _type(text: String) -> void:
	(_hud.get("_mission_input") as LineEdit).text = text
	(_hud.get("_mission_send") as Button).pressed.emit()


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
