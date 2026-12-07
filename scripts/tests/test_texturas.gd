extends Node
## Prueba de texturas CC0 del edificio (T2, escala-y-assets-reales). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_texturas.tscn
## Comprueba: existen las texturas CC0 (Color, NormalGL, Roughness de 3 sets) con mipmaps en su .import y su
## licencia; tras BuildingTextures.apply() cada superficie visible de pared, piso o techo tiene albedo con textura;
## lo que no es arquitectura (vidrio, metal, lámparas, puertas, madera, tapete) conserva su material; la emisión que
## tenía se conserva; y hay pocos materiales distintos. Sale con código 0 si todo pasa, 1 si algo falla.

const MAP := preload("res://scenes/mapa/poli_bloco_c.tscn")
const BTEX := preload("res://scripts/world/building_textures.gd")
const TEXTURE_FILES := [
	"res://assets_externos/texturas/paredes_pintadas/PaintedPlaster017_1K_Color.jpg",
	"res://assets_externos/texturas/paredes_pintadas/PaintedPlaster017_1K_NormalGL.jpg",
	"res://assets_externos/texturas/paredes_pintadas/PaintedPlaster017_1K_Roughness.jpg",
	"res://assets_externos/texturas/pisos_baldosas/Tiles140_1K_Color.jpg",
	"res://assets_externos/texturas/pisos_baldosas/Tiles140_1K_NormalGL.jpg",
	"res://assets_externos/texturas/pisos_baldosas/Tiles140_1K_Roughness.jpg",
	"res://assets_externos/texturas/concreto/Concrete034_1K_Color.jpg",
	"res://assets_externos/texturas/concreto/Concrete034_1K_NormalGL.jpg",
	"res://assets_externos/texturas/concreto/Concrete034_1K_Roughness.jpg",
]
const LICENSE_FILE := "res://assets_externos/texturas/LICENSE_ambientCG_CC0.txt"
## Nombres de material del mapa que son arquitectura (paredes, pisos, techos). Las superficies sin nombre
## y con emisión son los planos base de la plantilla de mapa (paredes, pisos y techos grandes).
const ARCH_NAMES := ["TintaBranca", "TintaAzul", "CinzaChao", "TetoCinzaPreto", "Cinza", "Tijolos"]
## Clase × tinte de pared × emisión × culling: 8 combinaciones observadas en el mapa (5 de pared, 3 de piso/techo).
const MAX_UNIQUE_MATERIALS := 8
## Baldosas del piso (defecto visual de escala): una baldosa se lee a 0.52-0.58 m desde la altura de ojos; 6 baldosas por imagen 1K.
const TILES_PER_IMAGE := 6.0
const TILE_MIN_M := 0.52
const TILE_MAX_M := 0.58

var _failures := 0


func _ready() -> void:
	await get_tree().process_frame
	_check_files()
	var map := MAP.instantiate() as Node3D
	add_child(map)
	await get_tree().process_frame
	var before := _snapshot(map)
	var applied: int = BTEX.apply(map)
	_check(applied > 0, "apply() texturiza superficies del edificio (%d)" % applied)
	_check_architecture(before)
	_check_others_untouched(before)
	_check_emission(before)
	_check_unique_materials(before)
	_check_floor_tile(map)
	_finish()


## Archivos de textura CC0 presentes, con mipmaps al importar y con su licencia escrita.
func _check_files() -> void:
	print("T2 Texturas")
	var missing := []
	for path in TEXTURE_FILES:
		if not FileAccess.file_exists(path):
			missing.append(path.get_file())
	_check(missing.is_empty(), "existen las 9 texturas CC0 (faltan: %s)" % str(missing))
	var no_mips := []
	for path in TEXTURE_FILES:
		var import_text := FileAccess.get_file_as_string(path + ".import")
		if not import_text.contains("mipmaps/generate=true"):
			no_mips.append(path.get_file())
	_check(no_mips.is_empty(), "las texturas se importan con mipmaps (sin mipmaps: %s)" % str(no_mips))
	var license := FileAccess.get_file_as_string(LICENSE_FILE)
	_check(license.contains("CC0") and license.contains("ambientcg.com"), "hay una licencia CC0 de ambientCG junto a las texturas")


## Foto de cada superficie del mapa antes de texturizar: material original, nombre del nodo y si es visible.
func _snapshot(map: Node3D) -> Array:
	var rows := []
	for node in map.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(s) as StandardMaterial3D
			if mat == null:
				continue
			rows.append({
				"mi": mi, "s": s, "mat": mat, "visible": mi.is_visible_in_tree(),
				"node": mi.name, "opaque": mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and mat.albedo_color.a >= 1.0,
			})
	return rows


## Pared, piso o techo visible y opaco: debe quedar con textura de albedo.
func _is_architecture(row: Dictionary) -> bool:
	if not row["visible"] or not row["opaque"]:
		return false
	if String(row["node"]).begins_with("Tapete"):
		return false
	var mat := row["mat"] as StandardMaterial3D
	return mat.resource_name in ARCH_NAMES or (mat.resource_name == "" and mat.emission_enabled)


func _check_architecture(before: Array) -> void:
	var sin_textura := []
	var total := 0
	for row in before:
		if not _is_architecture(row):
			continue
		total += 1
		var now := (row["mi"] as MeshInstance3D).get_active_material(row["s"]) as StandardMaterial3D
		if now == null or now.albedo_texture == null:
			sin_textura.append("%s[%d]" % [row["node"], row["s"]])
	_check(total > 0 and sin_textura.is_empty(), "cada pared, piso y techo visible tiene textura de albedo (%d superficies; sin textura: %s)" % [total, str(sin_textura)])


func _check_others_untouched(before: Array) -> void:
	var tocadas := []
	for row in before:
		if _is_architecture(row):
			continue
		var now := (row["mi"] as MeshInstance3D).get_active_material(row["s"])
		if now != row["mat"]:
			tocadas.append("%s[%d]" % [row["node"], row["s"]])
	_check(tocadas.is_empty(), "vidrio, metal, lámparas, puertas, madera y tapete conservan su material (cambiados: %s)" % str(tocadas))


func _check_emission(before: Array) -> void:
	var perdidas := []
	var con_emision := 0
	for row in before:
		var orig := row["mat"] as StandardMaterial3D
		if not orig.emission_enabled:
			continue
		con_emision += 1
		var now := (row["mi"] as MeshInstance3D).get_active_material(row["s"]) as StandardMaterial3D
		if now == null or not now.emission_enabled or not is_equal_approx(now.emission_energy_multiplier, orig.emission_energy_multiplier):
			perdidas.append("%s[%d]" % [row["node"], row["s"]])
	_check(con_emision > 0 and perdidas.is_empty(), "las superficies con emisión la conservan (%d; perdida: %s)" % [con_emision, str(perdidas)])


func _check_unique_materials(before: Array) -> void:
	var unicos := {}
	for row in before:
		var now := (row["mi"] as MeshInstance3D).get_active_material(row["s"])
		if now != row["mat"]:
			unicos[now.get_instance_id()] = true
	_check(unicos.size() <= MAX_UNIQUE_MATERIALS, "pocos materiales distintos para el edificio (%d, máximo %d)" % [unicos.size(), MAX_UNIQUE_MATERIALS])


## Tamaño de una baldosa del piso en metros: 1 / uv1_scale entre las baldosas por imagen (el mapeo es en coordenadas de mundo).
func _check_floor_tile(map: Node3D) -> void:
	var tile := -1.0
	for node in map.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(s) as StandardMaterial3D
			if mat != null and mat.resource_name.begins_with("Textura_piso") and mat.uv1_scale.x > 0.0:
				tile = 1.0 / mat.uv1_scale.x / TILES_PER_IMAGE
				break
		if tile > 0.0:
			break
	_check(tile >= TILE_MIN_M and tile <= TILE_MAX_M, "una baldosa del piso mide 0.52-0.58 m desde los ojos (%.3f m)" % tile)


func _check(ok: bool, text: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		_failures += 1


func _finish() -> void:
	if _failures == 0:
		print("RESULTADO: OK")
		get_tree().quit(0)
	else:
		print("RESULTADO: FALLO (%d)" % _failures)
		get_tree().quit(1)
