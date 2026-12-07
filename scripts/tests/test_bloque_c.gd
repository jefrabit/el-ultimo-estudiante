extends Node
## Pruebas del bloque C (C1–C4, docs/prompt_mejora_juego.md): sonido, fantasma legible, iluminación y feedback de misión.
## Ejecutar desde juego/:
##   godot --headless res://scenes/tests/test_bloque_c.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se leen con get()/call() para que
## una prueba en rojo falle con un mensaje, no con un error de compilación.
## Los disparos de sonido se cuentan con la metadata "sfx_plays" (scripts/audio/sfx.gd): el driver de audio
## headless no es fiable para la propiedad playing.

const MAIN := preload("res://scenes/main.tscn")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante caiga sobre el piso tras teletransportarlo
const WAIT_LIMIT := 1200
const META_PLAYS := "sfx_plays"
const SFX_FILES := [
	"res://assets_externos/sonido/pasos_concreto.ogg",
	"res://assets_externos/sonido/susurro_sustituto.ogg",
	"res://assets_externos/sonido/grito_fantasma.ogg",
	"res://assets_externos/sonido/latido.ogg",
	"res://assets_externos/sonido/musica_telefono.ogg",
	"res://assets_externos/sonido/campanada.ogg",
	"res://assets_externos/sonido/acierto.ogg",
	"res://assets_externos/sonido/error.ogg",
]

var _failures := 0
var _main: Node3D
var _student: Student
var _ghost: Ghost
var _hud: CanvasLayer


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
		_hud = _main.hud
		await _frames(SETTLE_FRAMES)
		await _c1_sound()
		await _c2_ghost()
		await _c3_lights()
		await _c4_feedback()
	_finish()


## C1 (GDD 12, prompt C1): 7 sonidos CC0 con su reproductor. Cada disparador suma un "sfx_plays".
func _c1_sound() -> void:
	print("C1 Sonido")
	for path in SFX_FILES:
		_check(ResourceLoader.exists(path), "existe el archivo de sonido %s" % path.get_file())
	var fuentes := FileAccess.get_file_as_string("res://assets_externos/FUENTES_Y_LICENCIAS.md")
	for path in SFX_FILES:
		_check(_license_row_ok(fuentes, "sonido/" + path.get_file()), "FUENTES_Y_LICENCIAS.md tiene una fila CC0 para %s" % path.get_file())

	var footsteps = _student.get("footsteps")
	_check(footsteps is AudioStreamPlayer3D and footsteps.stream != null, "el estudiante tiene sus pasos (AudioStreamPlayer3D con sonido)")
	if _student.has_method("advance_footsteps"):
		var before := _plays(footsteps)
		var steps := 0
		for i in 200: ## 2 s caminando, en cuadros de 0.01 s
			if _student.call("advance_footsteps", 0.01, true, false):
				steps += 1
		_check(steps >= 4 and steps <= 5, "caminando 2 s suenan 4-5 pasos (%d)" % steps)
		_check(_plays(footsteps) == before + steps, "cada paso llama a play del reproductor de pasos")
		steps = 0
		for i in 200: ## 2 s corriendo
			if _student.call("advance_footsteps", 0.01, true, true):
				steps += 1
		_check(steps >= 6 and steps <= 7, "corriendo 2 s suenan 6-7 pasos (%d)" % steps)
		_check(not _student.call("advance_footsteps", 0.01, false, false), "sin moverse no suena ningún paso")
	else:
		_check(false, "el estudiante sabe contar pasos (advance_footsteps)")

	var voice = _ghost.get("voice")
	_check(voice is AudioStreamPlayer3D and voice.stream != null, "el fantasma tiene su voz (AudioStreamPlayer3D con sonido)")
	_ghost.state = Ghost.State.VIGILIA
	_ghost.set("whisper_left", 0.0)
	var vb := _plays(voice)
	await _frames(2)
	_check(_plays(voice) == vb + 1, "en vigilia el fantasma susurra cuando se agota su temporizador")
	var raw_gap = _ghost.get("whisper_left")
	var gap: float = float(raw_gap) if raw_gap != null else -1.0
	_check(gap >= 8.0 and gap <= 15.0, "el siguiente susurro llega entre 8 y 15 s (%.1f s)" % gap)

	var scream = _ghost.get("scream")
	_check(scream is AudioStreamPlayer3D and scream.stream != null, "el fantasma tiene su grito (AudioStreamPlayer3D con sonido)")
	_ghost.state = Ghost.State.VIGILIA
	await _frames(2)
	var sb := _plays(scream)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(2)
	_check(_plays(scream) == sb + 1, "al entrar en persecución suena el grito una vez")
	await _frames(30)
	_check(_plays(scream) == sb + 1, "dentro de la persecución no vuelve a gritar")

	var heart = _student.get("heartbeat")
	_check(heart is AudioStreamPlayer and heart.stream != null, "el estudiante tiene su latido (AudioStreamPlayer con sonido)")
	_place_ghost_at(15.0)
	_ghost.state = Ghost.State.VIGILIA
	var hb := _plays(heart)
	await _frames(90)
	_check(_plays(heart) == hb, "con el fantasma a 15 m no hay latidos")
	# GDD 9.3: el latido suena al MIRAR al fantasma; a 5 m de espaldas no suena (antes: solo la distancia).
	_place_ghost_at(5.0)
	_ghost.state = Ghost.State.VIGILIA
	_face_ghost(false)
	hb = _plays(heart)
	await _frames(90)
	_check(_plays(heart) == hb, "con el fantasma a 5 m y de espaldas no hay latidos")
	# El fantasma vaga al azar en vigilia (ghost.gd, _wander con randf_range): para que la mirada sea estable, se recoloca a 5 m y
	# de cara al estudiante en cada cuadro de la ventana. La regla medida no cambia: al mirarlo, el latido suena.
	_face_ghost(true)
	hb = _plays(heart)
	for i in 20:
		_place_ghost_at(5.0, true)
		_face_ghost(true)
		await _frames(1)
	_check(_plays(heart) > hb, "mirando al fantasma a 5 m el latido suena (%d latidos)" % (_plays(heart) - hb))

	var music = _student.get("phone_music")
	_check(music is AudioStreamPlayer3D and music.stream != null, "el estudiante tiene la música del teléfono (AudioStreamPlayer3D con sonido)")
	_check(music != null and music.stream is AudioStreamOggVorbis and (music.stream as AudioStreamOggVorbis).loop, "la música del teléfono está en bucle")
	_reset_phone()
	var mb := _plays(music)
	_check(_student.phone.toggle_music(), "la música se enciende con batería")
	await _frames(2)
	_check(_plays(music) == mb + 1, "al encender la música empieza su sonido")
	_check(_student.phone.toggle_music() and not _student.phone.music_on, "la música se apaga")
	await _frames(2)
	_check(music != null and not music.playing, "al apagar la música el sonido se detiene")
	_reset_phone()

	var clock: Node3D = get_tree().get_nodes_in_group("wall_clocks")[0] as Node3D
	clock.set("follow_game", false)
	clock.call("set_minutes", 30.0)
	var chime = clock.get("chime")
	_check(chime != null and chime.stream != null, "el reloj tiene su campanada con sonido")
	var cb := _plays(chime)
	clock.call("set_minutes", 70.0)
	_check(_plays(chime) == cb + 1, "el cambio de tramo hace sonar la campanada del reloj")
	clock.set("follow_game", true)

	var success = _hud.get("sfx_success")
	var failure = _hud.get("sfx_error")
	_check(success is AudioStreamPlayer and success.stream != null, "el HUD tiene el sonido de acierto")
	_check(failure is AudioStreamPlayer and failure.stream != null, "el HUD tiene el sonido de error")
	if _hud.has_method("play_success") and _hud.has_method("play_error"):
		var sb2 := _plays(success)
		_hud.call("play_success")
		_check(_plays(success) == sb2 + 1, "play_success suena el acierto")
		var fb := _plays(failure)
		_hud.call("play_error")
		_check(_plays(failure) == fb + 1, "play_error suena el error")
	else:
		_check(false, "el HUD tiene play_success y play_error")


## C2 (GDD 9.2, prompt C2): silueta humanoide sin piernas que flota; al tocar al estudiante, sacudida de 0.3 s
## y viñeta roja de 0.5 s.
func _c2_ghost() -> void:
	print("C2 Fantasma legible")
	var body := _ghost.get_node_or_null("Silueta") as Node3D
	_check(body != null, "el fantasma tiene una silueta (nodo Silueta)")
	_check(_capsule_count(_ghost) == 0, "el fantasma ya no es una cápsula")
	_check(body != null and body.get_node_or_null("Modelo") != null, "la silueta es un modelo CC0 real (nodo Modelo)")
	var height := _visible_height(body)
	_check(height >= 1.7 and height <= 1.9, "la silueta visible mide 1.7-1.9 m de alto (%.3f m)" % height)
	_check(_translucent_meshes(body) > 0, "la silueta es pálida y semitransparente (%d mallas)" % _translucent_meshes(body))
	_check(body != null and body.get_node_or_null("Piernas") == null, "la silueta no tiene piernas")
	_check(absf(Ghost.bob_offset(0.5) - 0.05) < 0.001, "flota: a 0.5 s está 5 cm arriba")
	_check(absf(Ghost.bob_offset(1.0)) < 0.001 and absf(Ghost.bob_offset(2.5) - 0.05) < 0.001, "flota con periodo de 2 s (0.5 Hz)")
	await _frames(20)
	_check(body != null and absf(body.position.y) <= 0.0501, "la silueta oscila dentro de ±5 cm (%.3f)" % (body.position.y if body != null else 0.0))

	# Contacto: sacudida de cámara de 0.3 s y viñeta roja de 0.5 s.
	_place_ghost_at(15.0)
	_ghost.state = Ghost.State.VIGILIA
	_reset_phone()
	await _frames(150) ## espera a que pase la pausa entre golpes (2 s)
	var before: float = _student.phone.value
	_student.receive_contact(_ghost)
	_check(_student.phone.value < before - 10.0, "el contacto quita batería (%.1f -> %.1f)" % [before, _student.phone.value])
	_check(_student.has_method("is_shaking") and _student.is_shaking(), "el contacto sacude la cámara")
	_check(_hud.has_method("is_vignette_on") and _hud.is_vignette_on(), "el contacto enciende la viñeta roja")
	await get_tree().create_timer(0.35).timeout
	_check(_student.has_method("is_shaking") and not _student.is_shaking(), "la sacudida termina a los 0.3 s")
	_check(_hud.has_method("is_vignette_on") and _hud.is_vignette_on(), "la viñeta sigue encendida a los 0.35 s")
	await get_tree().create_timer(0.4).timeout
	_check(_hud.has_method("is_vignette_on") and not _hud.is_vignette_on(), "la viñeta termina a los 0.5 s")
	_reset_phone()


## C3 (GDD 10, prompt C3): tubos fríos sin sombra sobre los pasillos, 30 % parpadeando, luces rojas junto a los
## relojes (escalera), salas de los pasos 2, 4 y 6 sin luz propia, parpadeo cerca del fantasma y opción de reducirlo.
func _c3_lights() -> void:
	print("C3 Iluminación")
	var lights: Array = _main.get("_corridor_lights") if _main.get("_corridor_lights") != null else []
	_check(lights.size() >= 3, "hay luces de pasillo a lo largo de los caminos de la ruta (%d)" % lights.size())
	var flicker := 0
	var no_shadow := true
	var ok_zone := true
	var dark_ok := true
	var dark_points: Array[Vector3] = []
	for step in ["p3_laboratorio_herramienta", "p2_coordinacion_herramienta", "subsuelo_almacen_herramienta"]:
		dark_points.append(_main._walkable(_main._demo_pos(step)))
	var zones: Array[Vector3] = []
	for zone in _main.find_children("*", "SafeZone", true, false):
		zones.append((zone as Node3D).global_position + Vector3(0.0, 1.0, 0.0))
	for light in lights:
		var l := light as OmniLight3D
		if l == null:
			continue
		if l.shadow_enabled:
			no_shadow = false
		if l.get_meta("parpadea", false):
			flicker += 1
		var floor_y: float = float(l.get_meta("piso_y", l.global_position.y - 1.4))
		var zone_near := false
		for z in zones:
			if Vector2(z.x - l.global_position.x, z.z - l.global_position.z).length() <= 12.0 and absf(z.y - floor_y) < 0.6:
				zone_near = true
		if not zone_near:
			ok_zone = false
		for d in dark_points:
			if Vector2(d.x - l.global_position.x, d.z - l.global_position.z).length() < 7.0 and absf(d.y - floor_y) < 1.5:
				dark_ok = false
	_check(no_shadow, "las luces de pasillo no dan sombra")
	_check(ok_zone, "cada luz de pasillo tiene una zona segura de su piso a 12 m o menos")
	_check(dark_ok, "las salas de los pasos 2, 4 y 6 no tienen luz propia (7 m)")
	var share := float(flicker) / float(maxi(lights.size(), 1))
	_check(share >= 0.15 and share <= 0.45, "alrededor del 30 %% de las luces parpadea (%d de %d)" % [flicker, lights.size()])

	var shadows := 0
	for node in _main.find_children("*", "Light3D", true, false):
		if (node as Light3D).shadow_enabled:
			shadows += 1
	_check(shadows <= 4, "como máximo 4 luces con sombra en la escena (hay %d)" % shadows)

	var reds := 0
	for node in _main.find_children("LuzEmergencia_*", "OmniLight3D", true, false):
		var red := node as OmniLight3D
		if red.light_color.r > red.light_color.g + 0.3 and not red.shadow_enabled:
			reds += 1
	_check(reds >= 3, "hay luces de emergencia rojas junto a los relojes de la escalera (%d)" % reds)

	# GDD 10 (luz de emergencia en el sótano): el sótano tiene luz roja, pero a 7 m o más del almacén del sótano (el punto del paso 6), que sigue a oscuras.
	var chess: Vector3 = _main._walkable(_main._demo_pos("subsuelo_almacen_herramienta"))
	var basement_reds := 0
	var basement_near_chess := false
	for node in _main.find_children("LuzEmergencia_Sotano_*", "OmniLight3D", true, false):
		var red := node as OmniLight3D
		basement_reds += 1
		if Vector2(red.global_position.x - chess.x, red.global_position.z - chess.z).length() < 7.0:
			basement_near_chess = true
	_check(basement_reds >= 1 and not basement_near_chess, "hay luces rojas de emergencia en el sótano, a 7 m o más del almacén del sótano (%d)" % basement_reds)

	_check(Game.get("reduce_flicker") == false, "la opción reducir parpadeos existe y está apagada por defecto")
	if lights.is_empty():
		return
	# Parpadeo cerca del fantasma (6 m o menos): la luz cambia de intensidad cuadro a cuadro.
	var target := lights[0] as OmniLight3D
	_ghost.state = Ghost.State.VIGILIA
	_ghost.global_position = target.global_position + Vector3(2.0, -1.2, 0.0)
	var seen := {}
	for i in 30:
		await get_tree().physics_frame
		seen[snappedf(target.light_energy, 0.01)] = true
	_check(seen.size() >= 3, "una luz a 6 m o menos del fantasma parpadea (%d valores distintos)" % seen.size())
	Game.set("reduce_flicker", true)
	seen.clear()
	for i in 30:
		await get_tree().physics_frame
		seen[snappedf(target.light_energy, 0.01)] = true
	Game.set("reduce_flicker", false)
	_check(seen.size() == 1, "con reducir parpadeos la luz no parpadea (%d valores)" % seen.size())


## C4 (prompt C4): la pieza mirada se resalta; barra de progreso en la búsqueda (1.5 s) y en la ventana de 45 s;
## acierto o error con sonido y un mensaje de 2 s con el resultado. Recorre los pasos 1, 2, 3, 4 y 5 en orden.
func _c4_feedback() -> void:
	print("C4 Feedback de misión")
	var search := _mission("p3_sala_estudio_llave") as SearchMission
	var k := 0 if search.target != 0 else 1
	var piece: Interactable = search.parts[k]
	var mesh := _first_mesh(piece)
	var base := _emission(mesh)
	_check(piece.has_method("set_highlight"), "las piezas saben resaltarse (set_highlight)")
	if piece.has_method("set_highlight"):
		piece.call("set_highlight", true)
		_check(absf(_emission(mesh) - base * 2.0) < 0.001, "una pieza resaltada duplica su emisión (%.2f -> %.2f)" % [base, _emission(mesh)])
		piece.call("set_highlight", false)
		_check(absf(_emission(mesh) - base) < 0.001, "al quitar el resaltado vuelve la emisión normal")
	await _face(piece, 1.2)
	_check(_student.focused == piece, "el estudiante mira la pieza de la búsqueda (focused)")
	_check(absf(_emission(mesh) - base * 2.0) < 0.001, "la pieza mirada se resalta (emisión x2)")
	_student.rotation.y += PI
	await _frames(3)
	_check(_student.focused != piece and absf(_emission(mesh) - base) < 0.001, "al apartar la mirada la pieza vuelve a la normalidad")

	# Búsqueda: barra de progreso durante 1.5 s; un punto vacío suena el error y muestra su mensaje.
	await _face(piece, 1.2)
	var eb := _plays(_hud.get("sfx_error"))
	# Preparación: la sala de estudio es la casa del fantasma (GDD 9.2) y aquí se hace la búsqueda. Con una herramienta
	# (S5) el fantasma está activo; si está cerca, su susto (menos de 3 m) corta la revisión. Se aleja antes de buscar.
	_place_ghost_at(15.0)
	search.call("start_search", k, true)
	await _frames(30)
	_check(_bar_visible(), "la búsqueda muestra su barra de progreso")
	_check(_bar_value() > 0.2 and _bar_value() < 0.6, "la barra de búsqueda avanza (%.2f a 0.5 s)" % _bar_value())
	await get_tree().create_timer(1.4).timeout
	_check(not _bar_visible(), "al terminar la búsqueda la barra desaparece")
	_check(_plays(_hud.get("sfx_error")) == eb + 1, "un punto vacío suena el error")
	_check(str(_hud.get("_message").text).contains("Nada aquí"), "el resultado de la búsqueda aparece en el HUD")

	# Búsqueda: el punto correcto completa el paso 1 y suena el acierto.
	await _face(search.parts[search.target], 1.2)
	var sb := _plays(_hud.get("sfx_success"))
	# Preparación (GDD 9.2, S5): mismo motivo que la búsqueda anterior; el fantasma vuelve a alejarse antes de buscar.
	_place_ghost_at(15.0)
	search.call("start_search", search.target, true)
	await get_tree().create_timer(1.8).timeout
	_check(search.is_found() and not Game.completed_steps.has("p3_sala_estudio_llave"), "encontrar el post-it no completa el paso 1 (S4.1: falta la terminal)")
	_check(_plays(_hud.get("sfx_success")) == sb + 1, "encontrar el post-it suena el acierto")
	# S4.1: la terminal de la sala pide la clave del post-it; con ella se completa el paso 1 y se entrega la llave del laboratorio.
	var terminal: Interactable = _main._anchor("p3_sala_estudio_llave")
	await _face(terminal, 1.2)
	terminal.interact(_student)
	search.answer_password(search.password)
	_check(Game.completed_steps.has("p3_sala_estudio_llave") and Game.has_key(str(Game.get("LAB_KEY"))), "la clave de la terminal completa el paso 1 y da la llave del laboratorio")

	# Paso 2: un error suena el error; la respuesta correcta suena el acierto.
	var puzzle := _mission("p3_laboratorio_herramienta") as AlgorithmMission
	var program: Dictionary = AlgorithmMission.PROGRAMS[0]
	puzzle.open_with(program)
	eb = _plays(_hud.get("sfx_error"))
	var lost_before := Game.lost_minutes
	puzzle.answer_text(str(int(program["answer"]) + 1))
	_check(_plays(_hud.get("sfx_error")) == eb + 1, "una respuesta errónea del algoritmo suena el error")
	_check(is_equal_approx(Game.lost_minutes, lost_before + 10.0), "una respuesta errónea sigue costando 10 minutos (PRESERVE)")
	sb = _plays(_hud.get("sfx_success"))
	puzzle.answer_text(str(int(program["answer"])))
	_check(_plays(_hud.get("sfx_success")) == sb + 1 and Game.completed_steps.has("p3_laboratorio_herramienta"), "la respuesta correcta del algoritmo suena el acierto y completa el paso 2")

	# Paso 3: sigilo (se completa directamente: sus pruebas están en test_full_run).
	Game.complete_step("p4_secretaria_herramienta")

	# Paso 4 (S9): E en el panel de breakers abre su entrada y la ventana de 45 s con barra; al vencer, error y mensaje de 2 s;
	# un patrón erróneo suena el error sin completar; el patrón del esquema (0110) suena el acierto y completa el paso.
	var sw := _mission("p2_coordinacion_herramienta") as SwitchMission
	sw.parts[0].interact(_student)
	await _frames(2)
	_check(sw.is_open() and _bar_visible() and _bar_value() > 0.9, "E en el panel abre la entrada y la ventana de 45 s muestra la barra llena (%.2f)" % _bar_value())
	sw.call("_process", 10.0)
	_check(_bar_value() > 0.6 and _bar_value() < 0.9, "la barra de la ventana baja con el tiempo (%.2f)" % _bar_value())
	eb = _plays(_hud.get("sfx_error"))
	sw.call("_process", 40.0)
	_check(_plays(_hud.get("sfx_error")) == eb + 1, "vencida la ventana suena el error")
	_check(not _bar_visible(), "vencida la ventana la barra desaparece")
	_check(not sw.is_open(), "vencida la ventana la entrada del panel se cierra")
	_check(str(_hud.get("_message").text).contains("Se acabó el tiempo"), "vencida la ventana aparece el mensaje del resultado")
	await get_tree().create_timer(2.4).timeout
	_check(not _hud.get("_message").visible, "el mensaje del resultado dura 2 s")
	sw.parts[0].interact(_student)
	await _frames(2)
	eb = _plays(_hud.get("sfx_error"))
	sw.answer_pattern("1111")
	_check(_plays(_hud.get("sfx_error")) == eb + 1 and not Game.completed_steps.has("p2_coordinacion_herramienta"), "un patrón erróneo del panel suena el error y no completa el paso 4")
	sb = _plays(_hud.get("sfx_success"))
	sw.answer_pattern("0110") # el esquema pide 0110 (circuitos de número primo arriba); no se toma de la misión
	_check(_plays(_hud.get("sfx_success")) == sb + 1 and Game.completed_steps.has("p2_coordinacion_herramienta"), "el patrón del esquema suena el acierto y completa el paso 4")

	# Paso 5 (S4.5): circuito de la pizarra; una salida errónea suena el error y la correcta (A y B arriba) suena el acierto.
	var cb := _mission("p1_aula_herramienta") as CircuitMission
	eb = _plays(_hud.get("sfx_error"))
	cb.confirm() ## entradas abajo: S = 0
	_check(_plays(_hud.get("sfx_error")) == eb + 1, "una salida errónea del circuito suena el error")
	cb.toggle_input(0)
	cb.toggle_input(1)
	sb = _plays(_hud.get("sfx_success"))
	cb.confirm() ## A y B arriba: S = 1
	_check(_plays(_hud.get("sfx_success")) == sb + 1 and Game.completed_steps.has("p1_aula_herramienta"), "la salida correcta del circuito suena el acierto y completa el paso 5")



func _face(piece: Node3D, d: float) -> void:
	await _go(piece.global_position + Vector3(0.0, -0.6, d))
	var eye := _student.camera.global_position
	var dir := piece.global_position - eye
	_student.rotation.y = atan2(-dir.x, -dir.z)
	_student.camera.rotation.x = atan2(dir.y, Vector2(dir.x, dir.z).length())
	await _frames(3)


func _go(pos: Vector3) -> void:
	_student.global_position = pos + Vector3(0, 1.0, 0)
	_student.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


func _mission(step_id: String) -> Mission:
	for m in _main._missions:
		if m.step_id == step_id:
			return m
	return null


func _bar_visible() -> bool:
	return _hud.has_method("is_progress_visible") and _hud.is_progress_visible()


func _bar_value() -> float:
	return float(_hud.call("progress_value")) if _hud.has_method("progress_value") else -1.0


func _first_mesh(node: Node) -> MeshInstance3D:
	for child in node.get_children():
		if child is MeshInstance3D:
			return child
	return null


func _emission(mesh: MeshInstance3D) -> float:
	if mesh == null or not (mesh.material_override is StandardMaterial3D):
		return 0.0
	return (mesh.material_override as StandardMaterial3D).emission_energy_multiplier


## Alto visible de la silueta en metros: AABB de todas sus mallas, medida en el espacio de la silueta (sin el bob).
func _visible_height(body: Node3D) -> float:
	if body == null:
		return 0.0
	var box := AABB()
	var first := true
	for node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var local: Transform3D = body.global_transform.affine_inverse() * mi.global_transform
		var part: AABB = local * mi.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box.size.y


## Cuántas mallas de la silueta son translúcidas (material con transparencia alfa).
func _translucent_meshes(body: Node3D) -> int:
	if body == null:
		return 0
	var n := 0
	for node in body.find_children("*", "MeshInstance3D", true, false):
		var mat := (node as MeshInstance3D).get_active_material(0) as StandardMaterial3D
		if mat != null and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			n += 1
	return n


func _capsule_count(root: Node) -> int:
	var n := 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if (node as MeshInstance3D).mesh is CapsuleMesh:
			n += 1
	return n


## La fila de FUENTES_Y_LICENCIAS.md que cita el archivo indica CC0.
func _license_row_ok(text: String, file_ref: String) -> bool:
	for line in text.split("\n"):
		if line.contains(file_ref) and line.begins_with("|") and line.contains("CC0"):
			return true
	return false


func _plays(node: Node) -> int:
	if node == null:
		return -1
	return int(node.get_meta(META_PLAYS, 0))


## Coloca al fantasma a unos d metros del estudiante, sobre un punto caminable.
## Coloca el fantasma a d m del estudiante. Con `visible = true` solo elige un punto con la línea de visión libre desde la
## cámara al torso (un muro entre los dos no es una mirada: student.looks_at); si no lo hay, toma el más cercano a d m.
func _place_ghost_at(d: float, visible: bool = false) -> void:
	var center: Vector3 = _student.global_position
	var best := center
	var best_err := INF
	for pase in 2:
		for i in 72:
			var angle := TAU * float(i) / 72.0
			var raw := center + Vector3(cos(angle), 0.0, sin(angle)) * d
			var p: Vector3 = _main._walkable(raw)
			var err: float = absf(Vector2(p.x - center.x, p.z - center.z).length() - d)
			if visible and pase == 0 and not _sin_muro(p):
				continue
			if err < best_err:
				best_err = err
				best = p
		if best_err < INF:
			break
	_ghost.global_position = best


## true si la línea de la cámara del estudiante al torso del fantasma en p no choca con ningún muro u obstáculo.
func _sin_muro(p: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(_student.camera.global_position, p + Vector3(0.0, 0.9, 0.0))
	q.exclude = [_student.get_rid(), _ghost.get_rid()]
	return _student.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Mira hacia el fantasma (look = true) o hacia el lado contrario, en horizontal.
func _face_ghost(look: bool) -> void:
	var s := _student.global_position
	var g := Vector3(_ghost.global_position.x, s.y, _ghost.global_position.z)
	_student.look_at(g if look else s + (s - g), Vector3.UP)


func _reset_phone() -> void:
	_student.phone.set_value(Phone.MAX)
	_student.phone.music_on = false
	_student.phone.flashlight_on = false
	_student.phone.set_hiding(false)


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
