extends Node3D
## Escena raíz. Muestra el menú y, al jugar, monta el edificio real de la Facultad (scenes/mapa/edificio_real.tscn),
## el estudiante, el fantasma, los pasos de la demo, los props y el HUD.
## Todo se crea por código para que el prototipo sea reproducible sin depender de escenas binarias.

## Edificio real (T3): building_builder.gd construye muros, losas, escaleras y la malla de navegación desde recintos.json.
const MAP_SCENE := "res://scenes/mapa/edificio_real.tscn"
const SCARE_DIRECTOR := preload("res://scripts/fx/scare_director.gd") ## sustos programados de los pisos 3 y 4 (jugabilidad-pisos-3-4 T1)
const AMBIENT := "res://assets_externos/sonido/ambient_horror.ogg"
## Paso del sótano (GDD 8.2 paso 6; mobiliario-y-misiones S4.6, S7): búsqueda con linterna entre cajas del almacén. Sin ajedrez.
const BASEMENT_STEP := "subsuelo_almacen_herramienta"
## Cajas de la búsqueda del sótano, desde el punto del paso: la misión las proyecta a caminables (build_spots).
const BASEMENT_BOX_OFFSETS := [Vector3(0.9, 0.0, 0.0), Vector3(-0.9, 0.0, 0.0), Vector3(0.0, 0.0, 0.9), Vector3(0.0, 0.0, -0.9)]
## Circuito de la pizarra del Aula 01 (S4.5): la fórmula va en un panel contra una pared libre; las entradas y la salida, en el piso.
const CIRCUIT_BOARD_SIZE := Vector3(0.7, 0.5, 0.05)
const CIRCUIT_RAY_M := 7.0 ## alcance de los rayos que buscan la pared del aula (8 x 9 m): el punto de la ruta puede estar lejos de los muros
const CIRCUIT_BASE_M := 1.1 ## base del panel sobre el piso: a la altura de la vista, como el panel de breakers
const CIRCUIT_FRONT_M := 0.6 ## las entradas y la salida van a este metro frente a la pared (ronda 4: pegadas al muro, para que los caminos converjan en una franja)
const CIRCUIT_INPUT_S := [0.6, 1.2, 1.8] ## posición de las entradas A, B y C a lo largo de la pared, desde el punto de la pizarra: un extremo del muro (ronda 4)
const CIRCUIT_OUTPUT_S := 2.4 ## posición de la salida a lo largo de la pared, junto a las entradas
## La demo empieza en la sala de investigación (GDD 8.2, paso 1; S3), junto a su zona segura. Código de recinto (docs/edificio).
const SPAWN_ROOM := "N3-SALATRABAJO"
## El fantasma empieza en el otro laboratorio del piso 3, lejos del estudiante.
const GHOST_ROOM := "N3-R03"
const WALKABLE_OFFSET := 1.0 ## _walkable() devuelve el piso más un metro
const FADE_S := 1.0 ## duración del fundido a negro al morir (GDD 6.10 y prompt B6)
const WHISPER_SUBTITLE := "(susurro) vuelvo en 5 minutos..." ## subtítulo de la voz del fantasma (D3; el audio es un sustituto, Log L11)

## Pasos de la demo (GDD 8.2) en recintos reales del edificio (S3, S5, S6, decisiones de la unidad T3). Cada paso se nombra por
## código de recinto (docs/edificio/datos/recintos.json) y, si es una salida, por la puerta del recinto (`door`); `offset` va desde
## el centro del recinto. La posición real la resuelve el constructor (_place_of), no coordenadas fijas. Orden GDD 8.2: piso 3 -> 4 -> 2 -> 1 -> subsuelo -> 3 -> 1.
## [step_id, aviso, recinto, puerta ("" = centro), desplazamiento (m)]
const ROUTE_PLACES := [
	["p3_sala_estudio_llave", "Sala de investigación: busca la tarjeta", "N3-SALATRABAJO", "", Vector3.ZERO],
	["p3_laboratorio_herramienta", "Laboratorio (piso 3): escribe lo que imprime el programa", "N3-R01", "", Vector3.ZERO],
	["p4_secretaria_herramienta", "Secretaría (piso 4): llega a la PC sin ser visto y copia el archivo", "N4-SECRETARIA", "", Vector3.ZERO],
	["p2_coordinacion_herramienta", "Data center (piso 2): activa los 3 interruptores", "N2-DATACENTER", "", Vector3.ZERO],
	["p1_aula_herramienta", "Aula 01: resuelve el circuito de la pizarra", "N1-AULA01", "", Vector3.ZERO],
	["subsuelo_almacen_herramienta", "Sótano: busca la carpeta con la linterna encendida", "SS-DEPLIMPIEZA", "", Vector3.ZERO],
	["p3_pizarra_codigo", "Sala de investigación: escribe el código", "N3-SALATRABAJO", "", Vector3(1.5, 0.0, 1.5)],
	["p1_hall_salida", "Puerta principal: sal antes de las 3:00 a. m.", "N1-HALL", "N1-P07", Vector3.ZERO],
]

## Escondites (B2, GDD 6.6): [zona, paso de la sala]. Zonas: estudio, lab (laboratorios), aula (aula y CAEC), deposito.
## Cada sala de la ruta recibe HIDE_PER_ROOM escondites (GDD 6.6: 2 por sala como mínimo).
const HIDE_ROOMS := [
	["estudio", "p3_sala_estudio_llave"],
	["lab", "p3_laboratorio_herramienta"],
	["aula", "p4_secretaria_herramienta"],
	["lab", "p2_coordinacion_herramienta"],
	["aula", "p1_aula_herramienta"],
	["deposito", "subsuelo_almacen_herramienta"],
]
const HIDE_PER_ROOM := 2
const HIDE_GRID_M := 0.5 ## separación de la rejilla de candidatos alrededor de cada sala
const HIDE_RANGE_M := 4.5 ## los candidatos están a como mucho esta distancia del punto de la sala
const HIDE_IDEAL_M := 3.0 ## los sitios más cercanos a esta distancia se prueban primero
const HIDE_FLOOR_TOL_M := 0.5 ## un escondite está en el mismo piso que el punto de su sala (no en una rampa)
const HIDE_PIECE_CLEAR_M := 1.2 ## distancia mínima a una pieza de misión o punto de la ruta
const HIDE_GAP_M := 1.5 ## distancia mínima entre dos escondites
const HIDE_KEY_CLEAR_M := 0.6 ## distancia mínima a un sitio candidato de la llave: son puntos de 0.8 m, como las piezas opcionales

## Tipo de sala de cada paso de la ruta (contrato con furniture.gd: aula, estudio, laboratorio, datacenter, sigilo, deposito).
## El CAEC (paso 3, sigilo) es la secretaría con cubículos (GDD 8.1, piso 4); el data center (piso 2) tiene racks (GDD 8.1).
const ROUTE_ROOM_KINDS := [
	["p3_sala_estudio_llave", "estudio"],
	["p3_laboratorio_herramienta", "laboratorio"],
	["p4_secretaria_herramienta", "sigilo"],
	["p2_coordinacion_herramienta", "datacenter"],
	["p1_aula_herramienta", "aula"],
	["subsuelo_almacen_herramienta", "deposito"],
]

## Zonas seguras (GDD 6.5): una por piso 1 a 4 y ninguna en el sótano. [id, x, y, z]. Salas (README, nombres del GDD):
## piso 1 = Aula A-01 (planta_baja, junto al aula); piso 2 = sala de servidores (laboratorio_sistemas); piso 3 = sala de
## investigación (sala_estudio); piso 4 = secretaría / sala de reuniones (caec).
const SAFE_ZONES := [
	["N1-AULA01"],
	["N2-OFDECANO"],
	["N3-SALATRABAJO"],
	["N4-SALAREUNIONES"],
]
const SAFE_LAMP_COLOR := Color(1.0, 0.78, 0.5)
const SAFE_LAMP_ENERGY := 1.4
const SAFE_LAMP_RANGE_M := 5.0
## Alturas de los pisos de la ruta (medidas en la malla, README): planta baja, 2, 3, 4 y sótano.
## Pisos de la ruta y de las zonas, por nivel del edificio (la altura la da el constructor: level_y).
const FLOOR_LEVEL_CODES := ["N1", "N2", "N3", "N4", "SS"] ## planta baja, 2, 3, 4 y sótano
const BUILDING_CHANGES := preload("res://scripts/world/building_changes.gd") ## barricadas tras la muerte (GDD 6.10) y ascensor fuera de servicio (GDD 6.11)
const CLOCK_STAIR_M := 5.0 ## un reloj va a este alcance o menos de un pie o nosing de la escalera de su piso (GDD 6.9)

## Props decorativos (GDD 10). S2 y S7 (usuario): sin ping-pong ni ajedrez. La mesa de ping-pong salió de la escena (F12) y el
## ajedrez del sótano se quitó con su misión (mobiliario-y-misiones T4).
const PROPS := []

## Puertas de salida (F10, GDD 8.2): marco CC0 de Kenney Furniture Kit (doorway.glb) a 2.1 m de alto, pegado a un muro, con una
## hoja de madera. Sin colisión: el muro ya bloquea, y así no cambian A2/A3 (test_modelos). Las puertas dejan de ser juguetes
## sueltos en medio de la sala.
const DOOR_FRAME_MODEL := "res://assets_externos/modelos/furniture/doorway.glb"
const DOOR_HEIGHT_M := 2.1 ## alto del marco; la hoja mide 2.05 m
const DOOR_LEAF_SIZE := Vector3(0.9, 2.05, 0.03)
const DOOR_LEAF_COLOR := Color(0.36, 0.25, 0.16)
const DOOR_WALL_M := 6.0 ## alcance para buscar el muro de una puerta
## Ascensor fuera de servicio (F11): el aviso va en dos líneas para que quepa en el panel de 1.3 m (antes se cortaba).
const ELEVATOR_SIGN_PIXEL_M := 0.0045
const ELEVATOR_WALL_AWAY_M := 2.5 ## el ascensor va a este alejamiento o más de la puerta de salida (no en el mismo muro)
const WALL_HITS_RAYS := 24
const WALL_STEPS := ["p1_aula_herramienta", "p3_sala_estudio_llave"] ## pasos cuyo punto va contra un muro (ronda 3)
const WALL_STEP_M := 0.5 ## distancia del punto del paso al muro (m; el navmesh queda a 0.4 m)
const WALL_STEP_DOOR_M := 1.5 ## el muro del punto no tiene un vano a menos de esto
var _wall_steps := {} ## paso → {p, n}: punto contra el muro y normal hacia la sala (ver _wall_step)
var _wall_rooms := {} ## recinto → {p, n} (ver _wall_point_of_room)
const WALL_SAFE_ROOMS := ["N1-AULA01", "N3-SALATRABAJO"] ## zonas seguras que van contra el muro (su centro bloquea las filas del aula, ronda 3)
const KEY_MODEL := "res://assets_externos/modelos/kenney_platformer/key.glb"
const KEY_SCALE := 0.25 ## el modelo mide 0.38 m de largo: queda 9.5 cm
const KEY_OFFSET := Vector3(1.0, 0.0, 1.0) ## la llave queda en el piso, junto al punto de revisión de la sala de estudio
const KEY_GLOW_M := 1.5 ## alcance de la luz suave que la hace visible
## Lámpara de techo del pasillo (T4, Kenney Furniture Kit lampSquareCeiling.glb): lado mayor de 0.30 m, colgada del tubo de luz.
const CEILING_LAMP_MODEL := "res://assets_externos/modelos/furniture/lampSquareCeiling.glb"
const CEILING_LAMP_SIDE_M := 0.30
## Borde inferior de la lámpara sobre el piso: 2.3 m, por encima de la cabeza del estudiante (1.8 m) y bajo el techo.
## Antes colgaba de la altura del tubo (2.4 m) con el borde inferior a 1.82 m: encima de la cara del estudiante, en la sala.
const CEILING_LAMP_BOTTOM_M := 2.3
const FURNITURE_SCRIPT := preload("res://scripts/world/furniture.gd")
const FURNITURE_ROOMS := preload("res://scripts/world/furniture_rooms.gd") ## tipo de mobiliario de cada recinto (T1, S3)
const TOOL_PROPS := preload("res://scripts/missions/tool_props.gd") ## visual de cada herramienta con nombre (GDD 6.8)
const NARRATIVA := preload("res://scripts/narrative/narrative_data.gd") ## textos de la historia (GDD 7): intro, notas, finales y muerte
const NARRATIVE_INTRO := preload("res://scripts/narrative/narrative_intro.gd") ## introducción tras Jugar (GDD 7)
const NOTE := preload("res://scripts/narrative/note.gd") ## nota legible con E (GDD 7)
const DATA_CENTER_SCREEN := preload("res://scripts/narrative/data_center_screen.gd") ## pantalla del data center: pista en Normal (GDD 6.12)
const MONITOR_MODEL := "res://assets_externos/modelos/furniture/computerScreen.glb" ## Kenney Furniture Kit, CC0
const MONITOR_SIDE_M := 0.6 ## lado mayor del monitor (m)
const MONITOR_BASE_M := 1.1 ## base del monitor sobre el piso: la pantalla queda a la altura de la vista
const PANEL_BASE_M := 1.1 ## base del panel de breakers sobre el piso (S9): mismo nivel que el monitor, a la altura de la vista
const PANEL_FRONT_M := 0.5 ## la pieza del panel (su origen en el piso) queda este metro frente al muro, del lado de la sala
var _breaker_panel: Interactable ## panel de breakers del data center (S9); el monitor no se pone en su pared
const MONITOR_RAY_M := 4.0 ## alcance de los rayos que buscan la pared del data center
const NOTE_GLOW := Color(1.0, 0.95, 0.8) ## luz cálida y suave de las notas
const NOTE_CLEAR_M := 1.5 ## distancia mínima de una nota a una pieza de la ruta u otra nota
const STEP_GLOW := Color(1.0, 0.8, 0.4) ## resplandor cálido de los puntos de la ruta (T4)
## Segunda salida del piso 1 (GDD 6.11, 13; S11): otra puerta exterior real de la planta baja. Se eligió N1-AULA02 / N1-P04
## (la única exterior de N1 fuera del Aula 01 y del hall; su vano del dato es de 0.70 m y el juego lo ensancha a 1.00 m). Como la
## principal, exige la llave final y completa la noche. Mismo formato que ROUTE_PLACES: [paso, aviso, recinto, puerta, desplazamiento].
const SERVICE_DOOR := ["p1_puerta_servicio", "Puerta de servicio: sal por el patio", "N1-AULA02", "N1-P04", Vector3.ZERO]
const SERVICE_DOOR_OPEN_ANGLE := -PI * 0.5 ## la hoja de la puerta de servicio gira 90 grados al abrir (GDD 6.11, T7d)
## Sitios de la llave final alrededor de su sala (desplazamientos): el primero libre, caminable y lejos de piezas y notas gana.
const FINAL_KEY_OFFSETS := [Vector3(1.2, 0, -1.2), Vector3(-1.2, 0, 1.2), Vector3(1.6, 0, 1.6), Vector3(-1.6, 0, -1.6), Vector3(2.0, 0, 0), Vector3(0, 0, 2.0)]
const FINAL_KEY_SCRIPT := preload("res://scripts/missions/final_key.gd")
const OPTIONAL_MISSIONS := preload("res://scripts/missions/optional_missions.gd") ## 2 misiones opcionales por piso con pistas y recompensa (GDD 6.8, S4) ## pieza FinalKey (Interactable con refresh); preload porque su class_name aún no está en la caché global

var student: Student
var ghost: Ghost
var _edificio = null ## edificio real (scenes/mapa/edificio_real.tscn, building_builder.gd): recintos, puertas, pisos y escaleras por código
var hud: CanvasLayer
var menu: Menu
var _pause: PauseMenu ## menú de pausa con Esc (D1)
var _world: Node3D
var _ambient: AudioStreamPlayer
var _fade_rect: ColorRect ## fundido a negro de la muerte (B6)
var _death_label: Label ## texto corto de la pantalla de muerte (GDD 6.10), sobre el fundido
var _intro = null ## introducción narrativa tras Jugar (GDD 7); null antes de pulsar Jugar
var _points: Array[Interactable] = [] ## los 8 pasos de la ruta (GDD 8.2)
var _exit_points: Array[Interactable] = [] ## salidas del piso 1 que no son pasos: la puerta de servicio (GDD 6.11)
var _code_point: Interactable
var _final_key = null ## FinalKey: llave de la puerta principal, aparece tras el código en el sitio de la semilla (GDD 6.11)
var _breaker_center := Vector3.ZERO ## centro del panel de breakers en el mundo; el dígito del paso 4 va a su lado
var _breaker_normal := Vector3.ZERO ## normal del muro del panel, hacia la sala (Vector3.ZERO si no se puso)
var _circuit_center := Vector3.ZERO ## centro del panel del circuito del aula; el dígito del paso 5 va a su lado
var _circuit_normal := Vector3.ZERO ## normal del muro del circuito, hacia la sala (Vector3.ZERO si no se puso)
var building: Node ## cambios del edificio tras cada muerte (GDD 6.10) y ascensor fuera de servicio (GDD 6.11)
var _missions: Array[Mission] = []
var _optional_missions: Array[Mission] = [] ## opcionales (GDD 6.8): no son pasos de la ruta, así que no están en _missions
var _corridor_lights: Array[OmniLight3D] = [] ## luces de pasillo (C3), en el mismo orden que sus contadores de parpadeo
var _flicker_timers: Array[float] = []
var _blink_left: Array[float] = []
var _rng := RandomNumberGenerator.new()
var _service_open := false ## la puerta de servicio se puede usar (llave y tramo): mueve la hoja y el punto (T7d)
var _service_window := false ## el tramo horario de la puerta de servicio: lo que anuncia el HUD al cruzar 12:00 o 2:00 a. m. (T7d)


func _ready() -> void:
	if Game.show_menu_on_load:
		_show_menu()
	else:
		start_game()


func _show_menu() -> void:
	menu = Menu.new()
	add_child(menu)
	menu.start_requested.connect(_on_start_requested)
	menu.show_main_menu()


func _on_start_requested() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	menu.queue_free()
	_start_intro()
	start_game()


## Introducción (GDD 7): premisa y tono en pantallas de texto. Espacio/E/clic avanzan; Esc salta. Quita el control
## del estudiante hasta que termina (main.gd lo bloquea también si la partida aún se monta).
func _start_intro() -> void:
	_intro = NARRATIVE_INTRO.new()
	_intro.name = "Introduccion"
	add_child(_intro)
	_intro.finished.connect(_on_intro_finished)
	_intro.start(NARRATIVA.INTRO)


func _intro_playing() -> bool:
	return _intro != null and _intro.is_playing()


func _on_intro_finished() -> void:
	if student != null:
		student.input_locked = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func start_game() -> void:
	_world = Node3D.new()
	_world.name = "World"
	add_child(_world)

	var map = (load(MAP_SCENE) as PackedScene).instantiate()
	_world.add_child(map) # el constructor arma el edificio en _ready (muros, losas, escaleras, navegación)
	_edificio = map
	SCARE_DIRECTOR.install(_world, _edificio) # sustos programados N3/N4
	# Esperar a que la malla de navegación esté horneada y sincronizada (navigation_ready, T2) antes de colocar nada sobre ella.
	await map.navigation_ready()

	_build_night()
	_build_fade()
	student = _build_student()
	_world.add_child(student)
	student.global_position = _spawn_position()
	student.input_locked = _intro_playing()

	ghost = _build_ghost()
	_world.add_child(ghost)
	ghost.global_position = _walkable(_edificio.room_center(GHOST_ROOM))
	await get_tree().physics_frame
	ghost.setup(student)
	ghost.whispered.connect(_on_ghost_whisper)

	_place_safe_zones()
	_place_demo_points()
	_place_props()
	_place_mission_models()
	_start_ambient()
	_world.add_child(AmbienceDirector.new()) ## capas de ambiente, sucesos y música de tensión (T7, GDD 12)

	hud = preload("res://scripts/hud/hud.gd").new() as CanvasLayer
	add_child(hud)
	hud.bind(student)
	hud.code_submitted.connect(_on_code_submitted)
	student.hide_refused.connect(func(reason: String) -> void: hud.show_message(reason))
	_build_pause_menu()
	_build_missions()
	_build_optional_missions()
	_place_code_clues() # S4.7: los dígitos del código son del mundo; los deja cada misión de la ruta
	_place_notes() # GDD 7: las notas se colocan después de las piezas y antes que escondites y mobiliario
	_place_final_key() # GDD 6.11: la llave final va en el sitio de la semilla, después de las notas y antes que escondites y mobiliario
	# L7 (y D2): misiones, notas y llaves existen antes del mobiliario; el mobiliario evita sus sitios en vez de quitarse después.
	_place_furniture()
	_place_hide_spots() # S3: los escondites van detrás de pizarras móviles, mesas y cubículos ya colocados
	_place_wall_clocks()
	_place_data_center_screen() # GDD 6.12: la pista de Normal va en la pantalla del data center, no en el teléfono
	_place_building_changes()
	if not Game.ghost_tier_changed.is_connected(_on_ghost_tier_changed):
		Game.ghost_tier_changed.connect(_on_ghost_tier_changed) # S5, GDD 6.9: cada cambio de tramo suena en todos los relojes
	_place_corridor_lights()
	_place_emergency_lights()
	_place_basement_emergency_lights() # GDD 10: el sótano sin reloj también tiene luz de emergencia (C3: su almacén sigue a oscuras)
	Game.step_completed.connect(func(_id: String): _on_step_changed())
	_on_step_changed()
	Game.player_died.connect(_on_player_died)
	Game.night_ended.connect(_on_night_ended)
	if not Game.clock_changed.is_connected(_on_clock_changed):
		Game.clock_changed.connect(_on_clock_changed) # GDD 6.11: la puerta de servicio abre y cierra con el reloj
	_service_open = Game.can_open_service_door()
	_service_window = Game.service_door_open()
	_refresh_service_door()


func _process(delta: float) -> void:
	_update_corridor_flicker(delta)


## Parpadeo (C3): las luces a GHOST_FLICKER_M o menos del fantasma parpadean cada cuadro; las marcadas
## parpadean al azar; con Game.reduce_flicker todas quedan fijas en su intensidad base.
func _update_corridor_flicker(delta: float) -> void:
	for i in _corridor_lights.size():
		var light := _corridor_lights[i]
		var level: float = float(light.get_meta("energia_base", 1.0))
		if Game.reduce_flicker:
			light.light_energy = level
			continue
		if ghost != null and light.global_position.distance_to(ghost.global_position) <= GHOST_FLICKER_M:
			light.light_energy = level * _rng.randf_range(0.1, 1.0)
			continue
		if not bool(light.get_meta("parpadea", false)):
			light.light_energy = level
			continue
		_flicker_timers[i] -= delta
		if _flicker_timers[i] <= 0.0:
			_flicker_timers[i] = _rng.randf_range(0.8, 3.0)
			_blink_left[i] = 0.08
		if _blink_left[i] > 0.0:
			_blink_left[i] -= delta
			light.light_energy = level * 0.1
		else:
			light.light_energy = level


## Menú de pausa (D1): Esc lo abre y cierra; con un panel abierto, Esc solo cierra el panel.
func _build_pause_menu() -> void:
	_pause = PauseMenu.new()
	_pause.name = "MenuPausa"
	add_child(_pause)
	_pause.panel_closer = Callable(hud, "close_open_panel")
	_pause.can_open = Callable(self, "_can_pause")
	_pause.restart_requested.connect(_restart_run)
	_pause.menu_requested.connect(_to_main_menu)


func _can_pause() -> bool:
	return not Game.finished and not _intro_playing()


## Reiniciar desde la pausa: partida nueva en la misma escena.
func _restart_run() -> void:
	get_tree().paused = false
	Game.show_menu_on_load = false
	Game.reset()
	get_tree().reload_current_scene()


## Menú principal desde la pausa: vuelve a la pantalla de inicio con una partida nueva.
func _to_main_menu() -> void:
	get_tree().paused = false
	Game.show_menu_on_load = true
	Game.reset()
	get_tree().reload_current_scene()


## Susurro del fantasma (D3): subtítulo solo si la opción está activada.
func _on_ghost_whisper() -> void:
	if Game.subtitles and hud != null:
		hud.show_subtitle(WHISPER_SUBTITLE)


func _on_night_ended(victory: bool) -> void:
	if student:
		student.input_locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu = Menu.new()
	add_child(menu)
	menu.retry_requested.connect(func():
		Game.show_menu_on_load = false
		Game.reset()
		get_tree().reload_current_scene())
	menu.menu_requested.connect(func():
		Game.show_menu_on_load = true
		Game.reset()
		get_tree().reload_current_scene())
	menu.show_end(victory)


## Spawn: el centro de la sala de investigación (SPAWN_ROOM), sobre la malla.
func _spawn_position() -> Vector3:
	return _walkable(_edificio.room_center(SPAWN_ROOM)) + Vector3(0, 0.4, 0)


## Punto caminable más cercano: lo proyecta sobre la malla de navegación y luego al suelo real.
## Las alturas de PoliMap son de etiquetas flotantes, no del piso; esto garantiza que el jugador
## y el fantasma puedan llegar a cada punto.
func _walkable(point: Vector3) -> Vector3:
	var nav_map := get_world_3d().navigation_map
	var on_nav := NavigationServer3D.map_get_closest_point(nav_map, point)
	if on_nav == Vector3.ZERO and point.length() > 1.0:
		return _snap_to_floor(point)
	return _snap_to_floor(on_nav)


## Busca el suelo bajo un punto con un rayo hacia abajo. Devuelve el punto un metro por encima.
## Ventana de +-3 m: evita tomar techos pero tolera salas a distinta altura.
## Ignora al estudiante, al fantasma y las piezas: el estudiante ya está en el spawn cuando se colocan
## las piezas, y los cuerpos nuevos aún no tienen su posición en el servidor de física (quedan en el origen).
func _snap_to_floor(point: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var from := Vector3(point.x, point.y + 3.0, point.z)
	var to := Vector3(point.x, point.y - 3.0, point.z)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = _snap_exclusions()
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return point
	return hit["position"] + Vector3(0, 1.0, 0)


## Cuerpos que el rayo de `_snap_to_floor` debe ignorar: estudiante, fantasma, piezas interactivas y rampas de escalera
## (StairRamps: son superficies para caminar, no el piso real; el piso lo dan la malla y las plantas).
func _snap_exclusions() -> Array[RID]:
	var out: Array[RID] = []
	if student != null:
		out.append(student.get_rid())
	if ghost != null:
		out.append(ghost.get_rid())
	if _world != null:
		for node in _world.find_children("*", "Interactable", true, false):
			out.append((node as CollisionObject3D).get_rid())
	return out


func _place_demo_points() -> void:
	for entry in ROUTE_PLACES:
		_points.append(_add_route_point(entry))
	# Segunda salida (GDD 6.11): no es uno de los 8 pasos de GDD 8.2, así que va aparte de _points.
	_exit_points.append(_add_route_point(SERVICE_DOOR))


## Punto de la ruta: un Interactable con su marcador y su sitio caminable. entry = [paso, aviso, x, y, z].
func _add_route_point(entry: Array) -> Interactable:
	var point := Interactable.new()
	point.step_id = entry[0]
	point.prompt = entry[1]
	point.needs_code = entry[0] == "p3_pizarra_codigo"
	point.name = "Step_%s" % entry[0]
	point.add_child(_step_marker(entry[0]))
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 1.2, 0.8)
	shape.shape = box
	point.add_child(shape)
	_world.add_child(point)
	point.global_position = _walkable(_demo_pos(entry[0])) - Vector3(0, 0.4, 0)
	point.used.connect(_on_step_used)
	point.code_requested.connect(_on_code_requested)
	return point


## Tramo del fantasma subido (S5, GDD 6.9): suena la campanada de todos los relojes que están en la escena.
func _on_ghost_tier_changed(tier: int) -> void:
	for node in get_tree().get_nodes_in_group("wall_clocks"):
		if is_instance_valid(node) and node.is_inside_tree():
			(node as WallClock).ring(tier)


## Puerta de servicio (GDD 6.8, 6.11): la hoja y el punto siguen si se puede usar (llave y tramo); el HUD avisa al cruzar 12:00 o 2:00 a. m.
func _on_clock_changed(_minutes: float) -> void:
	var usable := Game.can_open_service_door()
	if usable != _service_open:
		_service_open = usable
		_refresh_service_door()
		_refresh_points()
	var window := Game.service_door_open()
	if window == _service_window:
		return
	_service_window = window
	if hud == null:
		return
	if not window:
		hud.show_message("La puerta de servicio %s" % Game.service_door_status(), 4.0)
	elif Game.has_key(Game.FINAL_KEY):
		hud.show_message("La puerta de servicio se abre: sal por el patio, %s" % Game.service_door_status(), 4.0)
	else:
		hud.show_message("La puerta de servicio abre a su tramo, pero necesitás la llave de la puerta principal", 4.0)


## Hoja y punto de la puerta de servicio según su tramo: abierta, la hoja gira hacia la sala; el punto dice cuándo abre o cierra.
func _refresh_service_door() -> void:
	var door: Node3D = null
	if _world != null:
		door = _world.get_node_or_null("PuertaServicio") as Node3D
	var hinge: Node3D = null
	if door != null:
		hinge = door.get_node_or_null("Bisagra") as Node3D
	if hinge != null:
		hinge.rotation.y = SERVICE_DOOR_OPEN_ANGLE if _service_open else 0.0
	var point := _anchor(String(SERVICE_DOOR[0]))
	if point != null:
		point.prompt = _service_prompt()


## Texto del punto de la puerta de servicio ("[E]" lo pone el HUD): qué falta (la llave) y cuándo abre.
func _service_prompt() -> String:
	if not Game.has_key(Game.FINAL_KEY):
		return "Puerta de servicio: necesitás la llave de la puerta principal (%s)" % Game.service_door_status()
	if _service_open:
		return "Puerta de servicio: sal por el patio (%s)" % Game.service_door_status()
	return "Puerta de servicio: %s" % Game.service_door_status()


## Al cambiar de paso: refresca las piezas y muestra las instrucciones de la misión nueva.
func _on_step_changed() -> void:
	_refresh_points()
	CodeClue.refresh(get_tree())
	for m in _missions:
		if m.is_current():
			m.intro()


## Solo las piezas del paso siguiente se ven y se pueden tocar: evita choques entre pasos en la misma sala.
func _refresh_points() -> void:
	for point in _all_points():
		# Las opcionales (GDD 6.8) no dependen de la ruta: su misión controla sus piezas.
		if not OPTIONAL_MISSIONS.find(point.step_id).is_empty():
			continue
		# Con is_next_step, las dos salidas del piso 1 (principal y de servicio) quedan activas a la vez (GDD 6.11).
		point.active = Game.is_next_step(point.step_id)
		point.apply_state()
	if _final_key != null:
		_final_key.refresh()
	for node in get_tree().get_nodes_in_group(DATA_CENTER_SCREEN.GROUP):
		(node as Node).call("refresh") # la pista de Normal sale de la cara de la pantalla cuando el estudiante tiene la llave


## Puntos de la ruta más las piezas de cada misión.
func _all_points() -> Array[Interactable]:
	var all: Array[Interactable] = []
	all.append_array(_points)
	all.append_array(_exit_points)
	for m in _missions:
		all.append_array(m.parts)
	for m in _optional_missions:
		all.append_array(m.parts)
	return all


func _anchor(step_id: String) -> Interactable:
	for point in _points + _exit_points:
		if point.step_id == step_id:
			return point
	return null


## Posición (sin proyectar) de un paso de la ruta o de la puerta de servicio: centro del recinto o puerta del recinto, desde el edificio real.
func _demo_pos(step_id: String) -> Vector3:
	if step_id in WALL_STEPS:
		return _wall_step(step_id)["p"]
	return _room_pos(step_id)


## Punto desde el que el mobiliario busca la cobertura de un paso (mesa y pizarra para esconderse): el punto del paso si va contra
## un muro (WALL_STEPS; la cobertura del centro quedaba fuera de su alcance de escondites), y si no, Vector3.INF (el centro).
func _cover_point(step_id: String) -> Vector3:
	if step_id in WALL_STEPS:
		return _walkable(_demo_pos(step_id))
	return Vector3.INF


## Centro de la sala del paso (sin el desplazamiento contra el muro): lo usan el mobiliario, las llaves y los escondites.
func _room_pos(step_id: String) -> Vector3:
	for entry in ROUTE_PLACES + [SERVICE_DOOR]:
		if entry[0] == step_id:
			return _place_of(entry[2], entry[3], entry[4])
	return Vector3.ZERO


## Punto del paso contra un muro (T, ronda 3): a WALL_STEP_M del muro más cercano que no sea de pizarra ni de vano, mirando a la
## sala. Así el centro de la sala queda libre para el mobiliario. Devuelve {p: punto, n: normal del muro hacia la sala}.
func _wall_step(step_id: String) -> Dictionary:
	if _wall_steps.has(step_id):
		return _wall_steps[step_id]
	var res := _wall_point_of_room(_recinto_of(step_id))
	_wall_steps[step_id] = res
	return res


## Punto contra un muro de un recinto (ver _wall_step): {p, n}. Sin muro libre, p es el centro del recinto y n es cero.
func _wall_point_of_room(code: String) -> Dictionary:
	if _wall_rooms.has(code):
		return _wall_rooms[code]
	var center := _walkable(_edificio.room_center(code))
	var floor_y := center.y - WALKABLE_OFFSET
	var doors: Array[Vector3] = []
	if code != "":
		for d in _edificio.doors_of(code):
			doors.append(d["centro"])
	var best := {"p": center, "n": Vector3.ZERO}
	var walls: Array = _wall_hits(center, 12.0)
	if not doors.is_empty(): # ronda 4: el muro del vano de entrada, para que los caminos al punto sean cortos
		walls.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _flat_distance(a["p"], doors[0]) < _flat_distance(b["p"], doors[0]))
	for wall in walls:
		var p: Vector3 = wall["p"]
		var n: Vector3 = wall["n"]
		if _near_board(p) or _flat_distance(p, center) > 9.0:
			continue
		var by_door := false
		for dc in doors:
			if _flat_distance(p, dc) < WALL_STEP_DOOR_M:
				by_door = true
				break
		if by_door:
			continue
		best = {"p": Vector3(p.x, floor_y, p.z) + n * WALL_STEP_M, "n": n}
		break
	if best["n"] == Vector3.ZERO:
		print("AVISO - sin muro libre en el recinto %s" % code)
	_wall_rooms[code] = best
	return best


## Lugar real de un recinto (y puerta opcional, por id) con su desplazamiento, en metros de mundo (API de building_builder.gd).
func _place_of(room: String, door: String, offset: Vector3) -> Vector3:
	if door == "":
		return _edificio.room_center(room) + offset
	for d in _edificio.doors_of(room):
		if String(d["id"]) == door:
			return (d["centro"] as Vector3) + offset
	push_error("el recinto %s no tiene la puerta %s" % [room, door])
	return _edificio.room_center(room)


## Altura del piso de cada nivel de la ruta (N1, N2, N3, N4 y SS), desde el constructor (level_y).
func _floor_levels() -> Array[float]:
	var out: Array[float] = []
	for level in FLOOR_LEVEL_CODES:
		out.append(float(_edificio.level_y(level)))
	return out


## Mobiliario (T2, D2, scripts/world/furniture.gd): se llama solo si el script existe. Las piezas de misión,
## los escondites y las zonas seguras se pasan como puntos a conservar: el mueble no se coloca cerca de ellos.
func _place_furniture() -> void:
	if not ResourceLoader.exists("res://scripts/world/furniture.gd"):
		return
	var furniture_script: Script = load("res://scripts/world/furniture.gd")
	if furniture_script == null or not furniture_script.has_method("populate"):
		return
	# T1 (S3): todos los recintos con uso real llevan mobiliario de su tipo (furniture_rooms.gd). Orden: los pasos de la
	# ruta (0-5), el hall N1 (6) y el resto del edificio. Solo los pasos de la ruta reciben cobertura (escondites).
	var rooms: Array = []
	var route_codes: Array = []
	for entry in ROUTE_ROOM_KINDS:
		var code := _recinto_of(str(entry[0]))
		route_codes.append(code)
		rooms.append([entry[1], _room_pos(entry[0]), code, true, _area_of(code), _cover_point(entry[0])])
	rooms.append(["hall", _edificio.room_center("N1-HALL"), "N1-HALL", false]) # F14: sillas de espera del hall, contra sus muros
	route_codes.append("N1-HALL")
	for planned in FURNITURE_ROOMS.plan(route_codes):
		rooms.append([planned[0], _edificio.room_center(planned[1]), planned[1], false, _area_of(planned[1])])
	var keep := _keep_clear_points()
	# Sitios de la llave (GDD 6.11, todos los candidatos): van a SOFT_CLEAR_M y reservan camino desde el estudiante, para que
	# ninguna partida deje la llave tapada. Las piezas opcionales van a SOFT_CLEAR_M pero SIN camino: su camino corta la sala de
	# estudio y el laboratorio (test_bloque_b pierde escondites; test_furniture pierde mobiliario). Ver el informe: 8 de ellas
	# quedan sin camino libre según el test de alcance (REVISION de T6, decisión pendiente).
	var key_sites := _final_key_candidates()
	var soft := _optional_part_points()
	soft.append_array(key_sites)
	# T1 (A3): el estudiante es el inicio de los caminos que la prueba recorre hasta cada punto; el mobiliario no los cierra.
	# S10: las opcionales de la planta baja (aula) también reservan camino desde el estudiante; las de los pisos altos no (ver arriba).
	var ground_opt: Array = []
	for point in soft:
		if point.y < 2.0 and point not in key_sites:
			ground_opt.append(point)
	# Caminos que se dejan libres (A3): solo hacia los destinos de la ruta (piezas de misión, zonas seguras y salida). Las notas
	# y los escondites no son destinos del recorrido: si entraran aquí, cerrarían salas enteras de otros pisos (T1).
	var route: Array = [student.global_position]
	for point in _all_points():
		if OPTIONAL_MISSIONS.find(point.step_id).is_empty():
			route.append(point.global_position)
	for entry in SAFE_ZONES:
		route.append(_safe_zone_point(entry[0]))
	# Opcionales con "camino" en su catálogo (pisos altos): su camino también queda libre (ver optional_missions.gd).
	for m in _optional_missions:
		if bool(OPTIONAL_MISSIONS.find(m.step_id).get("camino", false)):
			for part in m.parts:
				route.append((part as Interactable).global_position)
	route.append_array(key_sites)
	route.append_array(ground_opt)
	furniture_script.call("populate", _world, rooms, Callable(self, "_walkable"), keep, route, soft, _stair_flights(), _all_doors())


## Vanos del edificio (T1, A): centro, dirección del muro (el lado del recinto más cercano al vano) y media anchura del vano.
## El mobiliario deja libre un rectángulo de ancho + 0.3 m y 1.0 m a cada lado del muro (furniture.gd _door_hit).
func _all_doors() -> Array:
	var out: Array = []
	for code in _edificio.room_codes():
		var poly := _mundo_xz(_edificio.room_polygon(code))
		for d in _edificio.doors_of(code):
			var c: Vector3 = d["centro"]
			out.append({"c": c, "e": _wall_direction(poly, Vector2(c.x, c.z)), "hw": float(d["ancho_m"]) * 0.5})
	return out


## Dirección unitaria (xz) del lado del polígono más cercano a `p`; si el polígono no tiene lados, +X.
func _wall_direction(poly: PackedVector2Array, p: Vector2) -> Vector2:
	var best := Vector2(1, 0)
	var best_d := INF
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var d := Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)
		if d < best_d and a.distance_to(b) > 0.01:
			best_d = d
			best = (b - a).normalized()
	return best


## Código del recinto de un paso de la ruta (ROUTE_PLACES, tercer campo).
func _recinto_of(step_id: String) -> String:
	for entry in ROUTE_PLACES:
		if entry[0] == step_id:
			return str(entry[2])
	return ""


## Piezas opcionales (GDD 6.8, S4): sus puntos, para que el mobiliario los deje a SOFT_CLEAR_M y no a KEEP_CLEAR_M.
func _optional_part_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for m in _optional_missions:
		for part in m.parts:
			out.append((part as Interactable).global_position)
	return out


## Sitios candidatos de la llave final (GDD 6.11): todos los de FINAL_KEY_SPOTS con todos sus desplazamientos. Se reservan todos,
## no solo el de la semilla de la partida, para que el mobiliario no dependa de la semilla (test_furniture pasa en cualquier partida).
## Son puntos del piso de 0.8 m como las piezas opcionales: van con SOFT_CLEAR_M y sin camino reservado.
func _final_key_candidates() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for spot in Game.FINAL_KEY_SPOTS:
		var frame := _key_frame(str(spot["step"]))
		for offset in frame[1]:
			out.append(_walkable((frame[0] as Vector3) + offset))
	return out


## Marco de los sitios de la llave final de un paso: [centro, desplazamientos]. Si el paso va contra un muro (WALL_STEPS), los
## sitios van a lo largo de ese muro y hacia la sala (ronda 4: los caminos a la llave no cruzan la sala); si no, alrededor del centro.
func _key_frame(step_id: String) -> Array:
	if step_id in WALL_STEPS:
		var w: Dictionary = _wall_step(step_id)
		var n: Vector3 = w["n"]
		if n != Vector3.ZERO:
			var t := Vector3(-n.z, 0.0, n.x)
			return [w["p"], [t * 1.2 + n * 0.8, t * -1.2 + n * 0.8, t * 2.0 + n * 0.8, t * -2.0 + n * 0.8, t * 0.6 + n * 1.6, t * -0.6 + n * 1.6]]
	return [_room_pos(step_id), FINAL_KEY_OFFSETS]


## Puntos que el mobiliario no debe tocar: piezas de misión y de la ruta (sin las opcionales, ver _optional_part_points),
## escondites, zonas seguras, notas, los sitios candidatos de la llave final y el spawn.
func _keep_clear_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for point in _all_points():
		if OPTIONAL_MISSIONS.find(point.step_id).is_empty():
			out.append(point.global_position)
	for node in get_tree().get_nodes_in_group("hide_spots"):
		out.append((node as Node3D).global_position)
	for node in get_tree().get_nodes_in_group(NARRATIVA.NOTE_GROUP):
		out.append((node as Node3D).global_position)
	for zone: SafeZone in find_children("*", "SafeZone", true, false):
		out.append(zone.global_position)
	for entry in ROUTE_PLACES:
		out.append(_walkable(_demo_pos(entry[0])))
	if student != null:
		out.append(student.global_position)
	return out


## Misiones reales de la ruta (GDD 6.8): cada paso con su mecánica.
func _build_missions() -> void:
	var walk := Callable(self, "_walkable")

	# 1. Búsqueda con pista (S4.1, GDD 8.2 paso 1): la tarjeta está en uno de 4 puntos alrededor de la sala de estudio. A 4.5 m del punto
	# de la ruta (no a 2.5 m): a 2.5 m cerraban la franja del este, la única libre junto a la escalera (B2). Al encontrarla aparece
	# un post-it con una clave de 3 dígitos; la terminal de la sala (el punto del paso) la pide y entrega la llave del laboratorio.
	var study := _anchor("p3_sala_estudio_llave")
	study.suppressed = true
	var search_study := SearchMission.new()
	search_study.empty_message = "Nada aquí."
	_add_mission(search_study, "p3_sala_estudio_llave", study, walk)
	var study_wall := _wall_step("p3_sala_estudio_llave")
	var sn: Vector3 = study_wall["n"]
	var st := Vector3(-sn.z, 0.0, sn.x) # tangente del muro: los cuatro puntos van a lo largo de él, hacia la sala
	search_study.build_spots(_offsets(study_wall["p"], [st * 1.0 + sn * 1.0, st * -1.0 + sn * 1.0, st * 1.0 + sn * 2.5, st * -1.0 + sn * 2.5]), false, "[E] Revisar este punto")
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	search_study.enable_terminal(study, MissionRules.make_pin(rng))

	# 2. Académico (S4.2, GDD 8.2 paso 2): la pantalla del laboratorio muestra un programa corto; se escribe lo que imprime.
	# La pantalla exige la llave del laboratorio que da el paso 1 (Game.KEY_REQUIRED_BY_STEP).
	_add_mission(AlgorithmMission.new(), "p3_laboratorio_herramienta", _anchor("p3_laboratorio_herramienta"), walk)

	# 3. Sigilo (S4.3, GDD 8.2 paso 3): el fantasma patrulla la ruta a mitad de camino; hay que esconderse y llegar a la PC. E en la PC
	# copia el archivo (la llave del decano y el disco).
	var sneak := SneakMission.new()
	_add_mission(sneak, "p4_secretaria_herramienta", _anchor("p4_secretaria_herramienta"), walk)
	sneak.enable_route()

	# 4. Ruta de tiempo (S9): un panel de breakers pegado a una pared del data center; su esquema dice qué encender.
	var lab_c4 := _anchor("p2_coordinacion_herramienta")
	lab_c4.suppressed = true
	var breakers := SwitchMission.new()
	_add_mission(breakers, "p2_coordinacion_herramienta", lab_c4, walk)
	_build_breaker_panel(breakers)

	# 5. Académico (S4.5): el circuito de la pizarra del Aula 01. Tres entradas y una salida; la fórmula va escrita en la pizarra.
	var aula := _anchor("p1_aula_herramienta")
	aula.suppressed = true # el punto de la ruta ya no se ve: el circuito tiene sus propias piezas
	var circuit := CircuitMission.new()
	_add_mission(circuit, "p1_aula_herramienta", aula, walk)
	_build_circuit_board(circuit)

	# 6. Búsqueda con linterna (S4.6, GDD 8.2 paso 6): la carpeta está en una de las cajas del almacén; a oscuras no se revisa.
	var basement := _anchor(BASEMENT_STEP)
	basement.suppressed = true
	var boxes := SearchMission.new()
	boxes.found_message = "Carpeta encontrada: las notas del proyecto."
	boxes.empty_message = "Nada en esta caja."
	_add_mission(boxes, BASEMENT_STEP, basement, walk)
	boxes.build_spots(_offsets(_demo_pos(BASEMENT_STEP), BASEMENT_BOX_OFFSETS), true, "[E] Revisar esta caja")


## Panel de breakers del data center (S9, GDD 6.8 ruta de tiempo): una sola pieza contra una pared libre de la sala del paso.
## Se fija antes del mobiliario, que evita sus sitios; el monitor del data center busca otra pared (_near_breaker_panel).
func _build_breaker_panel(breakers: SwitchMission) -> void:
	var room := _walkable(_demo_pos("p2_coordinacion_herramienta"))
	var floor_y := room.y - WALKABLE_OFFSET
	var spot := _free_wall_spot(room, floor_y, BreakerPanel.SIZE)
	if spot.is_empty():
		print("AVISO - no hay pared libre para el panel de breakers del data center")
		return
	var normal: Vector3 = spot["normal"]
	var at: Vector3 = spot["position"]
	var center := Vector3(at.x, floor_y + PANEL_BASE_M + BreakerPanel.SIZE.y * 0.5, at.z) + normal * (BreakerPanel.SIZE.z * 0.5 + 0.01)
	# La pieza (su origen) va en el piso, medio metro frente al muro: el cuerpo del panel queda en el muro (S9).
	var front := Vector3(at.x, room.y, at.z) + normal * PANEL_FRONT_M
	_breaker_panel = breakers.build_panel(center, normal, front)
	_breaker_center = center
	_breaker_normal = normal


## Circuito de la pizarra (S4.5): la fórmula va en un panel de una pared libre del aula (Label3D del mundo); las entradas y la
## salida se ponen en el piso frente a él. Se fija antes del mobiliario, que evita sus sitios. Sin pared libre avisa, y las piezas
## del circuito siguen en el piso.
func _build_circuit_board(circuit: CircuitMission) -> void:
	var room := _walkable(_room_pos("p1_aula_herramienta"))
	var floor_y := room.y - WALKABLE_OFFSET
	var entry := Vector3.INF
	for d in _edificio.doors_of("N1-AULA01"):
		entry = d["centro"] # ronda 4: la pizarra del circuito va en el muro del vano de entrada
		break
	var spot := _free_wall_spot(room, floor_y, CIRCUIT_BOARD_SIZE, CIRCUIT_RAY_M, entry)
	if spot.is_empty():
		print("AVISO - no hay pared libre para el circuito del aula")
		circuit.build_circuit([room + Vector3(-0.9, 0.0, 0.0), room, room + Vector3(0.9, 0.0, 0.0)], room + Vector3(1.8, 0.0, 0.0))
		return
	var normal: Vector3 = spot["normal"]
	var at: Vector3 = spot["position"]
	var tangent := Vector3(-normal.z, 0.0, normal.x)
	var center := Vector3(at.x, floor_y + CIRCUIT_BASE_M + CIRCUIT_BOARD_SIZE.y * 0.5, at.z) + normal * (CIRCUIT_BOARD_SIZE.z * 0.5 + 0.01)
	var board := Node3D.new()
	board.name = "CircuitoPizarra"
	var body := MeshInstance3D.new()
	body.name = "Cuerpo"
	var box := BoxMesh.new()
	box.size = CIRCUIT_BOARD_SIZE
	body.mesh = box
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.94, 0.95, 0.93)
	body.material_override = paper
	board.add_child(body)
	var schema := Label3D.new()
	schema.name = "Esquema"
	schema.text = LogicCircuit.SCHEMA
	schema.font_size = 22
	schema.pixel_size = 0.004
	schema.modulate = Color(0.1, 0.1, 0.1)
	schema.position = Vector3(0.0, 0.0, CIRCUIT_BOARD_SIZE.z * 0.5 + 0.01)
	board.add_child(schema)
	_world.add_child(board)
	board.global_transform = Transform3D(Basis.looking_at(-normal, Vector3.UP), center) # su cara mira a la sala
	_circuit_center = center
	_circuit_normal = normal
	# Entradas y salida en el piso, a CIRCUIT_FRONT_M del muro, del lado de la sala (como las demás piezas, se proyectan a caminables).
	var front := Vector3(at.x, room.y, at.z) + normal * CIRCUIT_FRONT_M
	var inputs: Array = []
	for s in CIRCUIT_INPUT_S:
		inputs.append(front + tangent * float(s))
	circuit.build_circuit(inputs, front + tangent * CIRCUIT_OUTPUT_S)


## Dígitos del código (S4.7, GDD 8.2 paso 7): cada misión de CodeClue.ORDER deja uno en el mundo, junto a su pantalla, pizarra o
## caja. Se ven al completar su paso; el HUD no los muestra.
func _place_code_clues() -> void:
	CodeClue.place(_world, "p3_laboratorio_herramienta", _clue_pos("p3_laboratorio_herramienta"))
	var panel_pos := _clue_pos("p2_coordinacion_herramienta")
	if _breaker_normal != Vector3.ZERO:
		panel_pos = _breaker_center + Vector3(-_breaker_normal.z, 0.0, _breaker_normal.x) * (BreakerPanel.SIZE.x * 0.5 + 0.15)
	CodeClue.place(_world, "p2_coordinacion_herramienta", panel_pos)
	var board_pos := _clue_pos("p1_aula_herramienta")
	if _circuit_normal != Vector3.ZERO:
		board_pos = _circuit_center + Vector3(-_circuit_normal.z, 0.0, _circuit_normal.x) * (CIRCUIT_BOARD_SIZE.x * 0.5 + 0.15)
	CodeClue.place(_world, "p1_aula_herramienta", board_pos)
	var boxes := _mission_for(BASEMENT_STEP) as SearchMission
	var box_pos := _clue_pos(BASEMENT_STEP)
	if boxes != null and boxes.target >= 0 and boxes.target < boxes.parts.size():
		box_pos = (boxes.parts[boxes.target] as Node3D).global_position + Vector3(0.0, 1.0, 0.0)
	CodeClue.place(_world, BASEMENT_STEP, box_pos)


## Altura de lectura (1.6 m sobre el piso) de un paso de la ruta, en su posición caminable.
func _clue_pos(step_id: String) -> Vector3:
	return _walkable(_demo_pos(step_id)) + Vector3(0.0, 0.6, 0.0)


## Misión de la ruta con ese paso; null si no hay.
func _mission_for(step_id: String) -> Mission:
	for m in _missions:
		if m.step_id == step_id:
			return m
	return null


func _add_mission(m: Mission, step_id: String, anchor: Interactable, walk: Callable) -> Mission:
	m.name = "Mision_%s" % step_id
	_world.add_child(m)
	m.setup(step_id, anchor, student, ghost, hud, walk)
	_missions.append(m)
	return m


## Misiones opcionales (GDD 6.8, S4): 2 por piso en los pisos 1 a 4, con el tipo de misión de la ruta y su propio contenido y posición
## (optional_missions.gd). Cada una es una Mission con optional = true: se hace en cualquier orden, no completa pasos y su
## pista llega por Game.optional_completed (se muestra en el HUD y queda en el registro).
func _build_optional_missions() -> void:
	var walk := Callable(self, "_walkable")
	for def: Dictionary in OPTIONAL_MISSIONS.DEFS:
		var pts: Array = _optional_points(def)
		match String(def["kind"]):
			"search":
				var s := SearchMission.new()
				_setup_optional(s, def, walk)
				s.build_spots(pts, bool(def.get("light", false)), "[E] Revisar este punto")
			"switch":
				var sw := SwitchMission.new()
				_setup_optional(sw, def, walk)
				sw.build_switches(pts)
			"sneak":
				var k := SneakMission.new()
				_setup_optional(k, def, walk)
				_add_optional_anchor(k, pts[0], "[E] Empezar el sigilo")
			"algorithm":
				# Académico de programa (GDD 6.8): el programa de la opcional, escrito en la terminal de su pantalla.
				var p := AlgorithmMission.new()
				_setup_optional(p, def, walk)
				p.title = String(def["title"])
				p.fixed_program = def["program"]
				_add_optional_anchor(p, pts[0], "[E] Leer la pantalla")
			"whiteboard":
				var w := WhiteboardMission.new()
				_setup_optional(w, def, walk)
				w.title = String(def["title"])
				_add_optional_anchor(w, pts[0], "[E] Leer la pizarra")
	if not Game.optional_completed.is_connected(_on_optional_completed):
		Game.optional_completed.connect(_on_optional_completed)


## Puntos de una opcional: centro de su recinto (building_builder) más cada desplazamiento del catálogo (optional_missions.gd).
func _optional_points(def: Dictionary) -> Array:
	var out: Array = []
	var center: Vector3 = _edificio.room_center(String(def["room"]))
	for o in def["offsets"]:
		out.append(center + (o as Vector3))
	return out


## Alta común de una opcional: nombre, nodo, estado opcional (antes de crear sus piezas) y registro en _optional_missions.
func _setup_optional(m: Mission, def: Dictionary, walk: Callable) -> void:
	m.optional = true
	m.name = "Opcional_%s" % String(def["id"])
	_world.add_child(m)
	m.setup(String(def["id"]), null, student, ghost, hud, walk)
	_optional_missions.append(m)


## Anclaje de una opcional (el que abre la misión con E): una pieza de la misión que llama al método de inicio del tipo.
func _add_optional_anchor(m: Mission, pos: Vector3, prompt: String) -> void:
	var pt := m.make_point(prompt, pos, 0)
	m.anchor = pt
	pt.on_use = Callable(m, "_on_anchor_used")


## Recompensa de una opcional hecha (GDD 6.8): la batería sube en el teléfono; el diario y el dato van al registro (Tab).
func _on_optional_completed(_optional_id: String, reward: Dictionary) -> void:
	if student == null or hud == null:
		return
	# Pista (mobiliario-y-misiones T5): se muestra en el HUD y queda en el registro del teléfono (Tab).
	if String(reward["kind"]) == "hint":
		hud.show_message("Pista: %s" % String(reward["text"]), 6.0)


func _offsets(center: Vector3, offsets: Array) -> Array:
	var out: Array = []
	for o in offsets:
		out.append(center + o)
	return out



## Marcador de un punto de la ruta: cada paso de herramienta lleva el visual de su herramienta con nombre (GDD 6.8,
## ToolProps); el resto, solo un resplandor suave (la puerta y la pizarra ya se ven en la escena).
func _step_marker(step_id: String) -> Node3D:
	var marker := Mission.marker_node(STEP_GLOW)
	if step_id.contains("herramienta"):
		var tool: Node3D = TOOL_PROPS.make(String(Game.TOOL_NAMES.get(step_id, "")))
		if tool != null:
			marker.add_child(tool)
	return marker


func _on_code_requested(point: Interactable) -> void:
	_code_point = point
	hud.ask_code()


func _on_code_submitted(code: String) -> void:
	if _code_point == null:
		return
	hud.code_result(_code_point.submit_code(code))


## Notas de la leyenda (GDD 7): una junto a un paso de cada piso de la ruta, en el primer desplazamiento que quede
## caminable en el mismo piso y lejos de piezas y de otras notas. Se leen con E; no son piezas de la ruta.
func _place_notes() -> void:
	var placed: Array[Vector3] = []
	for data in NARRATIVA.NOTES:
		var spot := _note_spot(_walkable(_room_pos(data["step"])), data["offsets"], placed)
		if spot == Vector3.INF:
			print("AVISO - sin sitio libre para la nota %s" % data["id"])
			continue
		var note = NOTE.new()
		note.setup(data["id"], data["floor"], data["title"], data["body"])
		note.add_child(Mission.marker_node(NOTE_GLOW, Mission.FOLDER_MODEL, Mission.FOLDER_LONG_M, true))
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.8, 1.2, 0.8)
		shape.shape = box
		note.add_child(shape)
		_world.add_child(note)
		note.global_position = spot - Vector3(0, 0.4, 0) # mismo origen que los pasos de la ruta
		note.read_requested.connect(_on_note_read)
		placed.append(spot)


## Primer desplazamiento de la lista que deja una nota caminable en la misma planta de la sala y lejos de piezas y notas.
## Si ninguno sirve, prueba la rejilla de candidatos de la sala (la misma que usan los escondites).
func _note_spot(center: Vector3, offsets: Array, placed: Array[Vector3]) -> Vector3:
	for o in offsets:
		var raw: Vector3 = center + o
		var walk := _walkable(raw)
		if _flat_distance(walk, raw) > 0.3 or absf(walk.y - center.y) > HIDE_FLOOR_TOL_M:
			continue
		if _flat_distance(walk, center) > HIDE_RANGE_M or not _clear_of(walk, placed, NOTE_CLEAR_M):
			continue
		return walk
	for walk in _hide_candidates(center):
		if absf(walk.y - center.y) <= HIDE_FLOOR_TOL_M and _clear_of(walk, placed, NOTE_CLEAR_M):
			return walk
	return Vector3.INF


## true si el punto está a `dist` o más de cada pieza de la ruta y de cada nota ya colocada.
func _clear_of(walk: Vector3, placed: Array[Vector3], dist: float) -> bool:
	for point in _all_points():
		if _flat_distance(walk, point.global_position) < dist:
			return false
	for other in placed:
		if _flat_distance(walk, other) < dist:
			return false
	return true


## Llave final (GDD 6.11, 8.2 paso 7): aparece tras el código en uno de los sitios de FINAL_KEY_SPOTS que elige la semilla de la
## partida (Game.final_key_step). Usa el primer desplazamiento caminable del mismo piso que quede lejos de piezas y notas.
func _place_final_key() -> void:
	var frame := _key_frame(Game.final_key_step())
	var center := _walkable(frame[0] as Vector3)
	var placed: Array[Vector3] = []
	for node in get_tree().get_nodes_in_group(NARRATIVA.NOTE_GROUP):
		placed.append((node as Node3D).global_position)
	var spot := _note_spot(center, frame[1], placed)
	if spot == Vector3.INF:
		print("AVISO - sin sitio libre para la llave final")
		spot = center
	var key = FINAL_KEY_SCRIPT.new()
	key.name = "LlaveFinal"
	if ResourceLoader.exists(KEY_MODEL):
		var scene := load(KEY_MODEL) as PackedScene
		var model: Node3D = null
		if scene != null:
			model = scene.instantiate() as Node3D
		if model != null:
			model.name = "Prop_llave_final"
			model.scale = Vector3.ONE * KEY_SCALE
			model.position = Vector3(0.0, 0.4, 0.0) # el origen del punto está 0.4 m bajo el piso caminable
			key.add_child(model)
	var glow := OmniLight3D.new()
	glow.name = "BrilloLlaveFinal"
	glow.light_color = Color(1.0, 0.9, 0.6)
	glow.light_energy = 0.35
	glow.omni_range = KEY_GLOW_M
	glow.position = Vector3(0.0, 0.65, 0.0)
	key.add_child(glow)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 1.2, 0.8)
	shape.shape = box
	key.add_child(shape)
	_world.add_child(key)
	key.global_position = spot - Vector3(0, 0.4, 0)
	_final_key = key
	key.refresh()


## Lectura de una nota (GDD 7): su título y su texto aparecen en el panel de lectura del HUD.
func _on_note_read(note: Node) -> void:
	hud.show_reading(str(note.get("note_title")), str(note.get("note_body")))


## Superficie (m²) de un recinto, de recintos.json: el mobiliario usa las salas pequeñas de forma distinta (ronda 5).
func _area_of(code: String) -> float:
	for r in FURNITURE_ROOMS.room_list():
		if str(r["codigo"]) == code:
			return float(r["area_m2"])
	return 99.0


## Punto caminable de una zona segura: su centro, o un punto contra el muro si el recinto está en WALL_SAFE_ROOMS (ronda 4).
func _safe_zone_point(code: String) -> Vector3:
	if code in WALL_SAFE_ROOMS:
		var wall: Dictionary = _wall_point_of_room(code)
		if wall["n"] != Vector3.ZERO:
			return _walkable(wall["p"])
	return _walkable(_edificio.room_center(code))


## Zonas seguras (GDD 6.5): cada una con su puerta (E la cierra por dentro) y su luz, oculta hasta que el estudiante
## entra por primera vez (en Novato, todas se ven desde el inicio, GDD 6.12).
func _place_safe_zones() -> void:
	for entry in SAFE_ZONES:
		var zone := SafeZone.new()
		zone.setup(entry[0], SAFE_LAMP_COLOR, SAFE_LAMP_ENERGY, SAFE_LAMP_RANGE_M)
		_world.add_child(zone)
		zone.global_position = _safe_zone_point(entry[0]) - Vector3(0, 1.0, 0)
		var openings: Array = []
		for d in _edificio.doors_of(entry[0]):
			openings.append(d["centro"]) # cada vano real del recinto (GDD 6.5: la zona se cierra por todas sus puertas)
		zone.place_doors(openings)
		zone.set_footprint(_mundo_xz(_edificio.room_polygon(entry[0])))
		zone.refresh_marker()


## Noche: cielo oscuro, luz ambiente baja y una luz de luna fría (GDD 10).
func _build_night() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.01, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.25, 0.28, 0.4)
	env.ambient_light_energy = 0.25
	env.fog_enabled = true
	env.fog_light_color = Color(0.05, 0.06, 0.1)
	env.fog_density = 0.03
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	_world.add_child(world_env)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.55, 0.65, 1.0)
	moon.light_energy = 0.15
	moon.rotation_degrees = Vector3(-50, 30, 0)
	_world.add_child(moon)


## Capa de fundido a negro (B6): un rectángulo negro transparente encima de todo; no bloquea el mouse.
func _build_fade() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Fundido"
	layer.layer = 20
	add_child(layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade_rect)
	_death_label = Label.new()
	_death_label.name = "TextoMuerte"
	_death_label.set_anchors_preset(Control.PRESET_CENTER)
	_death_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_death_label.grow_vertical = Control.GROW_DIRECTION_BOTH
	_death_label.custom_minimum_size = Vector2(760, 0)
	_death_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_label.add_theme_font_size_override("font_size", 26)
	_death_label.visible = false
	layer.add_child(_death_label)


func _place_props() -> void:
	for prop in PROPS:
		if not ResourceLoader.exists(prop[0]):
			continue
		var scene := load(prop[0]) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		_world.add_child(node)
		node.name = str(prop[3])
		node.global_position = _walkable(prop[1]) - Vector3(0, 1.0, 0)
		node.scale = prop[2]


## Puerta de salida y llave de misión con modelos CC0 reales (T4), apoyados en el piso y sin colisión.
func _place_mission_models() -> void:
	_mount_door("PuertaSalida", _walkable(_demo_pos("p1_hall_salida")))
	_mount_door("PuertaServicio", _walkable(_demo_pos(String(SERVICE_DOOR[0]))))
	var key := _load_model(KEY_MODEL, "LlaveModelo", Vector3.ONE * KEY_SCALE)
	if key != null:
		key.global_position = _walkable(_room_pos("p3_sala_estudio_llave") + KEY_OFFSET)
		var glow := OmniLight3D.new()
		glow.name = "BrilloLlave"
		glow.light_color = Color(1.0, 0.9, 0.6)
		glow.light_energy = 0.35
		glow.omni_range = KEY_GLOW_M
		glow.position = Vector3(0.0, 0.25, 0.0)
		key.add_child(glow)


## Puerta (F10): marco CC0 a DOOR_HEIGHT_M con su cara trasera contra el muro más cercano de `walk`, mirando a la sala,
## y una hoja de madera dentro del marco. Devuelve null si no hay muro cerca o falta el modelo.
func _mount_door(node_name: String, walk: Vector3) -> Node3D:
	var walls := _wall_hits(walk, DOOR_WALL_M)
	if walls.is_empty():
		print("AVISO - no hay muro para %s" % node_name)
		return null
	var frame := FURNITURE_SCRIPT.fitted_model(DOOR_FRAME_MODEL, "y", DOOR_HEIGHT_M) as Node3D
	if frame == null:
		return null
	frame.name = "Marco"
	var door := Node3D.new()
	door.name = node_name
	door.add_child(frame)
	var leaf := MeshInstance3D.new()
	leaf.name = "Hoja"
	var leaf_mesh := BoxMesh.new()
	leaf_mesh.size = DOOR_LEAF_SIZE
	leaf.mesh = leaf_mesh
	# T7d: la hoja cuelga de una bisagra en su borde; cerrada queda donde estaba, abierta gira hacia la sala (puerta de servicio).
	var hinge := Node3D.new()
	hinge.name = "Bisagra"
	hinge.position = Vector3(-DOOR_LEAF_SIZE.x * 0.5, 0.0, 0.0)
	door.add_child(hinge)
	leaf.position = Vector3(DOOR_LEAF_SIZE.x * 0.5, DOOR_LEAF_SIZE.y * 0.5, 0.0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = DOOR_LEAF_COLOR
	leaf.material_override = wood
	hinge.add_child(leaf)
	_world.add_child(door)
	var depth := (frame.get_meta("tamano", Vector3(0.0, 0.0, 0.3)) as Vector3).z
	var wall: Dictionary = walls[0]
	var n: Vector3 = wall["n"]
	var p: Vector3 = wall["p"]
	# La cara trasera del marco queda a 1 cm del muro: el marco mide `depth` y su origen está en su centro.
	door.global_position = Vector3(p.x, walk.y - WALKABLE_OFFSET, p.z) + n * (depth * 0.5 + 0.01)
	door.rotation.y = atan2(n.x, n.z)
	return door


## Muros alrededor de un punto caminable (rayos horizontales a la altura de la cintura), del más cercano al más lejano.
## Cada muro: {"p": punto, "n": normal horizontal hacia el punto, "d": distancia horizontal}.
func _wall_hits(walk: Vector3, max_m: float) -> Array:
	var space := get_world_3d().direct_space_state
	var exclude := _snap_exclusions()
	var out: Array = []
	for k in WALL_HITS_RAYS:
		var angle := TAU * float(k) / float(WALL_HITS_RAYS)
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var query := PhysicsRayQueryParameters3D.create(walk, walk + dir * max_m, 1, exclude)
		var hit := space.intersect_ray(query)
		if hit.is_empty() or absf((hit["normal"] as Vector3).y) > 0.3:
			continue
		var n: Vector3 = hit["normal"]
		n.y = 0.0
		n = n.normalized()
		var p: Vector3 = hit["position"]
		out.append({"p": p, "n": n, "d": Vector2(p.x - walk.x, p.z - walk.z).length()})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	return out


## Instancia un GLB en el mundo con su nombre y escala; null si el archivo no existe.
func _load_model(path: String, node_name: String, model_scale: Vector3) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var node := scene.instantiate() as Node3D
	node.name = node_name
	node.scale = model_scale
	_world.add_child(node)
	return node


## Relojes de pared (B5, GDD 6.9): uno por nivel de la ruta. Se cuelgan en la pared más cercana a un punto
## caminable de ese nivel, buscada con rayos horizontales a la altura de la cabeza (solo el mapa, capa 1).
const CLOCK_RAY_M := 6.0 ## alcance de los rayos que buscan la pared
const CLOCK_HEIGHT_M := 1.7 ## altura del centro del reloj sobre el piso
const CLOCK_RAY_STEPS := 16

## Iluminación de terror (C3, GDD 10): tubos fríos sin sombra sobre los caminos entre puntos de la ruta.
const CORRIDOR_SPACING_M := 7.0 ## una luz de pasillo cada 6-8 m
const CORRIDOR_FLICKER_SHARE := 0.3 ## el 30 % de las luces de pasillo parpadea al azar
const LIGHT_HEIGHT_M := 2.4 ## altura del tubo sobre el piso
const CORRIDOR_RANGE_M := 5.0 ## alcance de un tubo: corto, para que no ilumine las salas de linterna
const GHOST_FLICKER_M := 6.0 ## las luces a esta distancia del fantasma o menos parpadean
const ZONE_LIGHT_RADIUS_M := 12.0 ## una luz necesita una zona segura de su piso a esta distancia; si no, no tiene luz propia
const DARK_RADIUS_M := 7.0 ## las salas de los pasos 2, 4 y 6 no tienen luz propia: ninguna luz a menos de 7 m de su paso (GDD 10, test_bloque_c)
const DARK_STEPS := ["p3_laboratorio_herramienta", "p2_coordinacion_herramienta", "subsuelo_almacen_herramienta"]
const BASEMENT_RED_CLEAR_M := 7.0 ## ninguna luz roja del sótano a menos de esto de una sala de linterna (la misma distancia que test_bloque_c)
const BASEMENT_RED_SPACING_M := 6.0 ## entre dos luces rojas del sótano
const BASEMENT_RED_MAX := 3 ## como mucho tres luces rojas en el sótano
const BASEMENT_RED_SEARCH_M := 14 ## alcance de la búsqueda de sitios alrededor de la mesa del sótano
const LIGHT_SEED := 2026 ## misma disposición de luces en cada partida


## Un reloj por piso 1 a 4, junto a la escalera (GDD 6.9): en el muro más cercano a un pie o nosing de la escalera de
## su piso. El sótano no tiene escalera en el mapa (StairRamps), así que no lleva reloj.
const CLOCK_STAIRS := [["N1", "SS"], ["N2", "N1"], ["N3", "N2"], ["N4", "N3"]] ## [piso del reloj, piso de abajo de su escalera]


func _place_wall_clocks() -> void:
	var space := get_world_3d().direct_space_state
	var placed := 0
	for pair in CLOCK_STAIRS:
		var floor_y := float(_edificio.level_y(pair[0]))
		var route: PackedVector3Array = _edificio.stair_route(pair[1])
		if route.is_empty():
			print("AVISO - no hay escalera de %s a %s para el reloj" % [pair[1], pair[0]])
			continue
		var landing: Vector3 = route[route.size() - 1] # franja de arriba de la escalera: el piso del reloj
		var wall := _nearest_wall(space, _walkable(landing), floor_y, CLOCK_STAIR_M)
		if wall.is_empty():
			print("AVISO - no hay pared junto a la escalera del piso %.2f m" % floor_y)
			continue
		var normal: Vector3 = wall["normal"]
		var hit_pos: Vector3 = wall["position"]
		var clock := WallClock.new()
		clock.name = "Reloj_%d" % placed
		_world.add_child(clock)
		clock.global_position = Vector3(hit_pos.x, floor_y + CLOCK_HEIGHT_M, hit_pos.z) + normal * 0.03
		clock.look_at(clock.global_position - normal, Vector3.UP)
		placed += 1


## Cambios del edificio (GDD 6.10, 6.12): la red de rutas se calcula una vez con los pasos, las salidas y las zonas; la
## barricada inicial queda puesta antes de la primera muerte. El ascensor del piso 1 queda fuera de servicio (GDD 6.11).
func _place_building_changes() -> void:
	var targets: Array[Vector3] = []
	for point in _points + _exit_points:
		targets.append(point.global_position)
	var doorways: Array[Vector3] = [] ## puertas: salidas y zonas seguras (la barricada no se pone junto a ellas)
	for point in _exit_points:
		doorways.append(point.global_position)
	for node in get_tree().get_nodes_in_group("safe_zones"):
		targets.append((node as Node3D).global_position)
		doorways.append((node as Node3D).global_position)
	building = BUILDING_CHANGES.new() as Node
	building.name = "CambiosEdificio"
	_world.add_child(building)
	building.setup(_world, get_world_3d().navigation_map, targets, _floor_levels(), Game.final_key_seed, doorways, _stair_flights())
	building.start()
	var hall := _walkable(_demo_pos("p1_hall_salida"))
	var door := _world.get_node_or_null("PuertaSalida") as Node3D
	var avoid := door.global_position if door != null else hall
	var wall := {}
	for candidate: Dictionary in _wall_hits(hall, 12.0):
		var p: Vector3 = candidate["p"]
		if Vector2(p.x - avoid.x, p.z - avoid.z).length() >= ELEVATOR_WALL_AWAY_M:
			wall = candidate
			break
	if wall.is_empty():
		print("AVISO - no hay muro para el ascensor del piso 1")
		return
	building.build_elevator(wall["p"], wall["n"], float(_edificio.level_y("N1")))
	var lift := building.get("elevator") as Node
	var sign_label := lift.find_child("Aviso", true, false) as Label3D if lift != null else null
	if sign_label != null:
		sign_label.text = "FUERA DE\nSERVICIO"
		sign_label.pixel_size = ELEVATOR_SIGN_PIXEL_M


## Luces de pasillo (C3): un tubo cada CORRIDOR_SPACING_M m sobre el camino de la malla de navegación que une dos
## puntos seguidos de la ruta. Solo donde hay una zona segura de su piso cerca y lejos de las salas de los pasos 2, 4 y 6.
func _place_corridor_lights() -> void:
	_rng.seed = LIGHT_SEED
	var nav_map := get_world_3d().navigation_map
	var zones := _zone_floors()
	var dark := _dark_points()
	var route: Array[Vector3] = []
	for entry in ROUTE_PLACES:
		route.append(_walkable(_demo_pos(entry[0])))
	for i in range(route.size() - 1):
		var path := NavigationServer3D.map_get_path(nav_map, route[i], route[i + 1], true)
		var carry := CORRIDOR_SPACING_M * 0.5
		for k in range(1, path.size()):
			var a: Vector3 = path[k - 1]
			var b: Vector3 = path[k]
			var seg := a.distance_to(b)
			if seg <= 0.0:
				continue
			var t := carry
			while t <= seg:
				_try_corridor_light(_walkable(a.lerp(b, t / seg)), dark, zones)
				t += CORRIDOR_SPACING_M
			carry = t - seg
	_assign_flicker()


## Marca exactamente el 30 % (redondeado) de las luces de pasillo para que parpadeen, eligiendo al azar con la semilla fija.
func _assign_flicker() -> void:
	var order: Array[int] = []
	for i in _corridor_lights.size():
		order.append(i)
	for i in range(order.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := order[i]
		order[i] = order[j]
		order[j] = tmp
	var count := roundi(float(order.size()) * CORRIDOR_FLICKER_SHARE)
	for k in count:
		_corridor_lights[order[k]].set_meta("parpadea", true)


func _try_corridor_light(walk: Vector3, dark: Array[Vector3], zones: Array[Vector3]) -> void:
	if not _light_spot_ok(walk, dark, zones):
		return
	for other in _corridor_lights:
		if _flat_distance(other.global_position, walk) < CORRIDOR_SPACING_M * 0.8:
			return
	var index := _corridor_lights.size()
	var light := _make_light(walk + Vector3(0.0, LIGHT_HEIGHT_M - WALKABLE_OFFSET, 0.0), walk.y, Color(0.8, 0.92, 1.0), 1.1, CORRIDOR_RANGE_M, "LuzPasillo_%d" % index)
	var lamp := _ceiling_lamp()
	if lamp != null:
		light.add_child(lamp)
	light.set_meta("parpadea", false)
	_corridor_lights.append(light)
	_flicker_timers.append(_rng.randf_range(0.5, 3.0))
	_blink_left.append(0.0)


## Pantalla del data center (GDD 6.12, Normal): un monitor (computerScreen, CC0) en la pared más cercana al paso del data center.
## Su cara muestra la pista en Normal; con E se lee en el panel como una nota. Si no hay pared, no se pone (aviso en consola).
func _place_data_center_screen() -> void:
	var room := _walkable(_demo_pos("p2_coordinacion_herramienta"))
	var floor_y := room.y - WALKABLE_OFFSET
	var size := Vector3(MONITOR_SIDE_M, MONITOR_SIDE_M * 0.7, 0.05)
	var screen = DATA_CENTER_SCREEN.new()
	screen.name = "PantallaDataCenter"
	var model := FURNITURE_SCRIPT.fitted_model(MONITOR_MODEL, "max", MONITOR_SIDE_M) as Node3D
	if model != null:
		model.name = "Modelo"
		screen.add_child(model)
		size = model.get_meta("tamano", size)
	var wall := _free_wall_spot(room, floor_y, size)
	if wall.is_empty():
		print("AVISO - no hay pared libre para la pantalla del data center")
		screen.free()
		return
	var normal: Vector3 = wall["normal"]
	var hit_pos: Vector3 = wall["position"]
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = Vector3(0.0, size.y * 0.5, 0.0)
	screen.add_child(shape)
	_world.add_child(screen)
	screen.global_position = Vector3(hit_pos.x, floor_y + MONITOR_BASE_M, hit_pos.z) + normal * 0.06
	screen.look_at(screen.global_position - normal, Vector3.UP) # el frente mira a la sala, como los relojes
	screen.setup_face(Vector3(0.0, size.y * 0.5, size.z * 0.5 + 0.01))
	screen.read_requested.connect(_on_note_read)


## Pared del data center con sitio libre para la pantalla (F13): ni un muro ni un mueble en su caja. Los racks van contra los
## muros, así que la pantalla busca el tramo de pared que no tocan. Devuelve {"position", "normal"} o {}.
func _free_wall_spot(walk: Vector3, floor_y: float, size: Vector3, ray_m: float = MONITOR_RAY_M, prefer: Vector3 = Vector3.INF) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var walls: Array = _wall_hits(walk, ray_m)
	if prefer.is_finite(): # ronda 4: primero el muro más cercano a `prefer` (el vano de entrada), para que los caminos sean cortos
		walls.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _flat_distance(a["p"], prefer) < _flat_distance(b["p"], prefer))
	for wall in walls:
		var n: Vector3 = wall["n"]
		var p: Vector3 = wall["p"]
		if _near_board(p) or _near_breaker_panel(p):
			continue
		var t := Vector3(-n.z, 0.0, n.x)
		for s in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2]:
			var at := Vector3(p.x + t.x * float(s), floor_y, p.z + t.z * float(s))
			var center := Vector3(at.x, floor_y + MONITOR_BASE_M + size.y * 0.5, at.z) + n * (size.z * 0.5 + 0.06)
			var box := BoxShape3D.new()
			box.size = size
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = box
			query.transform = Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), center)
			query.collision_mask = 2
			if space.intersect_shape(query, 1).is_empty():
				return {"position": at, "normal": n}
	return {}


## Luces rojas del sótano (GDD 10, C3): el sótano no tiene reloj ni zona segura, así que no pasan _light_spot_ok. Se buscan
## puntos de la malla del piso del sótano, lo más cerca posible del punto del paso 6 (el almacén), a
## BASEMENT_RED_CLEAR_M o más de cada sala de linterna y a BASEMENT_RED_SPACING_M o más de la siguiente luz roja.
func _place_basement_emergency_lights() -> void:
	var floor_y: float = float(_edificio.level_y("SS"))
	var nav_map := get_world_3d().navigation_map
	var anchor := _walkable(_demo_pos(BASEMENT_STEP))
	var candidates: Array[Vector3] = []
	for ix in range(-BASEMENT_RED_SEARCH_M, BASEMENT_RED_SEARCH_M + 1):
		for iz in range(-BASEMENT_RED_SEARCH_M, BASEMENT_RED_SEARCH_M + 1):
			# Consulta a la altura del piso del sótano: la malla de planta baja queda a casi 2 m y no se confunde con ella.
			var raw := Vector3(anchor.x + float(ix), floor_y, anchor.z + float(iz))
			var q := NavigationServer3D.map_get_closest_point(nav_map, raw)
			if absf(q.y - floor_y) > 1.0 or _flat_distance(q, raw) > 0.5:
				continue
			if _flat_distance(q, anchor) < BASEMENT_RED_CLEAR_M:
				continue
			candidates.append(q)
	candidates.sort_custom(func(a: Vector3, b: Vector3) -> bool: return _flat_distance(a, anchor) < _flat_distance(b, anchor))
	var dark := _dark_points()
	var placed: Array[Vector3] = []
	for q in candidates:
		if placed.size() >= BASEMENT_RED_MAX:
			break
		var w := _walkable(q)
		# Mismo piso que la sala de la mesa (la malla del sótano no está exactamente a -1.89 m: tiene pendientes).
		if absf(w.y - anchor.y) > 0.3 or not _basement_spot_ok(w, dark, placed):
			continue
		var red := _make_light(w + Vector3(0.0, 1.2, 0.0), w.y, Color(1.0, 0.15, 0.1), 0.7, 4.0, "LuzEmergencia_Sotano_%d" % placed.size())
		red.set_meta("parpadea", false)
		placed.append(w)


## Un punto del sótano sirve para una luz roja si está lejos de cada sala de linterna y de las otras luces rojas del sótano.
func _basement_spot_ok(w: Vector3, dark: Array[Vector3], placed: Array[Vector3]) -> bool:
	for d in dark:
		if _flat_distance(w, d) < BASEMENT_RED_CLEAR_M:
			return false
	for p in placed:
		if _flat_distance(w, p) < BASEMENT_RED_SPACING_M:
			return false
	return true


## Luces rojas de emergencia (C3): una junto a cada reloj de pared, que va en la pared más cercana a la escalera del piso.
## No se ponen en salas sin zona segura ni en las salas de los pasos 2, 4 y 6.
func _place_emergency_lights() -> void:
	var zones := _zone_floors()
	var dark := _dark_points()
	var n := 0
	for node in get_tree().get_nodes_in_group("wall_clocks"):
		var clock := node as Node3D
		var front := clock.global_position + clock.global_transform.basis.z * 0.5 + Vector3(0.0, -0.3, 0.0)
		var spot := _walkable(front)
		if not _light_spot_ok(spot, dark, zones):
			continue
		var red := _make_light(front, spot.y, Color(1.0, 0.15, 0.1), 0.7, 4.0, "LuzEmergencia_%d" % n)
		red.set_meta("parpadea", false)
		n += 1


## Un punto sirve para una luz si tiene una zona segura de su mismo piso a ZONE_LIGHT_RADIUS_M o menos,
## y no está en una sala de las que necesitan linterna.
func _light_spot_ok(walk: Vector3, dark: Array[Vector3], zones: Array[Vector3]) -> bool:
	# Sin luz en el hueco de una escalera: no hay techo encima (la losa tiene hueco; test_modelos).
	if _near_stairs(walk):
		return false
	for d in dark:
		if _flat_distance(walk, d) < DARK_RADIUS_M and absf(walk.y - d.y) < 1.5:
			return false
	for z in zones:
		if _flat_distance(walk, z) <= ZONE_LIGHT_RADIUS_M and absf(walk.y - z.y) < 0.6:
			return true
	return false


## Escaleras del edificio real (building_builder: stair_route y stair_polygons) para el mobiliario, las barricadas y las luces.
## Cada una: {bottom, top, polys}, con las huellas xz de sus recintos de escalera en metros de mundo (plano (x, y) -> (x, -y)).
const UPPER_LEVEL := {"SS": "N1", "N1": "N2", "N2": "N3", "N3": "N4"} ## piso de arriba de cada escalera
const STAIR_LIGHT_CLEAR_M := 1.0 ## ninguna luz de pasillo ni de emergencia a menos de esto del hueco de una escalera


func _stair_flights() -> Array:
	var out: Array = []
	for lower in UPPER_LEVEL:
		var ruta: PackedVector3Array = _edificio.stair_route(lower)
		if ruta.size() < 2:
			continue
		var polys: Array = []
		for nivel in [lower, UPPER_LEVEL[lower]]:
			for poly_v in _edificio.stair_polygons(nivel):
				polys.append(_mundo_xz(poly_v))
		out.append({"bottom": ruta[0], "top": ruta[ruta.size() - 1], "polys": polys})
	return out


## Polígono de plano (x, y) en metros pasado a xz de mundo (x, -y).
func _mundo_xz(poly: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for v in poly:
		out.append(Vector2(v.x, -v.y))
	return out


## true si el punto está en el hueco o a menos de STAIR_LIGHT_CLEAR_M de una escalera.
func _near_stairs(walk: Vector3) -> bool:
	var polys: Array = []
	for s: Dictionary in _stair_flights():
		polys.append_array(s["polys"])
	return FURNITURE_SCRIPT.poly_distance_xz(polys, walk) < STAIR_LIGHT_CLEAR_M


## Posiciones caminables de las salas de DARK_STEPS.
func _dark_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for step in DARK_STEPS:
		out.append(_walkable(_demo_pos(step)))
	return out


## Puntos caminables de las zonas seguras (un punto por piso).
func _zone_floors() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for entry in SAFE_ZONES:
		out.append(_walkable(_edificio.room_center(entry[0])))
	return out


## Luz omni sin sombra en la posición dada. walk_y es la altura del piso caminable (para las pruebas y el mismo piso).
func _make_light(at: Vector3, walk_y: float, color: Color, energy: float, light_range: float, light_name: String) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = light_name
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = false
	light.set_meta("energia_base", energy)
	light.set_meta("piso_y", walk_y)
	_world.add_child(light)
	light.global_position = at
	return light


## Lámpara de techo real (T4) bajo la luz del pasillo: su borde inferior queda a CEILING_LAMP_BOTTOM_M del piso (la luz está a LIGHT_HEIGHT_M).
## null si falta el modelo.
func _ceiling_lamp() -> Node3D:
	var lamp := FURNITURE_SCRIPT.fitted_model(CEILING_LAMP_MODEL, "xz", CEILING_LAMP_SIDE_M) as Node3D
	if lamp == null:
		return null
	lamp.name = "Lampara"
	# fitted_model deja el borde inferior del modelo en y = 0 (local al padre); aquí se baja hasta la altura pedida.
	lamp.position.y = CEILING_LAMP_BOTTOM_M - LIGHT_HEIGHT_M
	return lamp


## true si el punto está a menos de 2.2 m de una pizarra (D2).
## Una pared junto al panel de breakers (S9) no sirve para el monitor del data center.
func _near_breaker_panel(point: Vector3) -> bool:
	return _breaker_panel != null and _flat_distance(point, _breaker_panel.global_position) < 1.5


func _near_board(point: Vector3) -> bool:
	for board in _world.find_children("Pizarra_*", "Node3D", true, false):
		if _flat_distance(point, (board as Node3D).global_position) < 2.2:
			return true
	return false


## Pared más cercana a un punto caminable, con rayos horizontales a la altura de la cabeza. Diccionario vacío si no hay.
func _nearest_wall(space: PhysicsDirectSpaceState3D, walk: Vector3, floor_y: float, max_m: float = CLOCK_RAY_M) -> Dictionary:
	var best := {}
	var best_d := max_m
	var origin := Vector3(walk.x, floor_y + 1.4, walk.z)
	for k in CLOCK_RAY_STEPS:
		var angle := TAU * float(k) / float(CLOCK_RAY_STEPS)
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * max_m)
		query.collision_mask = 1
		query.exclude = _snap_exclusions()
		var hit := space.intersect_ray(query)
		if hit.is_empty() or absf((hit["normal"] as Vector3).y) > 0.3:
			continue
		# La pared de una pizarra (D2) no lleva reloj: el reloj va a otra pared de la sala.
		if _near_board(hit["position"]):
			continue
		var d := origin.distance_to(hit["position"])
		if d < best_d:
			best_d = d
			best = hit
	return best


## Muerte (B6, GDD 6.10): fundido a negro de 1 s, mensaje con los minutos perdidos, reaparición en la
## última zona segura y fantasma reubicado. La dificultad fija los minutos (Game.preset).
func _on_player_died() -> void:
	var lost: float = Game.preset()["lost_minutes_on_death"]
	hud.show_message("Te alcanzó. Perdiste %d minutos." % int(lost), 3.0)
	if building != null:
		hud.show_subtitle(building.on_death(), 5.0) # GDD 6.10: el edificio cambia y se anuncia en el HUD
	student.input_locked = true
	await _fade(1.0)
	_show_death_text(true) # el texto aparece con la pantalla en negro y se queda mientras vuelve la luz
	student.respawn()
	_relocate_ghost()
	await _fade(0.0)
	_show_death_text(false)
	student.input_locked = false


## Texto de la pantalla de muerte (GDD 6.10): aparece sobre el fundido a negro y se quita antes de reaparecer.
func _show_death_text(on: bool) -> void:
	_death_label.text = NARRATIVA.DEATH_TEXT
	_death_label.visible = on


## Fundido de la capa negra hasta alpha (segundos de duración).
func _fade(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", alpha, FADE_S)
	await tween.finished


## Fantasma (B6): va al punto de la ruta o de un escondite más lejano de la zona de reaparición, y ese punto pasa a ser su casa.
func _relocate_ghost() -> void:
	var from: Vector3 = Game.last_safe_position if Game.has_last_safe else student.global_position
	var best := ghost.global_position
	var best_d := -1.0
	var candidates: Array[Vector3] = []
	for point in _points:
		candidates.append(_walkable(point.global_position + Vector3(0.0, 0.4, 0.0)))
	for node in get_tree().get_nodes_in_group("hide_spots"):
		candidates.append((node as Node3D).global_position + Vector3(0.0, WALKABLE_OFFSET, 0.0))
	for point in candidates:
		var d := from.distance_to(point)
		if d > best_d:
			best_d = d
			best = point
	ghost.relocate_home(best)


## Escondites (B2, GDD 6.6, S3): en cada sala de la ruta, detrás de una pieza del mobiliario que ya existe: una pizarra
## móvil ("pizarra"), una mesa ("mesa") o un cubículo de docentes ("cubiculo"). Para cada pieza se prueban sus cuatro caras
## a HIDE_LEE_M de su caja, la que queda más lejos del punto de la sala primero (la pieza queda entre el escondite y la sala).
## Un sitio sirve si es caminable (la malla lo confirma), está lejos de las piezas de misión y libre de muros y muebles
## (open_spot), y no queda a menos de HIDE_GAP_M de otro escondite. Son volúmenes sin colisión (HideSpot).
const HIDE_LEE_M := 0.6 ## distancia del escondite a la caja de la pieza que lo cubre
const HIDE_SUPPORT_KINDS := ["free_board", "table", "desk", "archivador", "bookcase", "rack"] ## piezas que pueden cubrir un escondite (furniture.gd); armarios y racks contra el muro: "armario" (C)


func _place_hide_spots() -> void:
	var space := get_world_3d().direct_space_state
	var exclude := _snap_exclusions()
	var placed: Array[Vector3] = []
	var pieces := _world.find_children("Mueble_*", "StaticBody3D", true, false)
	var key_sites := _final_key_candidates() # la llave cae en uno de estos: el escondite se aparta de todos (la semilla no cambia el resultado)
	for entry: Array in HIDE_ROOMS:
		var room := _route_room_index(str(entry[1]))
		# Punto de la sala del paso (el mismo que mide test_bloque_b y donde el estudiante busca): los escondites quedan a 4.5 m de él.
		# Las salas de aula y estudio tienen el punto contra el muro (WALL_STEPS); medirlas desde el centro dejaba la sala sin escondites.
		var center := _walkable(_demo_pos(entry[1]))
		var sites: Array = [] ## [distancia al punto de la sala, punto del piso, tipo de apoyo]
		for piece_v in pieces:
			var piece := piece_v as StaticBody3D
			if int(piece.get_meta("sala", -1)) != room:
				continue
			var kind := FURNITURE_SCRIPT.piece_kind(piece)
			if kind not in HIDE_SUPPORT_KINDS:
				continue
			var apoyo := _support_kind(piece, kind)
			for point in FURNITURE_SCRIPT.lee_points(piece, HIDE_LEE_M):
				sites.append([_flat_distance(point, center), point, apoyo])
		sites.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
		var count := 0
		for site: Array in sites:
			if count >= HIDE_PER_ROOM:
				break
			var walk := _walkable(site[1])
			if not _hide_site_ok(walk, center, placed, key_sites):
				continue
			if not FURNITURE_SCRIPT.open_spot(space, walk, exclude):
				continue
			var spot := HideSpot.new()
			spot.setup(str(entry[0]), str(site[2]))
			spot.set_meta("paso", str(entry[1])) # sala de la ruta a la que pertenece (test_muebles_reales R6)
			spot.name = "Escondite_%s_%d" % [spot.zone_id, placed.size()]
			_world.add_child(spot)
			spot.global_position = walk - Vector3(0, WALKABLE_OFFSET, 0)
			placed.append(walk)
			count += 1
		if count < HIDE_PER_ROOM:
			print("AVISO - la sala %s solo tiene %d escondites colocados" % [entry[1], count])


## Tipo de apoyo de un escondite: pizarra móvil, mesa o cubículo (un escritorio con panel a 1.2 m).
func _support_kind(piece: StaticBody3D, kind: String) -> String:
	if kind == "free_board":
		return "pizarra"
	if kind in ["archivador", "bookcase", "rack"]:
		return "armario" # T1 (C): un armario o rack pegado al muro también cubre (cerrado por delante)
	if kind == "desk":
		for other in _world.find_children("Mueble_panel*", "StaticBody3D", true, false):
			if _flat_distance((other as Node3D).global_position, piece.global_position) < 1.2:
				return "cubiculo"
	return "mesa"


## Índice de sala (ROUTE_ROOM_KINDS) del paso dado; -1 si no es un paso de la ruta.
func _route_room_index(step_id: String) -> int:
	for i in ROUTE_ROOM_KINDS.size():
		if str(ROUTE_ROOM_KINDS[i][0]) == step_id:
			return i
	return -1


## Puntos caminables de la rejilla alrededor de una sala, del más cercano a HIDE_IDEAL_M al más lejano.
## Un punto de la rejilla vale si _walkable lo deja donde está (un muro o el vacío lo desplazan).
func _hide_candidates(center: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var steps := int(HIDE_RANGE_M / HIDE_GRID_M)
	for ix in range(-steps, steps + 1):
		for iz in range(-steps, steps + 1):
			var raw := center + Vector3(ix * HIDE_GRID_M, 0.0, iz * HIDE_GRID_M)
			var d := _flat_distance(raw, center)
			if d < HIDE_GRID_M or d > HIDE_RANGE_M:
				continue
			var walk := _walkable(raw)
			if _flat_distance(walk, raw) <= 0.3:
				out.append(walk)
	out.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return absf(_flat_distance(a, center) - HIDE_IDEAL_M) < absf(_flat_distance(b, center) - HIDE_IDEAL_M))
	return out


## Un sitio sirve si queda en la sala, sobre la malla de navegación y lejos de piezas y otros escondites.
## Se elige antes que el mobiliario (que lo evita a su vez): no hay muebles en la sala al colocarlo.
func _hide_site_ok(walk: Vector3, center: Vector3, placed: Array[Vector3], key_sites: Array[Vector3]) -> bool:
	if _flat_distance(walk, center) > HIDE_RANGE_M or absf(walk.y - center.y) > HIDE_FLOOR_TOL_M:
		return false
	var on_nav := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, walk)
	# La malla queda 0.5-0.7 m bajo el piso de colisión (README, A4); una superficie de mueble queda más arriba.
	if _flat_distance(on_nav, walk) > 0.3 or absf(on_nav.y - (walk.y - WALKABLE_OFFSET)) > 0.9:
		return false
	for point in _all_points():
		if _piece_tapa(walk, point.global_position):
			return false
	for node in get_tree().get_nodes_in_group(NARRATIVA.NOTE_GROUP):
		if _flat_distance(walk, (node as Node3D).global_position) < HIDE_PIECE_CLEAR_M:
			return false
	for key_site in key_sites:
		if _flat_distance(walk, key_site) < HIDE_KEY_CLEAR_M:
			return false
	for other in placed:
		if _flat_distance(walk, other) < HIDE_GAP_M:
			return false
	return true


## Una pieza tapa un escondite si queda a menos de HIDE_PIECE_CLEAR_M en planta y en el mismo piso (|Δy| < 1.5 m).
## Los pisos están a 2.9 m o más: una pieza de otro piso no cuenta (T6 R1; la pizarra del piso 4 tapaba un escondite del piso 2).
func _piece_tapa(spot: Vector3, piece: Vector3) -> bool:
	return absf(piece.y - spot.y) < 1.5 and _flat_distance(spot, piece) < HIDE_PIECE_CLEAR_M


## Distancia en el plano horizontal (x, z).
func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _start_ambient() -> void:
	if not ResourceLoader.exists(AMBIENT):
		return
	var stream := load(AMBIENT) as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	_ambient = AudioStreamPlayer.new()
	_ambient.stream = stream
	_ambient.volume_db = -10.0
	add_child(_ambient)
	_ambient.play()


func _on_step_used(step_id: String, ok: bool) -> void:
	if not ok and Game.is_exit_step(step_id):
		hud.show_message("La puerta no abre. Te faltan piezas del proyecto.")


func _build_student() -> Student:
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


func _build_ghost() -> Ghost:
	var g := Ghost.new()
	g.name = "Ghost"
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	col.shape = capsule
	g.add_child(col)
	var agent := NavigationAgent3D.new()
	agent.name = "NavigationAgent3D"
	g.add_child(agent)
	return g

