extends RefCounted
## Textos de la historia "Falta un dato" (GDD 7, 9.2) como datos: intro, notas legibles por piso, finales y muerte.
## Sin nodos: main.gd, menu.gd y hud.gd leen estas constantes. Se cargan con preload para no depender de class_name.

const NOTE_GROUP := "notas" ## grupo de las notas en el árbol (las busca main.gd y las pruebas)
const CLUE_NOTE_ID := "nota_piso3_estudio" ## nota de la Sala de Trabajo para estudiantes (piso 3): en Pesadilla lleva la pista de la llave (GDD 6.12)

## Páginas de diario que dan las misiones opcionales (GDD 6.8, 7): clave = reward.page del catálogo; se leen en el registro del teléfono.
const DIARY_PAGES := {
	"examen": "Examen de Algoritmos (parcial). Al margen, con letra apretada: «Si me quedo hasta tarde es por el dato. Sé dónde lo dejé, pero no quiero bajar sin luz.»",
	"estudio": "Diario de un estudiante, página 3: «El dato no aparece en ningún registro del data center. Quizá esté en el piso de arriba, donde empezó todo.»",
	"pesadilla": "Página suelta de un cuaderno: «Lo escondí donde nadie mira dos veces. Si lo buscas, busca por partes y no te fíes de la primera pista que te den.»",
	"cubiculo": "Post-it de un docente: «Si ves a un estudiante con una carpeta azul en el piso 4, dile que no se quede hasta tarde. Yo tampoco pensé que fuera a pasar.»",
}

## Intro tras pulsar Jugar (GDD 7): humor universitario al principio, inquietud al final.
const INTRO := [
	"Son las 10:00 p. m. Te quedaste en la EPIS de la UNA Puno a terminar el proyecto de la materia, como siempre.",
	"La entrega es a las 8:00 a. m. El grupo de WhatsApp ya preguntó tres veces por el dato que falta. Nadie lo tiene. Tú tampoco.",
	"Al rato, las luces del pasillo empiezan a fallar. La puerta principal no abre. Seguro es un problema del sistema de acceso.",
	"Desde algún piso sube una voz, despacio, casi amable: «Vuelvo en 5 minutos».",
	"Reúne las piezas de tu proyecto, encuentra el dato que falta y sal por la puerta principal antes de las 3:00 a. m. Algo más te está buscando.",
]

const ENDING_VICTORY_TITLE := "¡Escapaste!"
const ENDING_VICTORY := "Cruzas la puerta principal con la llave en la mano. Afuera ya amanece sobre el campus. En el piso 3, la Sala de Trabajo para estudiantes sigue cerrada desde dentro."
const ENDING_DEFEAT_TITLE := "Son las 3:00 a. m."
const ENDING_DEFEAT := "Sigues dentro cuando el reloj marca la hora. En la Sala de Trabajo para estudiantes alguien busca el dato que falta. Ahora te toca a ti quedarte con él."
## Pantalla de muerte (GDD 6.10): fundido a negro y un texto corto.
const DEATH_TEXT := "Te alcanzó la voz del pasillo.\nDespiertas en la última zona segura. Te quedan menos minutos de la noche."

## Pista escrita en una nota (GDD 6.12). En Pesadilla no hay pista en el teléfono ni en el HUD: la sala de investigación
## la deja escrita en su nota. Devuelve "" si esa nota no lleva pista en la dificultad dada.
static func note_clue(note_id: String, difficulty: int) -> String:
	if note_id != CLUE_NOTE_ID or difficulty != Game.Difficulty.PESADILLA:
		return ""
	return "Al reverso, con letra apretada: «%s»" % Game.final_key_hint_for(Game.Difficulty.NOVATO)


const SCREEN_TITLE := "Pantalla del data center" ## título de la lectura de la pantalla del piso 2 (GDD 6.12, Normal)
const SCREEN_IDLE := "La pantalla está en espera. No muestra ningún dato de la llave." ## lo que se lee donde no hay pista


## Pista de la llave final en la pantalla del data center (GDD 6.12): solo en Normal, con el piso de la llave. Novato
## la lleva el teléfono; Pesadilla no da pista en pantalla (solo la nota de la sala de investigación). "" si no hay pista.
static func data_center_clue(difficulty: int) -> String:
	if difficulty != Game.Difficulty.NORMAL:
		return ""
	return Game.final_key_hint_for(Game.Difficulty.NORMAL)


## Notas de la leyenda (GDD 7), una por piso de la ruta (GDD 8.2). Cada nota se ancla a un paso de la ruta y se
## coloca junto a él con el primero de sus desplazamientos que quede en el piso y lejos de las piezas (main.gd).
## La leyenda completa se lee en las cinco notas, en el orden en que el estudiante las encuentra.
const NOTES := [
	{
		"id": "nota_piso3_estudio",
		"floor": "piso 3",
		"step": "p3_sala_estudio_llave",
		"title": "Nota en la mesa de la Sala de Trabajo para estudiantes",
		"body": "Hace dos semestres, un estudiante se quedó solo hasta tarde en esta sala para terminar un proyecto que debía entregar a las 8:00 a. m. Trabajaba con datos del data center del piso 2. En la pizarra escribió: «Falta un dato. Vuelvo en 5 minutos.»",
		"offsets": [Vector3(-1.6, 0, -1.2), Vector3(-1.6, 0, 1.2), Vector3(1.2, 0, -1.6), Vector3(-1.2, 0, 1.6)],
	},
	{
		"id": "nota_piso4_cubiculo",
		"floor": "piso 4",
		"step": "p4_secretaria_herramienta",
		"title": "Post-it en un cubículo de docentes (piso 4)",
		"body": "Bajó a buscarlo y no volvió. Al amanecer, la sala estaba cerrada desde dentro. Las piezas de su proyecto estaban repartidas en cada piso, como si las hubiera ido dejando al bajar.",
		"offsets": [Vector3(1.6, 0, -1.6), Vector3(-1.6, 0, 1.6), Vector3(1.6, 0, 1.6), Vector3(-1.6, 0, -1.6), Vector3(2.2, 0, 0), Vector3(-2.2, 0, 0)],
	},
	{
		"id": "nota_piso2_data_center",
		"floor": "piso 2",
		"step": "p2_coordinacion_herramienta",
		"title": "Hoja pegada en el data center",
		"body": "Desde entonces, cada madrugada vuelve a buscar el dato que falta. Su voz suena en los pasillos repitiendo «vuelvo en 5 minutos». Quien se acerca demasiado a la sala queda atrapado con él. El dato que falta tiene 4 dígitos, y cada misión deja uno en su pantalla o en su pizarra. Se escriben de arriba abajo por piso (piso 3, piso 2, piso 1 y semisótano), en la pizarra de la Sala de Trabajo.",
		"offsets": [Vector3(1.2, 0, 1.2), Vector3(-1.2, 0, -1.2), Vector3(1.2, 0, -1.2), Vector3(-1.2, 0, 1.2), Vector3(2.0, 0, 0), Vector3(0, 0, 2.0)],
	},
	{
		"id": "nota_piso1_aula01",
		"floor": "piso 1",
		"step": "p1_aula_herramienta",
		"title": "Recordatorio en el Aula 01",
		"body": "Grupo de WhatsApp, 2:14 a. m.: «¿Alguien tiene el dato que falta? Yo me voy a casa.» Nadie respondió. El último mensaje de ese grupo es suyo.",
		"offsets": [Vector3(1.5, 0, 1.5), Vector3(-1.5, 0, -1.5), Vector3(1.5, 0, -1.5), Vector3(-1.5, 0, 1.5), Vector3(2.0, 0, 0), Vector3(0, 0, 2.0)],
	},
	{
		"id": "nota_sotano_almacen",
		"floor": "semisótano",
		"step": "subsuelo_almacen_herramienta",
		"title": "Post-it dentro de una caja del depósito de limpieza",
		"body": "«No te quedes hasta tarde sin avisar a nadie. Yo también pensé que solo era un rato.» Debajo, con otro bolígrafo, alguien escribió: «Falta un dato».",
		"offsets": [Vector3(1.2, 0, -1.2), Vector3(-1.2, 0, 1.2), Vector3(1.5, 0, 1.5), Vector3(-1.5, 0, -1.5), Vector3(2.0, 0, 0), Vector3(0, 0, 2.0)],
	},
]
