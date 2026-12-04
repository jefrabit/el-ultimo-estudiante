extends MenuBase
class_name MapMenuPrompt

# ─────────────────────────────  SINAIS
signal close_requested()

# ─────────────────────────────  EXPORTS
## Nome do mapa cujos POIs estes botões representam (default: "Poli")
@export var map_name: String = "Poli"

# ─────────────────────────────  UI
@onready var panel_container_prompt: Control = $PromptContainer
# Container onde ficam os botões que representam cada POI
@onready var btn_container: Control = $PanelContainer/MarginContainer/Panel/VBoxContainer2/MarginContainer/TextureRect/Panel

# ─────────────────────────────  DEPENDÊNCIA
@onready var map_controller: MapController = get_node("/root/World/MapController") as MapController
@onready var game_state_controller: GameStateController = get_node("/root/World/GameStateController") as GameStateController

# ─────────────────────────────  ESTADO
# Informações completas do POI selecionado (chaves "map_name" e "node_name")
var selected_poi: Dictionary = {}
# Flag para evitar reconexões desnecessárias
var buttons_connected: bool = false

# ─────────────────────────────  READY
func _ready() -> void:
	assert(map_controller, "MapMenuPrompt: MapController not found")
	_connect_poi_buttons()
	_setup_mobile_touch_support()
	
	# Configura para processar eventos mesmo quando o jogo está pausado
	# (após todas as inicializações para evitar erro de is_inside_tree)
	process_mode = Node.PROCESS_MODE_ALWAYS

# Conecta cada botão filho do container a um handler que abre o prompt
func _connect_poi_buttons() -> void:
	if buttons_connected:
		return
		
	for node: Node in btn_container.get_children():
		if node is Button:
			var btn: Button = node as Button
			# Build the dictionary para esse POI. Assumimos que o nome do botão == node_name do POI
			var poi_dict: Dictionary = {
				"name"      : btn.name,
				"map_name"  : map_name,
				"node_name" : btn.name
			}
			# Salva no botão para inspeção futura (opcional)
			btn.set_meta("poi", poi_dict)
			# Conecta sinal pressed passando o botão como parâmetro
			btn.pressed.connect(_on_poi_button_pressed.bind(btn))
	
	buttons_connected = true

# Handler de clique em qualquer botão de POI
func _on_poi_button_pressed(btn: Button) -> void:
	# Pega os dados do POI do meta data do botão
	var poi_info: Dictionary = btn.get_meta("poi", {})
	if poi_info.is_empty():
		return
		
	show_prompt_for_poi(poi_info)

# ─────────────────────────────  MOSTRAR PROMPT
func show_prompt_for_poi(poi_info: Dictionary) -> void:
	# Define o POI selecionado (substitui o anterior se houver)
	selected_poi = poi_info.duplicate()  # Cria uma cópia para evitar referências
	panel_container_prompt.show()

# ─────────────────────────────  BOTÃO FECHAR
func _on_button_close_nav_map_menu_pressed() -> void:
	panel_container_prompt.hide()
	selected_poi.clear()
	emit_signal("close_requested")

# ─────────────────────────────  BOTÃO REPOSICIONAR
func _on_button_transpose_pressed() -> void:
	if has_valid_poi():
		map_controller.teleport_to(
			selected_poi.get("map_name"),
			selected_poi.get("node_name")
		)
		# NÃO limpa selected_poi - preserva para navegação contínua
	panel_container_prompt.hide()
	emit_signal("close_requested")

# ─────────────────────────────  BOTÃO NAVEGAR
func _on_button_navigate_pressed() -> void:
	if has_valid_poi():
		map_controller.start_navigation(
			selected_poi.get("map_name"),
			selected_poi.get("node_name")
		)
		# NÃO limpa selected_poi - preserva para navegação contínua
	panel_container_prompt.hide()
	emit_signal("close_requested")

# ─────────────────────────────  SISTEMA SIMPLIFICADO
# Sistema simplificado - selected_poi é preservado até ser explicitamente limpo

# ─────────────────────────────  UTILITÁRIOS
func has_valid_poi() -> bool:
	return not selected_poi.is_empty() and selected_poi.has("map_name") and selected_poi.has("node_name")

# ─────────────────────────────  MOBILE TOUCH SUPPORT
func _setup_mobile_touch_support() -> void:
	var is_mobile: bool = _is_mobile()
	
	if is_mobile:
		# Configura todos os botões POI para melhor suporte touch
		for node: Node in btn_container.get_children():
			if node is Button:
				var btn: Button = node as Button
				btn.custom_minimum_size = Vector2(120, 60)
				btn.disabled = false
				btn.mouse_filter = Control.MOUSE_FILTER_PASS

func _is_mobile() -> bool:
	var platform: String = OS.get_name()
	return (platform == "Android") or (platform == "iOS")
