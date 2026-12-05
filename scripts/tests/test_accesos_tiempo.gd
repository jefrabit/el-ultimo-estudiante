extends Node
## Acceso por tiempo y llave en las dos salidas (T7d; GDD 6.8, 6.9, 6.11, 6.12, 8.2, 13, 18). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_accesos_tiempo.tscn
## La llave final es obligatoria (GDD 6.8). La puerta principal (p1_hall_salida) se abre con la llave a cualquier hora. La puerta de
## servicio (p1_puerta_servicio) pide la llave y, además, su tramo horario: 12:00 a. m. a 2:00 a. m., con el reloj de la noche y los
## minutos perdidos al morir (6.9). Los dos caminos difieren en su acceso: uno siempre abierto, otro por tiempo (6.11). La red se
## completa en Novato, Normal y Pesadilla con las penalizaciones de muerte; cuando cierra el tramo, la principal sigue.
## Las API se llaman con Game.callv y guarda de existencia: una API que falta da FAIL, no un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante quede sobre el piso
const WAIT_LIMIT := 900 ## cuadros máximos para esperar a que la partida esté lista o a que termine una muerte
const FINAL_SEED := 42 ## semilla fija de la partida de prueba (la llave final cae en un sitio conocido)
const EXIT_STEP := "p1_hall_salida"
const SERVICE_STEP := "p1_puerta_servicio"
const DOOR_NAME := "PuertaServicio" ## puerta de servicio montada en main.gd (_mount_door)
const HINGE_NAME := "Bisagra" ## pivote de la hoja: con la puerta usable gira más de OPEN_ANGLE
const OPEN_ANGLE := 1.5
const OPEN_MIN := 120.0 ## 12:00 a. m. en minutos del reloj de la noche (desde 10:00 p. m.)
const CLOSE_MIN := 240.0 ## 2:00 a. m.
const KEY_TEXT := "llave de la puerta principal" ## cómo nombra el HUD la llave que falta
const REACH_TOL_M := 0.5 ## un destino es alcanzable si el camino de la malla llega a 0.5 m o menos (como test_accesos)
## Pasos de la ruta hasta el código (GDD 8.2, pasos 1 a 7), en orden.
const ROUTE_TO_CODE := [
	"p3_sala_estudio_llave", "p3_laboratorio_herramienta", "p4_secretaria_herramienta", "p2_coordinacion_herramienta",
	"p1_aula_herramienta", "subsuelo_almacen_herramienta", "p3_pizarra_codigo",
]

var _failures := 0
var _main: Node


func _ready() -> void:
	Game.show_menu_on_load = false
	_check_time_band()
	_check_exit_paths()
	_check_presets_pure()
	await _check_feedback_scene()
	for preset in [Game.Difficulty.NOVATO, Game.Difficulty.NORMAL, Game.Difficulty.PESADILLA]:
		await _check_network_scene(preset)
	_finish()


## Tramo horario (GDD 6.9): la puerta de servicio abre a las 12:00 a. m. y cierra a las 2:00 a. m., con el mismo reloj que ven los
## relojes de pared, minutos perdidos incluidos.
func _check_time_band() -> void:
	print("Tramo horario: la puerta de servicio abre de 12:00 a. m. a 2:00 a. m. (GDD 6.9, 6.11)")
	_check(_g("service_door_open_at", [OPEN_MIN - 0.1]) == false, "a las 11:59 p. m. el tramo está cerrado")
	_check(_g("service_door_open_at", [OPEN_MIN]) == true, "a las 12:00 a. m. el tramo abre")
	_check(_g("service_door_open_at", [CLOSE_MIN - 0.1]) == true, "a las 1:59 a. m. el tramo sigue abierto")
	_check(_g("service_door_open_at", [CLOSE_MIN]) == false, "a las 2:00 a. m. el tramo cierra")
	_check(_g("clock_text_at", [OPEN_MIN]) == "12:00 a. m." and _g("clock_text_at", [CLOSE_MIN]) == "2:00 a. m.", "los textos de la banda son 12:00 a. m. y 2:00 a. m.")
	Game.reset()
	Game.game_minutes = 100.0 ## 11:40 p. m.
	Game.lost_minutes = 20.0 ## más 20 min perdidos por una muerte: 12:00 a. m.
	_check(_g("service_door_open") == true, "el tramo cuenta los minutos perdidos: 11:40 p. m. + 20 min de muerte abre el tramo")
	Game.game_minutes = 0.0
	Game.lost_minutes = 0.0


## Dos accesos (GDD 6.8, 6.11): la principal pide la llave final a cualquier hora. La de servicio pide la llave y su tramo; con la llave
## dentro del tramo completa la noche por su cuenta. Sin la llave, la negativa nombra la llave aunque esté dentro del tramo.
func _check_exit_paths() -> void:
	print("Dos accesos: la principal abre con la llave a cualquier hora; la de servicio pide la llave y su tramo (GDD 6.8, 6.11)")
	_check(Game.DEMO_ROUTE.back() == EXIT_STEP, "la última pieza de la ruta sigue siendo la puerta principal (GDD 8.2)")
	_fresh(60.0, false)
	_check(not Game.complete_step(EXIT_STEP) and not Game.finished and _has(Game.step_refusal(EXIT_STEP), KEY_TEXT), "a las 11:00 p. m. sin llave, la principal se niega y nombra la llave")
	_fresh(60.0, true)
	_check(not Game.complete_step(SERVICE_STEP) and not Game.finished and _has(Game.step_refusal(SERVICE_STEP), "12:00 a. m."), "con la llave pero antes del tramo, la de servicio se niega y dice a qué hora abre (%s)" % Game.step_refusal(SERVICE_STEP))
	_fresh(60.0, true)
	_check(Game.complete_step(EXIT_STEP) and Game.finished, "con la llave, la principal abre a las 11:00 p. m. (camino siempre abierto)")
	_fresh(150.0, false)
	_check(not Game.complete_step(SERVICE_STEP) and not Game.finished and _has(Game.step_refusal(SERVICE_STEP), KEY_TEXT), "a las 12:30 a. m. sin llave, la de servicio se niega y nombra la llave aunque esté en su tramo")
	_fresh(150.0, true)
	_check(Game.complete_step(SERVICE_STEP) and Game.finished, "a las 12:30 a. m. con la llave, la de servicio completa la noche (camino por tiempo)")
	_fresh(250.0, true)
	_check(not Game.complete_step(SERVICE_STEP) and _has(Game.step_refusal(SERVICE_STEP), "cerró"), "a las 2:10 a. m. con la llave, la de servicio ya cerró (%s)" % Game.step_refusal(SERVICE_STEP))
	_check(Game.complete_step(EXIT_STEP) and Game.finished, "a las 2:10 a. m. con la llave, la principal sigue abierta")
	_fresh(250.0, false)
	_check(not Game.complete_step(EXIT_STEP) and _has(Game.step_refusal(EXIT_STEP), KEY_TEXT), "sin llave, la principal sigue exigiéndola a cualquier hora")


## Por preset (GDD 6.10, 6.12): con dos muertes, la de servicio sigue negándose sin llave dentro del tramo y completa con ella; la
## principal completa con la llave. Con el tramo cerrado por las muertes, la principal sigue abierta.
func _check_presets_pure() -> void:
	print("Presets: con muertes (penalización del preset), cada acceso se cumple por su camino (GDD 6.10, 6.12)")
	for preset in [Game.Difficulty.NOVATO, Game.Difficulty.NORMAL, Game.Difficulty.PESADILLA]:
		var name := _preset_name(preset)
		var lost: float = Game.PRESETS[preset]["lost_minutes_on_death"]
		_fresh(120.0, false, preset, 2)
		_check(is_equal_approx(Game.lost_minutes, lost * 2.0), "%s: dos muertes suman %d min perdidos (hay %.0f)" % [name, int(lost * 2.0), Game.lost_minutes])
		_check(_g("service_door_open") == true, "%s: tras dos muertes el tramo sigue abierto (%s)" % [name, Game.clock_text()])
		_check(not Game.complete_step(SERVICE_STEP) and _has(Game.step_refusal(SERVICE_STEP), KEY_TEXT), "%s: sin llave, la de servicio se niega dentro del tramo" % name)
		_fresh(120.0, true, preset, 2)
		_check(Game.complete_step(SERVICE_STEP) and Game.finished, "%s: con la llave, la de servicio completa la noche tras dos muertes" % name)
		_fresh(120.0, true, preset, 2)
		_check(Game.complete_step(EXIT_STEP) and Game.finished, "%s: con la llave, la principal completa la noche tras dos muertes" % name)
	# Tramo cerrado por las muertes (desde 215 min de reloj): la principal sigue (GDD 6.12, 18).
	for entry in [[Game.Difficulty.NOVATO, 2], [Game.Difficulty.NORMAL, 2], [Game.Difficulty.PESADILLA, 1]]:
		var name := _preset_name(entry[0])
		_fresh(215.0, true, entry[0], entry[1])
		_check(_g("service_door_open") == false and not Game.complete_step(SERVICE_STEP) and _has(Game.step_refusal(SERVICE_STEP), "cerró"), "%s: con %d muerte(s) el tramo ya cerró y la de servicio se niega (%s)" % [name, entry[1], Game.clock_text()])
		_check(Game.complete_step(EXIT_STEP) and Game.finished, "%s: con el tramo cerrado, la principal sigue completando la noche" % name)
	_fresh(120.0, true, Game.Difficulty.PESADILLA, 3)
	_check(_g("service_door_open") == false and _has(Game.step_refusal(SERVICE_STEP), "cerró"), "Pesadilla: tres muertes (135 min) cierran el tramo (%s)" % Game.clock_text())
	_check(Game.complete_step(EXIT_STEP) and Game.finished, "Pesadilla: con tres muertes la principal sigue completando la noche")
	Game.difficulty = Game.Difficulty.NORMAL


## Escena (GDD 6.8, 6.9, 6.11): sin llave, la puerta de servicio se niega dentro y fuera del tramo y el HUD nombra la llave. Con la
## llave, la hoja y el punto cambian dentro del tramo, el HUD lo anuncia y E completa la noche. El registro lo dice.
func _check_feedback_scene() -> void:
	print("Escena: la puerta de servicio pide la llave y su tramo; se ve y se anuncia en el mundo y en el HUD (GDD 6.8, 6.9, 6.11)")
	Game.difficulty = Game.Difficulty.NORMAL
	Game.reset()
	Game.set("final_key_seed", FINAL_SEED)
	Game.game_minutes = 100.0 ## 11:40 p. m.
	Game.lost_minutes = 0.0
	await _mount_main()
	for step in ROUTE_TO_CODE:
		Game.complete_step(step)
	await _frames(3)
	var hud = _main.get("hud")
	var service := _main._anchor(SERVICE_STEP) as Interactable
	_check(service != null, "existe la puerta de servicio como punto de la ruta")
	if service == null:
		await _unmount_main()
		return
	_check(service.prompt.contains(KEY_TEXT) and service.prompt.contains("12:00 a. m."), "sin llave, el punto dice qué falta y a qué hora abre (prompt: «%s»)" % service.prompt)
	_check(absf(_hinge_angle()) < 0.05, "sin llave la hoja está cerrada (bisagra %.2f rad)" % _hinge_angle())
	service.interact(_main.student)
	await _frames(2)
	_check(_message(hud).contains(KEY_TEXT) and not Game.finished and not Game.completed_steps.has(SERVICE_STEP), "antes del tramo y sin llave, la puerta se niega y el HUD nombra la llave (HUD: «%s»)" % _message(hud))
	_check(_objective_text(_main).contains(KEY_TEXT) and _objective_text(_main).contains("12:00 a. m."), "el objetivo nombra la llave y la hora (HUD: «%s»)" % _objective_text(_main))
	Game.game_minutes = 121.0 ## 12:01 a. m.: entra en su tramo, sin llave
	await _frames(3)
	_check(_message(hud).contains("necesitás la llave"), "al abrir el tramo sin llave, el HUD lo dice y pide la llave (HUD: «%s»)" % _message(hud))
	_check(absf(_hinge_angle()) < 0.05, "dentro del tramo y sin llave la hoja sigue cerrada (bisagra %.2f rad)" % _hinge_angle())
	service.interact(_main.student)
	await _frames(2)
	_check(_message(hud).contains(KEY_TEXT) and not Game.finished, "dentro del tramo y sin llave, la puerta se niega y nombra la llave (HUD: «%s»)" % _message(hud))
	Game.give_key(Game.FINAL_KEY)
	await _frames(3)
	_check(absf(_hinge_angle()) > OPEN_ANGLE, "con la llave y dentro del tramo la hoja se abre (bisagra %.2f rad)" % _hinge_angle())
	_check(service.prompt.contains("sal por el patio") and not service.prompt.contains("12:00"), "con la llave, el punto invita a salir por el patio (prompt: «%s»)" % service.prompt)
	_check(_objective_text(_main).contains("2:00 a. m."), "el objetivo dice hasta qué hora está abierta (HUD: «%s»)" % _objective_text(_main))
	service.interact(_main.student)
	await _frames(2)
	_check(Game.finished and Game.completed_steps.has(SERVICE_STEP), "con la llave dentro del tramo, la puerta de servicio completa la noche")
	var log_text := str(load("res://scripts/hud/mission_log.gd").text())
	_check(log_text.contains("12:00 a. m.") and log_text.contains("con la llave final"), "el registro del teléfono dice que la de servicio abre de 12:00 a. m. con la llave")
	await _unmount_main()


## Red completa en un preset (GDD 6.8, 6.12, 18): con dos muertes, todos los pasos y las dos salidas son alcanzables por la malla. Sin
## llave, la de servicio se niega dentro de su tramo; con ella, la principal completa la noche. Cada preset tiene su escena.
func _check_network_scene(preset: int) -> void:
	var name := _preset_name(preset)
	print("Red en %s: con dos muertes, pasos y salidas alcanzables; la de servicio pide la llave y la principal la completa (GDD 6.8, 6.12, 18)" % name)
	Game.difficulty = preset
	Game.reset()
	Game.set("final_key_seed", FINAL_SEED)
	Game.game_minutes = 120.0 ## 12:00 a. m.: el tramo de la puerta de servicio está abierto
	Game.lost_minutes = 0.0
	await _mount_main()
	var student = _main.student
	var hud = _main.get("hud")
	for i in 2:
		Game.on_player_died()
		await _wait_until(func() -> bool: return not student.input_locked)
	await _frames(SETTLE_FRAMES)
	var lost: float = Game.PRESETS[preset]["lost_minutes_on_death"] * 2.0
	_check(is_equal_approx(Game.lost_minutes, lost), "%s: dos muertes suman %d min perdidos (hay %.0f)" % [name, int(lost), Game.lost_minutes])
	var unreachable := []
	for step in ROUTE_TO_CODE + [EXIT_STEP, SERVICE_STEP]:
		var anchor: Interactable = _main._anchor(step)
		if anchor == null or not _reachable(anchor.global_position):
			unreachable.append(step)
	_check(unreachable.is_empty(), "%s: todos los pasos y las dos salidas son alcanzables por la malla (sin alcanzar: %s)" % [name, str(unreachable)])
	for step in ROUTE_TO_CODE:
		Game.complete_step(step)
	await _frames(3)
	var service: Interactable = _main._anchor(SERVICE_STEP)
	if service != null:
		service.interact(student)
	await _frames(2)
	_check(not Game.finished and _message(hud).contains(KEY_TEXT), "%s: sin llave, la de servicio se niega aunque esté en su tramo (HUD: «%s»)" % [name, _message(hud)])
	var key := _main.find_child("LlaveFinal", true, false) as Interactable
	_check(key != null and key.visible and _reachable(key.global_position), "%s: la llave final aparece y es alcanzable" % name)
	if key != null:
		key.interact(student)
	await _frames(2)
	var exit: Interactable = _main._anchor(EXIT_STEP)
	if exit != null:
		exit.interact(student)
	await _frames(2)
	_check(Game.finished and Game.completed_steps.has(EXIT_STEP), "%s: con la llave final, la puerta principal completa la noche" % name)
	await _unmount_main()


## Partida con la ruta hecha hasta el código (paso 7) en el minuto dado. Con with_key, la llave final ya está en el inventario.
## preset: 0 Novato, 1 Normal, 2 Pesadilla (el entero evita referenciar el autoload en un valor por defecto).
func _fresh(minute: float, with_key: bool, preset: int = 1, deaths: int = 0) -> void:
	Game.difficulty = preset
	Game.reset()
	Game.set("final_key_seed", FINAL_SEED)
	Game.game_minutes = minute
	Game.lost_minutes = 0.0
	for i in deaths:
		Game.on_player_died()
	for step in ROUTE_TO_CODE:
		if not Game.complete_step(step):
			_check(false, "la ruta avanza hasta el código: %s no se completó" % step)
			return
	if with_key:
		Game.give_key(Game.FINAL_KEY)


func _mount_main() -> void:
	_main = MAIN.instantiate()
	add_child(_main)
	await _wait_until(func() -> bool: return _main.get("hud") != null and _main.get("_missions").size() > 0)
	await _frames(SETTLE_FRAMES)


func _unmount_main() -> void:
	if _main != null:
		_main.queue_free()
		_main = null
	await _frames(3)


func _preset_name(preset: int) -> String:
	return {Game.Difficulty.NOVATO: "Novato", Game.Difficulty.NORMAL: "Normal", Game.Difficulty.PESADILLA: "Pesadilla"}.get(preset, "?")


func _has(text: Variant, part: String) -> bool:
	return str(text).contains(part)


## Ángulo de la bisagra de la puerta de servicio (0 si la puerta o la bisagra no existen).
func _hinge_angle() -> float:
	var world := _main.get("_world") as Node
	if world == null:
		return 0.0
	var door := world.get_node_or_null(DOOR_NAME) as Node3D
	if door == null:
		return 0.0
	var hinge := door.get_node_or_null(HINGE_NAME) as Node3D
	return hinge.rotation.y if hinge != null else 0.0


## Texto visible del aviso del HUD ("" si no hay método o aviso).
func _message(hud) -> String:
	if hud == null or not hud.has_method("message_text"):
		return ""
	return str(hud.message_text())


func _objective_text(main: Node) -> String:
	var hud = main.get("hud")
	if hud == null:
		return ""
	var label := hud.get("_objective") as Label
	return label.text if label != null else ""


## Llama a un método de Game si existe; null si la API todavía no está.
func _g(method: String, args: Array = []) -> Variant:
	if not Game.has_method(method):
		return null
	return Game.callv(method, args)


## true si el estudiante llega por la malla a un punto a REACH_TOL_M o menos de su destino.
func _reachable(target: Vector3) -> bool:
	var nav: RID = _main.get_world_3d().navigation_map
	var start := NavigationServer3D.map_get_closest_point(nav, _main.student.global_position)
	var dest := NavigationServer3D.map_get_closest_point(nav, target)
	var path: PackedVector3Array = NavigationServer3D.map_get_path(nav, start, dest, true)
	return not path.is_empty() and path[path.size() - 1].distance_to(dest) <= REACH_TOL_M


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
