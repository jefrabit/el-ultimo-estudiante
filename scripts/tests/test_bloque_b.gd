extends Node
## Pruebas del bloque B (B1–B6, docs/prompt_mejora_juego.md): reglas que necesitan la escena principal
## (navegación, fantasma, estudiante, HUD). Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_bloque_b.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se leen con call()/get() para que
## una prueba en rojo falle con un mensaje, no con un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 1200
const ST_BUSQUEDA := 4 ## Ghost.State.BUSQUEDA (9.3): búsqueda sistemática tras perder al jugador
const ROUTE_STEPS := ["p3_sala_estudio_llave", "p3_laboratorio_herramienta", "p4_secretaria_herramienta", "p2_coordinacion_herramienta", "p1_aula_herramienta", "subsuelo_almacen_herramienta"]

var _failures := 0
var _main: Node3D
var _student: Student
var _ghost: Ghost


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.game_minutes = 120.0
	Game.tools_collected = 1 ## S5: el fantasma se activa con la primera herramienta (tramo 1, velocidad normal)
	Game.difficulty = Game.Difficulty.NORMAL
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.hud != null and _main._missions.size() == 6)
	_check(ready_ok, "la partida arranca con sus 6 misiones")
	if ready_ok:
		_student = _main.student
		_ghost = _main.ghost
		await _frames(SETTLE_FRAMES)
		await _b1_music()
		await _b2_hiding()
		await _b3_hidden_search()
		await _b4_learning()
		await _b5_clocks()
		await _b6_death()
	_finish()


## B1 (GDD 6.4): con la música encendida, el fantasma no se acerca al estudiante a menos de 6 m.
func _b1_music() -> void:
	print("B1 Música: frena al fantasma")
	await _go_to_lab()
	_reset_phone()
	_place_ghost_at(4.0)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(5)

	_check(_student.phone.toggle_music(), "la música se enciende con batería")
	await _frames(2)
	var status_on: String = str(_main.hud.get("_status").text)
	_check(status_on.contains("Música activa"), "el HUD muestra que la música está activa (%s)" % status_on)
	var d0 := _dist()
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(60)
	var d1 := _dist()
	_check(d1 >= d0 - 0.05, "con música a 4 m el fantasma no se acerca en 60 cuadros (%.2f -> %.2f m)" % [d0, d1])

	_check(_student.phone.toggle_music() and not _student.phone.music_on, "la música se apaga")
	var cooldown := 0.0
	if _student.phone.has_method("music_cooldown"):
		cooldown = float(_student.phone.call("music_cooldown"))
	_check(cooldown > 0.0, "al apagar la música empieza el enfriamiento (%.1f s)" % cooldown)
	await _frames(2)
	var status_cd: String = str(_main.hud.get("_status").text)
	_check(status_cd.contains("enfriamiento"), "el HUD muestra el enfriamiento de la música (%s)" % status_cd)
	d0 = _dist()
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(60)
	d1 = _dist()
	_check(d1 < d0 - 0.3, "sin música el fantasma sí se acerca en 60 cuadros (%.2f -> %.2f m)" % [d0, d1])
	_reset_phone()


## B2 (GDD 6.6): esconderse solo funciona dentro de un escondite; hay al menos 2 por sala de la ruta.
func _b2_hiding() -> void:
	print("B2 Escondites reales")
	var spots: Array = get_tree().get_nodes_in_group("hide_spots")
	for step in ROUTE_STEPS:
		var room: Vector3 = _main._walkable(_main._demo_pos(step))
		var count := 0
		for s in spots:
			var node := s as Node3D
			# Misma sala: a 4.5 m del punto de la ruta y en el mismo piso (ambos puntos son caminables: piso + 1 m).
			if Vector2(node.global_position.x - room.x, node.global_position.z - room.z).length() <= 4.5 and absf(node.global_position.y + 1.0 - room.y) < 0.5:
				count += 1
		_check(count >= 2, "la sala de %s tiene 2 escondites o más (%d)" % [step, count])

	var nav_map: RID = _main.get_world_3d().navigation_map
	var worst := 0.0
	var too_close := 0
	for s in spots:
		var node := s as Node3D
		var on_nav: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, node.global_position)
		worst = maxf(worst, Vector2(on_nav.x - node.global_position.x, on_nav.z - node.global_position.z).length())
		for p: Interactable in _main._all_points():
			if piece_too_close(node.global_position, p.global_position):
				too_close += 1
				print("     escondite %s (%.2f, %.2f, %.2f) tapa la pieza %s" % [node.name, node.global_position.x, node.global_position.y, node.global_position.z, p.name])
	_check(spots.size() >= 12 and worst <= 0.5, "hay 12 o más escondites sobre zona caminable (%d, peor desvío %.2f m)" % [spots.size(), worst])
	_check(too_close == 0, "ningún escondite queda a menos de 1 m de una pieza de la ruta de su mismo piso (%d)" % too_close)
	# Pin (T6 R1): una pieza de otro piso no cuenta contra un escondite; una del mismo piso sí (regla de 1 m intacta).
	var floor_y := 6.74
	_check(piece_too_close(Vector3(0, floor_y, 0), Vector3(0.5, floor_y + 0.6, 0)) and not piece_too_close(Vector3(0, floor_y, 0), Vector3(0, floor_y + 3.0, 0)) and not piece_too_close(Vector3(0, floor_y, 0), Vector3(0, floor_y - 3.0, 0)), "una pieza a 1 m en el mismo piso cuenta contra el escondite y una a 3 m de altura (piso de arriba o de abajo) no")

	# Fuera de un escondite: el teléfono no se esconde.
	await _go(_main._walkable(_main._demo_pos("p1_aula_herramienta")))
	_reset_phone()
	_check(not _student.phone.set_hiding(true) and not _student.phone.hiding, "fuera de un escondite set_hiding no cambia el estado")
	var refused := [0]
	if _student.has_signal("hide_refused"):
		_student.hide_refused.connect(func(_text: String) -> void: refused[0] += 1)
	_student.call("request_hide")
	_check(refused[0] == 1, "C fuera de un escondite avisa que no hay dónde esconderse")
	_check(str(_main.hud.get("_message").text).contains("No hay dónde esconderse aquí"), "el HUD dice 'No hay dónde esconderse aquí'")
	if spots.is_empty():
		_check(false, "hay escondites donde probar la acción dentro")
		return

	var spot := _spot_near(spots, _main._demo_pos("p3_laboratorio_herramienta"))

	# Dentro de un escondite: el teléfono se esconde, la cámara baja a 0.9 m y el movimiento se bloquea.
	await _go(spot.global_position)
	_reset_phone()
	await _frames(3)
	_check(_student.phone.set_hiding(true) and _student.phone.hiding, "dentro de un escondite el teléfono se esconde")
	await _frames(2)
	var head := _student.get_node("Head") as Node3D
	# La altura se mide desde el piso (el centro del cuerpo está a 0.9 m de él).
	var eye_above_floor := _student.camera.global_position.y - (_student.global_position.y - 0.9)
	_check(absf(eye_above_floor - 0.9) < 0.02, "escondido, la cámara baja a 0.9 m del piso (%.2f)" % eye_above_floor)
	var before := _student.global_position
	Input.action_press("move_forward")
	await _frames(20)
	Input.action_release("move_forward")
	var moved := Vector2(_student.global_position.x - before.x, _student.global_position.z - before.z).length()
	_check(moved < 0.05, "escondido no se puede caminar (se movió %.2f m)" % moved)

	# Con la batería en 0 no se esconde en ningún lado.
	_student.phone.set_value(0.0)
	_check(not _student.phone.set_hiding(true), "con batería 0 no se esconde ni dentro de un escondite")
	_reset_phone()


## Una pieza tapa un escondite si queda a menos de 1 m en planta y está en el mismo piso (|Δy| < 1.5 m; los pisos están a 2.9 m o más).
func piece_too_close(spot_pos: Vector3, piece_pos: Vector3) -> bool:
	return absf(piece_pos.y - spot_pos.y) < 1.5 and Vector2(piece_pos.x - spot_pos.x, piece_pos.z - spot_pos.z).length() < 1.0


## Escondite de la sala indicada: el más cercano a un punto de la ruta.
func _spot_near(spots: Array, raw: Vector3) -> Node3D:
	var best: Node3D = null
	var best_d := INF
	for s in spots:
		var node := s as Node3D
		if absf(node.global_position.y - raw.y) > 1.5: # mismo piso: un escondite de otra planta no es de esta sala
			continue
		var d := Vector2(node.global_position.x - raw.x, node.global_position.z - raw.z).length()
		if d < best_d:
			best_d = d
			best = node
	return best


## Lleva al estudiante a un punto caminable del laboratorio de Física (C4), lejos de las zonas seguras.
func _go_to_lab() -> void:
	var raw: Vector3 = _main._demo_pos("p3_laboratorio_herramienta")
	await _go(_main._walkable(raw))


## B3 (GDD 6.6): escondido y en silencio, el fantasma en persecución sigue 5 s hacia la última posición
## conocida; si llega a menos de 1 m del escondite, encuentra al jugador; si no, pasa a REGRESO.
func _b3_hidden_search() -> void:
	print("B3 Escondido: el fantasma pierde al jugador a los 5 s")
	var spot := _spot_near(get_tree().get_nodes_in_group("hide_spots"), _main._demo_pos("p3_laboratorio_herramienta"))
	if spot == null:
		_check(false, "hay un escondite donde probar B3")
		return

	# A 8 m: no lo toca en 4.5 s y a los 5 s pasa a REGRESO.
	await _go(spot.global_position)
	_reset_phone()
	await _frames(3)
	_student.phone.set_hiding(true)
	await _frames(2)
	_place_ghost_at(8.0)
	_check(_dist() >= 6.0, "el fantasma empieza a 8 m del escondido (%.2f m)" % _dist())
	# Persecución nueva: el cronómetro de pérdida (lost_timer) empieza en cero, como en pull_toward_student(); si no, hereda el de la fase anterior.
	_ghost.lost_timer = 0.0
	_ghost.state = Ghost.State.PERSECUCION
	var before := _student.phone.value
	await _frames(270)
	_check(_ghost.state == Ghost.State.PERSECUCION, "escondido a 8 m, el fantasma sigue 4.5 s en persecución")
	_check(_student.phone.value > before - 5.0, "escondido a 8 m, el fantasma no lo toca en 4.5 s (batería %.1f -> %.1f)" % [before, _student.phone.value])
	await _frames(60)
	# GDD 9.3: al perder al jugador busca de forma sistemática antes de volver a la sala (antes: REGRESO directo).
	_check(_ghost.state == ST_BUSQUEDA, "pasados 5 s sin verlo, el fantasma pierde al jugador y empieza la búsqueda (BUSQUEDA)")

	# A 1.5 m: lo encuentra (contacto dentro del escondite).
	_reset_phone()
	await _go(spot.global_position)
	await _frames(3)
	_student.phone.set_hiding(true)
	await _frames(2)
	_place_ghost_at(1.5)
	_ghost.state = Ghost.State.PERSECUCION
	before = _student.phone.value
	await _frames(120)
	_check(_student.phone.value < before - 10.0, "escondido a 1.5 m, el fantasma lo encuentra (batería %.1f -> %.1f)" % [before, _student.phone.value])
	_reset_phone()


## B4 (GDD 9.3): tras 3 escapes en una zona, en vigilia el fantasma visita los escondites de esa zona;
## si el jugador está dentro de uno, lo encuentra.
func _b4_learning() -> void:
	print("B4 Aprendizaje de escondites")
	_ghost.escapes_by_zone = {}
	_ghost.state = Ghost.State.VIGILIA
	_ghost.record_escape("lab")
	_ghost.record_escape("lab")
	_ghost.call("_pick_wander_point")
	_check(_ghost.get("patrol_spot") == null, "con 2 escapes el fantasma todavía no revisa escondites")
	_ghost.record_escape("lab")
	_ghost.call("_pick_wander_point")
	var patrol: Node3D = _ghost.get("patrol_spot")
	_check(patrol != null and str(patrol.zone_id) == "lab", "tras 3 escapes en 'lab', el próximo destino de patrulla es un escondite de lab")
	if patrol == null:
		return

	# El jugador está dentro de ese escondite y el fantasma llega: lo encuentra.
	await _go(patrol.global_position)
	_reset_phone()
	await _frames(3)
	_student.phone.set_hiding(true)
	await _frames(2)
	_place_ghost_at(2.0, patrol.global_position)
	_ghost.state = Ghost.State.VIGILIA
	_ghost.call("_pick_wander_point")
	var before := _student.phone.value
	await _frames(600)
	_check(_student.phone.value < before - 10.0, "el fantasma revisa el escondite de lab y encuentra al jugador dentro (batería %.1f -> %.1f)" % [before, _student.phone.value])
	_reset_phone()
	_ghost.escapes_by_zone = {}


## B5 (GDD 6.9): un reloj de pared por nivel de la ruta, que sigue la hora del juego.
func _b5_clocks() -> void:
	print("B5 Relojes de pared")
	var clocks: Array = get_tree().get_nodes_in_group("wall_clocks")
	var floors: Array[float] = []
	# T4 (GDD 6.9): un reloj por piso junto a la escalera. El sótano no tiene escalera en el mapa, así que no cuenta como nivel con reloj.
	for step in ROUTE_STEPS:
		var floor_y: float = _main._walkable(_main._demo_pos(step)).y - 1.0
		if _main._recinto_of(step).begins_with("SS-"):
			continue # el sótano (SS-) no tiene reloj: su piso queda a 0 m en el edificio real
		if not floors.any(func(f: float) -> bool: return absf(f - floor_y) < 0.5):
			floors.append(floor_y)
	_check(clocks.size() == floors.size(), "hay un reloj por piso 1 a 4 junto a la escalera (%d relojes, %d pisos)" % [clocks.size(), floors.size()])
	if clocks.is_empty():
		return
	await _frames(2)
	var clock := clocks[0] as Node3D
	var expected := deg_to_rad(-float(clock.call("hour_angle_deg", Game.game_minutes + Game.lost_minutes)))
	var hour_hand := clock.get("hour_hand") as Node3D
	_check(absf(hour_hand.rotation.z - expected) < 0.01, "la aguja horaria sigue la hora del juego")
	var chime := clock.get("chime") as AudioStreamPlayer3D
	_check(chime != null, "cada reloj tiene su AudioStreamPlayer3D de campanada")


## B6 (GDD 6.10): al morir suben los minutos perdidos según la dificultad, el estudiante reaparece en la
## última zona segura, el fantasma queda a 15 m o más y su casa cambia (el edificio cambia tras la muerte).
func _b6_death() -> void:
	print("B6 Muerte: cambia la ruta")
	var zone: Node3D = null
	for node in _main.find_children("*", "SafeZone", true, false):
		if str(node.get("zone_id")) == "N3-SALATRABAJO":
			zone = node
	if zone == null:
		_check(false, "existe la zona segura de la sala de estudio")
		return
	Game.register_safe_position(zone.global_position)
	await _go(_main._walkable(_main._demo_pos("p3_laboratorio_herramienta")))
	_reset_phone()
	Game.difficulty = Game.Difficulty.NORMAL
	Game.lost_minutes = 0.0
	Game.on_player_died()
	_check(is_equal_approx(Game.lost_minutes, 30.0), "morir en Normal suma 30 minutos (%.1f)" % Game.lost_minutes)
	_check(str(_main.hud.get("_message").text).contains("Te alcanzó. Perdiste 30 minutos."), "el HUD dice 'Te alcanzó. Perdiste 30 minutos.'")
	_check(_main.get_node_or_null("Fundido") != null, "hay una capa de fundido a negro (CanvasLayer 'Fundido')")
	# El fundido es un Tween (tiempo de proceso), no cuadros de física: se espera la reaparición y la reubicación
	# en lugar de un número fijo de cuadros (la espera fija fallaba según la carga de la máquina).
	await _wait_until(func() -> bool: return _at_safe_zone() and _ghost.home_position.distance_to(Game.last_safe_position) >= 15.0, 900)

	var safe: Vector3 = Game.last_safe_position
	var at := _student.global_position
	_check(Vector2(at.x - safe.x, at.z - safe.z).length() < 0.6, "reaparece en la última zona segura (%.2f m)" % Vector2(at.x - safe.x, at.z - safe.z).length())
	var gap := _ghost.global_position.distance_to(_student.global_position)
	_check(gap >= 15.0, "el fantasma queda a 15 m o más del estudiante (%.1f m)" % gap)
	var home: Vector3 = _ghost.home_position
	_check(home.distance_to(safe) >= 15.0, "la casa del fantasma cambia a la zona más lejana (a %.1f m de la zona segura)" % home.distance_to(safe))
	# Reaparece con el 30 %; la zona segura recarga durante las 2.5 s de espera, así que se acepta un rango.
	_check(_student.phone.value >= 29.0 and _student.phone.value <= 40.0, "reaparece con cerca del 30 %% de batería (%.1f)" % _student.phone.value)

	Game.difficulty = Game.Difficulty.PESADILLA
	Game.lost_minutes = 0.0
	Game.on_player_died()
	_check(is_equal_approx(Game.lost_minutes, 45.0), "en Pesadilla morir suma 45 minutos (%.1f)" % Game.lost_minutes)
	Game.difficulty = Game.Difficulty.NOVATO
	Game.lost_minutes = 0.0
	Game.on_player_died()
	_check(is_equal_approx(Game.lost_minutes, 15.0), "en Novato morir suma 15 minutos (%.1f)" % Game.lost_minutes)
	Game.difficulty = Game.Difficulty.NORMAL
	Game.lost_minutes = 0.0


## true cuando el estudiante ya está en la última zona segura registrada (reaparición, B6).
func _at_safe_zone() -> bool:
	var at := _student.global_position
	var safe: Vector3 = Game.last_safe_position
	return Vector2(at.x - safe.x, at.z - safe.z).length() < 0.6


## Devuelve un punto caminable a unos d metros de un centro (por defecto, del estudiante) y coloca al fantasma allí.
func _place_ghost_at(d: float, center: Vector3 = Vector3.INF) -> void:
	if center == Vector3.INF:
		center = _student.global_position
	var best := center
	var best_err := INF
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var raw := center + Vector3(cos(angle), 0.0, sin(angle)) * d
		var p: Vector3 = _main._walkable(raw)
		var err: float = absf(Vector2(p.x - center.x, p.z - center.z).length() - d)
		if err < best_err:
			best_err = err
			best = p
	_ghost.global_position = best
	_ghost.state = Ghost.State.VIGILIA


func _reset_phone() -> void:
	_student.phone.set_value(Phone.MAX)
	_student.phone.music_on = false
	_student.phone.flashlight_on = false
	_student.phone.set_hiding(false)


func _dist() -> float:
	var a := _student.global_position
	var b := _ghost.global_position
	return Vector2(a.x - b.x, a.z - b.z).length()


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
