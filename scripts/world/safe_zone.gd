class_name SafeZone
extends Area3D
## Zona segura (GDD 6.5): salón o laboratorio con puerta que se cierra por dentro. El fantasma no entra mientras
## la puerta está cerrada (espera afuera); dentro hay cargador y es punto de reaparición tras morir (GDD 6.10).
## Una zona está oculta (sin luz ni marca) hasta que el estudiante entra por primera vez; en Novato, todas se ven
## desde el inicio (GDD 6.12). El origen de la zona está en el piso; su caja (4 × 3 × 4 m) empieza en el piso.

const BOX := Vector3(4.0, 3.0, 4.0) ## caja de la zona; el fantasma no cruza su cara cuando la puerta está cerrada
const DOOR_FACE_M := 2.0 ## la puerta va en la cara de la caja (2 m del centro), o antes si hay un muro más cerca
const DOOR_SIZE := Vector3(0.9, 2.1, 0.08) ## hoja de la puerta cerrada
const HINGE_SIZE := Vector3(0.08, 2.1, 0.08) ## poste que queda al abrirla: la puerta sigue siendo interactuable

@export var zone_id := "zona"
@export var discovered := false ## se descubre al entrar por primera vez
var locked := false ## puerta cerrada por dentro: el fantasma no entra
var lamp: OmniLight3D ## luz cálida de la zona; visible solo si la zona está marcada
var door: Door ## primera puerta de la zona (compatibilidad); la lista completa es `doors`
var footprint := PackedVector2Array() ## contorno xz del recinto (vacío = caja de BOX)
var doors: Array = [] ## una puerta por cada vano real del recinto (GDD 6.5): E cierra o abre todas a la vez


func _ready() -> void:
	add_to_group("safe_zones")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


## Construye la caja de colisión y la luz antes de añadir la zona al mundo.
func setup(id: String, lamp_color: Color, lamp_energy: float, lamp_range: float) -> void:
	zone_id = id
	name = "Safe_%s" % id
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = BOX
	shape.shape = box
	shape.position = Vector3(0, 1.0, 0)
	add_child(shape)
	lamp = OmniLight3D.new()
	lamp.name = "Luz"
	lamp.light_color = lamp_color
	lamp.light_energy = lamp_energy
	lamp.omni_range = lamp_range
	lamp.position = Vector3(0, 2.2, 0)
	add_child(lamp)
	door = Door.new()
	door.setup(self)
	add_child(door)


## Coloca la puerta en la cara de la caja hacia el muro más cercano (rayos horizontales desde el centro).
## Llamar con la zona ya en su posición y dentro del árbol.
func place_door() -> void:
	var space := get_world_3d().direct_space_state
	var center := global_position + Vector3(0.0, 1.0, 0.0)
	var best_d := DOOR_FACE_M + 1.0
	var dir := Vector3.RIGHT
	for k in 8:
		var angle := TAU * float(k) / 8.0
		var d := Vector3(cos(angle), 0.0, sin(angle))
		var query := PhysicsRayQueryParameters3D.create(center, center + d * best_d)
		query.collision_mask = 1
		var hit := space.intersect_ray(query)
		if hit.is_empty() or absf((hit["normal"] as Vector3).y) > 0.3:
			continue
		var dist := center.distance_to(hit["position"])
		if dist < best_d:
			best_d = dist
			dir = d
	var depth := clampf(best_d - 0.1, 0.5, DOOR_FACE_M)
	door.position = dir * depth
	door.rotation.y = atan2(dir.x, dir.z)


## Puertas en los vanos reales del recinto (building_builder.doors_of): `openings` son los centros de cada vano sobre el piso.
## La zona queda cerrada por dentro solo si TODAS sus puertas se cierran: una puerta cierra la zona entera (GDD 6.5).
func place_doors(openings: Array) -> void:
	doors.clear()
	var c := global_position
	for p in openings:
		var at: Vector3 = p
		var d := Door.new()
		d.setup(self)
		add_child(d)
		d.global_position = Vector3(at.x, c.y, at.z)
		var dir := Vector3(at.x - c.x, 0.0, at.z - c.z).normalized()
		d.rotation.y = atan2(dir.x, dir.z) # la hoja queda en el vano, perpendicular a la dirección de la sala
		doors.append(d)
	door = doors[0] if not doors.is_empty() else null
	refresh_marker()


## Marca de la zona: la luz se ve si está descubierta o si la partida es Novato (GDD 6.12).
func is_marked() -> bool:
	return discovered or Game.difficulty == Game.Difficulty.NOVATO


func refresh_marker() -> void:
	if lamp != null:
		lamp.visible = is_marked()
	for d in doors:
		(d as Door).refresh_prompt()


func set_locked(on: bool) -> void:
	locked = on
	for d in doors:
		(d as Door).refresh_shape()


## true si el punto está dentro de la caja de la zona (su volumen, no el suelo).
func contains(point: Vector3) -> bool:
	var c := global_position + Vector3(0.0, 1.0, 0.0)
	if absf(point.y - c.y) > BOX.y * 0.5:
		return false
	if footprint.size() >= 3:
		return Geometry2D.is_point_in_polygon(Vector2(point.x, point.z), footprint)
	return absf(point.x - c.x) <= BOX.x * 0.5 and absf(point.z - c.z) <= BOX.z * 0.5


## Contorno del recinto en xz de mundo (building_builder): la zona ocupa el recinto entero, no solo su caja, para que
## las puertas de cualquier vano cierren el paso al fantasma (GDD 6.5, cierre desde dentro).
func set_footprint(poly: PackedVector2Array) -> void:
	footprint = poly


## true si alguna zona con la puerta cerrada impide pasar de `from` a `to` (el fantasma no entra en una zona cerrada).
static func blocks_entry(from: Vector3, to: Vector3) -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return false
	for node in tree.get_nodes_in_group("safe_zones"):
		var zone := node as SafeZone
		if zone != null and zone.locked and not zone.contains(from) and zone.contains(to):
			return true
	return false


func _on_body_entered(body: Node3D) -> void:
	if body is Student:
		body.in_safe_zone = true
		discovered = true
		refresh_marker()
		Game.register_safe_position(global_position)


func _on_body_exited(body: Node3D) -> void:
	if body is Student and not _inside_another_zone(body):
		body.in_safe_zone = false


## Al pasar de una zona a otra en el mismo cuadro, la salida puede llegar después de la entrada: no se borra el estado.
func _inside_another_zone(body: Node3D) -> bool:
	for node in get_tree().get_nodes_in_group("safe_zones"):
		var zone := node as SafeZone
		if zone != null and zone != self and zone.overlaps_body(body):
			return true
	return false


## Puerta de la zona (GDD 6.5): E la abre o la cierra. Solo se cierra desde dentro; cerrada, la hoja bloquea el paso.
class Door extends Interactable:
	var zone: SafeZone
	var _leaf: MeshInstance3D
	var _shape: CollisionShape3D


	func setup(owner_zone: SafeZone) -> void:
		zone = owner_zone
		name = "Puerta"
		_shape = CollisionShape3D.new()
		_shape.shape = BoxShape3D.new()
		add_child(_shape)
		_leaf = MeshInstance3D.new()
		_leaf.name = "Hoja"
		var mesh := BoxMesh.new()
		mesh.size = SafeZone.DOOR_SIZE
		_leaf.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.36, 0.22, 0.12)
		_leaf.material_override = mat
		_leaf.position = Vector3(0.0, 1.05, 0.0)
		add_child(_leaf)
		refresh_shape()
		refresh_prompt()


	func interact(student: Student) -> void:
		if zone == null:
			return
		if zone.locked:
			zone.set_locked(false)
		else:
			if not student.in_safe_zone:
				Game.refuse("Cierra la puerta desde dentro de la zona segura.")
				return
			zone.set_locked(true)
		refresh_prompt()


	func refresh_prompt() -> void:
		if zone != null:
			prompt = "Abrir la puerta" if zone.locked else "Cerrar la puerta"


	## Cerrada: hoja completa que bloquea el paso. Abierta: solo el poste, para que siga pudiendo usarse.
	func refresh_shape() -> void:
		if _shape == null:
			return
		var closed := zone != null and zone.locked
		var box := _shape.shape as BoxShape3D
		box.size = SafeZone.DOOR_SIZE if closed else SafeZone.HINGE_SIZE
		_shape.position = Vector3(0.0, 1.05, 0.0) if closed else Vector3(-0.45, 1.05, 0.0)
		_leaf.visible = closed
