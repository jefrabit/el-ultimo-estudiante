extends Node
## Minijuegos emergentes (jugabilidad-pisos-3-4): cada uno se resuelve, llama a su callback,
## libera al estudiante y se cierra; Esc cierra sin completar; un error no completa.

class FakeStudent:
	extends Node3D
	var input_locked := false
	var dying := false

var _fails := 0


func _check(ok: bool, msg: String) -> void:
	print(("ok - " if ok else "FAIL - ") + msg)
	if not ok:
		_fails += 1


func _ready() -> void:
	var student := FakeStudent.new()
	add_child(student)
	await get_tree().process_frame # la raíz termina de armarse antes de abrir ventanas
	for kind in ["binario", "depurar", "terminal", "cables"]:
		await _solve(student, kind)
	await _esc_closes(student)
	await _wrong_does_not_win(student)
	print("RESULTADO: OK" if _fails == 0 else "RESULTADO: FALLO (%d)" % _fails)
	get_tree().quit(0 if _fails == 0 else 1)


func _solve(student: FakeStudent, kind: String) -> void:
	var done := [false]
	var popup := MinigamePopup.open(student, kind, func(): done[0] = true)
	await get_tree().process_frame
	_check(student.input_locked, "%s: el estudiante queda sin control mientras la ventana está abierta" % kind)
	match kind:
		"binario":
			for i in 8:
				popup._bits[i].button_pressed = (popup._target >> (7 - i)) & 1 == 1
		"depurar":
			popup._order = range(MinigamePopup.PARSONS_LINES.size())
			popup._depurar_run()
		"terminal":
			for b in popup._word_buttons:
				if b.text == popup._password:
					b.pressed.emit()
		"cables":
			for i in MinigamePopup.CABLES.size():
				popup._cable_left(i)
				var idx: int = popup._right_order.find(i)
				popup._right_buttons[idx].pressed.emit()
	await get_tree().create_timer(MinigamePopup.SUCCESS_DELAY_S + 0.3).timeout
	_check(done[0], "%s: resolverlo completa el paso" % kind)
	_check(not student.input_locked, "%s: al terminar el estudiante recupera el control" % kind)
	_check(not is_instance_valid(popup) or popup.is_queued_for_deletion(), "%s: la ventana se cierra" % kind)


func _esc_closes(student: FakeStudent) -> void:
	var done := [false]
	var popup := MinigamePopup.open(student, "binario", func(): done[0] = true)
	await get_tree().process_frame
	popup._close()
	await get_tree().process_frame
	_check(not done[0] and not student.input_locked, "Esc/Cerrar sale sin completar y devuelve el control")


func _wrong_does_not_win(student: FakeStudent) -> void:
	var done := [false]
	var popup := MinigamePopup.open(student, "depurar", func(): done[0] = true)
	await get_tree().process_frame
	popup._depurar_run() # orden mezclado: falla
	await get_tree().create_timer(1.0).timeout
	_check(not done[0] and popup._status.text.contains("Error"), "depurar: un orden incorrecto marca error y no completa")
	popup._close()
	await get_tree().process_frame
