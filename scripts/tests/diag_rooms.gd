extends Node
## Diagnóstico (D2): mapa ASCII de cada sala de la ruta con la partida real.
## '.' caminable, '#' pared (capa 1), 'F' mueble (capa 2), 'k' a menos de 1 m de un punto a conservar, ' ' fuera de la malla.

const MAIN := preload("res://scenes/main.tscn")
const HALF_M := 7.0
const STEP_M := 0.5


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	var main := MAIN.instantiate()
	add_child(main)
	for i in 300:
		await get_tree().physics_frame
	var fur: Array[Node] = main.find_children("Mueble_*", "StaticBody3D", true, false)
	var per := {}
	for f in fur:
		per[str(f.get_meta("sala", -1))] = int(per.get(str(f.get_meta("sala", -1)), 0)) + 1
	print("DIAG muebles en el arbol: %d %s" % [fur.size(), str(per)])
	var kids := 0
	var names: Array[String] = []
	for c in main._world.get_children():
		if c is StaticBody3D:
			kids += 1
			names.append("%s:%s" % [c.name, str(c.get_meta("sala", -1))])
	print("DIAG hijos StaticBody3D de _world: %d -> %s" % [kids, ", ".join(names)])
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var keep: Array[Vector3] = main._keep_clear_points()
	var nav_map: RID = main.get_world_3d().navigation_map
	for room: Array in main.ROUTE_ROOM_KINDS:
		var c: Vector3 = main._walkable(main._demo_pos(room[0]))
		print("SALA %s kind=%s centro=%s y=%.2f" % [room[0], room[1], str(c), c.y])
		var z := -HALF_M
		while z <= HALF_M + 0.01:
			var line := ""
			var x := -HALF_M
			while x <= HALF_M + 0.01:
				var p := Vector3(c.x + x, c.y - 0.9, c.z + z)
				var nav := NavigationServer3D.map_get_closest_point(nav_map, p + Vector3(0, 0.9, 0))
				var ch := " "
				if Vector2(nav.x - p.x, nav.z - p.z).length() < 0.3 and absf(nav.y - p.y) < 1.0:
					ch = "."
				var q := PhysicsShapeQueryParameters3D.new()
				var box := BoxShape3D.new()
				box.size = Vector3(0.1, 0.1, 0.1)
				q.shape = box
				q.transform = Transform3D(Basis(), p + Vector3(0, 0.9, 0))
				q.collision_mask = 1
				if not space.intersect_shape(q, 1).is_empty():
					ch = "#"
				q.collision_mask = 2
				if not space.intersect_shape(q, 1).is_empty():
					ch = "F"
				if ch == "." or ch == " ":
					for k in keep:
						if Vector2(k.x - p.x, k.z - p.z).length() < 1.0:
							ch = "k"
							break
				line += ch
				x += STEP_M
			print("  |%s|" % line)
			z += STEP_M
	get_tree().quit(0)
