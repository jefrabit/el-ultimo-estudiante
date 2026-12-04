class_name StairRamps
extends RefCounted
## Rampas de colisión invisibles sobre cada tramo de escalera del bloque C (escaleras-rampa T1, S2).
## Los escalones de la malla visible son de unos 0.42 m de contrahuella: el estudiante (cápsula de 0.35 m de radio)
## no puede subirlos caminando. Cada rampa va del piso del pie de la escalera hasta el nosing superior, por encima
## de todos los escalones del tramo, y no tiene malla: la escalera visible no cambia.
##
## Coordenadas de mundo medidas sobre poli_bloco_c.tscn (raíz escalada ×1.5). Cada tramo: pie (en el piso inferior,
## donde la rampa empieza a subir), nosing (en el piso superior, +2 cm de margen) y ancho de la malla EscadaSolver.
## Pendiente entre 22 y 35 grados, por debajo del floor_max_angle del estudiante (45 grados).
## Las alturas de pie y nosing son las de los pisos reales (0.03, 2.94, 6.74, 12.57, 16.59, 21.90, 27.13, 31.66 m).

const THICKNESS := 0.1 ## grosor de la rampa bajo su superficie (m); queda dentro de la escalera
const NAME_PREFIX := "Rampa_"
## Grupo de las rampas. Solo sirven para caminar: main.gd las ignora al buscar el suelo real (`_snap_to_floor`) y las
## paredes (`_nearest_wall`); si no, una rampa a media altura se toma por un piso o una pared (3.25 m, relojes mal puestos).
const GROUP := "stair_ramps"

## [nombre del tramo, pie inferior, nosing superior, ancho]. Los pies y nosings son Vector3 de mundo.
const FLIGHTS := [
	["EscadaSolver", Vector3(0.920, 0.030, 6.332), Vector3(0.920, 2.960, 12.017), 10.65],
	["EscadaSolver2", Vector3(3.725, 2.940, 17.350), Vector3(13.102, 6.760, 17.350), 10.65],
	["EscadaSolver3", Vector3(15.320, 6.740, 5.870), Vector3(6.892, 12.590, 5.870), 10.65],
	["EscadaSolver4", Vector3(4.692, 12.570, 15.090), Vector3(12.396, 16.610, 15.090), 6.65],
	["EscadaSolver5", Vector3(15.000, 16.590, 6.970), Vector3(6.771, 21.920, 6.970), 7.73],
	["EscadaSolver6", Vector3(3.465, 21.900, 15.090), Vector3(12.312, 27.150, 15.090), 6.65],
	["EscadaSolver7", Vector3(14.529, 27.130, 8.430), Vector3(5.140, 31.680, 8.430), 6.65],
]


## Añade una StaticBody3D con colisión (capa 1, como los pisos) por cada tramo bajo `parent`.
## `parent` debe tener transformación identidad (coordenadas de mundo). Devuelve el número de rampas creadas.
static func build(parent: Node3D) -> int:
	var count := 0
	for flight in FLIGHTS:
		var body := StaticBody3D.new()
		body.name = NAME_PREFIX + String(flight[0])
		body.add_to_group(GROUP)
		var shape := CollisionShape3D.new()
		shape.shape = _ramp_shape(flight[1], flight[2], flight[3])
		body.add_child(shape)
		parent.add_child(body)
		count += 1
	return count


## Huella horizontal (xz) de un tramo: cuatro esquinas, pie y nosing más/menos medio ancho. Sin espesor.
static func footprint_xz(flight: Array) -> PackedVector2Array:
	var bottom: Vector3 = flight[1]
	var top: Vector3 = flight[2]
	var width: float = flight[3]
	var dir := Vector2(top.x - bottom.x, top.z - bottom.z).normalized()
	var side := Vector2(-dir.y, dir.x) * (width * 0.5)
	var b := Vector2(bottom.x, bottom.z)
	var t := Vector2(top.x, top.z)
	return PackedVector2Array([b - side, b + side, t + side, t - side])


## Distancia horizontal de p a la huella de un tramo (0 si p está dentro). Los pies y nosings están en sus bordes.
static func footprint_distance_xz(flight: Array, p: Vector3) -> float:
	var poly := footprint_xz(flight)
	var q := Vector2(p.x, p.z)
	var inside := true
	var turn := 0.0
	var best := INF
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var edge := b - a
		var cross := edge.x * (q.y - a.y) - edge.y * (q.x - a.x)
		if turn == 0.0 and absf(cross) > 0.0:
			turn = signf(cross)
		if turn != 0.0 and cross * turn < 0.0:
			inside = false
		best = minf(best, _segment_distance(q, a, b))
	return 0.0 if inside else best


## Distancia horizontal mínima de p a la huella de cualquier tramo de FLIGHTS (INF si no hay tramos).
static func nearest_footprint_distance_xz(p: Vector3) -> float:
	var best := INF
	for flight in FLIGHTS:
		best = minf(best, footprint_distance_xz(flight, p))
	return best


static func _segment_distance(q: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.000001), 0.0, 1.0)
	return q.distance_to(a + ab * t)


## Cuerpo convexo de 8 vértices: la superficie de la rampa de ancho `width` y su espesor por debajo.
static func _ramp_shape(bottom: Vector3, top: Vector3, width: float) -> ConvexPolygonShape3D:
	var run := top - bottom
	var dir := Vector3(run.x, 0.0, run.z).normalized()
	var side := Vector3(-dir.z, 0.0, dir.x) * (width * 0.5)
	var surface := [bottom - side, bottom + side, top + side, top - side]
	var normal := run.cross(side).normalized()
	if normal.y < 0.0:
		normal = -normal
	var points := PackedVector3Array()
	for p: Vector3 in surface:
		points.append(p)
	for p: Vector3 in surface:
		points.append(p - normal * THICKNESS)
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape
