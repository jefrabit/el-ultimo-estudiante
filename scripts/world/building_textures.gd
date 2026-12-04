extends RefCounted
## Texturas CC0 del edificio (T2 de odd/tasks/escala-y-assets-reales.md). Texturas de ambientCG, ver
## assets_externos/texturas/LICENSE_ambientCG_CC0.txt.
## Uso desde main.gd: instanciar el mapa y llamar BuildingTextures.apply(map) ANTES de _shade_basement,
## que oscurece las superficies emisivas del subsuelo y debe encontrar su emisión intacta.
##
## Clasificación por superficie (no por material): se suman las áreas de los triángulos según la normal de sus
## vértices. Vertical = pared; mirando arriba = piso; mirando abajo = techo. Cada superficie recibe un solo material
## de su clase, con mapeo triplanar en coordenadas de mundo para que la baldosa mida en metros reales.
## Solo se toca arquitectura: materiales con nombre de pared/piso/techo y los planos base sin nombre que emiten.
## Vidrio, metal, madera, lámparas, puertas, pizarra y el tapete quedan con su material original.

const SETS := {
	## span_m: metros reales que cubre una imagen de 1K. Tiles140 tiene 6×6 baldosas por imagen: con 3.3 m, una baldosa mide
	## 0.55 m (el medido en la captura con 3.0 m era 0.51 m; el defecto pedía leerla a 0.5-0.6 m desde los ojos, no ~1 m).
	"pared": {"dir": "res://assets_externos/texturas/paredes_pintadas/", "base": "PaintedPlaster017_1K", "span_m": 2.0},
	"piso": {"dir": "res://assets_externos/texturas/pisos_baldosas/", "base": "Tiles140_1K", "span_m": 3.3},
	"techo": {"dir": "res://assets_externos/texturas/concreto/", "base": "Concrete034_1K", "span_m": 2.0},
}
## Nombres de material del mapa que son arquitectura. Un material sin nombre con emisión es un plano base de PoliMap.
const ARCH_NAMES := ["TintaBranca", "TintaAzul", "CinzaChao", "TetoCinzaPreto", "Cinza", "Tijolos"]
## Nodos que son props aunque usen un material de arquitectura (el tapete de la galería usa TetoCinzaPreto).
const PROP_NODE_PREFIXES := ["Tapete"]
## Umbral de la normal vertical de cada triángulo (|y| ≤ 0.7 = pared; y > 0.7 = piso; y < -0.7 = techo).
const UP_THRESHOLD := 0.7


## Texturiza la arquitectura de map_root. Devuelve cuántas superficies cambiaron de material.
static func apply(map_root: Node3D) -> int:
	var cache := {}
	var changed := 0
	for node in map_root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or _is_prop_node(mi):
			continue
		# Un material_override tapa todas las superficies: solo se cambia si la malla tiene una superficie.
		if mi.material_override != null and mi.mesh.get_surface_count() != 1:
			continue
		for s in mi.mesh.get_surface_count():
			var orig := mi.get_active_material(s) as StandardMaterial3D
			if orig == null or not _is_building_material(orig):
				continue
			var kind := surface_kind(mi, s)
			if kind == "":
				continue
			var mat := _material_for(kind, orig, cache)
			if mi.material_override != null:
				mi.material_override = mat
			else:
				mi.set_surface_override_material(s, mat)
			changed += 1
	return changed


## Clase de una superficie: "pared", "piso", "techo", o "" si no tiene triángulos con normal.
static func surface_kind(mi: MeshInstance3D, s: int) -> String:
	var arr := mi.mesh.surface_get_arrays(s)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var normals = arr[Mesh.ARRAY_NORMAL]
	var idx = arr[Mesh.ARRAY_INDEX]
	if verts.is_empty() or normals == null:
		return ""
	var normal_list: PackedVector3Array = normals
	var gt := mi.global_transform
	var area := {"pared": 0.0, "piso": 0.0, "techo": 0.0}
	var count: int = idx.size() if idx != null else verts.size()
	for i in range(0, count - 2, 3):
		var ia: int = idx[i] if idx != null else i
		var ib: int = idx[i + 1] if idx != null else i + 1
		var ic: int = idx[i + 2] if idx != null else i + 2
		var wa := gt * verts[ia]
		var wb := gt * verts[ib]
		var wc := gt * verts[ic]
		var tri_area := (wb - wa).cross(wc - wa).length() * 0.5
		var n := (gt.basis * (normal_list[ia] + normal_list[ib] + normal_list[ic])).normalized()
		if n.y > UP_THRESHOLD:
			area["piso"] += tri_area
		elif n.y < -UP_THRESHOLD:
			area["techo"] += tri_area
		else:
			area["pared"] += tri_area
	var best := ""
	var best_area := 0.0
	for kind in area:
		if area[kind] > best_area:
			best = kind
			best_area = area[kind]
	return best


static func _is_prop_node(mi: MeshInstance3D) -> bool:
	for prefix in PROP_NODE_PREFIXES:
		if String(mi.name).begins_with(prefix):
			return true
	return false


## Arquitectura: opaca, con nombre de pared/piso/techo, o plano base emisivo sin nombre.
static func _is_building_material(mat: StandardMaterial3D) -> bool:
	if mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or mat.albedo_color.a < 1.0:
		return false
	return mat.resource_name in ARCH_NAMES or (mat.resource_name == "" and mat.emission_enabled)


## Material de una clase. Se reutiliza entre superficies con la misma clase, tinte, emisión y culling.
## Las paredes conservan el color del material original (azul de la pintura, ladrillo); pisos y techos van en blanco.
## La emisión de los planos base se conserva con su energía; su textura de color también va a la emisión,
## para que el brillo no tape la textura.
static func _material_for(kind: String, orig: StandardMaterial3D, cache: Dictionary) -> StandardMaterial3D:
	var tint := Color.WHITE
	if kind == "pared":
		tint = Color(orig.albedo_color.r, orig.albedo_color.g, orig.albedo_color.b, 1.0)
	var key := "%s|%s|%s|%d" % [kind, str(tint), str(orig.emission_enabled), orig.cull_mode]
	if cache.has(key):
		return cache[key]
	var set_info: Dictionary = SETS[kind]
	var base := String(set_info["dir"]) + String(set_info["base"])
	var color := load(base + "_Color.jpg") as Texture2D
	var mat := StandardMaterial3D.new()
	mat.resource_name = "Textura_" + kind + ("_emision" if orig.emission_enabled else "")
	mat.albedo_color = tint
	mat.albedo_texture = color
	mat.normal_enabled = true
	mat.normal_texture = load(base + "_NormalGL.jpg") as Texture2D
	mat.roughness = 1.0
	mat.roughness_texture = load(base + "_Roughness.jpg") as Texture2D
	mat.cull_mode = orig.cull_mode
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE / float(set_info["span_m"])
	if orig.emission_enabled:
		mat.emission_enabled = true
		mat.emission = orig.emission
		mat.emission_energy_multiplier = orig.emission_energy_multiplier
		mat.emission_texture = color
	cache[key] = mat
	return mat
