class_name Sfx
extends RefCounted
## Sonidos del juego (C1, GDD 12): carga los archivos de assets_externos/sonido y crea los reproductores.
## Cada disparo suma un contador en la metadata "sfx_plays" del reproductor; así las pruebas headless
## comprueban que un disparador llama a play sin depender del driver de audio (que no es fiable headless).

const META_PLAYS := "sfx_plays"
const FOOTSTEP := "res://assets_externos/sonido/pasos_concreto.ogg"
## Sustituto: respiración genérica. No hay un "vuelvo en 5 minutos" CC0 (ver FUENTES_Y_LICENCIAS.md).
const WHISPER := "res://assets_externos/sonido/susurro_sustituto.ogg"
const SCREAM := "res://assets_externos/sonido/grito_fantasma.ogg"
const HEARTBEAT := "res://assets_externos/sonido/latido.ogg"
const PHONE_MUSIC := "res://assets_externos/sonido/musica_telefono.ogg"
const CHIME := "res://assets_externos/sonido/campanada.ogg"
const SUCCESS := "res://assets_externos/sonido/acierto.ogg"
const FAILURE := "res://assets_externos/sonido/error.ogg"


## Stream del archivo, o null si no existe. Con loop, un OGG se reproduce en bucle.
static func load_stream(path: String, loop: bool = false) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	if loop and stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	return stream


## Crea un reproductor con su sonido y lo añade a parent. is_3d: AudioStreamPlayer3D; si no, AudioStreamPlayer.
static func make_player(parent: Node, player_name: String, path: String, is_3d: bool, loop: bool = false) -> Node:
	var player: Node = AudioStreamPlayer3D.new() if is_3d else AudioStreamPlayer.new()
	player.name = player_name
	player.set("stream", load_stream(path, loop))
	parent.add_child(player)
	return player


## Reproduce desde el principio y cuenta el disparo. Sin reproductor no hace nada.
static func play(player: Node) -> void:
	if player == null:
		return
	player.set_meta(META_PLAYS, plays(player) + 1)
	player.call("stop")
	player.call("play")


## Detiene el sonido (por ejemplo, la música del teléfono al apagarla).
static func stop(player: Node) -> void:
	if player != null:
		player.call("stop")


## Número de veces que se disparó el reproductor.
static func plays(player: Node) -> int:
	if player == null:
		return 0
	return int(player.get_meta(META_PLAYS, 0))
