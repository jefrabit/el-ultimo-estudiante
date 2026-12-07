extends Node
## Pruebas del screamer (T1, S1/S3/S4): imagen a pantalla completa con sonido que termina y libera la entrada;
## la captura lo dispara ANTES de la consecuencia (sin cambiar sus reglas); los sustos programados por piso
## disparan una sola vez y nunca en una zona segura ni matan. Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_screamer.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las clases nuevas se cargan con load() para que una prueba en
## rojo falle con un mensaje, no con un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const SCREAMER_PATH := "res://scripts/fx/screamer.gd"
const DIRECTOR_PATH := "res://scripts/fx/scare_director.gd"
const WAIT_LIMIT := 2400
const SETTLE_FRAMES := 30
const DURATION_S := 0.4
const END_SLACK_S := 0.5 ## el screamer debe terminar y liberar la entrada en duration + 0.5 s

var _failures := 0
var G: Node
var _main: Node3D
var _student
var _building
var _director: Node
var _catch_order: Array = []
var _screamer_at_catch := false
var _lost_before := 0.0


func _ready() -> void:
	G = get_node("/root/Game")
	G.reset()
	G.show_menu_on_load = false
	G.difficulty = G.Difficulty.NORMAL
	G.reduce_flicker = false
	var screamer_script = load(SCREAMER_PATH)
	_check(screamer_script != null, "existe scripts/fx/screamer.gd (clase Screamer)")
	if screamer_script != null:
		await _test_full_screen_image(screamer_script)
		await _test_audio_and_end(screamer_script)
		await _test_reduce_flicker(screamer_script)
	await _test_catch_order()
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool:
		return _main.get("_edificio") != null and _main.get("_edificio").room_codes().size() > 0 and _main.student != null)
	_check(ready_ok, "la partida arranca con el edificio construido")
	if ready_ok:
		_student = _main.student
		_building = _main.get("_edificio")
		await _frames(SETTLE_FRAMES)
		await _test_director(DIRECTOR_PATH)
	if _failures == 0:
		print("RESULTADO: OK")
		get_tree().quit(0)
	else:
		print("RESULTADO: FALLO (%d)" % _failures)
		get_tree().quit(1)


## Imagen a pantalla completa: un TextureRect con textura que cubre el viewport.
func _test_full_screen_image(screamer_script) -> void:
	var s = screamer_script.new()
	add_child(s)
	await _frames(2)
	s.play(DURATION_S)
	await _frames(2)
	var rects: Array = s.find_children("*", "TextureRect", true, false)
	_check(rects.size() >= 1, "el screamer contiene un TextureRect")
	if rects.size() >= 1:
		var rect: TextureRect = rects[0]
		var view := get_viewport().get_visible_rect().size
		_check(rect.texture != null, "la imagen del screamer tiene textura")
		_check(rect.get_global_rect().size.distance_to(view) <= 2.0,
			"la imagen cubre el viewport (%s frente a %s)" % [str(rect.get_global_rect().size), str(view)])
		_check(rect.get_global_rect().position.distance_to(Vector2.ZERO) <= 2.0, "la imagen empieza en la esquina superior izquierda")
	_check(s.is_playing(), "tras play(), el screamer está activo")
	s.queue_free()
	await _frames(2)


## Sonido fuerte, termina en duration + 0.5 s, no deja pausado el juego y emite finished.
func _test_audio_and_end(screamer_script) -> void:
	var s = screamer_script.new()
	add_child(s)
	await _frames(2)
	var finished_count := [0]
	s.finished.connect(func() -> void: finished_count[0] += 1)
	var start_ms := Time.get_ticks_msec()
	s.play(DURATION_S)
	var audio := _first_audio(s)
	_check(audio != null and int(audio.get_meta("sfx_plays", 0)) == 1, "el screamer dispara el grito una vez")
	var ended: bool = await _wait_until(func() -> bool: return not s.is_playing(), 300)
	var elapsed := (Time.get_ticks_msec() - start_ms) / 1000.0
	_check(ended, "el screamer termina")
	_check(elapsed <= DURATION_S + END_SLACK_S, "termina en duration + 0.5 s (%.2f s)" % elapsed)
	_check(not s.visible, "tras terminar, la imagen queda oculta")
	_check(not get_tree().paused, "tras terminar, el juego no queda pausado")
	_check(finished_count[0] == 1, "emite finished una vez")
	s.queue_free()
	await _frames(2)


## Con la opción de reducir parpadeos, la imagen se muestra sin destellos ni sacudida.
func _test_reduce_flicker(screamer_script) -> void:
	G.reduce_flicker = true
	var s = screamer_script.new()
	add_child(s)
	await _frames(2)
	s.play(DURATION_S)
	var flashes := 0
	var shakes := 0
	for i in 12:
		await get_tree().process_frame
		var rects: Array = s.find_children("*", "TextureRect", true, false)
		if rects.size() == 0 or rects[0].material == null:
			continue
		if float(rects[0].material.get_shader_parameter("flicker")) > 0.0:
			flashes += 1
		if float(rects[0].material.get_shader_parameter("shake")) > 0.0:
			shakes += 1
	_check(flashes == 0 and shakes == 0, "con reducir parpadeos no hay destellos ni sacudida (%d, %d)" % [flashes, shakes])
	G.reduce_flicker = false
	s.queue_free()
	await _frames(2)


## La captura dispara el screamer antes de la consecuencia (muerte, minutos perdidos); la consecuencia no cambia.
func _test_catch_order() -> void:
	G.reset()
	_catch_order.clear()
	var on_caught := func() -> void:
		_catch_order.append("caught")
		_screamer_at_catch = G.screamer().is_playing() if G.has_method("screamer") else false
	var on_died := func() -> void:
		_catch_order.append("died")
	if G.has_signal("caught_by_ghost"):
		G.caught_by_ghost.connect(on_caught)
	G.player_died.connect(on_died)
	_lost_before = G.lost_minutes
	G.on_player_died()
	var expected_lost: float = G.preset()["lost_minutes_on_death"]
	_check(G.has_signal("caught_by_ghost"), "Game emite caught_by_ghost (gancho de la captura)")
	_check(_catch_order == ["caught", "died"], "orden de la captura: screamer/caught antes de la consecuencia (%s)" % str(_catch_order))
	_check(_screamer_at_catch, "al capturar, el screamer ya está sonando")
	_check(is_equal_approx(G.lost_minutes - _lost_before, expected_lost), "la consecuencia (minutos perdidos) no cambia")
	if G.has_signal("caught_by_ghost") and G.caught_by_ghost.is_connected(on_caught):
		G.caught_by_ghost.disconnect(on_caught)
	G.player_died.disconnect(on_died)
	G.reset()
	await _frames(2)


## Sustos programados (ScareDirector): cada uno dispara una vez por partida, nunca en zona segura y nunca mata.
func _test_director(path: String) -> void:
	var director_script = load(path)
	_check(director_script != null, "existe scripts/fx/scare_director.gd (clase ScareDirector)")
	if director_script == null:
		return
	_director = director_script.install(_main.get("_world"), _building)
	_check(_director != null, "ScareDirector.install(world, builder) devuelve el director")
	if _director == null:
		return
	await _frames(2)
	var lost_before: float = G.lost_minutes
	var battery_before: float = _student.phone.value
	_student.in_safe_zone = false
	var landed: bool = await _wait_until(func() -> bool: return _student.is_on_floor(), 600)
	_check(landed, "el estudiante está en el suelo antes de probar los sustos")

	# Zona segura (sala de investigación N3-SALATRABAJO): nada se dispara, ni siquiera el paso del laboratorio.
	var safe_pos: Vector3 = _building.room_center("N3-SALATRABAJO")
	_check(_director.evaluate(safe_pos, true).is_empty(), "no hay sustos dentro de la zona segura N3-SALATRABAJO")
	G.step_completed.emit("p3_laboratorio_herramienta")
	await _frames(2)
	_check(_director.fired_count("n3_r01_puerta") == 0, "el portazo no suena si el estudiante está en zona segura")

	# Pasillo N3: una vez, y no otra vez en la misma partida.
	var hall_pos: Vector3 = _building.room_center("N3-HALL")
	_student.global_position = hall_pos + Vector3(0.0, 1.0, 0.0)
	await _wait_until(func() -> bool: return _student.is_on_floor(), 600)
	var first: Array = _director.evaluate(hall_pos, false)
	_check(first.has("n3_pasillo_fantasma"), "el pasillo N3 dispara su susto (%s)" % str(first))
	_check(_director.silhouettes_alive() == 1, "el pasillo N3 muestra la silueta del fantasma al fondo")
	_check(_director.fired_count("n3_pasillo_fantasma") == 1, "el susto del pasillo cuenta una vez")
	_check(_director.evaluate(hall_pos, false).is_empty(), "el pasillo N3 no se repite")
	_check(_director.fired_count("n3_pasillo_fantasma") == 1, "el susto del pasillo cuenta una vez")
	var gone: bool = await _wait_until(func() -> bool: return _director.silhouettes_alive() == 0, 600)
	_check(gone, "la silueta del fantasma desaparece tras 1 s")

	# Portazo N3-R01 al completar el paso del laboratorio (estudiante fuera de la zona segura).
	_student.global_position = _building.room_center("N3-R01") + Vector3(0.0, 1.0, 0.0)
	G.step_completed.emit("p3_laboratorio_herramienta")
	await _frames(2)
	_check(_director.fired_count("n3_r01_puerta") == 1, "el portazo de N3-R01 suena al completar el paso")
	G.step_completed.emit("p3_laboratorio_herramienta")
	await _frames(2)
	_check(_director.fired_count("n3_r01_puerta") == 1, "el portazo de N3-R01 suena una sola vez")

	# Escalera N3 → N4: pasos arriba y susurro.
	var stair_pos: Vector3 = _building.room_center("N3-ESCALERA")
	var stair: Array = _director.evaluate(stair_pos, false)
	_check(stair.has("n3_escalera_susurro"), "la escalera N3→N4 dispara pasos y susurro (%s)" % str(stair))
	_check(_director.evaluate(stair_pos, false).is_empty(), "la escalera no se repite")

	# Secretaría N4: el destello de 0.25 s con la copia del archivo; se usa el punto real de la ruta.
	var secretaria: Interactable = _find_point("p4_secretaria_herramienta")
	_check(secretaria != null, "existe el punto de la ruta p4_secretaria_herramienta")
	if secretaria != null:
		secretaria.used.emit("p4_secretaria_herramienta", true)
		await _frames(2)
		_check(_director.fired_count("n4_secretaria_copia") == 1, "la copia en N4-SECRETARIA dispara el destello y el sonido del teléfono")
		secretaria.used.emit("p4_secretaria_herramienta", true)
		await _frames(2)
		_check(_director.fired_count("n4_secretaria_copia") == 1, "el destello de N4-SECRETARIA suena una sola vez")

	_check(_director.fired_count("n3_pasillo_fantasma") == 1, "cada susto cuenta una vez en toda la prueba")
	_check(G.lost_minutes == lost_before, "ningún susto quita minutos ni mata al estudiante")
	# El teléfono se descarga solo con el tiempo; un golpe del fantasma quita SCARE_HIT (más de 5 puntos).
	_check(battery_before - _student.phone.value < 5.0, "ningún susto quita batería")


func _find_point(step_id: String) -> Interactable:
	for node in _main.find_children("*", "Interactable", true, false):
		var point := node as Interactable
		if point != null and point.step_id == step_id:
			return point
	return null


func _first_audio(root: Node) -> Node:
	for node in root.find_children("*", "AudioStreamPlayer", true, false):
		return node
	return null


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _wait_until(cond: Callable, max_frames: int = WAIT_LIMIT) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()


func _check(ok: bool, text: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		_failures += 1
