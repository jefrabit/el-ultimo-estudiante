extends MenuBase

@onready var resume_button: Button = %ResumeButton
@onready var configuration_button: Button = %SettingsButton
@onready var instructions_button: Button = %InstructionsButton
@onready var restart_button: Button = %RestartButton
@onready var quit_button: Button = %QuitButton
@onready var game_state_controller: GameStateController = %GameStateController
@onready var player: PlayerController = %Player

func _ready() -> void:
	isOpen = false
	visible = false
	resume_button.grab_focus()
	_setup_mobile_touch_support()
	
	# Configura para processar eventos mesmo quando o jogo está pausado
	# (após todas as inicializações para evitar erro de is_inside_tree)
	process_mode = Node.PROCESS_MODE_ALWAYS

func open() -> void:
	if game_state_controller.is_in_dialog():
		return  # Impede de abrir o menu de pausa se estiver em diálogo

	isOpen = true
	visible = true
	resume_button.grab_focus()
	pause()
	game_state_controller.set_pause_menu_open()  # Atualiza o estado para PAUSE_MENU

func close() -> void:
	isOpen = false
	visible = false
	resume()
	game_state_controller.set_pause_menu_closed()


func resume() -> void:
	get_tree().paused = false

func pause() -> void:
	get_tree().paused = true

func _on_resume_pressed() -> void:
	close()

func _on_configurations_pressed() -> void:
	game_state_controller.set_walking()
	player.finish_autopilot()
	

func _on_instructions_pressed() -> void:
	# Aqui você pode implementar a lógica para abrir as instruções
	pass

func _on_restart_pressed() -> void:
	close()
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _setup_mobile_touch_support() -> void:
	var is_mobile: bool = _is_mobile()
	
	if is_mobile:
		# Configurações para melhor suporte touch nos botões
		resume_button.custom_minimum_size = Vector2(250, 60)
		configuration_button.custom_minimum_size = Vector2(250, 60)
		instructions_button.custom_minimum_size = Vector2(250, 60)
		restart_button.custom_minimum_size = Vector2(250, 60)
		quit_button.custom_minimum_size = Vector2(250, 60)
		
		# Garante que os botões sejam clicáveis
		resume_button.disabled = false
		configuration_button.disabled = false
		instructions_button.disabled = false
		restart_button.disabled = false
		quit_button.disabled = false
		
		# Remove filtros de mouse que podem interferir com touch
		resume_button.mouse_filter = Control.MOUSE_FILTER_PASS
		configuration_button.mouse_filter = Control.MOUSE_FILTER_PASS
		instructions_button.mouse_filter = Control.MOUSE_FILTER_PASS
		restart_button.mouse_filter = Control.MOUSE_FILTER_PASS
		quit_button.mouse_filter = Control.MOUSE_FILTER_PASS

func _is_mobile() -> bool:
	var platform: String = OS.get_name()
	return (platform == "Android") or (platform == "iOS")
