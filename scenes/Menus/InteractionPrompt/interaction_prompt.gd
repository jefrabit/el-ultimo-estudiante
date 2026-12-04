extends Control
class_name InteractionPrompt

@onready var interaction_label: Label = %InteractionLabel
@onready var key_label: Label = %KeyLabel
@onready var interaction_icon: TextureRect = %InteractionIcon

var _blink_timer: float = 0.0
const BLINK_SPEED: float = 1.5

# Sinal para quando o botão de interação é pressionado
signal interaction_pressed()

func _ready() -> void:
	# Inicia invisível
	visible = false
	# Configura as labels
	interaction_label.text = "Interagir"
	key_label.text = "E"
	
	# Configura a cor da tecla E para destacar
	key_label.add_theme_color_override("font_color", Color.YELLOW)
	
	# Configurações para melhor suporte touch
	_setup_mobile_touch_support()
	
	# Configura visibilidade baseada na plataforma
	_setup_visibility()
	
	# Configura para processar eventos mesmo quando o jogo está pausado
	# (após todas as inicializações para evitar erro de is_inside_tree)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if visible:
		# Animação de piscar mais suave
		_blink_timer += delta * BLINK_SPEED
		var alpha: float = (sin(_blink_timer) + 1.0) * 0.5  # 0.0 a 1.0
		modulate.a = 0.7 + (alpha * 0.3)  # Varia entre 0.7 e 1.0

func show_prompt() -> void:
	var is_mobile: bool = _is_mobile()
	
	# No mobile, não mostra o prompt (usa o botão dedicado)
	if is_mobile:
		return
	
	visible = true
	_blink_timer = 0.0

func hide_prompt() -> void:
	visible = false

func _setup_mobile_touch_support() -> void:
	var is_mobile: bool = _is_mobile()
	
	if is_mobile:
		# Aumenta o tamanho do prompt para melhor toque
		custom_minimum_size = Vector2(250, 100)
		
		# Garante que seja clicável
		mouse_filter = Control.MOUSE_FILTER_PASS
		
		# Remove focus para evitar caixinha vermelha
		focus_mode = Control.FOCUS_NONE
		
		# Aumenta o tamanho das fontes para mobile
		interaction_label.add_theme_font_size_override("font_size", 20)
		key_label.add_theme_font_size_override("font_size", 24)

func _setup_visibility() -> void:
	var is_mobile: bool = _is_mobile()
	
	# No mobile, o InteractionPrompt não deve aparecer
	# pois temos o botão dedicado de interação
	if is_mobile:
		# Força o prompt a ficar sempre invisível no mobile
		visible = false
		# Desabilita completamente no mobile
		set_process(false)
		set_physics_process(false)

func _gui_input(event: InputEvent) -> void:
	var is_mobile: bool = _is_mobile()
	
	if is_mobile and visible:
		# Em mobile, detecta toque no prompt
		if event is InputEventScreenTouch:
			if event.pressed:
				emit_signal("interaction_pressed")
		elif event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				emit_signal("interaction_pressed")

func _is_mobile() -> bool:
	var platform: String = OS.get_name()
	return (platform == "Android") or (platform == "iOS")
