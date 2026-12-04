extends MenuBase

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Configurações para melhor suporte mobile
	_setup_mobile_support()

func _setup_mobile_support() -> void:
	# Garante que os botões sejam clicáveis em mobile
	var start_button: Button = $TextureRect/VBoxContainer/VBoxContainer2/StartGame
	var exit_button: Button = $TextureRect/VBoxContainer/VBoxContainer2/Exit
	
	# Configurações para melhor responsividade touch
	start_button.custom_minimum_size = Vector2(200, 60)
	exit_button.custom_minimum_size = Vector2(200, 60)
	
	# Garante que os botões sejam visíveis e interativos
	start_button.visible = true
	exit_button.visible = true
	start_button.disabled = false
	exit_button.disabled = false

func _on_start_game_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func _on_instructions_pressed() -> void:
	pass

func _on_exit_pressed() -> void:
	get_tree().quit()
