extends Node
## Prueba de humo de la escena principal: el mapa carga, el estudiante queda sobre el suelo
## y el fantasma se mueve. Ejecutar: godot --headless res://scenes/tests/test_smoke.tscn
## Incluye la alcanzabilidad desde el spawn (A2, GDD 6.11).

const MAIN := preload("res://scenes/main.tscn")
## Piso de cada paso de la ruta según el orden de pisos del GDD 8.2 (p3, p3, p4, p2, p1, subsuelo, p3, p1).
## Alturas de piso del edificio real (building_builder.gd, level_y; 03 §5): p1 3.5 m, p2 7.0 m, p3 10.5 m,
## p4 14.0 m, subsuelo 0.0 m.
const GDD_ROUTE_FLOORS := [10.5, 10.5, 14.0, 7.0, 3.5, 0.0, 10.5, 3.5]
## Sotáno (SS, 0.00 m): el único piso bajo el de planta baja; los pisos 1 a 4 están a 3.5 m o más.
const BASEMENT_MAX_M := 0.5
const FLOOR_TOL_M := 0.5
const LEVEL_CHANGE_M := 1.0 ## diferencia de altura que cuenta como cambio de piso
const MIN_LEVEL_CHANGES := 4


func _ready() -> void:
	var failures := 0
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 0.0 # 10:00 p. m.: primer tramo, el fantasma todavía no está (S8, GDD 6.9)
	var main := MAIN.instantiate()
	add_child(main)
	# Esperar a que la física y el mapa se estabilicen.
	for i in 240:
		await get_tree().physics_frame

	var student: Student = main.student
	var ghost: Ghost = main.ghost
	if student == null or ghost == null:
		print("FAIL - no se crearon el estudiante o el fantasma")
		get_tree().quit(1)
		return
	# S8 (GDD 6.9): en el primer tramo horario el fantasma está ausente (tramo 0): no se ve y no persigue.
	var absent: bool = Game.ghost_tier() == 0 and not ghost.visible and ghost.state == Ghost.State.VIGILIA
	print("%s - a las 10:00 p. m. el fantasma está ausente (tramo %d, visible %s)" % ["ok  " if absent else "FAIL", Game.ghost_tier(), str(ghost.visible)])
	if not absent:
		failures += 1
	# A las 12:00 a. m. el reloj entra al tramo 1 (S8): el fantasma se activa.
	Game.game_minutes = 120.0
	var start_distance := ghost.global_position.distance_to(student.global_position)
	var ghost_from := ghost.global_position
	var ghost_path := 0.0 ## metros recorridos por el fantasma; la vigilia vaga a azar, así que la distancia en línea recta no basta
	var ghost_prev := ghost.global_position
	for i in 300:
		await get_tree().physics_frame
		ghost_path += ghost_prev.distance_to(ghost.global_position)
		ghost_prev = ghost.global_position

	var on_floor := student.is_on_floor()
	print("%s - estudiante sobre el suelo (pos %s)" % ["ok  " if on_floor else "FAIL", str(student.global_position)])
	if not on_floor:
		failures += 1

	var finite := is_finite(student.global_position.x) and is_finite(student.global_position.y)
	print("%s - posición finita" % ["ok  " if finite else "FAIL"])
	if not finite:
		failures += 1

	var ghost_ok := ghost.state in [Ghost.State.VIGILIA, Ghost.State.ACECHO, Ghost.State.PERSECUCION, Ghost.State.REGRESO]
	print("%s - el fantasma tiene un estado válido (%d)" % ["ok  " if ghost_ok else "FAIL", ghost.state])
	if not ghost_ok:
		failures += 1

	var end_distance := ghost.global_position.distance_to(student.global_position)
	var traveled := ghost.global_position.distance_to(ghost_from)
	var ghost_moved := ghost_path > 1.0
	print("%s - el fantasma se desplaza por el mapa (recorrió %.2f m por el mapa, a %.2f m del punto de partida; distancia al estudiante %.2f -> %.2f m)" % ["ok  " if ghost_moved else "FAIL", ghost_path, traveled, start_distance, end_distance])
	if not ghost_moved:
		failures += 1

	var nav_map: RID = main.get_world_3d().navigation_map
	var worst := 0.0
	for point: Interactable in main._points:
		var c := NavigationServer3D.map_get_closest_point(nav_map, point.global_position)
		worst = maxf(worst, Vector2(c.x, c.z).distance_to(Vector2(point.global_position.x, point.global_position.z)))
	var reachable: bool = main._points.size() == 8 and worst < 0.5
	print("%s - los 8 pasos están sobre zona caminable (peor desvío %.2f m)" % ["ok  " if reachable else "FAIL", worst])
	if not reachable:
		failures += 1

	var part_worst := 0.0
	var part_count := 0
	var parts_by_step := {}
	for m: Mission in main._missions:
		for part: Interactable in m.parts:
			part_count += 1
			parts_by_step[m.step_id] = int(parts_by_step.get(m.step_id, 0)) + 1
			var pc := NavigationServer3D.map_get_closest_point(nav_map, part.global_position)
			part_worst = maxf(part_worst, Vector2(pc.x, pc.z).distance_to(Vector2(part.global_position.x, part.global_position.z)))
	# Piezas por misión: la búsqueda de la sala de estudio tiene 4 puntos (S3); el data center, UN panel de breakers (S9); el circuito
	# del aula, 3 entradas y la salida (S4.5); la búsqueda del sótano, 4 cajas con linterna (S4.6); la PC de la secretaría, una
	# pieza para copiar el archivo (S4.3, sigilo de ruta). Total 4 + 1 + 1 + 4 + 4 = 14.
	const PARTS_BY_STEP := {"p3_sala_estudio_llave": 4, "p4_secretaria_herramienta": 1, "p2_coordinacion_herramienta": 1, "p1_aula_herramienta": 4, "subsuelo_almacen_herramienta": 4}
	var steps_ok := true
	for step: String in PARTS_BY_STEP:
		if int(parts_by_step.get(step, 0)) != int(PARTS_BY_STEP[step]):
			steps_ok = false
	var expected_total := 0
	for step: String in PARTS_BY_STEP:
		expected_total += int(PARTS_BY_STEP[step])
	var parts_ok: bool = steps_ok and part_count == expected_total and part_worst < 0.5
	print("%s - las %d piezas de misión están sobre zona caminable (hay %d: %s; peor desvío %.2f m)" % ["ok  " if parts_ok else "FAIL", expected_total, part_count, str(parts_by_step), part_worst])
	if not parts_ok:
		failures += 1

	failures += _check_reachability(main, student)
	failures += _check_route_levels(main)

	var next := Game.next_step_id()
	var only_current := true
	var optional_catalog = load("res://scripts/missions/optional_missions.gd") # T6: las opcionales (GDD 6.8) son visibles desde el inicio, no por orden de ruta
	for point: Interactable in main._all_points():
		if point.visible and point.step_id != next and optional_catalog.find(point.step_id).is_empty():
			only_current = false
	print("%s - solo son visibles las piezas del paso actual (%s)" % ["ok  " if only_current else "FAIL", next])
	if not only_current:
		failures += 1

	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALLOS" % failures))
	get_tree().quit(1 if failures > 0 else 0)


## A2 (GDD 6.11): desde el spawn hay camino por la malla hasta cada pieza de misión, cada zona segura
## y la puerta de salida, y el camino termina a 0.5 m o menos del destino. Devuelve el número de fallos.
func _check_reachability(main: Node, student: Student) -> int:
	var nav_map: RID = main.get_world_3d().navigation_map
	var start: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, student.global_position)
	var targets: Array = [] # pares [nombre, punto de la malla donde queda el destino]
	for m: Mission in main._missions:
		for part: Interactable in m.parts:
			targets.append(["pieza %s" % part.name, part.global_position])
	for zone: SafeZone in main.find_children("*", "SafeZone", true, false):
		targets.append(["zona %s" % zone.zone_id, zone.global_position])
	var exit_point: Interactable = main._anchor("p1_hall_salida")
	targets.append(["salida", exit_point.global_position])
	var service_point: Interactable = main._anchor("p1_puerta_servicio") # segunda salida del piso 1 (GDD 6.11)
	targets.append(["salida de servicio", service_point.global_position])
	var final_key := main.find_child("LlaveFinal", true, false) as Node3D # llave final (GDD 6.11), aunque aún no sea visible
	if final_key != null:
		targets.append(["llave final", final_key.global_position])

	var failures := 0
	for t in targets:
		var label: String = t[0]
		var raw: Vector3 = t[1]
		var dest: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, raw)
		var path: PackedVector3Array = NavigationServer3D.map_get_path(nav_map, start, dest, true)
		var gap := INF if path.is_empty() else path[path.size() - 1].distance_to(dest)
		if gap > 0.5:
			failures += 1
			print("FAIL - %s inalcanzable desde el spawn (el camino se queda a %.2f m; inicio %s, destino %s, último punto %s)" % [label, gap, str(start), str(dest), str(path[path.size() - 1] if not path.is_empty() else null)])
	print("%s - %d destinos alcanzables desde el spawn (piezas, zonas y salida; fallos %d)" % ["ok  " if failures == 0 else "FAIL", targets.size(), failures])
	return failures


## A4 (GDD 8.2): el piso real de cada paso sigue el orden del GDD, hay al menos 4 cambios de piso entre
## pasos consecutivos, cada piso usado tiene una zona segura (GDD 6.5) y cada pieza de misión queda en el
## piso de su paso. El piso de un punto es su altura menos 0.6 m (punto = zona caminable - 0.4; caminable = piso + 1).
## Devuelve el número de fallos.
func _check_route_levels(main: Node) -> int:
	var failures := 0
	var floors: Array[float] = []
	for point: Interactable in main._points:
		floors.append(point.global_position.y - 0.6)
	var labels: Array[String] = []
	for point: Interactable in main._points:
		labels.append(point.step_id)

	for i in floors.size():
		var ok := absf(floors[i] - GDD_ROUTE_FLOORS[i]) < FLOOR_TOL_M
		if not ok:
			failures += 1
			print("FAIL - paso %d (%s) está en el piso %.2f m; el GDD 8.2 pide %.1f m" % [i + 1, labels[i], floors[i], GDD_ROUTE_FLOORS[i]])
	var on_route := 0
	for i in floors.size():
		if absf(floors[i] - GDD_ROUTE_FLOORS[i]) < FLOOR_TOL_M:
			on_route += 1
	print("%s - %d de %d pasos están en el piso que pide el GDD 8.2" % ["ok  " if on_route == floors.size() else "FAIL", on_route, floors.size()])

	var changes := 0
	for i in range(floors.size() - 1):
		if absf(floors[i + 1] - floors[i]) >= LEVEL_CHANGE_M:
			changes += 1
	var changes_ok := changes >= MIN_LEVEL_CHANGES
	print("%s - cambios de piso entre pasos consecutivos: %d (mínimo %d)" % ["ok  " if changes_ok else "FAIL", changes, MIN_LEVEL_CHANGES])
	if not changes_ok:
		failures += 1

	# GDD 6.5 (T4): zona segura en los pisos 1 a 4; el subsuelo no tiene (es el lugar más tenso). Antes se exigía también en el sótano.
	for floor_m in floors:
		var zone_ok := false
		for zone: SafeZone in main.find_children("*", "SafeZone", true, false):
			if absf(zone.global_position.y - floor_m) < FLOOR_TOL_M:
				zone_ok = true
		if floor_m < BASEMENT_MAX_M:
			if zone_ok:
				failures += 1
				print("FAIL - el sótano (%.2f m) tiene zona segura y el GDD 6.5 no la pone" % floor_m)
		elif not zone_ok:
			failures += 1
			print("FAIL - el piso %.2f m no tiene zona segura" % floor_m)

	var parts_ok := true
	for m: Mission in main._missions:
		var idx := labels.find(m.step_id)
		for part: Interactable in m.parts:
			if idx < 0 or absf((part.global_position.y - 0.6) - floors[idx]) >= FLOOR_TOL_M:
				parts_ok = false
				failures += 1
				print("FAIL - la pieza %s no está en el piso de su paso (%s)" % [part.name, m.step_id])
	print("%s - las piezas de misión están en el piso de su paso" % ["ok  " if parts_ok else "FAIL"])
	return failures

