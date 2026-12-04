extends Node
## Pruebas del fantasma (T2, S1/S5/S6): tramos por avance, casa en la sala de estudio del piso 3, susto a menos de 3 m,
## latido al mirarlo, búsqueda sistemática y firma sonora por tramo. Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_fantasma.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se llaman con call() para que una prueba en rojo
## falle con un mensaje, no con un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const GHOST_SCRIPT := preload("res://scripts/ghost/ghost.gd")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 2400
const ST_BUSQUEDA := 4 ## Ghost.State.BUSQUEDA (9.3): búsqueda sistemática tras perder al jugador
const ROUTE_TOOL_STEPS := ["p3_sala_estudio_llave", "p3_laboratorio_herramienta", "p4_secretaria_herramienta", "p2_coordinacion_herramienta", "p1_aula_herramienta", "subsuelo_almacen_herramienta"]
const RESEARCH_ZONE := "sala_estudio" ## sala de estudio del piso 3 = sala de investigación del GDD original (9.2, 9.3)

var _failures := 0
var G: Node
var _main: Node3D
var _student: Student
var _ghost: Ghost


func _ready() -> void:
	G = get_node("/root/Game")
	G.reset()
	G.show_menu_on_load = false
	G.difficulty = G.Difficulty.NORMAL
	_test_tiers_by_tools()
	_test_tier_signal()
	_test_sound_signature()
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.hud != null and _main._missions.size() == 6)
	_check(ready_ok, "la partida arranca con sus 6 misiones")
	if ready_ok:
		_student = _main.student
		_ghost = _main.ghost
		await _frames(SETTLE_FRAMES)
		_test_clocks_chime_on_tier()
		await _test_absent()
		await _test_scare()
		await _test_heartbeat_when_looking()
		await _test_systematic_search()
		await _test_home_and_idle_return() ## antes de la muerte: la muerte cambia la casa (GDD 6.10)
		await _test_no_contact_without_battery_at_2m()
		await _test_live_signature_follows_tier()
	_finish()


## Llama a un método si existe. Si falta (API nueva sin implementar), devuelve null para que la prueba falle con mensaje.
func _call(obj: Object, method: String, args: Array = []) -> Variant:
	if obj == null or not obj.has_method(method):
		return null
	return obj.callv(method, args)


## S5 (decisión del usuario): el tramo sale de las herramientas, no del reloj. Mapeo a GDD 5:
## 0 ausente, 1-2 apariciones ocasionales, 3-4 frecuentes, 5 máxima agresividad.
func _test_tiers_by_tools() -> void:
	print("S5 Tramos por avance: herramientas, no reloj (GDD 5)")
	var expected_tier := [0, 1, 1, 2, 2, 3]
	var expected_mult := [0.0, 1.0, 1.0, 1.15, 1.15, 1.3]
	for n in 6:
		G.tools_collected = n
		G.game_minutes = 300.0 ## las 3:00 a. m. no deben activar un tramo alto
		var tier = _call(G, "ghost_tier")
		_check(tier == expected_tier[n], "con %d herramientas el tramo es %d (%s)" % [n, expected_tier[n], str(tier)])
		var mult = _call(G, "ghost_tier_multiplier")
		_check(mult != null and is_equal_approx(float(mult), expected_mult[n]), "con %d herramientas la velocidad es x%.2f (%s)" % [n, expected_mult[n], str(mult)])
	G.tools_collected = 5
	G.game_minutes = 0.0 ## 10:00 p. m.: con las 5 herramientas el tramo máximo ya está activo
	_check(_call(G, "ghost_tier") == 3, "a las 10:00 p. m. con 5 herramientas el tramo es el máximo")
	G.lost_minutes = 45.0 ## morir suma minutos, pero no sube ni baja el tramo
	G.tools_collected = 0
	_check(_call(G, "ghost_tier") == 0, "los minutos perdidos no activan al fantasma")
	G.lost_minutes = 0.0
	G.game_minutes = 0.0
	G.reset()

	# Frecuencia de apariciones (GDD 5 y 9.3): el director espera más o menos según el tramo (Normal: 90 s).
	var d1 = _call(G, "ghost_director_interval", [1])
	var d2 = _call(G, "ghost_director_interval", [2])
	var d3 = _call(G, "ghost_director_interval", [3])
	_check(d1 != null and is_equal_approx(float(d1), 180.0), "tramo 1 (ocasional): el director actúa cada 180 s (%s)" % str(d1))
	_check(d2 != null and is_equal_approx(float(d2), 90.0), "tramo 2 (frecuente): el director actúa cada 90 s (%s)" % str(d2))
	_check(d3 != null and is_equal_approx(float(d3), 45.0), "tramo 3 (máxima): el director actúa cada 45 s (%s)" % str(d3))


## El tramo que cambia avisa (GDD 6.9: cada cambio de tramo suena en todos los relojes). Solo cuenta un cambio real.
func _test_tier_signal() -> void:
	print("S5 Cambio de tramo: avisa una vez por tramo")
	G.reset()
	var changes: Array = []
	if G.has_signal("ghost_tier_changed"):
		G.connect("ghost_tier_changed", func(tier: int) -> void: changes.append(tier))
	else:
		_check(false, "Game tiene la señal ghost_tier_changed")
	var all_ok := true
	for step in ROUTE_TOOL_STEPS:
		all_ok = G.complete_step(step) and all_ok
	_check(all_ok, "las 6 primeras piezas de la ruta se completan en orden")
	_check(changes == [1, 2, 3], "los cambios de tramo son 1, 2 y 3 (con 2 y 4 herramientas no cambia) (%s)" % str(changes))
	G.reset()


## GDD 6.9 (S5): cada cambio de tramo del fantasma suena en todos los relojes de pared; sin cambio, no suena.
func _test_clocks_chime_on_tier() -> void:
	print("S5 Campanada de los relojes al cambiar de tramo (GDD 6.9)")
	G.reset()
	var clocks: Array = get_tree().get_nodes_in_group("wall_clocks")
	_check(clocks.size() >= 1, "hay relojes de pared en la escena (%d)" % clocks.size())
	var before := _chimes(clocks)
	_check(G.complete_step(ROUTE_TOOL_STEPS[0]) and G.complete_step(ROUTE_TOOL_STEPS[1]), "se completan la llave y la primera herramienta")
	_check(_chimes(clocks) - before == clocks.size(), "al subir al tramo 1 suena una campanada en cada reloj (%d de %d)" % [_chimes(clocks) - before, clocks.size()])
	before = _chimes(clocks)
	_check(G.complete_step(ROUTE_TOOL_STEPS[2]), "se completa la segunda herramienta")
	_check(_chimes(clocks) == before, "con dos herramientas el tramo no cambia y no suena")
	_check(G.complete_step(ROUTE_TOOL_STEPS[3]), "se completa la tercera herramienta")
	_check(_chimes(clocks) - before == clocks.size(), "al subir al tramo 2 suena una campanada en cada reloj (%d de %d)" % [_chimes(clocks) - before, clocks.size()])
	G.reset()


func _chimes(clocks: Array) -> int:
	var total := 0
	for c in clocks:
		total += int(c.get("chimes_played"))
	return total


## Firma sonora por tramo (GDD 12): el susurro sube de volumen y tono y se repite más, por tramo.
func _test_sound_signature() -> void:
	print("Firma sonora: susurro por tramo (GDD 12)")
	var v1 = _call(GHOST_SCRIPT, "voice_volume_db", [1])
	var v2 = _call(GHOST_SCRIPT, "voice_volume_db", [2])
	var v3 = _call(GHOST_SCRIPT, "voice_volume_db", [3])
	_check(v1 != null and v2 != null and v3 != null and float(v1) < float(v2) and float(v2) < float(v3), "el susurro sube de volumen con el tramo (%s, %s, %s)" % [str(v1), str(v2), str(v3)])
	var p1 = _call(GHOST_SCRIPT, "voice_pitch", [1])
	var p2 = _call(GHOST_SCRIPT, "voice_pitch", [2])
	var p3 = _call(GHOST_SCRIPT, "voice_pitch", [3])
	_check(p1 != null and p2 != null and p3 != null and float(p1) < float(p2) and float(p2) < float(p3), "el susurro se agudiza con el tramo (%s, %s, %s)" % [str(p1), str(p2), str(p3)])
	var r1 = _call(GHOST_SCRIPT, "whisper_range", [1])
	var r2 = _call(GHOST_SCRIPT, "whisper_range", [2])
	var r3 = _call(GHOST_SCRIPT, "whisper_range", [3])
	_check(r1 is Vector2 and r2 is Vector2 and r3 is Vector2 and r3.y < r2.y and r2.y < r1.y, "el susurro se repite más seguido con el tramo (%s, %s, %s)" % [str(r1), str(r2), str(r3)])


## Tramo 0 (GDD 5, "ausente o casi ausente"): sin herramientas el fantasma no se ve, no persigue ni asusta.
func _test_absent() -> void:
	print("S5 Ausente sin herramientas (GDD 5)")
	G.tools_collected = 0
	await _go(_main._walkable(_main._demo_pos("p3_laboratorio_herramienta")))
	_reset_phone()
	_place_ghost_at(1.0)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(60)
	_check(_student.phone.value >= 99.5, "sin herramientas, a 1 m el fantasma no asusta ni persigue (batería %.1f)" % _student.phone.value)
	_check(not _ghost.visible, "sin herramientas el fantasma es invisible")

	# Apariciones: con un tramo activo, en vigilia el fantasma se oye pero no se ve; se ve al perseguir.
	G.tools_collected = 1
	_place_ghost_at(9.5) ## fuera de su alcance de detección (8 m): en vigilia no persigue
	await _frames(3)
	_check(not _ghost.visible, "en vigilia (tramo 1) el fantasma no se ve fuera de sus apariciones")
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(3)
	_check(_ghost.visible, "en persecución el fantasma sí se ve")
	_reset_phone()


## GDD 6.13: a menos de 3 m, con batería, asusta: −15 % y al menos 2 s entre eventos.
func _test_scare() -> void:
	print("Susto a menos de 3 m (GDD 6.13)")
	G.tools_collected = 1
	_reset_phone()
	await _go(_main._walkable(_main._demo_pos("p3_laboratorio_herramienta")))
	_reset_phone()
	_place_ghost_at(2.5)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(60)
	_check(_student.phone.value >= 84.0 and _student.phone.value <= 86.0, "a 2.5 m el fantasma asusta: −15 %% (batería %.1f)" % _student.phone.value)
	await _frames(140)
	_check(_student.phone.value >= 68.5 and _student.phone.value <= 71.5, "dos sustos seguidos están separados por 2 s (batería %.1f)" % _student.phone.value)
	_reset_phone()

	_place_ghost_at(4.5)
	_ghost.state = Ghost.State.VIGILIA
	await _frames(30)
	_check(_student.phone.value >= 99.5, "a 4.5 m el fantasma no asusta (batería %.1f)" % _student.phone.value)
	_reset_phone()


## GDD 6.10 y 6.13: sin batería el susto se convierte en alcance; el fantasma mata solo al llegar a 1 m.
func _test_no_contact_without_battery_at_2m() -> void:
	print("Sin batería: el fantasma alcanza al jugador a 1 m (GDD 6.10, 6.13)")
	G.tools_collected = 1
	G.lost_minutes = 0.0
	await _go(_main._walkable(_main._demo_pos("p3_laboratorio_herramienta"))) ## fuera de zonas seguras
	_reset_phone()
	_student.phone.set_value(0.0)
	_place_ghost_at(2.0)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(5)
	_check(is_equal_approx(G.lost_minutes, 0.0), "sin batería, a 2 m todavía no hay muerte (%.1f min perdidos)" % G.lost_minutes)
	# Llega a 1 m: la prueba no depende de la ruta por la sala (el fantasma puede quedar sobre mobiliario).
	_ghost.global_position = _student.global_position + Vector3(0.9, 0.0, 0.0)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(20)
	_check(is_equal_approx(G.lost_minutes, 30.0), "sin batería, al alcanzarlo a 1 m el jugador muere: suma 30 min (%.1f)" % G.lost_minutes)
	await _frames(150) ## fundido y reaparición (B6)
	G.lost_minutes = 0.0
	_reset_phone()


## GDD 9.3: el latido suena cuando el jugador mira al fantasma (cono de visión y línea libre), no solo por distancia.
func _test_heartbeat_when_looking() -> void:
	print("Latido solo al mirar al fantasma (GDD 9.3)")
	G.tools_collected = 1
	_reset_phone()
	await _go(_main._walkable(_main._demo_pos("p3_laboratorio_herramienta")))
	_reset_phone()
	_place_ghost_at(5.0)
	_ghost.state = Ghost.State.VIGILIA
	_face_ghost(false)
	await _frames(3)
	_check(_call(_student, "looks_at", [_ghost_point()]) == false, "de espaldas al fantasma (a 5 m) el estudiante no lo mira")
	var heart: AudioStreamPlayer = _student.heartbeat
	var before := Sfx.plays(heart)
	await _frames(90)
	_check(Sfx.plays(heart) == before, "de espaldas, a 5 m, no suena el latido")
	_face_ghost(true)
	before = Sfx.plays(heart) ## antes de los cuadros de espera: el primer latido puede sonar enseguida
	await _frames(3)
	_check(_call(_student, "looks_at", [_ghost_point()]) == true, "mirando al fantasma a 5 m, sin muro, el estudiante lo mira")
	await _frames(17)
	_check(Sfx.plays(heart) > before, "mirando al fantasma a 5 m suena el latido")

	# Un muro entre los dos: la línea de visión está cortada y no cuenta como mirada.
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(6.0, 4.0, 0.4)
	shape.shape = box
	wall.add_child(shape)
	_main.add_child(wall)
	wall.global_transform = _student.global_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.9, -1.5))
	await _frames(3)
	_check(_call(_student, "looks_at", [_ghost_point()]) == false, "un muro entre el estudiante y el fantasma impide mirarlo")
	wall.queue_free()
	await _frames(2)
	_reset_phone()


## GDD 9.3: al perder al jugador, el fantasma visita la última posición conocida y luego escondites cercanos, en orden.
func _test_systematic_search() -> void:
	print("Búsqueda sistemática tras perder al jugador (GDD 9.3)")
	G.tools_collected = 1
	var spots: Array = get_tree().get_nodes_in_group("hide_spots")
	var spot := _spot_near(spots, _main._demo_pos("p3_laboratorio_herramienta"))
	_reset_phone()
	await _go(spot.global_position)
	_reset_phone()
	await _frames(3)
	_student.phone.set_hiding(true)
	await _frames(2)
	_place_ghost_at(6.0)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames_keep_battery(330)
	_check(_ghost.state == ST_BUSQUEDA, "escondido y en silencio, tras 5 s el fantasma empieza la búsqueda (BUSQUEDA)")
	var route = _ghost.get("search_route")
	var is_route: bool = route is Array and route.size() >= 2
	_check(is_route, "la búsqueda tiene al menos dos paradas (%s)" % str(route))
	if not is_route:
		_reset_phone()
		return
	var last_known: Vector3 = route[0]
	var at := _student.global_position
	_check(_flat(last_known, at) < 0.8, "la primera parada es la última posición conocida (%.2f m)" % _flat(last_known, at))
	var all_spots := true
	var near := true
	for i in range(1, route.size()):
		var stop: Vector3 = route[i]
		var on_spot := false
		for node in spots:
			if _flat(stop, (node as Node3D).global_position + Vector3(0, 1.0, 0)) < 0.8:
				on_spot = true
		all_spots = all_spots and on_spot
		near = near and _flat(stop, last_known) <= 10.5
	_check(all_spots, "las demás paradas son escondites de la sala")
	_check(near, "las paradas están a menos de 10 m de la última posición conocida")

	await _wait_keep_battery(func() -> bool: return _ghost.state == Ghost.State.REGRESO, WAIT_LIMIT)
	_check(_ghost.state == Ghost.State.REGRESO, "al terminar la búsqueda el fantasma vuelve a su casa (REGRESO)")
	_reset_phone()


## GDD 9.3 (sala de estudio del piso 3 = sala de investigación): la casa del fantasma está en esa sala y vuelve
## a ella cuando lleva un rato sin ver al jugador.
func _test_home_and_idle_return() -> void:
	print("Casa del fantasma: sala de estudio del piso 3 (GDD 9.2, 9.3)")
	var zone: Node3D = null
	for node in _main.find_children("*", "SafeZone", true, false):
		if str(node.get("zone_id")) == RESEARCH_ZONE:
			zone = node
	if zone == null:
		_check(false, "existe la zona de la sala de estudio del piso 3")
		return
	var home: Vector3 = _ghost.home_position
	_check(_flat(home, zone.global_position) < 2.0, "la casa del fantasma está en la sala de estudio (a %.2f m)" % _flat(home, zone.global_position))

	G.tools_collected = 1
	await _go(_main._walkable(_main._demo_pos("p2_coordinacion_herramienta")))
	_reset_phone()
	_ghost.global_position = _main._walkable(_main._demo_pos("p4_secretaria_herramienta"))
	_ghost.state = Ghost.State.VIGILIA
	await _frames(3)
	_check(_flat(_ghost.global_position, home) > 8.0, "el fantasma empieza lejos de su casa (%.1f m)" % _flat(_ghost.global_position, home))
	# Presupuesto de espera: tiempo de inactividad (Ghost.IDLE_HOME_S) más la ruta por la malla a su casa a la velocidad
	# base, con margen. Con WAIT_LIMIT fijo (40 s) la prueba fallaba cuando la ruta mide ~43 m (27 s de camino + 20 s).
	var budget := int((Ghost.IDLE_HOME_S + _path_length(_ghost.global_position, home) / Ghost.BASE_SPEED + 10.0) * 60.0)
	var back := await _wait_keep_battery(func() -> bool: return _flat(_ghost.global_position, home) < 3.0, budget)
	_check(back, "sin ver al jugador, el fantasma vuelve a la sala de estudio")
	_reset_phone()
	G.tools_collected = 0


## Firma en vivo: el susurro del fantasma toma el volumen y tono de su tramo actual.
func _test_live_signature_follows_tier() -> void:
	G.tools_collected = 3
	await _frames(2)
	var voice = _ghost.get("voice")
	var pitch = _call(GHOST_SCRIPT, "voice_pitch", [2])
	_check(voice is AudioStreamPlayer3D and pitch != null and is_equal_approx(voice.pitch_scale, float(pitch)), "el susurro del fantasma usa el tono de su tramo")
	G.tools_collected = 1


func _finish() -> void:
	if _failures == 0:
		print("RESULTADO: OK")
		get_tree().quit(0)
	else:
		print("RESULTADO: FALLO (%d)" % _failures)
		get_tree().quit(1)


func _check(ok: bool, text: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		_failures += 1


func _ghost_point() -> Vector3:
	return _ghost.global_position + Vector3(0.0, 0.9, 0.0)


## Mira hacia el fantasma (look = true) o hacia el lado contrario, en horizontal.
func _face_ghost(look: bool) -> void:
	var s := _student.global_position
	var g := Vector3(_ghost.global_position.x, s.y, _ghost.global_position.z)
	var target := g if look else s + (s - g)
	_student.look_at(target, Vector3.UP)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _reset_phone() -> void:
	_student.phone.set_value(Phone.MAX)
	_student.phone.music_on = false
	_student.phone.flashlight_on = false
	_student.phone.set_hiding(false)


## Coloca al fantasma en vigilia a una distancia d (en horizontal) del estudiante, sobre la malla.
func _place_ghost_at(d: float) -> void:
	var center := _student.global_position
	var best := center
	var best_err := INF
	var best_path := INF
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var raw := center + Vector3(cos(angle), 0.0, sin(angle)) * d
		var p: Vector3 = _main._walkable(raw)
		var err: float = absf(_flat(p, center) - d)
		# Un muro puede dejar a 2 m en otra sala: se prefiere un punto con camino corto por la malla.
		var path := _path_length(p, center)
		var ok_path := path <= d + 1.5
		if ok_path and (best_path > d + 1.5 or err < best_err):
			best_err = err
			best_path = path
			best = p
		elif best_path > d + 1.5 and not ok_path and err < best_err:
			best_err = err
			best_path = path
			best = p
	_ghost.global_position = best
	_ghost.state = Ghost.State.VIGILIA


## Longitud del camino por la malla de navegación entre dos puntos.
func _path_length(a: Vector3, b: Vector3) -> float:
	var path := NavigationServer3D.map_get_path(_main.get_world_3d().navigation_map, a, b, true)
	var total := 0.0
	for i in range(1, path.size()):
		total += path[i - 1].distance_to(path[i])
	return total


func _spot_near(spots: Array, raw: Vector3) -> Node3D:
	var best: Node3D = null
	var best_d := INF
	for s in spots:
		var node := s as Node3D
		var d := _flat(node.global_position, raw)
		if d < best_d:
			best_d = d
			best = node
	return best


## Teletransporta al estudiante junto a un punto y espera a que caiga sobre el piso.
func _go(pos: Vector3) -> void:
	_student.global_position = pos + Vector3(0, 1.0, 0)
	_student.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


## Espera cuadros manteniendo la batería, para que la prueba no termine por falta de batería.
func _frames_keep_battery(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
		if _student.phone.value < 50.0:
			_student.phone.set_value(Phone.MAX)


func _wait_keep_battery(cond: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await get_tree().physics_frame
		if _student.phone.value < 50.0:
			_student.phone.set_value(Phone.MAX)
	return cond.call()


func _wait_until(cond: Callable, max_frames: int = 1200) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()
