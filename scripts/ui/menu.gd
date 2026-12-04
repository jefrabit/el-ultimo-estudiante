class_name Menu
extends CanvasLayer
## Menú principal y pantalla de fin de partida (GDD 11). Se crea por código.

const NARRATIVA := preload("res://scripts/narrative/narrative_data.gd") ## textos de los finales (GDD 7)

signal start_requested
signal retry_requested
signal menu_requested

var _panel: PanelContainer
var _box: VBoxContainer
var _difficulty_button: Button


func _ready() -> void:
	layer = 10
	var backdrop := ColorRect.new()
	backdrop.color = Color(0, 0, 0, 0.85)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_panel.custom_minimum_size = Vector2(420, 0)
	add_child(_panel)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 14)
	_panel.add_child(_box)


func show_main_menu() -> void:
	_clear()
	_add_title("El Último Estudiante")
	_add_text("La noche empieza a las 10:00 p. m. Sales antes de las 3:00 a. m.")
	_add_button("Jugar", func(): start_requested.emit())
	_difficulty_button = _add_button("", _cycle_difficulty)
	_refresh_difficulty()
	_add_button("Opciones", func(): show_options(Callable(self, "show_main_menu")))
	_add_button("Salir", func(): get_tree().quit())
	_add_text("Controles: WASD mover · Shift correr · E interactuar · Q música · F linterna · C esconderse")


## Final de la partida (GDD 7, 11): la victoria sale por la puerta principal; la derrota, a las 3:00 a. m.
func show_end(victory: bool) -> void:
	_clear()
	_add_title(NARRATIVA.ENDING_VICTORY_TITLE if victory else NARRATIVA.ENDING_DEFEAT_TITLE)
	_add_text(NARRATIVA.ENDING_VICTORY if victory else NARRATIVA.ENDING_DEFEAT)
	_add_button("Reintentar", func(): retry_requested.emit())
	_add_button("Menú principal", func(): menu_requested.emit())


## Opciones (D3, GDD 11): sensibilidad, volumen general, reducir parpadeos y subtítulos. Cada cambio se guarda
## en user://opciones.cfg (OptionsStore). `back` vuelve a la pantalla anterior (menú principal o pausa).
func show_options(back: Callable) -> void:
	_clear()
	_add_title("Opciones")
	var sens_label := _add_text("")
	_set_sensitivity_text(sens_label)
	var sens := _add_slider(OptionsStore.SENSITIVITY_MIN, OptionsStore.SENSITIVITY_MAX, 0.0001, Game.mouse_sensitivity)
	sens.value_changed.connect(func(v: float) -> void:
		Game.mouse_sensitivity = OptionsStore.clamp_sensitivity(v)
		_set_sensitivity_text(sens_label)
		OptionsStore.save_file())
	var vol_label := _add_text("")
	_set_volume_text(vol_label)
	var vol := _add_slider(0.0, 1.0, 0.05, Game.master_volume)
	vol.value_changed.connect(func(v: float) -> void:
		Game.master_volume = v
		_set_volume_text(vol_label)
		OptionsStore.apply()
		OptionsStore.save_file())
	_add_check("Reducir parpadeos", Game.reduce_flicker, func(on: bool) -> void:
		Game.reduce_flicker = on
		OptionsStore.save_file())
	_add_check("Subtítulos de la voz del fantasma", Game.subtitles, func(on: bool) -> void:
		Game.subtitles = on
		OptionsStore.save_file())
	_add_button("Volver", func(): back.call())


func _set_sensitivity_text(label: Label) -> void:
	label.text = "Sensibilidad del ratón: %.4f" % Game.mouse_sensitivity


func _set_volume_text(label: Label) -> void:
	label.text = "Volumen general: %d %%" % roundi(Game.master_volume * 100.0)


func _add_slider(min_v: float, max_v: float, step: float, value: float) -> HSlider:
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.value = value
	slider.custom_minimum_size = Vector2(400, 24)
	_box.add_child(slider)
	return slider


func _add_check(text: String, on: bool, on_toggle: Callable) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	check.button_pressed = on
	check.toggled.connect(on_toggle)
	_box.add_child(check)
	return check


func _cycle_difficulty() -> void:
	var next: int = (Game.difficulty + 1) % 3
	Game.difficulty = next as Game.Difficulty
	_refresh_difficulty()


func _refresh_difficulty() -> void:
	var names := ["Novato", "Normal", "Pesadilla"]
	_difficulty_button.text = "Dificultad: " + names[Game.difficulty]


func _clear() -> void:
	for child in _box.get_children():
		child.queue_free()


func _add_title(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 30)
	_box.add_child(l)


func _add_text(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(400, 0)
	_box.add_child(l)
	return l


func _add_button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 42)
	b.pressed.connect(on_press)
	_box.add_child(b)
	return b
