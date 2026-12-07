class_name Ghost
extends CharacterBody3D
## Fantasma: tramos por reloj (S8, GDD 5), director, vigilia, acecho, persecución, búsqueda sistemática,
## regreso a su casa (sala de estudio del piso 3, GDD 9.2, 9.3) y aprendizaje de escondites.
## Requiere un NavigationAgent3D hijo y una malla de navegación en el mapa.

enum State { VIGILIA, ACECHO, PERSECUCION, REGRESO, BUSQUEDA }

const BASE_SPEED := 1.6
const LOST_SIGHT_S := 10.0
const HIDE_LEARN_AFTER := 3 ## escapes en la misma zona antes de revisar escondites
const CONTACT_DISTANCE := 1.0 ## sin batería, a 1 m el fantasma alcanza al estudiante y muere (GDD 6.10, 6.13)
const SCARE_DISTANCE_M := 3.0 ## con batería, a menos de 3 m asusta: −15 % y al menos 2 s entre sustos (GDD 6.13)
const WANDER_INTERVAL_S := 6.0
const MUSIC_REPEL_M := 6.0 ## con la música encendida no se acerca a menos de esta distancia (GDD 6.4, propuesta)
const HIDDEN_LOST_S := 5.0 ## escondido y en silencio, lo pierde tras 5 s sin verlo (GDD 6.6, decidido)
const HIDDEN_SEARCH_FACTOR := 0.5 ## velocidad mientras busca hacia la última posición conocida (decisión: el GDD no la fija)
const SPOT_REACH_M := 1.5 ## a esta distancia de un escondite, el fantasma lo revisa (GDD 9.3)
const SEARCH_SPEED_FACTOR := 0.75 ## velocidad al revisar salas y escondites tras perder al jugador (decisión: el GDD no la fija)
const SEARCH_FLOOR_TOL_M := 1.5 ## un escondite de la búsqueda está en el mismo piso que la última posición conocida
const SEARCH_RADIUS_M := 10.0 ## escondites a esta distancia de la última posición conocida entran en la búsqueda (GDD 9.3)
const SEARCH_MAX_POINTS := 4 ## última posición conocida y hasta 3 escondites, en orden de cercanía
const SEARCH_STEP_TIMEOUT_S := 8.0 ## si no llega a una parada en este tiempo, pasa a la siguiente
const SEARCH_ARRIVE_MIN_S := 0.5 ## espera mínima antes de dar una parada por llegada (la ruta tarda en calcularse)
const ABSENT_SPEED_FACTOR := 0.5 ## tramo 0 (ausente o casi ausente, GDD 5): deambula despacio y sin verse
const IDLE_HOME_S := 20.0 ## en vigilia sin ver al estudiante durante este tiempo, vuelve a su casa (GDD 9.3)
const HOME_MATCH_M := 2.0 ## a menos de esta distancia (horizontal) de su casa ya está en casa
const APPEAR_S := 8.0 ## tras un acecho del director, el fantasma se ve este tiempo (apariciones, GDD 5)
const RESEARCH_ZONE_ID := "N3-SALATRABAJO" ## zona segura de la sala de estudio del piso 3 (id = código del recinto, como las demás zonas; GDD_poliupe 7, 9.3 = sala de investigación)
const HOME_SEARCH_FRAMES := 120 ## cuadros que se busca la sala de estudio antes de quedarse en el punto de aparición
const LOOK_HEIGHT_M := 0.9 ## el latido mide la mirada al torso del fantasma
const WALKABLE_OFFSET := 1.0 ## el punto caminable de un escondite está 1 m sobre su origen
const BOB_AMPLITUDE_M := 0.05 ## la silueta flota 5 cm arriba y abajo (C2)
const BOB_HZ := 0.5
const MODEL_PATH := "res://assets_externos/modelos/kenney_graveyard/character-ghost.glb" ## Kenney Graveyard Kit, CC0
const MODEL_HEIGHT_M := 1.8 ## alto visible del fantasma: igual al del estudiante
## Firma sonora por tramo (GDD 12, S5). Índice = tramo (0 ausente no suena). Susurro: intervalo en segundos [mín, máx].
const WHISPER_RANGE := [Vector2(8.0, 15.0), Vector2(5.0, 10.0), Vector2(3.0, 6.0)] ## tramos 1, 2 y 3
const VOICE_DB := [-12.0, -8.0, -4.0, 0.0] ## volumen de la voz por tramo (0 a 3)
const VOICE_PITCH := [1.0, 1.0, 1.08, 1.16] ## tono de la voz por tramo (0 a 3)

@onready var agent: NavigationAgent3D = $NavigationAgent3D

var state: State = State.VIGILIA
var target: Student
var director_timer := 0.0
var lost_timer := 0.0
var wander_timer := 0.0
var escapes_by_zone := {}
var home_position := Vector3.ZERO
var _return_target := Vector3.ZERO ## a dónde va en REGRESO (casa o un punto enviado por una misión)
var _regreso_time := 0.0
var _frames_alive := 0
var _placed_on_navmesh := false
var _home_resolved := false ## true cuando la casa es la sala de estudio (o se rindió buscarla)
var _home_tries := 0
var _music_was_on := false
var patrol_spot: HideSpot = null ## escondite que visita en vigilia tras aprender la zona (GDD 9.3)
var _last_known := Vector3.ZERO ## última posición del estudiante vista sin esconderse
var _has_last_known := false
var voice: AudioStreamPlayer3D ## susurro en vigilia (C1)
var scream: AudioStreamPlayer3D ## grito al entrar en persecución (C1)
var whisper_left := 0.0 ## segundos hasta el próximo susurro
var _prev_state: State = State.VIGILIA
var _body: Node3D ## silueta visible: nodo Modelo (fantasma CC0 real) bajo la silueta que flota (C2)
var _bob_time := 0.0
var search_route: Array[Vector3] = [] ## paradas de la búsqueda (9.3): la última posición conocida y escondites cercanos
var _search_index := 0
var _search_time := 0.0
var _idle_s := 0.0 ## segundos seguidos en vigilia sin ver al estudiante
var _appear_left := 0.0 ## segundos que queda visible tras un acecho del director
var _signature_tier := -1 ## tramo cuya firma sonora está aplicada a la voz

signal caught_student(student: Student)
signal whispered ## el susurro suena; main.gd muestra el subtítulo si está activado (D3)


func _ready() -> void:
	_build_body()
	_build_voice()
	agent.path_desired_distance = 0.6
	agent.target_desired_distance = 0.8
	collision_mask = 1 # no choca con el mobiliario (capa 2)
	director_timer = Game.ghost_director_interval(1)
	home_position = global_position
	_return_target = home_position


func setup(student: Student) -> void:
	target = student


## Una misión envía al fantasma cerca de un punto (p. ej. la zona de la marca del sigilo).
func send_to(point: Vector3) -> void:
	var map := agent.get_navigation_map()
	if map.is_valid():
		point = NavigationServer3D.map_get_closest_point(map, point)
	_enter_regreso(point)


## Director (9.3): acerca al fantasma al estudiante, por ejemplo tras un error en un puzzle.
func pull_toward_student() -> void:
	if state == State.VIGILIA or state == State.REGRESO:
		state = State.ACECHO
	lost_timer = 0.0


func _enter_regreso(point: Vector3) -> void:
	state = State.REGRESO
	_return_target = point
	_regreso_time = 0.0


func _physics_process(delta: float) -> void:
	_frames_alive += 1
	_bob_time += delta
	_body.position.y = bob_offset(_bob_time)
	if not _placed_on_navmesh and _frames_alive >= 3:
		_snap_to_navmesh()
	if not _home_resolved:
		_resolve_home()
	if target == null or Game.finished:
		return
	var tier := Game.ghost_tier()
	if tier == 0:
		_absent(delta)
		return
	_apply_signature(tier)
	var speed: float = BASE_SPEED * Game.preset()["ghost_speed"] * Game.ghost_tier_multiplier()
	var dist := global_position.distance_to(target.global_position)
	target.feel_ghost(dist, delta, global_position + Vector3(0.0, LOOK_HEIGHT_M, 0.0))
	var hidden: bool = target.is_hidden_silently()
	# En una zona segura el estudiante es invisible para el fantasma (GDD 6.5).
	var sees_student: bool = dist <= float(Game.preset()["detection_m"]) \
		and not hidden and not target.in_safe_zone
	if not hidden or not _has_last_known:
		_last_known = target.global_position
		_has_last_known = true
	var music_on: bool = target.phone.music_on
	# Al apagar la música, el fantasma vuelve a vigilia (GDD 6.4).
	if _music_was_on and not music_on:
		state = State.VIGILIA
	_music_was_on = music_on

	_update_director(delta)
	_update_voice(delta)
	_update_state(delta, sees_student, hidden)
	_update_visibility(delta)
	if state == State.PERSECUCION and _prev_state != State.PERSECUCION:
		Sfx.play(scream) # un grito por cada entrada en persecución (C1)
	if state == State.PERSECUCION and hidden:
		speed *= HIDDEN_SEARCH_FACTOR # busca a ciegas hacia la última posición conocida
	elif state == State.BUSQUEDA:
		speed *= SEARCH_SPEED_FACTOR

	if music_on and dist < MUSIC_REPEL_M:
		# La música no lo aleja del todo, solo le impide acercarse: retrocede hasta la distancia de disuasión.
		agent.target_position = _repel_point()
	elif state == State.VIGILIA:
		_wander(delta)
	elif state == State.ACECHO:
		agent.target_position = target.global_position
	elif state == State.PERSECUCION:
		agent.target_position = _last_known if hidden else target.global_position
	elif state == State.BUSQUEDA:
		_update_busqueda(delta)
	elif state == State.REGRESO:
		agent.target_position = _return_target

	_move_towards_next(speed, delta)
	_check_contact(dist)
	_check_spot_contact()
	_prev_state = state


## Tramo 0 (S8, GDD 5, "ausente o casi ausente"): deambula despacio, sin verse, sin oírse, sin perseguir ni asustar.
func _absent(delta: float) -> void:
	state = State.VIGILIA
	visible = false
	_appear_left = 0.0
	director_timer = Game.ghost_director_interval(1)
	_wander(delta)
	var speed: float = BASE_SPEED * Game.preset()["ghost_speed"] * ABSENT_SPEED_FACTOR
	_move_towards_next(speed, delta)


func _wander(delta: float) -> void:
	wander_timer -= delta
	if wander_timer <= 0.0 or agent.is_navigation_finished():
		_pick_wander_point()
		wander_timer = WANDER_INTERVAL_S


## Punto de la malla a MUSIC_REPEL_M del estudiante, en la dirección en la que está el fantasma.
func _repel_point() -> Vector3:
	var away := global_position - target.global_position
	away.y = 0.0
	if away.length() < 0.01:
		away = Vector3.FORWARD
	var raw := target.global_position + away.normalized() * MUSIC_REPEL_M
	return _nav_point(raw)


## Altura de la silueta sobre la malla de navegación. La malla es la que define el suelo que recorre la ruta
## (incluidas escaleras y rampas): el origen del fantasma va 0.41 m por encima, como sobre el suelo llano.
const NAV_TO_BODY_M := 0.41


## En reposo, lo pone a la altura de la malla bajo él. Usa la malla y no un rayo contra los cuerpos físicos: un rayo
## pegaba al fantasma encima del mobiliario (capa 2) y, en las rampas, la altura física queda por debajo de la ruta.
## En marcha la altura la lleva la ruta (ver _move_towards_next).
func _follow_floor() -> void:
	var map := agent.get_navigation_map()
	if not map.is_valid():
		return
	var surface := NavigationServer3D.map_get_closest_point(map, global_position)
	global_position.y = surface.y + NAV_TO_BODY_M


## Voz del fantasma (C1): reproductor de susurro y de grito.
func _build_voice() -> void:
	voice = Sfx.make_player(self, "Voz", Sfx.WHISPER, true) as AudioStreamPlayer3D
	scream = Sfx.make_player(self, "Grito", Sfx.SCREAM, true) as AudioStreamPlayer3D
	var first := whisper_range(1)
	whisper_left = randf_range(first.x, first.y)


## Susurro (C1, GDD 9.2): en vigilia, cada vez más seguido y más fuerte según el tramo (GDD 12, S5).
func _update_voice(delta: float) -> void:
	if state != State.VIGILIA:
		return
	whisper_left -= delta
	if whisper_left <= 0.0:
		Sfx.play(voice)
		whispered.emit()
		var range_s := whisper_range(Game.ghost_tier())
		whisper_left = randf_range(range_s.x, range_s.y)


## Firma sonora del tramo (GDD 12): volumen y tono de la voz según el tramo actual; se aplica solo al cambiar de tramo.
func _apply_signature(tier: int) -> void:
	if tier == _signature_tier or voice == null:
		return
	_signature_tier = tier
	voice.volume_db = voice_volume_db(tier)
	voice.pitch_scale = voice_pitch(tier)


## Intervalo entre susurros [mín, máx] en segundos para un tramo (1 a 3).
static func whisper_range(tier: int) -> Vector2:
	return WHISPER_RANGE[clampi(tier, 1, 3) - 1]


## Volumen de la voz en dB para un tramo (0 a 3).
static func voice_volume_db(tier: int) -> float:
	return VOICE_DB[clampi(tier, 0, 3)]


## Tono de la voz para un tramo (0 a 3).
static func voice_pitch(tier: int) -> float:
	return VOICE_PITCH[clampi(tier, 0, 3)]


## Cuerpo visible (C2, GDD 9.2, T4): modelo CC0 real de fantasma (Kenney Graveyard Kit, character-ghost.glb),
## escalado para medir MODEL_HEIGHT_M de alto y centrado en el origen (pies a -0.9 m). Pálido y semitransparente, flota.
func _build_body() -> void:
	_body = Node3D.new()
	_body.name = "Silueta"
	add_child(_body)
	var scene := load(MODEL_PATH) as PackedScene
	var model := scene.instantiate() as Node3D
	model.name = "Modelo"
	_body.add_child(model)
	var meshes := _meshes_under(model)
	var bounds := _bounds_of(model, meshes)
	var factor := MODEL_HEIGHT_M / bounds.size.y
	model.scale = Vector3.ONE * factor
	model.position = Vector3(0.0, -MODEL_HEIGHT_M * 0.5 - bounds.position.y * factor, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.85, 1.0, 0.45)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(0.45, 0.6, 1.0)
	mat.emission_energy_multiplier = 1.2
	for mesh in meshes:
		mesh.material_override = mat
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.5, 0.65, 1.0)
	glow.light_energy = 0.8
	glow.omni_range = 4.0
	add_child(glow)


## Mallas MeshInstance3D bajo un nodo (en orden de árbol).
func _meshes_under(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		out.append(node as MeshInstance3D)
	return out


## AABB de las mallas en el espacio del modelo (sin su escala propia), para medir alto y pie.
func _bounds_of(model: Node3D, meshes: Array[MeshInstance3D]) -> AABB:
	var box := AABB()
	var first := true
	for mesh in meshes:
		var part: AABB = (model.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


## Flotar (C2): desplazamiento vertical de la silueta en el tiempo t (5 cm, 0.5 Hz).
static func bob_offset(t: float) -> float:
	return sin(TAU * BOB_HZ * t) * BOB_AMPLITUDE_M


## Pone al fantasma sobre la malla de navegación más cercana (su punto de spawn puede caer sobre un objeto).
func _snap_to_navmesh() -> void:
	_placed_on_navmesh = true
	var map := agent.get_navigation_map()
	if not map.is_valid():
		return
	global_position = NavigationServer3D.map_get_closest_point(map, global_position) + Vector3(0.0, NAV_TO_BODY_M, 0.0)
	home_position = global_position
	_return_target = home_position


## Casa del fantasma (GDD 9.2, 9.3): la sala de estudio del piso 3. La busca en la escena; si todavía no existe,
## lo intenta en los cuadros siguientes. Al encontrarla, el fantasma empieza allí, ausente.
func _resolve_home() -> void:
	_home_tries += 1
	if _home_tries > HOME_SEARCH_FRAMES:
		_home_resolved = true ## sin esa sala: la casa queda en el punto de aparición
		return
	var zone := _research_zone()
	if zone == null:
		return
	_home_resolved = true
	home_position = _nav_point(zone.global_position)
	_return_target = home_position
	global_position = home_position


func _research_zone() -> Node3D:
	for node in get_tree().root.find_children("*", "SafeZone", true, false):
		if str(node.get("zone_id")) == RESEARCH_ZONE_ID:
			return node as Node3D
	return null


## Punto más cercano de la malla de navegación (o el mismo punto si la malla aún no existe).
func _nav_point(point: Vector3) -> Vector3:
	var map := agent.get_navigation_map()
	if map.is_valid():
		return NavigationServer3D.map_get_closest_point(map, point)
	return point


func _update_director(delta: float) -> void:
	# El director cada N s sin encuentro acerca al fantasma al estudiante (9.3). N depende del tramo del reloj (S8).
	if state != State.VIGILIA:
		director_timer = Game.ghost_director_interval()
		return
	director_timer -= delta
	if director_timer <= 0.0:
		director_timer = Game.ghost_director_interval()
		_appear_left = APPEAR_S
		state = State.ACECHO


## Apariciones (GDD 5): en vigilia el fantasma se oye pero no se ve; se ve al acechar, perseguir o buscar.
func _update_visibility(delta: float) -> void:
	_appear_left = maxf(0.0, _appear_left - delta)
	visible = state == State.ACECHO or state == State.PERSECUCION or state == State.BUSQUEDA or _appear_left > 0.0


func _update_state(delta: float, sees_student: bool, hidden: bool) -> void:
	if state != State.VIGILIA:
		_idle_s = 0.0
	match state:
		State.VIGILIA:
			if sees_student:
				state = State.PERSECUCION
			else:
				# Sin ver al estudiante un rato, vuelve a su casa (GDD 9.3).
				_idle_s += delta
				if _idle_s >= IDLE_HOME_S:
					_idle_s = 0.0
					if _flat_distance(global_position, home_position) > HOME_MATCH_M:
						_enter_regreso(home_position)
		State.ACECHO:
			if sees_student:
				state = State.PERSECUCION
			else:
				lost_timer += delta
				if lost_timer > LOST_SIGHT_S:
					lost_timer = 0.0
					state = State.VIGILIA
		State.PERSECUCION:
			if sees_student:
				lost_timer = 0.0
			else:
				lost_timer += delta
				var limit := HIDDEN_LOST_S if hidden else LOST_SIGHT_S
				if lost_timer >= limit:
					lost_timer = 0.0
					# El jugador se escondió con éxito: el fantasma aprende ese tipo de escondite (GDD 9.3).
					if hidden and target.current_hide_spot != null:
						record_escape(target.current_hide_spot.zone_id)
					_enter_busqueda()
		State.BUSQUEDA:
			if sees_student:
				state = State.PERSECUCION
				lost_timer = 0.0
			elif _search_index >= search_route.size():
				_enter_regreso(home_position)
		State.REGRESO:
			_regreso_time += delta
			if sees_student:
				state = State.PERSECUCION
			elif _regreso_time > 0.5 and agent.is_navigation_finished():
				state = State.VIGILIA


## Búsqueda sistemática (GDD 9.3): tras perder al jugador, visita su última posición conocida y luego los
## escondites cercanos, del más cercano al siguiente, en lugar de patrullar al azar.
func _enter_busqueda() -> void:
	state = State.BUSQUEDA
	search_route = _search_route_from(_last_known)
	_search_index = 0
	_search_time = 0.0
	agent.target_position = search_route[0]


## Paradas de la búsqueda: el origen y, de cada escondite cercano (SEARCH_RADIUS_M), el más próximo a la parada anterior.
func _search_route_from(origin: Vector3) -> Array[Vector3]:
	var route: Array[Vector3] = [_nav_point(origin)]
	var candidates: Array[HideSpot] = []
	for node in get_tree().get_nodes_in_group("hide_spots"):
		var spot := node as HideSpot
		# Mismo piso que la última posición (los pisos están a 2.9 m o más): no se busca en la planta de arriba o de abajo.
		if spot != null and _flat_distance(spot.global_position, origin) <= SEARCH_RADIUS_M and absf(spot.global_position.y - origin.y) < SEARCH_FLOOR_TOL_M:
			candidates.append(spot)
	var current: Vector3 = route[0]
	while route.size() < SEARCH_MAX_POINTS and not candidates.is_empty():
		var best := 0
		for i in candidates.size():
			if _flat_distance(candidates[i].global_position, current) < _flat_distance(candidates[best].global_position, current):
				best = i
		var spot: HideSpot = candidates[best]
		candidates.remove_at(best)
		current = _nav_point(spot.global_position + Vector3(0.0, WALKABLE_OFFSET, 0.0))
		route.append(current)
	return route


## Avanza por la ruta de búsqueda: pasa a la siguiente parada al llegar o al agotar su tiempo.
func _update_busqueda(delta: float) -> void:
	if _search_index >= search_route.size():
		return
	_search_time += delta
	var arrived := _search_time > SEARCH_ARRIVE_MIN_S and agent.is_navigation_finished()
	if arrived or _search_time >= SEARCH_STEP_TIMEOUT_S:
		_search_index += 1
		_search_time = 0.0
		if _search_index < search_route.size():
			agent.target_position = search_route[_search_index]


func _pick_wander_point() -> void:
	# Con una zona aprendida, visita un escondite de esa zona (GDD 9.3).
	var spot := _learned_spot()
	if spot != null:
		patrol_spot = spot
		agent.target_position = spot.global_position
		return
	patrol_spot = null
	# Punto aleatorio cercano para patrullar. Se ajusta a la malla: un destino fuera de ella no tiene ruta y el fantasma se quedaba quieto.
	var offset := Vector3(randf_range(-8.0, 8.0), 0.0, randf_range(-8.0, 8.0))
	agent.target_position = _nav_point(global_position + offset)


## Escondite de una zona con HIDE_LEARN_AFTER escapes o más: el más cercano, sin repetir el que acaba de revisar.
func _learned_spot() -> HideSpot:
	var best: HideSpot = null
	var best_d := INF
	for node in get_tree().get_nodes_in_group("hide_spots"):
		var spot := node as HideSpot
		if spot == null or int(escapes_by_zone.get(spot.zone_id, 0)) < HIDE_LEARN_AFTER:
			continue
		var d := global_position.distance_to(spot.global_position)
		if spot == patrol_spot and d < SPOT_REACH_M:
			continue
		if d < best_d:
			best_d = d
			best = spot
	return best


## Revisa el escondite donde está el estudiante: en vigilia, el que visita; en búsqueda, el que tiene a su alcance.
## Si el jugador está dentro cuando llega, lo encuentra (GDD 9.3).
func _check_spot_contact() -> void:
	var spot := target.current_hide_spot
	if spot == null or target.in_safe_zone:
		return
	if state == State.VIGILIA and spot != patrol_spot:
		return
	if state != State.VIGILIA and state != State.BUSQUEDA:
		return
	if global_position.distance_to(spot.global_position) <= SPOT_REACH_M:
		target.receive_contact(self)


## Avanza por la ruta de la malla de navegación, que ya evita muros. La altura la lleva el propio punto de la ruta
## (escaleras y rampas). No se usa move_and_slide: contra el talud de una rampa anula la componente vertical y el
## fantasma se quedaba atascado en lo alto de la escalera sin bajar (causa del fallo de test_fantasma).
func _move_towards_next(speed: float, delta: float) -> void:
	if agent.is_navigation_finished():
		velocity = Vector3.ZERO
		_follow_floor()
		return
	# El punto de la ruta está sobre la malla; el origen del fantasma, NAV_TO_BODY_M por encima.
	var goal := agent.get_next_path_position() + Vector3(0.0, NAV_TO_BODY_M, 0.0)
	var step := goal - global_position
	var motion := step.limit_length(speed * delta)
	# GDD 6.5: con la puerta de una zona segura cerrada por dentro, el fantasma no entra y espera fuera.
	if SafeZone.blocks_entry(global_position, global_position + motion):
		velocity = Vector3.ZERO
		return
	global_position += motion
	velocity = motion / maxf(delta, 0.0001)


## Contacto (GDD 6.10, 6.13): con batería, a menos de 3 m asusta (el estudiante aplica el −15 % y la pausa de 2 s);
## sin batería, a 1 m lo alcanza y muere.
func _check_contact(dist: float) -> void:
	if target.in_safe_zone:
		return
	if target.phone.is_alive():
		if dist < SCARE_DISTANCE_M:
			target.receive_contact(self)
	elif dist <= CONTACT_DISTANCE:
		target.receive_contact(self)


## Reubica al fantasma (B6, GDD 6.10): nuevo punto de vigilia y nueva casa; olvida la persecución anterior.
func relocate_home(point: Vector3) -> void:
	global_position = point
	home_position = point
	_return_target = point
	_home_resolved = true
	state = State.VIGILIA
	lost_timer = 0.0
	wander_timer = 0.0
	_idle_s = 0.0
	patrol_spot = null
	_has_last_known = false
	agent.target_position = point


## Llamado por el estudiante cuando el jugador se esconde en una zona y el fantasma escapa.
func record_escape(zone_id: String) -> void:
	escapes_by_zone[zone_id] = escapes_by_zone.get(zone_id, 0) + 1


## Distancia en el plano horizontal (x, z).
func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
