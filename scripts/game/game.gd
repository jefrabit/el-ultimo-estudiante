extends Node
## Estado global de la partida: reloj, dificultad, progreso de la ruta y muerte.
## Autoload "Game". Valores tomados de docs/gdd/GDD_poliupe.md (6.9, 6.10, 6.12, 8.2).

signal clock_changed(minutes: float)
signal step_completed(step_id: String)
signal player_died
signal night_ended(victory: bool)
signal ghost_tier_changed(tier: int) ## el fantasma cambia de tramo al cruzar una hora del reloj (S8, GDD 5, 6.9); los relojes suenan
signal refused(reason: String) ## una puerta o un paso se niega por una llave que falta; el HUD lo muestra (GDD 6.2, 6.11)
signal key_taken(key_id: String) ## el estudiante consigue una llave (GDD 6.2)
signal optional_completed(optional_id: String, reward: Dictionary) ## una misión opcional se hace y cobra su recompensa (GDD 6.8)
signal caught_by_ghost ## el fantasma atrapa al estudiante: el screamer ya suena; luego va la consecuencia (minutos, muerte)

const SCREAMER := preload("res://scripts/fx/screamer.gd") ## screamer de captura (S4, T1)
const CATCH_SCREAMER_S := 0.8 ## duración del screamer al atrapar al estudiante
var _screamer = null ## screamer compartido, creado por screamer()

enum Difficulty { NOVATO, NORMAL, PESADILLA }

## Presets de dificultad (6.12).
const PRESETS := {
	Difficulty.NOVATO: {
		"battery_drain": 0.75,
		"ghost_speed": 0.8,
		"detection_m": 6.0,
		"director_interval_s": 120.0,
		"lost_minutes_on_death": 15.0,
	},
	Difficulty.NORMAL: {
		"battery_drain": 1.0,
		"ghost_speed": 1.0,
		"detection_m": 8.0,
		"director_interval_s": 90.0,
		"lost_minutes_on_death": 30.0,
	},
	Difficulty.PESADILLA: {
		"battery_drain": 1.5,
		"ghost_speed": 1.25,
		"detection_m": 10.0,
		"director_interval_s": 60.0,
		"lost_minutes_on_death": 45.0,
	},
}

## La noche va de 10:00 p. m. (minuto 0) a 3:00 a. m. (minuto 300 del juego).
const NIGHT_LENGTH_MIN := 300.0
## 1 hora de juego = 8 min reales (GDD 13, MVP: "8–10 min" por hora, propuesta): 1 minuto de juego = 8 s reales.
## Con 8 s la noche completa dura 40 min reales sin muertes en las tres dificultades (GDD 18: 20–40 min); el preset no cambia el reloj.
## Ojo: el drenaje de la batería (phone.gd) usa este mismo valor, así que se gasta un 12,5 % más deprisa en tiempo real (por minuto de juego no cambia).
const REAL_SECONDS_PER_GAME_MINUTE := 8.0

## Orden de la ruta de la demo (8.2). Cada paso exige que el anterior esté hecho.
const OPTIONAL_MISSIONS := preload("res://scripts/missions/optional_missions.gd") ## catálogo de las 8 opcionales (GDD 6.8, S4)
const DEMO_ROUTE := [
	"p3_sala_estudio_llave",
	"p3_laboratorio_herramienta",
	"p4_secretaria_herramienta",
	"p2_coordinacion_herramienta",
	"p1_aula_herramienta",
	"subsuelo_almacen_herramienta",
	"p3_pizarra_codigo",
	"p1_hall_salida",
]
const TOOLS_REQUIRED := 5
## Herramienta con nombre de cada paso de herramienta (GDD 6.8): cinco distintas, una por piso y la del subsuelo.
const TOOL_NAMES := {
	"p3_laboratorio_herramienta": "cable",
	"p4_secretaria_herramienta": "disco",
	"p2_coordinacion_herramienta": "memoria",
	"p1_aula_herramienta": "cargador",
	"subsuelo_almacen_herramienta": "carpeta",
}

## Llaves (GDD 6.2, 6.11, 8.2). Cada una tiene su id y el nombre que muestra el HUD.
const LAB_KEY := "laboratorio" ## tarjeta del laboratorio: la entrega el paso 1 (búsqueda y terminal, GDD 8.2) y abre el paso 2
const DEAN_KEY := "decano" ## llave del decano: la entrega el paso 3 (secretaría) y abre el paso 4 (data center)
const FINAL_KEY := "final" ## llave de la puerta principal: aparece tras el código del paso 7
const KEY_NAMES := {LAB_KEY: "llave del laboratorio", DEAN_KEY: "llave del decano", FINAL_KEY: "llave de la puerta principal"}
const KEY_GIVEN_BY_STEP := {"p3_sala_estudio_llave": LAB_KEY, "p4_secretaria_herramienta": DEAN_KEY}
const KEY_REQUIRED_BY_STEP := {"p3_laboratorio_herramienta": LAB_KEY, "p2_coordinacion_herramienta": DEAN_KEY}
const EXIT_STEP := "p1_hall_salida" ## puerta principal del hall (GDD 8.2, paso 8)
const ALT_EXIT_STEP := "p1_puerta_servicio" ## puerta de servicio del piso 1: segunda salida (GDD 6.11)
## Acceso por tiempo (GDD 6.11, 6.9): la puerta de servicio abre a las 12:00 a. m. y cierra a las 2:00 a. m. (minutos del reloj de la noche).
## Es el otro camino a la salida: pide la llave final (GDD 6.8) y, además, su tramo. Ver can_open_service_door().
const SERVICE_OPEN_MIN := 120.0
const SERVICE_CLOSE_MIN := 240.0
## Sitios candidatos de la llave final (GDD 6.11): cada partida elige uno con su semilla (final_key_seed).
## step: punto de la ruta que marca la sala; room y floor: textos de la pista (GDD 6.12).
const FINAL_KEY_SPOTS := [
	{"step": "p3_sala_estudio_llave", "room": "la Sala de Trabajo para estudiantes", "floor": "el piso 3"},
	{"step": "p3_laboratorio_herramienta", "room": "el laboratorio", "floor": "el piso 3"},
	{"step": "p1_aula_herramienta", "room": "el Aula 01", "floor": "el piso 1"},
	{"step": "subsuelo_almacen_herramienta", "room": "el depósito de limpieza", "floor": "el semisótano"},
]

## Tramos del fantasma por la hora del reloj (S8, GDD 5): minuto desde las 10:00 p. m. en que empieza cada tramo 1, 2 y 3.
## 10-11 p. m. = tramo 0 (ausente); 11 p. m.-1 a. m. = 1; 1-2 a. m. = 2; 2-3 a. m. = 3 (máxima presión).
const TIER_STARTS_MIN := [60.0, 180.0, 240.0]
const GHOST_TIER_SPEED := [0.0, 1.0, 1.15, 1.3] ## velocidad por tramo (0 = no persigue)
const GHOST_TIER_DIRECTOR := [0.0, 2.0, 1.0, 0.5] ## intervalo del director por tramo, por multiplicador del preset (más alto = aparece menos)

var difficulty: Difficulty = Difficulty.NORMAL
var game_minutes: float = 0.0 ## minutos transcurridos desde las 10:00 p. m.
var completed_steps: Array[String] = []
var tools_collected: int = 0 ## número de herramientas conseguidas (igual que tools.size() en la partida normal)
var tools: Array[String] = [] ## nombres de las herramientas conseguidas, en orden (GDD 6.8)
var lost_minutes: float = 0.0
var _announced_tier := 0 ## último tramo avisado con ghost_tier_changed (S8)
var finished := false
var keys: Array[String] = [] ## llaves que tiene el estudiante (GDD 6.2)
var optional_done: Array[String] = [] ## misiones opcionales ya hechas (GDD 6.8); no afectan a la ruta ni a la salida
var final_key_seed := 0 ## semilla de la llave final de esta partida (GDD 6.11); los tests la fijan antes de montar la escena

var last_safe_position: Vector3 = Vector3.ZERO
var has_last_safe := false
var secret_code := "0000" ## código del dato faltante (GDD 8.2, paso 4 -> paso 7)
var show_menu_on_load := true ## la escena principal empieza en el menú
var reduce_flicker := false ## opción de accesibilidad: sin parpadeo de las luces (C3; la expone D3)
## Opciones (D3, GDD 11), guardadas en user://opciones.cfg por OptionsStore.
const DEFAULT_MOUSE_SENSITIVITY := 0.0025
var mouse_sensitivity := DEFAULT_MOUSE_SENSITIVITY ## sensibilidad del ratón, 0.001 a 0.005
var master_volume := 1.0 ## volumen general, de 0 a 1
var subtitles := true ## subtítulos de la voz del fantasma


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_register_input_actions()
	secret_code = "%04d" % randi_range(0, 9999)
	final_key_seed = randi()
	OptionsStore.load_file()


## Controles de la demo (GDD 11). Se crean por código para que no dependan del editor.
func _register_input_actions() -> void:
	var bindings := {
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"run": [KEY_SHIFT],
		"interact": [KEY_E],
		"phone_music": [KEY_Q],
		"phone_flashlight": [KEY_F],
		"hide": [KEY_C],
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in bindings[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = keycode
			InputMap.action_add_event(action, ev)


func _process(delta: float) -> void:
	# El reloj de la noche se detiene en pausa (D1): este nodo procesa siempre, así que se mira aquí.
	if finished or get_tree().paused:
		return
	game_minutes += delta / REAL_SECONDS_PER_GAME_MINUTE
	clock_changed.emit(game_minutes + lost_minutes)
	refresh_ghost_tier()
	if game_minutes + lost_minutes >= NIGHT_LENGTH_MIN:
		finished = true
		night_ended.emit(false)


## Tramo del fantasma según la hora de la noche (S8, GDD 5): 0 ausente; 1 apariciones iniciales; 2 frecuentes; 3 máximo.
## Usa el mismo reloj que ven los relojes de pared: los minutos perdidos al morir cuentan. Las herramientas no lo cambian.
static func tier_for_minutes(total_minutes: float) -> int:
	var index := 0
	for start in TIER_STARTS_MIN:
		if total_minutes >= float(start):
			index += 1
	return index


func ghost_tier() -> int:
	return tier_for_minutes(game_minutes + lost_minutes)


## Avisa una sola vez de cada cambio de tramo (S8, GDD 6.9): cada cambio suena en todos los relojes.
## Lo llaman el cuadro de reloj, al sumar minutos perdidos y al morir, porque cualquiera puede cruzar una hora.
func refresh_ghost_tier() -> void:
	var tier := ghost_tier()
	if tier == _announced_tier:
		return
	_announced_tier = tier
	ghost_tier_changed.emit(tier)


## Velocidad del fantasma según su tramo (GDD 5). Devuelve 0 si está ausente.
func ghost_tier_multiplier() -> float:
	return GHOST_TIER_SPEED[ghost_tier()]


## Segundos entre acechos del director (GDD 9.3) según el tramo (por defecto, el actual) y la dificultad.
## Cuanto más alto el tramo, más seguido aparece. Tramo 0: 0 (no hay director).
func ghost_director_interval(tier: int = -1) -> float:
	var t := ghost_tier() if tier < 0 else tier
	return float(preset()["director_interval_s"]) * GHOST_TIER_DIRECTOR[t]


## Reinicia la partida (al reintentar o volver al menú).
func reset() -> void:
	game_minutes = 0.0
	completed_steps.clear()
	tools_collected = 0
	tools.clear()
	lost_minutes = 0.0
	_announced_tier = 0
	finished = false
	has_last_safe = false
	last_safe_position = Vector3.ZERO
	keys.clear()
	optional_done.clear()
	final_key_seed = randi()
	secret_code = "%04d" % randi_range(0, 9999)


func preset() -> Dictionary:
	return PRESETS[difficulty]


func clock_text() -> String:
	return clock_text_at(game_minutes + lost_minutes)


## Hora del reloj de la noche para unos minutos desde las 10:00 p. m. (los relojes de pared y los avisos usan esta misma).
static func clock_text_at(total_minutes: float) -> String:
	var total := int(floor(total_minutes)) + 22 * 60
	var hour := (total / 60) % 24
	var minute := total % 60
	var suffix := "p. m." if hour >= 12 else "a. m."
	var display_hour := hour % 12
	if display_hour == 0:
		display_hour = 12
	return "%d:%02d %s" % [display_hour, minute, suffix]


## Devuelve true si el paso se completó. Respeta el orden de la ruta de la demo y las llaves que exige (GDD 6.2, 6.11).
func complete_step(step_id: String) -> bool:
	if finished or completed_steps.has(step_id) or not is_next_step(step_id):
		return false
	if step_refusal(step_id) != "":
		return false
	if is_exit_step(step_id) and not can_open_exit(step_id):
		return false
	completed_steps.append(step_id)
	if step_id.ends_with("_herramienta"):
		tools.append(String(TOOL_NAMES.get(step_id, step_id)))
		tools_collected = tools.size()
	if KEY_GIVEN_BY_STEP.has(step_id):
		give_key(String(KEY_GIVEN_BY_STEP[step_id]))
	step_completed.emit(step_id)
	if is_exit_step(step_id):
		finished = true
		night_ended.emit(true)
	return true


## Una opcional está abierta si existe en el catálogo, no está hecha y la partida no terminó (GDD 6.8).
func is_optional_open(optional_id: String) -> bool:
	return not finished and not OPTIONAL_MISSIONS.find(optional_id).is_empty() and not optional_done.has(optional_id)


## Marca una opcional como hecha y emite su recompensa una sola vez. No completa ningún paso de la ruta.
func complete_optional(optional_id: String) -> bool:
	if not is_optional_open(optional_id):
		return false
	optional_done.append(optional_id)
	optional_completed.emit(optional_id, OPTIONAL_MISSIONS.reward_for(OPTIONAL_MISSIONS.find(optional_id), difficulty))
	return true


func is_next_step(step_id: String) -> bool:
	var index := completed_steps.size()
	if index >= DEMO_ROUTE.size():
		return false
	if DEMO_ROUTE[index] == step_id:
		return true
	# La última pieza de la ruta admite las dos salidas del piso 1 (GDD 6.11).
	return index == DEMO_ROUTE.size() - 1 and step_id == ALT_EXIT_STEP


## Salida del piso 1 (GDD 6.11): la principal o la de servicio; cualquiera completa la noche.
func is_exit_step(step_id: String) -> bool:
	return step_id == EXIT_STEP or step_id == ALT_EXIT_STEP


func next_step_id() -> String:
	var index := completed_steps.size()
	return DEMO_ROUTE[index] if index < DEMO_ROUTE.size() else ""


## Minutos del reloj de la noche que cuentan: los de juego más los perdidos al morir (GDD 6.9, 6.10).
func clock_minutes() -> float:
	return game_minutes + lost_minutes


## true si la puerta de servicio está en su tramo a esa hora del reloj (GDD 6.11). El cierre (2:00 a. m.) queda fuera.
static func service_door_open_at(total_minutes: float) -> bool:
	return total_minutes >= SERVICE_OPEN_MIN and total_minutes < SERVICE_CLOSE_MIN


func service_door_open() -> bool:
	return service_door_open_at(clock_minutes())


## Estado de la puerta de servicio para los avisos y el objetivo: "abre a las 12:00 a. m.", "abierta hasta las 2:00 a. m." o "cerró a las 2:00 a. m.".
func service_door_status() -> String:
	var total := clock_minutes()
	if total < SERVICE_OPEN_MIN:
		return "abre a las " + clock_text_at(SERVICE_OPEN_MIN)
	if total < SERVICE_CLOSE_MIN:
		return "abierta hasta las " + clock_text_at(SERVICE_CLOSE_MIN)
	return "cerró a las " + clock_text_at(SERVICE_CLOSE_MIN)


## Las dos salidas comparten la ruta: 5 herramientas y el código del paso 7 (GDD 6.11, 8.2).
func route_ready_for_exit() -> bool:
	return tools_collected >= TOOLS_REQUIRED and completed_steps.has("p3_pizarra_codigo")


## Puerta principal (GDD 8.2 paso 8, 6.11): la ruta lista y la llave final.
func can_open_final_door() -> bool:
	return route_ready_for_exit() and has_key(FINAL_KEY)


## Puerta de servicio (GDD 6.8, 6.11): la ruta lista, la llave final y su tramo horario. La llave vale para las dos salidas;
## el tramo es lo que la distingue de la principal (siempre abierta a cualquier hora).
func can_open_service_door() -> bool:
	return route_ready_for_exit() and has_key(FINAL_KEY) and service_door_open()


## Cada salida tiene su propio acceso (GDD 6.11, 18): la principal, la llave; la de servicio, el tramo horario.
func can_open_exit(step_id: String) -> bool:
	if step_id == EXIT_STEP:
		return can_open_final_door()
	if step_id == ALT_EXIT_STEP:
		return can_open_service_door()
	return false


func register_safe_position(pos: Vector3) -> void:
	last_safe_position = pos
	has_last_safe = true


## Suma minutos perdidos por errores en misiones (GDD 6.8: error = 10 min de juego).
func add_lost_minutes(minutes: float) -> void:
	lost_minutes += minutes
	clock_changed.emit(game_minutes + lost_minutes)
	refresh_ghost_tier()


## Captura (S4, T1): el screamer a pantalla completa suena ANTES de la consecuencia; la consecuencia no cambia.
func on_player_died() -> void:
	screamer().play(CATCH_SCREAMER_S)
	caught_by_ghost.emit()
	lost_minutes += preset()["lost_minutes_on_death"]
	refresh_ghost_tier() # 6.10: los minutos perdidos pueden cruzar una hora y cambiar el tramo
	player_died.emit()


## Screamer compartido (scripts/fx/screamer.gd): se crea la primera vez y vive en la raíz, así sobrevive a los cambios de escena.
func screamer():
	if _screamer == null or not is_instance_valid(_screamer):
		_screamer = SCREAMER.new()
		_screamer.name = "Screamer"
	if not _screamer.is_inside_tree():
		get_tree().root.add_child(_screamer)
	return _screamer


## true si el estudiante tiene la llave.
func has_key(key_id: String) -> bool:
	return keys.has(key_id)


## Entrega una llave una sola vez. Devuelve true si se entregó ahora.
func give_key(key_id: String) -> bool:
	if key_id == "" or keys.has(key_id):
		return false
	keys.append(key_id)
	key_taken.emit(key_id)
	return true


## Motivo por el que un paso o una salida no se puede usar ahora (llave que falta); "" si sí se puede (GDD 6.2, 6.11).
func step_refusal(step_id: String) -> String:
	if KEY_REQUIRED_BY_STEP.has(step_id) and not has_key(String(KEY_REQUIRED_BY_STEP[step_id])):
		return "Necesitás la " + String(KEY_NAMES[KEY_REQUIRED_BY_STEP[step_id]])
	if step_id == EXIT_STEP and not has_key(FINAL_KEY):
		return "Necesitás la " + String(KEY_NAMES[FINAL_KEY])
	if step_id == ALT_EXIT_STEP and not has_key(FINAL_KEY):
		return "Necesitás la " + String(KEY_NAMES[FINAL_KEY])
	if step_id == ALT_EXIT_STEP and not service_door_open():
		return "La puerta de servicio " + service_door_status()
	return ""


## Aviso de una negativa; el HUD lo muestra.
func refuse(reason: String) -> void:
	refused.emit(reason)


## Sitio de la llave final (GDD 6.11): la semilla elige un índice de FINAL_KEY_SPOTS. Misma semilla, mismo sitio.
static func pick_final_spot(seed_value: int, count: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng.randi_range(0, count - 1)


func final_key_count() -> int:
	return FINAL_KEY_SPOTS.size()


func final_key_index() -> int:
	return pick_final_spot(final_key_seed, FINAL_KEY_SPOTS.size())


## Paso de la ruta cuyo sitio tiene la llave final en esta partida.
func final_key_step() -> String:
	return String(FINAL_KEY_SPOTS[final_key_index()]["step"])


## Pista de la llave final según el preset (GDD 6.12): Novato nombra la sala; Normal, solo el piso; Pesadilla, ninguna.
## spot -1 usa el sitio de la partida.
func final_key_hint_for(level: int, spot: int = -1) -> String:
	var info: Dictionary = FINAL_KEY_SPOTS[final_key_index() if spot < 0 else spot]
	match level:
		Difficulty.NOVATO:
			return "Pista: la llave está en %s." % String(info["room"])
		Difficulty.NORMAL:
			return "Pista: la llave está en %s." % String(info["floor"])
	return ""


## Pista de la llave final de la dificultad activa.
func final_key_hint() -> String:
	return final_key_hint_for(difficulty)
