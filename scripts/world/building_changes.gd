class_name BuildingChanges
extends Node3D
## Cambios del edificio tras la muerte (GDD 6.10, 6.12 Confirmado): una barricada (mueble CC0 con colisión) cierra
## un acceso que estaba abierto y otra vía se abre al quitar la anterior. Cada cambio se comprueba sobre un grafo de
## rutas construido con la malla de navegación: todos los pasos y las dos salidas siguen alcanzables. El ascensor no es
## jugable (GDD 6.11): queda fuera de servicio.

const FURNITURE := preload("res://scripts/world/furniture.gd")
const BARRICADE_MODEL := "res://assets_externos/modelos/furniture/bookcaseClosed.glb" ## Kenney Furniture Kit, CC0
const BARRICADE_SIDE_M := 1.2
const BARRICADE_BOX := Vector3(1.2, 1.5, 1.2) ## colisión de la barricada (la del modelo no se usa para pasar)
const CELL_M := 1.0 ## separación de los nodos de la rejilla de rutas
const MARGIN_M := 6.0 ## la rejilla cubre los pasos y salidas más esta distancia
const STAIR_LINK_M := 2.0 ## los extremos de cada escalera se unen a los nodos cercanos de cualquier piso
const ON_NAV_M := 0.35 ## un nodo cuenta si el punto más cercano de la malla queda a esta distancia horizontal
const FLOOR_NAV_TOL_M := 1.2 ## y a esta altura del piso del nodo
const LINK_RATIO := 1.2 ## una arista existe si la ruta de la malla no rodea más de un 20 % (más LINK_SLACK_M)
const LINK_SLACK_M := 0.4
const BLOCK_M := 1.0 ## radio de una barricada: los nodos a menos de esta distancia horizontal quedan cerrados
const SEPARATE_M := 3.0 ## el acceso que se cierra tras una muerte está al menos a esta distancia del que se abre
const TARGET_CLEAR_M := 2.5 ## una barricada no se pone a menos de esta distancia de un paso o una salida
const RAMP_CLEAR_M := 3.0 ## ni a menos de esta distancia horizontal de la huella de una escalera (rampa, pie, nosing y descansillos; escaleras-rampa S1)
const DOORWAY_CLEAR_M := 4.0 ## ni a menos de esta distancia de la puerta de una zona segura o de una salida (su puerta va a 2 m del centro)
const PAIR_ATTEMPTS := 24 ## pares de pasos y salidas que se prueban para buscar la ruta que se cierra
const CANDIDATES := 40 ## candidatos que se prueban por ruta
const FALLBACK_CANDIDATES := 400 ## si ninguna ruta sirve, cualquier nodo de la malla que deje todo alcanzable (no corta ruta alguna)
const CHANGE_TEXT := "Algo cambió en el edificio: un pasillo se cerró con mobiliario y otro acceso se abrió."
const STILL_OPEN_TEXT := "Un acceso del edificio se abrió. El camino sigue libre."

var deaths := 0
var elevator: Interactable ## ascensor fuera de servicio (ElevatorBlock)
var _world: Node3D
var _nav: RID
var _targets: Array[Vector3] = []
var _doorways: Array[Vector3] = [] ## puertas de zonas seguras y salidas: la barricada no se pone cerca (DOORWAY_CLEAR_M)
var _nodes: Array[Vector3] = []
var _stair: Array[bool] = []
var _adj: Array = [] ## _adj[i]: Array de índices de los nodos unidos al nodo i
var _target_nodes: Array[int] = []
var _barricades: Array[StaticBody3D] = []
var _rng := RandomNumberGenerator.new()
var _stairs: Array = [] ## escaleras del edificio real: [{bottom, top, polys}] (main.gd _stair_flights)


## Prepara el grafo con la malla de navegación (una vez). floors: altura del piso de cada nivel de la ruta.
func setup(world: Node3D, nav: RID, targets: Array[Vector3], floors: Array[float], seed_value: int, doorways: Array[Vector3] = [], stairs: Array = []) -> void:
	_world = world
	_nav = nav
	_targets = targets.duplicate()
	_doorways = doorways.duplicate()
	_stairs = stairs
	_rng.seed = seed_value
	_build_graph(floors)
	for t in _targets:
		_target_nodes.append(_nearest_node(t))


## Coloca la barricada inicial: un acceso de una ruta que queda cerrado sin cortar el camino a ningún paso ni salida.
func start() -> void:
	var spot := _pick_spot([])
	if spot == Vector3.INF:
		print("AVISO - no hay acceso que cerrar sin cortar una ruta")
		return
	_place_barricade(spot)


## Tras una muerte (GDD 6.10): quita la barricada (abre ese acceso) y cierra otro, siempre que todo siga alcanzable.
## Devuelve la línea que muestra el HUD.
func on_death() -> String:
	deaths += 1
	var old := barricade_positions()
	for b in _barricades:
		_world.remove_child(b)
		b.queue_free()
	_barricades.clear()
	var spot := _pick_spot(old)
	if spot == Vector3.INF:
		return STILL_OPEN_TEXT
	_place_barricade(spot)
	return CHANGE_TEXT


func barricade_positions() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for b in _barricades:
		out.append(b.global_position)
	return out


func target_positions() -> Array[Vector3]:
	return _targets.duplicate()


func doorway_positions() -> Array[Vector3]:
	return _doorways.duplicate()


## true si desde el primer paso se llega al resto de pasos y salidas por el grafo, con las barricadas actuales y `extra`.
func all_targets_reachable(extra: Array[Vector3] = []) -> bool:
	if _target_nodes.is_empty() or _target_nodes.has(-1):
		return false
	var mask := _blocked_mask(extra)
	if mask[_target_nodes[0]]:
		return false
	var parent := _search(_target_nodes[0], mask)
	for t in _target_nodes:
		if parent[t] == -2:
			return false
	return true


## Ascensor del piso 1 con su aviso (GDD 6.11), pegado al muro: wall_point es el punto del muro y normal su cara.
func build_elevator(wall_point: Vector3, normal: Vector3, floor_y: float) -> void:
	elevator = ElevatorBlock.new()
	elevator.name = "Ascensor"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.3, 2.2, 0.15)
	shape.shape = box
	shape.position = Vector3(0.0, 1.1, 0.0)
	elevator.add_child(shape)
	var panel := MeshInstance3D.new()
	panel.name = "Puerta"
	var mesh := BoxMesh.new()
	mesh.size = box.size
	panel.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.52, 0.55)
	panel.material_override = mat
	panel.position = Vector3(0.0, 1.1, 0.0)
	elevator.add_child(panel)
	var label := Label3D.new()
	label.name = "Aviso"
	label.text = "FUERA DE SERVICIO"
	label.pixel_size = 0.006
	label.position = Vector3(0.0, 1.9, 0.09)
	elevator.add_child(label)
	_world.add_child(elevator)
	elevator.global_position = Vector3(wall_point.x, floor_y, wall_point.z) + normal * 0.08
	elevator.rotation.y = atan2(normal.x, normal.z)


## Barricada: mueble CC0 con colisión sobre el punto de la malla.
func _place_barricade(spot: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Barricada_%d" % deaths
	var model := FURNITURE.fitted_model(BARRICADE_MODEL, "xz", BARRICADE_SIDE_M) as Node3D
	if model != null:
		model.name = "Modelo"
		body.add_child(model)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = BARRICADE_BOX
	shape.shape = box
	shape.position = Vector3(0.0, BARRICADE_BOX.y * 0.5, 0.0)
	body.add_child(shape)
	_world.add_child(body)
	body.global_position = spot + Vector3(0.0, 0.6, 0.0)
	_barricades.append(body)


## Un acceso nuevo para cerrar: se busca en una ruta corta entre dos pasos, lejos de los pasos y de `avoid`.
## Cada candidato se prueba: el cierre se acepta solo si todo sigue alcanzable. INF si ninguno sirve.
func _pick_spot(avoid: Array[Vector3]) -> Vector3:
	if _target_nodes.size() < 2:
		return Vector3.INF
	for attempt in PAIR_ATTEMPTS:
		var a := _target_nodes[_rng.randi_range(0, _target_nodes.size() - 1)]
		var b := _target_nodes[_rng.randi_range(0, _target_nodes.size() - 1)]
		if a == b or a < 0 or b < 0:
			continue
		var parent := _search(a, _blocked_mask([]))
		if parent[b] == -2:
			continue
		var route := _route(parent, b)
		_shuffle(route)
		var spot := _first_clear_site(route, avoid, CANDIDATES)
		if spot != Vector3.INF:
			return spot
	# Ninguna ruta sirve: un nodo cualquiera que deje todo alcanzable. Así siempre hay barricada (GDD 6.10).
	var any: Array[int] = []
	for i in _nodes.size():
		any.append(i)
	_shuffle(any)
	return _first_clear_site(any, avoid, FALLBACK_CANDIDATES)


## Primer nodo de `nodes` que queda en un sitio libre y deja todo alcanzable; se prueban hasta `cap` sitios libres.
func _first_clear_site(nodes: Array[int], avoid: Array[Vector3], cap: int) -> Vector3:
	var tried := 0
	for c in nodes:
		if tried >= cap:
			break
		if not _clear_site(_nodes[c], avoid):
			continue
		tried += 1
		var extra: Array[Vector3] = [_nodes[c]]
		if all_targets_reachable(extra):
			return _nodes[c]
	return Vector3.INF


## Sitio libre para una barricada: lejos de pasos, salidas y puertas, de escaleras (huella de cada rampa) y de otras barricadas.
func _clear_site(point: Vector3, avoid: Array[Vector3]) -> bool:
	for t in _targets:
		if _flat(point, t) < TARGET_CLEAR_M:
			return false
	for d in _doorways:
		if _flat(point, d) < DOORWAY_CLEAR_M:
			return false
	var polys: Array = []
	for s: Dictionary in _stairs:
		polys.append_array(s["polys"])
	if FURNITURE.poly_distance_xz(polys, point) < RAMP_CLEAR_M:
		return false
	for p in avoid:
		if _flat(point, p) < SEPARATE_M:
			return false
	for p in barricade_positions():
		if _flat(point, p) < SEPARATE_M:
			return false
	return true


## Rejilla de nodos sobre la malla (una capa por piso) más los extremos de las escaleras; aristas validadas con la malla.
func _build_graph(floors: Array[float]) -> void:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for t in _targets:
		lo = Vector2(minf(lo.x, t.x), minf(lo.y, t.z))
		hi = Vector2(maxf(hi.x, t.x), maxf(hi.y, t.z))
	lo -= Vector2.ONE * MARGIN_M
	hi += Vector2.ONE * MARGIN_M
	var cols := int(ceil((hi.x - lo.x) / CELL_M))
	var rows := int(ceil((hi.y - lo.y) / CELL_M))
	var index := {} ## Vector3i(columna, piso, fila) -> índice del nodo
	for fi in floors.size():
		var f := floors[fi]
		for i in range(cols + 1):
			for k in range(rows + 1):
				var p := Vector3(lo.x + float(i) * CELL_M, f + 1.0, lo.y + float(k) * CELL_M)
				var q := NavigationServer3D.map_get_closest_point(_nav, p)
				if _flat(p, q) > ON_NAV_M or absf(q.y - f) > FLOOR_NAV_TOL_M:
					continue
				index[Vector3i(i, fi, k)] = _nodes.size()
				_nodes.append(q)
				_stair.append(false)
	var flights: Array[Vector2i] = [] ## (pie, nosing) de cada tramo: índices de sus nodos
	for flight: Dictionary in _stairs:
		var pair := Vector2i(-1, -1)
		for e in 2:
			var end: Vector3 = flight["bottom"] if e == 0 else flight["top"]
			var q := NavigationServer3D.map_get_closest_point(_nav, end)
			if _flat(q, end) <= CELL_M:
				pair[e] = _nodes.size()
				_nodes.append(q)
				_stair.append(true)
		flights.append(pair)
	# Puntos cada CELL_M a lo largo del camino de la malla entre pasos consecutivos: cubren rampas y pendientes (p. ej. el sótano).
	for i in range(_targets.size() - 1):
		var path := NavigationServer3D.map_get_path(_nav, NavigationServer3D.map_get_closest_point(_nav, _targets[i]), NavigationServer3D.map_get_closest_point(_nav, _targets[i + 1]), true)
		var acc := 0.0
		var next_at := CELL_M
		for k in range(1, path.size()):
			var seg := path[k - 1].distance_to(path[k])
			while seg > 0.0 and next_at <= acc + seg:
				_nodes.append(path[k - 1].lerp(path[k], (next_at - acc) / seg))
				_stair.append(true) ## conector: se une a los nodos cercanos de cualquier piso
				next_at += CELL_M
			acc += seg
	_adj.resize(_nodes.size())
	for i in _nodes.size():
		_adj[i] = []
	for key in index:
		var i: int = index[key]
		for di in range(-1, 2):
			for dk in range(-1, 2):
				if di == 0 and dk == 0:
					continue
				var other := Vector3i(key.x + di, key.y, key.z + dk)
				if index.has(other) and int(index[other]) > i and _link_ok(_nodes[i], _nodes[int(index[other])]):
					_link(i, int(index[other]))
	for pair in flights:
		if pair.x >= 0 and pair.y >= 0 and _link_ok(_nodes[pair.x], _nodes[pair.y]):
			_link(pair.x, pair.y) # el tramo sube de un piso al otro: pie y nosing unidos por la escalera
	# Extremos de escalera entre sí (también los descansillos intermedios, que no son piso de la ruta).
	for s in range(_nodes.size()):
		if not _stair[s]:
			continue
		for j in range(s + 1, _nodes.size()):
			if _stair[j] and _link_ok(_nodes[s], _nodes[j]):
				_link(s, j)
	# Nodos de pisos distintos muy juntos en planta (rampas y el sótano): solo si la malla los une casi en línea recta.
	var by_cell := {}
	for n in _nodes.size():
		var key := Vector2i(roundi(_nodes[n].x), roundi(_nodes[n].z))
		if not by_cell.has(key):
			by_cell[key] = []
		by_cell[key].append(n)
	for a in _nodes.size():
		var cell := Vector2i(roundi(_nodes[a].x), roundi(_nodes[a].z))
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				var key := Vector2i(cell.x + dx, cell.y + dz)
				if not by_cell.has(key):
					continue
				for b: int in by_cell[key]:
					var other_floor := absf(_nodes[a].y - _nodes[b].y) >= 0.5
					var stair_end := _stair[a] or _stair[b]
					if b <= a or (not other_floor and not stair_end) or _flat(_nodes[a], _nodes[b]) > STAIR_LINK_M or _adj[a].has(b):
						continue
					if _link_ok(_nodes[a], _nodes[b]):
						_link(a, b)


func _link(a: int, b: int) -> void:
	_adj[a].append(b)
	_adj[b].append(a)


## Una arista vale si la malla une los dos puntos casi en línea recta (no rodea muros ni cae a otro piso).
func _link_ok(a: Vector3, b: Vector3) -> bool:
	var path := NavigationServer3D.map_get_path(_nav, a, b, true)
	if path.size() < 2 or path[path.size() - 1].distance_to(b) > 0.5:
		return false
	var length := 0.0
	for k in range(1, path.size()):
		length += path[k - 1].distance_to(path[k])
	return length <= LINK_RATIO * a.distance_to(b) + LINK_SLACK_M


func _nearest_node(t: Vector3) -> int:
	var best := -1
	var best_d := INF
	for i in _nodes.size():
		if absf(_nodes[i].y - t.y) > FLOOR_NAV_TOL_M + 0.3:
			continue
		var d := _nodes[i].distance_to(t)
		if d < best_d:
			best_d = d
			best = i
	return best


## Nodos cerrados por las barricadas (más `extra`): a menos de BLOCK_M en horizontal y en el mismo piso.
func _blocked_mask(extra: Array[Vector3]) -> Array[bool]:
	var centers := barricade_positions()
	centers.append_array(extra)
	var mask: Array[bool] = []
	mask.resize(_nodes.size())
	for i in _nodes.size():
		mask[i] = false
		for c in centers:
			if _flat(_nodes[i], c) <= BLOCK_M and absf(_nodes[i].y - c.y) <= FLOOR_NAV_TOL_M + 0.3:
				mask[i] = true
				break
	return mask


## Búsqueda en anchura desde start: parent[i] = nodo previo (-1 en el origen, -2 si no se alcanza).
func _search(start: int, mask: Array[bool]) -> Array[int]:
	var parent: Array[int] = []
	parent.resize(_nodes.size())
	parent.fill(-2)
	if start < 0 or mask[start]:
		return parent
	parent[start] = -1
	var queue: Array[int] = [start]
	var head := 0
	while head < queue.size():
		var u := queue[head]
		head += 1
		for v in _adj[u]:
			if parent[v] == -2 and not mask[v]:
				parent[v] = u
				queue.append(v)
	return parent


## Nodos de la ruta del origen de la búsqueda hasta `end` (sin el origen), en orden inverso.
func _route(parent: Array[int], end: int) -> Array[int]:
	var out: Array[int] = []
	var cur := end
	while cur >= 0 and parent[cur] != -1:
		out.append(cur)
		cur = parent[cur]
	return out


func _shuffle(items: Array[int]) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := items[i]
		items[i] = items[j]
		items[j] = tmp


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Ascensor (GDD 6.11): no se puede usar; avisa que está fuera de servicio y su cuerpo bloquea el paso.
class ElevatorBlock extends Interactable:
	func _init() -> void:
		prompt = "Ascensor: fuera de servicio"


	func interact(_student: Student) -> void:
		Game.refuse("El ascensor está fuera de servicio.")
