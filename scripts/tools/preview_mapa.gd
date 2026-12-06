@tool
extends Node3D
## Previsualización solo para el editor: marca el spawn y los puntos de la demo sobre el mapa.
## No se usa en el juego. Los marcadores no se guardan en la escena (no tienen owner).

const MAIN := preload("res://scripts/main.gd")
const BUILDER_SCRIPT := "res://scripts/world/building/building_builder.gd" ## el edificio real de la escena (T3)


func _ready() -> void:
	if not Engine.is_editor_hint():
		return
	var edificio := _find_building()
	if edificio == null:
		print("AVISO - la escena de previsualizaci\u00f3n no tiene el edificio real (building_builder.gd)")
		return
	_add_marker("SPAWN", edificio.room_center(MAIN.SPAWN_ROOM), Color.GREEN)
	for entry in MAIN.ROUTE_PLACES:
		_add_marker(entry[0], _place_of(edificio, entry[2], entry[3], entry[4]), Color.ORANGE)


## Nodo del edificio real dentro de esta escena (su script es building_builder.gd); null si no hay.
func _find_building() -> Node:
	for node in get_parent().find_children("*", "Node3D", true, false):
		var script: Script = node.get_script()
		if script != null and script.resource_path == BUILDER_SCRIPT:
			return node
	return null


## Lugar de un paso: centro del recinto o puerta del recinto, con su desplazamiento (misma regla que main.gd _place_of).
func _place_of(edificio: Node, room: String, door: String, offset: Vector3) -> Vector3:
	if door == "":
		return edificio.room_center(room) + offset
	for d in edificio.doors_of(room):
		if String(d["id"]) == door:
			return (d["centro"] as Vector3) + offset
	return edificio.room_center(room)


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
