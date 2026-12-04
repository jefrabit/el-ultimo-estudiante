extends CanvasLayer
class_name GameUI

# ─────────────────────────────  NÓS
@onready var gameMenu: Control          = $GameMenu
@onready var pauseMenu: Control         = $PauseMenu
@onready var navigationMenu: Control    = $NavigationMenu
@onready var mapMenu: Control           = $MapMenu
@onready var inspectMenu: InspectMenu   = $InspectMenu
@onready var interactionPrompt: Control = $InteractionPrompt
@onready var game_state_ctrl: GameStateController \
	= get_node("/root/World/GameStateController")

# ─────────────────────────────  ENUM para identificar menus
enum UiPanel { NONE, PAUSE, NAVIGATION, MAP, INSPECT }

# ─────────────────────────────  ESTADO
var _current_panel: UiPanel = UiPanel.NONE

# ─────────────────────────────  READY
func _ready() -> void:
	set_process_input(true)

	if game_state_ctrl != null:
		game_state_ctrl.current_state_changed.connect(_on_state_changed)
	else:
		push_warning("GameUI: GameStateController não encontrado em /root/World")

	# NavigationMenu e MapMenu usam sinal de fechamento
	navigationMenu.close_requested.connect(_on_nav_menu_closed)
	mapMenu.close_requested.connect(_on_map_menu_closed)
	
	# Conecta o sinal de interação do prompt
	interactionPrompt.interaction_pressed.connect(_on_interaction_pressed)

	_update_game_menu_visibility()        # mostra gameMenu se for mobile
	
	# Configura para processar eventos mesmo quando o jogo está pausado
	# (após todas as inicializações para evitar erro de is_inside_tree)
	process_mode = Node.PROCESS_MODE_ALWAYS

# ─────────────────────────────  INPUT
func _input(event: InputEvent) -> void:
	# 1) ESC - se o painel INSPECT estiver aberto, fecha primeiro
	if event.is_action_pressed("open_pause_menu"):
		if _current_panel == UiPanel.INSPECT:
			_close_panel(UiPanel.INSPECT)
		else:
			_toggle_panel(UiPanel.PAUSE)
		return                                     # já tratou o evento

	# 2) Botão de BUSCA (B / Triângulo / Y)
	if event.is_action_pressed("search"):
		_toggle_panel(UiPanel.NAVIGATION)
		return

	# 3) Botão de MAPA (M / Select / Back)
	if event.is_action_pressed("map"):
		_toggle_panel(UiPanel.MAP)
		return


# ─────────────────────────────  API PÚBLICA  (chamadas externas)
func show_inspect_menu(poi_res: PointOfInterestResource) -> void:
	_close_all_panels()
	inspectMenu.set_poi(poi_res)
	inspectMenu.open()
	_current_panel = UiPanel.INSPECT
	game_state_ctrl.set_in_dialog()
	_update_game_menu_visibility()

func hide_inspect_menu() -> void:
	if _current_panel == UiPanel.INSPECT:
		_close_panel(UiPanel.INSPECT)

func is_inspect_menu_open() -> bool: return _current_panel == UiPanel.INSPECT

# ─────────────────────────────  INTERACTION PROMPT
func set_interaction_available(available: bool) -> void:
	if interactionPrompt:
		# No mobile, não mostra o InteractionPrompt (usa botão dedicado)
		var is_mobile: bool = _is_mobile()
		var should_show: bool = available and _current_panel == UiPanel.NONE
		if not is_mobile:
			interactionPrompt.visible = should_show
		else:
			interactionPrompt.visible = false
	
	# Controla visibilidade do botão de interação desktop (método removido)
	# if gameMenu and gameMenu.has_method("set_interaction_button_visible"):
	#	gameMenu.set_interaction_button_visible(available and _current_panel == UiPanel.NONE)

func _update_interaction_prompt_visibility() -> void:
	if interactionPrompt:
		# No mobile, não mostra o InteractionPrompt (usa botão dedicado)
		var is_mobile: bool = _is_mobile()
		if not is_mobile:
			interactionPrompt.visible = _current_panel == UiPanel.NONE
		else:
			interactionPrompt.visible = false

# ─────────────────────────────  LÓGICA CENTRAL
func _toggle_panel(panel: UiPanel) -> void:
	if _current_panel == panel:
		_close_panel(panel)
	else:
		_open_panel(panel)

func _open_panel(panel: UiPanel) -> void:
	_close_all_panels()                       # fecha outros
	match panel:
		UiPanel.PAUSE:
			pauseMenu.open()
			game_state_ctrl.set_pause_menu_open()
		UiPanel.NAVIGATION:
			navigationMenu.open()
			game_state_ctrl.set_nav_menu_open()
		UiPanel.MAP:
			mapMenu.open()
			game_state_ctrl.set_map_menu_open()
		_: pass 
	_current_panel = panel
	_update_game_menu_visibility()

func _close_panel(panel: UiPanel) -> void:
	match panel:
		UiPanel.PAUSE:
			pauseMenu.close()
			game_state_ctrl.set_pause_menu_closed()
		UiPanel.NAVIGATION:
			navigationMenu.close()
			game_state_ctrl.set_walking()
		UiPanel.MAP:
			mapMenu.close()
			game_state_ctrl.set_walking()
		UiPanel.INSPECT:
			inspectMenu.close()
			game_state_ctrl.set_dialog_closed()
		_: pass
	_current_panel = UiPanel.NONE
	_update_game_menu_visibility()

func _close_all_panels() -> void:
	if _current_panel != UiPanel.NONE:
		_close_panel(_current_panel)

# ─────────────────────────────  CALLBACK NAV MENU FECHADO
func _on_nav_menu_closed() -> void:
	_close_panel(UiPanel.NAVIGATION)

# ─────────────────────────────  CALLBACK MAP MENU FECHADO
func _on_map_menu_closed() -> void:
	_close_panel(UiPanel.MAP)

func _on_interaction_pressed() -> void:
	# Simula a ação de interação quando o prompt é tocado em mobile
	Input.action_press("interact")

# ─────────────────────────────  VISIBILIDADE DO GAME MENU
func _update_game_menu_visibility() -> void:
	var on_mobile: bool = _is_mobile()
	if on_mobile:
		if _current_panel == UiPanel.NONE:
			gameMenu.open()    # sempre visível no mobile, exceto com outro painel aberto
		else:
			gameMenu.close()
	else:
		# desktop e web: mostrar sempre, exceto com outro painel aberto
		if _current_panel == UiPanel.NONE:
			gameMenu.open()
		else:
			gameMenu.close()
	
	# Atualiza visibilidade do prompt de interação
	_update_interaction_prompt_visibility()

# ─────────────────────────────  UTILITÁRIOS
static func _is_mobile() -> bool:
	var platform: String = OS.get_name()
	return (platform == "Android") or (platform == "iOS")

# ─────────────────────────────  REAÇÃO A MUDANÇAS NO STATE (opcional)
func _on_state_changed(new_state: GameStateController.State) -> void:
	# Se outro script mudar o GameState externamente,
	# garantimos que o painel correspondente esteja coerente.
	match new_state:
		GameStateController.State.IN_DIALOG:
			if _current_panel != UiPanel.INSPECT:
				_close_all_panels()
		GameStateController.State.WALKING:
			_close_all_panels()
		_: pass
