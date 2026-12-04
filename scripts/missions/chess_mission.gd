class_name ChessMission
extends Mission
## Juego (GDD 6.8, 8, 13): mate en una sobre la mesa de ajedrez del sótano. E abre las jugadas en el panel del HUD;
## la correcta completa el paso y suena el acierto. Una jugada errónea cuesta PuzzleMission.WRONG_PENALTY_MIN de juego,
## acerca al fantasma y suena el error, igual que el puzle del laboratorio. Se puede reintentar.

const TITLE := "Mesa de ajedrez (sótano): da mate en una"
## Posición del puzle sobre el juego completo (starting-position.glb): nodo de la pieza -> casilla. Las demás piezas se quitan.
const POSITION := {
	"orange_rook_a1": "a1",
	"orange_king_e1": "g1",
	"blue_king_e8": "g8",
	"blue_pawn_f7": "f7",
	"blue_pawn_g7": "g7",
	"blue_pawn_h7": "h7",
}
## Geometría del tablero del modelo: casillas de 0.05 m; la columna a está en x -0.175 y la fila 1 en z 0.175 (las piezas naranjas).
const SQUARE_M := 0.05
const FILE_A_X := -0.175
const RANK_1_Z := 0.175

signal move_played(correct: bool) ## cada jugada respondida (correcta o no); el director suena el click de pieza (T7)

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


## Deja en el juego completo solo las piezas de POSITION y en sus casillas. Devuelve cuántas piezas quedan.
## El tablero (nodo Board) se conserva. Las piezas que sobran se quitan del árbol antes de que se vean.
static func arrange(set_root: Node3D) -> int:
	var kept := 0
	for child in set_root.get_children():
		var key := str(child.name)
		if not POSITION.has(key):
			if key.begins_with("orange_") or key.begins_with("blue_"):
				set_root.remove_child(child)
				child.queue_free()
			continue
		var piece := child as Node3D
		var at := square_position(String(POSITION[key]))
		piece.position = Vector3(at.x, piece.position.y, at.z)
		kept += 1
	return kept


## Posición local (x, z) del centro de una casilla ("a1".."h8") en el modelo del tablero. y queda en 0.
static func square_position(square: String) -> Vector3:
	var file := square.unicode_at(0) - "a".unicode_at(0)
	var rank := square.unicode_at(1) - "1".unicode_at(0) + 1
	return Vector3(FILE_A_X + SQUARE_M * file, 0.0, RANK_1_Z - SQUARE_M * (rank - 1))


## Abre el reto con una ronda dada (lo usa el anclaje y las pruebas).
func open_with(round_data: Dictionary) -> void:
	_round = round_data
	_open = true
	if hud != null:
		var options: Array[String] = []
		for o in round_data["options"]:
			options.append(String(o))
		hud.ask_choice(TITLE, String(round_data["code"]), options)
	line("Mesa de ajedrez: elige la jugada que da mate en una.")


func intro() -> void:
	line("Mesa de ajedrez (sótano): pulsa [E] y da mate en una.")


func is_open() -> bool:
	return _open


## Respuesta del estudiante. Devuelve true si la jugada da mate y el paso se completó.
func answer(index: int) -> bool:
	if not is_current() or not _open:
		return false
	if MissionRules.answer_correct(_round, index):
		_open = false
		if hud != null:
			hud.close_mission_panel()
		move_played.emit(true)
		result("¡Mate! La mesa queda resuelta.", true)
		complete()
		return true
	move_played.emit(false)
	Game.add_lost_minutes(PuzzleMission.WRONG_PENALTY_MIN)
	if ghost != null:
		ghost.pull_toward_student()
	if hud != null:
		hud.set_panel_error("Esa jugada no da mate. Pierdes 10 min y el fantasma se acerca. Inténtalo de nuevo.")
	result("Jugada errónea: pierdes 10 min.", false)
	return false


func _on_anchor_used(_p_student: Student) -> void:
	if not is_current() or _open:
		return
	open_with(MissionRules.chess_round(_rng))


func _on_option_chosen(index: int) -> void:
	if _open:
		answer(index)


func _on_panel_closed() -> void:
	_open = false
