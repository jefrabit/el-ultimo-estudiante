extends Node
## Prueba de las misiones opcionales (T6, GDD 6.8, S4): 2 por piso en los pisos 1 a 4 (ninguna en el sótano), alcanzables
## por la malla desde el spawn, sin bloquear escaleras ni la ruta, con recompensa que se cobra y se registra (en Pesadilla,
## sin dar la ubicación de la llave final, GDD 6.12), y sin cambiar la ruta. Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_opcionales.tscn

const MAIN := preload("res://scenes/main.tscn")
const OPT_PATH := "res://scripts/missions/optional_missions.gd"
const LOG_PATH := "res://scripts/hud/mission_log.gd"
const FURNITURE_PATH := "res://scripts/world/furniture.gd"
const NARRATIVA_PATH := "res://scripts/narrative/narrative_data.gd"
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 1200 ## cuadros máximos para esperar un evento (~20 s)
const FLOOR_TOL_M := 0.5
const MIN_CLEAR_M := 3.0 ## distancia mínima a las escaleras y a los pasos de la ruta de su piso (pisos 1, 3 y 4, regla de T6)
## Piso 2: 1.5 m en lugar de 3 m (decisión del padre sobre T6): el piso 2 es casi todo escalera y ruta, y sin esta
## relajación no caben dos misiones. Las piezas siguen fuera de las huellas y no bloquean (ver _check_no_blocking).
const MIN_CLEAR_FLOOR2_M := 1.5
const PIECE_HALF_M := 0.4 ## media arista de la caja de una pieza (0.8 m): la pieza no puede tocar una huella a menos de esto
const PHONE_START := 40.0 ## batería fijada antes de cada recompensa para ver cuánto sube
const BATTERY_TOLERANCE := 2.0 ## la batería baja un poco con el tiempo de la prueba
## Nivel de cada piso según la altura del punto (punto = piso + 0.6 m). 0 = sótano (GDD 8: 4 pisos y un subsuelo).
const FLOOR_LEVELS := {0: 0.0, 1: 3.5, 2: 7.0, 3: 10.5, 4: 14.0} ## SS, N1..N4 del edificio real (building_builder level_y)
const PESADILLA := 2 ## Game.Difficulty.PESADILLA

var _failures := 0
var _main: Node3D
var _student: Student


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0 ## 00:00 a. m.: el fantasma ya está activo (GDD 5)
	_main = MAIN.instantiate()
	add_child(_main)
	await _wait_until(func() -> bool: return _main.hud != null and _main._missions.size() == 6)
	await _frames(SETTLE_FRAMES)
	_student = _main.student

	var opt := _optional()
	var defs := _defs()
	_check_counts(opt, defs)
	_check_floors(opt, defs)
	_check_reachable(opt)
	_check_furniture_reachable(opt)
	_check_clearance(opt)
	_check_no_blocking(opt)
	_check_route_untouched(opt)
	_check_log_pending(opt)
	await _check_rewards(opt, defs)
	_check_log_done(opt)
	_check_pesadilla(defs)
	_finish()


## Cuenta las misiones de cada piso por la altura de sus piezas y compara con el catálogo.
func _check_counts(opt: Array, defs: Array) -> void:
	_check(opt.size() == 8 and defs.size() == 8, "hay 8 misiones opcionales (catálogo %d, en el mapa %d)" % [defs.size(), opt.size()])
	var per := {}
	for m in opt:
		var f := _floor_of_mission(m)
		per[f] = int(per.get(f, 0)) + 1
	for f in [1, 2, 3, 4]:
		var n := int(per.get(f, 0))
		_check(n == 2, "el piso %d tiene 2 misiones opcionales (hay %d)" % [f, n])
	var basement := int(per.get(0, 0))
	_check(basement == 0, "el sótano no tiene misiones opcionales (hay %d)" % basement)


## Cada misión está en el piso que dice su definición, y todas sus piezas están en ese piso.
func _check_floors(opt: Array, defs: Array) -> void:
	var ok := true
	for m in opt:
		var d := _def(defs, m.step_id)
		if d.is_empty():
			ok = false
			print("FAIL - la misión %s no está en el catálogo de OptionalMissions" % m.step_id)
			continue
		for part in m.parts:
			var f := _floor_of(part.global_position.y)
			if f != int(d["floor"]):
				ok = false
				print("FAIL - la pieza %s está en el piso %d y el catálogo dice %d" % [part.name, f, int(d["floor"])])
	_check(ok, "cada pieza de una opcional está en el piso de su catálogo (suelo físico, no de la malla)")


## A2 (GDD 6.11, S4): desde el spawn hay camino por la malla hasta cada pieza opcional y el camino llega a 0.5 m o menos.
func _check_reachable(opt: Array) -> void:
	var nav_map: RID = _main.get_world_3d().navigation_map
	var start: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, _student.global_position)
	var failures := 0
	var total := 0
	for m in opt:
		for part in m.parts:
			total += 1
			var dest: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, part.global_position)
			var path: PackedVector3Array = NavigationServer3D.map_get_path(nav_map, start, dest, true)
			var gap := INF if path.is_empty() else path[path.size() - 1].distance_to(dest)
			if gap > 0.5:
				failures += 1
				print("FAIL - %s inalcanzable desde el spawn (el camino se queda a %.2f m)" % [part.name, gap])
	_check(total > 0 and failures == 0, "las %d piezas opcionales son alcanzables por la malla desde el spawn (fallos %d)" % [total, failures])


## Alcance real (T6 R1, GDD 6.11 y 18: sin errores bloqueantes): el camino de la malla desde el spawn hasta cada pieza
## opcional no pasa por el mobiliario. Se muestrea cada 0.5 m con una cápsula de radio 0.35 m y altura 1.8 m contra la capa de
## mobiliario, sin contar los últimos 0.6 m (el estudiante se planta junto a la pieza). Mismo método que A3 de test_furniture.
func _check_furniture_reachable(opt: Array) -> void:
	var furniture := load(FURNITURE_PATH) as GDScript
	var furniture_layer: int = int(furniture.get_script_constant_map()["FURNITURE_LAYER"])
	var nav_map: RID = _main.get_world_3d().navigation_map
	var space: PhysicsDirectSpaceState3D = _main.get_world_3d().direct_space_state
	var start: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, _student.global_position)
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = furniture_layer
	var blocked := 0
	var total := 0
	for m in opt:
		for part in m.parts:
			total += 1
			var dest: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, part.global_position)
			var path: PackedVector3Array = NavigationServer3D.map_get_path(nav_map, start, dest, true)
			var hit_at := ""
			for p in _sample_path(path, 0.5):
				if p.distance_to(dest) < 0.6:
					continue
				query.transform = Transform3D(Basis(), p + Vector3(0, 0.9, 0))
				var hits := space.intersect_shape(query, 1)
				if not hits.is_empty():
					hit_at = str(hits[0]["collider"].name)
					break
			if path.is_empty() or path[path.size() - 1].distance_to(dest) > 0.5:
				hit_at = "sin camino"
			if hit_at != "":
				blocked += 1
				print("FAIL - %s (%s) no tiene camino libre desde el spawn: lo tapa %s" % [part.name, str(part.global_position), hit_at])
	_check(total > 0 and blocked == 0, "las %d piezas opcionales tienen camino libre de mobiliario desde el spawn (tapadas %d)" % [total, blocked])


## Muestras de un camino cada `step` m (incluye el último punto).
func _sample_path(path: PackedVector3Array, step: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in range(path.size() - 1):
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var n: int = maxi(1, ceili(a.distance_to(b) / step))
		for k in n:
			out.append(a.lerp(b, float(k) / float(n)))
	if not path.is_empty():
		out.append(path[path.size() - 1])
	return out


## S4 (GDD 6.8): distancia a las escaleras de su piso y a los pasos de la ruta de su piso. Pisos 1, 3 y 4: 3 m.
## Piso 2: 1.5 m (decisión del padre). Escaleras de su piso = tramos cuya altura vertical llega a la del estudiante
## en ese piso (de -0.5 m a +1.8 m sobre el piso); un tramo que pasa por otro nivel no ocupa el piso. Pasos de su piso:
## los de la misma altura (la puerta de servicio del piso 1 no cuenta para el piso 4).
func _check_clearance(opt: Array) -> void:
	var furniture := load(FURNITURE_PATH) as GDScript
	var flights: Array = _main._stair_flights() # escaleras reales del edificio (huellas de sus recintos)
	var route_points: Array[Vector3] = []
	for point in _main._points + _main._exit_points:
		route_points.append((point as Node3D).global_position)
	for m in _main._missions:
		for part in m.parts:
			route_points.append((part as Node3D).global_position)
	var stair_ok := true
	var route_ok := true
	var total := 0
	for m in opt:
		for part in m.parts:
			total += 1
			var p: Vector3 = part.global_position
			var f := _floor_of(p.y)
			var level := float(FLOOR_LEVELS[f]) if f >= 0 else p.y - 0.6
			var need := MIN_CLEAR_FLOOR2_M if f == 2 else MIN_CLEAR_M
			var stair_d := INF
			for flight: Dictionary in flights:
				var lo := minf(flight["bottom"].y, flight["top"].y)
				var hi := maxf(flight["bottom"].y, flight["top"].y)
				if hi < level - 0.5 or lo > level + 1.8:
					continue
				stair_d = minf(stair_d, furniture.poly_distance_xz(flight["polys"], p))
			if stair_d < need:
				stair_ok = false
				print("FAIL - %s a %.2f m de una escalera de su piso (mínimo %.1f)" % [part.name, stair_d, need])
			for r in route_points:
				if absf(r.y - p.y) >= 1.5:
					continue
				var d := Vector2(p.x - r.x, p.z - r.z).length()
				if d < need:
					route_ok = false
					print("FAIL - %s a %.2f m de un paso de la ruta de su piso (mínimo %.1f)" % [part.name, d, need])
					break
	_check(total > 0 and stair_ok, "las %d piezas opcionales están a 3 m (1.5 m en el piso 2) o más de las escaleras de su piso" % total)
	_check(total > 0 and route_ok, "las piezas opcionales están a 3 m (1.5 m en el piso 2) o más de los pasos de la ruta de su piso")


## Sin bloqueo (decisión del padre sobre T6), con las máscaras reales: la máscara de bloqueo es la unión de lo que
## choca con el estudiante, lo que choca con el fantasma y la capa de los muebles (FURNITURE_LAYER: la ruta A3 de
## test_furniture trata esa capa como obstáculo del estudiante). Ninguna pieza opcional activa puede estar en esa
## máscara. Además la pieza debe seguir siendo detectable por el rayo de interacción del estudiante, que se lanza con
## la misma consulta que Student._look_target (sin máscara). Y ninguna toca una huella de escalera: las huellas se miran
## con su altura, tramos que llegan a la altura del piso, como en _check_clearance.
func _check_no_blocking(opt: Array) -> void:
	var flights: Array = _main._stair_flights()
	var furniture := load(FURNITURE_PATH) as GDScript
	var block_mask: int = _student.collision_mask | _main.ghost.collision_mask | int(furniture.get_script_constant_map()["FURNITURE_LAYER"])
	var blocking := 0
	var hidden := 0
	var touching := 0
	var total := 0
	for m in opt:
		for part in m.parts:
			total += 1
			if (part.collision_layer & block_mask) != 0:
				blocking += 1
				print("FAIL - %s bloquea (capa %d, máscara de bloqueo %d)" % [part.name, part.collision_layer, block_mask])
			# Visible si el rayo llega a la pieza desde alguno de los cuatro lados, a 0.6 m (una pieza pegada a un muro
			# se ve desde el lado de la sala, no desde el otro lado del muro).
			var c: Vector3 = part.global_position
			var seen_from_some_side := false
			for side in [Vector3(0, 0, 0.6), Vector3(0, 0, -0.6), Vector3(0.6, 0, 0), Vector3(-0.6, 0, 0)]:
				var ray := PhysicsRayQueryParameters3D.create(c + side, c - side)
				var seen := get_viewport().world_3d.direct_space_state.intersect_ray(ray)
				if not seen.is_empty() and seen["collider"] == part:
					seen_from_some_side = true
					break
			if not seen_from_some_side:
				hidden += 1
				print("FAIL - %s no la ve el rayo de interacción del estudiante desde ningún lado" % part.name)
			var p: Vector3 = part.global_position
			var f := _floor_of(p.y)
			var level := float(FLOOR_LEVELS[f]) if f >= 0 else p.y - 0.6
			for flight: Dictionary in flights:
				var lo := minf(flight["bottom"].y, flight["top"].y)
				var hi := maxf(flight["bottom"].y, flight["top"].y)
				if hi < level - 0.5 or lo > level + 1.8:
					continue
				if furniture.poly_distance_xz(flight["polys"], p) < PIECE_HALF_M:
					touching += 1
					print("FAIL - %s toca la huella de una escalera de su piso" % part.name)
	_check(total > 0 and blocking == 0, "ninguna pieza opcional está en las máscaras reales de bloqueo (estudiante, fantasma, muebles; %d piezas)" % total)
	_check(total > 0 and hidden == 0, "el rayo de interacción del estudiante ve todas las piezas opcionales (%d sin ver)" % hidden)
	_check(total > 0 and touching == 0, "ninguna pieza opcional toca una huella de escalera de su piso")


## Las opcionales no están en la ruta, no completan pasos y la ruta sigue con sus 8 pasos (GDD 6.8: no afectan la salida).
func _check_route_untouched(opt: Array) -> void:
	var overlap := false
	for m in opt:
		if Game.DEMO_ROUTE.has(m.step_id):
			overlap = true
	_check(not overlap and Game.DEMO_ROUTE.size() == 8, "ninguna opcional es un paso de la ruta (la ruta tiene 8 pasos)")
	_check(Game.completed_steps.is_empty() and Game.next_step_id() == Game.DEMO_ROUTE[0], "al empezar no hay pasos completados y el siguiente es el primero de la ruta")


## Registro del teléfono (GDD 11): las 8 opcionales salen como «Opcional», pendientes.
func _check_log_pending(opt: Array) -> void:
	var text := _log_text()
	var pending := text.count("[ ] Opcional")
	_check(opt.size() == 8 and pending == 8, "el registro muestra las 8 opcionales como «Opcional» pendientes (hay %d)" % pending)


## Recompensas: cada opcional se resuelve con la mecánica de su tipo; cobra su recompensa una sola vez y la registra.
func _check_rewards(opt: Array, defs: Array) -> void:
	var opt_script := load(OPT_PATH) as GDScript
	for m in opt:
		var id: String = m.step_id
		var d := _def(defs, id)
		if d.is_empty():
			continue
		_student.phone.set_value(PHONE_START)
		await _solve(m)
		_check(Game.optional_done.has(id) and not m.is_current(), "%s: resolverla la marca como hecha y deja de estar activa" % id)
		var reward: Dictionary = opt_script.reward_for(d, Game.difficulty)
		_check(String(reward["kind"]) == "hint" and String(reward["text"]) != "", "%s: su recompensa es una pista para la ruta" % id)
		_check(_log_text().contains(String(reward["text"])), "%s: la pista queda en el registro del teléfono" % id)
		var before := _student.phone.value
		var again: bool = Game.complete_optional(id)
		_check(not again and _student.phone.value == before, "%s: no se cobra dos veces (la batería no cambia)" % id)


## Con todas resueltas, el registro las marca como hechas y la ruta sigue sin pasos completados.
func _check_log_done(opt: Array) -> void:
	var done := _log_text().count("[x] Opcional")
	_check(opt.size() == 8 and done == 8, "el registro marca las 8 opcionales como hechas (hay %d)" % done)
	_check(Game.completed_steps.is_empty(), "resolver las opcionales no completa pasos de la ruta")


## GDD 6.12 (decisión del padre): en Pesadilla el dato de la llave final no da la ubicación; su recompensa es una página de
## diario. Se comprueba la recompensa efectiva y el registro con la dificultad de Pesadilla. Novato y Normal conservan el dato.
func _check_pesadilla(defs: Array) -> void:
	var opt_script := load(OPT_PATH) as GDScript
	var no_location := true
	for d in defs:
		var reward: Dictionary = opt_script.reward_for(d, PESADILLA)
		if String(reward["kind"]) != "hint" or String(reward["text"]).contains("llave final"):
			no_location = false
	_check(defs.size() == 8 and no_location, "en Pesadilla las pistas de las opcionales no dan la ubicación de la llave final (%d)" % defs.size())
	var previous := Game.difficulty
	Game.difficulty = Game.Difficulty.PESADILLA
	var text := _log_text()
	_check(not text.contains("llave final está en"), "en Pesadilla el registro no da la ubicación de la llave final")
	Game.difficulty = previous


## Resuelve una misión opcional con la API pública de su tipo, teletransportando al estudiante a cada punto.
func _solve(m: Mission) -> void:
	if m is SearchMission:
		var s := m as SearchMission
		await _go(s.parts[s.target].global_position)
		s.start_search(s.target, true) # con la linterna encendida (O1 necesita luz; el resto no la mira)
		s.finish_search(s.target)
	elif m is SwitchMission:
		var sw := m as SwitchMission
		for i in sw.parts.size():
			await _go(sw.parts[i].global_position)
			sw.press(i)
	elif m is WhiteboardMission:
		var w := m as WhiteboardMission
		await _go(w.anchor.global_position)
		w.anchor.interact(_student)
		w.answer_text(str(int(w.get("_round")["answer"])))
	elif m is AlgorithmMission:
		var a := m as AlgorithmMission
		await _go(a.anchor.global_position)
		a.anchor.interact(_student)
		a.answer_text(str(int(a.get("_round")["answer"])))
	elif m is PuzzleMission:
		var p := m as PuzzleMission
		await _go(p.anchor.global_position)
		p.anchor.interact(_student)
		p.answer(int(p.get("_round")["correct"]))
	elif m is SneakMission:
		var k := m as SneakMission
		await _go(k.anchor.global_position)
		_main.ghost.state = Ghost.State.VIGILIA
		k.anchor.interact(_student)
		await _go(k.goal())
		await _wait_until(func() -> bool: return Game.optional_done.has(k.step_id), 300)


## Registro de misiones del teléfono (texto puro, como en test_telefono).
func _log_text() -> String:
	var log_script := load(LOG_PATH)
	if log_script == null:
		return ""
	return str(log_script.text())


## Textos de las páginas de diario (narrative_data.gd, const DIARY_PAGES); vacío si no existe.
func _pages() -> Dictionary:
	var narrative := load(NARRATIVA_PATH) as GDScript
	if narrative == null:
		return {}
	return narrative.get_script_constant_map().get("DIARY_PAGES", {})


## Misiones opcionales del mapa (main.gd: _optional_missions); vacío si la escena aún no las monta.
func _optional() -> Array:
	var list = _main.get("_optional_missions")
	return list if list is Array else []


## Catálogo de opcionales (optional_missions.gd, const DEFS); vacío si el archivo no existe.
func _defs() -> Array:
	var script := load(OPT_PATH) as GDScript
	if script == null:
		return []
	return script.get_script_constant_map().get("DEFS", [])


func _def(defs: Array, id: String) -> Dictionary:
	for d in defs:
		if String(d["id"]) == id:
			return d
	return {}


func _floor_of_mission(m: Mission) -> int:
	if m.parts.is_empty():
		return -1
	return _floor_of(m.parts[0].global_position.y)


## Piso (0 a 4) cuyo nivel está más cerca de la altura del punto (punto = piso + 0.6 m).
func _floor_of(y: float) -> int:
	var best := -1
	var best_d := INF
	for f in FLOOR_LEVELS:
		var d := absf((y - 0.6) - float(FLOOR_LEVELS[f]))
		if d < best_d:
			best_d = d
			best = f
	return best


## Teletransporta al estudiante junto a un punto y espera a que caiga sobre el piso.
func _go(pos: Vector3) -> void:
	_student.global_position = pos + Vector3(0, 1.0, 0)
	_student.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


func _wait_until(cond: Callable, max_frames: int = WAIT_LIMIT) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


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
