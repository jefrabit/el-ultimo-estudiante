extends Node
## Prueba de accesos, llaves, misión de juego y herramientas (T3a y T3b; GDD 6.2, 6.8, 6.11, 6.12, 8, 8.2). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_accesos.tscn
## T3a: el sótano es una búsqueda con linterna entre cajas (S4.6; sin ajedrez, S7) y cada herramienta da su nombre; el HUD lista
## los nombres. El paso 5 es el circuito de la pizarra (S4.5), probado en test_misiones_5_8.
## T3b: la llave del decano (paso 3) abre el paso 4: sin ella el data center se niega con «Necesitás la llave del decano» y con
## ella responde. La llave final aparece tras el código en uno de 4 sitios que elige la semilla de la partida, alcanzable por la
## malla; su pista depende del preset (6.12). Dos salidas al piso 1 (principal y de servicio) exigen la llave final y cualquiera
## de las dos completa la noche. Las herramientas usan modelos CC0 reales, no primitivas.
## T7d: la puerta principal sigue pidiendo la llave final; la de servicio ya no la pide y abre solo en su tramo (test_accesos_tiempo).
## Las API nuevas se llaman con Game.call/get y guarda de existencia: una API que falta da FAIL, no un error de compilación.

const MAIN := preload("res://scenes/main.tscn")
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante quede sobre el piso
const WAIT_LIMIT := 900 ## cuadros máximos para esperar a que la partida esté lista
const BASEMENT_STEP := "subsuelo_almacen_herramienta"
const LAB_STEP := "p3_laboratorio_herramienta"
const BASEMENT_FLOOR_M := -1.9 ## piso del sótano (GDD 8.2), medido como en test_smoke
const FLOOR_TOL_M := 0.3
const WRONG_PENALTY_MIN := 10.0 ## igual que el error de PuzzleMission (GDD 6.8)
## Pasos de la ruta antes del sótano (GDD 8.2) y sus herramientas, en orden.
const ROUTE_BEFORE_BASEMENT := ["p3_sala_estudio_llave", "p3_laboratorio_herramienta", "p4_secretaria_herramienta", "p2_coordinacion_herramienta", "p1_aula_herramienta"]
const TOOL_STEPS := ["p3_laboratorio_herramienta", "p4_secretaria_herramienta", "p2_coordinacion_herramienta", "p1_aula_herramienta", "subsuelo_almacen_herramienta"]
const TOOL_NAMES := ["cable", "disco", "memoria", "cargador", "carpeta"]
const EXIT_STEP := "p1_hall_salida"
const SERVICE_STEP := "p1_puerta_servicio" ## segunda salida del piso 1 (GDD 6.11: dos caminos a la puerta principal)
const FINAL_SEED := 42 ## semilla de la partida de prueba (GDD 6.11: la llave final cambia por partida)
const SEEDS := [1, 2, 3, 4, 5, 6, 7, 8] ## semillas de la comprobación de sitios
const REACH_TOL_M := 0.5 ## un destino es alcanzable si el camino de la malla llega a 0.5 m o menos (como test_smoke)
const DEAN_MESSAGE := "Necesitás la llave del decano"
const FINAL_MESSAGE := "Necesitás la llave de la puerta principal"
const MODEL_ROOT := "res://assets_externos/modelos/"

var _failures := 0
var _main: Node


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.set("final_key_seed", FINAL_SEED)
	Game.game_minutes = 120.0 ## 00:00 a. m.: el fantasma ya está activo (GDD 5)
	_check_final_key_seeds()
	_check_hints_per_preset()
	_main = MAIN.instantiate()
	add_child(_main)
	await _wait_until(func() -> bool: return _main.get("hud") != null and _main.get("_missions").size() > 0)
	await _frames(SETTLE_FRAMES)
	_check_basement_search()
	await _check_tools_and_basement()
	await _check_final_key_and_exits()
	_finish()


## Búsqueda del sótano (GDD 8.2 paso 6, S4.6): una búsqueda con linterna entre cajas del almacén; no hay mesa de ajedrez (S7).
func _check_basement_search() -> void:
	print("Sótano: búsqueda con linterna entre cajas, sin mesa de ajedrez (GDD 8.2 paso 6; S7)")
	var mission = _mission(BASEMENT_STEP)
	var anchor: Interactable = _main._anchor(BASEMENT_STEP)
	_check(mission is SearchMission and bool(mission.get("needs_light")), "el paso del sótano es una búsqueda con linterna (SearchMission)")
	_check(_main.find_child("Prop_mesa_ajedrez", true, false) == null, "no hay mesa de ajedrez en el sótano (S7)")
	if mission == null or anchor == null:
		return
	var boxes: Array = mission.parts
	var far := 0.0
	for box in boxes:
		far = maxf(far, _flat((box as Node3D).global_position, anchor.global_position))
	_check(boxes.size() >= 3 and far <= 3.0, "hay al menos 3 cajas a 3 m o menos del punto del sótano (%d, la más lejana %.1f m)" % [boxes.size(), far])



## Herramientas (GDD 6.8): cada paso de herramienta da su nombre; el HUD lista los nombres conseguidos. La búsqueda del sótano se
## resuelve con linterna (SearchMission). La llave del decano se comprueba entre el paso 3 y el paso 4 (T3b).
func _check_tools_and_basement() -> void:
	print("Herramientas: cinco con nombre, visual propio y línea en el HUD (GDD 6.8)")
	var hud = _main.get("hud")
	Game.complete_step(ROUTE_BEFORE_BASEMENT[0])
	Game.complete_step(LAB_STEP)
	await _frames(3)
	_check(_status(hud).contains("Herramientas: cable (1/5)"), "el HUD lista la primera herramienta por nombre: «%s»" % _status(hud))
	Game.complete_step("p4_secretaria_herramienta")
	await _frames(3)
	_check(_status(hud).contains("Herramientas: cable, disco (2/5)"), "el HUD lista las dos primeras: «%s»" % _status(hud))
	await _check_dean_key(hud)
	Game.complete_step("p2_coordinacion_herramienta")
	Game.complete_step("p1_aula_herramienta")
	await _frames(3)
	_check(_status(hud).contains("Herramientas: cable, disco, memoria, cargador (4/5)"), "el HUD lista las cuatro primeras: «%s»" % _status(hud))
	_check(Game.tools_collected == 4 and Game.ghost_tier() == Game.tier_for_minutes(Game.game_minutes + Game.lost_minutes), "el contador numérico sigue igual (4 herramientas) y el tramo del fantasma depende solo del reloj (S8)")

	await _solve_basement(hud)
	await _frames(3)
	_check(_status(hud).contains("Herramientas: cable, disco, memoria, cargador, carpeta (5/5)"), "el HUD lista las cinco herramientas: «%s»" % _status(hud))
	var names = Game.get("tools")
	_check(names is Array and Array(names) == TOOL_NAMES, "Game guarda las cinco herramientas con nombre, en orden (%s)" % str(names))
	_check_visuals()


## Llave del decano (GDD 8.2 paso 3 -> paso 4; 6.2): el paso 3 la entrega. Sin ella, el data center se niega con el aviso del HUD
## y el panel de breakers no abre su entrada; con ella, E abre la entrada y no hay aviso (S9: el panel reemplaza los interruptores).
## La llave se quita aquí a mano para simular la falta; en la ruta normal el paso 3 siempre la entrega.
func _check_dean_key(hud) -> void:
	print("Llave del decano: el paso 4 se niega sin ella y se permite con ella (GDD 6.2, 8.2)")
	_check(_g("has_key", ["decano"]) == true, "al completar el paso 3 la secretaría entrega la llave del decano")
	var sw = _mission("p2_coordinacion_herramienta")
	var part: Interactable = sw.parts[0] if sw != null and sw.parts.size() > 0 else null
	var keys = Game.get("keys")
	if part == null or not sw.has_method("is_open") or not Game.has_method("has_key") or not (keys is Array):
		_check(false, "existe el panel de breakers del data center y la llave del decano en Game.keys")
		return
	keys.clear()
	var was_open: bool = sw.is_open()
	part.interact(_main.student)
	await _frames(2)
	_check(_message(hud).contains(DEAN_MESSAGE), "sin la llave del decano el data center se niega con el aviso (HUD: «%s»)" % _message(hud))
	_check(not sw.is_open() and not was_open and not Game.completed_steps.has("p2_coordinacion_herramienta"), "la negativa no abre la entrada del panel ni completa el paso 4")
	_g("give_key", ["decano"])
	part.interact(_main.student)
	await _frames(2)
	_check(sw.is_open() and not was_open, "con la llave del decano E abre la entrada del panel de breakers")
	_check(not _message(hud).contains("Necesitás"), "con la llave del decano no hay aviso de negativa (HUD: «%s»)" % _message(hud))
	sw.close_panel()
	_check(_keys_text(hud).contains("llave del decano"), "la línea de llaves del HUD muestra la llave del decano (HUD: «%s»)" % _keys_text(hud))


## Búsqueda del sótano (S4.6): a oscuras no se revisa; una caja vacía suena el error y no completa el paso; la caja de la carpeta
## con la linterna encendida lo completa y suena el acierto.
func _solve_basement(hud) -> void:
	var m = _mission(BASEMENT_STEP)
	if m == null or not m.has_method("start_search"):
		_check(false, "el sótano tiene su búsqueda (SearchMission)")
		return
	var target: int = int(m.get("target"))
	var empty := 0 if target != 0 else 1
	var error_before := Sfx.plays(hud.get("sfx_error"))
	var success_before := Sfx.plays(hud.get("sfx_success"))
	_check(m.start_search(target, false) == SearchMission.Start.DARK, "a oscuras (sin linterna) no se revisa la caja")
	m.start_search(empty, true)
	m.finish_search(empty)
	await _frames(2)
	_check(Sfx.plays(hud.get("sfx_error")) == error_before + 1 and not Game.completed_steps.has(BASEMENT_STEP), "una caja vacía suena el error y no completa el paso del sótano")
	m.start_search(target, true)
	m.finish_search(target)
	await _frames(2)
	_check(Game.completed_steps.has(BASEMENT_STEP), "la caja de la carpeta con linterna completa el paso del sótano")
	_check(Sfx.plays(hud.get("sfx_success")) == success_before + 1, "la carpeta suena el acierto")



## Llave final y dos salidas (GDD 6.11, 8.2 paso 7-8): tras el código aparece la llave final, alcanzable y en el sitio que elige
## la semilla; la pista de la objetivo depende del preset. Ambas puertas se niegan sin la llave; con ella, la puerta de servicio
## completa la noche (la puerta principal la cubre test_full_run).
func _check_final_key_and_exits() -> void:
	print("Llave final y dos salidas: el código hace aparecer la llave; la principal la exige y la de servicio abre en su tramo (GDD 6.11, 8.2)")
	var hud = _main.get("hud")
	var code_point: Interactable = _main._anchor("p3_pizarra_codigo")
	if code_point != null:
		code_point.submit_code(Game.secret_code)
	await _frames(3)
	_check(Game.completed_steps.has("p3_pizarra_codigo"), "el código del paso 7 se acepta")
	var key := _main.find_child("LlaveFinal", true, false) as Interactable
	_check(key != null and key.visible, "tras el código aparece la llave final en la escena")
	var exit: Interactable = _main._anchor(EXIT_STEP)
	var alt: Interactable = _main._anchor(SERVICE_STEP)
	_check(alt != null and exit != null, "existen las dos puertas del piso 1 (principal y de servicio)")
	if key == null or alt == null or exit == null:
		return
	_check(_reachable(key.global_position), "la llave final es alcanzable por la malla desde el estudiante")
	var expected: Interactable = _main._anchor(str(_g("final_key_step", [])))
	_check(expected != null and _flat(key.global_position, expected.global_position) <= 4.0, "la llave final está junto al sitio que elige la semilla (%s)" % str(_g("final_key_step", [])))
	_check(absf(alt.global_position.y - exit.global_position.y) < 0.5, "las dos salidas están en el mismo piso (%.2f y %.2f m)" % [alt.global_position.y, exit.global_position.y])
	_check(_reachable(alt.global_position) and _reachable(exit.global_position), "las dos puertas son alcanzables por la malla desde el estudiante")
	var objective := _objective_text(_main)
	Game.difficulty = Game.Difficulty.NORMAL # GDD 6.12: la pista de esta comprobación es la de Normal
	var hint := str(_g("final_key_hint", []))
	# GDD 6.12 (decisión T5): la pista va en el registro del teléfono, no en la objetivo del HUD.
	_check(objective.contains("llave de la puerta principal") and not objective.contains("Pista"), "la objetivo pide la llave de la puerta principal sin pista (HUD: «%s»)" % objective)
	var log_text := str(load("res://scripts/hud/mission_log.gd").text())
	# GDD 6.12: en Normal la pista no va al teléfono; va en la pantalla del data center (_check_data_center_screen).
	_check(hint != "" and not log_text.contains(hint) and not log_text.contains("Pista"), "en Normal el registro del teléfono no da la pista de la llave final (%s)" % hint)
	_check_data_center_screen(hint)

	# T7d (GDD 6.8): la llave final es obligatoria en las dos salidas; la de servicio, además, solo abre en su tramo (12:00-2:00 a. m.).
	Game.game_minutes = 60.0 ## 11:00 p. m.: antes del tramo de la puerta de servicio
	await _frames(2) # el cambio de tramo se anuncia en el siguiente cuadro; el aviso de la negativa va después
	exit.interact(_main.student)
	await _frames(2)
	_check(_message(hud).contains(FINAL_MESSAGE) and not Game.finished, "la puerta principal se niega sin la llave final (HUD: «%s»)" % _message(hud))
	alt.interact(_main.student)
	await _frames(2)
	_check(_message(hud).contains(FINAL_MESSAGE) and not Game.finished, "la puerta de servicio se niega sin la llave y el HUD nombra la llave (HUD: «%s»)" % _message(hud))

	key.interact(_main.student)
	await _frames(2)
	_check(_g("has_key", ["final"]) == true, "tomar la llave final la añade al inventario")
	_check(not key.visible, "la llave final desaparece al tomarla")
	_check(_keys_text(hud).contains("llave de la puerta principal"), "la línea de llaves del HUD muestra la llave final (HUD: «%s»)" % _keys_text(hud))

	alt.interact(_main.student)
	await _frames(2)
	_check(_message(hud).contains("12:00 a. m.") and not Game.finished, "con la llave, la de servicio fuera de su tramo se niega y dice a qué hora abre (HUD: «%s»)" % _message(hud))

	exit.interact(_main.student)
	await _frames(2)
	_check(Game.completed_steps.has(EXIT_STEP) and Game.finished, "con la llave final, la puerta principal completa la noche (victoria)")


## Sitios de la llave final (GDD 6.11): hay al menos 3, la semilla elige uno válido y distintas semillas dan sitios distintos.
func _check_final_key_seeds() -> void:
	print("Llave final: al menos 3 sitios y la semilla de cada partida elige uno (GDD 6.11)")
	var has_api := Game.has_method("pick_final_spot") and Game.has_method("final_key_count")
	_check(has_api, "Game expone los sitios de la llave final y la elección por semilla")
	if not has_api:
		return
	var count: int = int(_g("final_key_count", []))
	_check(count >= 3, "hay al menos 3 sitios candidatos para la llave final (%d)" % count)
	var seen := {}
	var in_range := true
	for s in SEEDS:
		var i: int = int(_g("pick_final_spot", [s, count]))
		seen[i] = true
		if i < 0 or i >= count:
			in_range = false
	_check(in_range, "cada semilla elige un sitio válido")
	_check(seen.size() >= 2, "semillas distintas eligen sitios distintos (%d sitios en %d semillas)" % [seen.size(), SEEDS.size()])
	_check(int(_g("final_key_index", [])) == int(_g("pick_final_spot", [FINAL_SEED, count])), "la partida usa la semilla y elige el sitio que da la misma semilla")


## Pantalla del data center (GDD 6.12, Normal): su cara muestra la pista de la llave final y con E se lee como una nota.
## En Novato y en Pesadilla la cara queda vacía: Novato la lleva el teléfono y Pesadilla no la da en pantalla.
func _check_data_center_screen(hint: String) -> void:
	print("Pantalla del data center: en Normal muestra la pista de la llave final y se lee con E (GDD 6.12)")
	var screens := get_tree().get_nodes_in_group("data_center_screens")
	_check(screens.size() == 1, "hay una pantalla del data center en la partida (%d)" % screens.size())
	if screens.size() != 1:
		return
	var screen = screens[0]
	var label = screen.get("label")
	_check(hint != "" and label != null and label.visible and str(label.text) == hint, "en Normal la cara de la pantalla muestra la pista («%s»)" % hint)
	var opened := []
	var on_read := func(node: Node) -> void: opened.append(node)
	screen.read_requested.connect(on_read)
	screen.interact(_main.student)
	screen.read_requested.disconnect(on_read)
	_main.get("hud").close_reading()
	_check(opened.size() == 1 and str(screen.get("note_body")).contains(hint), "con E la pantalla se lee y su texto lleva la pista")
	Game.difficulty = Game.Difficulty.NOVATO
	screen.refresh()
	_check(not label.visible, "en Novato la cara de la pantalla queda vacía (la pista va en el teléfono)")
	Game.difficulty = Game.Difficulty.PESADILLA
	screen.refresh()
	_check(not label.visible and not str(screen.get("note_body")).contains("llave está en"), "en Pesadilla la pantalla no da pista")
	Game.difficulty = Game.Difficulty.NORMAL
	screen.refresh()
	_check(label.visible and str(label.text) == hint, "al volver a Normal la cara vuelve a mostrar la pista")


## Pista de la llave final por preset (GDD 6.12): Novato nombra la sala; Normal solo el piso; Pesadilla no da pista.
func _check_hints_per_preset() -> void:
	print("Pista de la llave final por preset: Novato sala, Normal piso, Pesadilla ninguna (GDD 6.12)")
	var has_api := Game.has_method("final_key_hint_for")
	_check(has_api, "Game da la pista de la llave final según la dificultad")
	if not has_api:
		return
	var novato := str(_g("final_key_hint_for", [0, 0]))
	var normal := str(_g("final_key_hint_for", [1, 0]))
	var pesadilla := str(_g("final_key_hint_for", [2, 0]))
	_check(novato.contains("sala de investigación"), "Novato: la pista nombra la sala («%s»)" % novato)
	_check(normal.contains("piso 3") and not normal.contains("sala de investigación"), "Normal: la pista solo da el piso («%s»)" % normal)
	_check(pesadilla == "", "Pesadilla: no hay pista («%s»)" % pesadilla)
	var previous = Game.get("difficulty")
	Game.set("difficulty", 2)
	_check(str(_g("final_key_hint", [])) == "", "el preset activo (Pesadilla) no muestra pista")
	Game.set("difficulty", previous)


## Herramientas (GDD 6.8): cada paso de herramienta tiene su visual con nombre, hecho con un modelo CC0 importado (no con
## una malla primitiva de Godot); los cinco visuales tienen forma distinta (tamaño de su caja).
func _check_visuals() -> void:
	print("Herramientas: cada visual es un modelo CC0 importado, no una primitiva (GDD 6.8)")
	var shapes := {}
	var named := 0
	var real := 0
	for i in TOOL_STEPS.size():
		var anchor: Node = _main._anchor(TOOL_STEPS[i])
		var visual := anchor.find_child("Herramienta_" + TOOL_NAMES[i], true, false) as Node3D if anchor != null else null
		if visual == null:
			continue
		named += 1
		var s := _world_aabb(visual).size
		shapes["%.3f,%.3f,%.3f" % [s.x, s.y, s.z]] = true
		if _is_imported_model(visual):
			real += 1
	_check(named == 5, "cada herramienta tiene su visual con nombre (%d de 5)" % named)
	_check(real == 5, "cada herramienta usa un modelo importado de assets_externos/modelos (%d de 5)" % real)
	_check(shapes.size() == 5, "los cinco visuales tienen forma distinta (%d formas)" % shapes.size())


## true si el visual lleva un modelo importado (metadato "modelo" de ToolProps) y ninguna de sus mallas es primitiva.
func _is_imported_model(visual: Node3D) -> bool:
	var prop := visual.find_child("Prop_*", false, false) as Node3D
	if prop == null or not prop.has_meta("modelo") or not str(prop.get_meta("modelo")).begins_with(MODEL_ROOT):
		return false
	for mi in visual.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		if mesh == null or mesh is PrimitiveMesh:
			return false
	return true


func _mission(step_id: String):
	for m in _main.get("_missions"):
		if m.step_id == step_id:
			return m
	return null


func _status(hud) -> String:
	if hud == null or not hud.has_method("status_text"):
		return ""
	return str(hud.status_text())


## Texto de la línea de llaves del HUD ("" si no hay método).
func _keys_text(hud) -> String:
	if hud == null or not hud.has_method("keys_text"):
		return ""
	return str(hud.keys_text())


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
func _g(method: String, args: Array) -> Variant:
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


func _button(buttons: Array, move: String) -> Button:
	for b in buttons:
		var btn := b as Button
		if btn != null and btn.text.ends_with(move):
			return btn
	return null


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## AABB mundial de un nodo: une las AABB de sus mallas, ya transformadas.
func _world_aabb(node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var part: AABB = m.global_transform * m.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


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
