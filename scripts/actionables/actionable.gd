extends Area3D
class_name Actionable

var game_state_controller: GameStateController

func _ready() -> void:
	# Acessa o GameStateController subindo na hierarquia
	game_state_controller = get_node("/root/World/GameStateController")
	assert(game_state_controller != null)  # Garante que foi encontrado

func action() -> void:
	push_error("UNIMPLEMENTED ERROR: Actionable.action()")
