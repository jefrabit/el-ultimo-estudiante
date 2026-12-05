class_name Phone
extends Node
## Teléfono del estudiante: la batería es también su vida (GDD 6.13, opción A).
## Los valores son propuestas del GDD para ajustar en el prototipo.

signal battery_changed(value: float)
signal died_out ## la batería llegó a 0: el teléfono se apaga

const MAX := 100.0
const DRAIN_DARK_PER_MIN := 1.0
const DRAIN_FLASHLIGHT_PER_MIN := 1.0
const DRAIN_HIDE_PER_MIN := 2.0
const DRAIN_MUSIC_PER_MIN := 10.0 ## 5 % cada 30 s de uso
const MUSIC_COOLDOWN_S := 60.0
const SCARE_HIT := 15.0
const SCARE_MIN_GAP_S := 2.0
const CHARGE_PER_MIN := 20.0
const DISTORT_FROM := 50.0 ## por encima, el estudiante está estable: sin temblor ni distorsión (GDD 6.13)
const DISTORT_STRONG_BELOW := 10.0 ## por debajo, el efecto es fuerte (GDD 6.13)

var value: float = MAX
var music_on := false
var flashlight_on := false
var hiding := false
var in_hide_spot := false ## el estudiante está dentro de un HideSpot (lo fija student.gd)
var in_dark := false
var charging := false

var _music_cooldown := 0.0
var _scare_gap := 0.0


func _process(delta: float) -> void:
	_scare_gap = maxf(0.0, _scare_gap - delta)
	_music_cooldown = maxf(0.0, _music_cooldown - delta)
	if hiding and not in_hide_spot:
		hiding = false
	if value <= 0.0:
		music_on = false
		flashlight_on = false
		hiding = false
		return
	var per_min := 0.0
	if charging:
		per_min -= CHARGE_PER_MIN
	else:
		if in_dark:
			per_min += DRAIN_DARK_PER_MIN
		if flashlight_on:
			per_min += DRAIN_FLASHLIGHT_PER_MIN
		if hiding:
			per_min += DRAIN_HIDE_PER_MIN
		if music_on:
			per_min += DRAIN_MUSIC_PER_MIN
	var mult: float = Game.preset()["battery_drain"] if per_min > 0.0 else 1.0
	# Ritmo del reloj de juego: 1 min de juego = Game.REAL_SECONDS_PER_GAME_MINUTE s reales (8 s, GDD §18).
	var game_minutes := delta / Game.REAL_SECONDS_PER_GAME_MINUTE
	set_value(value - per_min * mult * game_minutes)


func set_value(v: float) -> void:
	var was_alive := value > 0.0
	value = clampf(v, 0.0, MAX)
	battery_changed.emit(value)
	if was_alive and value <= 0.0:
		music_on = false
		flashlight_on = false
		hiding = false
		died_out.emit()


## Intensidad del efecto de batería baja (GDD 6.13), de 0 a 1: 0 sobre 50 %; entre 50 % y 10 % sube de 0.2 a 0.5 al bajar;
## bajo 10 % sube de 0.6 a 1.0 en 0 %. La usan el temblor de la pantalla (phone_view.gd) y la distorsión del sonido.
static func distortion_level(value: float) -> float:
	if value > DISTORT_FROM:
		return 0.0
	if value >= DISTORT_STRONG_BELOW:
		return 0.2 + 0.3 * (DISTORT_FROM - value) / (DISTORT_FROM - DISTORT_STRONG_BELOW)
	return 0.6 + 0.4 * clampf((DISTORT_STRONG_BELOW - value) / DISTORT_STRONG_BELOW, 0.0, 1.0)


func is_alive() -> bool:
	return value > 0.0


func toggle_music() -> bool:
	if not is_alive() or _music_cooldown > 0.0:
		return false
	music_on = not music_on
	if not music_on:
		_music_cooldown = MUSIC_COOLDOWN_S
	return true


## Segundos que faltan para poder volver a encender la música (0 = listo).
func music_cooldown() -> float:
	return _music_cooldown


func toggle_flashlight() -> bool:
	if not is_alive():
		return false
	flashlight_on = not flashlight_on
	return true


## Esconde el teléfono solo dentro de un escondite y con batería (GDD 6.6, costo confirmado).
func set_hiding(active: bool) -> bool:
	if active and (not is_alive() or not in_hide_spot):
		return false
	hiding = active
	return true


## Se llama cuando el fantasma toca al estudiante. Devuelve true si el golpe quita batería.
func take_scare() -> bool:
	if _scare_gap > 0.0 or not is_alive():
		return false
	_scare_gap = SCARE_MIN_GAP_S
	set_value(value - SCARE_HIT)
	return true


func recharge_full() -> void:
	set_value(MAX)
