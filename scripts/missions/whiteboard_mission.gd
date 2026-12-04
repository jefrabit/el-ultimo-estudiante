class_name WhiteboardMission
extends Mission
## Académico (GDD 6.8, 8.2 paso 5): problema escrito en la pizarra del aula A-01 con respuesta escrita.
## Un número de 6 bits a decimal. Un error no quita tiempo; se puede reintentar.

const TITLE := "Pizarra del Aula 01"

var title := TITLE ## título del panel: la pizarra del aula, u otro título si es una opcional (GDD 6.8)
var _round: Dictionary = {}
var _open := false
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func setup(p_step_id: String, p_anchor: Interactable, p_student: Student, p_ghost: Ghost, p_hud: CanvasLayer, p_walkable: Callable) -> void:
	super.setup(p_step_id, p_anchor, p_student, p_ghost, p_hud, p_walkable)
	if anchor != null:
		anchor.on_use = Callable(self, "_on_anchor_used")
	if hud != null:
		hud.text_answered.connect(_on_text_answered)
		hud.panel_closed.connect(_on_panel_closed)


func open_with(round_data: Dictionary) -> void:
	_round = round_data
	_open = true
	if hud != null:
		hud.ask_text(title, "Convierte a decimal el número binario: %s\nEscribe la respuesta:" % String(round_data["bits"]), "0")
	line("Resuelve el problema de la pizarra y escribe el resultado.")


func intro() -> void:
	line("Pizarra del Aula 01: resuelve el problema y escribe la respuesta.")


func is_open() -> bool:
	return _open


## Respuesta escrita. Devuelve true si es correcta y el paso se completó.
func answer_text(text: String) -> bool:
	if not is_current() or not _open:
		return false
	if MissionRules.binary_answer_ok(_round, text):
		_open = false
		if hud != null:
			hud.close_mission_panel()
		result("Correcto.", true)
		complete()
		return true
	if hud != null:
		hud.set_panel_error("Ese no es el número. Revisa el valor de cada bit.")
	result("Respuesta incorrecta.", false)
	return false


func _on_anchor_used(_p_student: Student) -> void:
	if not is_current() or _open:
		return
	open_with(MissionRules.binary_round(_rng))


func _on_text_answered(text: String) -> void:
	if _open:
		answer_text(text)


func _on_panel_closed() -> void:
	_open = false
