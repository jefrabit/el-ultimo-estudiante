class_name AlgorithmMission
extends Mission
## Académico de la ruta (GDD 6.8 "resuelve un problema de algoritmos", 8.2 paso 2; mobiliario-y-misiones S4.2 "Depurar el
## programa"): en la pantalla del laboratorio hay un programa corto y el estudiante escribe en la terminal lo que imprime.
## No elige entre opciones. Un error cuesta 10 min de juego y acerca al fantasma (como los académicos del puzle); se puede
## reintentar. La pantalla exige la llave del laboratorio (Game.KEY_REQUIRED_BY_STEP): sin ella se niega antes de abrirla.

const TITLE := "Terminal del laboratorio (piso 3): ¿qué imprime el programa?"
## Programas cortos del pool. answer es lo que imprime cada uno (calculado a mano; ver test_misiones_1_4).
const PROGRAMS := [
	{
		"code": "def f(n):\n    s = 0\n    for i in range(1, n + 1):\n        if i % 2 == 0:\n            s += i\n    return s\n\nprint(f(6))",
		"answer": 12,
	},
	{
		"code": "a = [3, 1, 4, 1, 5]\nprint(a[1] + a[-1])",
		"answer": 6,
	},
	{
		"code": "x = 20\nc = 0\nwhile x > 1:\n    x = x // 2\n    c += 1\nprint(c)",
		"answer": 4,
	},
	{
		"code": "s = 'EPIS'\nprint(len(s) * 2)",
		"answer": 8,
	},
]

var title := TITLE ## título del panel: la pantalla del laboratorio, u otro título si es una opcional (GDD 6.8)
var fixed_program: Dictionary = {} ## programa fijo (opcionales); vacío = uno del pool al azar (la ruta)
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


## Abre el programa con un ronda dada (lo usan el anclaje y las pruebas): el código en el panel y la respuesta por escrito.
func open_with(program: Dictionary) -> void:
	_round = program
	_open = true
	if hud != null:
		hud.ask_text(title, String(program["code"]) + "\n\nEscribe lo que imprime:", "0")
	line("Pantalla del laboratorio: escribe lo que imprime el programa.")


func intro() -> void:
	line("Pantalla del laboratorio (piso 3): lee el programa y escribe lo que imprime.")


func is_open() -> bool:
	return _open


## Respuesta escrita. Devuelve true si es lo que imprime el programa y el paso se completó; un error cuesta 10 min.
func answer_text(text: String) -> bool:
	if not is_current() or not _open:
		return false
	if MissionRules.binary_answer_ok({"answer": int(_round["answer"])}, text):
		_open = false
		if hud != null:
			hud.close_mission_panel()
		result("Correcto: el programa imprime lo que dijiste.", true)
		complete()
		return true
	if optional:
		# Opcional (GDD 6.8): un error no cuesta tiempo ni acerca al fantasma; solo no da la pista.
		if hud != null:
			hud.set_panel_error("No es lo que imprime el programa. Inténtalo de nuevo.")
		result("Incorrecto.", false)
		return false
	Game.add_lost_minutes(PuzzleMission.WRONG_PENALTY_MIN)
	if ghost != null:
		ghost.pull_toward_student()
	if hud != null:
		hud.set_panel_error("Incorrecto: pierdes 10 min y el fantasma se acerca. Inténtalo de nuevo.")
	result("Incorrecto: pierdes 10 min.", false)
	return false


func _on_anchor_used(_p_student: Student) -> void:
	if not is_current() or _open:
		return
	if not fixed_program.is_empty():
		open_with(fixed_program)
		return
	open_with(PROGRAMS[_rng.randi_range(0, PROGRAMS.size() - 1)])


func _on_text_answered(text: String) -> void:
	if _open:
		answer_text(text)


func _on_panel_closed() -> void:
	_open = false
