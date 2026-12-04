extends MenuBase
class_name InspectMenu

# ─────────────────────────────  SINAIS
signal images_changed(current: int, total: int)

# ─────────────────────────────  NÓS DA UI
@onready var lbl_poi_name   : Label         = %LabelPOIName
@onready var rtxt_desc      : RichTextLabel = %RichTextLabelDescription
@onready var rtxt_curious   : RichTextLabel = %RichTextLabelCurious
@onready var rtxt_dates     : RichTextLabel = %RichTextLabelDates
@onready var rtxt_sector    : RichTextLabel = %RichTextLabelSector
@onready var tex_preview    : TextureRect   = %TextureRectPOIIMage
@onready var btn_prev_img   : Button        = %ButtonPreviousImage
@onready var btn_next_img   : Button        = %ButtonNextImage
@onready var btn_close      : Button        = %ButtonClosePOI

# ─────────────────────────────  DEPENDÊNCIA
@onready var game_state_ctrl: GameStateController = get_node("/root/World/GameStateController")

# ─────────────────────────────  ESTADO INTERNO
var _photos : Array[Texture2D] = []
var _img_idx: int = 0

# ─────────────────────────────  READY
func _ready() -> void:
	btn_prev_img.pressed.connect(_on_prev_img)
	btn_next_img.pressed.connect(_on_next_img)
	btn_close.pressed.connect(_on_close_pressed)
	_setup_mobile_touch_support()
	
	# Configura para processar eventos mesmo quando o jogo está pausado
	# (após todas as inicializações para evitar erro de is_inside_tree)
	process_mode = Node.PROCESS_MODE_ALWAYS

	_update_img_nav_buttons()

# ─────────────────────────────  HANDLER FECHAR
func _on_close_pressed() -> void:
	super.close()                               # oculta e seta isOpen = false
	if game_state_ctrl:
		game_state_ctrl.set_walking()          # volta ao estado WALKING

# ─────────────────────────────  API PÚBLICA
## Popula o menu com um PointOfInterestResource e informações opcionais
func set_poi(poi_res: PointOfInterestResource) -> void:
	# Nome
	lbl_poi_name.text = poi_res.poi_name

	# Descrição (vem do recurso)
	rtxt_desc.text = poi_res.description

	# Extras opcionais
	rtxt_curious.text = poi_res.curiousity
	rtxt_dates.text   = poi_res.dates
	rtxt_sector.text  = poi_res.sectors

	# Fotos
	_photos = poi_res.photos.duplicate()	# cópia defensiva
	_img_idx = 0
	_show_current_img()

# ─────────────────────────────  NAVEGAÇÃO DE IMAGENS
func _show_current_img() -> void:
	tex_preview.texture = _photos[_img_idx] if _photos.size() else null
	_update_img_nav_buttons()
	emit_signal("images_changed", _img_idx + 1, _photos.size())

func _on_prev_img() -> void:
	if _photos.size() > 1:
		_img_idx = wrapi(_img_idx - 1, 0, _photos.size())
		_show_current_img()

func _on_next_img() -> void:
	if _photos.size() > 1:
		_img_idx = wrapi(_img_idx + 1, 0, _photos.size())
		_show_current_img()

func _update_img_nav_buttons() -> void:
	var enable: bool = _photos.size() > 1
	btn_prev_img.disabled = !enable
	btn_next_img.disabled = !enable

# ─────────────────────────────  MOBILE TOUCH SUPPORT
func _setup_mobile_touch_support() -> void:
	var is_mobile: bool = _is_mobile()
	
	if is_mobile:
		# Configurações para melhor suporte touch nos botões
		btn_prev_img.custom_minimum_size = Vector2(60, 60)
		btn_next_img.custom_minimum_size = Vector2(60, 60)
		btn_close.custom_minimum_size = Vector2(100, 60)
		
		# Garante que os botões sejam clicáveis
		btn_prev_img.disabled = false
		btn_next_img.disabled = false
		btn_close.disabled = false
		
		# Remove filtros de mouse que podem interferir com touch
		btn_prev_img.mouse_filter = Control.MOUSE_FILTER_PASS
		btn_next_img.mouse_filter = Control.MOUSE_FILTER_PASS
		btn_close.mouse_filter = Control.MOUSE_FILTER_PASS

func _is_mobile() -> bool:
	var platform: String = OS.get_name()
	return (platform == "Android") or (platform == "iOS")
