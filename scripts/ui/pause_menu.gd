class_name PauseMenu
extends Menu
## Menú de pausa (D1, GDD 11). Esc lo abre y lo cierra: pausa el árbol (get_tree().paused), muestra el ratón y
## ofrece Continuar, Reiniciar, Opciones (D3) y Menú principal. Procesa siempre, también en pausa.
## Esc con un panel de misión o de pizarra abierto cierra ese panel en vez de abrir la pausa.

signal restart_requested

var panel_closer := Callable() ## devuelve true si cerró un panel abierto (HUD)
var can_open := Callable() ## devuelve false si ahora no se puede pausar (partida terminada)
## Modo de ratón pedido en la última pausa o reanudación. Headless no cambia el cursor real: la prueba mira este valor.
var requested_mouse := Input.MOUSE_MODE_VISIBLE


func _ready() -> void:
	super._ready()
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if visible:
		resume()
	elif panel_closer.is_valid() and panel_closer.call():
		pass
	elif can_open.is_valid() and not can_open.call():
		return
	else:
		open()
	get_viewport().set_input_as_handled()


## Pausa la partida y muestra el menú de pausa con el ratón libre.
func open() -> void:
	get_tree().paused = true
	show_pause_menu()
	visible = true
	_set_mouse(Input.MOUSE_MODE_VISIBLE)


## Quita la pausa: el menú se oculta y el ratón vuelve a capturarse para mirar.
func resume() -> void:
	get_tree().paused = false
	visible = false
	_set_mouse(Input.MOUSE_MODE_CAPTURED)


func _set_mouse(mode: Input.MouseMode) -> void:
	requested_mouse = mode
	Input.mouse_mode = mode


func show_pause_menu() -> void:
	_clear()
	_add_title("Pausa")
	_add_button("Continuar", func(): resume())
	_add_button("Reiniciar", func(): restart_requested.emit())
	_add_button("Opciones", func(): show_options(Callable(self, "show_pause_menu")))
	_add_button("Menú principal", func(): menu_requested.emit())
