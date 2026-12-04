class_name BreakerPanel
extends RefCounted
## Panel de breakers del data center (S9; GDD 6.8 ruta de tiempo, 8.2 paso 4; mobiliario-y-misiones T2 y S4.6).
## Un solo panel pegado a la pared reemplaza los interruptores sueltos. El esquema pegado en su cara dice qué circuitos
## encender (los de número primo); el jugador lo deduce y escribe el estado de cada breaker (1 arriba, 0 abajo).
## La ventana de 45 s se abre al abrir la entrada. Lógica pura y dibujo del panel (sin escena propia).

const WINDOW_S := 45.0
const COUNT := 4
const SIZE := Vector3(0.7, 0.9, 0.08) ## ancho, alto y grosor del cuerpo (m); la cara mira a +Z local (a la sala)
const SCHEMA := "ESQUEMA DE CARGA\nEncender los circuitos de número primo.\nDejar abajo los demás.\n1 = arriba   0 = abajo"
const ENTRY_TITLE := "Panel de breakers del data center (piso 2)"
const LEVER_UP_Y := -0.12 ## altura local de una palanca arriba (1)
const LEVER_DOWN_Y := -0.28 ## altura local de una palanca abajo (0)
const LEVER_SPACING_M := 0.14
const SCHEMA_Y := 0.2

var _time_left := 0.0
var _running := false


## Primo (2, 3, 5...). El 1 y el 0 no lo son.
static func is_prime(n: int) -> bool:
	if n < 2:
		return false
	var d := 2
	while d * d <= n:
		if n % d == 0:
			return false
		d += 1
	return true


## Patrón que deduce el esquema: '1' en los circuitos de número primo (el primero es el 1), '0' en el resto.
static func target_pattern(count: int = COUNT) -> String:
	var out := ""
	for i in range(1, count + 1):
		out += "1" if is_prime(i) else "0"
	return out


## La entrada es correcta solo si coincide entera con el patrón (se ignoran espacios de los extremos).
static func pattern_ok(text: String, target: String) -> bool:
	return text.strip_edges() == target


## Abre la ventana de la ruta de tiempo.
func open_window() -> void:
	_time_left = WINDOW_S
	_running = true


## Cierra la ventana sin resolverla.
func close() -> void:
	_running = false
	_time_left = 0.0


func is_running() -> bool:
	return _running


func time_left() -> float:
	return maxf(_time_left, 0.0)


## Avanza el reloj real. Devuelve true si la ventana venció (el panel se cierra).
func tick(delta: float) -> bool:
	if not _running:
		return false
	_time_left -= delta
	if _time_left <= 0.0:
		_running = false
		return true
	return false


## Dibuja el panel dentro de una pieza (StaticBody3D). center es el centro del panel en coordenadas locales de la pieza:
## la pieza puede estar en el piso, frente a la pared (S9, test_smoke: las piezas de misión van en el piso), y el cuerpo
## queda en el muro. Cuerpo con colisión, esquema en la cara y una palanca por breaker, empezando abajo.
static func build_visual(body: Node3D, count: int = COUNT, center: Vector3 = Vector3.ZERO) -> void:
	body.set_meta("centro", center)
	var shape := CollisionShape3D.new()
	shape.name = "Colision"
	var box := BoxShape3D.new()
	box.size = SIZE
	shape.shape = box
	shape.position = center
	body.add_child(shape)

	var mesh := MeshInstance3D.new()
	mesh.name = "Cuerpo"
	var body_mesh := BoxMesh.new()
	body_mesh.size = SIZE
	mesh.mesh = body_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.18, 0.2)
	mat.roughness = 0.7
	mesh.material_override = mat
	mesh.position = center
	body.add_child(mesh)

	var label := Label3D.new()
	label.name = "Esquema"
	label.text = SCHEMA
	label.font_size = 22
	label.pixel_size = 0.004
	label.outline_size = 4
	label.position = center + Vector3(0.0, SCHEMA_Y, SIZE.z * 0.5 + 0.01)
	body.add_child(label)

	for i in count:
		var lever := MeshInstance3D.new()
		lever.name = "Breaker_%d" % (i + 1)
		var lever_mesh := BoxMesh.new()
		lever_mesh.size = Vector3(0.06, 0.12, 0.03)
		lever.mesh = lever_mesh
		lever.position = center + Vector3(_lever_x(i, count), LEVER_DOWN_Y, SIZE.z * 0.5 + 0.015)
		body.add_child(lever)


## Mueve las palancas al estado de una entrada: "1" arriba, cualquier otro carácter abajo.
static func show_pattern(body: Node, pattern: String) -> void:
	var center: Vector3 = body.get_meta("centro", Vector3.ZERO)
	for i in pattern.length():
		var lever := body.get_node_or_null("Breaker_%d" % (i + 1)) as Node3D
		if lever == null:
			continue
		lever.position.y = center.y + (LEVER_UP_Y if pattern.substr(i, 1) == "1" else LEVER_DOWN_Y)


static func _lever_x(index: int, count: int) -> float:
	return (float(index) - float(count - 1) * 0.5) * LEVER_SPACING_M
