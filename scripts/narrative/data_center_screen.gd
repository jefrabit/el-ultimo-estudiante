extends Interactable
## Pantalla del data center (GDD 6.12, Normal): su cara muestra la pista de la llave final (el piso) y con E se lee en el
## panel de lectura, como una nota. No es una pieza de la ruta. En Novato la pista va en el teléfono y en Pesadilla no hay
## pista en pantalla, así que la cara queda vacía y la lectura dice que la pantalla está en espera.

signal read_requested(screen: Node)

const NARRATIVA := preload("res://scripts/narrative/narrative_data.gd")
const GROUP := "data_center_screens" ## las pruebas y main.gd encuentran las pantallas por este grupo
const LABEL_PIXEL_M := 0.0025 ## tamaño de un píxel del texto (m)
const LABEL_WIDTH_PX := 200.0 ## ancho del texto: 200 píxeles × 0.0025 m = 0.5 m, dentro del monitor

var note_title := "" ## título de la lectura (el HUD lo muestra como en una nota)
var note_body := "" ## texto de la lectura: la pista en Normal, o la pantalla en espera
var label: Label3D ## la cara de la pantalla con la pista


func _init() -> void:
	prompt = "[E] Leer la pantalla"
	collision_layer = 1
	add_to_group(GROUP)


## Crea la cara de texto en `front_offset` (local a la pantalla, delante de su superficie) y la pone al día.
func setup_face(front_offset: Vector3) -> void:
	label = Label3D.new()
	label.name = "Pista"
	label.pixel_size = LABEL_PIXEL_M
	label.width = LABEL_WIDTH_PX
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.font_size = 40
	label.modulate = Color(0.55, 1.0, 0.65)
	label.shaded = false
	label.outline_size = 0
	label.position = front_offset
	add_child(label)
	refresh()


## Texto de la cara y de la lectura según la dificultad y si la llave final ya está en el inventario.
func refresh() -> void:
	var clue := ""
	if not Game.has_key(Game.FINAL_KEY):
		clue = NARRATIVA.data_center_clue(Game.difficulty)
	note_title = NARRATIVA.SCREEN_TITLE
	note_body = clue if clue != "" else NARRATIVA.SCREEN_IDLE
	if label != null:
		label.text = clue
		label.visible = clue != ""


## Leer la pantalla: el HUD abre el panel con su título y su texto.
func interact(_student: Student) -> void:
	refresh()
	read_requested.emit(self)
