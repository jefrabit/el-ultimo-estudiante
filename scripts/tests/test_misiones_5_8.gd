extends Node
## Misiones 5-8 (mobiliario-y-misiones T4; S7 sin ajedrez; S4.5-S4.7 del diseño de misiones): circuito de la pizarra del Aula 01,
## búsqueda con linterna en el sótano, código de 4 dígitos deducido de la pantalla y la pizarra (no impreso en el HUD) y llave
## final alcanzable desde todos sus sitios (R2). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_misiones_5_8.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Las APIs nuevas se leen con call()/get()/has_method() para que una prueba en
## rojo falle con un mensaje, no con un error de compilación. Las piezas se usan por su interacción pública (E sobre la pieza).

const MAIN := preload("res://scenes/main.tscn")
const LOGIC_SCRIPT := "res://scripts/missions/logic_circuit.gd"
const SETTLE_FRAMES := 30 ## cuadros de física para que el estudiante quede sobre el piso
const WAIT_LIMIT := 900
const CIRCUIT_STEP := "p1_aula_herramienta"
const BASEMENT_STEP := "subsuelo_almacen_herramienta"
const REACH_TOL_M := 0.5 ## un destino es alcanzable si el camino de la malla llega a 0.5 m o menos (como test_smoke)
const PENALTY_MIN := 10.0 ## error de una misión con riesgo (GDD 6.8)
const CLUE_STEPS := ["p3_laboratorio_herramienta", "p2_coordinacion_herramienta", "p1_aula_herramienta", "subsuelo_almacen_herramienta"]
const SCHEMA_TEXT := "S = (A y B) o (C y no A)"
const FINAL_SEED := 42

var _failures := 0
var _main: Node3D
var _student: Student


func _ready() -> void:
	Game.show_menu_on_load = false
	Game.reset()
	Game.set("final_key_seed", FINAL_SEED)
	Game.game_minutes = 120.0 ## 00:00 a. m.: el fantasma ya está activo (GDD 5)
	Game.tools_collected = 1
	Game.difficulty = Game.Difficulty.NORMAL
	_test_logic_rules()
	_main = MAIN.instantiate()
	add_child(_main)
	var ready_ok: bool = await _wait_until(func() -> bool: return _main.get("hud") != null and _main.get("_missions").size() == 6)
	_check(ready_ok, "la partida arranca con sus 6 misiones")
	if ready_ok:
		_student = _main.student
		await _frames(SETTLE_FRAMES)
		_test_no_chess_or_pingpong()
		await _test_circuit()
		await _test_basement_search()
		_test_code_clues()
		_test_final_key_candidates_reachable()
	_finish()


## Regla pura del circuito del Aula 01 (GDD 6.8 académico): S = (A y B) o (C y no A). Con las tres entradas abajo, la salida es 0.
func _test_logic_rules() -> void:
	print("Circuito (regla): S = (A y B) o (C y no A); con las entradas en 0 la salida es 0")
	var lc = load(LOGIC_SCRIPT)
	_check(lc != null, "existe la regla del circuito (scripts/missions/logic_circuit.gd)")
	if lc == null:
		return
	_check(int(lc.call("output", 0, 0, 0)) == 0, "con A, B y C abajo la salida es 0")
	_check(int(lc.call("output", 1, 1, 0)) == 1 and int(lc.call("output", 0, 0, 1)) == 1, "A y B arriba dan 1; C arriba con A abajo da 1")
	_check(int(lc.call("output", 1, 0, 0)) == 0 and int(lc.call("output", 1, 0, 1)) == 0 and int(lc.call("output", 0, 1, 0)) == 0, "A sola, B sola o A con C dan 0")
	var constants: Dictionary = lc.get_script_constant_map()
	_check(String(constants.get("SCHEMA", "")).contains(SCHEMA_TEXT), "el esquema escrito en la pizarra es la fórmula del circuito (%s)" % SCHEMA_TEXT)


## S7 (usuario): "Mantener mi decisión: sin ajedrez". Ni la misión, ni las mesas, ni los sonidos de ajedrez o ping-pong.
func _test_no_chess_or_pingpong() -> void:
	print("Sin ajedrez ni ping-pong (S7): ni misión, ni mesas, ni sonidos de mesa en la escena")
	_check(_main.find_child("Prop_mesa_ajedrez", true, false) == null, "no hay mesa de ajedrez en el sótano (Prop_mesa_ajedrez)")
	_check(_main.find_child("Prop_ajedrez", true, false) == null, "no hay piezas de ajedrez en la escena (Prop_ajedrez)")
	_check(_main.find_child("Prop_pingpong", true, false) == null, "no hay mesa de ping-pong en la escena (Prop_pingpong)")
	_check(_main.find_child("PingPong", true, false) == null and _main.find_child("Ajedrez_Pieza", true, false) == null, "no hay reproductores de rebote de ping-pong ni de click de ajedrez")
	var chess := 0
	for m in _main.get("_missions"):
		if m.get_script() != null and m.get_script().get_global_name() == "ChessMission":
			chess += 1
	_check(chess == 0, "ninguna misión de la ruta es de ajedrez (%d)" % chess)


## Misión 5 (Aula 01, S4.5): el circuito de la pizarra. E pone cada entrada; E en la salida la confirma. Con las entradas en
## 0 0 0 o en 1 0 0, confirmar es un error: cuesta 10 min y no completa el paso. Con A y B arriba, la salida es 1 y completa.
## La fórmula está escrita en el mundo (pizarra), no en el HUD.
func _test_circuit() -> void:
	print("Misión 5 (Aula 01): circuito de la pizarra; entradas con E, salida confirmada; error con riesgo (GDD 6.8, 8.2 paso 5)")
	_advance_to(CIRCUIT_STEP) ## completa el data center: su aviso no debe mostrar el código (S4.7)
	_check(not _hud_texts(_main.get("hud")).contains(Game.secret_code), "al completar el data center el HUD no muestra el código")
	var m = _mission(CIRCUIT_STEP)
	var is_circuit: bool = m != null and m.get_script() != null and m.get_script().get_global_name() == "CircuitMission"
	_check(is_circuit, "el paso 5 es un circuito (CircuitMission), no un problema de texto")
	if not is_circuit:
		return
	var parts: Array = m.parts
	_check(parts.size() == 4, "el circuito tiene 3 entradas y una salida (%d piezas)" % parts.size())
	if parts.size() != 4:
		return
	_check(_in_world_label_with(SCHEMA_TEXT) != null, "la fórmula del circuito está en la pizarra del aula (Label3D en el mundo)")
	_check(_clue_visible(CIRCUIT_STEP) == false, "antes de resolverlo, el dígito del circuito no se ve")

	var lost0: float = Game.lost_minutes
	parts[3].interact(_student) ## confirmar con las entradas abajo
	await _frames(2)
	_check(not Game.completed_steps.has(CIRCUIT_STEP), "confirmar con las tres entradas abajo no completa el paso")
	_check(absf((Game.lost_minutes - lost0) - PENALTY_MIN) < 0.01, "una salida errónea quita 10 min (%.1f)" % (Game.lost_minutes - lost0))

	parts[0].interact(_student) ## A arriba: 1 0 0, la salida sigue en 0
	parts[3].interact(_student)
	await _frames(2)
	_check(not Game.completed_steps.has(CIRCUIT_STEP), "con solo A arriba (1 0 0) la salida es 0 y no completa el paso")
	_check(absf((Game.lost_minutes - lost0) - 2.0 * PENALTY_MIN) < 0.01, "la segunda salida errónea suma otros 10 min (%.1f)" % (Game.lost_minutes - lost0))

	parts[1].interact(_student) ## B arriba: 1 1 0, la salida es 1
	parts[3].interact(_student)
	await _frames(2)
	_check(Game.completed_steps.has(CIRCUIT_STEP), "con A y B arriba (1 1 0) la salida es 1 y completa el paso")
	_check(_clue_visible(CIRCUIT_STEP) == true, "al resolver el circuito aparece su dígito en la pizarra")


## Misión 6 (sótano, S4.6 y GDD 8.2 paso 6): búsqueda entre cajas con la linterna encendida (no ajedrez). A oscuras no se revisa;
## una caja vacía no completa el paso; la caja con la carpeta sí, y deja su dígito en el mundo.
func _test_basement_search() -> void:
	print("Misión 6 (sótano): búsqueda entre cajas con linterna (GDD 6.8 búsqueda, 8.2 paso 6)")
	_advance_to(BASEMENT_STEP)
	var m = _mission(BASEMENT_STEP)
	var is_search: bool = m is SearchMission and bool(m.get("needs_light"))
	_check(is_search, "el paso del sótano es una búsqueda con linterna (SearchMission), no un reto de ajedrez")
	if not is_search:
		return
	var boxes: Array = m.parts
	_check(boxes.size() >= 3, "hay al menos 3 cajas que revisar (%d)" % boxes.size())
	var target: int = int(m.get("target"))
	var empty := 0 if target != 0 else 1
	_check(m.start_search(target, false) == SearchMission.Start.DARK and not m.is_searching(), "sin linterna la caja no se revisa (está oscuro)")
	_check(m.start_search(empty, true) == SearchMission.Start.STARTED, "con linterna encendida empieza la revisión de una caja")
	m.finish_search(empty)
	_check(not Game.completed_steps.has(BASEMENT_STEP), "una caja vacía no completa el paso del sótano")
	_check(m.start_search(target, true) == SearchMission.Start.STARTED, "con linterna se puede revisar la caja de la carpeta")
	_check(m.finish_search(target) and Game.completed_steps.has(BASEMENT_STEP), "la caja de la carpeta completa el paso del sótano")
	_check(_clue_visible(BASEMENT_STEP) == true, "al encontrar la carpeta aparece su dígito en el sótano")


## Código por deducción (S4.7, GDD 8.2 paso 7): cada misión deja un dígito en su pantalla o pizarra; el código se escribe de arriba
## abajo por piso (3, 2, 1, sótano). Los dígitos son Label3D del mundo, no texto del HUD; el HUD nunca muestra el código.
func _test_code_clues() -> void:
	print("Código por deducción: un dígito por misión en el mundo, en orden de piso; el HUD no muestra el código (S4.7)")
	var clues := get_tree().get_nodes_in_group("code_clues")
	_check(clues.size() == 4, "hay 4 dígitos del código en el mundo (%d)" % clues.size())
	var by_step := {}
	for c in clues:
		by_step[str((c as Node).get_meta("paso", ""))] = c
	var in_order := true
	var all_in_world := true
	for i in CLUE_STEPS.size():
		var label := by_step.get(CLUE_STEPS[i]) as Label3D
		if label == null:
			in_order = false
			continue
		if not label.visible or label.text != Game.secret_code[i]:
			in_order = false
		if not _main.is_ancestor_of(label):
			all_in_world = false
	_check(in_order, "cada dígito es el del código en su posición de la lista de pisos (%s)" % Game.secret_code)
	_check(all_in_world, "los dígitos son nodos del mundo, no del HUD")
	var hud = _main.get("hud")
	var shown := _hud_texts(hud)
	_check(not shown.contains(Game.secret_code), "el HUD no muestra el código (ni en el aviso ni en las líneas)")
	var code_point: Interactable = _main._anchor("p3_pizarra_codigo")
	_check(code_point != null and code_point.needs_code, "el paso 7 pide el código en la pizarra")
	_check(code_point != null and code_point.submit_code("0000" if Game.secret_code != "0000" else "1111") == false, "un código erróneo en la pizarra no completa el paso 7")


## R2 (S2 y riesgo R2 de mobiliario): todos los sitios candidatos de la llave final son alcanzables desde el estudiante. Antes, uno
## de ellos quedaba bajo la mesa de ajedrez del sótano.
func _test_final_key_candidates_reachable() -> void:
	print("Llave final: todos los sitios candidatos son alcanzables desde el estudiante (R2, GDD 6.11)")
	var sites: Array = _main.call("_final_key_candidates")
	var unreachable := 0
	var under_furniture := 0
	var space := _main.get_world_3d().direct_space_state
	for s in sites:
		if not _reachable(s as Vector3):
			unreachable += 1
		# Una llave bajo un mueble no se puede tomar (la mesa de ajedrez tapaba uno de ellos): ningún cuerpo de mobiliario en su sitio.
		var probe := PhysicsShapeQueryParameters3D.new()
		var ball := SphereShape3D.new()
		ball.radius = 0.3
		probe.shape = ball
		probe.transform = Transform3D(Basis(), (s as Vector3) + Vector3(0, 0.5, 0))
		probe.collision_mask = 2
		if not space.intersect_shape(probe, 1).is_empty():
			under_furniture += 1
	_check(sites.size() >= 4 and unreachable == 0, "los %d sitios candidatos de la llave final son alcanzables (%d no)" % [sites.size(), unreachable])
	_check(under_furniture == 0, "ningún sitio candidato de la llave final queda bajo un mueble (%d bajo mueble)" % under_furniture)


## Pasos previos por la API de Game (la ruta ya se probó en las suites de cada paso).
func _advance_to(step: String) -> void:
	for s in Game.DEMO_ROUTE:
		if s == step:
			return
		if not Game.completed_steps.has(s):
			Game.complete_step(s)


func _mission(step_id: String):
	for m in _main.get("_missions"):
		if m.step_id == step_id:
			return m
	return null


## Label3D del mundo que contiene el texto dado; null si no hay ninguno.
func _in_world_label_with(text: String) -> Label3D:
	for node in _main.find_children("*", "Label3D", true, false):
		if str((node as Label3D).text).contains(text):
			return node as Label3D
	return null


## true si el dígito del paso está visible en el mundo; false si está oculto o no existe.
func _clue_visible(step_id: String) -> bool:
	for c in get_tree().get_nodes_in_group("code_clues"):
		if str((c as Node).get_meta("paso", "")) == step_id:
			return (c as Label3D).visible
	return false


## Todo el texto visible del HUD (etiquetas y aviso), en una sola cadena.
func _hud_texts(hud) -> String:
	if hud == null:
		return ""
	var out := str(hud.message_text())
	for node in hud.find_children("*", "Label", true, false):
		out += "\n" + str((node as Label).text)
	return out


## true si el estudiante llega por la malla a un punto a REACH_TOL_M o menos.
func _reachable(target: Vector3) -> bool:
	var nav: RID = _main.get_world_3d().navigation_map
	var start := NavigationServer3D.map_get_closest_point(nav, _student.global_position)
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
