extends Node
class_name GameStateController
###########################################################################
#  GameStateController.gd
#  Mantém o estado global do jogo (walking, menus, diálogo, teleporte).
###########################################################################

# ─────────────────────────────  SINAL
signal current_state_changed(new_state: State)

# ─────────────────────────────  ENUM (estados possíveis)
enum State {
	WALKING,
	PAUSE_MENU,
	NAVIGATION_MENU,
	MAP_MENU,
	IN_DIALOG,
	TELEPORTING,
	NAVIGATING
}
@onready var canvas_layer: GameUI = $"../CanvasLayer"

# ─────────────────────────────  ESTADO ATUAL
var _current_state: State = State.WALKING

# ─────────────────────────────  READY
func _ready() -> void:
	_update_mouse_behavior()
	# Nenhum processamento de input aqui — GameUI lida com atalhos

# ─────────────────────────────  CORE
func set_current_state(state: State) -> void:
	if state == _current_state:
		return                                     # nada mudou
	_current_state = state
	_update_mouse_behavior()
	emit_signal("current_state_changed", _current_state)

func get_current_state() -> State:
	return _current_state

# ─────────────────────────────  WALKING
func set_walking() -> void:
	set_current_state(State.WALKING)

func is_walking() -> bool:
	return _current_state == State.WALKING

# ─────────────────────────────  PAUSE MENU
func set_pause_menu_open() -> void:
	if not is_in_dialog():
		set_current_state(State.PAUSE_MENU)

func set_pause_menu_closed() -> void:
	if is_pause_menu_open():
		set_walking()

func is_pause_menu_open() -> bool:
	return _current_state == State.PAUSE_MENU

# ─────────────────────────────  NAVIGATION MENU
func set_nav_menu_open() -> void:
	if not is_in_dialog():
		set_current_state(State.NAVIGATION_MENU)

func is_nav_menu_open() -> bool:
	return _current_state == State.NAVIGATION_MENU

# ─────────────────────────────  MAP MENU
func set_map_menu_open() -> void:
	if not is_in_dialog():
		set_current_state(State.MAP_MENU)

func is_map_menu_open() -> bool:
	return _current_state == State.MAP_MENU

# ─────────────────────────────  DIALOG
func set_in_dialog() -> void:
	set_current_state(State.IN_DIALOG)

func is_in_dialog() -> bool:
	return _current_state == State.IN_DIALOG

func set_dialog_closed() -> void:
	if is_in_dialog():
		set_walking()

# ─────────────────────────────  TELEPORT
func set_teleporting() -> void:
	set_current_state(State.TELEPORTING)

func is_teleporting() -> bool:
	return _current_state == State.TELEPORTING

func set_teleporting_closed() -> void:
	if is_teleporting():
		set_walking()

# ─────────────────────────────  CONTROLE DO PLAYER
func can_player_move() -> bool:
	return is_walking()

# ─────────────────────────────  MOUSE
func _update_mouse_behavior() -> void:
	if is_walking():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
