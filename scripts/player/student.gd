class_name Student
extends CharacterBody3D
## El estudiante: primera persona, interacción y teléfono (GDD 6.1, 6.2, 6.6).

const WALK_SPEED := 2.2
const RUN_SPEED := 3.6
const GRAVITY := 9.8
const INTERACT_DISTANCE := 2.5
## Alturas relativas al centro del cuerpo. El centro de la cápsula (1.8 m) está a 0.9 m del piso, así que la
## cámara queda a 1.6 m del piso de pie (D5, medido en las capturas) y a 0.9 m al esconderse (GDD 6.6).
const STAND_EYE_HEIGHT := 0.7
const HIDE_EYE_HEIGHT := 0.0
const STEP_WALK_S := 0.5 ## intervalo entre pasos al caminar (C1)
const STEP_RUN_S := 0.32 ## intervalo entre pasos al correr (C1)
const HEART_NEAR_M := 10.0 ## el latido se oye a esta distancia o menos del fantasma (C1)
const LOOK_CONE_DEG := 30.0 ## medio ángulo del cono de visión: el estudiante mira al fantasma dentro de él (GDD 9.3, propuesta)
const SHAKE_S := 0.3 ## sacudida de cámara al tocar al estudiante (C2)
const SHAKE_AMPLITUDE_M := 0.03
const STAMINA_MAX := 100.0 ## resistencia para correr (GDD 6.1, propuesta)
const STAMINA_DRAIN_PER_S := 25.0 ## correr gasta 25 por segundo: unos 4 s desde el máximo
const STAMINA_RECOVER_PER_S := 15.0 ## caminar o estar quieto recupera 15 por segundo
const STAMINA_RESUME := 20.0 ## si se queda sin resistencia, debe recuperar esto antes de volver a correr

@onready var camera: Camera3D = $Head/Camera
@onready var phone: Phone = $Phone
@onready var flashlight: SpotLight3D = $Head/Camera/Flashlight
@onready var head: Node3D = $Head

signal hide_refused(reason: String) ## C fuera de un escondite o sin batería
signal contact_received ## el fantasma golpea al estudiante y le quita batería (C2: sacudida y viñeta)

var in_safe_zone := false
var focused: Interactable ## punto de la ruta que el jugador está mirando
var input_locked := false ## true mientras hay un menú o la pizarra abierta
var stealth_timer := 0.0 ## tiempo que lleva escondido y en silencio
var phone_view: PhoneView ## teléfono en primera persona, hijo de la cámara (S3)
var current_hide_spot: HideSpot = null ## escondite donde está el estudiante, o null
var dying := false ## true desde que el fantasma lo alcanza sin batería hasta la reaparición (no cuenta otra muerte)
var footsteps: AudioStreamPlayer3D ## pasos sobre el suelo (C1)
var phone_music: AudioStreamPlayer3D ## música del teléfono en bucle mientras está activa (C1)
var heartbeat: AudioStreamPlayer ## latido cuando el fantasma está cerca (C1)
var _step_left := 0.0
var _beat_left := 0.0
var _music_was_on := false
var _highlighted_piece: Interactable = null ## pieza resaltada porque el estudiante la mira (C4)
var _shake_left := 0.0 ## segundos de sacudida de cámara que quedan (C2)
var stamina := STAMINA_MAX ## resistencia actual para correr (GDD 6.1)
var _exhausted := false ## true desde que la resistencia llega a 0 hasta recuperar STAMINA_RESUME
var _running := false


func _ready() -> void:
	collision_mask = 1 | 2 ## piso y paredes (capa 1) + muebles (capa 2): no atraviesa pupitres ni estantes
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	flashlight.visible = false
	phone.battery_changed.connect(_on_battery_changed)
	phone.died_out.connect(_on_phone_dead)
	_register_phone_raise_action()
	phone_view = PhoneView.new()
	phone_view.name = "PhoneView"
	camera.add_child(phone_view)
	phone_view.bind(phone)
	footsteps = Sfx.make_player(self, "Pasos", Sfx.FOOTSTEP, true) as AudioStreamPlayer3D
	phone_music = Sfx.make_player(self, "MusicaTelefono", Sfx.PHONE_MUSIC, true, true) as AudioStreamPlayer3D
	heartbeat = Sfx.make_player(self, "Latido", Sfx.HEARTBEAT, false) as AudioStreamPlayer


## Tab sube y baja el teléfono (GDD 11). Se registra aquí, igual que las demás acciones de Game.
func _register_phone_raise_action() -> void:
	if InputMap.has_action("phone_raise"):
		return
	InputMap.add_action("phone_raise")
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_TAB
	InputMap.action_add_event("phone_raise", ev)


func _process(delta: float) -> void:
	head.position.y = HIDE_EYE_HEIGHT if phone.hiding else STAND_EYE_HEIGHT
	_update_shake(delta)
	# La linterna sale de la parte superior del teléfono, apuntando hacia donde mira el estudiante.
	flashlight.position = phone_view.position + phone_view.basis * Vector3(0.0, PhoneView.BODY_SIZE.y * 0.5, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	if input_locked:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# La sensibilidad viene de las opciones (D3); Esc no está aquí: abre el menú de pausa (D1, main.gd).
		rotate_y(-event.relative.x * Game.mouse_sensitivity)
		camera.rotate_x(-event.relative.y * Game.mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -1.4, 1.4)
	if event.is_action_pressed("interact"):
		_try_interact()
	if event.is_action_pressed("phone_raise"):
		phone_view.toggle_raised()
	if event.is_action_pressed("phone_music"):
		phone.toggle_music()
	if event.is_action_pressed("phone_flashlight"):
		if phone.toggle_flashlight():
			flashlight.visible = phone.flashlight_on
	if event.is_action_pressed("hide"):
		request_hide()


## C: esconde el teléfono dentro de un escondite o lo saca. Fuera de uno avisa (GDD 6.6).
func request_hide() -> void:
	if phone.hiding:
		phone.set_hiding(false)
		return
	if phone.set_hiding(true):
		return
	if phone.is_alive():
		hide_refused.emit("No hay dónde esconderse aquí.")
	else:
		hide_refused.emit("Sin batería no puedes esconderte.")


func _physics_process(delta: float) -> void:
	focused = _look_target() as Interactable
	_update_highlight()
	current_hide_spot = _find_hide_spot()
	phone.in_hide_spot = current_hide_spot != null
	_sync_phone_music()
	if input_locked:
		velocity = Vector3.ZERO
		return
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if phone.hiding:
		direction = Vector3.ZERO # escondido, el movimiento se bloquea hasta salir con C
	var running := update_stamina(delta, Input.is_action_pressed("run"), direction != Vector3.ZERO)
	var speed := RUN_SPEED if running else WALK_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()
	var walking := Vector2(velocity.x, velocity.z).length() > 0.1
	phone_view.set_moving(walking)
	advance_footsteps(delta, walking, running)
	phone.in_dark = _is_dark()
	phone.charging = in_safe_zone
	if phone.hiding and not phone.music_on:
		stealth_timer += delta
	else:
		stealth_timer = 0.0


## Resistencia (GDD 6.1): correr con movimiento gasta; caminar, estar quieto o escondido la recupera. A 0 no se puede
## correr hasta recuperar STAMINA_RESUME. Devuelve true si el estudiante corre en este cuadro.
func update_stamina(delta: float, wants_run: bool, moving: bool) -> bool:
	var running := wants_run and moving and not _exhausted and stamina > 0.0
	if running:
		stamina = maxf(0.0, stamina - STAMINA_DRAIN_PER_S * delta)
		if stamina <= 0.0:
			_exhausted = true
	else:
		stamina = minf(STAMINA_MAX, stamina + STAMINA_RECOVER_PER_S * delta)
		if stamina >= STAMINA_RESUME:
			_exhausted = false
	_running = running
	return running


## true si el estudiante está corriendo en este cuadro.
func is_running() -> bool:
	return _running


## Fracción de resistencia restante, de 0 a 1 (la barra del HUD).
func stamina_ratio() -> float:
	return stamina / STAMINA_MAX


## Escondite que contiene la posición del estudiante, o null.
func _find_hide_spot() -> HideSpot:
	for node in get_tree().get_nodes_in_group("hide_spots"):
		var spot := node as HideSpot
		if spot != null and spot.contains(global_position):
			return spot
	return null


## Pasos (C1): suena un paso por intervalo mientras se camina o corre. Devuelve true si sonó uno.
func advance_footsteps(delta: float, moving: bool, running: bool) -> bool:
	if not moving:
		_step_left = 0.0
		return false
	_step_left -= delta
	if _step_left > 0.0:
		return false
	_step_left = STEP_RUN_S if running else STEP_WALK_S
	Sfx.play(footsteps)
	return true


## Resalta la pieza mirada y quita el resaltado de la anterior (C4).
func _update_highlight() -> void:
	if focused == _highlighted_piece:
		return
	if _highlighted_piece != null:
		_highlighted_piece.set_highlight(false)
	if focused != null:
		focused.set_highlight(true)
	_highlighted_piece = focused


## Música del teléfono en bucle (C1): suena al encenderla y se detiene al apagarla.
func _sync_phone_music() -> void:
	if phone.music_on == _music_was_on:
		return
	_music_was_on = phone.music_on
	if _music_was_on:
		Sfx.play(phone_music)
	else:
		Sfx.stop(phone_music)


## Latido (C1, GDD 9.3): lo llama el fantasma cada cuadro con su punto del torso. Suena solo si el estudiante lo MIRA
## a 10 m o menos; el ritmo y el volumen crecen al acercarse.
func feel_ghost(dist: float, delta: float, ghost_point: Vector3) -> void:
	if dist > HEART_NEAR_M or not looks_at(ghost_point):
		_beat_left = 0.0
		return
	heartbeat.volume_db = heartbeat_volume_db(dist)
	_beat_left -= delta
	if _beat_left <= 0.0:
		_beat_left = heartbeat_interval_s(dist)
		Sfx.play(heartbeat)


## true si el estudiante mira el punto: dentro del cono de visión (LOOK_CONE_DEG) y sin un obstáculo entre la cámara
## y el punto (GDD 9.3). Un muro que corta la línea de visión no cuenta como mirada.
func looks_at(point: Vector3) -> bool:
	var from := camera.global_position
	var to_point := point - from
	if to_point.length() < 0.01:
		return true
	var forward := -camera.global_transform.basis.z
	if forward.angle_to(to_point) > deg_to_rad(LOOK_CONE_DEG):
		return false
	var query := PhysicsRayQueryParameters3D.create(from, point)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit["collider"] is Ghost


## 0 lejos (10 m o más), 1 pegado al fantasma.
static func heartbeat_closeness(dist: float) -> float:
	return clampf(1.0 - dist / HEART_NEAR_M, 0.0, 1.0)


## Segundos entre latidos: 1.0 s lejos, 0.6 s cerca.
static func heartbeat_interval_s(dist: float) -> float:
	return lerpf(1.0, 0.6, heartbeat_closeness(dist))


## Volumen del latido en dB: -24 lejos, -6 cerca.
static func heartbeat_volume_db(dist: float) -> float:
	return lerpf(-24.0, -6.0, heartbeat_closeness(dist))


func is_hidden_silently() -> bool:
	return phone.hiding and not phone.music_on


func _is_dark() -> bool:
	return not flashlight.visible and not in_safe_zone


func _look_target() -> Object:
	var space := get_world_3d().direct_space_state
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z) * INTERACT_DISTANCE
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit["collider"]


## Minijuego emergente que abre cada paso de misión de los pisos 3 y 4 antes de completarlo (jugabilidad-pisos-3-4).
const MINIGAME_BY_STEP := {
	"p3_sala_estudio_llave": "cables",
	"p3_laboratorio_herramienta": "depurar",
	"p4_secretaria_herramienta": "terminal",
	"p3_pizarra_codigo": "binario",
}
var _minigames_done := {}


func _try_interact() -> void:
	var target := _look_target()
	if target != null and target.has_method("interact"):
		if _needs_minigame(target):
			var step: String = (target as Interactable).step_id
			MinigamePopup.open(self, MINIGAME_BY_STEP[step], func():
				_minigames_done[step] = true
				if is_instance_valid(target):
					target.interact(self))
			return
		target.interact(self)


## Las pruebas headless no abren minijuegos (no hay quien los resuelva); en una partida con ventana, sí.
func _needs_minigame(target: Object) -> bool:
	if DisplayServer.get_name() == "headless" or not (target is Interactable):
		return false
	var step: String = (target as Interactable).step_id
	return MINIGAME_BY_STEP.has(step) and not _minigames_done.has(step) and Game.is_next_step(step)


func _on_battery_changed(_value: float) -> void:
	pass


## El fantasma toca al estudiante. Con batería quita vida; con batería en 0 muere (GDD 6.13).
func receive_contact(_ghost: Ghost) -> void:
	if dying:
		return
	if phone.is_alive():
		if phone.take_scare():
			_shake_left = SHAKE_S
			contact_received.emit()
	else:
		dying = true
		Game.on_player_died() # main.gd hace el fundido y llama a respawn()


## Sacudida de cámara (C2): desplazamiento aleatorio durante SHAKE_S; al terminar, la cámara vuelve al centro.
func _update_shake(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left -= delta
	if _shake_left > 0.0:
		camera.h_offset = randf_range(-SHAKE_AMPLITUDE_M, SHAKE_AMPLITUDE_M)
		camera.v_offset = randf_range(-SHAKE_AMPLITUDE_M, SHAKE_AMPLITUDE_M)
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0


## true mientras dura la sacudida de cámara (C2).
func is_shaking() -> bool:
	return _shake_left > 0.0


func respawn() -> void:
	if Game.has_last_safe:
		global_position = Game.last_safe_position + Vector3(0, 0.5, 0)
	phone.set_value(Phone.MAX * 0.3) # reaparece con 30 %, para no repetir la muerte al instante
	phone.hiding = false
	phone.music_on = false
	velocity = Vector3.ZERO
	dying = false


func _on_phone_dead() -> void:
	flashlight.visible = false
