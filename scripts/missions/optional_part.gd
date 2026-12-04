extends Interactable
## Pieza de una misión opcional (GDD 6.8). Sus interacciones dependen de Game.is_optional_open y no del orden de la ruta,
## así que una opcional puede hacerse en cualquier momento. Mission.make_point la crea cuando la misión es opcional.
## Sin class_name: se carga con preload.

## Capa de colisión de una pieza opcional activa: la capa 3 (valor 4), que no usa nadie más. El estudiante y el fantasma
## tienen máscara 1 (solo chocan con la capa 1), así que no las bloquean; el mobiliario va en la capa 2 (furniture.gd,
## FURNITURE_LAYER), que sí es obstáculo de la ruta. La mirada (rayo sin máscara) la ve igual. Así una opcional no
## bloquea escaleras ni pasos de la ruta (decisión del padre sobre T6). Antes usaba la capa 2 y el mobiliario la trataba
## como obstáculo: ese era el fallo de la ruta A3 en test_furniture.
const NON_BLOCKING_LAYER := 4


func interact(student: Student) -> void:
	if done or step_id == "" or not Game.is_optional_open(step_id):
		return
	if on_use.is_valid():
		on_use.call(student)


## Igual que Interactable.apply_state, pero sin la capa 1: visible y mirable cuando está activa, no bloqueante.
func apply_state() -> void:
	var on := active and not suppressed
	visible = on
	collision_layer = NON_BLOCKING_LAYER if on else 0
