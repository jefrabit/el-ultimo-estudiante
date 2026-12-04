class_name LogicCircuit
extends RefCounted
## Circuito de la pizarra del Aula 01 (mobiliario-y-misiones S4.5; GDD 6.8 académico, 8.2 paso 5). Regla pura, sin nodos.
## Tres interruptores de entrada A, B y C (1 = arriba). La salida es S = (A y B) o (C y no A). Con las tres entradas abajo, S = 0:
## el primer intento no resuelve nada. La fórmula está escrita en la pizarra (SCHEMA), que es la pista del jugador.

const SCHEMA := "CIRCUITO DE LA PIZARRA\nS = (A y B) o (C y no A)\nA, B, C: interruptores de entrada (arriba = 1)\nPon S en 1 y confirma en la salida."
const INPUT_NAMES := ["A", "B", "C"]


## Salida del circuito para las tres entradas (0 o 1).
static func output(a: int, b: int, c: int) -> int:
	var and_ab := a == 1 and b == 1
	var c_and_not_a := c == 1 and a == 0
	return 1 if (and_ab or c_and_not_a) else 0


## true si las entradas (A, B, C; cada una 0 o 1) dan salida 1. Una lista de otro tamaño nunca resuelve el circuito.
static func solved(inputs: Array) -> bool:
	if inputs.size() != INPUT_NAMES.size():
		return false
	return output(int(inputs[0]), int(inputs[1]), int(inputs[2])) == 1
