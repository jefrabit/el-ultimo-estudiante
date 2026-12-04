extends Control
class_name MenuBase

var isOpen: bool = false

func open() -> void:
	visible = true
	isOpen  = true

func close() -> void:
	visible = false
	isOpen  = false
