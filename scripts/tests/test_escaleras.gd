extends Node
## Prueba de escaleras (T1, S1-S3 de odd/tasks/escaleras-rampa.md): el estudiante real sube y baja cada tramo
## con su movimiento (acción move_forward y move_and_slide por cuadros de física), sin teletransportarse al
## recorrer. Solo se teletransporta para colocarlo al inicio de cada tramo y dejarlo asentar sobre el piso.
## Ejecutar desde juego/:  timeout 300 godot --headless --path . res://scenes/tests/test_escaleras.tscn

const MAIN := preload("res://scenes/main.tscn")
const STAIR_RAMPS := preload("res://scripts/world/stair_ramps.gd")
const BARRICADE_CLEAR_M := 3.0 ## antes de subir, ninguna barricada a menos de esta distancia horizontal de la huella del tramo (building_changes)
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga y quede sobre el piso
const WALK_LIMIT_S := 12.0 ## tiempo máximo para subir o bajar un tramo caminando
const REACH_FLAT_M := 0.6 ## a esta distancia horizontal o menos del pie de llegada
const REACH_Y_M := 0.15 ## y a esta altura o menos del piso de llegada, el tramo cuenta como cruzado
const LEVEL_TOL_M := 0.4 ## tolerancia entre el piso medido y el nivel del GDD 8.2
const CENTER_ABOVE_FEET_M := 0.9 ## el origen del estudiante es el centro de su cápsula de 1.8 m: 0.9 m sobre los pies

## Pisos de la ruta (GDD 8.2, medidos en la malla; ver test_smoke.gd): planta baja, piso 2, piso 3, piso 4.
const ROUTE_LEVELS := {"p1": 0.03, "p2": 2.94, "p3": 6.74, "p4": 21.90}

## Tramos: [nombre del nodo EscadaSolver, pie inferior (x, z), altura del borde inferior,
## pie superior (x, z), altura del borde superior]. Los pies quedan a 1 m fuera del borde del tramo,
## sobre su eje de subida; las alturas de los bordes salen de la malla (ConvexPolygonShape3D con su transformación).
const FLIGHTS := [
	["EscadaSolver", Vector2(0.92, 5.40), -0.25, Vector2(0.92, 12.97), 2.93],
	["EscadaSolver2", Vector2(2.64, 17.35), 2.34, Vector2(14.20, 17.35), 6.74],
	["EscadaSolver3", Vector2(16.24, 5.87), 6.18, Vector2(5.00, 5.87), 12.56],
	["EscadaSolver4", Vector2(4.21, 15.09), 12.51, Vector2(13.39, 15.09), 16.58],
	["EscadaSolver5", Vector2(14.90, 6.97), 16.92, Vector2(5.68, 6.97), 21.90],
	["EscadaSolver6", Vector2(2.99, 15.09), 21.94, Vector2(13.30, 15.09), 27.11],
	["EscadaSolver7", Vector2(14.94, 8.43), 27.22, Vector2(4.19, 8.43), 31.62],
]
## Ruta de subida de la partida (tramos 1 a 5): planta baja -> piso 2 -> piso 3 -> piso 4 (GDD 8.2).
const ROUTE_CHAIN := [0, 1, 2, 3, 4]

var _failures := 0
var _main: Node
var _student: Student


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0 ## 00:00 a. m.: el fantasma ya está activo (GDD 5)
	_main = MAIN.instantiate()
	add_child(_main)
	for i in 240:
		await get_tree().physics_frame
	_student = _main.student
	# El fantasma no participa: la prueba mide solo el movimiento del estudiante.
	_main.ghost.process_mode = Node.PROCESS_MODE_DISABLED
	await _run()
	print("RESULTADO: %s" % ("OK" if _failures == 0 else "FALLO (%d)" % _failures))
	get_tree().quit(1 if _failures > 0 else 0)


func _run() -> void:
	if _student == null:
		_check(false, "se crea el estudiante")
		return
	for f in FLIGHTS:
		await _check_flight(f)
	await _check_route_levels()


## Cada tramo se recorre con el estudiante real: sube del pie inferior al superior y baja de vuelta.
func _check_flight(f: Array) -> void:
	var flight_name: String = f[0]
	_check_no_barricade(flight_name)
	var bottom := _stand(f[1], f[2])
	var top := _stand(f[3], f[4])
	await _place(bottom)
	_check(_student.is_on_floor(), "%s: el estudiante queda de pie en el pie inferior (piso %.2f m)" % [flight_name, bottom.y])
	var up := await _walk_to(top, "%s subida" % flight_name)
	_check(up, "%s: sube caminando de %.2f a %.2f m" % [flight_name, bottom.y, top.y])
	await _place(top)
	var down := await _walk_to(bottom, "%s bajada" % flight_name)
	_check(down, "%s: baja caminando de %.2f a %.2f m" % [flight_name, top.y, bottom.y])


## Niveles de la ruta (GDD 8.2) medidos por el piso que pisa el estudiante en los pies de los tramos de la ruta,
## y el cambio de piso encadenado de planta baja (tramo 1) al piso 2 (tramo 2), que comparten descanso.
## Los descansos entre tramos no adyacentes (piso 2 -> 3, 3 -> 4, 4 -> 5) no se prueban aquí: cruzan salas con
## mobiliario y la malla de navegación horneada cruza la huella de la escalera (ver risks del reporte).
func _check_route_levels() -> void:
	var first: Array = FLIGHTS[ROUTE_CHAIN[0]]
	var bottom0 := _stand(first[1], first[2])
	var top_last: Array = FLIGHTS[ROUTE_CHAIN[ROUTE_CHAIN.size() - 1]]
	var top_stand := _stand(top_last[3], top_last[4])
	_check(absf(bottom0.y - ROUTE_LEVELS["p1"]) < LEVEL_TOL_M, "el pie inferior del primer tramo está en planta baja (%.2f m; GDD 0.03 m)" % bottom0.y)
	_check(absf(top_stand.y - ROUTE_LEVELS["p4"]) < LEVEL_TOL_M, "el pie superior del último tramo de la ruta está en el piso 4 (%.2f m; GDD 21.90 m)" % top_stand.y)

	var f1: Array = FLIGHTS[0]
	var f2: Array = FLIGHTS[1]
	_check_no_barricade(f1[0])
	_check_no_barricade(f2[0])
	var f1_top := _stand(f1[3], f1[4])
	var f2_foot := _stand(f2[1], f2[2])
	await _place(bottom0)
	var up := await _walk_to(f1_top, "ruta subida %s" % f1[0])
	up = up and await _walk_to(f2_foot, "ruta descanso %s -> %s" % [f1[0], f2[0]])
	_check(up, "la ruta sube de planta baja al piso 2 (%s; descanso compartido con %s)" % [f1[0], f2[0]])
	await _place(f2_foot)
	var down := await _walk_to(f1_top, "ruta bajada descanso %s -> %s" % [f2[0], f1[0]])
	_check(down, "la ruta baja del piso 2 a planta baja por el mismo descanso")


## Antes de caminar un tramo: ninguna barricada cerca de su huella (escaleras-rampa S1). Si hay una, falla aquí con su
## distancia, y no como un estudiante atascado más adelante.
func _check_no_barricade(flight_name: String) -> void:
	var building = _main.get("building")
	var barricades: Array[Vector3] = building.barricade_positions() if building != null else []
	var closest := INF
	for flight in STAIR_RAMPS.FLIGHTS:
		if String(flight[0]) != flight_name:
			continue
		for p in barricades:
			closest = minf(closest, STAIR_RAMPS.footprint_distance_xz(flight, p))
	_check(closest >= BARRICADE_CLEAR_M, "%s: ninguna barricada a menos de %.1f m del tramo antes de subirlo (la más cerca a %.2f m)" % [flight_name, BARRICADE_CLEAR_M, closest])


## Pie de un tramo: el piso medido bajo el punto (xz) cerca de la altura del borde.
func _stand(xz: Vector2, edge_y: float) -> Vector3:
	var floor_y := _floor_near(xz, edge_y)
	if is_nan(floor_y):
		return Vector3(xz.x, edge_y, xz.y)
	return Vector3(xz.x, floor_y, xz.y)


## Altura del primer piso plano (normal casi vertical) bajo el punto, cerca de y_hint. NAN si no hay.
func _floor_near(xz: Vector2, y_hint: float) -> float:
	var space: PhysicsDirectSpaceState3D = _student.get_world_3d().direct_space_state
	var from := Vector3(xz.x, y_hint + 1.2, xz.y)
	var to := Vector3(xz.x, y_hint - 1.2, xz.y)
	for i in 4:
		var q := PhysicsRayQueryParameters3D.create(from, to)
		q.exclude = [_student.get_rid(), _main.ghost.get_rid()]
		var hit: Dictionary = space.intersect_ray(q)
		if hit.is_empty():
			break
		var pos: Vector3 = hit["position"]
		var normal: Vector3 = hit["normal"]
		if normal.y > 0.95:
			return pos.y
		from = pos - Vector3(0.0, 0.01, 0.0)
	return NAN


## Coloca al estudiante de pie en p y deja que asiente sobre el piso (único teletransporte del tramo).
func _place(p: Vector3) -> void:
	_student.global_position = p + Vector3(0.0, CENTER_ABOVE_FEET_M + 0.3, 0.0)
	_student.velocity = Vector3.ZERO
	for i in SETTLE_FRAMES:
		await get_tree().physics_frame


## Camina hacia target con el movimiento real del estudiante (move_forward, velocidad de caminar, move_and_slide)
## hasta llegar al pie o agotar WALK_LIMIT_S. Devuelve true si llegó a la altura del destino.
func _walk_to(target: Vector3, label: String, flat_only := false) -> bool:
	var frames := int(WALK_LIMIT_S * float(Engine.physics_ticks_per_second))
	var reached := false
	Input.action_press("move_forward")
	for i in frames:
		var d := target - _student.global_position
		d.y = 0.0
		if d.length() > 0.01:
			_student.rotation.y = atan2(-d.x, -d.z) # el frente del estudiante es -Z
		await get_tree().physics_frame
		if (flat_only and _at_flat(target)) or _at_target(target):
			reached = true
			break
	Input.action_release("move_forward")
	if not reached:
		var p := _student.global_position
		print("   %s: se detuvo en (%.2f, %.2f, %.2f); destino (%.2f, %.2f, %.2f); a %.2f m del pie" % [label, p.x, p.y, p.z, target.x, target.y, target.z, Vector2(p.x - target.x, p.z - target.z).length()])
		for i in _student.get_slide_collision_count():
			var c := _student.get_slide_collision(i)
			var obj := c.get_collider() as Node3D
			print("      choque: %s/%s en %s normal %s" % [obj.get_parent().name if obj != null and obj.get_parent() != null else "?", obj.name if obj != null else "?", str(obj.global_position) if obj != null else "?", str(c.get_normal())])
	return reached


## Recorre un descanso entre tramos siguiendo la ruta de la malla de navegación (la que usa el juego), con el
## movimiento real del estudiante hasta cada punto de la ruta. Devuelve true si llega al destino a su altura.
func _walk_route(target: Vector3, label: String) -> bool:
	var nav_map: RID = (_main as Node3D).get_world_3d().navigation_map
	var path: PackedVector3Array = NavigationServer3D.map_get_path(nav_map, _student.global_position, target, true)
	if path.is_empty():
		print("   %s: la malla de navegación no tiene camino hasta (%.2f, %.2f, %.2f)" % [label, target.x, target.y, target.z])
		return false
	for point in path:
		if not await _walk_to(Vector3(point.x, target.y, point.z), label, true):
			return false
	return _at_target(target)


func _at_flat(target: Vector3) -> bool:
	var p := _student.global_position
	return _student.is_on_floor() and Vector2(p.x - target.x, p.z - target.z).length() <= 0.5


func _at_target(target: Vector3) -> bool:
	var p := _student.global_position
	var flat := Vector2(p.x - target.x, p.z - target.z).length()
	var feet := p.y - CENTER_ABOVE_FEET_M
	return _student.is_on_floor() and flat <= REACH_FLAT_M and absf(feet - target.y) <= REACH_Y_M


func _check(ok: bool, text: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		_failures += 1
