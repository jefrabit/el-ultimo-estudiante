extends Node
## Prueba de los modelos CC0 reales (T4, escala-y-assets-reales). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_modelos.tscn
## Comprueba: los GLB descargados y su licencia CC0 existen; la puerta de salida y la llave de misión son modelos
## reales en main.tscn, a escala de mundo real (puerta 2.0-2.2 m de alto, llave de 5-12 cm), junto a su pieza de
## la ruta y sin colisión (no bloquean el camino A2/A3). Sale con código 0 si todo pasa, 1 si algo falla.

const MAIN := preload("res://scenes/main.tscn")
const MODELS := [
	"res://assets_externos/modelos/kenney_graveyard/character-ghost.glb",
	"res://assets_externos/modelos/kenney_platformer/door-rotate.glb",
	"res://assets_externos/modelos/kenney_platformer/key.glb",
	"res://assets_externos/modelos/furniture/chair.glb",
	"res://assets_externos/modelos/furniture/books.glb",
	"res://assets_externos/modelos/furniture/bookcaseClosedDoors.glb",
	"res://assets_externos/modelos/furniture/lampSquareCeiling.glb",
	"res://assets_externos/modelos/kenney_survival/tool-hammer.glb",
	"res://assets_externos/modelos/kenney_space/pipe_ring.glb", # cable (T3b)
	"res://assets_externos/modelos/kenney_prototype/coin.glb", # disco (T3b)
	"res://assets_externos/modelos/kenney_blaster/clip-small.glb", # memoria (T3b)
	"res://assets_externos/modelos/kenney_space/machine_wireless.glb", # cargador (T3b)
]
const LICENSES := [
	"res://assets_externos/modelos/kenney_graveyard/LICENSE_Kenney_CC0.txt",
	"res://assets_externos/modelos/kenney_platformer/LICENSE_Kenney_CC0.txt",
	"res://assets_externos/modelos/furniture/LICENSE_Kenney_CC0.txt",
	"res://assets_externos/modelos/kenney_survival/LICENSE_Kenney_CC0.txt",
	"res://assets_externos/modelos/kenney_space/LICENSE_Kenney_CC0.txt",
	"res://assets_externos/modelos/kenney_prototype/LICENSE_Kenney_CC0.txt",
	"res://assets_externos/modelos/kenney_blaster/LICENSE_Kenney_CC0.txt",
]
const DOOR_NAME := "PuertaSalida"
const KEY_NAME := "LlaveModelo"

var _failures := 0


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	print("T4 Modelos CC0")
	_check_files()
	var main := MAIN.instantiate()
	add_child(main)
	for i in 240:
		await get_tree().physics_frame

	var door := _find_named(main, DOOR_NAME)
	_check(door != null, "la puerta de salida es un modelo CC0 (nodo %s)" % DOOR_NAME)
	if door != null:
		var door_h := _visible_height(door)
		_check(door_h >= 2.0 and door_h <= 2.2, "la puerta mide 2.0-2.2 m de alto (%.3f m)" % door_h)
		var exit_point: Node3D = main._anchor("p1_hall_salida")
		var gap := _flat_distance(door.global_position, exit_point.global_position)
		_check(gap < 2.0, "la puerta est\u00e1 en la salida de la ruta (%.2f m del punto de salida)" % gap)
		_check(_collision_count(door) == 0, "la puerta no tiene colisi\u00f3n: no bloquea el camino (%d)" % _collision_count(door))

	var key := _find_named(main, KEY_NAME)
	_check(key != null, "la llave de misi\u00f3n es un modelo CC0 (nodo %s)" % KEY_NAME)
	if key != null:
		var size := _visible_size(key)
		var longest := maxf(size.x, size.z)
		_check(longest >= 0.05 and longest <= 0.12, "la llave mide 5-12 cm de largo (%.3f m)" % longest)
		_check(_collision_count(key) == 0, "la llave no tiene colisi\u00f3n (%d)" % _collision_count(key))

	_check_furniture_and_props(main)

	_finish()


## T4 (items 1-5): silla escolar, lámparas de pasillo, escondites, libros y herramientas de misión, a escala real.
func _check_furniture_and_props(main: Node) -> void:
	# 1. Silla escolar (Kenney Furniture Kit, chair.glb): respaldo 0.85-0.90 m, asiento 0.42-0.48 m.
	var chairs := main.find_children("Mueble_chair*", "StaticBody3D", true, false)
	_check(chairs.size() > 0, "hay sillas escolares Kenney en las salas (%d)" % chairs.size())
	var bad_chairs := []
	for node in chairs:
		var seat := _seat_and_back(node as Node3D)
		if not (seat.y >= 0.85 and seat.y <= 0.90 and seat.x >= 0.42 and seat.x <= 0.48):
			bad_chairs.append("%.3f/%.3f" % [seat.x, seat.y])
	_check(bad_chairs.is_empty(), "cada silla tiene asiento 0.42-0.48 m y respaldo 0.85-0.90 m (fuera de rango: %s)" % str(bad_chairs))

	# 2. Lámparas de techo del pasillo: modelo real de 0.25-0.40 m de lado, sin el tubo emisivo en caja.
	var lamps := main.find_children("LuzPasillo_*", "OmniLight3D", true, false)
	var lamp_count := 0
	var lamp_bad := []
	var tubes := 0
	for light in lamps:
		var lamp := light.get_node_or_null("Lampara") as Node3D
		if lamp == null:
			lamp_bad.append(str((light as Node).name))
			continue
		lamp_count += 1
		var size := _visible_size(lamp)
		var side := maxf(size.x, size.z)
		if side < 0.25 or side > 0.40:
			lamp_bad.append("%.2f" % side)
		tubes += (light as Node).find_children("Tubo", "MeshInstance3D", false, false).size()
	_check(lamp_count > 0 and lamp_bad.is_empty(), "cada luz de pasillo lleva una lámpara de techo de 0.25-0.40 m (%d; fuera de rango: %s)" % [lamp_count, str(lamp_bad)])
	_check(tubes == 0, "ya no hay tubos emisivos en caja en el pasillo (%d)" % tubes)
	_check_lamps_hang_in_room(main, lamps)

	# 3. Escondites (S3, GDD 6.6): cada escondite queda detrás de una pizarra móvil, una mesa o un cubículo con colisión.
	# Antes llevaba un armario de 1.8-2.0 m (F8); S3 pide cubrirse detrás de pizarras y bajo mesas, no un armario suelto,
	# así que esta comprobación cambió a: apoyo declarado y pieza de apoyo con colisión a 1.6 m o menos.
	# Un armario (archivador, estantería o rack contra el muro, apoyo "armario") también cubre si tiene colisión y mide 1.2 m o más.
	var spots := get_tree().get_nodes_in_group("hide_spots")
	var support_bad := []
	for spot in spots:
		var apoyo := str((spot as Node).get("apoyo"))
		var found := false
		for body in main.find_children("Mueble_*", "StaticBody3D", true, false):
			var kind := str(body.get_meta("pieza", ""))
			var near := Vector2((body as Node3D).global_position.x - (spot as Node3D).global_position.x, (body as Node3D).global_position.z - (spot as Node3D).global_position.z).length() <= 1.6
			var fits := (apoyo == "pizarra" and kind == "free_board") or (apoyo == "mesa" and (kind == "table" or kind == "desk")) or (apoyo == "cubiculo" and kind == "desk")
			fits = fits or (apoyo == "armario" and kind in ["archivador", "bookcase", "rack"] and _visible_size(body as Node3D).y >= 1.2)
			if near and fits and (body as StaticBody3D).collision_layer == 2:
				found = true
				break
		if not found:
			support_bad.append("%s:%s" % [(spot as Node).name, apoyo])
	_check(spots.size() >= 12 and support_bad.is_empty(), "cada escondite (%d) tiene detrás una pizarra móvil, una mesa o un cubículo con colisión (fuera: %s)" % [spots.size(), str(support_bad)])

	# 4. Herramientas con nombre (T3a, GDD 6.8) y libros de carpeta: visuales reales en el piso, a escala de mano.
	# Antes todas las herramientas llevaban el mismo martillo; ahora cada una tiene su visual (ToolProps), y la carpeta usa libros CC0.
	var tool_nodes := main.find_children("Herramienta_*", "Node3D", true, false)
	var books := main.find_children("Prop_books", "Node3D", true, false)
	_check(tool_nodes.size() == 5, "cada paso de herramienta lleva su visual con nombre (%d de 5)" % tool_nodes.size())
	_check(books.size() > 0, "las búsquedas de carpeta llevan libros CC0 (%d)" % books.size())
	var tool_bad := []
	for node in tool_nodes:
		var s := _visible_size(node as Node3D)
		if maxf(s.x, maxf(s.y, s.z)) < 0.04 or maxf(s.x, maxf(s.y, s.z)) > 0.25:
			tool_bad.append("%s %.2f" % [(node as Node3D).name, maxf(s.x, maxf(s.y, s.z))])
	_check(tool_bad.is_empty(), "cada herramienta mide entre 4 y 25 cm de lado mayor (fuera de rango: %s)" % str(tool_bad))
	# Cada herramienta descansa sobre el piso: su punto más bajo queda a 0.6 m bajo el origen de su pieza (±2 cm).
	var tool_off := []
	for node in tool_nodes:
		var prop := node as Node3D
		var box := _visible_box(prop)
		var floor_y: float = (prop.get_parent() as Node3D).global_position.y - 0.6
		if absf(box.position.y - floor_y) > 0.02:
			tool_off.append("%s %.3f" % [prop.name, box.position.y - floor_y])
	_check(tool_off.is_empty(), "cada herramienta descansa sobre el piso (desvío en m: %s)" % str(tool_off))
	var sphere_left := 0
	var cube_left := 0
	for point in main.find_children("*", "Interactable", true, false):
		for mi in (point as Node).find_children("*", "MeshInstance3D", true, false):
			var mesh := (mi as MeshInstance3D).mesh
			if mesh is SphereMesh:
				sphere_left += 1
			elif mesh is BoxMesh and absf((mesh as BoxMesh).size.x - 0.35) < 0.001:
				cube_left += 1
	_check(sphere_left == 0 and cube_left == 0, "ningún punto de misión usa la esfera ni el cubo de 0.35 m (esferas %d, cubos %d)" % [sphere_left, cube_left])


## Lámparas de techo (defecto visual de la sala de estudio): cada lámpara cuelga con su borde inferior a 1.9 m o más del piso
## (encima de la cabeza del estudiante, que mide 1.8 m) y tiene techo encima.
func _check_lamps_hang_in_room(main: Node, lamps: Array) -> void:
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var low := []
	var no_ceiling := []
	var checked := 0
	for light in lamps:
		var lamp := (light as Node).get_node_or_null("Lampara") as Node3D
		if lamp == null:
			continue
		checked += 1
		var floor_y: float = float((light as Node3D).get_meta("piso_y")) - 1.0 ## piso caminable menos el metro de WALKABLE_OFFSET
		var box := _visible_box(lamp)
		var bottom := box.position.y - floor_y
		if bottom < 1.9:
			low.append("%s %.2f m" % [(light as Node).name, bottom])
		var top := box.end.y
		var query := PhysicsRayQueryParameters3D.create(Vector3(box.get_center().x, top, box.get_center().z), Vector3(box.get_center().x, top + 20.0, box.get_center().z))
		var hit: Dictionary = space.intersect_ray(query)
		if hit.is_empty():
			no_ceiling.append((light as Node).name)
	_check(checked > 0 and low.is_empty(), "cada lámpara de techo cuelga con su borde inferior a 1.9 m o más del piso (%d; demasiado bajas: %s)" % [checked, str(low)])
	_check(no_ceiling.is_empty(), "cada lámpara tiene techo encima (sin techo: %s)" % str(no_ceiling))


## Asiento y respaldo de una silla (m): x = altura de la superficie superior que está por debajo del 60 % de la altura,
## y = altura total. Se mide en la malla (vértices con normal hacia arriba), no en la caja de colisión.
func _seat_and_back(body: Node3D) -> Vector2:
	var inv := body.global_transform.affine_inverse()
	var ys := []
	var ups := []
	for node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var to_body: Transform3D = inv * mi.global_transform
		for surface in mi.mesh.get_surface_count():
			var arrays := mi.mesh.surface_get_arrays(surface)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			for k in verts.size():
				var v := to_body * verts[k]
				ys.append(v.y)
				if not norms.is_empty() and (to_body.basis * norms[k]).normalized().y > 0.9:
					ups.append(v.y)
	if ys.is_empty():
		return Vector2.ZERO
	var floor_y: float = ys.min()
	var top: float = ys.max() - floor_y
	var seat := 0.0
	for y in ups:
		var h: float = y - floor_y
		if h < top * 0.6 and h > seat:
			seat = h
	return Vector2(seat, top)


## Los GLB y las licencias CC0 que los acompa\u00f1an est\u00e1n en su carpeta de modelos.
func _check_files() -> void:
	var missing := []
	for path in MODELS + LICENSES:
		if not FileAccess.file_exists(path):
			missing.append(path.get_file())
	_check(missing.is_empty(), "existen los modelos y licencias descargados (faltan: %s)" % str(missing))
	for path in LICENSES:
		var text := FileAccess.get_file_as_string(path)
		_check(text.contains("Creative Commons Zero") and text.contains("creativecommons.org/publicdomain/zero/1.0"), "la licencia %s/%s es CC0" % [path.get_base_dir().get_file(), path.get_file()])


func _find_named(root: Node, node_name: String) -> Node3D:
	for node in root.find_children(node_name, "Node3D", true, false):
		return node as Node3D
	return null


func _collision_count(root: Node) -> int:
	return root.find_children("*", "CollisionObject3D", true, false).size() + root.find_children("*", "CollisionShape3D", true, false).size()


## Tama\u00f1o visible en metros, en el espacio local de la ra\u00edz: AABB de todas sus mallas.
func _visible_size(root: Node3D) -> Vector3:
	var frame := root.get_parent() as Node3D ## marco del padre: incluye la escala del modelo y no la deshace
	var box := AABB()
	var first := true
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var local: Transform3D = frame.global_transform.affine_inverse() * mi.global_transform
		var part: AABB = local * mi.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box.size


## AABB mundial de todas las mallas de la raíz (para comprobar el piso).
func _visible_box(root: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var part: AABB = mi.global_transform * mi.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


func _visible_height(root: Node3D) -> float:
	return _visible_size(root).y


func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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
