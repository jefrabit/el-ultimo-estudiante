class_name SwitchMission
extends Mission
## Ruta de tiempo (GDD 6.8, 8.2 paso 4). Dos formas:
## - Panel de breakers (S9, data center): un solo panel pegado a la pared. E abre la entrada; el jugador escribe el estado
##   de los 4 breakers según el esquema del panel (los de número primo arriba). Ventana de 45 s desde que se abre.
## - Interruptores sueltos (opcionales, GDD 6.8): activar los tres en 45 s reales. Al resolver, el HUD muestra el resultado.

const WINDOW_S := 45.0
const OFF_COLOR := Color(0.55, 0.12, 0.12)
const ON_COLOR := Color(0.2, 1.0, 0.35)

var puzzle: SwitchPuzzle ## interruptores sueltos (opcionales)
var breakers: BreakerPanel ## panel de breakers (data center): ventana y comparación del patrón
var _panel: Interactable ## pieza única del panel de breakers
var _panel_open := false


## Crea los interruptores sueltos en las posiciones crudas (se proyectan a caminables).
func build_switches(raw_positions: Array) -> void:
	puzzle = SwitchPuzzle.new(raw_positions.size(), WINDOW_S)
	for i in raw_positions.size():
		make_point("[E] Activar interruptor", raw_positions[i], i, OFF_COLOR)
	_paint_all()
	_show_progress()


## Crea el panel de breakers pegado a una pared (S9). panel_center es el centro del panel (en el muro) y wall_normal apunta
## a la sala. La pieza es la única del paso y su origen queda en el piso frente al muro (front_raw, caminable, como make_point):
## así la ruta y la prueba de piso (test_smoke) la miden igual que a las demás piezas. El cuerpo del panel va en el muro.
func build_panel(panel_center: Vector3, wall_normal: Vector3, front_raw: Vector3) -> Interactable:
	breakers = BreakerPanel.new()
	_panel = Interactable.new()
	_panel.step_id = step_id
	_panel.prompt = "[E] Operar el panel de breakers"
	_panel.name = "%s_panel" % step_id
	var world := front_raw
	if walkable.is_valid():
		world = walkable.call(front_raw)
	_panel.transform = Transform3D(Basis.looking_at(-wall_normal, Vector3.UP), world - Vector3(0, 0.4, 0))
	BreakerPanel.build_visual(_panel, BreakerPanel.COUNT, _panel.transform.affine_inverse() * panel_center)
	_panel.on_use = Callable(self, "_on_panel_used")
	add_child(_panel)
	parts.append(_panel)
	_panel.active = is_current()
	_panel.apply_state()
	BreakerPanel.show_pattern(_panel, "0000")
	return _panel


func setup(p_step_id: String, p_anchor: Interactable, p_student: Student, p_ghost: Ghost, p_hud: CanvasLayer, p_walkable: Callable) -> void:
	super.setup(p_step_id, p_anchor, p_student, p_ghost, p_hud, p_walkable)
	if hud != null:
		hud.text_answered.connect(_on_text_answered)
		hud.panel_closed.connect(_on_panel_closed)


## Pulsa el interruptor suelto i. Devuelve el resultado de SwitchPuzzle.Result.
func press(index: int) -> int:
	if not is_current() or puzzle == null:
		return SwitchPuzzle.Result.IGNORED
	var outcome := puzzle.press(index)
	_paint_all()
	match outcome:
		SwitchPuzzle.Result.STARTED:
			say("Interruptor activado. Tienes 45 s para los tres.")
			_show_progress()
		SwitchPuzzle.Result.PROGRESS:
			_show_progress()
		SwitchPuzzle.Result.SOLVED:
			result("Los tres interruptores encendidos.", true)
			complete()
	return outcome


## Patrón que pide el esquema del panel de breakers.
func target_pattern() -> String:
	return BreakerPanel.target_pattern(BreakerPanel.COUNT)


func is_open() -> bool:
	return _panel_open


## Abre la entrada del panel y su ventana de 45 s. Lo llama E sobre el panel.
func open_panel() -> void:
	breakers.open_window()
	_panel_open = true
	if hud != null:
		hud.ask_text(BreakerPanel.ENTRY_TITLE, "%s\n\nEscribe el estado de los %d breakers (1 arriba, 0 abajo):" % [BreakerPanel.SCHEMA, BreakerPanel.COUNT], "0000")
	progress(1.0, "Ventana de 45 s")
	line("Panel de breakers: sigue el esquema y escribe el estado de los 4 breakers antes de que venza la ventana.")


## Entrada del panel. Devuelve true si el patrón es el del esquema y el paso se completó; un error no completa el paso.
func answer_pattern(text: String) -> bool:
	if not is_current() or not _panel_open:
		return false
	BreakerPanel.show_pattern(_panel, text)
	if BreakerPanel.pattern_ok(text, target_pattern()):
		_panel_open = false
		breakers.close()
		if hud != null:
			hud.close_mission_panel()
		result("Breakers en su sitio: el panel acepta el esquema.", true)
		complete()
		return true
	if hud != null:
		hud.set_panel_error("Ese no es el estado del esquema. Revisa qué circuitos van arriba.")
	result("Patrón incorrecto.", false)
	return false


## Cierra la entrada del panel sin resolverla (la ventana se cierra con ella). El paso sigue pendiente.
func close_panel() -> void:
	if breakers != null:
		breakers.close()
	if _panel_open and hud != null:
		hud.close_mission_panel()
	_panel_open = false


func intro() -> void:
	if _panel != null:
		line("Data center: abre el panel de breakers (E) y sigue el esquema pegado a él.")
	else:
		_show_progress()


func _on_part_used(_p_student: Student, index: int) -> void:
	press(index)


func _on_panel_used(_p_student: Student) -> void:
	if not is_current() or _panel_open:
		return
	open_panel()


func _on_text_answered(text: String) -> void:
	if _panel_open:
		answer_pattern(text)


func _on_panel_closed() -> void:
	if breakers != null:
		breakers.close()
	_panel_open = false


func _process(delta: float) -> void:
	if _panel != null:
		_process_panel(delta)
		return
	if puzzle == null or not is_current() or not puzzle.is_running():
		clear_progress()
		return
	if puzzle.tick(delta):
		_paint_all()
		clear_progress()
		result("Se acabó el tiempo: los interruptores se reinician.", false)
		_show_progress()
		return
	progress(puzzle.time_left() / WINDOW_S, "Ventana de 45 s")
	_show_progress()


## Ventana del panel de breakers: si vence, la entrada se cierra y hay que volver a abrirla (E).
func _process_panel(delta: float) -> void:
	if not is_current() or not _panel_open:
		clear_progress()
		return
	if breakers.tick(delta):
		_panel_open = false
		clear_progress()
		if hud != null:
			hud.close_mission_panel()
		result("Se acabó el tiempo: el panel se cierra. Vuelve a abrirlo con E.", false)
		return
	progress(breakers.time_left() / BreakerPanel.WINDOW_S, "Ventana de 45 s")


func _paint_all() -> void:
	for i in parts.size():
		paint(parts[i], ON_COLOR if puzzle.is_on(i) else OFF_COLOR)


func _show_progress() -> void:
	var on := 0
	for i in puzzle.count:
		if puzzle.is_on(i):
			on += 1
	if puzzle.is_running():
		line("Interruptores: %d/%d · quedan %.0f s" % [on, puzzle.count, puzzle.time_left()])
	else:
		line("Interruptores: %d/%d · activa los tres en 45 s" % [on, puzzle.count])
