class_name Interactable
extends StaticBody3D
## Punto de interacción de la ruta de la demo (GDD 8.2). Cada paso se llama con su id.
## Si needs_code es true, el paso pide el código de 4 dígitos antes de completarse.

signal used(step_id: String, ok: bool)
signal code_requested(point: Interactable)

@export var step_id := ""
@export var prompt := "Interactuar"
@export var needs_code := false
## Misiones (scripts/missions): si es válido, reemplaza el paso simple y recibe al estudiante.
var on_use: Callable
## Lo fija la escena según el paso actual (Game.next_step_id) y la misión.
var active := false
## Lo fija la misión: oculta el punto aunque sea del paso actual (p. ej. punto ya revisado).
var suppressed := false
var done := false
var _highlighted := false ## true mientras el estudiante mira esta pieza (C4)


func interact(_student: Student) -> void:
	if done or step_id == "":
		return
	# Una sala o pieza con llave que falta se niega antes de cualquier acción (GDD 6.2, 8.2 paso 4): el aviso va al HUD.
	if Game.is_next_step(step_id):
		var why := Game.step_refusal(step_id)
		if why != "":
			Game.refuse(why)
			return
	if on_use.is_valid():
		if Game.is_next_step(step_id):
			on_use.call(_student)
		return
	if needs_code and Game.is_next_step(step_id):
		code_requested.emit(self)
		return
	_complete()


## Devuelve true si el código es correcto y el paso se completó.
func submit_code(code: String) -> bool:
	if code.strip_edges() != Game.secret_code:
		used.emit(step_id, false)
		return false
	_complete()
	return true


## Resalta la pieza que el estudiante mira: duplica la emisión de sus marcas (C4). Quitarlo restaura el brillo.
func set_highlight(on: bool) -> void:
	if on == _highlighted:
		return
	_highlighted = on
	for child in get_children():
		var mesh := child as MeshInstance3D
		if mesh == null or not (mesh.material_override is StandardMaterial3D):
			continue
		var mat := mesh.material_override as StandardMaterial3D
		mat.emission_energy_multiplier *= (2.0 if on else 0.5)


func is_highlighted() -> bool:
	return _highlighted


## Muestra y hace interactivo el punto solo si es del paso actual y la misión no lo ocultó.
func apply_state() -> void:
	var on := active and not suppressed
	visible = on
	collision_layer = 1 if on else 0


func _complete() -> void:
	var ok: bool = Game.complete_step(step_id)
	if ok:
		done = true
	used.emit(step_id, ok)
