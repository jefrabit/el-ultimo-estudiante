extends Node
## Prueba del mundo (T4, GDD 6.5, 6.9, 6.10, 6.11, 6.12): zonas seguras por piso (sin sótano), ocultas hasta entrar
## (Novato, todas visibles), puerta que se cierra por dentro y bloquea al fantasma, relojes junto a la escalera,
## cambio del edificio tras la muerte con todas las rutas alcanzables y ascensor fuera de servicio.
## Ejecutar desde juego/:  timeout 300 godot --headless --path . res://scenes/tests/test_mundo.tscn

const MAIN := preload("res://scenes/main.tscn")
const FURNITURE := preload("res://scripts/world/furniture.gd")
const FLOORS := [3.5, 7.0, 10.5, 14.0] ## pisos 1 a 4 del edificio real (building_builder level_y; 03 §5)
const FLOOR_TOL_M := 0.5
const CLOCK_NEXT_TO_STAIR_M := 5.0 ## un reloj junto a la escalera: a 5 m o menos de un pie o nosing de su piso
const ZONE_SIDE_M := 2.0 ## la zona mide 4 m de lado: la mitad está a 2 m del centro
const SETTLE_FRAMES := 240
const PLACEMENTS := 30 ## colocaciones de barricada (cada muerte coloca una) que se comprueban
const BARRICADE_HALF_M := 0.6 ## media arista de la caja de la barricada (1.2 m)
const RAMP_CLEAR_M := 3.0 ## la barricada queda a este alcance horizontal o más de cada escalera, incluidos sus descansillos
const RAMP_MARGIN_M := 1.0 ## y su caja no toca la huella de una rampa con este margen (escaleras-rampa S1)
const DOOR_CLEAR_M := 4.0 ## ni a este alcance de una zona segura o de una salida (su puerta va a 2 m del centro)

var _failures := 0
var _main: Node
var _student: Student


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 60.0
	_main = MAIN.instantiate()
	add_child(_main)
	for i in SETTLE_FRAMES:
		await get_tree().physics_frame
	_student = _main.get("student") as Student
	_main.get("ghost").process_mode = Node.PROCESS_MODE_DISABLED
	if _student == null:
		_check(false, "se crea el estudiante")
	else:
		await _run()
	print("RESULTADO: %s" % ("OK" if _failures == 0 else "FALLO (%d)" % _failures))
	get_tree().quit(1 if _failures > 0 else 0)


func _check(ok: bool, text: String) -> void:
	if ok:
		print("ok   - " + text)
	else:
		_failures += 1
		print("FAIL - " + text)


func _run() -> void:
	print("GDD 6.5 Zonas seguras: una por piso 1 a 4, ninguna en el sótano")
	_test_zones_per_floor()
	print("GDD 6.5 Ocultas hasta entrar; Novato las muestra todas")
	await _test_discovery()
	print("GDD 6.5 Puerta que se cierra por dentro; el fantasma no entra")
	await _test_door_blocks_ghost()
	print("GDD 6.9 Relojes junto a la escalera")
	_test_clocks_next_to_stairs()
	print("GDD 6.10, 6.12 La muerte cambia el edificio y deja todo alcanzable")
	await _test_death_changes_building()
	print("GDD 6.11 Ascensor no jugable")
	_test_elevator_blocked()
	print("escaleras-rampa S1: las barricadas nunca cierran una escalera ni una puerta (%d colocaciones)" % PLACEMENTS)
	_test_barricades_clear_of_stairs()


func _zones() -> Array:
	return _main.find_children("*", "SafeZone", true, false)


func _test_zones_per_floor() -> void:
	var zones := _zones()
	_check(zones.size() == FLOORS.size(), "hay una zona segura por piso 1 a 4 (%d zonas)" % zones.size())
	var basement := false
	for z in zones:
		if (z as Node3D).global_position.y < -0.5:
			basement = true
	_check(not basement, "ninguna zona segura en el sótano")
	for f in FLOORS:
		var count := 0
		for z in zones:
			if absf((z as Node3D).global_position.y - f) < FLOOR_TOL_M:
				count += 1
		_check(count == 1, "el piso %.2f m tiene exactamente una zona segura (%d)" % [f, count])
	for z in zones:
		var edificio = _main.get("_edificio")
		var doorways: int = edificio.doors_of(str((z as SafeZone).zone_id)).size()
		_check((z as SafeZone).doors.size() == doorways and doorways >= 1, "la zona %s tiene una puerta por cada vano del recinto (%d de %d)" % [(z as SafeZone).zone_id, (z as SafeZone).doors.size(), doorways])


func _zone_on_floor(f: float) -> SafeZone:
	for z in _zones():
		if absf((z as Node3D).global_position.y - f) < FLOOR_TOL_M:
			return z as SafeZone
	return null


func _test_discovery() -> void:
	## La partida nace en la sala de investigación (piso 3), que ya cuenta como descubierta: se mide la del piso 2.
	var zone := _zone_on_floor(7.0)
	if zone == null:
		_check(false, "hay zona segura en el piso 2")
		return
	Game.difficulty = Game.Difficulty.NORMAL
	zone.refresh_marker()
	_check(not zone.discovered and not zone.is_marked() and not zone.lamp.visible, "antes de entrar la zona no se marca ni se ilumina (Normal)")
	_student.global_position = zone.global_position + Vector3(0.0, 0.5, 0.0)
	for i in 60:
		await get_tree().physics_frame
	_check(zone.discovered, "al entrar la zona queda descubierta")
	_check(zone.is_marked() and zone.lamp.visible, "descubierta, la zona se marca y su luz se ve")
	_check(Game.has_last_safe and Game.last_safe_position.distance_to(zone.global_position) < 0.5, "la zona descubierta es el punto de reaparición")
	Game.difficulty = Game.Difficulty.NOVATO
	var other := _zone_on_floor(14.0)
	other.refresh_marker()
	_check(other.is_marked() and other.lamp.visible and not other.discovered, "Novato: todas las zonas se ven desde el inicio sin descubrirlas")
	Game.difficulty = Game.Difficulty.NORMAL
	other.refresh_marker()
	_check(not other.is_marked(), "fuera de Novato, una zona no descubierta vuelve a estar oculta")


func _test_door_blocks_ghost() -> void:
	var zone := _zone_on_floor(10.5) # piso 3: sala de investigación, con 5 vanos (N3-SALATRABAJO)
	if zone == null or zone.door == null:
		_check(false, "la zona del piso 3 tiene puerta")
		return
	_student.global_position = zone.global_position + Vector3(0.0, 0.5, 0.0)
	for i in 60:
		await get_tree().physics_frame
	_check(_student.in_safe_zone, "el estudiante está dentro de la zona")
	zone.door.interact(_student)
	_check(zone.locked and _doors_closed(zone), "E desde dentro cierra todas las puertas de la zona (%d)" % zone.doors.size())
	var main_ghost: Ghost = _main.get("ghost") as Ghost
	var outside: Vector3 = _main._walkable(zone.global_position + Vector3(ZONE_SIDE_M + 2.0, 0.0, 0.0))
	var inside: Vector3 = _main._walkable(zone.global_position + Vector3(0.5, 0.0, 0.0))
	_check(SafeZone.blocks_entry(outside, inside), "con la puerta cerrada, el fantasma no puede pasar de fuera a dentro")
	main_ghost.global_position = outside
	main_ghost.agent.target_position = inside
	var entered := false
	for i in 400:
		main_ghost._move_towards_next(Ghost.BASE_SPEED, 1.0 / 60.0)
		if zone.contains(main_ghost.global_position):
			entered = true
		await get_tree().physics_frame
	_check(not entered, "el fantasma con la puerta cerrada espera fuera y no entra a la zona")
	for d in zone.doors:
		var door := d as SafeZone.Door
		var dir := Vector3(door.global_position.x - zone.global_position.x, 0.0, door.global_position.z - zone.global_position.z).normalized()
		var out_door: Vector3 = _main._walkable(door.global_position + dir * 1.0)
		var in_door: Vector3 = _main._walkable(door.global_position - dir * 1.0)
		_check(SafeZone.blocks_entry(out_door, in_door), "la puerta en %s cierra el paso al fantasma (cruce de vano)" % str(door.global_position))
	zone.door.interact(_student)
	_check(not zone.locked and _doors_closed(zone), "E desde dentro abre todas las puertas otra vez")
	main_ghost.global_position = outside
	main_ghost.agent.target_position = inside
	var reached := false
	for i in 600:
		main_ghost._move_towards_next(Ghost.BASE_SPEED, 1.0 / 60.0)
		if zone.contains(main_ghost.global_position):
			reached = true
			break
		await get_tree().physics_frame
	_check(reached, "con la puerta abierta el fantasma sí puede entrar (control)")
	main_ghost.global_position = _main._walkable(zone.global_position + Vector3(0.0, 0.0, 0.0)) + Vector3(0.0, 0.0, 0.0)
	_student.global_position = _main._walkable(zone.global_position + Vector3(0.5, 0.0, 0.5))


func _test_clocks_next_to_stairs() -> void:
	var clocks: Array = get_tree().get_nodes_in_group("wall_clocks")
	_check(clocks.size() == FLOORS.size(), "hay un reloj por piso 1 a 4 (%d relojes)" % clocks.size())
	for f in FLOORS:
		var best := INF
		for c in clocks:
			var clock := c as Node3D
			if absf(clock.global_position.y - (f + 1.7)) > 1.0:
				continue
			for flight: Dictionary in _main.call("_stair_flights"):
				for end: Vector3 in [flight["bottom"], flight["top"]]:
					if absf(end.y - f) > 0.3:
						continue
					best = minf(best, Vector2(clock.global_position.x - end.x, clock.global_position.z - end.z).length())
		_check(best <= CLOCK_NEXT_TO_STAIR_M, "el reloj del piso %.2f m está junto a la escalera (%.2f m)" % [f, best])
	var before := 0
	for c in clocks:
		before += int((c as Node).get("chimes_played"))
	Game.ghost_tier_changed.emit(1)
	var after := 0
	for c in clocks:
		after += int((c as Node).get("chimes_played"))
	_check(after - before == clocks.size(), "un cambio de tramo hace sonar todos los relojes por la API pública ring() (%d de %d)" % [after - before, clocks.size()])


func _test_death_changes_building() -> void:
	var building = _main.get("building")
	if building == null:
		_check(false, "el edificio tiene cambios tras la muerte (BuildingChanges)")
		return
	var before: Array = building.barricade_positions()
	_check(before.size() == 1, "al empezar hay una barricada en el edificio (%d)" % before.size())
	if before.size() != 1:
		return
	Game.on_player_died()
	for i in 240:
		await get_tree().physics_frame
	var after: Array = building.barricade_positions()
	_check(after.size() == 1 and not (after[0] as Vector3).is_equal_approx(before[0] as Vector3), "tras la muerte una barricada se mueve: una vía se cierra y otra se abre")
	_check(building.deaths == 1, "el cambio se cuenta una vez por muerte (%d)" % building.deaths)
	_check(building.all_targets_reachable(), "tras el cambio, todos los pasos y ambas salidas siguen alcanzables por el grafo de rutas")
	var nav_map: RID = _main.get_world_3d().navigation_map
	var start: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, _student.global_position)
	var failures := 0
	for target in building.target_positions():
		var dest: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, target)
		var path: PackedVector3Array = NavigationServer3D.map_get_path(nav_map, start, dest, true)
		if path.is_empty() or path[path.size() - 1].distance_to(dest) > 0.5:
			failures += 1
	_check(failures == 0, "desde el spawn hay camino por la malla a cada paso y salida tras la muerte (%d fallos)" % failures)
	for i in 240:
		await get_tree().physics_frame


## Cada muerte coloca una barricada: en PLACEMENTS colocaciones ninguna queda a menos de RAMP_CLEAR_M de una escalera
## (ni de sus descansillos), su caja no toca una rampa con RAMP_MARGIN_M de margen, no cierra una puerta y todo sigue alcanzable.
func _test_barricades_clear_of_stairs() -> void:
	var building = _main.get("building")
	if building == null:
		_check(false, "hay edificio con barricadas")
		return
	var missing := 0
	var near_stairs := 0
	var touching := 0
	var near_doors := 0
	var unreachable := 0
	var closest_stair := INF
	for i in PLACEMENTS:
		building.on_death()
		var spots: Array[Vector3] = building.barricade_positions()
		if spots.size() != 1:
			missing += 1
			continue
		var p: Vector3 = spots[0]
		var stair_d := _stair_dist(p)
		closest_stair = minf(closest_stair, stair_d)
		if stair_d < RAMP_CLEAR_M:
			near_stairs += 1
		if _box_touches_ramp(p):
			touching += 1
		if _near_doorway(building, p):
			near_doors += 1
		if not building.all_targets_reachable():
			unreachable += 1
	_check(missing == 0, "cada muerte deja una barricada en el edificio (%d de %d sin barricada)" % [missing, PLACEMENTS])
	_check(near_stairs == 0, "ninguna barricada queda a menos de %.1f m de una escalera ni de sus descansillos (%d de %d; la más cerca a %.2f m)" % [RAMP_CLEAR_M, near_stairs, PLACEMENTS, closest_stair])
	_check(touching == 0, "la caja de ninguna barricada toca una rampa con %.1f m de margen (%d)" % [RAMP_MARGIN_M, touching])
	_check(near_doors == 0, "ninguna barricada queda a menos de %.1f m de una puerta de zona segura o salida (%d)" % [DOOR_CLEAR_M, near_doors])
	_check(unreachable == 0, "tras cada colocación todos los pasos y salidas siguen alcanzables (%d fallos)" % unreachable)


## true si la caja de la barricada en p (1.2 m, sobre el piso) queda a menos de RAMP_MARGIN_M de la huella de una rampa.
func _box_touches_ramp(p: Vector3) -> bool:
	for dx in [-BARRICADE_HALF_M, -BARRICADE_HALF_M * 0.5, 0.0, BARRICADE_HALF_M * 0.5, BARRICADE_HALF_M]:
		for dz in [-BARRICADE_HALF_M, -BARRICADE_HALF_M * 0.5, 0.0, BARRICADE_HALF_M * 0.5, BARRICADE_HALF_M]:
			if _stair_dist(p + Vector3(dx, 0.0, dz)) < RAMP_MARGIN_M:
				return true
	return false


## Distancia horizontal de p a la huella de las escaleras del edificio real (building_builder: recintos de escalera).
func _stair_dist(p: Vector3) -> float:
	var polys: Array = []
	for s: Dictionary in _main.call("_stair_flights"):
		polys.append_array(s["polys"])
	return FURNITURE.poly_distance_xz(polys, p)


## true si todas las puertas de la zona tienen su hoja cerrada (visible) o todas abiertas, igual que zone.locked.
func _doors_closed(zone: SafeZone) -> bool:
	for d in zone.doors:
		var leaf := (d as Node).get("_leaf") as MeshInstance3D
		if leaf == null or leaf.visible != zone.locked:
			return false
	return true


## true si p está a menos de DOOR_CLEAR_M de una zona segura o de una salida (puertas).
func _near_doorway(building: Node, p: Vector3) -> bool:
	for d in building.doorway_positions():
		if Vector2(p.x - d.x, p.z - d.z).length() < DOOR_CLEAR_M:
			return true
	return false


func _test_elevator_blocked() -> void:
	var building = _main.get("building")
	var elevator = building.elevator if building != null else null
	_check(elevator != null, "el ascensor del piso 1 existe y está fuera de servicio")
	if elevator == null:
		return
	var said := []
	var on_refused := func(reason: String) -> void: said.append(reason)
	Game.refused.connect(on_refused)
	elevator.interact(_student)
	Game.refused.disconnect(on_refused)
	_check(said.size() == 1 and str(said[0]).contains("fuera de servicio"), "usar el ascensor avisa que está fuera de servicio")
	_check((elevator as CollisionObject3D).collision_layer != 0, "el ascensor tiene colisión y bloquea el paso")
	_check(str(elevator.prompt).contains("fuera de servicio"), "la pista del ascensor dice que está fuera de servicio")
