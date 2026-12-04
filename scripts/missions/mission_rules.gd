class_name MissionRules
extends RefCounted
## Reglas puras de las misiones de la demo (GDD 6.8): sin nodos, para probarlas headless.

const GOAL_MIN_M := 6.0 ## distancia mínima de la marca del sigilo (8.2, paso 3)
const GOAL_MAX_M := 10.0
const GOAL_TOLERANCE_M := 0.5 ## margen al proyectar la marca sobre el navmesh

## Pool del puzzle "corrige el algoritmo". La opción 0 es siempre la correcta; se mezcla al abrir.
const CODE_PUZZLES := [
	{
		"code": "def ordenar(a):\n    n = len(a)\n    for i in range(n):\n        for j in range(n - i):  # ← aquí\n            if a[j] > a[j + 1]:\n                a[j], a[j + 1] = a[j + 1], a[j]",
		"options": ["for j in range(n - i - 1):", "for j in range(n):", "for j in range(n - i):", "for j in range(i):"],
	},
	{
		"code": "def buscar(a, x):\n    bajo, alto = 0, len(a) - 1\n    while bajo <= alto:\n        medio = bajo + alto // 2  # ← aquí\n        if a[medio] == x:\n            return medio\n        ...",
		"options": ["medio = (bajo + alto) // 2", "medio = bajo + alto // 2 + 1", "medio = alto // 2", "medio = (bajo + alto) / 3"],
	},
	{
		"code": "def sumar(a):\n    total = 0\n    for i in range(len(a) + 1):  # ← aquí\n        total += a[i]\n    return total",
		"options": ["for i in range(len(a)):", "for i in range(1, len(a)):", "for i in range(len(a) - 1):", "for i in range(len(a) + 1):"],
	},
	{
		"code": "def buscar(a, x):\n    bajo, alto = 0, len(a) - 1\n    while bajo <= alto:\n        medio = (bajo + alto) // 2\n        if x > a[medio]:\n            alto = medio  # ← aquí\n        else:\n            bajo = medio + 1\n    return -1",
		"options": ["bajo = medio + 1", "alto = medio - 1", "bajo = medio", "alto = medio + 1"],
	},
]

## Mate en una (GDD 6.8, juego del sótano): posición del tablero y sus jugadas. La opción 0 es la correcta; se baraja al abrir.
## La posición (torre a1 y rey g1 contra rey g8 y peones f7, g7, h7) se dibuja con las piezas CC0 de ChessMission.POSITION.
const CHESS_POSITION := "Blancas (naranjas): rey g1, torre a1.\nNegras (azules): rey g8, peones f7, g7 y h7.\n¿Qué jugada da mate en una?"
const CHESS_MOVES := ["Ta8#", "Ta7", "Tb1", "Rh2"]

## Pool de dígitos del problema de la pizarra: no es un código secreto, es un conocimiento de clase.
const BINARY_MIN := 16
const BINARY_MAX := 63


## Índice uniforme en [0, count). Devuelve -1 si count no es positivo.
static func pick_index(count: int, rng: RandomNumberGenerator) -> int:
	if count <= 0:
		return -1
	return rng.randi_range(0, count - 1)


## Convierte una cadena binaria ("101010") en entero. Devuelve -1 si hay caracteres no binarios.
static func binary_to_int(bits: String) -> int:
	if bits.is_empty():
		return -1
	var value := 0
	for ch in bits:
		if ch != "0" and ch != "1":
			return -1
		value = value * 2 + (1 if ch == "1" else 0)
	return value


## Problema de la pizarra: un número de 6 bits en binario y su respuesta decimal.
static func binary_round(rng: RandomNumberGenerator) -> Dictionary:
	var value := rng.randi_range(BINARY_MIN, BINARY_MAX)
	var bits := String.num_int64(value, 2).pad_zeros(6)
	return {"bits": bits, "answer": value}


## Compara la respuesta escrita con la del problema. Ignora espacios; texto no numérico = incorrecto.
static func binary_answer_ok(round_data: Dictionary, text: String) -> bool:
	var clean := text.strip_edges()
	if not clean.is_valid_int():
		return false
	return clean.to_int() == int(round_data["answer"])


## Puzzle de código: elige un fragmento del pool y baraja sus opciones.
## Devuelve {"code", "options", "correct"} donde "correct" es el índice de la opción correcta tras barajar.
static func make_round(rng: RandomNumberGenerator) -> Dictionary:
	var puzzle: Dictionary = CODE_PUZZLES[pick_index(CODE_PUZZLES.size(), rng)]
	return shuffled_round(String(puzzle["code"]), puzzle["options"], rng)


## Ronda de mate en una (GDD 6.8): el enunciado y las jugadas barajadas; la correcta es CHESS_MOVES[0].
static func chess_round(rng: RandomNumberGenerator) -> Dictionary:
	return shuffled_round(CHESS_POSITION, CHESS_MOVES, rng)


## Baraja las opciones (la de índice 0 de source es la correcta) y devuelve {"code", "options", "correct"}.
static func shuffled_round(code: String, source: Array, rng: RandomNumberGenerator) -> Dictionary:
	var order: Array[int] = []
	for i in source.size():
		order.append(i)
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := order[i]
		order[i] = order[j]
		order[j] = tmp
	var options: Array[String] = []
	var correct := -1
	for pos in order.size():
		options.append(String(source[order[pos]]))
		if order[pos] == 0:
			correct = pos
	return {"code": code, "options": options, "correct": correct}


## Respuesta de opción múltiple: true solo para el índice correcto de la ronda.
static func answer_correct(round_data: Dictionary, index: int) -> bool:
	var options: Array = round_data["options"]
	if index < 0 or index >= options.size():
		return false
	return index == int(round_data["correct"])


## Desplazamiento horizontal de la marca del sigilo: largo entre GOAL_MIN_M y GOAL_MAX_M.
static func goal_offset(rng: RandomNumberGenerator) -> Vector3:
	var length := rng.randf_range(GOAL_MIN_M, GOAL_MAX_M)
	var angle := rng.randf_range(0.0, TAU)
	return Vector3(cos(angle), 0.0, sin(angle)) * length


## true si la marca queda a 6-10 m del estudiante (distancia horizontal, con margen de proyección).
static func goal_distance_ok(origin: Vector3, goal: Vector3) -> bool:
	var d := Vector2(goal.x - origin.x, goal.z - origin.z).length()
	return d >= GOAL_MIN_M - GOAL_TOLERANCE_M and d <= GOAL_MAX_M + GOAL_TOLERANCE_M


static func flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
