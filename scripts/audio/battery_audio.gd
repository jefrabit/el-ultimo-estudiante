extends RefCounted
## Sonido del teléfono con batería baja (GDD 6.13): distorsión y filtro en el bus Master. Los efectos se crean por código
## (el proyecto no tiene diseño de buses) y se encienden solo con batería baja. Intensidad 0 apaga los dos efectos.

const BUS := "Master"
const MAX_DRIVE := 0.6 ## distorsión con intensidad 1 (la de AudioEffectDistortion va de 0 a 1)
const CLEAN_CUTOFF_HZ := 20500.0 ## filtro sin efecto (por encima del oído)
const MUFFLED_CUTOFF_HZ := 1800.0 ## filtro con intensidad 1: el sonido se oye apagado


## Crea los efectos en el bus si faltan (una sola vez aunque haya varias vistas) y los deja apagados.
static func ensure_effects() -> void:
	var bus := AudioServer.get_bus_index(BUS)
	if bus < 0:
		return
	if _find(bus, AudioEffectDistortion) < 0:
		var distortion := AudioEffectDistortion.new()
		distortion.mode = AudioEffectDistortion.MODE_CLIP
		AudioServer.add_bus_effect(bus, distortion)
	if _find(bus, AudioEffectLowPassFilter) < 0:
		var filter := AudioEffectLowPassFilter.new()
		filter.cutoff_hz = CLEAN_CUTOFF_HZ
		AudioServer.add_bus_effect(bus, filter)
	apply(0.0)


## Aplica la intensidad (0 a 1) de batería baja: más distorsión y un filtro que corta más agudos. 0 apaga los efectos.
static func apply(level: float) -> void:
	var bus := AudioServer.get_bus_index(BUS)
	if bus < 0:
		return
	var t := clampf(level, 0.0, 1.0)
	var di := _find(bus, AudioEffectDistortion)
	if di >= 0:
		(AudioServer.get_bus_effect(bus, di) as AudioEffectDistortion).drive = MAX_DRIVE * t
		AudioServer.set_bus_effect_enabled(bus, di, t > 0.0)
	var fi := _find(bus, AudioEffectLowPassFilter)
	if fi >= 0:
		(AudioServer.get_bus_effect(bus, fi) as AudioEffectLowPassFilter).cutoff_hz = lerpf(CLEAN_CUTOFF_HZ, MUFFLED_CUTOFF_HZ, t)
		AudioServer.set_bus_effect_enabled(bus, fi, t > 0.0)


## Estado actual de los efectos: on (distorsión activa), drive y cutoff. Sin efectos: on false y valores -1.
static func state() -> Dictionary:
	var out := {"on": false, "drive": -1.0, "cutoff": -1.0}
	var bus := AudioServer.get_bus_index(BUS)
	if bus < 0:
		return out
	var di := _find(bus, AudioEffectDistortion)
	if di >= 0:
		var distortion := AudioServer.get_bus_effect(bus, di) as AudioEffectDistortion
		out["on"] = AudioServer.is_bus_effect_enabled(bus, di)
		out["drive"] = distortion.drive
	var fi := _find(bus, AudioEffectLowPassFilter)
	if fi >= 0:
		out["cutoff"] = (AudioServer.get_bus_effect(bus, fi) as AudioEffectLowPassFilter).cutoff_hz
	return out


static func _find(bus: int, effect_class: Variant) -> int:
	for i in AudioServer.get_bus_effect_count(bus):
		if is_instance_of(AudioServer.get_bus_effect(bus, i), effect_class):
			return i
	return -1
