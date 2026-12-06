extends Node
## Diagnóstico (T3, etapa 2): por qué la sala del paso 3 (N4-SECRETARIA, sigilo) no recibe 2 escondites. Imprime las piezas de
## mobiliario de la sala y, para cada punto de apoyo (lee) de sus piezas, el primer filtro de main.gd que lo descarta.
## Ejecutar: godot --headless --path juego res://scenes/tests/diag_escondites.tscn

const MAIN := preload("res://scenes/main.tscn")
const ROOM := 2 ## índice de ROUTE_ROOM_KINDS: la secretaría (paso p4)


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	var main := MAIN.instantiate()
	add_child(main)
	for i in 300:
		await get_tree().physics_frame
	var center: Vector3 = main._walkable(main._demo_pos(main.ROUTE_ROOM_KINDS[ROOM][0]))
	print("DIAG centro sala %s = %s" % [main.ROUTE_ROOM_KINDS[ROOM][0], str(center)])
	var pieces: Array = main._world.find_children("Mueble_*", "StaticBody3D", true, false)
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var exclude: Array = main.call("_snap_exclusions")
	for piece_v in pieces:
		var piece := piece_v as StaticBody3D
		if int(piece.get_meta("sala", -1)) != ROOM:
			continue
		var kind: String = str(FURNITURE_KIND(piece))
		print("DIAG pieza %s tipo=%s en %s" % [piece.name, kind, str(piece.global_position)])
		for point in piece_lee(piece):
			var walk: Vector3 = main._walkable(point)
			var why := "ok"
			var d: float = Vector2(walk.x - center.x, walk.z - center.z).length()
			if d > 4.5:
				why = "lejos del centro (%.2f)" % d
			elif absf(walk.y - center.y) > 0.5:
				why = "otro piso (%.2f)" % (walk.y - center.y)
			else:
				var nearest := 99.0
				var who := ""
				for p in main._all_points():
					var dd: float = Vector2(walk.x - p.global_position.x, walk.z - p.global_position.z).length()
					if dd < nearest:
						nearest = dd
						who = p.step_id
				if nearest < 1.2:
					why = "tapa pieza de misión/ruta %s (%.2f)" % [who, nearest]
				else:
					for node in main.get_tree().get_nodes_in_group("notas"):
						var dn: float = Vector2(walk.x - node.global_position.x, walk.z - node.global_position.z).length()
						if dn < 1.2:
							why = "tapa una nota (%.2f)" % dn
					if why == "ok" and not FURNITURE_OPEN(main, walk, exclude):
						why = "sin hueco libre de 0.8 x 0.8 m"
			print("  lee %s -> %s" % [str(walk), why])
	var cerca := 0
	for h in main.get_tree().get_nodes_in_group("hide_spots"):
		if _near(h, center):
			cerca += 1
	print("DIAG escondites a menos de 4.5 m del centro: %d" % cerca)
	get_tree().quit(0)


func _near(n: Node, c: Vector3) -> bool:
	return Vector2((n as Node3D).global_position.x - c.x, (n as Node3D).global_position.z - c.z).length() < 4.5


func FURNITURE_KIND(piece: Node) -> String:
	return str(load("res://scripts/world/furniture.gd").piece_kind(piece))


func piece_lee(piece: StaticBody3D) -> Array:
	return load("res://scripts/world/furniture.gd").lee_points(piece, 0.6)


func FURNITURE_OPEN(main: Node, walk: Vector3, exclude: Array) -> bool:
	return load("res://scripts/world/furniture.gd").open_spot(main.get_world_3d().direct_space_state, walk, exclude)
