class_name CircuitMission
extends Mission
## Académico (GDD 6.8, 8.2 paso 5; mobiliario-y-misiones S4.5): el circuito de la pizarra del Aula 01. Tres interruptores de
## entrada (A, B, C) se ponen con E; E en la salida la confirma. Si la salida es 1 el paso se completa. Si no, pierde 10 min de
## juego, acerca al fantasma y suena el error (igual que el puzle del laboratorio). Se puede reintentar.
## Piezas: 0 a 2 son las entradas A, B y C; 3 es la salida. La fórmula está en el mundo (LogicCircuit.SCHEMA, en la pizarra).

const INPUT_COUNT := 3
const SALIDA := 3 ## índice de la pieza de la salida
const OFF_COLOR := Color(0.55, 0.12, 0.12)
const ON_COLOR := Color(0.2, 1.0, 0.35)
const SALIDA_COLOR := Color(0.9, 0.9, 0.9)

var _inputs: Array[int] = [0, 0, 0]


## Crea las tres entradas y la salida en posiciones crudas (se proyectan a caminables, como las demás piezas).
func build_circuit(input_raw: Array, output_raw: Vector3) -> void:
	for i in INPUT_COUNT:
		make_point("[E] Poner la entrada %s" % LogicCircuit.INPUT_NAMES[i], input_raw[i], i, OFF_COLOR)
	make_point("[E] Confirmar la salida S del circuito", output_raw, SALIDA, SALIDA_COLOR)
	_paint_inputs()
	_show_progress()


## Cambia una entrada (0 = A, 1 = B, 2 = C). Devuelve false si no es la misión actual o el índice no es una entrada.
func toggle_input(index: int) -> bool:
	if not is_current() or index < 0 or index >= INPUT_COUNT:
		return false
	_inputs[index] = 1 - _inputs[index]
	_paint_inputs()
	_show_progress()
	return true


## Estado de las entradas (A, B, C), cada una 0 o 1.
func inputs() -> Array:
	return _inputs.duplicate()


func intro() -> void:
	line("Circuito de la pizarra: pon las entradas (E) y confirma la salida (E).")


## Confirma la salida. Devuelve true si S = 1 y el paso se completó; un error cuesta 10 min y acerca al fantasma.
func confirm() -> bool:
	if not is_current():
		return false
	if LogicCircuit.solved(_inputs):
		result("Salida S = 1: el circuito funciona.", true)
		complete()
		return true
	Game.add_lost_minutes(PuzzleMission.WRONG_PENALTY_MIN)
	if ghost != null:
		ghost.pull_toward_student()
	result("Salida S = 0: pierdes 10 min.", false)
	return false


## Hook de las piezas (Mission.make_point): una entrada cambia de estado; la salida confirma.
func _on_part_used(_p_student: Student, index: int) -> void:
	if index == SALIDA:
		confirm()
	else:
		toggle_input(index)


func _paint_inputs() -> void:
	for i in INPUT_COUNT:
		if i < parts.size():
			paint(parts[i], ON_COLOR if _inputs[i] == 1 else OFF_COLOR)


func _show_progress() -> void:
	line("Circuito: A=%d B=%d C=%d · confirma la salida (E)" % [_inputs[0], _inputs[1], _inputs[2]])
