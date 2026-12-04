class_name AmbienceDirector
extends Node
## Director del audio ambiental (T7, GDD 12). Se añade a la escena y se resuelve solo: encuentra al estudiante y al
## fantasma por clase y los props "Prop_ajedrez" y "Prop_pingpong" por nombre, en tiempo de ejecución.
## - Ambiente en bucle: HVAC y viento (no posicionales) y zumbido fluorescente junto a la luz de pasillo más cercana.
## - Sucesos diegéticos: puertas que se cierran y pasos lejanos, a 9-16 m del estudiante, cada vez más seguido según el tramo.
## - Ping-pong fantasmal: un rebote de vez en cuando junto a la mesa de ping-pong.
## - Ajedrez: un click de pieza en cada jugada de la mesa del sótano, correcta o no (señal ChessMission.move_played).
## - Música de tensión: sube con la persecución (ACECHO < PERSECUCION/BUSQUEDA) y con el tramo, con un fundido suave.
##   Va al bus Master, así que sigue el volumen general de las opciones (OptionsStore).
## Los reproductores cuentan sus disparos con "sfx_plays" (Sfx), así que las pruebas headless los comprueban.

const HVAC := "res://assets_externos/sonido/hvac_ventilacion.ogg"
const BUZZ := "res://assets_externos/sonido/zumbido_fluorescente.ogg"
const WIND := "res://assets_externos/sonido/viento_exterior.ogg"
const TENSION := "res://assets_externos/sonido/tension_musica.ogg"
const DOOR := "res://assets_externos/sonido/puerta_cierre.ogg"
const CREAK := "res://assets_externos/sonido/puerta_crujido.ogg"
const CHESS := "res://assets_externos/sonido/pieza_ajedrez.ogg"
const PING := "res://assets_externos/sonido/pingpong_rebote.ogg"
const CHESS_PROP := "Prop_ajedrez"
const PINGPONG_PROP := "Prop_pingpong"
const CORRIDOR_LIGHTS := "LuzPasillo_*"
const LIGHT_HEIGHT_M := 0.9 ## los reproductores de la mesa suenan a esta altura sobre su punto

## Intervalo entre sucesos (s) por tramo 0 a 3 (S5, GDD 12): más tramo, más seguido.
const EVENT_INTERVAL_S := [Vector2(45.0, 90.0), Vector2(25.0, 50.0), Vector2(14.0, 28.0), Vector2(8.0, 16.0)]
const EVENT_MIN_M := 9.0 ## los sucesos suenan lejos del estudiante (GDD 12, "pasos lejanos")
const EVENT_MAX_M := 16.0
const DOOR_CHANCE := 0.5 ## la mitad de los sucesos son puertas y la otra mitad pasos
const PING_INTERVAL_S := Vector2(30.0, 60.0) ## "de vez en cuando" (GDD 12, Juegos)
const PING_PITCH := 0.8 ## más grave: el rebote suena fantasmal
const BUZZ_REPOSITION_S := 1.0 ## cada cuánto el zumbido se pone junto a la luz de pasillo más cercana al estudiante
## Música: volumen (dB) de vigilia por tramo 0 a 3, y suma por estado: vigilia/regreso, acecho, persecución/búsqueda.
const MUSIC_IDLE_DB := [-60.0, -34.0, -28.0, -24.0]
const MUSIC_LEVEL_DB := [0.0, 4.0, 10.0]
const MUSIC_DB_PER_S := 12.0 ## fundido: 12 dB por segundo, sin saltos
const MUTE_DB := -60.0

var student: Student
var ghost: Ghost
var hvac_player: AudioStreamPlayer
var buzz_player: AudioStreamPlayer3D
var wind_player: AudioStreamPlayer
var tension_player: AudioStreamPlayer
var door_player: AudioStreamPlayer3D
var steps_player: AudioStreamPlayer3D
var ping_player: AudioStreamPlayer3D
var chess_player: AudioStreamPlayer3D
var events_fired := 0 ## puertas y pasos disparados
var event_min_distance := INF ## distancia horizontal más corta de un suceso al estudiante
var last_event_position := Vector3.ZERO
var ping_bounces := 0

var _chess_prop: Node3D
var _chess_mission: ChessMission
var _ping_prop: Node3D
var _lights: Array[Node] = []
var _event_left := 0.0
var _ping_left := 0.0
var _buzz_left := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_build_players()
	for player in [hvac_player, buzz_player, wind_player, tension_player]:
		Sfx.play(player) ## capas de ambiente y música de fondo, en bucle desde el principio
	_event_left = _rand_in(EVENT_INTERVAL_S[0])
	_ping_left = _rand_in(PING_INTERVAL_S)


func _exit_tree() -> void:
	if _chess_mission != null and _chess_mission.move_played.is_connected(_on_move_played):
		_chess_mission.move_played.disconnect(_on_move_played)


func _process(delta: float) -> void:
	advance(delta)


## true cuando el director ya encontró al estudiante, al fantasma y las dos mesas.
func refs_ready() -> bool:
	_resolve()
	return student != null and ghost != null and _chess_prop != null and _ping_prop != null and _chess_mission != null


## Avanza el audio un paso de delta segundos. Lo llama _process; las pruebas lo llaman a mano.
func advance(delta: float) -> void:
	_resolve()
	var tier := Game.ghost_tier()
	_update_buzz(delta)
	if student != null:
		_update_events(delta, tier)
	_update_ping(delta)
	_update_music(delta, tier)


## Volumen (dB) de la música de tensión para un estado del fantasma y un tramo. Tramo 0 (ausente): en silencio.
static func music_target_db(state: int, tier: int) -> float:
	var t := clampi(tier, 0, 3)
	if t == 0:
		return MUTE_DB
	return MUSIC_IDLE_DB[t] + MUSIC_LEVEL_DB[_level_for(state)]


## Nivel de tensión del estado: 0 vigilia o regreso, 1 acecho, 2 persecución o búsqueda.
static func _level_for(state: int) -> int:
	match state:
		Ghost.State.ACECHO:
			return 1
		Ghost.State.PERSECUCION, Ghost.State.BUSQUEDA:
			return 2
	return 0


func _build_players() -> void:
	hvac_player = Sfx.make_player(self, "Ambiente_HVAC", HVAC, false, true) as AudioStreamPlayer
	hvac_player.volume_db = -14.0
	buzz_player = Sfx.make_player(self, "Ambiente_Zumbido", BUZZ, true, true) as AudioStreamPlayer3D
	buzz_player.volume_db = -12.0
	wind_player = Sfx.make_player(self, "Ambiente_Viento", WIND, false, true) as AudioStreamPlayer
	wind_player.volume_db = -18.0
	tension_player = Sfx.make_player(self, "Musica_Tension", TENSION, false, true) as AudioStreamPlayer
	tension_player.bus = "Master"
	tension_player.volume_db = MUTE_DB
	door_player = Sfx.make_player(self, "Suceso_Puerta", DOOR, true) as AudioStreamPlayer3D
	door_player.volume_db = -6.0
	steps_player = Sfx.make_player(self, "Suceso_Pasos", Sfx.FOOTSTEP, true) as AudioStreamPlayer3D
	steps_player.volume_db = -8.0
	ping_player = Sfx.make_player(self, "PingPong", PING, true) as AudioStreamPlayer3D
	ping_player.pitch_scale = PING_PITCH
	ping_player.volume_db = -8.0
	chess_player = Sfx.make_player(self, "Ajedrez_Pieza", CHESS, true) as AudioStreamPlayer3D
	chess_player.volume_db = -4.0


## Busca la escena: el estudiante y el fantasma por clase; las mesas por nombre. Se repite hasta encontrarlos.
func _resolve() -> void:
	if not is_inside_tree():
		return
	var root := get_tree().root
	if student == null:
		var students := root.find_children("*", "Student", true, false)
		if not students.is_empty():
			student = students[0] as Student
	if ghost == null:
		var ghosts := root.find_children("*", "Ghost", true, false)
		if not ghosts.is_empty():
			ghost = ghosts[0] as Ghost
	if _chess_prop == null:
		_chess_prop = root.find_child(CHESS_PROP, true, false) as Node3D
	if _ping_prop == null:
		_ping_prop = root.find_child(PINGPONG_PROP, true, false) as Node3D
	if _chess_mission == null:
		var missions := root.find_children("*", "ChessMission", true, false)
		if not missions.is_empty():
			_chess_mission = missions[0] as ChessMission
			_chess_mission.move_played.connect(_on_move_played)


## Zumbido fluorescente: se pone junto a la luz de pasillo más cercana al estudiante (GDD 12, "cerca de las luces").
func _update_buzz(delta: float) -> void:
	_buzz_left -= delta
	if _buzz_left > 0.0:
		return
	_buzz_left = BUZZ_REPOSITION_S
	var lights := _corridor_lights()
	if lights.is_empty():
		return
	var from := student.global_position if student != null else Vector3.ZERO
	var nearest: Node3D = null
	var best := INF
	for node in lights:
		var light := node as Node3D
		var d := _flat_distance(light.global_position, from)
		if d < best:
			best = d
			nearest = light
	buzz_player.global_position = nearest.global_position


func _corridor_lights() -> Array[Node]:
	if _lights.is_empty() and is_inside_tree():
		_lights = get_tree().root.find_children(CORRIDOR_LIGHTS, "OmniLight3D", true, false)
	return _lights


## Sucesos (GDD 12, "puertas que se cierran", "pasos lejanos"): cada intervalo depende del tramo (S5).
func _update_events(delta: float, tier: int) -> void:
	_event_left -= delta
	if _event_left > 0.0:
		return
	_event_left = _rand_in(EVENT_INTERVAL_S[clampi(tier, 0, 3)])
	var spot := _ring_point(student.global_position)
	if _rng.randf() < DOOR_CHANCE:
		door_player.stream = Sfx.load_stream(CREAK if _rng.randf() < 0.5 else DOOR)
		_fire_event(door_player, spot)
	else:
		_fire_event(steps_player, spot)


func _fire_event(player: AudioStreamPlayer3D, spot: Vector3) -> void:
	player.global_position = spot
	Sfx.play(player)
	events_fired += 1
	last_event_position = spot
	event_min_distance = minf(event_min_distance, _flat_distance(spot, student.global_position))


## Punto a una distancia aleatoria entre EVENT_MIN_M y EVENT_MAX_M del centro, en un ángulo aleatorio.
func _ring_point(center: Vector3) -> Vector3:
	var angle := _rng.randf() * TAU
	var d := _rng.randf_range(EVENT_MIN_M, EVENT_MAX_M)
	return center + Vector3(cos(angle), 0.0, sin(angle)) * d


## Rebote fantasmal de la pelota de ping-pong junto a su mesa, de vez en cuando (GDD 12, Juegos).
func _update_ping(delta: float) -> void:
	if _ping_prop == null:
		return
	_ping_left -= delta
	if _ping_left > 0.0:
		return
	_ping_left = _rand_in(PING_INTERVAL_S)
	ping_player.global_position = _ping_prop.global_position + Vector3(0.0, LIGHT_HEIGHT_M, 0.0)
	Sfx.play(ping_player)
	ping_bounces += 1


## Click de pieza en cada jugada de ajedrez, correcta o errónea (GDD 12, Juegos), junto a la mesa del sótano.
func _on_move_played(_correct: bool) -> void:
	if _chess_prop != null:
		chess_player.global_position = _chess_prop.global_position + Vector3(0.0, LIGHT_HEIGHT_M, 0.0)
	Sfx.play(chess_player)


## Música de tensión: el volumen se acerca al objetivo del estado y tramo a MUSIC_DB_PER_S dB por segundo.
func _update_music(delta: float, tier: int) -> void:
	var target := music_target_db(_ghost_state(), tier)
	tension_player.volume_db = move_toward(tension_player.volume_db, target, MUSIC_DB_PER_S * delta)


func _ghost_state() -> int:
	if ghost == null:
		return Ghost.State.VIGILIA
	return int(ghost.state)


func _rand_in(range_s: Vector2) -> float:
	return _rng.randf_range(range_s.x, range_s.y)


func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
