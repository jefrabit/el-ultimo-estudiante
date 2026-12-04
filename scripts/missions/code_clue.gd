class_name CodeClue
extends RefCounted
## Dígito del código de 4 dígitos (mobiliario-y-misiones S4.7, GDD 8.2 paso 7): cada misión de ORDER deja uno en su pantalla,
## pizarra o caja. Es un Label3D del mundo que aparece al completar su paso; el HUD nunca muestra el código. El orden lo da la
## nota del data center (narrative_data.gd): de arriba abajo por piso (piso 3, piso 2, piso 1 y sótano).

const GROUP := "code_clues"
## Pasos que dejan un dígito, en el orden del código.
const ORDER := ["p3_laboratorio_herramienta", "p2_coordinacion_herramienta", "p1_aula_herramienta", "subsuelo_almacen_herramienta"]
const FONT_SIZE := 64
const PIXEL_M := 0.006
const OUTLINE := 8
const COLOR := Color(1.0, 0.85, 0.4)


## Posición del dígito del paso en el código (0 a 3); -1 si el paso no deja dígito.
static func digit_index(step_id: String) -> int:
	return ORDER.find(step_id)


## Dígito que le toca al paso en la partida actual ("" si el paso no deja dígito).
static func digit_for(step_id: String) -> String:
	var i := digit_index(step_id)
	if i < 0 or i >= Game.secret_code.length():
		return ""
	return Game.secret_code[i]


## Crea el Label3D del dígito de ese paso en la posición del mundo pos, dentro de parent. Empieza oculto si el paso no
## está completado (una partida ya completada lo muestra al crearlo).
static func place(parent: Node, step_id: String, pos: Vector3) -> Label3D:
	var label := Label3D.new()
	label.name = "PistaCodigo_" + step_id
	label.text = digit_for(step_id)
	label.font_size = FONT_SIZE
	label.pixel_size = PIXEL_M
	label.outline_size = OUTLINE
	label.modulate = COLOR
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.set_meta("paso", step_id)
	label.add_to_group(GROUP)
	parent.add_child(label)
	label.position = pos
	label.visible = Game.completed_steps.has(step_id)
	return label


## Muestra cada dígito cuyo paso está completado y oculta los demás. Lo llama main cada vez que cambia la ruta.
static func refresh(tree: SceneTree) -> void:
	for node in tree.get_nodes_in_group(GROUP):
		var label := node as Label3D
		if label != null:
			label.visible = Game.completed_steps.has(str(label.get_meta("paso", "")))
