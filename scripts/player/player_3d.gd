class_name PlayerController extends CharacterBody3D

@onready var gameStateController: GameStateController = %GameStateController
@onready var agent: NavigationAgent3D = $NavigationAgent3D

@export_group("Camera")
@export_range(0.0, 1.0) var mouse_sensitivity: float = 0.25
@export var tilt_upper_limit: float = PI / 3.0
@export var tilt_lower_limit: float = - PI / 8.0

@export_group("Movement")
@export var move_speed: float = 8.0
@export var acceleration: float = 20.0
@export var rotation_speed: float = 12.0
@export var jump_impulse: float = 4

var _camera_input_direction: Vector2 = Vector2.ZERO
var _last_movement_direction: Vector3 = Vector3.BACK
var _gravity: float = -9.81
var player_is_moving: bool = false
var _autopilot : bool = false

@onready var _camera_pivot: Node3D = %CameraPivot
@onready var _camera: Camera3D = %Camera3D
@onready var _skin: Rogue = %Rogue

@export_group("Collision")
@onready var collision_area: CollisionShape3D = $PhysicsCollider

@export_group("Actionables and Collectable")
@onready var actionable_finder: Area3D = $CameraPivot/ActionableFinderArea3D

@onready var shader_material: ShaderMaterial = ShaderMaterial.new()

# Referência ao GameUI para comunicação
@onready var game_ui: GameUI = get_node("/root/World/CanvasLayer") as GameUI

# Variáveis para controle analógico direito
var _right_analog_input: Vector2 = Vector2.ZERO

func enable_autopilot(target: Vector3) -> void:
	_autopilot = true
	agent.target_position = target
	
func finish_autopilot() -> void:
	_autopilot = false
	agent.target_position = position


func autopilot_arrived() -> bool:
	return _autopilot and agent.is_navigation_finished()

func _input(event: InputEvent) -> void:
	var is_camera_motion: bool = (
		event is InputEventMouseMotion
	)
	if is_camera_motion:
		# No mobile, ignora eventos de mouse que vêm de touch
		# pois a câmera é controlada pelo joystick virtual
		var is_mobile: bool = _is_mobile()
		if is_mobile:
			return
		
		_camera_input_direction = event.screen_relative * mouse_sensitivity

func _unhandled_input(_event: InputEvent) -> void:
	interact_input_handling()

func _is_mobile() -> bool:
	var platform: String = OS.get_name()
	return (platform == "Android") or (platform == "iOS")

func interact_input_handling() -> void:
	if Input.is_action_just_pressed("interact"):
		run_actionables()

func _physics_process(delta: float) -> void:
	# Verifica se há actionables disponíveis e comunica ao GameUI
	_check_actionables_availability()
	
	# Bloqueia movimentação se o estado do jogo não permitir
	if not gameStateController.can_player_move():
		velocity = Vector3.ZERO
		move_and_slide()
		return
	
	if _autopilot:
		var next_pos: Vector3 = agent.get_next_path_position()
		var dir: Vector3      = next_pos - global_transform.origin

		if dir.length() > 0.05:
			dir = dir.normalized()

			# move corpo
			velocity = velocity.move_toward(dir * move_speed, acceleration * delta)
			move_and_slide()
			# anima / blend + passos
			_skin.set_blend_position(velocity, move_speed)
			if velocity.length() > 0.1 and is_on_floor():
				play_step_sound()
			# gira CÂMERA e SKIN para a direção perseguida
			var target_yaw: float = atan2(dir.x, dir.z)
			_camera_pivot.rotation.y = lerp_angle(
				_camera_pivot.rotation.y, target_yaw, rotation_speed * delta)

			_last_movement_direction = dir
			skin_movement(false, delta)
		else:
			_autopilot = false
			_skin.is_grounded()
		return
	else:
		# Controles de Câmera
		_camera_input_direction = camera_rotation(_camera_input_direction, delta)
		# Entrada do controle analógico direito
		analog_stick_input(delta)
		# Movimento
		var is_starting_jump: bool = player_movement(delta)
		# Movimento da Skin
		skin_movement(is_starting_jump, delta)

func camera_rotation(camera_input_direction: Vector2, delta: float) -> Vector2:
	_camera_pivot.rotation.x += camera_input_direction.y * delta
	_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, tilt_lower_limit, tilt_upper_limit)
	_camera_pivot.rotation.y -= camera_input_direction.x * delta
	_camera_input_direction = Vector2.ZERO
	return _camera_input_direction

func analog_stick_input(delta: float) -> void:
	_right_analog_input.x = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X) * mouse_sensitivity
	_right_analog_input.y = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y) * mouse_sensitivity
	if _right_analog_input.length() > 0.1:
		_camera_pivot.rotation.y -= _right_analog_input.x * rotation_speed * delta
		_camera_pivot.rotation.x += _right_analog_input.y * rotation_speed * delta
		_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, tilt_lower_limit, tilt_upper_limit)

func player_movement(delta: float) -> bool:
	var raw_input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var forward: Vector3 = _camera.global_basis.z
	var right: Vector3 = _camera.global_basis.x
	var move_direction: Vector3 = forward * raw_input.y + right * raw_input.x
	move_direction.y = 0.0
	move_direction = move_direction.normalized()

	_skin.set_blend_position(velocity, move_speed)
	player_is_moving = velocity.x != 0 || velocity.y != 0
	if (player_is_moving && is_on_floor()):
		play_step_sound()

	var is_starting_jump: bool = jump_management(move_direction, delta)
	move_and_slide()

	if move_direction.length() > 0.2:
		_last_movement_direction = move_direction

	return is_starting_jump

func play_step_sound() -> void:
	if $FootstepAudioStreamPlayer3D/Timer.time_left <= 0:
		$FootstepAudioStreamPlayer3D.pitch_scale = randf_range(1.5, 3)
		$FootstepAudioStreamPlayer3D.play()
		$FootstepAudioStreamPlayer3D/Timer.start(0.485)
	return

func jump_management(move_direction: Vector3, delta: float) -> bool:
	var y_velocity: float = velocity.y
	velocity.y = 0
	velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)
	velocity.y = y_velocity + _gravity * delta

	var is_starting_jump: bool= Input.is_action_just_pressed("jump") and is_on_floor()
	if is_starting_jump:
		velocity.y += jump_impulse

	return is_starting_jump

func skin_movement(is_starting_jump: bool, delta: float) -> void:
	var target_angle: float = Vector3.BACK.signed_angle_to(_last_movement_direction, Vector3.UP)
	_skin.global_rotation.y = lerp_angle(_skin.rotation.y, target_angle, rotation_speed * delta)
	_skin.global_rotation.x = 0
	_skin.global_rotation.z = 0
	_skin.rotation_degrees.x = 0
	_skin.rotation_degrees.z = 0
	rotation_degrees = Vector3.ZERO

	if is_starting_jump:
		_skin.jump()
	elif not is_on_floor() and velocity.y < 0:
		_skin.fall()
	elif is_on_floor():
		_skin.is_grounded()

func _check_actionables_availability() -> void:
	var actionables: Array = actionable_finder.get_overlapping_areas()
	var has_actionables: bool = actionables.size() > 0
	
	# Comunica ao GameUI se há actionables disponíveis
	if game_ui:
		game_ui.set_interaction_available(has_actionables)

func run_actionables() -> void:
	var actionables: Array = actionable_finder.get_overlapping_areas()
	if actionables.size() > 0:
		actionables[0].action()
		return

func change_tool_in_hand(toolIndex: int) -> void:
	_skin.change_tool_in_hand(toolIndex)

func _on_collectable_finder_area_3d_body_entered(body: Node3D) -> void:
	if body.has_method("collect"):
		var material: Material = body.meshInstance3D.mesh.surface_get_material(0).duplicate()
		body.meshInstance3D.set_surface_override_material(0, material)
		material.next_pass = shader_material

func _on_collectable_finder_area_3d_body_exited(body: Node3D) -> void:
	if body.has_method("collect"):
		body.meshInstance3D.set_surface_override_material(0, null)
