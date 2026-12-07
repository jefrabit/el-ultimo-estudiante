extends RefCounted
## Visual de cada tipo de mueble (T1, T6, S1, S3, S8): una fábrica por tipo que devuelve un Node3D del tamaño real.
## La disposición (furniture.gd) no sabe cómo se ve una pieza: solo pide make_piece(tipo) y usa su AABB para la colisión.
##
## Dos orígenes de visual:
##  - MODELS: modelos CC0 de Poly Haven (assets_externos/modelos/polyhaven, CATALOGO.md). Se escalan con UNA escala uniforme
##    para que su alto sea la altura objetivo del tipo. Si el ancho o el fondo resultante se aparta más de SLOT_TOL de la
##    medida de la ranura, manda el modelo: su tamaño real queda como tamaño del tipo (regla de T6).
##  - Procedural: primitivas (BoxMesh) con materiales PBR CC0 de ambientCG (assets_externos/texturas/muebles) para lo que
##    Poly Haven no trae: rack de 19", pizarra blanca, monitor de PC, teclado, mesa de laboratorio, mesas de reuniones,
##    escritorio pequeño, estantería de madera, panel de cubículo.
##
## Convenciones: origen en el centro de la base; +Z local = frente (silla: respaldo en -Z, el asiento mira a +Z).
## La AABB de cada pieza es exactamente size_of(tipo); la colisión de furniture.gd sale de esa misma AABB.

const POLY := "res://assets_externos/modelos/polyhaven/"
const TEX := "res://assets_externos/texturas/muebles/"
const SLOT_TOL := 0.15 ## desviación relativa de ancho o fondo a partir de la que manda el tamaño del modelo (T6)

## Modelos Poly Haven: [ruta relativa a POLY, alto objetivo (m), probar orientación (silla: respaldo a -Z)].
const MODELS := {
	"chair": ["SchoolChair_01/SchoolChair_01_1k.gltf", 0.88, true], ## silla escolar del aula y de oficina
	"pupitre": ["SchoolDesk_01/SchoolDesk_01_1k.gltf", 0.75, false], ## carpeta del aula
	"desk": ["metal_office_desk/metal_office_desk_1k.gltf", 0.75, false], ## escritorio de oficina y de profesor
	"armchair": ["modern_arm_chair_01/modern_arm_chair_01_1k.gltf", 0.90, true], ## sillón de reuniones y decanato
	"stool": ["metal_stool_01/metal_stool_01_1k.gltf", 0.88, false], ## taburete de laboratorio
	"bench": ["painted_wooden_bench/painted_wooden_bench_1k.gltf", 0.89, false], ## banca del hall
	"archivador": ["drawer_cabinet/drawer_cabinet_1k.gltf", 1.30, false], ## archivador de cajones
	"shelf": ["steel_frame_shelves_01/steel_frame_shelves_01_1k.gltf", 2.00, false], ## estantería metálica del depósito
	"box": ["cardboard_box_01/cardboard_box_01_1k.gltf", 0.34, false], ## caja de cartón
	"box_open": ["cardboard_box_01/cardboard_box_01_1k.gltf", 0.34, false], ## misma caja (sin variante abierta en Poly Haven)
	"laptop": ["classic_laptop/classic_laptop_1k.gltf", 0.25, false], ## portátil abierto sobre el escritorio de oficina
	"projector": ["projector_screen/projector_screen_1k.gltf", 1.80, false], ## pantalla de proyección del aula (con trípode)
}

## Piezas procedurales: tamaño real (m) como Vector3(ancho, alto, fondo).
const SIZES := {
	"table": Vector3(1.80, 0.75, 0.70), ## mesa de laboratorio, de depósito y de cubículo
	"desk_small": Vector3(1.20, 0.75, 0.60), ## escritorio pequeño (oficinas de menos de 12 m²)
	"meeting_s": Vector3(1.20, 0.75, 0.70), ## mesa de reuniones de sala pequeña
	"meeting_m": Vector3(1.80, 0.75, 0.90), ## mesa de reuniones (sala de 12-30 m²)
	"meeting_l": Vector3(2.40, 0.75, 1.00), ## mesa de reuniones (sala grande)
	"screen": Vector3(0.50, 0.40, 0.15), ## monitor de PC con su pie
	"keyboard": Vector3(0.45, 0.03, 0.15), ## teclado plano
	"bookcase": Vector3(0.90, 1.90, 0.35), ## estantería cerrada de madera
	"rack": Vector3(0.60, 2.00, 1.00), ## rack de servidores de 19": 0.60 × 1.00 m y 2.00 m
	"free_board": Vector3(1.60, 1.70, 0.06), ## pizarra blanca (siempre pegada a un muro en la disposición)
	"panel": Vector3(0.04, 1.30, 0.90), ## panel separador de cubículo
}

const COLOR_PANEL := Color(0.42, 0.48, 0.5)
const COLOR_BOARD_FRAME := Color(0.2, 0.2, 0.22)
## Relieves del frente (cajones, LEDs, marco): van dentro de la caja del tamaño real; el cuerpo tiene FRONT_M menos de fondo.
const FRONT_M := 0.012

static var _mats := {} ## materiales ya creados (clave → material)
static var _size_cache := {} ## tamaño medido de cada modelo Poly Haven


## Tipos que la fábrica sabe construir.
static func types() -> Array:
	var out: Array = SIZES.keys()
	out.append_array(MODELS.keys())
	return out


## Tamaño real del tipo (m), medido sobre la pieza construida. Vector3.ZERO si el tipo no existe.
static func size_of(type: String) -> Vector3:
	if SIZES.has(type):
		return SIZES[type]
	if not MODELS.has(type):
		return Vector3.ZERO
	if not _size_cache.has(type):
		var probe := make_piece(type)
		_size_cache[type] = probe.get_meta("tamano", Vector3.ZERO)
		probe.free()
	return _size_cache[type]


## Pieza visual del tipo, con su base en el origen y la metadata "tamano" (AABB real). Null si el tipo no existe.
static func make_piece(type: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Modelo"
	if MODELS.has(type):
		_model(root, type)
	elif SIZES.has(type):
		_procedural(root, type)
	else:
		root.free()
		return null
	root.set_meta("tamano", _bounds(root).size)
	return root


## Modelo Poly Haven: escala uniforme a la altura objetivo; orientación probada para las sillas. El modelo real manda si su
## ancho o fondo se aparta de la ranura más de SLOT_TOL (su medida queda en la metadata "tamano", que es la que usa la colisión).
static func _model(root: Node3D, type: String) -> void:
	var entry: Array = MODELS[type]
	var scene := load(POLY + str(entry[0])) as PackedScene
	if scene == null:
		push_warning("no existe el modelo %s" % str(entry[0]))
		return
	var inst := scene.instantiate() as Node3D
	root.add_child(inst)
	if bool(entry[2]) and _back_is_forward(root):
		inst.rotate_y(PI) # el respaldo queda a -Z (la silla mira a +Z, como en la disposición)
	var b := _bounds(root)
	var s: float = float(entry[1]) / maxf(b.size.y, 0.001)
	inst.scale = inst.scale * s
	var c := _bounds(root)
	root.position = Vector3(-c.get_center().x, -c.position.y, -c.get_center().z)


## true si el respaldo de la silla está a +Z: la mitad alta de sus vértices queda más adelante que su asiento.
static func _back_is_forward(root: Node3D) -> bool:
	var b := _bounds(root)
	var top := 0.0
	var top_n := 0
	var seat := 0.0
	var seat_n := 0
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var t := _chain(root, m)
		for s in m.mesh.get_surface_count():
			var verts: PackedVector3Array = m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for v in verts:
				var p := t * v
				var h := (p.y - b.position.y) / maxf(b.size.y, 0.001)
				if h > 0.6:
					top += p.z
					top_n += 1
				elif h > 0.35 and h < 0.5:
					seat += p.z
					seat_n += 1
	if top_n == 0 or seat_n == 0:
		return false
	return top / top_n > seat / seat_n


## AABB de las mallas de `root` en su marco (sin contar su propio transform), con la escala ya aplicada.
static func _bounds(root: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var part: AABB = _chain(root, m) * m.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


## Transform de `node` respecto a `root` (sin incluir el de root), recorriendo sus padres.
static func _chain(root: Node3D, node: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != root:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


## Piezas procedurales del tipo, con su tamaño real (SIZES).
static func _procedural(root: Node3D, type: String) -> void:
	match type:
		"table":
			_table(root, SIZES[type])
		"desk_small":
			_desk_small(root)
		"meeting_s", "meeting_m", "meeting_l":
			_table(root, SIZES[type])
		"screen":
			_screen(root)
		"keyboard":
			_keyboard(root)
		"bookcase":
			_bookcase(root)
		"rack":
			_rack(root)
		"free_board":
			_free_board(root)
		"panel":
			_panel(root)


## Material PBR de ambientCG (CC0) por carpeta: albedo, normal, rugosidad y, si existe, metal. Triplanar para que no se estire.
static func _pbr(id: String, span_m: float = 0.6) -> StandardMaterial3D:
	var key := "pbr_" + id
	if _mats.has(key):
		return _mats[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(TEX + id + "/" + id + "_1K-JPG_Color.jpg")
	mat.normal_enabled = true
	mat.normal_texture = load(TEX + id + "/" + id + "_1K-JPG_NormalGL.jpg")
	mat.roughness_texture = load(TEX + id + "/" + id + "_1K-JPG_Roughness.jpg")
	mat.roughness = 1.0
	if ResourceLoader.exists(TEX + id + "/" + id + "_1K-JPG_Metalness.jpg"):
		mat.metallic_texture = load(TEX + id + "/" + id + "_1K-JPG_Metalness.jpg")
		mat.metallic = 1.0
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE / span_m
	_mats[key] = mat
	return mat


## Material de color liso (piezas de caja sin textura).
static func _color(color: Color, rough: float = 0.6, emit: Color = Color.BLACK) -> StandardMaterial3D:
	var key := "c_%s_%s_%s" % [str(color), str(rough), str(emit)]
	if _mats.has(key):
		return _mats[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	if emit != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emit
		mat.emission_energy_multiplier = 1.0
	_mats[key] = mat
	return mat


## Caja sólida de tamaño `s` con su centro en `c`, con material `mat`.
static func _part(root: Node3D, s: Vector3, c: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = s
	mi.mesh = mesh
	mi.position = c
	mi.material_override = mat
	root.add_child(mi)
	return mi


## Cuerpo con relieve en el frente: ocupa todo el tamaño menos FRONT_M de fondo, centrado hacia atrás.
static func _body(root: Node3D, s: Vector3, mat: Material) -> void:
	_part(root, Vector3(s.x, s.y, s.z - FRONT_M), Vector3(0, s.y * 0.5, -FRONT_M * 0.5), mat)


## Mesa de tablero de madera (Wood050) sobre patas de metal negro (Metal029); mesas de laboratorio, depósito y reuniones.
static func _table(root: Node3D, s: Vector3) -> void:
	var wood := _pbr("Wood050", 1.2)
	var steel := _pbr("Metal029", 0.3)
	_part(root, Vector3(s.x, 0.04, s.z), Vector3(0, s.y - 0.02, 0), wood)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_part(root, Vector3(0.05, s.y - 0.04, 0.05), Vector3(sx * (s.x * 0.5 - 0.05), (s.y - 0.04) * 0.5, sz * (s.z * 0.5 - 0.05)), steel)
	_part(root, Vector3(s.x - 0.1, 0.05, 0.03), Vector3(0, s.y - 0.08, -s.z * 0.5 + 0.06), steel) # travesaño trasero


## Escritorio pequeño (oficinas de menos de 12 m²): tablero de madera y dos patas-panel metálicas.
static func _desk_small(root: Node3D) -> void:
	var s := SIZES["desk_small"] as Vector3
	var wood := _pbr("Wood050", 1.2)
	var steel := _pbr("Metal009", 0.3)
	_part(root, Vector3(s.x, 0.03, s.z), Vector3(0, s.y - 0.015, 0), wood)
	for sx in [-1.0, 1.0]:
		_part(root, Vector3(0.04, s.y - 0.03, s.z - 0.04), Vector3(sx * (s.x * 0.5 - 0.02), (s.y - 0.03) * 0.5, 0), steel)


## Monitor de PC con su pie: carcasa de plástico negro (Plastic006) y cara encendida. La pantalla mira a +Z.
static func _screen(root: Node3D) -> void:
	var s := SIZES["screen"] as Vector3
	var plastic := _pbr("Plastic006", 0.5)
	_part(root, Vector3(0.20, 0.01, s.z), Vector3(0, 0.005, 0), plastic) # base
	_part(root, Vector3(0.04, 0.07, 0.03), Vector3(0, 0.045, 0), plastic) # cuello
	_part(root, Vector3(s.x, 0.32, 0.02), Vector3(0, s.y - 0.16, 0.0), plastic) # carcasa
	_part(root, Vector3(s.x - 0.04, 0.27, 0.005), Vector3(0, s.y - 0.16, 0.0525), _color(Color(0.12, 0.2, 0.3), 0.2, Color(0.15, 0.3, 0.45)))


## Teclado plano de plástico negro.
static func _keyboard(root: Node3D) -> void:
	var s := SIZES["keyboard"] as Vector3
	var plastic := _pbr("Plastic006", 0.5)
	_part(root, s, Vector3(0, s.y * 0.5, 0), plastic)
	_part(root, Vector3(s.x - 0.05, 0.005, s.z - 0.04), Vector3(0, s.y - 0.0025, 0), _color(Color(0.3, 0.32, 0.36)))


## Estantería cerrada de madera: cuerpo oscuro con cinco baldas marcadas en el frente.
static func _bookcase(root: Node3D) -> void:
	var s := SIZES["bookcase"] as Vector3
	_body(root, s, _color(Color(0.36, 0.26, 0.18)))
	for k in 5:
		var y := 0.02 + float(k) * 0.45
		_part(root, Vector3(s.x - 0.04, 0.025, FRONT_M), Vector3(0, y, s.z * 0.5 - FRONT_M * 0.5), _color(Color(0.55, 0.4, 0.27)))


## Rack de servidores de 19": carcasa de metal negro (Metal029), frente de plástico (Plastic006) con LEDs emisivos.
static func _rack(root: Node3D) -> void:
	var s := SIZES["rack"] as Vector3
	_body(root, s, _pbr("Metal029", 0.3))
	_part(root, Vector3(s.x - 0.04, s.y - 0.04, FRONT_M), Vector3(0, s.y * 0.5, s.z * 0.5 - FRONT_M * 0.5), _pbr("Plastic006", 0.5))
	for k in 10:
		var y := 0.15 + float(k) * 0.18
		_part(root, Vector3(0.02, 0.02, 0.006), Vector3(s.x * 0.5 - 0.06, y, s.z * 0.5 - 0.003), _color(Color(0.1, 0.8, 0.3), 0.3, Color(0.1, 0.8, 0.3)))
		_part(root, Vector3(s.x - 0.16, 0.012, 0.006), Vector3(-0.02, y - 0.04, s.z * 0.5 - 0.003), _color(Color(0.05, 0.05, 0.06), 0.5))


## Pizarra blanca: superficie de plástico blanco (Plastic010) con marco de metal (Metal009). El frente (+Z) es la superficie.
static func _free_board(root: Node3D) -> void:
	var s := SIZES["free_board"] as Vector3
	var white := _pbr("Plastic010", 1.0)
	var frame := _pbr("Metal009", 0.3)
	_body(root, s, white)
	_part(root, Vector3(s.x, 0.03, FRONT_M), Vector3(0, 0.015, s.z * 0.5 - FRONT_M * 0.5), frame) # marco inferior
	_part(root, Vector3(s.x, 0.03, FRONT_M), Vector3(0, s.y - 0.015, s.z * 0.5 - FRONT_M * 0.5), frame) # marco superior
	_part(root, Vector3(0.03, s.y, FRONT_M), Vector3(-s.x * 0.5 + 0.015, s.y * 0.5, s.z * 0.5 - FRONT_M * 0.5), frame) # marco izquierdo
	_part(root, Vector3(0.03, s.y, FRONT_M), Vector3(s.x * 0.5 - 0.015, s.y * 0.5, s.z * 0.5 - FRONT_M * 0.5), frame) # marco derecho


## Panel separador de cubículo: placa gris de 1.30 m de alto.
static func _panel(root: Node3D) -> void:
	var s := SIZES["panel"] as Vector3
	_part(root, s, Vector3(0, s.y * 0.5, 0), _color(COLOR_PANEL))
