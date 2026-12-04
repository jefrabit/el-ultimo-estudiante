class_name SneakMission
extends Mission
## Sigilo (GDD 6.8, 8.2 paso 3). Dos formas:
## - Opcional (sin cambios): al empezar aparece una marca a 6-10 m y el fantasma se envía cerca (señuelo). Llegar a la marca
##   completa la misión. Si entra en PERSECUCION antes de llegar, falla y vuelve a la marca de inicio.
## - Ruta (S4.3, secretaría, enable_route): el fantasma patrulla a mitad de camino entre la entrada y la PC, así que hay que
##   esconderse (C, escondites de la sala) y avanzar cuando se aleja. Llegar a la PC no basta: E en la PC copia el archivo.
##   Si el fantasma persigue antes de copiar, el intento falla y vuelve a la entrada.

const GOAL_RADIUS_M := 1.5
const DECOY_M := 3.0 ## el fantasma se envía a 3 m de la marca, no encima de ella
const COPY_INDEX := 1 ## índice de la pieza "copiar el archivo" (ruta); la misma convención que las demás piezas

var route := false ## ruta de la secretaría (S4.3): guardia en la ruta y copia con E en la PC
var _active := false
var _at_goal := false
var _goal := Vector3.ZERO
var _goal_marker: Node3D
var _copy_point: Interactable
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func setup(p_step_id: String, p_anchor: Interactable, p_student: Student, p_ghost: Ghost, p_hud: CanvasLayer, p_walkable: Callable) -> void:
	super.setup(p_step_id, p_anchor, p_student, p_ghost, p_hud, p_walkable)
	if anchor != null:
		anchor.on_use = Callable(self, "_on_anchor_used")


## Activa la forma de ruta (S4.3): la pieza de copia de la PC existe desde ya, oculta hasta que empieza el sigilo.
func enable_route() -> void:
	route = true
	# Oculta hasta que empieza el sigilo: su sitio inicial es el de la entrada (piso del paso), no el origen del mundo.
	var at := anchor.global_position + Vector3(0, 0.4, 0) if anchor != null else Vector3.ZERO
	_copy_point = make_point("[E] Copiar el archivo de la PC", at, COPY_INDEX, Mission.PART_COLOR)
	_copy_point.suppressed = true
	_copy_point.apply_state()


func intro() -> void:
	if route:
		line("Secretaría: el fantasma patrulla. Escóndete (C) y llega a la PC sin que te vea; pulsa [E] para copiar el archivo.")
	else:
		line("Sigilo: pulsa [E] en la marca de inicio y llega a la marca sin ser visto.")


func is_active() -> bool:
	return _active


func goal() -> Vector3:
	return _goal


## Empieza la misión desde la marca de inicio. origin es la posición del estudiante.
func start(origin: Vector3) -> void:
	if not is_current() or _active:
		return
	_active = true
	_at_goal = false
	_goal = _pick_goal(origin)
	if anchor != null:
		anchor.suppressed = true
		anchor.apply_state()
	_goal_marker = _build_goal_marker()
	add_child(_goal_marker)
	_goal_marker.position = _goal
	if route and _copy_point != null:
		_copy_point.position = (walkable.call(_goal) if walkable.is_valid() else _goal) - Vector3(0, 0.4, 0)
		_copy_point.suppressed = false
		_copy_point.apply_state()
	if ghost != null:
		if route:
			ghost.send_to((origin + _goal) * 0.5) # guardia: patrulla a mitad de camino, no junto a la PC
		else:
			var angle := _rng.randf_range(0.0, TAU)
			var decoy := _goal + Vector3(cos(angle), 0.0, sin(angle)) * DECOY_M
			ghost.send_to(decoy)
	if route:
		say("Llega a la PC sin que el fantasma te vea y copia el archivo con E.")
	else:
		say("Llega a la marca dorada sin que el fantasma te vea.")
	line("Sigilo: llega a la marca (%.0f m)" % MissionRules.flat_distance(origin, _goal))


func _on_anchor_used(p_student: Student) -> void:
	if p_student != null:
		start(p_student.global_position)


func _process(_delta: float) -> void:
	if not _active:
		return
	if not is_current() or student == null:
		_reset()
		return
	if ghost != null and ghost.state == Ghost.State.PERSECUCION:
		_fail()
		return
	var d := MissionRules.flat_distance(student.global_position, _goal)
	if route:
		# La copia es una acción (E en la PC): llegar solo deja la pieza al alcance.
		_at_goal = d <= GOAL_RADIUS_M
		if _at_goal:
			line("Estás en la PC. Pulsa [E] para copiar el archivo.")
		else:
			line("Sigilo: llega a la PC (%.0f m)" % d)
		return
	if d <= GOAL_RADIUS_M:
		_active = false
		_free_marker()
		result("Llegaste sin ser visto.", true)
		complete()
		return
	line("Sigilo: llega a la marca (%.0f m)" % d)


## E en la PC (ruta): solo copia si el estudiante está junto a ella; si no, avisa y no completa el paso.
func _on_part_used(p_student: Student, index: int) -> void:
	if not route or index != COPY_INDEX or not _active:
		return
	var who := p_student if p_student != null else student
	if who == null or MissionRules.flat_distance(who.global_position, _goal) > GOAL_RADIUS_M:
		say("Acércate a la PC para copiar el archivo.")
		return
	_copy()


func _copy() -> void:
	_active = false
	_at_goal = false
	_free_marker()
	if _copy_point != null:
		_copy_point.suppressed = true
		_copy_point.apply_state()
	result("Archivo copiado: te llevas el disco y la llave del decano.", true)
	complete()


func _fail() -> void:
	result("¡Te vio el fantasma! Vuelve a la entrada e inténtalo de nuevo.", false)
	_reset()


func _reset() -> void:
	_active = false
	_at_goal = false
	_free_marker()
	if anchor != null:
		anchor.suppressed = false
		anchor.apply_state()
	if _copy_point != null:
		_copy_point.suppressed = true
		_copy_point.apply_state()
	line("Sigilo: vuelve a la entrada e inténtalo de nuevo." if is_current() else "")


func _free_marker() -> void:
	if _goal_marker != null:
		_goal_marker.queue_free()
		_goal_marker = null


## Elige una marca caminable a 6-10 m del estudiante. Si ninguna intento cae en ese rango, usa la última.
func _pick_goal(origin: Vector3) -> Vector3:
	var candidate := origin
	for attempt in 16:
		var raw := origin + MissionRules.goal_offset(_rng)
		candidate = raw
		if walkable.is_valid():
			candidate = walkable.call(raw)
		if MissionRules.goal_distance_ok(origin, candidate):
			return candidate
	return candidate


func _build_goal_marker() -> Node3D:
	var root := Node3D.new()
	root.name = "MarcaSigilo"
	var mesh := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = GOAL_RADIUS_M
	disk.bottom_radius = GOAL_RADIUS_M
	disk.height = 0.04
	mesh.mesh = disk
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.3)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.75, 0.2)
	mat.emission_energy_multiplier = 1.5
	mesh.material_override = mat
	mesh.position = Vector3(0, -0.95, 0)
	root.add_child(mesh)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.8, 0.4)
	light.light_energy = 0.8
	light.omni_range = 3.0
	light.position = Vector3(0, -0.4, 0)
	root.add_child(light)
	return root
