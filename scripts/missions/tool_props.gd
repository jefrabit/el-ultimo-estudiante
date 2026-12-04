class_name ToolProps
extends RefCounted
## Visual de cada herramienta del juego (GDD 6.8): cinco formas distintas, todas modelos CC0 importados y apoyadas en el piso.
## Sustitutos documentados en juego/README.md (T3b): no hay en los kits revisados un cable, disco, memoria o cargador exactos.
## "cable": anillo de Kenney Space Kit (pipe_ring); "disco": moneda plana de Kenney Prototype Kit (coin, de 1.2 cm de grueso);
## "memoria": bloque de Kenney Blaster Kit (clip-small); "cargador": base de carga de Kenney Space Kit (machine_wireless);
## "carpeta": libros de Kenney Furniture Kit (books). Cada modelo lleva el metadato "modelo" con su ruta.

const FurnitureScript := preload("res://scripts/world/furniture.gd")
const FLOOR_OFFSET := 0.6 ## el origen de una pieza de misión está 0.6 m sobre el piso (como Mission.marker_node)
const DISC_THICKNESS_M := 0.012 ## disco: 1.2 cm de grueso (la moneda del modelo se adelgaza a esa medida)
## Modelo y lado mayor de cada herramienta (m). "tumbada": el disco se apoya sobre su cara.
const TOOLS := {
	"cable": {"model": "res://assets_externos/modelos/kenney_space/pipe_ring.glb", "long_m": 0.10},
	"disco": {"model": "res://assets_externos/modelos/kenney_prototype/coin.glb", "long_m": 0.14, "tumbada": true},
	"memoria": {"model": "res://assets_externos/modelos/kenney_blaster/clip-small.glb", "long_m": 0.08},
	"cargador": {"model": "res://assets_externos/modelos/kenney_space/machine_wireless.glb", "long_m": 0.09},
	"carpeta": {"model": "res://assets_externos/modelos/furniture/books.glb", "long_m": 0.22},
}


## Nodo "Herramienta_<nombre>" con el modelo CC0 de esa herramienta, con su base sobre el piso (origen de la pieza - 0.6 m).
## Devuelve null si el nombre no es una herramienta conocida.
static func make(tool_name: String) -> Node3D:
	if not TOOLS.has(tool_name):
		return null
	var spec: Dictionary = TOOLS[tool_name]
	var root := Node3D.new()
	root.name = "Herramienta_" + tool_name
	var prop := FurnitureScript.fitted_model(String(spec["model"]), "max", float(spec["long_m"])) as Node3D
	if prop == null:
		return root
	prop.name = "Prop_" + String(spec["model"]).get_file().get_basename()
	prop.set_meta("modelo", String(spec["model"]))
	if spec.has("tumbada"):
		_lay_flat(prop)
	_settle_on_floor(prop)
	prop.position.y -= FLOOR_OFFSET
	root.add_child(prop)
	return root


## Tumba un disco: su grueso (eje X del modelo) pasa a vertical. El giro en Z lleva X a Y; _settle_on_floor lo apoya.
static func _lay_flat(prop: Node3D) -> void:
	var size: Vector3 = prop.get_meta("tamano")
	prop.scale.x *= DISC_THICKNESS_M / size.x
	prop.rotation.z = PI * 0.5


## Centra el modelo en x/z y deja su base en y = 0, midiendo la caja ya girada (no con cuentas sobre el giro).
static func _settle_on_floor(prop: Node3D) -> void:
	var box: AABB = prop.transform * FurnitureScript._model_aabb(prop)
	prop.position.x -= box.get_center().x
	prop.position.z -= box.get_center().z
	prop.position.y -= box.position.y
