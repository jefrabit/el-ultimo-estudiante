class_name LoadingScreen
extends CanvasLayer
## Pantalla de carga al abrir el juego: el frontis del pabellón de la EPIS (UNA Puno) de noche,
## con datos del edificio y del juego mientras avanza la barra. Al terminar se desvanece y deja ver el menú.

signal finished

const BACKGROUND := "res://assets_externos/ui/fondos/frontis_noche.png"
const DURATION_S := 4.5
const STAGES := [
	"Leyendo los planos del pabellón (recintos.json)...",
	"Levantando muros y losas: semisótano y 4 niveles...",
	"Amueblando 86 ambientes...",
	"Encendiendo las luces de emergencia...",
	"Cerrando la puerta principal. Son las 10:00 p. m.",
]
const FACTS := [
	"Pabellón de la Escuela Profesional de Ingeniería de Sistemas, Universidad Nacional del Altiplano, Puno.",
	"El edificio tiene un semisótano y 4 niveles; fue inaugurado en 2021.",
	"Cada sala del juego sale de los planos reales del pabellón.",
	"La batería del teléfono es tu vida: la música aleja al fantasma, pero la gasta.",
	"En las zonas seguras el fantasma no entra y el teléfono se carga.",
	"Si a las 3:00 a. m. seguís adentro, la noche te gana.",
]

var _bar: ProgressBar
var _stage: Label
var _fact: Label
var _root: Control
var _t := 0.0
var _fact_i := 0


func _ready() -> void:
	layer = 30
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var bg := TextureRect.new()
	bg.texture = load(BACKGROUND)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	box.offset_top = -230
	box.offset_left = 80
	box.offset_right = -80
	box.offset_bottom = -50
	box.add_theme_constant_override("separation", 10)
	_root.add_child(box)
	var title := Label.new()
	title.text = "EL ÚLTIMO ESTUDIANTE"
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(0.93, 0.86, 0.62))
	box.add_child(title)
	var place := Label.new()
	place.text = "EPIS · UNA Puno · Pabellón nuevo"
	place.add_theme_color_override("font_color", Color(0.75, 0.75, 0.82))
	box.add_child(place)
	_fact = Label.new()
	_fact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fact.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	box.add_child(_fact)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0, 14)
	_bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.75, 0.15, 0.12)
	_bar.add_theme_stylebox_override("fill", fill)
	box.add_child(_bar)
	_stage = Label.new()
	_stage.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
	box.add_child(_stage)
	_show_fact()


func _process(delta: float) -> void:
	_t += delta
	var p := clampf(_t / DURATION_S, 0.0, 1.0)
	_bar.value = p * 100.0
	_stage.text = STAGES[mini(int(p * STAGES.size()), STAGES.size() - 1)]
	if int(_t / 2.2) != _fact_i:
		_fact_i = int(_t / 2.2)
		_show_fact()
	if p >= 1.0:
		set_process(false)
		var tw := create_tween()
		tw.tween_property(_root, "modulate:a", 0.0, 0.8)
		tw.tween_callback(func():
			finished.emit()
			queue_free())


func _show_fact() -> void:
	_fact.text = FACTS[_fact_i % FACTS.size()]
