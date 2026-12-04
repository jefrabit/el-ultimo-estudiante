@tool
extends Actionable
class_name PointOfInterest

@export var poi_data: PointOfInterestResource
var map_controller: MapController
var game_ui: GameUI

func _ready() -> void:
	super () # chamado porque Actionable faz assert do GameStateController

	map_controller = get_node("/root/World/MapController") as MapController
	assert(map_controller, "PointOfInterest: MapController não encontrado")

	game_ui = get_node("/root/World/CanvasLayer") as GameUI
	assert(game_ui, "PointOfInterest: CanvasLayer (GameUI) não encontrado")

# ─────────────────────────────  INTERAÇÃO
func action() -> void:
	# Entra em modo de diálogo
	assert(game_state_controller)
	game_state_controller.set_in_dialog()

	# Abre o InspectMenu passando o recurso do POI
	game_ui.show_inspect_menu(poi_data)

	# Quando o InspectMenu for fechado, voltamos ao modo WALKING
	var inspect: InspectMenu = game_ui.inspectMenu
	if not inspect.visibility_changed.is_connected(_on_inspect_visibility_changed):
		inspect.visibility_changed.connect(_on_inspect_visibility_changed, CONNECT_ONE_SHOT)

# ─────────────────────────────  CALLBACK
func _on_inspect_visibility_changed() -> void:
	# Se foi fechado, retorna ao gameplay normal
	if not game_ui.is_inspect_menu_open():
		game_state_controller.set_walking()
