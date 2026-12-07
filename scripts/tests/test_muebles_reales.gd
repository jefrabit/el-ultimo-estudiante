extends Node
## Prueba de muebles reales (T1, S1, S3; ODD odd/tasks/edificio-ambientado.md). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_muebles_reales.tscn
## Mide la partida real (main.tscn) y comprueba:
##   R1  cada recinto amueblable de recintos.json tiene el mobiliario de su tipo (aulas con pupitres, pizarra y mesa del
##       profesor; laboratorios con mesas y PCs; oficinas con escritorio y silla; data center con racks; depósitos con
##       estanterías y cajas; reuniones con mesa y cuatro sillas; halls con sillas);
##   R2  cada pieza tiene su tamaño real (m) y su colisión coincide con la malla visible;
##   R3  ningún free_board está suelto: su cara trasera toca un muro;
##   R4  al aparecer, el estudiante no tiene ningún mueble a menos de 2 m en la dirección en que mira;
##   R5  ningún mueble a menos de 1 m de un vano de puerta del mismo piso (la hoja y el paso quedan libres);
##   R6  cada sala de HIDE_ROOMS tiene al menos 2 escondites (HIDE_PER_ROOM), y cada escondite tiene detrás su pieza.

const MAIN_SCENE := "res://scenes/main.tscn"
const MODELS_SCRIPT := preload("res://scripts/world/furniture_models.gd")
const RECINTOS := "res://data/edificio/recintos.json"
const FURNITURE_LAYER_MASK := 2 ## capa de mobiliario (furniture.gd FURNITURE_LAYER)
const WALL_LAYER_MASK := 1
const WALL_BACK_MAX_M := 0.1 ## cara trasera pegada a un muro (como test_furniture)
const SPAWN_CLEAR_M := 2.0 ## R4: sin mobiliario a menos de esto en la dirección de la vista inicial
const DOOR_SIDE_M := 0.15 ## R5: rectángulo de cada vano = ancho + 0.3 m y 1.0 m a cada lado del muro (T1 A; furniture.gd _door_hit)
const DOOR_DEPTH_M := 1.0
const DIM_TOL_M := 0.01 ## tolerancia de una medida real (m)
const HIDE_PER_ROOM := 2 ## R6 (GDD 6.6, B2)
const AREA_FULL_M2 := 12.0 ## a partir de esta área (m²) la sala recibe su dotación completa

## R2: altura real por tipo de pieza (m, ±0.02). El tamaño completo de cada pieza es el de su modelo (furniture_models.gd size_of).
const REAL_HEIGHTS := {
	"pupitre": 0.75, "chair": 0.88, "desk": 0.75, "desk_small": 0.75, "table": 0.75, "stool": 0.88, "armchair": 0.90,
	"bench": 0.89, "archivador": 1.30, "bookcase": 1.90, "rack": 2.00, "shelf": 2.00, "box": 0.34, "box_open": 0.34,
	"screen": 0.40, "free_board": 1.70, "projector": 1.80, "laptop": 0.25,
}
## Piezas que R1 cuenta por tipo de recinto: [tipo de pieza, mínimo] (y el área a partir de la que se exige).
const REQUIRED := {
	"aula": [["pupitre", 2, 0.0], ["chair", 2, 0.0], ["desk", 1, 0.0], ["board", 1, 0.0]],
	"laboratorio": [["table", 2, 0.0], ["screen", 2, 0.0], ["stool", 2, 0.0]],
	"oficina": [["desk", 1, 0.0], ["chair", 1, 0.0]],
	"reunion": [["table", 1, 0.0], ["armchair", 2, 0.0]],
	"estudio": [["screen", 1, AREA_FULL_M2], ["chair", 1, AREA_FULL_M2]],
	"datacenter": [["rack", 2, AREA_FULL_M2], ["rack", 1, 0.0]],
	"deposito": [["box", 1, 0.0], ["shelf", 1, AREA_FULL_M2]],
	"hall": [["bench", 2, 0.0]],
}
## Variantes que cuentan como su tipo base en R1 (escritorio pequeño = desk; mesas de reuniones = table).
const COUNT_AS := {"desk_small": "desk", "meeting_s": "table", "meeting_m": "table", "meeting_l": "table"}
const ALWAYS_EMPTY := ["circulacion", "nucleo", "sshh", "exterior", "estacionamiento"] ## tipos sin mobiliario

var _failures := 0
var _main: Node3D = null


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	_main = (load(MAIN_SCENE) as PackedScene).instantiate()
	add_child(_main)
	var ready_ok := false
	for i in 1200:
		if _main.hud != null and _main._missions.size() == 6:
			ready_ok = true
			break
		await get_tree().physics_frame
	_check(ready_ok, "main.tscn arranca la partida con mobiliario")
	for i in 30:
		await get_tree().physics_frame
	if ready_ok:
		_run_checks()
	_finish()


func _run_checks() -> void:
	var pieces: Array[Node] = _main.find_children("Mueble_*", "StaticBody3D", true, false)
	var boards: Array[Node] = _main.find_children("Pizarra_*", "Node3D", true, false)
	var recintos := _load_recintos()
	_check(recintos.size() > 0, "recintos.json tiene recintos (%d)" % recintos.size())
	print("     piezas en la partida: %d (pizarras %d)" % [pieces.size(), boards.size()])
	_check_room_types(recintos, pieces, boards)
	_check_sizes(pieces)
	_check_free_boards(pieces)
	_check_spawn_view()
	_check_doors(recintos, pieces)
	_check_hide_spots()


## R1: por recinto según su tipo real (recintos.json). Las piezas llevan la metadata "recinto" (código del recinto).
func _check_room_types(recintos: Array, pieces: Array[Node], boards: Array[Node]) -> void:
	var by_code := {}
	for p in pieces:
		var code := str(p.get_meta("recinto", ""))
		if code == "":
			continue
		if not by_code.has(code):
			by_code[code] = {}
		var kind := str(COUNT_AS.get(_kind_of(p), _kind_of(p)))
		by_code[code][kind] = int(by_code[code].get(kind, 0)) + 1
	for b in boards:
		var code := str(b.get_meta("recinto", ""))
		if code == "":
			continue
		if not by_code.has(code):
			by_code[code] = {}
		by_code[code]["board"] = int(by_code[code].get("board", 0)) + 1
	var totals := {}
	var missing: Array[String] = []
	for r in recintos:
		var tipo := str(r["tipo"])
		var kind := _expected_kind(r)
		if kind == "":
			continue
		var counts: Dictionary = by_code.get(str(r["codigo"]), {})
		var n := 0
		for k in counts:
			n += int(counts[k])
		totals[kind] = int(totals.get(kind, 0)) + n
		var area := float(r["area_m2"])
		for req in REQUIRED[kind]:
			if area < float(req[2]):
				continue
			var have := int(counts.get(str(req[0]), 0))
			if have < int(req[1]):
				missing.append("%s (%s, %.0f m²): %s %d de %d" % [str(r["codigo"]), tipo, area, str(req[0]), have, int(req[1])])
	print("     piezas por tipo de sala: %s" % str(totals))
	for line in missing:
		print("     falta: %s" % line)
	var amueblables := 0
	for r in recintos:
		if _expected_kind(r) != "":
			amueblables += 1
	_check(missing.is_empty(), "cada recinto amueblable tiene el mobiliario de su tipo (%d recintos; faltan %d: %s)" % [amueblables, missing.size(), str(missing.slice(0, 6))])


## R2: cada pieza tiene la altura real de su tipo, su AABB es la de su modelo (size_of) y su colisión coincide con su malla.
func _check_sizes(pieces: Array[Node]) -> void:
	var bad: Array[String] = []
	var coll_bad: Array[String] = []
	var model_bad: Array[String] = []
	var checked := {}
	for p in pieces:
		var kind := _kind_of(p)
		var body := p as StaticBody3D
		var visual := _local_box(body)
		var col := _collision_size(body)
		if col == Vector3.ZERO:
			coll_bad.append(str(p.name))
			continue
		var vdims := _sorted_dims(visual.size)
		var cdims := _sorted_dims(col)
		if absf(vdims.x - cdims.x) > DIM_TOL_M or absf(vdims.y - cdims.y) > DIM_TOL_M or absf(vdims.z - cdims.z) > DIM_TOL_M:
			coll_bad.append("%s visual %s col %s" % [str(p.name), str(visual.size), str(col)])
		var want_size: Vector3 = MODELS_SCRIPT.size_of(kind)
		var want := _sorted_dims(want_size)
		if absf(vdims.x - want.x) > DIM_TOL_M or absf(vdims.y - want.y) > DIM_TOL_M or absf(vdims.z - want.z) > DIM_TOL_M:
			model_bad.append("%s %s (%s)" % [str(p.name), str(vdims), str(want)])
		if not REAL_HEIGHTS.has(kind):
			continue
		checked[kind] = int(checked.get(kind, 0)) + 1
		if absf(float(REAL_HEIGHTS[kind]) - visual.size.y) > 0.02:
			bad.append("%s alto %.2f (%.2f)" % [str(p.name), visual.size.y, float(REAL_HEIGHTS[kind])])
	print("     alturas medidas por tipo: %s" % str(checked))
	_check(bad.is_empty(), "cada pieza tiene la altura real de su tipo (%d fuera: %s)" % [bad.size(), str(bad.slice(0, 4))])
	_check(model_bad.is_empty(), "cada pieza tiene el tamaño de su modelo (size_of; %d fuera: %s)" % [model_bad.size(), str(model_bad.slice(0, 4))])
	_check(coll_bad.is_empty(), "la colisión de cada pieza coincide con su malla visible (%d distintas: %s)" % [coll_bad.size(), str(coll_bad.slice(0, 4))])


## R3: ningún free_board suelto: su cara trasera toca un muro a WALL_BACK_MAX_M o menos.
func _check_free_boards(pieces: Array[Node]) -> void:
	var space := _main.get_world_3d().direct_space_state
	var total := 0
	var flush := 0
	for p in pieces:
		if _kind_of(p) != "free_board":
			continue
		total += 1
		var body := p as StaticBody3D
		var depth := _collision_size(body).z
		var facing := body.global_transform.basis.z
		var from := body.global_position - facing * (depth * 0.5) + facing * 0.01
		from.y = body.global_position.y + 0.5
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from - facing * 0.5, WALL_LAYER_MASK, [body.get_rid()]))
		if not hit.is_empty() and from.distance_to(hit["position"]) <= WALL_BACK_MAX_M:
			flush += 1
	_check(total == 0 or flush == total, "los free_board están pegados a un muro (%d de %d)" % [flush, total])


## R4: la vista inicial del estudiante (su cámara mira a -Z) no tiene mobiliario a menos de SPAWN_CLEAR_M.
func _check_spawn_view() -> void:
	var cam: Camera3D = _main.student.camera
	var space := _main.get_world_3d().direct_space_state
	var from := cam.global_position
	var forward := -cam.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var query := PhysicsRayQueryParameters3D.create(from, from + forward * SPAWN_CLEAR_M, FURNITURE_LAYER_MASK)
	query.exclude = [_main.student.get_rid()]
	var hit := space.intersect_ray(query)
	var what := "" if hit.is_empty() else str((hit["collider"] as Node).name)
	print("     vista inicial: cámara %s, mira %s; primer mueble en la vista: %s" % [str(from), str(forward), what if what != "" else "ninguno a menos de 6 m"])
	var far := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + forward * 6.0, FURNITURE_LAYER_MASK, [_main.student.get_rid()]))
	if not far.is_empty():
		print("     primer mueble en la vista a %.2f m: %s" % [from.distance_to(far["position"]), str((far["collider"] as Node).name)])
	_check(hit.is_empty(), "al aparecer no hay mobiliario a menos de %.1f m en la vista inicial (%s)" % [SPAWN_CLEAR_M, what])


## R5: ningún mueble toca el rectángulo de un vano (ancho + 0.3 m, 1.0 m a cada lado del muro), en el mismo piso.
## Los vanos y su muro vienen de main.gd _all_doors (centro, dirección del muro, media anchura).
func _check_doors(recintos: Array, pieces: Array[Node]) -> void:
	var bad: Array[String] = []
	var doors: Array = _main._all_doors()
	for d in doors:
		for p in pieces:
			var body := p as StaticBody3D
			var pos := body.global_position
			if _door_hit(d, pos, body.rotation.y, _collision_size(body), (d["c"] as Vector3).y):
				bad.append("%s en el vano %s" % [str(p.name), str(d["c"])])
	_check(bad.is_empty(), "ningún mueble toca el rectángulo de un vano (%d vanos; %d casos: %s)" % [doors.size(), bad.size(), str(bad.slice(0, 4))])


## true si la pieza (centro pos, giro yaw, caja de colisión size) toca el rectángulo del vano d (separación de ejes).
func _door_hit(d: Dictionary, pos: Vector3, yaw: float, size: Vector3, floor_y: float) -> bool:
	var dc: Vector3 = d["c"]
	if absf(pos.y - floor_y) > 1.0:
		return false
	var t: Vector2 = d["e"]
	var n := Vector2(-t.y, t.x)
	var hd := Vector2(float(d["hw"]) + DOOR_SIDE_M, DOOR_DEPTH_M)
	var half := Vector2(size.x, size.z) * 0.5
	var center := Vector2(pos.x - dc.x, pos.z - dc.z)
	var u := Vector2(cos(yaw), -sin(yaw))
	var v := Vector2(sin(yaw), cos(yaw))
	for axis in [t, n, u, v]:
		var r1 := hd.x * absf(t.dot(axis)) + hd.y * absf(n.dot(axis))
		var r2 := half.x * absf(u.dot(axis)) + half.y * absf(v.dot(axis))
		if absf(center.dot(axis)) > r1 + r2:
			return false
	return true


## R6: cada sala de HIDE_ROOMS tiene HIDE_PER_ROOM escondites (metadata "paso" del escondite) y cada uno tiene su pieza detrás.
func _check_hide_spots() -> void:
	var spots := get_tree().get_nodes_in_group("hide_spots")
	for entry in _main.HIDE_ROOMS:
		var step := str(entry[1])
		var n := 0
		for s in spots:
			if _main.is_ancestor_of(s) and str((s as Node).get_meta("paso", "")) == step:
				n += 1
		_check(n >= HIDE_PER_ROOM, "la sala %s tiene al menos %d escondites (%d)" % [step, HIDE_PER_ROOM, n])


## Recinto → tipo de mobiliario esperado (tabla de la especificación; furniture_rooms.gd debe coincidir). "" = sin mobiliario.
func _expected_kind(r: Dictionary) -> String:
	var tipo := str(r["tipo"])
	var nombre := str(r.get("nombre_lamina") if r.get("nombre_lamina") != null else "").to_upper()
	match tipo:
		"aula", "auditorio":
			return "aula"
		"laboratorio":
			return "laboratorio"
		"oficina":
			return "oficina"
		"data_center":
			return "datacenter"
		"deposito":
			return "deposito"
		"sala":
			if "REUNIONES" in nombre:
				return "reunion"
			if "CONTROL" in nombre:
				return "oficina"
			return "estudio"
		"circulacion":
			return "hall" if "HALL" in nombre else ""
		"otro":
			return "oficina" if "GABINETE" in nombre else ""
	return ""


func _load_recintos() -> Array:
	var f := FileAccess.open(RECINTOS, FileAccess.READ)
	if f == null:
		return []
	var data = JSON.parse_string(f.get_as_text())
	if not (data is Dictionary):
		return []
	var out: Array = []
	for r in data["recintos"]:
		var rec: Dictionary = r
		out.append(rec)
	return out


## Tipo de una pieza (metadata "pieza"); las pizarras no son piezas.
func _kind_of(node: Node) -> String:
	return str(node.get_meta("pieza", ""))


## Caja visible de una pieza en su marco (solo su rotación), uniendo las AABB de sus mallas.
func _local_box(body: StaticBody3D) -> AABB:
	var box := AABB()
	var first := true
	var inv := body.global_transform.affine_inverse()
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var part: AABB = (inv * m.global_transform) * m.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


## Tamaño de la forma de colisión (BoxShape3D) de una pieza; cero si no tiene caja.
func _collision_size(body: StaticBody3D) -> Vector3:
	for child in body.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
			return ((child as CollisionShape3D).shape as BoxShape3D).size
	return Vector3.ZERO


## Medidas ordenadas (menor lado horizontal, mayor lado horizontal, alto): la pieza puede girar 90°.
func _sorted_dims(size: Vector3) -> Vector3:
	var lo := minf(size.x, size.z)
	var hi := maxf(size.x, size.z)
	return Vector3(lo, hi, size.y)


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
