class_name HideSpot
extends Area3D
## Escondite (GDD 6.6, S3): el volumen donde el estudiante se esconde, con la pieza que lo cubre detrás: una pizarra móvil,
## una mesa de laboratorio o de trabajo, o un cubículo de docentes (`apoyo` = "pizarra", "mesa" o "cubiculo").
## La cobertura es el mueble del mapa de furniture.gd: tiene colisión propia (capa 2) y el estudiante no la atraviesa. El
## volumen del escondite no tiene colisión (capa 0): no bloquea caminos ni la malla de navegación.
## Antes había un armario CC0 de 1.9 m como marcador (F8); se quitó porque quedaba suelto en medio de la sala, sin pared
## ni mueble detrás, y no era lo que pide el GDD. El teléfono solo se esconde dentro de un escondite; el fantasma aprende los
## de cada zona (GDD 9.3).

const SIZE := Vector3(1.3, 1.2, 1.0) ## ancho, alto y fondo del volumen, en metros

var zone_id := "" ## tipo de escondite: "estudio", "lab", "aula" o "deposito"
var apoyo := "" ## pieza que cubre el escondite: "pizarra", "mesa" o "cubiculo" (GDD 6.6)


## Construye el volumen. Llamar antes de añadir el nodo a la escena.
func setup(p_zone: String, p_apoyo: String = "") -> void:
	zone_id = p_zone
	apoyo = p_apoyo
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	monitorable = false
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = SIZE
	shape.shape = box
	shape.position = Vector3(0, SIZE.y * 0.5, 0)
	add_child(shape)
	add_to_group("hide_spots")


## true si el punto del mundo está dentro del volumen (el origen del estudiante cuenta; su piso es el origen del escondite).
func contains(world_point: Vector3) -> bool:
	var local := to_local(world_point)
	return absf(local.x) <= SIZE.x * 0.5 and absf(local.z) <= SIZE.z * 0.5 and local.y >= 0.0 and local.y <= SIZE.y
