extends Node
## Prueba de la interfaz (T3, S1-S5 de odd/tasks/escala-y-assets-reales.md). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_interfaz.tscn
## Comprueba: el menú principal, el menú de pausa y el HUD usan la fuente CC0 del proyecto (no la de Godot); la
## fuente trae los caracteres del español (á é í ó ú ñ ¿ ¡); el tema define los estilos hover, pressed y focus de
## los botones y el panel oscuro semitransparente.

const FONT_PATH := "res://assets_externos/fuentes/Kenney Future Narrow.ttf"
const THEME_PATH := "res://assets_externos/ui/tema.tres"
const SPANISH_CHARS := "áéíóúñ¿¡"

var _failures := 0


func _ready() -> void:
	# Fuente CC0 con los caracteres del español.
	var font_ok := ResourceLoader.exists(FONT_PATH)
	_check(font_ok, "la fuente CC0 existe en assets_externos/fuentes")
	var font: Font = load(FONT_PATH) if font_ok else null
	for c in SPANISH_CHARS:
		_check(font != null and font.has_char(c.unicode_at(0)), "la fuente tiene el carácter '%s'" % c)

	# Tema del proyecto: botón con estados hover, pressed y focus, y panel oscuro.
	var theme_ok := ResourceLoader.exists(THEME_PATH)
	_check(theme_ok, "el tema existe en assets_externos/ui/tema.tres")
	var theme: Theme = load(THEME_PATH) if theme_ok else null
	_check(theme != null and theme.has_stylebox("normal", "Button"), "el tema define el estilo normal del botón")
	_check(theme != null and theme.has_stylebox("hover", "Button"), "el tema define el estilo hover del botón")
	_check(theme != null and theme.has_stylebox("pressed", "Button"), "el tema define el estilo pressed del botón")
	_check(theme != null and theme.has_stylebox("focus", "Button"), "el tema define el estilo focus del botón")
	if theme != null and theme.has_stylebox("hover", "Button") and theme.has_stylebox("normal", "Button"):
		_check(theme.get_stylebox("hover", "Button") != theme.get_stylebox("normal", "Button"), "el hover del botón es distinto del normal")
	_check(theme != null and theme.has_stylebox("panel", "PanelContainer"), "el tema define el panel de los menús")
	if theme != null and theme.has_stylebox("panel", "PanelContainer"):
		var panel := theme.get_stylebox("panel", "PanelContainer") as StyleBoxFlat
		_check(panel != null and panel.bg_color.a < 1.0 and panel.bg_color.a > 0.0, "el panel es oscuro y semitransparente")
	_check(ProjectSettings.get_setting("gui/theme/custom", "") == THEME_PATH, "el tema es el del proyecto (gui/theme/custom)")

	# Menú principal: sus textos y botones resuelven la fuente CC0.
	var menu := Menu.new()
	add_child(menu)
	menu.show_main_menu()
	await get_tree().process_frame
	_check_font(menu, "menú principal")
	_check_button_states(menu, "menú principal", theme)

	# Menú de pausa.
	var pause := PauseMenu.new()
	add_child(pause)
	pause.show_pause_menu()
	await get_tree().process_frame
	_check_font(pause, "menú de pausa")

	# HUD: etiquetas y paneles con la fuente CC0.
	var hud := preload("res://scripts/hud/hud.gd").new()
	add_child(hud)
	await get_tree().process_frame
	_check_font(hud, "HUD")

	_finish()


## Comprueba que cada etiqueta y botón de `root` usa la fuente CC0 y no la de Godot.
func _check_font(root: Node, nombre: String) -> void:
	var labels := root.find_children("*", "Label", true, false)
	var default_count := 0
	for l in labels:
		var f: Font = (l as Label).get_theme_font("font")
		if f == ThemeDB.fallback_font or f == null or f.resource_path != FONT_PATH:
			default_count += 1
	_check(labels.size() > 0 and default_count == 0, "el %s usa la fuente CC0 en sus %d etiquetas (%d con la de Godot)" % [nombre, labels.size(), default_count])
	var buttons := root.find_children("*", "Button", true, false)
	var default_buttons := 0
	for b in buttons:
		var f: Font = (b as Button).get_theme_font("font")
		if f == ThemeDB.fallback_font or f == null or f.resource_path != FONT_PATH:
			default_buttons += 1
	_check(buttons.size() == 0 or default_buttons == 0, "el %s usa la fuente CC0 en sus %d botones (%d con la de Godot)" % [nombre, buttons.size(), default_buttons])


## Comprueba que los botones de `root` resuelven los estilos hover y pressed de ESTE tema (no los de Godot).
func _check_button_states(root: Node, nombre: String, theme: Theme) -> void:
	var buttons := root.find_children("*", "Button", true, false)
	var custom := 0
	for b in buttons:
		var btn := b as Button
		if theme != null and btn.get_theme_stylebox("hover") == theme.get_stylebox("hover", "Button") and btn.get_theme_stylebox("pressed") == theme.get_stylebox("pressed", "Button"):
			custom += 1
	_check(buttons.size() > 0 and custom == buttons.size(), "los botones del %s usan los estilos hover y pressed del tema (%d de %d)" % [nombre, custom, buttons.size()])


func _check(ok: bool, text: String) -> void:
	print("%s - %s" % ["ok  " if ok else "FAIL", text])
	if not ok:
		_failures += 1


func _finish() -> void:
	if _failures == 0:
		print("RESULTADO: OK")
		get_tree().quit(0)
	else:
		print("RESULTADO: FALLO (%d)" % _failures)
		get_tree().quit(1)
