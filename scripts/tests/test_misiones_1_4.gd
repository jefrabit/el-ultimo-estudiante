extends Node
## Misiones 1-3 de la ruta (mobiliario-y-misiones T3, S4.1-S4.3; GDD 6.8, 8.2 pasos 1-3), por la interacción pública:
## mirar la pieza, E y escribir en el panel del HUD (botón Enviar). Paso 1: búsqueda con pista (post-it con la clave) y
## terminal de la sala que entrega la llave del laboratorio. Paso 2: académico de programa (lo que imprime) con esa llave.
## Paso 3: sigilo con un fantasma que patrulla la ruta y copia del archivo en la PC. El paso 4 (breakers) lo cubre test_breakers.
## Ejecutar desde juego/:  godot --headless --path . res://scenes/tests/test_misiones_1_4.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se leen con call()/get()/has_method() para que una prueba
## en rojo falle con un mensaje y no con un error de compilación.

const SNEAK_SEED := 2026 ## semilla de la marca de sigilo en esta prueba (escena fija)
const MAIN := preload("res://scenes/main.tscn")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante quede sobre el piso
const WAIT_LIMIT := 900
const HOLD_WAIT_S := 1.7 ## la búsqueda pide 1.5 s de revisión con el punto mirado
const STUDY := "p3_sala_estudio_llave"
const LAB := "p3_laboratorio_herramienta"
const SNEAK := "p4_secretaria_herramienta"
const PENALTY_MIN := 10.0 ## error de un académico con riesgo (GDD 6.8)
const CLUE_NAME := "PistaClaveTarjeta" ## Label3D con la clave del post-it (en el mundo)

var _failures := 0
var _main: Node3D
var _student: Student
var _hud
var _ghost: Ghost


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.set("final_key_seed", 42)
	Game.game_minutes = 0.0 ## sin fantasma (tramo 0) mientras se prueban las dos primeras misiones
	Game.difficulty = Game.Difficulty.NORMAL
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.get("hud") != null and _main.get("_missions").size() == 6)
	_check(ready_ok, "la partida arranca con sus 6 misiones")
	if ready_ok:
		_student = _main.student
		_hud = _main.hud
		_ghost = _main.ghost
		await _frames(SETTLE_FRAMES)
		await _test_study_search()
		await _test_lab_program()
		await _test_sneak()
	_finish()


## Paso 1 (S4.1, GDD 8.2 paso 1): la búsqueda revela un post-it con la clave; la terminal de la sala la pide y da la llave.
func _test_study_search() -> void:
	print("Paso 1 (S4.1): búsqueda con pista: el post-it da la clave y la terminal entrega la llave del laboratorio")
	var m := _mission(STUDY)
	var terminal: Interactable = _main._anchor(STUDY)
	_check(m != null and m.parts.size() == 4, "la búsqueda tiene sus 4 puntos")
	if m == null or m.parts.size() != 4 or terminal == null:
		return
	_check(not terminal.visible, "antes de encontrar el post-it la terminal no se ve")
	var target: int = m.get("target")
	var wrong := (target + 1) % 4

	await _face(m.parts[wrong], 1.2)
	_check(_student.focused == m.parts[wrong], "el estudiante mira un punto vacío")
	_student._try_interact()
	await get_tree().create_timer(HOLD_WAIT_S).timeout
	_check(str(_hud.get("_message").text).contains("Nada aquí"), "revisar un punto vacío dice que no hay nada")
	_check(not Game.completed_steps.has(STUDY), "un punto vacío no completa el paso")

	await _face(m.parts[target], 1.2)
	_student._try_interact()
	await get_tree().create_timer(HOLD_WAIT_S).timeout
	var pwd := str(m.get("password"))
	_check(pwd.length() == 3 and pwd.is_valid_int(), "el post-it trae una clave de 3 dígitos (%s)" % pwd)
	_check(str(_hud.get("_message").text).contains(pwd), "al encontrar el post-it el HUD muestra la clave")
	var clue := _main.find_child(CLUE_NAME, true, false) as Label3D
	_check(clue != null and clue.text == pwd, "la clave queda escrita en el mundo, junto al post-it")
	_check(not Game.completed_steps.has(STUDY), "encontrar el post-it no completa el paso todavía")
	_check(terminal.visible, "tras el post-it aparece la terminal de la sala")

	await _face(terminal, 1.2)
	_student._try_interact()
	await _frames(2)
	_check(_hud.is_panel_open(), "E en la terminal abre el panel de clave")
	_type("000" if pwd != "000" else "111")
	await _frames(2)
	_check(not Game.completed_steps.has(STUDY), "una clave incorrecta no completa el paso")
	_check(str(_hud.get("_mission_error").text).contains("denegado"), "una clave incorrecta lo dice en el panel")
	_check(not Game.has_key(str(Game.get("LAB_KEY"))), "una clave incorrecta no entrega la llave")
	_type(pwd)
	await _frames(2)
	_check(Game.completed_steps.has(STUDY), "la clave correcta completa el paso 1")
	_check(Game.has_key(str(Game.get("LAB_KEY"))), "la clave correcta entrega la llave del laboratorio")


## Paso 2 (S4.2, GDD 8.2 paso 2): sin la llave del laboratorio la pantalla se niega; con ella, escribir lo que imprime.
func _test_lab_program() -> void:
	print("Paso 2 (S4.2): académico de programa: sin la llave se niega; con ella, escribir lo que imprime (error = 10 min)")
	var m := _mission(LAB)
	var screen: Interactable = _main._anchor(LAB)
	var lab_key := str(Game.get("LAB_KEY"))
	Game.keys.erase(lab_key)
	await _face(screen, 1.2)
	_student._try_interact()
	await _frames(2)
	_check(not Game.completed_steps.has(LAB) and not _hud.is_panel_open(), "sin la llave del laboratorio la pantalla no abre el programa")
	_check(str(_hud.get("_message").text).contains("llave del laboratorio"), "la negativa nombra la llave que falta")
	Game.give_key(lab_key)

	await _face(screen, 1.2)
	_student._try_interact()
	await _frames(2)
	_check(_hud.is_panel_open(), "con la llave, E en la pantalla abre la terminal del programa")
	_check(str(_hud.get("_mission_body").text).contains("print"), "la terminal muestra el programa (print)")
	var round_data: Dictionary = m.get("_round") if m != null else {}
	var answer := int(round_data.get("answer", -1))
	_check(answer >= 0, "el programa tiene una salida numérica")
	var lost := Game.lost_minutes
	_type(str(answer + 1))
	await _frames(2)
	_check(not Game.completed_steps.has(LAB), "una salida errónea no completa el paso")
	_check(is_equal_approx(Game.lost_minutes, lost + PENALTY_MIN), "una salida errónea cuesta 10 minutos")
	_check(str(_hud.get("_mission_error").text).contains("Incorrecto"), "la salida errónea lo dice en el panel")
	_type(str(answer))
	await _frames(2)
	_check(Game.completed_steps.has(LAB), "la salida correcta completa el paso 2")
	_check(Game.tools.has("cable"), "el paso 2 entrega el cable")


## Paso 3 (S4.3, GDD 8.2 paso 3): el fantasma patrulla la ruta (no es señuelo junto a la PC); llegar no basta: E copia el
## archivo. Si el fantasma persigue, la misión vuelve a la entrada.
func _test_sneak() -> void:
	print("Paso 3 (S4.3): sigilo: el fantasma patrulla la ruta; llegar a la PC no basta, E copia el archivo")
	Game.game_minutes = 120.0 ## 00:00 a. m.: el fantasma patrulla (tramo 1)
	var m := _mission(SNEAK)
	var anchor: Interactable = _main._anchor(SNEAK)
	if m == null or anchor == null:
		_check(false, "el paso 3 existe")
		return
	# La marca de sigilo (y con ella la PC) cae a un ángulo al azar que la misión toma de su propio RNG al empezar (sneak_mission.gd
	# _pick_goal). Con un ángulo distinto cada partida, la PC a veces queda al otro lado de un muro desde el lado de _face y la
	# mirada se queda en la pared. Se fija la semilla de esa misión para que la escena de la prueba sea siempre la misma.
	(m.get("_rng") as RandomNumberGenerator).seed = SNEAK_SEED
	# El fantasma empieza lejos de la entrada, en vigilia. Su casa (estudio, piso 3) queda justo debajo de la secretaría (piso 4) y
	# su detección no mira los pisos: desde allí vería al estudiante a través del forjado, lo perseguiría y la misión fallaría al
	# empezar (sneak_mission _process). Así la prueba no depende del vagabundeo al azar del fantasma.
	_ghost.global_position = _main._walkable(_main._demo_pos("p1_aula_herramienta"))
	_ghost.state = Ghost.State.VIGILIA
	await _face(anchor, 1.2)
	_student._try_interact()
	await _frames(3)
	_check(m.is_active(), "E en la entrada empieza el sigilo")
	var goal: Vector3 = m.goal()
	var start := anchor.global_position
	var mid := (start + goal) * 0.5
	var guard: Vector3 = _ghost.get("_return_target")
	_check(Vector2(guard.x - mid.x, guard.z - mid.z).length() < 2.5, "el fantasma patrulla a mitad de camino, no junto a la PC (guardia)")
	_check(m.parts.size() == 1, "la PC tiene su pieza para copiar el archivo")
	if m.parts.size() != 1:
		return
	var copy: Interactable = m.parts[0]

	# Sin ver al estudiante, el fantasma queda en su casa mientras se prueba la interacción de la PC.
	_ghost.global_position = _ghost.home_position
	_ghost.state = Ghost.State.VIGILIA
	await _go(goal)
	_check(not Game.completed_steps.has(SNEAK), "llegar a la PC sin copiar el archivo no completa el paso")

	var far := goal + Vector3(3.0, 0.0, 0.0)
	await _go(far)
	copy.interact(_student)
	await _frames(2)
	_check(not Game.completed_steps.has(SNEAK), "E lejos de la PC no copia el archivo")
	_check(str(_hud.get("_message").text).contains("Acércate"), "E lejos de la PC dice que hay que acercarse")

	# Persecución: si el fantasma ve al estudiante antes de copiar, el intento falla y la entrada vuelve a estar disponible.
	await _go(goal)
	_ghost.state = Ghost.State.PERSECUCION
	await _frames(3)
	_check(not m.is_active() and not Game.completed_steps.has(SNEAK), "si el fantasma persigue, el sigilo falla y no completa el paso")
	_check(anchor.visible, "tras el fallo la entrada vuelve a estar disponible")
	_ghost.global_position = _main._walkable(_main._demo_pos("p1_aula_herramienta")) # lejos de la entrada (ver arriba: su casa queda debajo)
	_ghost.state = Ghost.State.VIGILIA

	# Intento bueno: entrada, llegar a la PC y copiar con E.
	await _face(anchor, 1.2)
	_student._try_interact()
	await _frames(3)
	_check(m.is_active(), "E en la entrada vuelve a empezar el sigilo")
	await _go(goal)
	await _face(copy, 1.2)
	_check(_student.focused == copy, "el estudiante mira la PC")
	_student._try_interact()
	await _frames(3)
	_check(Game.completed_steps.has(SNEAK), "E en la PC copia el archivo y completa el paso 3")
	_check(Game.has_key(Game.DEAN_KEY), "copiar el archivo entrega la llave del decano")
	_check(Game.tools.has("disco"), "copiar el archivo entrega el disco")


## Copia de la interacción de los tests de misión: mirar la pieza desde 1,2 m (como test_bloque_c).
func _face(piece: Node3D, d: float) -> void:
	await _go(piece.global_position + Vector3(0.0, -0.6, d))
	var eye := _student.camera.global_position
	var dir := piece.global_position - eye
	_student.rotation.y = atan2(-dir.x, -dir.z)
	_student.camera.rotation.x = atan2(dir.y, Vector2(dir.x, dir.z).length())
	await _frames(3)


## Teletransporta al estudiante junto a un punto y espera a que caiga sobre el piso.
func _go(pos: Vector3) -> void:
	_student.global_position = pos + Vector3(0, 1.0, 0)
	_student.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


## Escribe en el campo del panel del HUD y pulsa Enviar (la misma vía que el jugador).
func _type(text: String) -> void:
	(_hud.get("_mission_input") as LineEdit).text = text
	(_hud.get("_mission_send") as Button).pressed.emit()


func _mission(step_id: String) -> Mission:
	for m in _main._missions:
		if m.step_id == step_id:
			return m
	return null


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
