extends Interactable
## Nota de la historia (GDD 7, 9.2): se lee con E y su texto aparece en el panel de lectura del HUD.
## No es una pieza de la ruta: no cambia Game.completed_steps ni se oculta con el paso actual.

const GROUP := "notas" ## mismo nombre que NarrativeData.NOTE_GROUP
const NARRATIVA := preload("res://scripts/narrative/narrative_data.gd") ## pista por preset dentro de la nota (GDD 6.12)

signal read_requested(note: Node)

var note_id := ""
var note_floor := ""
var note_title := ""
var note_body := ""


## Fija el contenido de la nota (texto de narrative_data.gd) y la mete en el grupo de notas.
func setup(p_id: String, p_floor: String, p_title: String, p_body: String) -> void:
	note_id = p_id
	note_floor = p_floor
	note_title = p_title
	note_body = p_body
	var clue := str(NARRATIVA.note_clue(p_id, Game.difficulty))
	if clue != "":
		note_body += "\n\n" + clue
	name = "Nota_%s" % p_id
	prompt = "[E] Leer nota"
	collision_layer = 8 ## capa 4: el rayo de interacción la ve, pero el estudiante (máscara 1|2) y el fantasma la atraviesan; una nota en el suelo no bloquea una puerta
	add_to_group(GROUP)


## Leer la nota: el HUD abre el panel con su título y su texto. El estudiante queda sin control hasta cerrarlo.
func interact(_student: Student) -> void:
	read_requested.emit(self)
