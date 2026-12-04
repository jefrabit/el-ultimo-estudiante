class_name SwitchPuzzle
extends RefCounted
## Ruta de tiempo (GDD 6.8, 8.2 paso 4): activar todos los interruptores dentro de una ventana real.
## Pura y sin nodos: el tiempo se pasa con tick(delta) en segundos reales.

enum Result { IGNORED, STARTED, PROGRESS, SOLVED }

var count := 3
var window_s := 45.0
var _on: Array[bool] = []
var _time_left := 0.0
var _running := false


func _init(p_count: int = 3, p_window_s: float = 45.0) -> void:
	count = p_count
	window_s = p_window_s
	reset()


## Apaga todos los interruptores y cierra la ventana.
func reset() -> void:
	_on.clear()
	for i in count:
		_on.append(false)
	_time_left = 0.0
	_running = false


func press(index: int) -> int:
	if index < 0 or index >= count or _on[index]:
		return Result.IGNORED
	var opened := false
	if not _running:
		_running = true
		_time_left = window_s
		opened = true
	_on[index] = true
	if is_solved():
		_running = false
		return Result.SOLVED
	return Result.STARTED if opened else Result.PROGRESS


## Avanza el reloj real. Devuelve true si la ventana venció y los interruptores se reiniciaron.
func tick(delta: float) -> bool:
	if not _running:
		return false
	_time_left -= delta
	if _time_left <= 0.0:
		reset()
		return true
	return false


func is_on(index: int) -> bool:
	return index >= 0 and index < count and _on[index]


func is_solved() -> bool:
	for v in _on:
		if not v:
			return false
	return true


func is_running() -> bool:
	return _running


func time_left() -> float:
	return maxf(_time_left, 0.0)
