extends Node
class_name MapController

var map_paths: Dictionary = {}
var current_map: Node = null
var current_map_name: String = ""
var location_lookup: Dictionary = {}
var _portal_info: Dictionary = {}

signal navigation_finished

var _portal_graph: AStar3D = AStar3D.new()
var _route_queue: Array = []
var _is_navigating: bool = false

@onready var gameStateController: GameStateController = %GameStateController
@onready var player: Node3D = get_node("/root/World/Player")

## Scans the 'res://data/maps' folder for .tscn files and populates `map_paths`.
func _scan_maps() -> void:
	map_paths.clear() # garante que não restem entradas velhas

	# 1. Vasculha todos os arquivos dentro de res://data/maps
	for file_name: String in ResourceLoader.list_directory("res://data/maps"):
		# 2. Só queremos cenas de mapa; ignore meta-files (.import, .tres, etc.)
		if not file_name.ends_with(".tscn"):
			continue

		# 3. Salva no dicionário usando o basename como chave
		# ex.: "MapA" -> "res://data/maps/MapA.tscn"
		var scene_path: String = "res://data/maps/%s" % file_name
		map_paths[file_name.get_basename()] = scene_path

	_build_location_lookup()
## Hides the existing Environment node under `/root/World`.
func _hide_world_environment() -> void:
	var env: Node3D = get_node_or_null("/root/World/Environment")
	if env:
		env.hide()

## Changes the currently loaded map to the given `map_name`, instancing it and populating portals.
func _change_map(map_name: String) -> void:
	if current_map:
		current_map.queue_free()
	var scene_path: String = map_paths.get(map_name, "")
	assert(scene_path != "", "MapController: Unknown map '%s'" % map_name)
	var packed: PackedScene = load(scene_path) as PackedScene
	current_map = packed.instantiate()
	add_child(current_map)
	current_map_name = map_name

func _collect_locations(node: Node, dest_dict: Dictionary, base_path: String) -> void:
	# calcula o path que será salvo
	var this_path: String = base_path # já vem preenchido com o caminho do pai
	if node is Portal or node is PointOfInterest:
		dest_dict[node.name] = NodePath(this_path)

	# percorre os filhos
	for child: Node in node.get_children():
		_collect_locations(child, dest_dict, "%s/%s" % [this_path, child.name])

## Gera `location_lookup` varrendo todos os mapas encontrados.
func _build_location_lookup() -> void:
	location_lookup.clear()

	for map_name_key: String in map_paths.keys():
		var packed_scene: PackedScene = load(map_paths[map_name_key]) as PackedScene
		var map_root: Node = packed_scene.instantiate()
		var dict_for_map: Dictionary = {}

		# percorre apenas os filhos diretos do nó-raiz do mapa
		for child_node: Node in map_root.get_children():
			_collect_rel_paths(child_node, dict_for_map, child_node.name)

		location_lookup[map_name_key] = dict_for_map
		map_root.queue_free()

# ---------------------------------------------------------------------------
# Varre recursivamente o mapa e grava o caminho relativo como String
# ---------------------------------------------------------------------------
func _collect_rel_paths(node: Node, dict: Dictionary, rel_path: String) -> void:
	if (node is Portal) or (node is PointOfInterest):
		dict[node.name] = NodePath(rel_path) # exemplo "Cidade/PortalPraPraça"

	for child: Node in node.get_children():
		var next_path: String = "%s/%s" % [rel_path, child.name]
		_collect_rel_paths(child, dict, next_path)

## Teleports the player by loading `destination_map`, then moving to `destination_portal_name`.
func teleport_to(destination_map: String, destination_portal_name: String = "") -> void:
	gameStateController.set_teleporting()
	_set_teleporting()
	_change_map(destination_map)
	if destination_portal_name != "":
		_move_player_to_portal(destination_portal_name)
	_hide_loading_screen()
	gameStateController.set_teleporting_closed()

## Moves the player to the global position of a Portal/POI in the current map.
func _move_player_to_portal(portal_name: String) -> void:
	assert(location_lookup.has(current_map_name),
		"MapController: no lookup entry for map '%s'" % current_map_name)
	var map_dict: Dictionary = location_lookup[current_map_name]
	assert(map_dict.has(portal_name),
		"MapController: Portal/POI '%s' not found in lookup" % portal_name)
	var rel_path: NodePath = map_dict[portal_name]
	var portal_node: Node3D = current_map.get_node(rel_path)
	assert(portal_node != null,
		"MapController: Node path '%s' not found in instantiated scene" % rel_path)
	player.global_transform.origin = portal_node.global_transform.origin

## Delegates to GameStateController to show the loading screen.
func _set_teleporting() -> void:
	gameStateController.set_current_state(gameStateController.State.TELEPORTING)

## Delegates to GameStateController to hide the loading screen.
func _hide_loading_screen() -> void:
	gameStateController.set_current_state(gameStateController.State.WALKING)

func _build_portal_graph() -> void:
	_portal_graph.clear()
	_portal_info.clear()
	var id: int = 0

	for map_key: String in map_paths.keys():
		var packed: PackedScene = load(map_paths[map_key]) as PackedScene
		var root: Node3D = packed.instantiate() as Node3D # fora da árvore

		for node_name: String in location_lookup[map_key].keys():
			var rel_path: String = location_lookup[map_key][node_name]
			var node: Node3D = root.get_node_or_null(rel_path)
			if node is Portal:
				var pos: Vector3 = node.transform.origin # ← sem global
				_portal_graph.add_point(id, pos)
				_portal_info[id] = {"map": map_key, "name": node_name} # grava
				id += 1
		root.queue_free()

	# conectar pares
	for pid: int in _portal_graph.get_point_ids():
		var data: Dictionary = _portal_info[pid]
		var src_map: String = data["map"]
		var src_name: String = data["name"]

		var packed: PackedScene = load(map_paths[src_map]) as PackedScene
		var root: Node = packed.instantiate()
		var rel_src: String = location_lookup[src_map][src_name]
		var src_portal: Portal = root.get_node_or_null(rel_src)

		if src_portal and src_portal.portal_data:
			var dst_id: int = _find_point_id(
				src_portal.portal_data.destination_map,
				src_portal.portal_data.destination_portal_name
			)
			if dst_id != -1 and not _portal_graph.are_points_connected(pid, dst_id):
				_portal_graph.connect_points(pid, dst_id, true)
		root.queue_free()
	
	# ---------- 3) Conectar portais no MESMO MAPA ----------
	var ids: PackedInt64Array = _portal_graph.get_point_ids()
	for i: int in ids:
		var info_i: Dictionary = _portal_info[i]
		for j: int in ids:
			if j <= i: # evita duplicar e auto-loop
				continue
			var info_j: Dictionary = _portal_info[j]
			if info_i["map"] == info_j["map"]:
				if not _portal_graph.are_points_connected(i, j):
					_portal_graph.connect_points(i, j, true)

func _debug_portal_graph() -> void:
	print("\n=== PORTAL GRAPH DEBUG ===")
	for pid: int in _portal_graph.get_point_ids():
		var info: Dictionary = _portal_info[pid]
		var conns: PackedInt64Array = _portal_graph.get_point_connections(pid)
		print("  id:", pid,
			  " map:", info["map"],
			  " name:", info["name"],
			  " pos:", _portal_graph.get_point_position(pid),
			  " ->", conns)
	print("=== END GRAPH ===\n")
	return

func _portal_repr(id: int) -> String:
	if not _portal_info.has(id):
		return "<none>"
	var info: Dictionary = _portal_info[id]
	return "%d(%s/%s)" % [id, info["map"], info["name"]]


func start_navigation(dest_map: String, dest_name: String) -> void:
	_route_queue.clear()

	# ────────────── 1) destino está no mapa atual  ──────────────
	if dest_map == current_map_name:
		if not location_lookup.has(dest_map) or \
		   not location_lookup[dest_map].has(dest_name):
			push_error("MapController: destino não existe no lookup")
			return

		var rel_path: NodePath = location_lookup[dest_map][dest_name]
		var dest_pos: Vector3 = _get_current_map_position(rel_path)

		player.enable_autopilot(dest_pos) # navega direto
		_is_navigating = true
		gameStateController.set_current_state(gameStateController.State.NAVIGATING)
		return

	# ────────────── 2) destino em OUTRO mapa ──────────────
	# 2.1  achar o portal de destino (goal_id)
	var goal_id: int = _find_point_id(dest_map, dest_name)
	if goal_id == -1:
		# se o nome é um POI, usa portal mais próximo do POI
		if not location_lookup.has(dest_map) or \
		   not location_lookup[dest_map].has(dest_name):
			push_error("MapController: destino não existe no lookup")
			return
		var poi_rel: NodePath = location_lookup[dest_map][dest_name]
		goal_id = _find_nearest_portal_id(dest_map, poi_rel)
		if goal_id == -1:
			push_error("MapController: mapa '%s' não possui portais" % dest_map)
			return

	# 2.2  escolher o portal de partida que realmente chega lá
	var best: Dictionary = _find_best_start_portal_path(goal_id) # { start_id, id_path }
	if best.start_id == -1:
		push_error("MapController: nenhum portal de '%s' alcança o destino" % current_map_name)
		return

	var id_path: PackedInt64Array = best.id_path
	if id_path.is_empty():
		push_error("MapController: sem rota entre os mapas")
		return

	# ────────────── 3) transforma id_path em rota (_route_queue) ──────────────
	for id_val: int in id_path:
		var info: Dictionary = _portal_info[id_val] # {map, name}
		var rel_path: NodePath = location_lookup[info.map][info.name]
		_route_queue.append({
			"map": info.map,
			"name": info.name,
			"point": _get_absolute_position(info.map, rel_path)
		})

	# ponto final (POI ou portal)
	var final_rel: NodePath = location_lookup[dest_map][dest_name]
	_route_queue.append({
		"map": dest_map,
		"name": dest_name,
		"point": _get_absolute_position(dest_map, final_rel)
	})

	_is_navigating = true
	gameStateController.set_current_state(gameStateController.State.NAVIGATING)
	_inject_next_leg()

func _find_best_start_portal_path(goal_id: int) -> Dictionary:
	# Retorna { "start_id": int, "id_path": PackedInt64Array } ou { "start_id": -1 }
	var best_dist: float = INF
	var best: Dictionary = {"start_id": - 1, "id_path": PackedInt64Array()}
	var player_pos: Vector3 = player.global_transform.origin

	for pid: int in _portal_graph.get_point_ids():
		var info: Dictionary = _portal_info[pid]
		if info["map"] != current_map_name:
			continue # só portais do mapa atual

		var path: PackedInt64Array = _portal_graph.get_id_path(pid, goal_id)
		if path.is_empty():
			continue # não leva ao destino

		var dist: float = player_pos.distance_to(_portal_graph.get_point_position(pid))
		if dist < best_dist:
			best_dist = dist
			best = {"start_id": pid, "id_path": path}
	return best


func _get_absolute_position(map_key: String, rel_path: NodePath) -> Vector3:
	var packed: PackedScene = load(map_paths[map_key]) as PackedScene
	var root: Node3D = packed.instantiate() as Node3D
	var node: Node3D = root.get_node_or_null(rel_path)
	var pos: Vector3 = node.transform.origin # local = global p/ root
	root.queue_free()
	return pos

func _inject_next_leg() -> void:
	if _route_queue.is_empty():
		_is_navigating = false
		gameStateController.set_current_state(gameStateController.State.WALKING)
		emit_signal("navigation_finished")
		return

	var leg: Dictionary = _route_queue.pop_front()

	if leg["map"] != current_map_name:
		# Troca de mapa via teleporte
		teleport_to(leg["map"], leg["name"])
		call_deferred("_inject_next_leg")
	else:
		player.enable_autopilot(leg["point"])


# ---------------------------------------------------------------------------
# Retorna o nó Portal/POI que já está carregado no mapa atual.
# Para outros mapas devolve null (será resolvido mais tarde, quando o mapa carregar).
# ---------------------------------------------------------------------------
func _get_node_from_lookup(map_key: String, node_name: String) -> Node3D:
	if map_key == current_map_name and current_map:
		var rel_path: String = location_lookup[map_key].get(node_name, "")
		if rel_path != "":
			return current_map.get_node_or_null(rel_path)
	return null


# ---------------------------------------------------------------------------
# Acha o id de um portal no grafo dado (map, nome). Devolve -1 se não existir.
# ---------------------------------------------------------------------------
func _find_point_id(map_key: String, node_name: String) -> int:
	for pid: int in _portal_graph.get_point_ids():
		if not _portal_info.has(pid):
			continue # segurança extra

		var info: Dictionary = _portal_info[pid]
		if info["map"] == map_key and info["name"] == node_name:
			return pid
	return -1

# ---------------------------------------------------------------------------
# Procura o portal mais próximo do jogador no grafo.
# ---------------------------------------------------------------------------
func _find_closest_portal_id_to_player() -> int:
	var best_id: int = -1
	var best_dist: float = INF
	var player_pos: Vector3 = player.global_transform.origin
	for pid: int in _portal_graph.get_point_ids():
		var dist: float = player_pos.distance_to(_portal_graph.get_point_position(pid))
		if dist < best_dist:
			best_dist = dist
			best_id = pid
	return best_id

func _find_nearest_portal_id(map_key: String, rel_path_target: String) -> int:
	# posição do destino (POI ou bloco)
	var target_pos: Vector3 = _get_absolute_position(map_key, rel_path_target)
	var best_id: int = -1
	var best_dist: float = INF

	for pid: int in _portal_graph.get_point_ids():
		var info: Dictionary = _portal_info[pid]
		if info["map"] != map_key:
			continue
		var portal_pos: Vector3 = _portal_graph.get_point_position(pid)
		var d: float = target_pos.distance_to(portal_pos)
		if d < best_dist:
			best_dist = d
			best_id = pid
	return best_id

func _get_current_map_position(rel_path: String) -> Vector3:
	var node: Node3D = current_map.get_node_or_null(rel_path)
	return node.global_transform.origin

## Called when the node enters the scene tree: validates dependencies, hides world
# environment, scans available maps, and loads the first one by default.
func _ready() -> void:
	assert(gameStateController != null, "MapController: GameStateController not found in scene")
	_hide_world_environment()
	_scan_maps()

	if map_paths.size() > 0:
		var first_map: String = map_paths.keys()[0]
		_change_map(first_map)
	else:
		push_error("MapController: No maps found in 'res://data/maps'")
	
	_build_portal_graph()
	

func _process(_delta: float) -> void:
	if _is_navigating and player.autopilot_arrived():
		_inject_next_leg()
