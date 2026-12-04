class_name SearchMission
extends Mission
## Búsqueda (GDD 6.8): revisar puntos y encontrar un objeto escondido. Cada punto exige
## quedarse frente a él ~1,5 s. Con needs_light, sin linterna del teléfono está demasiado oscuro.

enum Start { IGNORED, DARK, ALREADY, STARTED }

const HOLD_S := 1.5

var needs_light := false
var target := -1 ## índice del punto que tiene el objeto
var found_message := "¡Encontrado!"
var empty_message := "Nada aquí."
var dark_message := "Está demasiado oscuro. Enciende la linterna [F]."
var _checked: Array[bool] = []
var _searching := -1
var _hold := 0.0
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


func intro() -> void:
	_show_progress()


func is_searching() -> bool:
	return _searching >= 0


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


## Marca un punto como revisado. Devuelve true si era el objeto y el paso se completó.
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
		result(found_message, true)
		complete()
		return true
	result(empty_message, false)
	_show_progress()
	return false


func _on_part_used(p_student: Student, index: int) -> void:
	var light_on := p_student == null or p_student.phone.flashlight_on
	start_search(index, light_on)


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
