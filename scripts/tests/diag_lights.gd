extends Node
## Diagnóstico (D5): luces y pizarras cerca de cada sala de la ruta (partida real, sin ventana).

const MAIN := preload("res://scenes/main.tscn")


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	var main := MAIN.instantiate()
	add_child(main)
	for i in 300:
		await get_tree().physics_frame
	for b in main.find_children("Pizarra_*", "Node3D", true, false):
		print("PIZARRA %s sala %s pos %s z %s" % [b.name, str(b.get_meta("sala")), str((b as Node3D).global_position), str((b as Node3D).global_transform.basis.z)])
	for entry in main.ROUTE_ROOM_KINDS:
		var c: Vector3 = main._walkable(main._demo_pos(entry[0]))
		for l in main.find_children("*", "Light3D", true, false):
			var light := l as Light3D
			var d := Vector2(light.global_position.x - c.x, light.global_position.z - c.z).length()
			if d < 9.0 and absf(light.global_position.y - c.y) < 4.0:
				print("LUZ cerca de %s: %s %s energia %.2f rango %s d=%.2f pos %s" % [entry[0], light.name, light.get_class(), light.light_energy, str(light.get("omni_range")), d, str(light.global_position)])
	var map_root := main.find_child("Bloco C", true, false)
	for node in main.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		var mat := mi.get_active_material(0) as StandardMaterial3D
		var unsh := mat != null and mat.emission_enabled
		if unsh:
			var box: AABB = mi.global_transform * mi.get_aabb()
			print("EMIS %s surf %d min_y %.2f max_y %.2f center_y %.2f energia %.2f albedo %s" % [mi.get_path(), mi.mesh.get_surface_count(), box.position.y, box.end.y, box.get_center().y, mat.emission_energy_multiplier, str(mat.albedo_color)])
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var cam: Vector3 = main._walkable(main._demo_pos("subsuelo_almacen_herramienta")) + Vector3(0, 0, 3)
	for dir in [Vector3.DOWN, Vector3.FORWARD, Vector3.BACK, Vector3.RIGHT]:
		var q := PhysicsRayQueryParameters3D.create(cam + Vector3(0, 1.6, 0), cam + Vector3(0, 1.6, 0) + dir * 8.0)
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			print("RAY %s sin golpe" % str(dir))
			continue
		var col := hit["collider"] as Node
		var mesh := col.find_child("*", true, false)
		var info := ""
		var holders: Array[Node] = [col.get_parent()]
		holders.append_array(col.find_children("*", "MeshInstance3D", true, false))
		for mi in holders:
			if not (mi is MeshInstance3D):
				continue
			var mesh_i := mi as MeshInstance3D
			print("  mesh %s override %s surf %d" % [mesh_i.name, str(mesh_i.material_override), mesh_i.get_surface_override_material_count()])
			var m := mesh_i.get_active_material(0)
			if m is BaseMaterial3D:
				var bm := m as BaseMaterial3D
				info = "mat %s albedo %s emision %s energia %.2f unshaded %s" % [m.get_class(), str(bm.albedo_color), str(bm.emission_enabled), bm.emission_energy_multiplier, str(bm.shading_mode)]
			else:
				info = "mat %s override %s" % [str(m), str(mesh_i.material_override)]
			break
		print("RAY %s golpe %s (%s) padre %s %s pos %s" % [str(dir), col.name, col.get_class(), str(col.get_parent().name), info, str(hit["position"])])

	var near: Array[String] = []
	for node in main.find_children("*", "Node3D", true, false):
		var n3 := node as Node3D
		if n3.global_position.distance_to(Vector3(0, 1.5, -5.58)) < 1.6 and n3.get_parent() != null:
			near.append("%s(%s)" % [n3.name, n3.get_class()])
	print("CERCA DE PIZARRA_4: %s" % ", ".join(near))
	var lab: Vector3 = main._walkable(main._demo_pos("p2_coordinacion_herramienta"))
	for node in main.find_children("Mueble_*", "StaticBody3D", true, false):
		var n3 := node as Node3D
		if Vector2(n3.global_position.x - lab.x, n3.global_position.z - lab.z).length() < 6.0:
			print("MUEBLE %s sala %s pos %s size %s" % [n3.name, str(n3.get_meta("sala")), str(n3.global_position), str((n3.get_child(0) as CollisionShape3D).shape.get("size") if n3.get_child_count() > 0 else "")])
	get_tree().quit(0)
