extends Node
## Diagnóstico (T1): tamaño final (m, AABB mundial) de cada modelo de mobiliario tras la escala real de
## furniture.gd (place_prop, la misma ruta que usa el juego). Sin uso en el juego.

const FURNITURE := "res://scripts/world/furniture.gd"
const KEYS := ["desk", "chair", "table", "screen", "keyboard", "bookcase", "shelf", "box", "box_open"]


func _ready() -> void:
	var script := load(FURNITURE) as GDScript
	var holder := Node3D.new()
	add_child(holder)
	for key in KEYS:
		var body := script.call("place_prop", holder, key, Vector3.ZERO, 0.0, "Diag_%s" % key) as Node3D
		if body == null:
			print("MODELO %s: no existe" % key)
			continue
		var box := AABB()
		var first := true
		for mi in body.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			var part: AABB = m.global_transform * m.get_aabb()
			box = part if first else box.merge(part)
			first = false
		print("MODELO %s: ancho_x %.3f alto_y %.3f fondo_z %.3f" % [key, box.size.x, box.size.y, box.size.z])
	get_tree().quit(0)
