class_name PuzzleMission
extends Mission
## Académico (GDD 6.8): "corrige el algoritmo". Elige la línea correcta entre varias opciones.
## Error: 10 min de juego perdidos y el fantasma se acerca al estudiante (director). Se puede reintentar.

const WRONG_PENALTY_MIN := 10.0
const TITLE := "Pantalla del laboratorio (piso 3): corrige el algoritmo"

var title := TITLE ## título del panel: la pantalla del laboratorio, u otro título si es una opcional (GDD 6.8)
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
		hud.option_chosen.connect(_on_option_chosen)
		hud.panel_closed.connect(_on_panel_closed)


## Abre el puzzle con una ronda dada (lo usa también el anclaje y las pruebas).
func open_with(round_data: Dictionary) -> void:
	_round = round_data
	_open = true
	if hud != null:
		var options: Array[String] = []
		for o in round_data["options"]:
			options.append(String(o))
		hud.ask_choice(title, String(round_data["code"]) + "\n\nLa línea con error está marcada con ←. ¿Cuál la corrige?", options)
	line("Corrige el algoritmo en la pantalla del laboratorio del piso 3.")


func intro() -> void:
	line("Pantalla del laboratorio (piso 3): pulsa [E] y corrige el algoritmo.")


func is_open() -> bool:
	return _open


## Respuesta del estudiante. Devuelve true si la solución es correcta y el paso se completó.
func answer(index: int) -> bool:
	if not is_current() or not _open:
		return false
	if MissionRules.answer_correct(_round, index):
		_open = false
		if hud != null:
			hud.close_mission_panel()
		result("Correcto: el algoritmo ya funciona.", true)
		complete()
		return true
	Game.add_lost_minutes(WRONG_PENALTY_MIN)
	if ghost != null:
		ghost.pull_toward_student()
	if hud != null:
		hud.set_panel_error("Incorrecto: pierdes 10 min y el fantasma se acerca. Inténtalo de nuevo.")
	result("Incorrecto: pierdes 10 min.", false)
	return false


func _on_anchor_used(_p_student: Student) -> void:
	if not is_current() or _open:
		return
	open_with(MissionRules.make_round(_rng))


func _on_option_chosen(index: int) -> void:
	if _open:
		answer(index)


func _on_panel_closed() -> void:
	_open = false
