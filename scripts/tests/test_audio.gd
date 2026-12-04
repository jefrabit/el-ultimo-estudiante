extends Node
## Pruebas del audio ambiental (T7, GDD 12): capas de ambiente en bucle, sucesos (puertas, pasos lejanos) más
## frecuentes con el tramo y lejos del jugador, pingpong fantasma junto a su mesa, click de ajedrez en la jugada
## correcta y música de tensión que sube con la persecución y con el tramo. Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_audio.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. El director (scripts/audio/ambience_director.gd) se lee con
## get()/call() para que una prueba en rojo falle con un mensaje. Los disparos se cuentan con "sfx_plays" (Sfx).

const MAIN := preload("res://scenes/main.tscn")
const DIRECTOR_PATH := "res://scripts/audio/ambience_director.gd"
const SETTLE_FRAMES := 30 ## cuadros de física para que la escena se asiente
const WAIT_LIMIT := 1200
const SIM_S := 900.0 ## segundos simulados para contar sucesos (15 min de juego)
const SIM_STEP := 0.1 ## paso de la simulación (s)
const EVENT_MIN_M := 9.0 ## ningún suceso se oye a menos de esta distancia del estudiante (GDD 12, "lejanos")
const CHESS_STEP := "subsuelo_almacen_herramienta" ## paso de la mesa de ajedrez (GDD 8.2)
const CHESS_INDEX := 5 ## posición de CHESS_STEP en Game.DEMO_ROUTE
const LAYER_NAMES := ["hvac_player", "buzz_player", "wind_player", "tension_player"]

var _failures := 0
var _main: Node3D
var _student: Student
var _ghost: Ghost
var _director: Node


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	Game.tools_collected = 1
	Game.difficulty = Game.Difficulty.NORMAL
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.hud != null and _main._missions.size() == 6)
	_check(ready_ok, "la partida arranca con sus 6 misiones")
	if ready_ok:
		_student = _main.student
		_ghost = _main.ghost
		await _frames(SETTLE_FRAMES)
		await _start_director()
		if _director != null:
			_t1_layers()
			_t2_events()
			_t3_pingpong()
			_t4_chess()
			_t5_music()
	_finish()


## Crea el director y lo añade a la escena de prueba. Sin el archivo, la prueba falla con un mensaje.
func _start_director() -> void:
	print("T7 Audio ambiental")
	var script := load(DIRECTOR_PATH) as Script
	_check(script != null, "existe el director de ambiente (scripts/audio/ambience_director.gd)")
	if script == null:
		return
	_director = script.new() as Node
	add_child(_director)
	var found: bool = await _wait_until(func() -> bool: return bool(_director.call("refs_ready")), 300)
	_check(found, "el director encuentra al estudiante, al fantasma, la mesa de ajedrez y el ping-pong en la escena")
	if not found:
		_director = null
		return
	await _frames(2)
	_director.set_process(false) ## las pruebas avanzan el tiempo a mano, sin que el reloj real añada sucesos


## T1 (GDD 12, Ambiente): HVAC, zumbido fluorescente y viento en bucle, y la música de tensión sonando.
func _t1_layers() -> void:
	for layer in LAYER_NAMES:
		var p = _director.get(layer)
		_check(p is Node and p.stream != null, "la capa de ambiente %s existe y tiene sonido" % layer)
		_check(_plays(p) >= 1, "la capa %s suena desde que empieza la partida" % layer)
		_check(p.stream is AudioStreamOggVorbis and (p.stream as AudioStreamOggVorbis).loop, "la capa %s está en bucle" % layer)
	var buzz = _director.get("buzz_player")
	_check(buzz is AudioStreamPlayer3D, "el zumbido fluorescente es posicional (AudioStreamPlayer3D)")
	_director.call("advance", SIM_STEP)
	_check(_nearest_corridor_light(buzz.global_position) < 1.0, "el zumbido se pone junto a una luz de pasillo (%.2f m)" % _nearest_corridor_light(buzz.global_position))
	var tension = _director.get("tension_player")
	_check(tension is AudioStreamPlayer and tension.bus == "Master", "la música de tensión va al bus Master (respeta el volumen de opciones)")


## T2 (GDD 12, Sucesos; S5, GDD 5): puertas que se cierran y pasos lejanos a intervalos que se acortan con el tramo.
func _t2_events() -> void:
	var n0 := _simulate_tier(0)
	var n1 := _simulate_tier(1)
	var n3 := _simulate_tier(3)
	_check(n1 > 0 and n3 > n1 and n0 < n1, "los sucesos son más frecuentes con más tramo (tramo 0: %d, 1: %d, 3: %d en %d s)" % [n0, n1, n3, int(SIM_S)])
	var door = _director.get("door_player")
	var steps = _director.get("steps_player")
	_check(_plays(door) > 0 and _plays(steps) > 0, "hay puertas que se cierran y pasos lejanos (%d puertas, %d pasos)" % [_plays(door), _plays(steps)])
	var min_d: float = float(_director.get("event_min_distance"))
	_check(min_d >= EVENT_MIN_M - 0.01, "ningún suceso suena a menos de %.0f m del estudiante (mínimo %.1f m)" % [EVENT_MIN_M, min_d])


## T3 (GDD 12, Juegos): un rebote fantasmal de la pelota de ping-pong de vez en cuando, junto a la mesa.
func _t3_pingpong() -> void:
	var before := int(_director.get("ping_bounces"))
	_simulate_tier(1)
	var bounces := int(_director.get("ping_bounces")) - before
	var ping = _director.get("ping_player")
	_check(bounces > 0 and bounces <= 40, "el ping-pong rebota de vez en cuando, no sin parar (%d rebotes en %d s)" % [bounces, int(SIM_S)])
	_check(_plays(ping) == int(_director.get("ping_bounces")), "cada rebote del ping-pong suena una vez")
	var table := _main.find_child("Prop_pingpong", true, false) as Node3D
	_check(table != null and ping.global_position.distance_to(table.global_position) <= 2.5, "el rebote suena junto a la mesa de ping-pong")


## T4 (GDD 12, Juegos; prompt T7): cada jugada de ajedrez suena un click de pieza junto a la mesa, correcta o no.
## Se hace una jugada real del reto (ChessMission): antes se completan los pasos previos de la ruta para que sea el actual.
func _t4_chess() -> void:
	var chess := _chess_mission()
	_check(chess != null, "la mesa de ajedrez tiene su reto (ChessMission)")
	if chess == null:
		return
	Game.completed_steps.clear()
	for i in CHESS_INDEX:
		Game.completed_steps.append(Game.DEMO_ROUTE[i])
	_check(chess.is_current(), "el ajedrez es el paso actual de la ruta")
	var chess_player = _director.get("chess_player")
	var round: Dictionary = MissionRules.chess_round(RandomNumberGenerator.new())
	chess.open_with(round)
	var before := _plays(chess_player)
	chess.answer((int(round["correct"]) + 1) % (round["options"] as Array).size())
	_check(_plays(chess_player) == before + 1, "una jugada errónea de ajedrez suena el click de pieza")
	chess.open_with(round)
	before = _plays(chess_player)
	chess.answer(int(round["correct"]))
	_check(_plays(chess_player) == before + 1, "la jugada correcta suena el click de pieza")
	_check(Game.completed_steps.has(CHESS_STEP), "la jugada de mate completa el paso del sótano")
	var board := _main.find_child("Prop_ajedrez", true, false) as Node3D
	_check(board != null and chess_player.global_position.distance_to(board.global_position) <= 2.0, "el click suena sobre el tablero del sótano")


func _chess_mission() -> ChessMission:
	for m in _main._missions:
		if m is ChessMission:
			return m as ChessMission
	return null


## T5 (GDD 12, Propuesta): la música de tensión sube con la persecución y con el tramo, de forma suave.
func _t5_music() -> void:
	var tension = _director.get("tension_player")
	Game.tools_collected = 3 ## tramo 2
	_ghost.state = Ghost.State.VIGILIA
	_advance_s(6.0)
	var idle: float = tension.volume_db
	_ghost.state = Ghost.State.ACECHO
	_advance_s(6.0)
	var stalk: float = tension.volume_db
	_ghost.state = Ghost.State.PERSECUCION
	var step_before: float = tension.volume_db
	_director.call("advance", SIM_STEP)
	var step: float = absf(tension.volume_db - step_before)
	_check(step > 0.0 and step <= 2.0, "el cambio de volumen es suave (%.2f dB por décima)" % step)
	_advance_s(6.0)
	var chase: float = tension.volume_db
	_check(stalk > idle and chase > stalk, "la música sube al acechar y más al perseguir (vigilia %.1f, acecho %.1f, persecución %.1f dB)" % [idle, stalk, chase])
	_check(chase > idle + 5.0, "la música de persecución está clara por encima de la de vigilia")
	Game.tools_collected = 1
	_advance_s(6.0)
	var chase1: float = tension.volume_db
	Game.tools_collected = 5
	_advance_s(6.0)
	var chase3: float = tension.volume_db
	_check(chase3 > chase1 + 1.0, "con más tramo la persecución suena más fuerte (tramo 1 %.1f, tramo 3 %.1f dB)" % [chase1, chase3])
	_ghost.state = Ghost.State.VIGILIA
	Game.tools_collected = 1


## Sucesos (puertas y pasos) en SIM_S segundos simulados con el tramo dado.
func _simulate_tier(tier: int) -> int:
	Game.tools_collected = [0, 1, 3, 5][tier]
	var before := int(_director.get("events_fired"))
	_advance_s(SIM_S)
	return int(_director.get("events_fired")) - before


func _advance_s(seconds: float) -> void:
	for i in int(round(seconds / SIM_STEP)):
		_director.call("advance", SIM_STEP)


## Distancia de un punto a la luz de pasillo más cercana (en el plano).
func _nearest_corridor_light(point: Vector3) -> float:
	var best := INF
	for node in get_tree().root.find_children("LuzPasillo_*", "OmniLight3D", true, false):
		best = minf(best, Vector2(node.global_position.x - point.x, node.global_position.z - point.z).length())
	return best


func _plays(node: Node) -> int:
	if node == null:
		return -1
	return int(node.get_meta("sfx_plays", 0))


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
