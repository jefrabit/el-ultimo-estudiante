extends Node
## Pruebas del fantasma (T2, S1/S5/S6/S8): tramos por reloj (GDD 5, 6.9), casa en la sala de estudio del piso 3, susto a menos de 3 m,
## latido al mirarlo, búsqueda sistemática y firma sonora por tramo. Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_fantasma.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se llaman con call() para que una prueba en rojo
## falle con un mensaje, no con un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const GHOST_SCRIPT := preload("res://scripts/ghost/ghost.gd")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 2400
const ST_BUSQUEDA := 4 ## Ghost.State.BUSQUEDA (9.3): búsqueda sistemática tras perder al jugador
## Minuto de inicio de cada tramo del reloj (GDD 5): 10 p. m. ausente; 11 p. m. apariciones; 1 a. m. frecuentes; 2 a. m. máximo.
const TIER_START_MIN := [0.0, 60.0, 180.0, 240.0]
const RESEARCH_ZONE := "N3-SALATRABAJO" ## sala de estudio del piso 3 = sala de investigación del GDD original (9.2, 9.3); id = código del recinto (PoliMap "sala_estudio" ya no existe)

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
	_test_tiers_by_clock()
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


## Pone el reloj de la noche al inicio del tramo indicado (0 a 3) y avisa al juego del cambio, como lo hace su cuadro.
func _set_tier(tier: int) -> void:
	G.lost_minutes = 0.0
	G.game_minutes = TIER_START_MIN[tier]
	_call(G, "refresh_ghost_tier")


## S8 (respuesta del usuario, "Por reloj, como el GDD"): el tramo sale del reloj de la noche, no de las herramientas.
## Mapeo a GDD 5: 10-11 p. m. ausente; 11 p. m.-1 a. m. apariciones; 1-2 a. m. frecuentes; 2-3 a. m. máximo.
func _test_tiers_by_clock() -> void:
	print("S8 Tramos por reloj: 10 p. m., 11 p. m., 1 a. m., 2 a. m. (GDD 5, 6.9)")
	var clock_minutes := [0.0, 59.0, 60.0, 179.0, 180.0, 239.0, 240.0, 299.0]
	var expected_tier := [0, 0, 1, 1, 2, 2, 3, 3]
	var expected_mult := [0.0, 0.0, 1.0, 1.0, 1.15, 1.15, 1.3, 1.3]
	for i in clock_minutes.size():
		G.game_minutes = clock_minutes[i]
		G.tools_collected = 5 ## las herramientas ya no cambian el tramo
		var tier = _call(G, "ghost_tier")
		_check(tier == expected_tier[i], "a las %.0f min del reloj el tramo es %d (%s)" % [clock_minutes[i], expected_tier[i], str(tier)])
		var mult = _call(G, "ghost_tier_multiplier")
		_check(mult != null and is_equal_approx(float(mult), expected_mult[i]), "a las %.0f min del reloj la velocidad es x%.2f (%s)" % [clock_minutes[i], expected_mult[i], str(mult)])
	G.tools_collected = 0
	G.game_minutes = 0.0 ## 10:00 p. m. sin herramientas: ausente
	_check(_call(G, "ghost_tier") == 0, "a las 10:00 p. m. con 0 herramientas el tramo es 0")
	G.game_minutes = 30.0
	G.lost_minutes = 30.0 ## morir suma minutos y cuentan para el tramo (6.10)
	_check(_call(G, "ghost_tier") == 1, "30 min de juego más 30 perdidos (11:00 p. m.) dan el tramo 1")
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


## El cambio de tramo por reloj avisa (GDD 6.9: cada cambio de tramo suena en todos los relojes). Solo cuenta un cambio real.
func _test_tier_signal() -> void:
	print("S8 Cambio de tramo por reloj: avisa una vez por tramo")
	G.reset()
	var changes: Array = []
	if G.has_signal("ghost_tier_changed"):
		G.connect("ghost_tier_changed", func(tier: int) -> void: changes.append(tier))
	else:
		_check(false, "Game tiene la señal ghost_tier_changed")
	_set_tier(1)
	_set_tier(2)
	_set_tier(3)
	_check(changes == [1, 2, 3], "los cambios de tramo son 1, 2 y 3, uno por cada cruce de reloj (%s)" % str(changes))
	_set_tier(3)
	_check(changes == [1, 2, 3], "sin cambio de tramo no hay aviso (%s)" % str(changes))
	G.reset()


## GDD 6.9 (S8): cada cambio de tramo del reloj suena en todos los relojes de pared; sin cambio, no suena.
func _test_clocks_chime_on_tier() -> void:
	print("S8 Campanada de los relojes al cambiar de tramo por reloj (GDD 6.9)")
	G.reset()
	var clocks: Array = get_tree().get_nodes_in_group("wall_clocks")
	_check(clocks.size() >= 1, "hay relojes de pared en la escena (%d)" % clocks.size())
	var before := _chimes(clocks)
	_set_tier(1)
	_check(_chimes(clocks) - before == clocks.size(), "a las 11:00 p. m. suena una campanada en cada reloj (%d de %d)" % [_chimes(clocks) - before, clocks.size()])
	before = _chimes(clocks)
	G.game_minutes = 179.0 ## 12:59 a. m.: todavía tramo 1
	_call(G, "refresh_ghost_tier")
	_check(_chimes(clocks) == before, "a las 12:59 a. m. no suena: el tramo no cambia")
	G.game_minutes = 180.0 ## 1:00 a. m.: tramo 2
	_call(G, "refresh_ghost_tier")
	_check(_chimes(clocks) - before == clocks.size(), "a la 1:00 a. m. suena una campanada en cada reloj (%d de %d)" % [_chimes(clocks) - before, clocks.size()])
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


## Tramo 0 (GDD 5, "ausente o casi ausente"): a las 10 p. m. el fantasma no se ve, no persigue ni asusta.
func _test_absent() -> void:
	print("S8 Ausente antes de las 11 p. m. (GDD 5)")
	_set_tier(0)
	await _go(_main._walkable(_main._demo_pos("p3_laboratorio_herramienta")))
	_reset_phone()
	_place_ghost_at(1.0)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(60)
	_check(_student.phone.value >= 99.5, "a las 10 p. m., a 1 m el fantasma no asusta ni persigue (batería %.1f)" % _student.phone.value)
	_check(not _ghost.visible, "a las 10 p. m. el fantasma es invisible")

	# Apariciones: con un tramo activo, en vigilia el fantasma se oye pero no se ve; se ve al perseguir.
	_set_tier(1)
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
	_set_tier(1)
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
	_set_tier(1)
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
	_set_tier(1)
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
	_set_tier(1)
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

	_set_tier(1)
	await _go(_main._walkable(_main._demo_pos("p2_coordinacion_herramienta")))
	_reset_phone()
	# Punto lejos de la casa y en su mismo piso: la secretaría (N4) está sobre la sala de estudio (N3) y a 2.9 m en xz;
	# el laboratorio (N3) queda a más de 8 m en planta, sin escaleras de por medio.
	_ghost.global_position = _main._walkable(_main._demo_pos("p3_laboratorio_herramienta"))
	_ghost.state = Ghost.State.VIGILIA
	await _frames(3)
	_check(_flat(_ghost.global_position, home) > 8.0, "el fantasma empieza lejos de su casa (%.1f m)" % _flat(_ghost.global_position, home))
	# Presupuesto de espera: tiempo de inactividad (Ghost.IDLE_HOME_S) más la ruta por la malla a su casa a la velocidad
	# base, con margen. Con WAIT_LIMIT fijo (40 s) la prueba fallaba cuando la ruta mide ~43 m (27 s de camino + 20 s).
	var budget := int((Ghost.IDLE_HOME_S + _path_length(_ghost.global_position, home) / Ghost.BASE_SPEED + 10.0) * 60.0)
	var back := await _wait_keep_battery(func() -> bool: return _flat(_ghost.global_position, home) < 3.0, budget)
	_check(back, "sin ver al jugador, el fantasma vuelve a la sala de estudio")
	_reset_phone()
	_set_tier(0)


## Firma en vivo: el susurro del fantasma toma el volumen y tono de su tramo actual.
func _test_live_signature_follows_tier() -> void:
	_set_tier(2)
	await _frames(2)
	var voice = _ghost.get("voice")
	var pitch = _call(GHOST_SCRIPT, "voice_pitch", [2])
	_check(voice is AudioStreamPlayer3D and pitch != null and is_equal_approx(voice.pitch_scale, float(pitch)), "el susurro del fantasma usa el tono de su tramo")
	_set_tier(1)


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
		if absf(node.global_position.y - raw.y) > 1.5: # mismo piso: un escondite de otra planta no es de esta sala
			continue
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
