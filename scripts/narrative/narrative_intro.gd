extends CanvasLayer
## Introducción narrativa (GDD 7): pantallas de texto que aparecen al pulsar Jugar, con el tema del proyecto.
## Espacio, E o clic pasan a la pantalla siguiente; Esc salta toda la introducción. Mientras dura, el estudiante
## no tiene control (main.gd lo bloquea) y Esc no abre la pausa. Se crea por código.

signal finished

const THEME := preload("res://assets_externos/ui/tema.tres")
const HINT := "Espacio / E / clic: siguiente  ·  Esc: saltar la introducción"

var _lines: Array[String] = []
var _index := 0
var _playing := false
var _text: Label
var _counter: Label


## Muestra las pantallas dadas, en orden. Sin líneas, la introducción termina al instante.
func start(lines: Array) -> void:
	_lines.clear()
	for line in lines:
		_lines.append(str(line))
	layer = 30
	_build()
	_index = 0
	_playing = not _lines.is_empty()
	visible = _playing
	if _playing:
		_show_current()
	else:
		finished.emit()


func is_playing() -> bool:
	return _playing


## Texto de la pantalla actual, o "" si la introducción ya terminó.
func current_text() -> String:
	return _lines[_index] if _playing else ""


func _input(event: InputEvent) -> void:
	if not _playing:
		return
	if event.is_action_pressed("ui_cancel"):
		_finish()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or _is_space_or_click(event):
		_advance()
	else:
		return
	get_viewport().set_input_as_handled()


func _advance() -> void:
	_index += 1
	if _index >= _lines.size():
		_finish()
	else:
		_show_current()


func _finish() -> void:
	_playing = false
	visible = false
	finished.emit()


func _show_current() -> void:
	_text.text = _lines[_index]
	_counter.text = "%d / %d" % [_index + 1, _lines.size()]


static func _is_space_or_click(event: InputEvent) -> bool:
	if event is InputEventKey:
		var key := event as InputEventKey
		return key.pressed and not key.echo and key.keycode == KEY_SPACE
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		return button.pressed and button.button_index == MOUSE_BUTTON_LEFT
	return false


func _build() -> void:
	if _text != null:
		return
	var root := Control.new()
	root.name = "Raiz"
	root.theme = THEME
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.96)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 220)
	margin.add_theme_constant_override("margin_right", 220)
	margin.add_theme_constant_override("margin_top", 140)
	margin.add_theme_constant_override("margin_bottom", 100)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 24)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)

	_text = Label.new()
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size", 28)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_text)

	_counter = Label.new()
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_counter.modulate = Color(0.7, 0.7, 0.75)
	_counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_counter)

	var hint := Label.new()
	hint.text = HINT
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.modulate = Color(0.7, 0.7, 0.75)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(hint)
