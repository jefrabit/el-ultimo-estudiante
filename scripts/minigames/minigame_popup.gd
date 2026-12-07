class_name MinigamePopup
extends CanvasLayer
## Minijuego en ventana emergente que hay que resolver para completar el paso de una misión.
## Cada minijuego es independiente: no usa el mapa ni pistas de otros minijuegos.
## El juego NO se pausa: el reloj sigue y el fantasma se mueve. Esc cierra sin completar.

const GHOST_NEAR_M := 8.0 ## a esta distancia el borde de la ventana late en rojo
const SUCCESS_DELAY_S := 0.7

const TITLES := {
	"binario": "Código binario",
	"depurar": "Depurar el programa",
	"terminal": "Acceso a la terminal",
	"cables": "Conectar cables de red",
}
const HELP := {
	"binario": "Encendé los bits hasta que el valor sea igual al número objetivo.",
	"depurar": "Ordená las líneas con ▲ ▼ para que el algoritmo imprima el mayor de la lista. Después, Ejecutar.",
	"terminal": "Elegí la contraseña. Cada intento dice cuántas letras coinciden en la misma posición. 4 intentos.",
	"cables": "Tocá un puerto de la izquierda y después el de la derecha con la misma VLAN.",
}
const PARSONS_LINES := [
	"max ← lista[0]",
	"para i desde 1 hasta n - 1:",
	"    si lista[i] > max:",
	"        max ← lista[i]",
	"imprimir max",
]
const WORDS := ["SERVER", "SCRIPT", "BINARY", "KERNEL", "SOCKET", "BUFFER", "CURSOR", "PACKET", "DOMAIN", "ROUTER", "BACKUP", "SYNTAX"]
const CABLES := [["VLAN 10", Color(0.9, 0.3, 0.3)], ["VLAN 20", Color(0.3, 0.8, 0.4)], ["VLAN 30", Color(0.35, 0.55, 1.0)], ["VLAN 40", Color(0.95, 0.85, 0.3)]]

var kind := ""
var _student: Node
var _on_done: Callable
var _rng := RandomNumberGenerator.new()
var _panel: PanelContainer
var _style: StyleBoxFlat
var _body: VBoxContainer
var _status: Label
var _done := false
var _locked_until := 0.0
# estado por minijuego
var _target := 0
var _bits: Array[Button] = []
var _value_label: Label
var _order: Array = []
var _line_box: VBoxContainer
var _password := ""
var _attempts := 4
var _log: Label
var _word_buttons: Array[Button] = []
var _left_sel := -1
var _connected := {}
var _left_buttons: Array[Button] = []
var _right_buttons: Array[Button] = []
var _right_order: Array = []


## Abre el minijuego `p_kind` sobre la pantalla. `on_done` se llama solo si se completa.
static func open(student: Node, p_kind: String, on_done: Callable) -> MinigamePopup:
	var popup := MinigamePopup.new()
	popup.kind = p_kind
	popup._student = student
	popup._on_done = on_done
	student.get_tree().root.add_child(popup)
	return popup


func _ready() -> void:
	layer = 60
	_rng.randomize()
	if _student != null:
		_student.set("input_locked", true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_frame()
	match kind:
		"binario": _build_binario()
		"depurar": _build_depurar()
		"terminal": _build_terminal()
		"cables": _build_cables()


func _build_frame() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(620, 420)
	_style = StyleBoxFlat.new()
	_style.bg_color = Color(0.05, 0.07, 0.06, 0.97)
	_style.set_border_width_all(3)
	_style.border_color = Color(0.2, 0.6, 0.35)
	_style.set_content_margin_all(18)
	_panel.add_theme_stylebox_override("panel", _style)
	center.add_child(_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	_panel.add_child(root)
	var title := Label.new()
	title.text = TITLES.get(kind, kind)
	title.add_theme_font_size_override("font_size", 26)
	root.add_child(title)
	var help := Label.new()
	help.text = HELP.get(kind, "")
	help.autowrap_mode = TextServer.AUTOWRAP_WORD
	help.custom_minimum_size.x = 580
	root.add_child(help)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 6)
	root.add_child(_body)
	_status = Label.new()
	_status.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
	root.add_child(_status)
	var close := Button.new()
	close.text = "Cerrar (Esc)"
	close.pressed.connect(_close)
	root.add_child(close)


func _process(_delta: float) -> void:
	if _student != null and bool(_student.get("dying")):
		_close()
		return
	# el borde late en rojo cuando el fantasma está cerca: el peligro sigue mientras resolvés
	var ghost := get_tree().root.find_child("Ghost", true, false) as Node3D
	var near := false
	if ghost != null and ghost.visible and _student is Node3D:
		near = ghost.global_position.distance_to((_student as Node3D).global_position) < GHOST_NEAR_M
	if near:
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 90.0)
		_style.border_color = Color(0.9, 0.1, 0.1).lerp(Color(0.3, 0.0, 0.0), pulse)
	elif not _done:
		_style.border_color = Color(0.2, 0.6, 0.35)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and (event as InputEventKey).keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	if _student != null and is_instance_valid(_student):
		_student.set("input_locked", false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	queue_free()


func _win() -> void:
	if _done:
		return
	_done = true
	_status.text = "✔ Completado"
	_style.border_color = Color(0.3, 1.0, 0.5)
	await get_tree().create_timer(SUCCESS_DELAY_S).timeout
	var cb := _on_done
	_close()
	if cb.is_valid():
		cb.call()


func _penalty(text: String, seconds: float) -> void:
	_status.text = text
	_locked_until = Time.get_ticks_msec() / 1000.0 + seconds


func _is_locked() -> bool:
	return Time.get_ticks_msec() / 1000.0 < _locked_until or _done


# --- Binario -------------------------------------------------------------------------------
func _build_binario() -> void:
	_target = _rng.randi_range(17, 254)
	var goal := Label.new()
	goal.text = "Objetivo: %d" % _target
	goal.add_theme_font_size_override("font_size", 30)
	_body.add_child(goal)
	var row := HBoxContainer.new()
	_body.add_child(row)
	for i in 8:
		var weight := 1 << (7 - i)
		var b := Button.new()
		b.toggle_mode = true
		b.text = "0\n%d" % weight
		b.custom_minimum_size = Vector2(64, 70)
		b.toggled.connect(func(on: bool): b.text = ("1" if on else "0") + "\n%d" % weight; _binario_check())
		row.add_child(b)
		_bits.append(b)
	_value_label = Label.new()
	_value_label.text = "Valor: 0"
	_value_label.add_theme_font_size_override("font_size", 22)
	_body.add_child(_value_label)


func _binario_check() -> void:
	var v := 0
	for i in 8:
		if _bits[i].button_pressed:
			v += 1 << (7 - i)
	_value_label.text = "Valor: %d" % v
	if v == _target:
		_win()


# --- Depurar (ordenar líneas) ----------------------------------------------------------------
func _build_depurar() -> void:
	_order = range(PARSONS_LINES.size())
	while _order == range(PARSONS_LINES.size()):
		_order.shuffle()
	_line_box = VBoxContainer.new()
	_body.add_child(_line_box)
	_render_lines()
	var run := Button.new()
	run.text = "▶ Ejecutar"
	run.pressed.connect(_depurar_run)
	_body.add_child(run)


func _render_lines() -> void:
	for c in _line_box.get_children():
		c.queue_free()
	for pos in _order.size():
		var row := HBoxContainer.new()
		var up := Button.new()
		up.text = "▲"
		up.pressed.connect(_move_line.bind(pos, -1))
		var down := Button.new()
		down.text = "▼"
		down.pressed.connect(_move_line.bind(pos, 1))
		var line := Label.new()
		line.text = "%d  %s" % [pos + 1, PARSONS_LINES[_order[pos]]]
		row.add_child(up)
		row.add_child(down)
		row.add_child(line)
		_line_box.add_child(row)


func _move_line(pos: int, dir: int) -> void:
	if _is_locked():
		return
	var other := pos + dir
	if other < 0 or other >= _order.size():
		return
	var tmp = _order[pos]
	_order[pos] = _order[other]
	_order[other] = tmp
	_render_lines()


func _depurar_run() -> void:
	if _is_locked():
		return
	for pos in _order.size():
		if _order[pos] != pos:
			_penalty("✖ Error de ejecución en la línea %d. Compilando de nuevo... (3 s)" % (pos + 1), 3.0)
			return
	_status.text = "Salida: 42"
	_win()


# --- Terminal (contraseña por coincidencias) -------------------------------------------------
func _build_terminal() -> void:
	var words := WORDS.duplicate()
	words.shuffle()
	words = words.slice(0, 8)
	_password = words[_rng.randi_range(0, words.size() - 1)]
	_attempts = 4
	var grid := GridContainer.new()
	grid.columns = 4
	_body.add_child(grid)
	for w in words:
		var b := Button.new()
		b.text = w
		b.custom_minimum_size = Vector2(130, 40)
		b.pressed.connect(_terminal_try.bind(w, b))
		grid.add_child(b)
		_word_buttons.append(b)
	_log = Label.new()
	_log.text = "Intentos: ■ ■ ■ ■"
	_body.add_child(_log)


func _terminal_try(word: String, button: Button) -> void:
	if _is_locked():
		return
	if word == _password:
		_status.text = "> Acceso concedido"
		_win()
		return
	var same := 0
	for i in word.length():
		if word[i] == _password[i]:
			same += 1
	button.disabled = true
	_attempts -= 1
	_log.text = "Intentos: %s   |   %s → %d/%d coincidencias" % [" ".join(PackedStringArray(range(_attempts).map(func(_i): return "■"))), word, same, word.length()]
	if _attempts <= 0:
		_penalty("✖ Terminal bloqueada 5 s. Contraseña cambiada.", 5.0)
		await get_tree().create_timer(5.0).timeout
		if not is_instance_valid(self) or _done:
			return
		for c in _body.get_children():
			c.queue_free()
		_word_buttons.clear()
		_status.text = ""
		_build_terminal()


# --- Cables ------------------------------------------------------------------------------
func _build_cables() -> void:
	_right_order = range(CABLES.size())
	while _right_order == range(CABLES.size()):
		_right_order.shuffle()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 160)
	_body.add_child(row)
	var left := VBoxContainer.new()
	var right := VBoxContainer.new()
	row.add_child(left)
	row.add_child(right)
	for i in CABLES.size():
		var lb := _port_button(CABLES[i][0], CABLES[i][1])
		lb.pressed.connect(_cable_left.bind(i))
		left.add_child(lb)
		_left_buttons.append(lb)
		var j: int = _right_order[i]
		var rb := _port_button(CABLES[j][0], CABLES[j][1])
		rb.pressed.connect(_cable_right.bind(j, rb))
		right.add_child(rb)
		_right_buttons.append(rb)


func _port_button(text: String, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(150, 48)
	b.add_theme_color_override("font_color", color)
	return b


func _cable_left(i: int) -> void:
	if _is_locked() or _connected.has(i):
		return
	_left_sel = i
	_status.text = "Puerto %s seleccionado" % CABLES[i][0]


func _cable_right(j: int, button: Button) -> void:
	if _is_locked() or _left_sel < 0:
		return
	if j == _left_sel:
		_connected[j] = true
		_left_buttons[j].disabled = true
		button.disabled = true
		_status.text = "%s conectado (%d/%d)" % [CABLES[j][0], _connected.size(), CABLES.size()]
		_left_sel = -1
		if _connected.size() == CABLES.size():
			_win()
	else:
		_left_sel = -1
		_penalty("✖ Cortocircuito: VLAN equivocada (1 s)", 1.0)
