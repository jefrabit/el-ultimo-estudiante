extends Node
## Prueba de la vista del teléfono en primera persona (S3, GDD 6.3 y 6.13).
## Ejecutar: godot --headless res://scenes/tests/test_phone_view.tscn

var _failures := 0


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	var student := _build_student()
	add_child(student)
	for i in 5:
		await get_tree().process_frame

	var phone: Phone = student.get_node("Phone")
	var camera: Camera3D = student.get_node("Head/Camera")
	var view: Node3D = camera.get_node_or_null("PhoneView") as Node3D

	_check(view != null and view.visible, "la vista del teléfono existe bajo la cámara y es visible")
	_check(_text(view).contains("100 %"), "la pantalla muestra la batería (%s)" % _text(view))
	_check(_text(view).contains(Game.clock_text()), "la pantalla muestra la hora de Game.clock_text()")
	_check(_labels_use_project_font(view), "los textos del teléfono usan la fuente del proyecto (Kenney Future Narrow)")

	phone.set_value(15.0)
	_check(_text(view).contains("15 %"), "con 15 %% la pantalla muestra 15 (%s)" % _text(view))
	_check(_call_bool(view, "is_battery_low"), "con 15 % la batería se marca como baja")

	phone.set_value(0.0)
	_check(view != null and not _call_bool(view, "is_screen_on"), "con batería en 0 la pantalla está apagada")

	# Tab (phone_raise): debe existir en InputMap y mover el teléfono.
	_check(InputMap.has_action("phone_raise"), "la acción phone_raise está registrada")
	phone.set_value(Phone.MAX)
	await _wait_frames(40)
	var rest_position: Vector3 = view.position if view != null else Vector3.ZERO
	student._unhandled_input(_tab_event(true))
	await _wait_frames(40)
	var raised_position: Vector3 = view.position if view != null else Vector3.ZERO
	_check(rest_position.distance_to(raised_position) > 0.05, "Tab levanta el teléfono hacia el centro de la vista (%s -> %s)" % [str(rest_position), str(raised_position)])
	student._unhandled_input(_tab_event(true))
	await _wait_frames(40)
	var lowered_position: Vector3 = view.position if view != null else Vector3.ZERO
	_check(view != null and lowered_position.distance_to(rest_position) < 0.01, "un segundo Tab baja el teléfono a su posición")

	# Con los paneles de misión abiertos (input_locked), Tab no hace nada.
	student.input_locked = true
	student._unhandled_input(_tab_event(true))
	await _wait_frames(40)
	_check(view != null and view.position.distance_to(rest_position) < 0.01, "con input_locked, Tab no mueve el teléfono")
	student.input_locked = false

	# Preservar: la linterna sigue en $Head/Camera/Flashlight y se enciende con F.
	var flashlight: SpotLight3D = student.get_node("Head/Camera/Flashlight")
	_check(not flashlight.visible, "la linterna empieza apagada")
	phone.set_value(Phone.MAX)
	student._unhandled_input(_key_event(KEY_F))
	_check(flashlight.visible and phone.flashlight_on, "F enciende la linterna del teléfono")

	student.queue_free()
	print("RESULTADO: %s" % ("OK" if _failures == 0 else "%d FALLOS" % _failures))
	get_tree().quit(0 if _failures == 0 else 1)


func _wait_frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _check(ok: bool, message: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", message])
	if not ok:
		_failures += 1


## Cuatro textos Label3D en la vista, todos con la fuente Kenney Future Narrow del proyecto.
func _labels_use_project_font(view: Node) -> bool:
	if view == null:
		return false
	var labels := view.find_children("*", "Label3D", true, false)
	if labels.size() != 4:
		return false
	for node in labels:
		var font := (node as Label3D).font
		if font == null or font.resource_path != "res://assets_externos/fuentes/Kenney Future Narrow.ttf":
			return false
	return true


func _text(view: Node) -> String:
	if view == null or not view.has_method("screen_text"):
		return ""
	return str(view.call("screen_text"))


func _call_bool(view: Node, method: String) -> bool:
	if view == null or not view.has_method(method):
		return false
	return bool(view.call(method))


func _tab_event(pressed: bool) -> InputEventKey:
	return _key_event(KEY_TAB, pressed)


func _key_event(keycode: Key, pressed := true) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	ev.keycode = keycode
	ev.pressed = pressed
	return ev


## Copia de main.gd `_build_student()`: el estudiante se construye igual que en la partida.
func _build_student() -> Student:
	var body := Student.new()
	body.name = "Student"
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	col.shape = capsule
	body.add_child(col)

	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 1.6, 0)
	body.add_child(head)

	var cam := Camera3D.new()
	cam.name = "Camera"
	head.add_child(cam)

	var light := SpotLight3D.new()
	light.name = "Flashlight"
	light.spot_range = 14.0
	light.spot_angle = 30.0
	light.light_energy = 3.0
	cam.add_child(light)

	var phone := Phone.new()
	phone.name = "Phone"
	body.add_child(phone)
	return body
