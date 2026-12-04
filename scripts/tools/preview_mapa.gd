@tool
extends Node3D
## Previsualización solo para el editor: marca el spawn y los puntos de la demo sobre el mapa.
## No se usa en el juego. Los marcadores no se guardan en la escena (no tienen owner).

const MAIN := preload("res://scripts/main.gd")


func _ready() -> void:
	if not Engine.is_editor_hint():
		return
	_add_marker("SPAWN", MAIN.SPAWN_ROOM, Color.GREEN)
	for entry in MAIN.DEMO_POINTS:
		_add_marker(entry[0], Vector3(entry[2], entry[3], entry[4]), Color.ORANGE)


func _add_marker(label_text: String, pos: Vector3, color: Color) -> void:
	var root := Node3D.new()
	root.name = "Preview_" + label_text
	root.position = pos
	add_child(root)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sphere := SphereMesh.new()
	sphere.radius = 0.25
	sphere.height = 0.5
	sphere.material = mat
	var mesh := MeshInstance3D.new()
	mesh.mesh = sphere
	root.add_child(mesh)

	var lbl := Label3D.new()
	lbl.text = label_text
	lbl.position = Vector3(0, 0.6, 0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.font_size = 48
	lbl.pixel_size = 0.01
	root.add_child(lbl)
