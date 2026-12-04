class_name FinalKey
extends Interactable
## Llave de la puerta principal (GDD 6.11, 8.2 paso 7). Aparece después del código del paso 7, en uno de los sitios candidatos
## que elige la semilla de la partida (Game.final_key_index). Al tomarla, Game.give_key(FINAL_KEY); no es un paso de la ruta.

const STEP := "llave_final" ## identificador de la pieza; no está en Game.DEMO_ROUTE


func _init() -> void:
	step_id = STEP
	prompt = "[E] Tomar la llave de la puerta principal"


## Visible y tomable solo con el código resuelto y sin la llave en el inventario.
func refresh() -> void:
	var on := Game.completed_steps.has("p3_pizarra_codigo") and not Game.has_key(Game.FINAL_KEY) and not done
	visible = on
	collision_layer = 1 if on else 0


func interact(_student: Student) -> void:
	if done or not visible:
		return
	Game.give_key(Game.FINAL_KEY)
	done = true
	refresh()
	used.emit(STEP, true)
