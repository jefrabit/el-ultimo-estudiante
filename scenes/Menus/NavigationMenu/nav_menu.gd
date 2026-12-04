extends MenuBase
class_name NavigationMenu

# ─────────────────────────────  SINAIS
signal destination_selected(poi_info: Dictionary)
signal close_requested()

# ─────────────────────────────  UI
@onready var mnu_block: MenuButton = %MenuButtonBloco
@onready var mnu_block_poi: MenuButton = %MenuButtonBlocoPOIs
@onready var mnu_all_pois: MenuButton = %MenuButtonAllPOIs
@onready var btn_close: Button = %ButtonCloseNav
@onready var btn_prev_img: Button = %ButtonPreviousImage
@onready var btn_next_img: Button = %ButtonNextImage
@onready var btn_navigate: Button = %ButtonNavigateToPOI
@onready var tex_preview: TextureRect = %TextureRectPOIIMage
@onready var lbl_poi_name: Label = %LabelPOIName

# ─────────────────────────────  DEPENDÊNCIA
var map_controller: MapController

# ─────────────────────────────  CACHE
var _poi_by_map: Dictionary = {} # map → Array[Dictionary]
var _all_pois: Array[Dictionary] = [] # flattened
var _block_names: Array[String] = [] # menu helper
var _selected_poi: Dictionary = {} # último escolhido
var _current_imgs: Array[Texture2D] = [] # fotos correntes
var _img_idx: int = 0

# ─────────────────────────────  READY
func _ready() -> void:
	map_controller = get_node("/root/World/MapController") as MapController
	assert(map_controller, "NavigationMenu: MapController não encontrado")

	_build_poi_cache()
	_build_menus()
	_setup_mobile_touch_support()
	
	# Configura para processar eventos mesmo quando o jogo está pausado
	# (após todas as inicializações para evitar erro de is_inside_tree)
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Conexões -------------
	var pop_block: PopupMenu = mnu_block.get_popup()
	var pop_block_pois: PopupMenu = mnu_block_poi.get_popup()
	var pop_all_pois: PopupMenu = mnu_all_pois.get_popup()

	pop_block.id_pressed.connect(_on_block_selected)

	pop_block_pois.id_pressed.connect(_on_block_poi_selected)
	pop_block_pois.id_focused.connect(_on_block_poi_hovered) # ← aqui

	pop_all_pois.id_pressed.connect(_on_all_poi_selected)
	pop_all_pois.id_focused.connect(_on_all_poi_hovered) # ← aqui

	btn_prev_img.pressed.connect(_on_prev_img)
	btn_next_img.pressed.connect(_on_next_img)
	btn_navigate.pressed.connect(_on_navigate_pressed)
	btn_close.pressed.connect(_on_close_pressed)

	_update_img_nav_buttons()

# ─────────────────────────────  SCAN DE MAPAS
func _build_poi_cache() -> void:
	_poi_by_map.clear()
	_all_pois.clear()

	for map_name: String in map_controller.map_paths.keys():
		var path: String = map_controller.map_paths[map_name]
		var packed: PackedScene = load(path) as PackedScene
		if packed == null:
			continue
		var inst: Node = packed.instantiate()
		var list: Array[Dictionary] = []
		_collect_pois(inst, list, map_name)
		_poi_by_map[map_name] = list
		_all_pois.append_array(list)
		inst.queue_free()

func _collect_pois(node: Node, list: Array[Dictionary], map_name: String) -> void:
	for child_node: Node in node.get_children():
		if (child_node is PointOfInterest) and !(child_node is Portal):
			var poi_script: PointOfInterest = child_node as PointOfInterest
			var res: PointOfInterestResource = poi_script.poi_data

			# ---- nome -----------------------------------------------------
			var poi_name: String
			if (res != null) and (res.poi_name != ""):
				poi_name = res.poi_name
			else:
				poi_name = child_node.name

			# ---- fotos ----------------------------------------------------
			var photos_array: Array[Texture2D] = []
			if res != null:
				photos_array = res.photos.duplicate()

			# ---- descrição ------------------------------------------------
			var description_text: String = ""
			if res != null:
				description_text = res.description

			# ---- dicionário final -----------------------------------------
			var entry: Dictionary = {
				"name"       : poi_name,          # String garantido
				"map_name"   : map_name,          # String
				"node_name"  : child_node.name,   # String
				"photos"     : photos_array,      # Array[Texture2D]
				"description": description_text   # String
			}
			list.append(entry)

		# recursão nos filhos
		_collect_pois(child_node, list, map_name)

# ─────────────────────────────  MENUS
func _build_menus() -> void:
	# ------ menu de BLOCOS -----------------------------------------------
	var pop_block: PopupMenu = mnu_block.get_popup()
	pop_block.clear()

	_block_names.clear()
	for key_name: String in _poi_by_map.keys(): # dicionário → String
		_block_names.append(key_name)
	_block_names.sort() # ordenar alfabeticamente

	for idx: int in range(_block_names.size()):
		var label: String = _block_names[idx]
		pop_block.add_item(label, idx)

	# ------ menu de TODOS os POIs ----------------------------------------
	var pop_all: PopupMenu = mnu_all_pois.get_popup()
	pop_all.clear()

	for idx: int in range(_all_pois.size()):
		var poi_entry: Dictionary = _all_pois[idx]
		var poi_label: String = poi_entry["name"]
		var label: String = poi_label

		pop_all.add_item(label, idx)
		pop_all.set_item_metadata(idx, poi_entry)

# ─────────────────────────────  BLOCO SELECIONADO
func _on_block_selected(id: int) -> void:
	var blk: String = _block_names[id]
	mnu_block.text = blk
	_populate_block_pois_menu(blk)

# ─────────────────────────────  BLOCO → lista de POIs
func _populate_block_pois_menu(block_name: String) -> void:
	var pop: PopupMenu = mnu_block_poi.get_popup()
	pop.clear()

	var list: Array[Dictionary] = _poi_by_map.get(block_name, [])
	for idx: int in range(list.size()):
		var poi_entry: Dictionary = list[idx]
		var label: String = poi_entry["name"]
		pop.add_item(label, idx)
		pop.set_item_metadata(idx, poi_entry)

	mnu_block_poi.text = "Selecione a Sala"

# ─────────────────────────────  POIs POR BLOCO
func _on_block_poi_selected(id: int) -> void:
	var poi: Dictionary = mnu_block_poi.get_popup().get_item_metadata(id)
	_select_poi(poi)

func _on_block_poi_hovered(id: int) -> void:
	var pop: PopupMenu = mnu_block_poi.get_popup()
	if id >= 0 and id < pop.get_item_count():
		_preview_poi(pop.get_item_metadata(id))

# ─────────────────────────────  TODOS OS POIs
func _on_all_poi_selected(id: int) -> void:
	var poi: Dictionary = mnu_all_pois.get_popup().get_item_metadata(id)
	_select_poi(poi)

func _on_all_poi_hovered(id: int) -> void:
	var pop: PopupMenu = mnu_all_pois.get_popup()
	if id >= 0 and id < pop.get_item_count():
		_preview_poi(pop.get_item_metadata(id))

# ─────────────────────────────  SELEÇÃO & PREVIEW
func _select_poi(poi: Dictionary) -> void:
	_selected_poi = poi
	lbl_poi_name.text = poi.name
	mnu_block_poi.text = poi.name
	mnu_all_pois.text = poi.name
	_current_imgs = poi.photos
	_img_idx = 0
	_show_current_img()
	emit_signal("destination_selected", poi)
	
func _on_destination_chosen(map_key: String, node_name: String) -> void:
	%MapController.start_navigation(map_key, node_name)

func _preview_poi(poi: Dictionary) -> void:
	tex_preview.texture = poi.photos.front() if poi.photos.size() else null

# ─────────────────────────────  FOTOS
func _show_current_img() -> void:
	tex_preview.texture = _current_imgs[_img_idx] if _current_imgs.size() else null
	_update_img_nav_buttons()

func _on_prev_img() -> void:
	if _current_imgs.size() > 1:
		_img_idx = wrapi(_img_idx - 1, 0, _current_imgs.size())
		_show_current_img()

func _on_next_img() -> void:
	if _current_imgs.size() > 1:
		_img_idx = wrapi(_img_idx + 1, 0, _current_imgs.size())
		_show_current_img()

func _update_img_nav_buttons() -> void:
	var enable: bool = _current_imgs.size() > 1
	btn_prev_img.disabled = !enable
	btn_next_img.disabled = !enable

# ─────────────────────────────  BOTÃO NAVEGAR
func _on_navigate_pressed() -> void:
	if _selected_poi.is_empty():
		push_warning("NavigationMenu: Nenhum POI selecionado.")
		return

	# navegação multi-mapa (grafo + autopiloto)
	map_controller.start_navigation(
		_selected_poi.map_name,   # String
		_selected_poi.node_name   # String
	)

	emit_signal("close_requested")

# ─────────────────────────────  BOTÃO CLOSE
func _on_close_pressed() -> void:
	close()
	emit_signal("close_requested")        # avisa quem estiver ouvindo

# ─────────────────────────────  MOBILE TOUCH SUPPORT
func _setup_mobile_touch_support() -> void:
	var is_mobile: bool = _is_mobile()
	
	if is_mobile:
		# Configurações para melhor suporte touch nos botões
		btn_close.custom_minimum_size = Vector2(100, 60)
		btn_prev_img.custom_minimum_size = Vector2(60, 60)
		btn_next_img.custom_minimum_size = Vector2(60, 60)
		btn_navigate.custom_minimum_size = Vector2(200, 60)
		
		# MenuButtons também precisam de tamanho adequado
		mnu_block.custom_minimum_size = Vector2(200, 60)
		mnu_block_poi.custom_minimum_size = Vector2(200, 60)
		mnu_all_pois.custom_minimum_size = Vector2(200, 60)
		
		# Garante que os botões sejam clicáveis
		btn_close.disabled = false
		btn_prev_img.disabled = false
		btn_next_img.disabled = false
		btn_navigate.disabled = false
		
		# Remove filtros de mouse que podem interferir com touch
		btn_close.mouse_filter = Control.MOUSE_FILTER_PASS
		btn_prev_img.mouse_filter = Control.MOUSE_FILTER_PASS
		btn_next_img.mouse_filter = Control.MOUSE_FILTER_PASS
		btn_navigate.mouse_filter = Control.MOUSE_FILTER_PASS
		mnu_block.mouse_filter = Control.MOUSE_FILTER_PASS
		mnu_block_poi.mouse_filter = Control.MOUSE_FILTER_PASS
		mnu_all_pois.mouse_filter = Control.MOUSE_FILTER_PASS

func _is_mobile() -> bool:
	var platform: String = OS.get_name()
	return (platform == "Android") or (platform == "iOS")
