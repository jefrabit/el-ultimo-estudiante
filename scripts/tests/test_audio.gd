extends Node
## Pruebas del audio ambiental (T7, GDD 12): capas de ambiente en bucle, sucesos (puertas, pasos lejanos) más
## frecuentes con el tramo y lejos del jugador, música de tensión que sube con la persecución y con el tramo. Ejecutar desde juego/:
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
	_set_tier(1)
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
	_check(found, "el director encuentra al estudiante y al fantasma en la escena")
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


## T5 (GDD 12, Propuesta): la música de tensión sube con la persecución y con el tramo, de forma suave.
func _t5_music() -> void:
	var tension = _director.get("tension_player")
	_set_tier(2)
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
	_set_tier(1)
	_advance_s(6.0)
	var chase1: float = tension.volume_db
	_set_tier(3)
	_advance_s(6.0)
	var chase3: float = tension.volume_db
	_check(chase3 > chase1 + 1.0, "con más tramo la persecución suena más fuerte (tramo 1 %.1f, tramo 3 %.1f dB)" % [chase1, chase3])
	_ghost.state = Ghost.State.VIGILIA
	_set_tier(1)


## Sucesos (puertas y pasos) en SIM_S segundos simulados con el tramo dado.
func _simulate_tier(tier: int) -> int:
	_set_tier(tier)
	var before := int(_director.get("events_fired"))
	_advance_s(SIM_S)
	return int(_director.get("events_fired")) - before


## S8 (usuario, "por reloj"): el tramo sale del reloj de la noche (Game.ghost_tier), no de las herramientas. Pone el reloj en un
## minuto de cada tramo (0 ausente; 1 desde 11 p. m.; 2 desde 1 a. m.; 3 desde 2 a. m.).
const TIER_MINUTES := [30.0, 90.0, 200.0, 260.0]


func _set_tier(tier: int) -> void:
	Game.lost_minutes = 0.0
	Game.game_minutes = TIER_MINUTES[tier]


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
