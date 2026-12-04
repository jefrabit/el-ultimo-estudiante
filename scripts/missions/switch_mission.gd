class_name SwitchMission
extends Mission
## Ruta de tiempo (GDD 6.8, 8.2 paso 4): activar los 3 interruptores en 45 s reales para encender la pantalla.
## Si vence la ventana, los interruptores se reinician. Al resolver, el HUD muestra el código (Game.secret_code).

const WINDOW_S := 45.0
const OFF_COLOR := Color(0.55, 0.12, 0.12)
const ON_COLOR := Color(0.2, 1.0, 0.35)

var puzzle: SwitchPuzzle


## Crea los interruptores en las posiciones crudas (se proyectan a caminables).
func build_switches(raw_positions: Array) -> void:
	puzzle = SwitchPuzzle.new(raw_positions.size(), WINDOW_S)
	for i in raw_positions.size():
		make_point("[E] Activar interruptor", raw_positions[i], i, OFF_COLOR)
	_paint_all()
	_show_progress()


## Pulsa el interruptor i. Devuelve el resultado de SwitchPuzzle.Result.
func press(index: int) -> int:
	if not is_current() or puzzle == null:
		return SwitchPuzzle.Result.IGNORED
	var result := puzzle.press(index)
	_paint_all()
	match result:
		SwitchPuzzle.Result.STARTED:
			say("Interruptor activado. Tienes 45 s para los tres.")
			_show_progress()
		SwitchPuzzle.Result.PROGRESS:
			_show_progress()
		SwitchPuzzle.Result.SOLVED:
			result("Los tres interruptores encendidos.", true)
			complete()
	return result


func intro() -> void:
	_show_progress()


func _on_part_used(_p_student: Student, index: int) -> void:
	press(index)


func _process(delta: float) -> void:
	if puzzle == null or not is_current() or not puzzle.is_running():
		clear_progress()
		return
	if puzzle.tick(delta):
		_paint_all()
		clear_progress()
		result("Se acabó el tiempo: los interruptores se reinician.", false)
		_show_progress()
		return
	progress(puzzle.time_left() / WINDOW_S, "Ventana de 45 s")
	_show_progress()


func _paint_all() -> void:
	for i in parts.size():
		paint(parts[i], ON_COLOR if puzzle.is_on(i) else OFF_COLOR)


func _show_progress() -> void:
	var on := 0
	for i in puzzle.count:
		if puzzle.is_on(i):
			on += 1
	if puzzle.is_running():
		line("Interruptores: %d/%d · quedan %.0f s" % [on, puzzle.count, puzzle.time_left()])
	else:
		line("Interruptores: %d/%d · activa los tres en 45 s" % [on, puzzle.count])
