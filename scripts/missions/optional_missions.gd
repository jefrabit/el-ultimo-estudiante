extends RefCounted
## Catálogo de las misiones opcionales (GDD 6.8, decisión S4 "2 por piso"): 2 en cada piso del 1 al 4 y ninguna en el sótano
## (GDD 8: "4 pisos y un subsuelo"; el sótano tiene la búsqueda con linterna de la ruta). No son pasos de la ruta: no cambian la salida
## ni la llave final. Cada una reutiliza un tipo de misión existente con su contenido y su posición.
## Sin class_name: se carga con preload o load (la caché global puede no tenerla).
##
## kind: search | sneak | puzzle | whiteboard | switch. points: posiciones crudas en el piso del catálogo (main.gd las proyecta a
## caminables). search y switch usan una posición por punto; sneak, puzzle y whiteboard usan points[0] como anclaje.
## reward: battery (amount, en %), diary (page: clave de NARRATIVA.DIARY_PAGES) o clue (el piso de la llave final, según la
## semilla). En Pesadilla, clue se cambia por diary (GDD 6.12: no hay pista de ubicación en Pesadilla): ver reward_for.
## Las pistas (clue) son el texto que muestra el registro mientras la misión está pendiente.

## Dificultad Pesadilla = Game.Difficulty.PESADILLA (NOVATO 0, NORMAL 1, PESADILLA 2). Un número para no referenciar Game desde aquí.
const PESADILLA := 2
const PESADILLA_PAGE := "pesadilla" ## página de diario que sustituye al dato de la llave final en Pesadilla (sin ubicación)

const DEFS := [
	{
		"id": "opc_p1_examen_hall",
		"floor": 1,
		"kind": "search",
		"title": "Examen de Algoritmos perdido",
		"clue": "Un examen de Algoritmos quedó junto al aula, en el lado oeste de la planta baja. Revisa sus cuatro puntos.",
		"points": [Vector3(-5.29, 0.0, 2.6), Vector3(-5.55, 0.0, 1.48), Vector3(-4.0, 0.0, 2.5), Vector3(-2.0, 0.0, 3.2)],
		"reward": {"kind": "diary", "page": "examen"},
	},
	{
		"id": "opc_p1_sigilo_planta",
		"floor": 1,
		"kind": "sneak",
		"title": "Sigilo por el pasillo de la planta baja",
		"clue": "Llega a la marca dorada del pasillo sin que el fantasma te vea.",
		"points": [Vector3(2.8, 0.0, -1.5)],
		"reward": {"kind": "battery", "amount": 25.0},
	},
	{
		"id": "opc_p2_binario_data_center",
		"floor": 2,
		"kind": "whiteboard",
		"title": "Pizarra del data center: binario",
		"clue": "Hay un problema de binario escrito en la pizarra del data center. Escribe el resultado.",
		"points": [Vector3(1.4, 2.94, 14.8)],
		"reward": {"kind": "clue"},
	},
	{
		"id": "opc_p2_script_servidor",
		"floor": 2,
		"kind": "puzzle",
		"title": "Script de respaldo del servidor",
		"clue": "Un script de respaldo del servidor tiene un error. Corrige la línea marcada.",
		"points": [Vector3(-2.8, 2.94, 14.3)],
		"reward": {"kind": "battery", "amount": 20.0},
	},
	{
		"id": "opc_p3_carpeta_notas",
		"floor": 3,
		"kind": "search",
		"title": "Carpeta de notas olvidada",
		"clue": "Una carpeta con notas de otro grupo quedó junto al laboratorio. Revisa sus cuatro puntos.",
		"points": [Vector3(17.5, 6.74, -5.5), Vector3(18.5, 6.74, -5.5), Vector3(17.5, 6.74, -3.5), Vector3(18.0, 6.74, -4.5)],
		"reward": {"kind": "diary", "page": "estudio"},
	},
	{
		"id": "opc_p3_estadistica",
		"floor": 3,
		"kind": "puzzle",
		"title": "Ejercicio de estadística a medias",
		"clue": "Un ejercicio de estadística quedó a medias en la pantalla del piso 3. Termina la cuenta.",
		"points": [Vector3(17.5, 6.74, 20.0)],
		"reward": {"kind": "battery", "amount": 20.0},
	},
	{
		"id": "opc_p4_post_it",
		"floor": 4,
		"kind": "search",
		"title": "Post-it en el cubículo de docentes",
		"clue": "En un cubículo de docentes hay un post-it de otro estudiante. Busca en sus cuatro rincones.",
		"points": [Vector3(-0.5, 21.9, 4.5), Vector3(2.5, 21.9, 4.5), Vector3(2.5, 21.9, 6.5), Vector3(-1.0, 21.9, 6.6)],
		"reward": {"kind": "diary", "page": "cubiculo"},
	},
	{
		"id": "opc_p4_binario",
		"floor": 4,
		"kind": "whiteboard",
		"title": "Pizarra del cubículo: binario",
		"clue": "Alguien dejó un problema de binario en la pizarra del cubículo. Escribe la respuesta.",
		"points": [Vector3(0.0, 21.9, 16.0)],
		"reward": {"kind": "clue"},
	},
]


## Definición de la misión opcional con ese id; diccionario vacío si no existe.
static func find(id: String) -> Dictionary:
	for d in DEFS:
		if String(d["id"]) == id:
			return d
	return {}


## Ids de todas las misiones opcionales, en orden de catálogo.
static func ids() -> Array:
	var out: Array = []
	for d in DEFS:
		out.append(String(d["id"]))
	return out


## Recompensa efectiva de una opcional en la dificultad dada: en Pesadilla, el dato de la llave final pasa a ser una
## página de diario (GDD 6.12). Las demás recompensas no cambian.
static func reward_for(def: Dictionary, difficulty: int) -> Dictionary:
	var reward: Dictionary = def["reward"]
	if String(reward["kind"]) == "clue" and difficulty == PESADILLA:
		return {"kind": "diary", "page": PESADILLA_PAGE}
	return reward
