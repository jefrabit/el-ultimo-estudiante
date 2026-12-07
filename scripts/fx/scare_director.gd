class_name ScareDirector
extends Node
## Sustos programados (S4, T1, GDD 12): cuatro sucesos por partida, uno por vez y solo una vez cada uno.
##   - n3_pasillo_fantasma: al entrar al pasillo N3 (N3-HALL) parpadean las luces del pasillo y, al fondo, una silueta
##     del fantasma aparece 1 s y desaparece.
##   - n3_r01_puerta: al completar el paso del laboratorio (p3_laboratorio_herramienta), portazo en N3-R01.
##   - n4_secretaria_copia: al usar el paso de la secretaría (p4_secretaria_herramienta, copiar el archivo), destello
##     de 0.25 s con el screamer y un chasquido del teléfono.
##   - n3_escalera_susurro: al entrar a la escalera N3 (N3-ESCALERA), pasos arriba (N4) y un susurro.
## Nunca suena en una zona segura (N3-SALATRABAJO, N4-SALAREUNIONES, o student.in_safe_zone) y nunca toca la vida,
## la batería ni los minutos: son solo sonido y luz. Con Game.reduce_flicker, las luces no parpadean.
##
## Uso desde main.gd (una línea, después de construir el edificio):
##   ScareDirector.install(_world, _edificio)
## Las salas y los pasos se buscan por código de recinto (building_builder.gd: room_center, room_polygon, doors_of).

signal scare_fired(id: String)

const GHOST_MODEL := "res://assets_externos/modelos/kenney_graveyard/character-ghost.glb" ## Kenney Graveyard Kit, CC0
const SCREAMER := preload("res://scripts/fx/screamer.gd")
const DOOR_SOUND := "res://assets_externos/sonido/puerta_cierre.ogg" ## Kenney RPG Audio (CC0), como ambience_director
const CORRIDOR_LIGHTS := "LuzPasillo_*"
const SAFE_ROOMS := ["N3-SALATRABAJO", "N4-SALAREUNIONES"]
## Sucesos: "trigger" dice cuándo se disparan ("sala": al entrar al recinto; "paso": al completar el paso de la ruta;
## "usado": al usar la pieza del paso). "lugar" es donde suena el suceso.
const SCARES := {
	"n3_pasillo_fantasma": {"trigger": "sala", "sala": "N3-HALL"},
	"n3_r01_puerta": {"trigger": "paso", "paso": "p3_laboratorio_herramienta", "lugar": "N3-R01"},
	"n4_secretaria_copia": {"trigger": "usado", "paso": "p4_secretaria_herramienta", "lugar": "N4-SECRETARIA"},
	"n3_escalera_susurro": {"trigger": "sala", "sala": "N3-ESCALERA"},
}
const SILHOUETTE_S := 1.0 ## la silueta del fantasma dura 1 s
const SILHOUETTE_HEIGHT_M := 1.8
const SILHOUETTE_ALPHA := 0.85
const FLICKER_S := 1.2 ## parpadeo de las luces del pasillo
const FLICKER_STEP_S := 0.08
const FLICKER_DARK_CHANCE := 0.4
const NEAR_LIGHTS := 4 ## luces del pasillo que parpadean (las más cercanas al estudiante)
const LIGHT_BAND_M := Vector2(1.5, 3.2) ## altura de una luz de techo sobre el piso del nivel
const FAR_MIN_M := 6.0 ## la silueta aparece al fondo del pasillo: entre estas distancias del estudiante
const FAR_MAX_M := 22.0
const ROOM_TOL_M := 3.0 ## altura sobre el piso del nivel que cuenta como dentro del recinto (pisos a 3.5 m; un mueble sube unos 2 m)
const FLASH_S := 0.25 ## destello del screamer en N4-SECRETARIA
const SEARCH_EVERY_S := 0.5 ## cada cuánto se buscan las piezas de la ruta hasta encontrarlas todas

var world: Node3D
var builder: Node
var student
var _counts := {}
var _silhouettes: Array = [] ## [{node, left}]
var _flicker: Array = [] ## [{light, base}]
var _flicker_left := 0.0
var _flicker_step := 0.0
var _search_left := 0.0
var _points_hooked := false
var _door: Node
var _steps: Node
var _whisper: Node
var _glitch: Node


## Crea el director, lo añade a `world` y lo devuelve. `builder` es el edificio (building_builder.gd).
static func install(world_root: Node3D, builder_node: Node) -> Node:
	var director: Node = load("res://scripts/fx/scare_director.gd").new()
	director.name = "ScareDirector"
	director.set("world", world_root)
	director.set("builder", builder_node)
	world_root.add_child(director)
	return director


func _ready() -> void:
	Game.step_completed.connect(_on_step_completed)
	_door = Sfx.make_player(self, "Puerta", DOOR_SOUND, true)
	_steps = Sfx.make_player(self, "PasosArriba", Sfx.FOOTSTEP, true)
	_whisper = Sfx.make_player(self, "Susurro", Sfx.WHISPER, true)
	_glitch = Sfx.make_player(self, "Chasquido", Sfx.FAILURE, false)
	_glitch.set("volume_db", -3.0)


func _process(delta: float) -> void:
	if not _resolve_student():
		return
	_search_left -= delta
	if not _points_hooked and _search_left <= 0.0:
		_search_left = SEARCH_EVERY_S
		_hook_points()
	_update_silhouettes(delta)
	_update_flicker(delta)
	evaluate(student.global_position, _student_safe())


## Sustos por entrar a un recinto. Devuelve los ids que se disparan en esta llamada. No hace nada si `safe` o si la
## posición está en una zona segura. Cada suceso se dispara una sola vez.
func evaluate(pos: Vector3, safe: bool) -> Array:
	var fired_now: Array = []
	if safe or _in_any_safe_room(pos):
		return fired_now
	for id in SCARES:
		var cfg: Dictionary = SCARES[id]
		if cfg["trigger"] != "sala" or not _can_fire(id):
			continue
		if _in_room(pos, cfg["sala"]):
			_fire(id, pos)
			fired_now.append(id)
	return fired_now


## Veces que se disparó un suceso en esta partida (0 o 1).
func fired_count(id: String) -> int:
	return int(_counts.get(id, 0))


## Siluetas del fantasma que siguen en pantalla (1 s cada una).
func silhouettes_alive() -> int:
	return _silhouettes.size()


func _on_step_completed(step_id: String) -> void:
	_on_step_trigger("paso", step_id)


## Pieza de la ruta usada (ok = true cuando se completa su acción).
func on_step_used(step_id: String, ok: bool) -> void:
	if ok:
		_on_step_trigger("usado", step_id)


func _on_step_trigger(kind: String, step_id: String) -> void:
	if _student_safe():
		return
	for id in SCARES:
		var cfg: Dictionary = SCARES[id]
		if cfg["trigger"] == kind and cfg["paso"] == step_id and _can_fire(id):
			_fire(id, student.global_position)


func _fire(id: String, pos: Vector3) -> void:
	_counts[id] = fired_count(id) + 1
	scare_fired.emit(id)
	match id:
		"n3_pasillo_fantasma":
			_scare_corridor(pos)
		"n3_r01_puerta":
			_scare_door(SCARES[id]["lugar"])
		"n4_secretaria_copia":
			_scare_flash()
		"n3_escalera_susurro":
			_scare_stair()


func _can_fire(id: String) -> bool:
	return fired_count(id) == 0


func _resolve_student() -> bool:
	if student != null and is_instance_valid(student):
		return true
	if world == null:
		return false
	for node in world.find_children("*", "CharacterBody3D", true, false):
		if node is Student:
			student = node
			return true
	return false


## Conecta las piezas de la ruta que disparan sustos al usarse (una sola vez cada una, cuando ya existen).
func _hook_points() -> void:
	var wanted := []
	for id in SCARES:
		if SCARES[id]["trigger"] == "usado":
			wanted.append(SCARES[id]["paso"])
	var found := 0
	for node in world.get_tree().root.find_children("*", "Interactable", true, false):
		var point := node as Interactable
		if point == null or not (point.step_id in wanted):
			continue
		found += 1
		if not point.used.is_connected(on_step_used):
			point.used.connect(on_step_used)
	_points_hooked = found >= wanted.size()


func _student_safe() -> bool:
	if student == null or not is_instance_valid(student):
		return true # sin estudiante no hay dónde sonar: no se dispara
	return bool(student.get("in_safe_zone")) or _in_any_safe_room(student.global_position)


func _in_any_safe_room(pos: Vector3) -> bool:
	for code in SAFE_ROOMS:
		if _in_room(pos, code):
			return true
	return false


## true si `pos` está dentro del recinto `code` (plano del nivel, con tolerancia de altura).
func _in_room(pos: Vector3, code: String) -> bool:
	if builder == null:
		return false
	var poly: PackedVector2Array = builder.room_polygon(code)
	if poly.is_empty():
		return false
	var level: String = builder.room_level(code)
	if absf(pos.y - builder.level_y(level)) > ROOM_TOL_M:
		return false
	return Geometry2D.is_point_in_polygon(Vector2(pos.x, -pos.z), poly)


## Pasillo N3: parpadean las luces más cercanas a `here` y una silueta aparece al fondo durante 1 s. El fondo es el
## punto más lejano (FAR_MIN_M..FAR_MAX_M) con línea de visión libre: una luz del pasillo o el centro de un recinto N3.
func _scare_corridor(here: Vector3) -> void:
	var level_y: float = builder.level_y("N3")
	var lights: Array = []
	for node in world.find_children(CORRIDOR_LIGHTS, "OmniLight3D", true, false):
		var light := node as OmniLight3D
		var h := light.global_position.y - level_y
		if h >= LIGHT_BAND_M.x and h <= LIGHT_BAND_M.y:
			lights.append(light)
	lights.sort_custom(func(a: OmniLight3D, b: OmniLight3D) -> bool:
		return a.global_position.distance_to(here) < b.global_position.distance_to(here))
	if not Game.reduce_flicker:
		for i in mini(NEAR_LIGHTS, lights.size()):
			_flicker.append({"light": lights[i], "base": lights[i].light_energy})
		_flicker_left = FLICKER_S
		_flicker_step = 0.0
	var spots: Array[Vector3] = []
	for light in lights:
		spots.append(Vector3(light.global_position.x, level_y, light.global_position.z))
	for code in builder.rooms_on("N3"):
		if not SAFE_ROOMS.has(code):
			spots.append(builder.room_center(code))
	var far_pos := Vector3.ZERO
	var far_d := -1.0
	var found := false
	for spot in spots:
		var d := Vector2(spot.x - here.x, spot.z - here.z).length()
		if d < FAR_MIN_M or d > FAR_MAX_M or d <= far_d:
			continue
		if not _clear_sight(here, spot):
			continue
		far_pos = spot
		far_d = d
		found = true
	if found:
		_spawn_silhouette(far_pos, here)


## true si no hay muros entre los dos puntos (a la altura de los ojos).
func _clear_sight(from: Vector3, to: Vector3) -> bool:
	var eye := Vector3(0.0, 1.4, 0.0)
	var query := PhysicsRayQueryParameters3D.create(from + eye, to + eye)
	query.collision_mask = 1
	return world.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _spawn_silhouette(at: Vector3, toward: Vector3) -> void:
	var holder := Node3D.new()
	holder.name = "SiluetaFantasma"
	world.add_child(holder)
	var model := (load(GHOST_MODEL) as PackedScene).instantiate() as Node3D
	holder.add_child(model)
	SCREAMER.fit_ghost(model, SILHOUETTE_HEIGHT_M)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.02, 0.02, 0.04, SILHOUETTE_ALPHA)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for mesh in _meshes_under(model):
		mesh.material_override = mat
	holder.global_position = at
	var flat := Vector3(toward.x, at.y, toward.z)
	if flat.distance_to(at) > 0.1:
		holder.look_at(flat, Vector3.UP)
	_silhouettes.append({"node": holder, "left": SILHOUETTE_S})


func _update_silhouettes(delta: float) -> void:
	for i in range(_silhouettes.size() - 1, -1, -1):
		var entry: Dictionary = _silhouettes[i]
		entry["left"] = float(entry["left"]) - delta
		if float(entry["left"]) <= 0.0:
			var node: Node = entry["node"]
			if is_instance_valid(node):
				node.queue_free()
			_silhouettes.remove_at(i)


func _update_flicker(delta: float) -> void:
	if _flicker.is_empty():
		return
	_flicker_left -= delta
	_flicker_step -= delta
	if _flicker_step <= 0.0:
		_flicker_step = FLICKER_STEP_S
		for entry in _flicker:
			var light: OmniLight3D = entry["light"]
			if is_instance_valid(light):
				light.light_energy = float(entry["base"]) * (0.0 if randf() < FLICKER_DARK_CHANCE else 1.0)
	if _flicker_left <= 0.0:
		for entry in _flicker:
			var light: OmniLight3D = entry["light"]
			if is_instance_valid(light):
				light.light_energy = float(entry["base"])
		_flicker.clear()


## Portazo: el sonido sale de la puerta del recinto (building_builder.doors_of), o del centro si no tiene vano.
func _scare_door(lugar: String) -> void:
	var at: Vector3 = builder.room_center(lugar)
	var doors: Array = builder.doors_of(lugar)
	if not doors.is_empty():
		at = doors[0]["centro"]
	_door.set("global_position", at)
	Sfx.play(_door)


## Secretaría: destello de 0.25 s del screamer y un chasquido del teléfono.
func _scare_flash() -> void:
	Game.screamer().play(FLASH_S)
	Sfx.play(_glitch)


## Escalera N3 → N4: pasos arriba (en el piso de N4) y un susurro en la escalera.
func _scare_stair() -> void:
	_steps.set("global_position", builder.room_center("N4-ESCALERA"))
	_whisper.set("global_position", builder.room_center("N3-ESCALERA") + Vector3(0.0, 1.0, 0.0))
	Sfx.play(_steps)
	Sfx.play(_whisper)


static func _meshes_under(node: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		out.append(node)
	for child in node.get_children():
		out.append_array(_meshes_under(child))
	return out
