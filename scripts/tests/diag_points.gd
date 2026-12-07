extends Node
## Diagnóstico: suelo bajo cada punto de la ruta y zonas seguras, y alcance de la malla de navegación (edificio real).

func _ready() -> void:
	var map := (load("res://scenes/mapa/edificio_real.tscn") as PackedScene).instantiate()
	add_child(map)
	for i in 30:
		await get_tree().physics_frame
	var space := get_viewport().world_3d.direct_space_state
	var nav_map := get_viewport().world_3d.navigation_map
	var main_script := load("res://scripts/main.gd")
	var pts: Array = []
	for e in main_script.DEMO_POINTS:
		pts.append([e[0], Vector3(e[2], e[3], e[4])])
	for e in main_script.SAFE_ZONES:
		pts.append(["safe_" + e[0], Vector3(e[1], e[2], e[3])])
	pts.append(["spawn_room", main_script.SPAWN_ROOM])
	for p in pts:
		var v: Vector3 = p[1]
		var hits: Array[String] = []
		var from := Vector3(v.x, 40.0, v.z)
		for k in 8:
			var q := PhysicsRayQueryParameters3D.create(from, Vector3(v.x, -20.0, v.z))
			var h := space.intersect_ray(q)
			if h.is_empty():
				break
			hits.append("%.2f" % h["position"].y)
			from = h["position"] - Vector3(0, 0.05, 0)
		var nav := NavigationServer3D.map_get_closest_point(nav_map, v)
		print("PT %s target_y=%.2f floors=[%s] nav_closest=%s dist=%.2f" % [p[0], v.y, ", ".join(hits), str(nav), nav.distance_to(v)])
	get_tree().quit()
