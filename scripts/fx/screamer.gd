class_name Screamer
extends CanvasLayer
## Screamer del fantasma (T1, S1/S3/S4): imagen a pantalla completa con un acercamiento rápido, sacudida, destellos y
## el grito a volumen alto; luego se desvanece. Nunca pausa el árbol ni bloquea la entrada (no toca el ratón ni el
## teclado). Con Game.reduce_flicker no hay destellos ni sacudida. Emite `finished` al terminar.
##
## La imagen es procedural (no hay modelo de imagen disponible; ver odd/tasks/jugabilidad-pisos-3-4.md): se renderiza el
## modelo del fantasma (Kenney Graveyard, CC0) muy cerca, con luz dura desde abajo, en un SubViewport con su propio
## mundo 3D, y se pasa por scripts/fx/screamer_post.gdshader (contraste, aberración, grano, tinte rojo, viñeta).

signal finished

const SHADER := preload("res://scripts/fx/screamer_post.gdshader")
const GHOST_MODEL := "res://assets_externos/modelos/kenney_graveyard/character-ghost.glb" ## Kenney Graveyard Kit, CC0
const FACE_SIZE := 1024 ## resolución de la imagen procedural (cuadrados px)
const GHOST_HEIGHT_M := 1.8
const ZOOM_IN_S := 0.15 ## tiempo del acercamiento inicial
const FADE_S := 0.2 ## fundido final, dentro de la duración
const FLICKER_CHANCE := 0.3 ## cada cuadro, probabilidad de un destello oscuro
const SHAKE_AMOUNT := 0.6
const SCREAM_VOLUME_DB := 6.0 ## grito a volumen alto (sobre el nivel del archivo)

var playing := false
var _duration := 0.8
var _t := 0.0
var _rect: TextureRect
var _material: ShaderMaterial
var _scream: Node
var _face: SubViewport


func _init() -> void:
	layer = 120 ## por encima del HUD
	process_mode = Node.PROCESS_MODE_ALWAYS ## sigue animándose aunque el árbol esté en pausa
	visible = false


func _ready() -> void:
	_build_face()
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_rect = TextureRect.new()
	_rect.name = "Imagen"
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.material = _material
	_rect.texture = _face.get_texture()
	add_child(_rect)
	_scream = Sfx.make_player(self, "Grito", Sfx.SCREAM, false)
	_scream.set("volume_db", SCREAM_VOLUME_DB)


## Muestra el screamer durante `duration` segundos (el fundido va dentro de esa duración).
func play(duration: float = 0.8) -> void:
	if _rect == null: # todavía no entró al árbol (p. ej. una prueba que mata al estudiante sin screamer en escena)
		return
	_duration = maxf(duration, 0.1)
	_t = 0.0
	playing = true
	visible = true
	_rect.modulate.a = 1.0
	Sfx.play(_scream)
	_set_uniforms(0.0)


func is_playing() -> bool:
	return playing


func _process(delta: float) -> void:
	if not playing:
		return
	_t += delta
	var reduce := Game.reduce_flicker
	var shake := 0.0 if reduce else SHAKE_AMOUNT * (1.0 - clampf(_t / _duration, 0.0, 1.0))
	var flash := 0.0
	if not reduce and randf() < FLICKER_CHANCE:
		flash = 0.45
	_set_uniforms(shake, flash)
	_rect.modulate.a = 1.0 - smoothstep(_duration - FADE_S, _duration, _t)
	if _t >= _duration:
		_end()


func _set_uniforms(shake: float, flash: float = 0.0) -> void:
	var zoom := lerpf(1.25, 1.0, clampf(_t / ZOOM_IN_S, 0.0, 1.0))
	_material.set_shader_parameter("zoom", zoom)
	_material.set_shader_parameter("shake", shake)
	_material.set_shader_parameter("flicker", flash)
	_material.set_shader_parameter("seed_t", fmod(_t * 13.0, 97.0))


func _end() -> void:
	playing = false
	visible = false
	_rect.modulate.a = 1.0
	finished.emit()


## Renderiza el fantasma muy cerca, en su propio mundo 3D (no ve la luz de la partida), con luz dura desde abajo.
func _build_face() -> void:
	_face = SubViewport.new()
	_face.name = "Cara"
	_face.size = Vector2i(FACE_SIZE, FACE_SIZE)
	_face.own_world_3d = true
	_face.transparent_bg = false
	_face.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_face)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.BLACK
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.02, 0.02, 0.03)
	_face.add_child(env)
	var model := (load(GHOST_MODEL) as PackedScene).instantiate() as Node3D
	_face.add_child(model)
	fit_ghost(model, GHOST_HEIGHT_M)
	var camera := Camera3D.new()
	camera.fov = 45.0
	_face.add_child(camera)
	camera.position = Vector3(0.0, 1.45, 0.9)
	camera.current = true
	camera.look_at(Vector3(0.0, 1.4, 0.0))
	var under := SpotLight3D.new() ## luz dura desde abajo: sombras que suben por la cara
	under.position = Vector3(0.0, 0.2, 0.7)
	under.light_color = Color(0.9, 0.95, 1.0)
	under.light_energy = 4.0
	under.spot_range = 4.0
	under.spot_angle = 40.0
	_face.add_child(under)
	under.look_at(Vector3(0.0, 1.45, 0.0))
	var rim := OmniLight3D.new() ## contraluz rojo detrás
	rim.position = Vector3(0.0, 1.6, -0.8)
	rim.light_color = Color(1.0, 0.1, 0.05)
	rim.light_energy = 1.5
	rim.omni_range = 3.0
	_face.add_child(rim)


## Escala un modelo ya en el árbol para que mida `height_m` y apoye los pies en y = 0, centrado en x y z.
## Sin mallas, no hace nada. Lo usan el screamer y el ScareDirector (silueta).
static func fit_ghost(model: Node3D, height_m: float) -> void:
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(model, meshes)
	var box := AABB()
	var first := true
	for mesh in meshes:
		var local: AABB = (model.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		box = local if first else box.merge(local)
		first = false
	if first or box.size.y <= 0.0:
		return
	var factor := height_m / box.size.y
	model.scale = Vector3.ONE * factor
	var center := box.get_center()
	model.position = Vector3(-center.x * factor, -box.position.y * factor, -center.z * factor)


static func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out.append(node)
	for child in node.get_children():
		_collect_meshes(child, out)
