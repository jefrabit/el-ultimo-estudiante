extends RefCounted
## Catálogo de las misiones opcionales (GDD 6.8; mobiliario-y-misiones T5): 2 en cada piso del 1 al 4 y ninguna en el sótano
## (GDD 8: "4 pisos y un subsuelo"). No son pasos de la ruta: no cambian la salida ni la llave final, y no bloquean nada.
## Cada una da una PISTA para la ruta (un método, el orden del código, un circuito de ejemplo, una regla del fantasma) y usa un
## tipo de reto distinto del GDD 6.8: búsqueda con linterna, sigilo, binario, programa, ruta de tiempo y búsqueda.
## Sin class_name: se carga con preload o load (la caché global puede no tenerla).
##
## kind: search | sneak | whiteboard | algorithm | switch. room: código de recinto del edificio real (docs/edificio/datos/recintos.json); offsets:
## desplazamientos en metros desde su centro (main.gd los resuelve con building_builder y los proyecta a caminables). search y switch
## usan un punto por desplazamiento; sneak, whiteboard y algorithm usan offsets[0] como anclaje. Dos por piso en salas reales (GDD 6.8).
## Las posiciones son las mismas que tenían las opcionales anteriores (mismo conjunto de puntos por piso, así que el mobiliario y
## los escondites no cambian). search: light (true = a oscuras no se revisa, hay que encender la linterna); algorithm: program
## (código y lo que imprime; fijo para esa opcional).
## reward: siempre {kind: "hint", text}: la pista que se muestra en el HUD y queda en el registro. Las pistas son mecánicas,
## no ubicaciones: no dan la sala de la llave final, así que valen en cualquier dificultad (GDD 6.12).
## desc: la tarea, como la muestra el registro mientras la opcional está pendiente.

const DEFS := [
	{
		"id": "opc_p1_examen_hall",
		"floor": 1,
		"kind": "search",
		"light": true,
		"title": "Examen de Algoritmos perdido",
		"desc": "Un examen de Algoritmos quedó junto al aula, en la planta baja. Revisa sus cuatro puntos con la linterna encendida (F).",
		"room": "N1-AULA02",
		"offsets": [Vector3(-1.0, 0.0, 1.6), Vector3(2.0, 0.0, 1.6), Vector3(2.6, 0.0, 2.6), Vector3(-0.9, 0.0, 3.1)],
		"reward": {"kind": "hint", "text": "Circuito del Aula 01: con A = 0, B = 0 y C = 1 la salida S vale 1 (S = (A y B) o (C y no A))."},
	},
	{
		"id": "opc_p1_sigilo_planta",
		"floor": 1,
		"kind": "sneak",
		"title": "Sigilo por el pasillo de la planta baja",
		"desc": "Llega a la marca dorada del pasillo sin que el fantasma te vea.",
		"room": "N1-HALL",
		"offsets": [Vector3(0.0, 0.0, 3.2)],
		"reward": {"kind": "hint", "text": "El código se escribe de arriba abajo: piso 3, piso 2, piso 1 y semisótano. Cada misión de la ruta deja un dígito."},
	},
	{
		"id": "opc_p2_binario_data_center",
		"floor": 2,
		"kind": "whiteboard",
		"title": "Pizarra del data center: binario",
		"desc": "Hay un problema de binario escrito en la pizarra del data center. Escribe el resultado.",
		"room": "N2-R02",
		"offsets": [Vector3(0.0, 0.0, 2.5)],
		"reward": {"kind": "hint", "text": "En el panel de breakers, los circuitos de número primo van arriba: 2 y 3 son primos, el 1 no. Por eso el patrón es 0110."},
	},
	{
		"id": "opc_p2_script_servidor",
		"floor": 2,
		"kind": "algorithm",
		"title": "Script de respaldo del servidor",
		"desc": "Un script de respaldo del servidor tiene un programa corto. Escribe lo que imprime.",
		"room": "N2-R02",
		"offsets": [Vector3(-2.5, 0.0, -2.0)],
		"program": {
			"code": "datos = [2, 7, 4, 9]\ntotal = 0\nfor d in datos:\n    if d % 2 == 0:\n        total += d\nprint(total)",
			"answer": 6,
		},
		"reward": {"kind": "hint", "text": "En un bucle cada vuelta se hace una vez y el if decide si esa vuelta suma. range(1, n + 1) incluye el n."},
	},
	{
		"id": "opc_p3_ruta_pasillo",
		"floor": 3,
		"kind": "switch",
		"title": "Circuito de emergencia del pasillo (ruta de tiempo)",
		"desc": "En el pasillo del piso 3 hay 4 interruptores de emergencia. Enciende los cuatro antes de que venzan 45 s.",
		"room": "N3-HALL",
		"offsets": [Vector3(-1.34, 0.0, -0.83), Vector3(1.66, 0.0, -1.33), Vector3(0.16, 0.0, -3.83), Vector3(3.16, 0.0, -2.33)],
		"reward": {"kind": "hint", "text": "La clave del post-it de la Sala de Trabajo tiene 3 dígitos y cambia en cada partida: el post-it está en uno de los 4 puntos."},
	},
	{
		"id": "opc_p3_estadistica",
		"floor": 3,
		"kind": "algorithm",
		"title": "Ejercicio de estadística a medias",
		"desc": "Un ejercicio de estadística quedó a medias en la pantalla del piso 3. Escribe lo que imprime el programa.",
		"room": "N3-R03",
		"camino": true, ## su camino desde el estudiante queda libre de mobiliario (main.gd _place_furniture): está en un piso alto
		"offsets": [Vector3(3.0, 0.0, -2.2)],
		"program": {
			"code": "notas = [6, 8, 4, 10]\nprint(sum(notas) // len(notas))",
			"answer": 7,
		},
		"reward": {"kind": "hint", "text": "x // y descarta el resto: 7 // 2 da 3, y a[-1] es el último elemento de una lista. Así se leen los programas de la ruta."},
	},
	{
		"id": "opc_p4_post_it",
		"floor": 4,
		"kind": "search",
		"light": false,
		"title": "Post-it en el cubículo de docentes",
		"desc": "En un cubículo de docentes hay un post-it de otro estudiante. Busca en sus cuatro rincones.",
		"room": "N4-HALL",
		"offsets": [Vector3(-4.12, 0.0, 2.06), Vector3(-4.12, 0.0, -2.44), Vector3(3.38, 0.0, -2.44), Vector3(5.38, 0.0, -1.44)],
		"reward": {"kind": "hint", "text": "En las salas de la ruta hay escondites: pulsa C junto a una pizarra o una mesa para que el fantasma no te vea."},
	},
	{
		"id": "opc_p4_sigilo_pasillo",
		"floor": 4,
		"kind": "sneak",
		"title": "Sigilo por el pasillo del piso 4",
		"desc": "Llega a la marca del pasillo del piso 4 sin que el fantasma te vea.",
		"room": "N4-HALL",
		"offsets": [Vector3(1.88, 0.0, 4.56)],
		"reward": {"kind": "hint", "text": "Cada piso tiene un reloj junto a la escalera que suena cuando el fantasma sube de tramo. A las 2:00 a. m. llega a su máxima presión."},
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


## Recompensa efectiva de una opcional: la pista (igual en todas las dificultades, GDD 6.12: no dan ubicación).
static func reward_for(def: Dictionary, _difficulty: int) -> Dictionary:
	return def["reward"]
