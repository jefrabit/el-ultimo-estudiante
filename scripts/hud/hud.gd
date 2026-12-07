extends CanvasLayer
## HUD mínimo (GDD 11): batería, reloj, objetivo, aviso de interacción, estado del teléfono
## y la pizarra para escribir el código. Se construye por código.

signal code_submitted(code: String)
## Panel de misiones: opción elegida, respuesta escrita y cierre con Cancelar.
signal option_chosen(index: int)
signal text_answered(text: String)
signal panel_closed

## Objetivos del HUD con los nombres reales de los recintos de la EPIS (data/edificio/recintos.json, nombre_lamina).
const STEP_HINTS := {
	"p3_sala_estudio_llave": "Busca la tarjeta en la Sala de Trabajo para estudiantes",
	"p3_laboratorio_herramienta": "Ve al laboratorio del piso 3",
	"p4_secretaria_herramienta": "Sube a la Secretaría del piso 4 sin que te vea",
	"p2_coordinacion_herramienta": "Baja al data center y toma la herramienta",
	"p1_aula_herramienta": "Baja al Aula 01 y resuelve el circuito de la pizarra",
	"subsuelo_almacen_herramienta": "Baja al semisótano, al depósito de limpieza, y busca la carpeta con la linterna encendida",
	"p3_pizarra_codigo": "Escribe el código en la pizarra de la Sala de Trabajo",
	"p1_hall_salida": "Sal por la puerta principal del hall o por la de servicio",
}

var student: Student
var _battery: Label
var _clock: Label
var _objective: Label
var _status: Label
var _keys_label: Label ## llaves del estudiante (GDD 6.2): «Llaves: llave del decano» o «Llaves: ninguna»
var _hint: Label
var _message: Label
var _code_panel: PanelContainer
var _code_input: LineEdit
var _code_error: Label
var _mission_line: Label
var _mission_panel: PanelContainer
var _mission_title: Label
var _mission_body: Label
var _mission_options: VBoxContainer
var _mission_input: LineEdit
var _mission_send: Button
var _mission_error: Label
var sfx_success: AudioStreamPlayer ## acierto de misión (C1)
var sfx_error: AudioStreamPlayer ## fallo de misión (C1)
var _vignette: TextureRect ## viñeta roja al tocar al estudiante (C2)
var _vignette_left := 0.0 ## segundos que quedan de viñeta
var _progress_box: VBoxContainer ## barra de progreso de la misión (C4)
var _progress_label: Label
var _progress_bar: ProgressBar
var _subtitle: Label ## subtítulo de la voz del fantasma (D3)
var _subtitle_left := 0.0
var _reading_panel: PanelContainer ## panel de lectura de una nota (GDD 7): título, texto y Cerrar
var _reading_title: Label
var _reading_body: Label
var _stamina_bar: ProgressBar ## resistencia para correr (GDD 6.1): barra pequeña bajo el estado
var _log_panel: PanelContainer ## registro de misiones del teléfono (GDD 11): se abre al subir el teléfono con Tab
var _log_label: Label
const MISSION_LOG := preload("res://scripts/hud/mission_log.gd") ## texto del registro de misiones (GDD 11, 6.12)

const VIGNETTE_S := 0.5


func _ready() -> void:
	_vignette = TextureRect.new()
	_vignette.name = "Vineta"
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.texture = _vignette_texture()
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.visible = false
	add_child(_vignette)
	sfx_success = Sfx.make_player(self, "SfxAcierto", Sfx.SUCCESS, false) as AudioStreamPlayer
	sfx_error = Sfx.make_player(self, "SfxError", Sfx.FAILURE, false) as AudioStreamPlayer
	var top := VBoxContainer.new()
	top.position = Vector2(16, 16)
	add_child(top)
	_battery = _label(top, 22)
	_clock = _label(top, 18)
	_status = _label(top, 14)
	_stamina_bar = ProgressBar.new()
	_stamina_bar.min_value = 0.0
	_stamina_bar.max_value = 1.0
	_stamina_bar.step = 0.0
	_stamina_bar.value = 1.0
	_stamina_bar.show_percentage = false
	_stamina_bar.custom_minimum_size = Vector2(160, 10)
	_stamina_bar.modulate = Color(0.7, 1.0, 0.8)
	_stamina_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_stamina_bar)
	_keys_label = _label(top, 14)
	_objective = _label(top, 16)
	_objective.modulate = Color(1.0, 0.9, 0.6)
	_mission_line = _label(top, 16)
	_mission_line.modulate = Color(0.7, 1.0, 0.8)

	var cross := Label.new()
	cross.text = "+"
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.add_theme_font_size_override("font_size", 22)
	add_child(cross)

	_hint = Label.new()
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.position.y -= 120
	_hint.add_theme_font_size_override("font_size", 18)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_hint)

	_message = Label.new()
	_message.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_message.position.y += 60
	_message.add_theme_font_size_override("font_size", 20)
	_message.visible = false
	add_child(_message)

	_build_code_panel()
	_build_mission_panel()
	_build_reading_panel()
	_build_progress_bar()
	_build_log_panel()
	_subtitle = Label.new()
	_subtitle.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_subtitle.position.y -= 70
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.add_theme_font_size_override("font_size", 18)
	_subtitle.modulate = Color(0.85, 0.9, 1.0)
	_subtitle.visible = false
	add_child(_subtitle)


func bind(p_student: Student) -> void:
	student = p_student
	student.contact_received.connect(func() -> void: flash_vignette())
	student.phone.battery_changed.connect(_on_battery)
	Game.clock_changed.connect(_on_clock)
	Game.step_completed.connect(_on_step)
	Game.key_taken.connect(_on_key_taken)
	if not Game.refused.is_connected(show_message):
		Game.refused.connect(show_message) ## negativas de puertas y pasos (GDD 6.2, 6.11)
	_on_battery(student.phone.value)
	_on_clock(Game.game_minutes)
	_refresh_keys()
	_refresh_objective()


func _process(delta: float) -> void:
	if _subtitle_left > 0.0:
		_subtitle_left -= delta
		if _subtitle_left <= 0.0:
			_subtitle.visible = false
	if _vignette_left > 0.0:
		_vignette_left -= delta
		if _vignette_left > 0.0:
			_vignette.modulate.a = _vignette_left / VIGNETTE_S
		else:
			_vignette.visible = false
	if student == null:
		return
	var p := student.phone
	var parts: Array[String] = []
	parts.append(tools_line(Game.tools, Game.tools_collected, Game.TOOLS_REQUIRED))
	if p.flashlight_on:
		parts.append("Linterna")
	var music := music_text(p.music_on, p.music_cooldown())
	if music != "":
		parts.append(music)
	if p.hiding:
		parts.append("Escondido")
	if student.in_safe_zone:
		parts.append("ZONA SEGURA (cargando)")
	if not p.is_alive():
		parts.append("TELÉFONO APAGADO")
	_status.text = "  ·  ".join(parts)
	_stamina_bar.value = student.stamina_ratio()
	var raised: bool = student.phone_view != null and student.phone_view.is_raised() and p.is_alive()
	_log_panel.visible = raised
	if raised:
		_log_label.text = MISSION_LOG.text()
	var f := student.focused
	_hint.text = ("" if f.prompt.begins_with("[E]") else "[E] ") + f.prompt if f != null and not f.done else ""


## Línea de herramientas (GDD 6.8): nombres conseguidos, en orden, y el contador. Sin herramientas: "ninguna".
static func tools_line(names: Array, count: int, required: int) -> String:
	var listed := "ninguna" if names.is_empty() else ", ".join(PackedStringArray(names))
	return "Herramientas: %s (%d/%d)" % [listed, count, required]


## Texto de la línea de estado del HUD (batería de herramientas, linterna, música...).
func status_text() -> String:
	return _status.text


## Botones de las jugadas del panel abierto (misión de elección múltiple), en orden.
func option_buttons() -> Array:
	var out: Array = []
	for child in _mission_options.get_children():
		if child is Button:
			out.append(child)
	return out


## Música en el HUD: activa, o su enfriamiento en segundos (GDD 6.4). Vacío si está apagada y lista.
static func music_text(music_on: bool, cooldown_s: float) -> String:
	if music_on:
		return "Música activa"
	if cooldown_s > 0.0:
		return "Música en enfriamiento (%d s)" % ceili(cooldown_s)
	return ""


func _on_battery(value: float) -> void:
	_battery.text = "Batería: %d %%" % roundi(value)
	_battery.modulate = Color(1, 0.4, 0.4) if value <= 20.0 else Color.WHITE


func _on_clock(_minutes: float) -> void:
	_clock.text = Game.clock_text()
	_refresh_objective() # la puerta de servicio cambia con el reloj (GDD 6.11): el objetivo dice a qué hora abre o cierra


func _on_step(step_id: String) -> void:
	# S4.7 (código por deducción): ningún aviso muestra el código; sus dígitos están en el mundo (code_clue.gd).
	if step_id == "p4_secretaria_herramienta":
		show_message("Paso completado. Consigues la llave del decano.")
	elif step_id == "p3_pizarra_codigo":
		show_message("Se abre la llave de la puerta principal. Tab abre el registro del teléfono.", 6.0)
	else:
		show_message("Paso completado")
	_refresh_objective()


## Llave nueva (GDD 6.2): aviso breve y línea de llaves al día. El aviso del paso, si lo hay, va después y lo reemplaza.
func _on_key_taken(key_id: String) -> void:
	show_message("Conseguiste la %s" % String(Game.KEY_NAMES.get(key_id, key_id)))
	_refresh_keys()
	_refresh_objective()


func _refresh_keys() -> void:
	var names: Array[String] = []
	for key_id in Game.keys:
		names.append(String(Game.KEY_NAMES.get(key_id, key_id)))
	_keys_label.text = "Llaves: " + ("ninguna" if names.is_empty() else ", ".join(PackedStringArray(names)))


## Texto de la línea de llaves del HUD.
func keys_text() -> String:
	return _keys_label.text


func _refresh_objective() -> void:
	var next := Game.next_step_id()
	var text: String = STEP_HINTS.get(next, "—")
	# Sin la llave final, la salida pide la llave. La pista no va aquí: está en el registro del teléfono (GDD 6.12).
	if next == Game.EXIT_STEP:
		text = _exit_objective()
	_objective.text = "Objetivo: " + text


## Objetivo de la salida sin la llave final (GDD 6.8, 6.11): la llave sirve para las dos salidas; la de servicio, además, tiene su tramo.
func _exit_objective() -> String:
	if not Game.has_key(Game.FINAL_KEY):
		return "Busca la llave de la puerta principal; la de servicio también la pide y %s" % Game.service_door_status()
	return "Sal por la puerta principal del hall o por la de servicio (%s)" % Game.service_door_status()


## Registro de misiones del teléfono: texto visible, o "" si está cerrado.
func mission_log_text() -> String:
	return _log_label.text if _log_panel.visible else ""


func mission_log_visible() -> bool:
	return _log_panel.visible


## Fracción de resistencia que muestra la barra (0 a 1).
func stamina_bar_ratio() -> float:
	return _stamina_bar.value


## Texto del objetivo visible (con su prefijo "Objetivo: ").
func objective_text() -> String:
	return _objective.text


## Panel de lectura de una nota (GDD 7): el estudiante queda sin control hasta cerrarlo (Cerrar, Esc o E).
func show_reading(title: String, body: String) -> void:
	_reading_title.text = title
	_reading_body.text = body
	_reading_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if student != null:
		student.input_locked = true


func close_reading() -> void:
	if not _reading_panel.visible:
		return
	_reading_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if student != null:
		student.input_locked = false


func is_reading() -> bool:
	return _reading_panel.visible


## Texto de la nota abierta, o "" si no hay ninguna abierta.
func reading_text() -> String:
	return _reading_body.text if _reading_panel.visible else ""


## E o Espacio también cierran la nota (el estudiante no procesa la entrada mientras está bloqueado).
func _unhandled_input(event: InputEvent) -> void:
	if _reading_panel.visible and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		close_reading()
		get_viewport().set_input_as_handled()


## Línea de misión: instrucciones y progreso de la misión actual (vacía = oculta).
func set_mission_line(text: String) -> void:
	_mission_line.text = text


## Panel de elección múltiple (puzzle de código).
func ask_choice(title: String, body: String, options: Array[String]) -> void:
	_open_mission_panel(title, body)
	_mission_input.visible = false
	_mission_send.visible = false
	for child in _mission_options.get_children():
		child.queue_free()
	for i in options.size():
		var btn := Button.new()
		btn.text = "%d. %s" % [i + 1, options[i]]
		btn.add_theme_font_size_override("font_size", 16)
		var index := i
		btn.pressed.connect(func(): option_chosen.emit(index))
		_mission_options.add_child(btn)


## Panel de respuesta escrita (pizarra).
func ask_text(title: String, body: String, placeholder: String) -> void:
	_open_mission_panel(title, body)
	_mission_options.visible = false
	_mission_input.visible = true
	_mission_input.placeholder_text = placeholder
	_mission_input.text = ""
	_mission_send.visible = true
	_mission_input.grab_focus()


func set_panel_error(text: String) -> void:
	_mission_error.text = text


## Cierra el panel de misión por la lógica de la misión (respuesta correcta).
func close_mission_panel() -> void:
	_mission_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if student != null:
		student.input_locked = false


func _open_mission_panel(title: String, body: String) -> void:
	_mission_title.text = title
	_mission_body.text = body
	_mission_error.text = ""
	_mission_options.visible = true
	_mission_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if student != null:
		student.input_locked = true


## Subtítulo (D3): texto de la voz del fantasma durante `seconds`. Lo llama main.gd cuando suena el susurro.
func show_subtitle(text: String, seconds: float = 3.0) -> void:
	_subtitle.text = text
	_subtitle.visible = true
	_subtitle_left = seconds


## Texto del subtítulo visible, o "" si no hay ninguno.
func subtitle_text() -> String:
	return _subtitle.text if _subtitle.visible else ""


## true si hay un panel de pizarra o de misión abierto (Esc lo cierra antes que abrir la pausa, D1).
func is_panel_open() -> bool:
	return _code_panel.visible or _mission_panel.visible or _reading_panel.visible


## Cierra el panel abierto (código o misión). Devuelve true si había alguno abierto.
func close_open_panel() -> bool:
	if _code_panel.visible:
		_close_code()
		return true
	if _mission_panel.visible:
		_cancel_mission_panel()
		return true
	if _reading_panel.visible:
		close_reading()
		return true
	return false


## Viñeta roja de 0.5 s que se desvanece (C2): el fantasma tocó al estudiante.
func flash_vignette(duration: float = VIGNETTE_S) -> void:
	_vignette_left = duration
	_vignette.modulate.a = 1.0
	_vignette.visible = true


## true mientras la viñeta está encendida (C2).
func is_vignette_on() -> bool:
	return _vignette_left > 0.0


## Gradiente radial: transparente en el centro, rojo en los bordes (C2).
static func _vignette_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.8, 0.0, 0.0, 0.0))
	gradient.set_color(1, Color(0.8, 0.0, 0.0, 0.85))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	return tex


## Barra de progreso (C4): la búsqueda de 1.5 s y la ventana de 45 s. caption es un texto corto.
func show_progress(caption: String, ratio: float) -> void:
	_progress_label.text = caption
	_progress_bar.value = clampf(ratio, 0.0, 1.0)
	_progress_box.visible = true


func hide_progress() -> void:
	_progress_box.visible = false


func is_progress_visible() -> bool:
	return _progress_box.visible


func progress_value() -> float:
	return _progress_bar.value


## Panel del registro de misiones (GDD 11), arriba a la derecha. Lo abre el teléfono subido (Tab).
func _build_log_panel() -> void:
	_log_panel = PanelContainer.new()
	_log_panel.name = "RegistroMisiones"
	_log_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_log_panel.position = Vector2(-380, 16)
	_log_panel.custom_minimum_size = Vector2(360, 0)
	_log_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_log_panel.visible = false
	add_child(_log_panel)
	_log_label = Label.new()
	_log_label.add_theme_font_size_override("font_size", 14)
	_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_log_panel.add_child(_log_label)


func _build_progress_bar() -> void:
	_progress_box = VBoxContainer.new()
	_progress_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_progress_box.position.y -= 170
	_progress_box.custom_minimum_size = Vector2(320, 0)
	_progress_box.visible = false
	add_child(_progress_box)
	_progress_label = Label.new()
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_box.add_child(_progress_label)
	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 1.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(320, 18)
	_progress_box.add_child(_progress_bar)


## Sonido de acierto (C1): misión resuelta.
func play_success() -> void:
	Sfx.play(sfx_success)


## Sonido de error (C1): respuesta o intento fallido.
func play_error() -> void:
	Sfx.play(sfx_error)


## Texto del aviso visible del HUD, o "" si no hay ninguno.
func message_text() -> String:
	return _message.text if _message.visible else ""


func show_message(text: String, seconds := 3.0) -> void:
	_message.text = text
	_message.visible = true
	await get_tree().create_timer(seconds).timeout
	if _message.text == text:
		_message.visible = false


## Pizarra: pide el código de 4 dígitos (GDD 8.2, paso 7).
func ask_code() -> void:
	_code_error.text = ""
	_code_input.text = ""
	_code_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	student.input_locked = true
	_code_input.grab_focus()


func code_result(ok: bool) -> void:
	if ok:
		_close_code()
	else:
		_code_error.text = "Ese no es el dato. Revisa la pantalla del data center."


func _close_code() -> void:
	_code_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	student.input_locked = false


func _build_code_panel() -> void:
	_code_panel = PanelContainer.new()
	_code_panel.set_anchors_preset(Control.PRESET_CENTER)
	_code_panel.custom_minimum_size = Vector2(360, 0)
	_code_panel.visible = false
	add_child(_code_panel)
	var box := VBoxContainer.new()
	_code_panel.add_child(box)
	var title := Label.new()
	title.text = "\"Falta un dato. Vuelvo en 5 minutos.\"\nEscribe el código:"
	box.add_child(title)
	_code_input = LineEdit.new()
	_code_input.max_length = 4
	_code_input.placeholder_text = "0000"
	_code_input.text_submitted.connect(func(t: String): code_submitted.emit(t))
	box.add_child(_code_input)
	_code_error = Label.new()
	_code_error.modulate = Color(1, 0.5, 0.5)
	box.add_child(_code_error)
	var row := HBoxContainer.new()
	box.add_child(row)
	var ok := Button.new()
	ok.text = "Escribir"
	ok.pressed.connect(func(): code_submitted.emit(_code_input.text))
	row.add_child(ok)
	var cancel := Button.new()
	cancel.text = "Cancelar"
	cancel.pressed.connect(_close_code)
	row.add_child(cancel)


func _build_mission_panel() -> void:
	_mission_panel = PanelContainer.new()
	_mission_panel.set_anchors_preset(Control.PRESET_CENTER)
	_mission_panel.custom_minimum_size = Vector2(480, 0)
	_mission_panel.visible = false
	add_child(_mission_panel)
	var box := VBoxContainer.new()
	_mission_panel.add_child(box)
	_mission_title = Label.new()
	_mission_title.add_theme_font_size_override("font_size", 18)
	box.add_child(_mission_title)
	_mission_body = Label.new()
	_mission_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_mission_body)
	_mission_options = VBoxContainer.new()
	box.add_child(_mission_options)
	_mission_input = LineEdit.new()
	_mission_input.max_length = 8
	_mission_input.text_submitted.connect(func(t: String): text_answered.emit(t))
	box.add_child(_mission_input)
	_mission_error = Label.new()
	_mission_error.modulate = Color(1, 0.5, 0.5)
	box.add_child(_mission_error)
	var row := HBoxContainer.new()
	box.add_child(row)
	_mission_send = Button.new()
	_mission_send.text = "Enviar"
	_mission_send.pressed.connect(func(): text_answered.emit(_mission_input.text))
	row.add_child(_mission_send)
	var cancel := Button.new()
	cancel.text = "Cancelar"
	cancel.pressed.connect(_cancel_mission_panel)
	row.add_child(cancel)


func _cancel_mission_panel() -> void:
	close_mission_panel()
	panel_closed.emit()


func _build_reading_panel() -> void:
	_reading_panel = PanelContainer.new()
	_reading_panel.name = "PanelLectura"
	_reading_panel.set_anchors_preset(Control.PRESET_CENTER)
	_reading_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_reading_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_reading_panel.custom_minimum_size = Vector2(540, 0)
	_reading_panel.visible = false
	add_child(_reading_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	_reading_panel.add_child(box)
	_reading_title = Label.new()
	_reading_title.add_theme_font_size_override("font_size", 18)
	_reading_title.modulate = Color(1.0, 0.9, 0.6)
	box.add_child(_reading_title)
	_reading_body = Label.new()
	_reading_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reading_body.custom_minimum_size = Vector2(500, 0)
	box.add_child(_reading_body)
	var close := Button.new()
	close.text = "Cerrar"
	close.pressed.connect(close_reading)
	box.add_child(close)


func _label(parent: Node, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	parent.add_child(l)
	return l
