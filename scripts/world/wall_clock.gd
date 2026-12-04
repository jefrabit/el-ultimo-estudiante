class_name WallClock
extends Node3D
## Reloj análogo de pared (GDD 6.9): esfera con aguja horaria y minutera. Sigue la hora del juego
## (Game.game_minutes + Game.lost_minutes) y suena una campanada al cambiar de tramo horario:
## 11:00 p. m., 1:00 a. m. y 2:00 a. m., los mismos cortes que Game.ghost_tier() (S8, GDD 5).
## Cada tramo suena una sola vez en cada reloj, aunque lo anuncien a la vez las agujas y Game (ring() no repite).
## La cara mira en +Z; main.gd lo orienta hacia la sala con look_at.

signal chimed(tier: int)

const RADIUS := 0.22
const HOUR_LEN := 0.15
const MINUTE_LEN := 0.25
const START_TOTAL_MIN := 22.0 * 60.0 ## 10:00 p. m. en minutos del reloj de 24 h
const GameRules := preload("res://scripts/game/game.gd") ## tramos del fantasma: la misma regla que Game.ghost_tier() (S8)

var follow_game := true ## true: la hora sale de Game en cada cuadro; false: la fija set_minutes()
var hour_hand: Node3D
var minute_hand: Node3D
var chime: AudioStreamPlayer3D ## campanada; sin stream no suena, pero el disparo se cuenta igual
var chimes_played := 0
var _tier := -1 ## tramo actual; -1 hasta la primera lectura (no suena al empezar)
var _rung_tier := -1 ## último tramo que sonó en este reloj; ring() no lo repite


func _ready() -> void:
	add_to_group("wall_clocks")
	_build()
	set_minutes(Game.game_minutes + Game.lost_minutes)


func _process(_delta: float) -> void:
	if follow_game:
		set_minutes(Game.game_minutes + Game.lost_minutes)


## Pone las agujas en la hora que corresponde a total_minutes (minutos desde las 10:00 p. m.) y
## suena la campanada una sola vez por cada tramo que se cruza hacia adelante.
func set_minutes(total_minutes: float) -> void:
	if hour_hand == null:
		return
	hour_hand.rotation.z = -deg_to_rad(hour_angle_deg(total_minutes))
	minute_hand.rotation.z = -deg_to_rad(minute_angle_deg(total_minutes))
	var tier := tier_index(total_minutes)
	if _tier < 0 or tier < _tier:
		_tier = tier
		return
	if tier > _tier:
		_tier = tier
		ring(tier)


## Ángulo de la aguja horaria en grados, sentido horario desde las 12 (0 = 12, 90 = 3).
static func hour_angle_deg(total_minutes: float) -> float:
	var clock_hours := fposmod((START_TOTAL_MIN + total_minutes) / 60.0, 12.0)
	return clock_hours * 30.0


## Ángulo de la minutera en grados, sentido horario desde el 12.
static func minute_angle_deg(total_minutes: float) -> float:
	return fposmod(START_TOTAL_MIN + total_minutes, 60.0) * 6.0


## Número de tramo (0 antes de las 11 p. m., hasta 3 desde las 2 a. m.). Lo da la regla de Game (S8).
static func tier_index(total_minutes: float) -> int:
	return GameRules.tier_for_minutes(total_minutes)


## Campanada (GDD 6.9): la llama main.gd en cada cambio de tramo del fantasma y set_minutes al cruzar un tramo.
## Un mismo tramo suena una sola vez: si ya sonó, no hace nada.
func ring(tier: int) -> void:
	if tier == _rung_tier:
		return
	_rung_tier = tier
	chimes_played += 1
	Sfx.play(chime)
	chimed.emit(tier)


func _build() -> void:
	var face := MeshInstance3D.new()
	face.name = "Esfera"
	var disk := CylinderMesh.new()
	disk.top_radius = RADIUS
	disk.bottom_radius = RADIUS
	disk.height = 0.04
	face.mesh = disk
	face.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	var face_mat := StandardMaterial3D.new()
	face_mat.albedo_color = Color(0.92, 0.9, 0.84)
	face.material_override = face_mat
	add_child(face)
	hour_hand = _hand(HOUR_LEN, 0.03)
	minute_hand = _hand(MINUTE_LEN, 0.02)
	chime = Sfx.make_player(self, "Campanada", Sfx.CHIME, true) as AudioStreamPlayer3D


## Aguja: pivote en el centro de la cara; la barra sale hacia arriba (las 12) y el pivote gira en Z.
func _hand(length: float, width: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(0.0, 0.0, 0.03)
	var bar := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(width, length, 0.01)
	bar.mesh = box
	bar.position = Vector3(0.0, length * 0.5, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.1, 0.1)
	bar.material_override = mat
	pivot.add_child(bar)
	add_child(pivot)
	return pivot
