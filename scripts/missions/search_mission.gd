class_name SearchMission
extends Mission
## Búsqueda (GDD 6.8): revisar puntos y encontrar un objeto escondido. Cada punto exige
## quedarse frente a él ~1,5 s. Con needs_light, sin linterna del teléfono está demasiado oscuro.
## Modo terminal (S4.1, paso 1 de la ruta, GDD 8.2): al encontrar el objeto aparece en el mundo un post-it con una clave;
## el paso no se completa hasta que la terminal de la sala (el punto del paso) recibe esa clave. Sin terminal, el objeto
## completa el paso al encontrarlo (sótano y opcionales, sin cambios).

enum Start { IGNORED, DARK, ALREADY, STARTED }

const HOLD_S := 1.5
const TERMINAL_TITLE := "Terminal de la Sala de Trabajo para estudiantes (piso 3)"

var needs_light := false
var target := -1 ## índice del punto que tiene el objeto
var found_message := "¡Encontrado!"
var empty_message := "Nada aquí."
var dark_message := "Está demasiado oscuro. Enciende la linterna [F]."
var clue_terminal := false ## modo terminal (S4.1): el objeto da una clave y no completa el paso por sí mismo
var password := "" ## clave del post-it (modo terminal)
var _checked: Array[bool] = []
var _searching := -1
var _hold := 0.0
var _found := false ## modo terminal: el post-it ya está encontrado
var _terminal: Interactable ## la terminal de la sala (el punto del paso), modo terminal
var _terminal_open := false
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func build_spots(raw_positions: Array, p_needs_light: bool, prompt: String) -> void:
	needs_light = p_needs_light
	for i in raw_positions.size():
		make_point(prompt, raw_positions[i], i, Mission.PART_COLOR, Mission.FOLDER_MODEL, Mission.FOLDER_LONG_M)
		_checked.append(false)
	target = MissionRules.pick_index(raw_positions.size(), _rng)
	_show_progress()


## Activa el modo terminal (S4.1): el post-it del objeto da la clave p_password y la terminal (el punto del paso, que se
## oculta hasta encontrarlo) la pide con E. Solo la clave correcta completa el paso.
func enable_terminal(terminal: Interactable, p_password: String) -> void:
	clue_terminal = true
	password = p_password
	_terminal = terminal
	terminal.prompt = "[E] Usar la terminal de la Sala de Trabajo"
	terminal.on_use = Callable(self, "_on_terminal_used")
	terminal.suppressed = true
	terminal.apply_state()
	if hud != null:
		if not hud.text_answered.is_connected(_on_text_answered):
			hud.text_answered.connect(_on_text_answered)
		if not hud.panel_closed.is_connected(_on_panel_closed):
			hud.panel_closed.connect(_on_panel_closed)


func intro() -> void:
	_show_progress()


func is_searching() -> bool:
	return _searching >= 0


func is_found() -> bool:
	return _found


func is_terminal_open() -> bool:
	return _terminal_open


## Inicia la espera en un punto. Devuelve el resultado; no completa nada por sí mismo.
func start_search(index: int, light_on: bool) -> int:
	if not is_current() or _searching >= 0 or index < 0 or index >= parts.size():
		return Start.IGNORED
	if _checked[index]:
		say("Ya revisaste este punto.")
		return Start.ALREADY
	if needs_light and not light_on:
		say(dark_message)
		return Start.DARK
	_searching = index
	_hold = 0.0
	line("Revisando… quédate frente al punto.")
	progress(0.0, "Revisando el punto")
	return Start.STARTED


## Marca un punto como revisado. Devuelve true si era el objeto (en modo terminal, el post-it aparece y el paso sigue abierto).
func finish_search(index: int) -> bool:
	_searching = -1
	_hold = 0.0
	clear_progress()
	if index < 0 or index >= parts.size() or _checked[index]:
		return false
	_checked[index] = true
	parts[index].suppressed = true
	parts[index].apply_state()
	if index == target:
		if clue_terminal:
			_found = true
			_place_clue(index)
			if _terminal != null:
				_terminal.suppressed = false
				_terminal.apply_state()
			result("Post-it encontrado. La clave de la terminal es %s." % password, true)
			line("Tarjeta encontrada. Usa la terminal de la Sala de Trabajo con la clave del post-it.")
			return true
		result(found_message, true)
		complete()
		return true
	result(empty_message, false)
	_show_progress()
	return false


## Escribe la clave en la terminal. Devuelve true si es la del post-it y el paso se completó; una clave errónea no completa.
func answer_password(text: String) -> bool:
	if not is_current() or not _terminal_open:
		return false
	if text.strip_edges() == password:
		_terminal_open = false
		if hud != null:
			hud.close_mission_panel()
		result("Acceso concedido: tarjeta del laboratorio.", true)
		complete()
		return true
	if hud != null:
		hud.set_panel_error("Acceso denegado. Revisa la clave del post-it.")
	result("Clave incorrecta.", false)
	return false


func _on_part_used(p_student: Student, index: int) -> void:
	var light_on := p_student == null or p_student.phone.flashlight_on
	start_search(index, light_on)


## E en la terminal (modo terminal): abre la entrada de la clave, solo cuando el post-it ya se encontró.
func _on_terminal_used(_p_student: Student) -> void:
	if not is_current() or not _found or _terminal_open:
		return
	_terminal_open = true
	if hud != null:
		hud.ask_text(TERMINAL_TITLE, "Escribe la clave que dejó la tarjeta en el post-it:", "000")
	line("Terminal: escribe la clave del post-it.")


func _on_text_answered(text: String) -> void:
	if _terminal_open:
		answer_password(text)


func _on_panel_closed() -> void:
	_terminal_open = false


## Clave escrita en el mundo junto al punto del post-it (Label3D; billboard para leerla desde la sala).
func _place_clue(index: int) -> void:
	var clue := Label3D.new()
	clue.name = "PistaClaveTarjeta"
	clue.text = password
	clue.font_size = 64
	clue.pixel_size = 0.006
	clue.outline_size = 8
	clue.modulate = Color(1.0, 0.95, 0.6)
	clue.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(clue)
	clue.global_position = (parts[index] as Node3D).global_position + Vector3(0.0, 0.8, 0.0)


func _process(delta: float) -> void:
	if _searching < 0:
		return
	if not is_current() or student == null:
		_searching = -1
		return
	var s := student
	var lost_focus := s.input_locked or s.focused != parts[_searching]
	if needs_light and not s.phone.flashlight_on:
		lost_focus = true
	if lost_focus:
		_searching = -1
		_hold = 0.0
		clear_progress()
		say("Revisión interrumpida. Mírala de frente.")
		_show_progress()
		return
	_hold += delta
	progress(_hold / HOLD_S, "Revisando el punto")
	if _hold >= HOLD_S:
		finish_search(_searching)


func _show_progress() -> void:
	var done := 0
	for c in _checked:
		if c:
			done += 1
	line("Búsqueda: %d/%d puntos revisados" % [done, _checked.size()])
