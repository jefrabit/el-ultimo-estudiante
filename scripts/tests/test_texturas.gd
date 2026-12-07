extends Node
## Prueba de texturas CC0 del edificio (T2, escala-y-assets-reales). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_texturas.tscn
## Comprueba: existen las texturas CC0 (Color, NormalGL, Roughness de 3 sets) con mipmaps en su .import y su
## licencia; en el edificio real (scenes/mapa/edificio_real.tscn, building_builder.gd) cada pared, piso, techo, suelo
## de escalera y rampa visible tiene albedo con textura; y una baldosa del piso mide 0.52-0.58 m desde los ojos.
## Sale con código 0 si todo pasa, 1 si algo falla.

const MAP := preload("res://scenes/mapa/edificio_real.tscn")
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
## Nodos del edificio que son arquitectura texturizada: muros interiores y de fachada ("Muro_"), pisos ("Piso_"), techos
## ("Techo_") y, dentro de sus cuerpos, los suelos y rampas de escalera ("Suelo_", "Rampa_"). Vidrio, barandas y pasamanos no.
const ARCH_NODES := ["Piso_", "Techo_", "Muro_"]
const ARCH_PARENTS := ["Suelo_", "Rampa_"]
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
	await get_tree().process_frame
	_check_architecture(map)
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


## Material activo de la superficie 0 de un nodo (override si lo tiene).
func _material_of(mi: MeshInstance3D) -> StandardMaterial3D:
	if mi.material_override != null:
		return mi.material_override as StandardMaterial3D
	return mi.get_active_material(0) as StandardMaterial3D


## Pared, piso, techo o suelo/rampa de escalera visible del edificio real.
func _is_architecture(mi: MeshInstance3D) -> bool:
	var parent_name := String(mi.get_parent().name) if mi.get_parent() != null else ""
	var by_node := ARCH_NODES.any(func(prefix: String) -> bool: return String(mi.name).begins_with(prefix))
	var by_parent := ARCH_PARENTS.any(func(prefix: String) -> bool: return parent_name.begins_with(prefix))
	return mi.is_visible_in_tree() and (by_node or by_parent)


func _check_architecture(map: Node3D) -> void:
	var total := 0
	var sin_textura := []
	for node in map.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not _is_architecture(mi):
			continue
		total += 1
		var mat := _material_of(mi)
		if mat == null or mat.albedo_texture == null:
			sin_textura.append(String(mi.name))
	_check(total > 0 and sin_textura.is_empty(), "cada pared, piso, techo y escalón del edificio real tiene textura de albedo (%d superficies; sin textura: %s)" % [total, str(sin_textura)])


## Tamaño de una baldosa del piso en metros: 1 / uv1_scale entre las baldosas por imagen (el mapeo es en coordenadas de mundo).
func _check_floor_tile(map: Node3D) -> void:
	var tile := -1.0
	for node in map.find_children("Piso_*", "MeshInstance3D", true, false):
		var mat := _material_of(node as MeshInstance3D)
		if mat != null and mat.uv1_scale.x > 0.0:
			tile = 1.0 / mat.uv1_scale.x / TILES_PER_IMAGE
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
