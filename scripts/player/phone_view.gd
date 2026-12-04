class_name PhoneView
extends Node3D
## Teléfono del estudiante visto en primera persona (S3, GDD 6.3 y 6.13).
## Hijo de la cámara: cuerpo oscuro en la mano derecha, pantalla con batería, hora y estado.
## Tab (acción phone_raise) lo sube hacia el centro de la vista; otra pulsación lo baja.
## Se dibuja sin prueba de profundidad para que no se incruste en las paredes.
## Los datos vienen de Phone (scripts/game/phone.gd); aquí solo se muestran.

const BATTERY_AUDIO := preload("res://scripts/audio/battery_audio.gd") ## distorsión del sonido con batería baja (GDD 6.13)
const BODY_SIZE := Vector3(0.07, 0.14, 0.008)
const SCREEN_SIZE := Vector2(0.058, 0.118)
const REST_POS := Vector3(0.22, -0.2, -0.42)
const RAISED_POS := Vector3(0.03, -0.07, -0.34)
const REST_ROT := Vector3(-0.2, -0.3, 0.0) ## la pantalla queda girada hacia el centro de la vista
const RAISED_ROT := Vector3(-0.05, 0.0, 0.0)
const RAISE_SECONDS := 0.25
const LOW_BATTERY := 20.0
const BOB_AMPLITUDE := 0.004
const BOB_SPEED := 9.0
const SHAKE_MAX_M := 0.003 ## temblor de la pantalla con el efecto más fuerte (batería en 0, GDD 6.13)
const REDUCED_SHAKE_FACTOR := 0.3 ## «reducir parpadeos y efectos» (GDD 11) atenúa el temblor sin quitarlo

const BODY_COLOR := Color(0.07, 0.07, 0.08)
const SCREEN_ON_COLOR := Color(0.1, 0.16, 0.2)
const SCREEN_OFF_COLOR := Color(0.0, 0.0, 0.0)
const TEXT_COLOR := Color(0.92, 0.96, 1.0)
const LOW_COLOR := Color(1.0, 0.3, 0.3)
const PIXEL_SIZE := 0.00035
const PROJECT_FONT := preload("res://assets_externos/fuentes/Kenney Future Narrow.ttf") ## fuente CC0 del proyecto (T3)

var _phone: Phone
var _raised := false
var _tween: Tween
var _moving := false
var _bob_weight := 0.0
var _time := 0.0
var _shake_m := 0.0 ## amplitud del temblor de este cuadro (GDD 6.13)
var _jitter := Vector3.ZERO

var _pivot: Node3D
var _screen_material: StandardMaterial3D
var _battery_label: Label3D
var _clock_label: Label3D
var _status_label: Label3D
var _note_label: Label3D


func _ready() -> void:
	BATTERY_AUDIO.ensure_effects()
	_pivot = Node3D.new()
	_pivot.name = "Pivot"
	add_child(_pivot)

	var body := MeshInstance3D.new()
	body.name = "Body"
	var box := BoxMesh.new()
	box.size = BODY_SIZE
	body.mesh = box
	body.material_override = _opaque_material(BODY_COLOR, 0)
	_pivot.add_child(body)

	var screen := MeshInstance3D.new()
	screen.name = "Screen"
	var quad := QuadMesh.new()
	quad.size = SCREEN_SIZE
	screen.mesh = quad
	screen.position = Vector3(0, 0, BODY_SIZE.z * 0.5 + 0.0006)
	_screen_material = _opaque_material(SCREEN_ON_COLOR, 1)
	screen.material_override = _screen_material
	_pivot.add_child(screen)

	var face_z := BODY_SIZE.z * 0.5 + 0.0012
	_battery_label = _make_label(40, Vector3(0, 0.04, face_z))
	_clock_label = _make_label(24, Vector3(0, 0.005, face_z))
	_status_label = _make_label(18, Vector3(0, -0.03, face_z))
	_note_label = _make_label(30, Vector3(0.024, 0.045, face_z))
	_note_label.text = "♪"
	_note_label.visible = false

	position = REST_POS
	rotation = REST_ROT


## Conecta la vista con el teléfono del estudiante.
func bind(phone: Phone) -> void:
	_phone = phone
	_phone.battery_changed.connect(_on_battery_changed)
	refresh()


func _exit_tree() -> void:
	BATTERY_AUDIO.apply(0.0) # sin teléfono, el sonido vuelve a la normalidad


func _process(delta: float) -> void:
	_time += delta
	_bob_weight = move_toward(_bob_weight, 1.0 if _moving else 0.0, delta * 4.0)
	var level := effect_level()
	_shake_m = shake_amplitude_m(level, Game.reduce_flicker)
	_jitter = Vector3(randf_range(-_shake_m, _shake_m), randf_range(-_shake_m, _shake_m), 0.0)
	BATTERY_AUDIO.apply(level)
	_pivot.position = Vector3(0, sin(_time * BOB_SPEED) * BOB_AMPLITUDE * _bob_weight, 0) + _jitter
	refresh()
	if _note_label.visible:
		_note_label.modulate.a = 0.55 + 0.45 * sin(_time * 6.0)


## Actualiza el texto y los colores según el teléfono.
func refresh() -> void:
	if _phone == null:
		return
	var alive := is_screen_on()
	_screen_material.albedo_color = SCREEN_ON_COLOR if alive else SCREEN_OFF_COLOR
	_battery_label.visible = alive
	_clock_label.visible = alive
	_status_label.visible = alive
	_note_label.visible = alive and _phone.music_on
	if not alive:
		_battery_label.text = ""
		_clock_label.text = ""
		_status_label.text = ""
		return
	_battery_label.text = "%d %%" % roundi(_phone.value)
	_battery_label.modulate = LOW_COLOR if is_battery_low() else TEXT_COLOR
	_clock_label.text = Game.clock_text()
	var parts: Array[String] = []
	if _phone.flashlight_on:
		parts.append("LUZ")
	if _phone.hiding:
		parts.append("OCULTO")
	_status_label.text = "  ".join(parts)


## Texto completo de la pantalla (batería, hora y estado). Vacío si el teléfono está apagado.
func screen_text() -> String:
	if not is_screen_on():
		return ""
	return "%s\n%s\n%s" % [_battery_label.text, _clock_label.text, _status_label.text]


func is_screen_on() -> bool:
	return _phone != null and _phone.is_alive()


## Intensidad del efecto de batería baja (GDD 6.13) con la batería actual: 0 sobre 50 %.
func effect_level() -> float:
	return Phone.distortion_level(_phone.value) if _phone != null else 0.0


## Amplitud del temblor (m) que se aplica este cuadro; 0 si no hay efecto.
func current_shake_m() -> float:
	return _shake_m


## Amplitud del temblor para un nivel de efecto. «Reducir parpadeos» lo atenúa (GDD 11).
static func shake_amplitude_m(level: float, reduced: bool) -> float:
	return SHAKE_MAX_M * clampf(level, 0.0, 1.0) * (REDUCED_SHAKE_FACTOR if reduced else 1.0)


func is_battery_low() -> bool:
	return is_screen_on() and _phone.value <= LOW_BATTERY


func is_raised() -> bool:
	return _raised


## Sube o baja el teléfono con una animación suave. Devuelve true si queda levantado.
func toggle_raised() -> bool:
	set_raised(not _raised)
	return _raised


func set_raised(raised: bool) -> void:
	_raised = raised
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	var target_pos := RAISED_POS if _raised else REST_POS
	var target_rot := RAISED_ROT if _raised else REST_ROT
	_tween.tween_property(self, "position", target_pos, RAISE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "rotation", target_rot, RAISE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## El balanceo al caminar es mínimo (GDD 6.1: sin head-bob intenso).
func set_moving(moving: bool) -> void:
	_moving = moving


func _on_battery_changed(_value: float) -> void:
	refresh()


func _make_label(font_size: int, pos: Vector3) -> Label3D:
	var label := Label3D.new()
	label.font = PROJECT_FONT
	label.font_size = font_size
	label.pixel_size = PIXEL_SIZE
	label.position = pos
	label.modulate = TEXT_COLOR
	label.shaded = false
	label.no_depth_test = true
	label.render_priority = 2
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pivot.add_child(label)
	return label


func _opaque_material(color: Color, priority: int) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if priority > 0 else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	mat.no_depth_test = true
	mat.render_priority = priority
	return mat
