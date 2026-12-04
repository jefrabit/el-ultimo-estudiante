class_name Mission
extends Node3D
## Base de las misiones de la demo (GDD 6.8). Cada misión vive en el origen del mundo y crea sus
## piezas interactivas (Interactable) con posiciones caminables. Solo completa su paso con
## Game.complete_step cuando el reto está resuelto. Las piezas se muestran solo si el paso es el actual.

const PART_COLOR := Color(0.55, 0.8, 1.0)
const RESULT_S := 2.0 ## un resultado (acierto o error) se muestra 2 s (C4)
## Props CC0 de las piezas (T4): carpeta de notas (Kenney Furniture Kit, books.glb) y herramienta (Kenney Survival Kit).
const FOLDER_MODEL := "res://assets_externos/modelos/furniture/books.glb"
const FOLDER_LONG_M := 0.22 ## libros de una carpeta de notas: 22 cm de lado mayor
const FLOOR_OFFSET := 0.6 ## una pieza se sitúa 0.6 m sobre el piso (el origen de Interactable), como en main.gd
const FurnitureScript := preload("res://scripts/world/furniture.gd")
const OPTIONAL_PART := preload("res://scripts/missions/optional_part.gd") ## piezas de misiones opcionales (GDD 6.8)

var step_id := ""
var anchor: Interactable ## punto de la escena del paso (pizarra, pantalla, marca de inicio)
var parts: Array[Interactable] = []
var student: Student
var ghost: Ghost
var hud: CanvasLayer
var walkable: Callable
var _bar_owner := false ## esta misión tiene la barra de progreso del HUD (C4)
var optional := false ## misión opcional (GDD 6.8): vive mientras no esté hecha y no depende del orden de la ruta


func setup(p_step_id: String, p_anchor: Interactable, p_student: Student, p_ghost: Ghost, p_hud: CanvasLayer, p_walkable: Callable) -> void:
	step_id = p_step_id
	anchor = p_anchor
	student = p_student
	ghost = p_ghost
	hud = p_hud
	walkable = p_walkable


## La misión está activa solo cuando su paso es el siguiente de la ruta y la partida no terminó.
func is_current() -> bool:
	if optional:
		return step_id != "" and Game.is_optional_open(step_id)
	return step_id != "" and Game.is_next_step(step_id) and not Game.finished


## Crea una pieza interactiva en una posición caminable (proyectada con walkable si está disponible).
## model (T4): ruta de un GLB CC0 que se apoya en el piso como señal; sin modelo, solo un resplandor de color.
func make_point(prompt: String, raw_pos: Vector3, index: int, color: Color = PART_COLOR, model: String = "", model_long_m: float = 0.0) -> Interactable:
	var point: Interactable = OPTIONAL_PART.new() if optional else Interactable.new()
	point.step_id = step_id
	point.prompt = prompt
	point.name = "%s_pieza%d" % [step_id, index]
	point.add_child(marker_node(color, model, model_long_m))
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 1.2, 0.8)
	shape.shape = box
	point.add_child(shape)
	add_child(point)
	var world_pos := raw_pos
	if walkable.is_valid():
		world_pos = walkable.call(raw_pos)
	point.position = world_pos - Vector3(0, 0.4, 0)
	point.on_use = Callable(self, "_on_part_used").bind(index)
	point.active = is_current()
	point.apply_state()
	parts.append(point)
	return point


## Marcador de una pieza (T4): un modelo CC0 apoyado en el piso (si model no es "") y una luz suave de color
## ("Brillo") que indica el estado. Sin modelo, la luz queda a la altura del pecho, como antes la esfera.
## La raíz "Marker" está en el origen de la pieza, que ya es 0.6 m sobre el piso.
static func marker_node(color: Color, model: String = "", model_long_m: float = 0.0, lay_down: bool = false) -> Node3D:
	var root := Node3D.new()
	root.name = "Marker"
	var light_y := 0.6
	if model != "":
		var prop := FurnitureScript.fitted_model(model, "max", model_long_m) as Node3D
		if prop != null:
			prop.name = "Prop_" + model.get_file().get_basename()
			prop.position.y -= FLOOR_OFFSET
			if lay_down:
				# Tumbado sobre el piso: el eje largo (Y del modelo) pasa a Z; la mitad del grosor (Z) queda sobre el piso.
				prop.rotation.x = -PI * 0.5
				prop.position.y += (prop.get_meta("tamano") as Vector3).z * 0.5
			root.add_child(prop)
			light_y = -0.45
	var glow := OmniLight3D.new()
	glow.name = "Brillo"
	glow.light_color = color
	glow.light_energy = 0.35
	glow.omni_range = 0.9
	glow.shadow_enabled = false
	glow.position = Vector3(0, light_y, 0)
	root.add_child(glow)
	return root


## Cambia el color de estado de una pieza (interruptores apagados/encendidos): la luz de su marcador.
func paint(point: Interactable, color: Color) -> void:
	var glow := point.get_node_or_null("Marker/Brillo") as OmniLight3D
	if glow == null:
		return
	glow.light_color = color


## Actualiza la línea de misión del HUD (instrucciones y progreso). Solo escribe si la misión es la actual.
func line(text: String) -> void:
	# Una opcional no escribe en la línea de la ruta: su estado va en el registro del teléfono (GDD 6.8, 6.12).
	if hud != null and is_current() and not optional:
		hud.set_mission_line(text)


## Se llama cuando el paso pasa a ser el actual: muestra las instrucciones iniciales.
func intro() -> void:
	pass


## Barra de progreso del HUD (C4): solo la muestra la misión actual. ratio va de 0 a 1.
func progress(ratio: float, caption: String) -> void:
	if hud != null and is_current():
		_bar_owner = true
		hud.show_progress(caption, ratio)


## Oculta la barra si esta misión la estaba mostrando.
func clear_progress() -> void:
	if _bar_owner and hud != null:
		hud.hide_progress()
	_bar_owner = false


## Resultado de un intento (C4): mensaje de 2 s y sonido de acierto (ok) o de error.
func result(text: String, ok: bool) -> void:
	if hud == null:
		return
	hud.show_message(text, RESULT_S)
	if ok:
		hud.play_success()
	else:
		hud.play_error()


func say(text: String) -> void:
	if hud != null:
		hud.show_message(text, 4.0)


## Completa el paso en la ruta. Solo se llama cuando el reto está resuelto.
func complete() -> bool:
	line("")
	clear_progress()
	if optional:
		var accepted := Game.complete_optional(step_id)
		for part in parts: # una opcional hecha no deja piezas visibles
			part.active = false
			part.apply_state()
		return accepted
	return Game.complete_step(step_id)


## Hook de las piezas: el índice llega ligado (bind). Las subclases lo sobrescriben.
func _on_part_used(_p_student: Student, _index: int) -> void:
	pass
