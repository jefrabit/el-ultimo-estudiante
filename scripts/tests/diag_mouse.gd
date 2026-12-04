extends Node
func _ready() -> void:
	print("MOUSE start=%d" % Input.mouse_mode)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("MOUSE after captured=%d" % Input.mouse_mode)
	await get_tree().process_frame
	print("MOUSE next frame=%d" % Input.mouse_mode)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("MOUSE visible=%d" % Input.mouse_mode)
	get_tree().quit(0)
