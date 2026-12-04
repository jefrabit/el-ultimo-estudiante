class_name OptionsStore
extends RefCounted
## Opciones del jugador (D3, GDD 11): sensibilidad del ratón, volumen general, reducir parpadeos y subtítulos.
## Se guardan con ConfigFile en user://opciones.cfg y se leen al arrancar (Game._ready).

const PATH := "user://opciones.cfg"
const SECTION := "opciones"
const SENSITIVITY_MIN := 0.001
const SENSITIVITY_MAX := 0.005


## Límites de la sensibilidad: un valor fuera de 0.001-0.005 se lleva al límite más cercano.
static func clamp_sensitivity(value: float) -> float:
	return clampf(value, SENSITIVITY_MIN, SENSITIVITY_MAX)


## Escribe las opciones actuales de Game en el archivo. Devuelve el código de error de ConfigFile (OK = 0).
static func save_file(path: String = PATH) -> int:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "sensibilidad_raton", Game.mouse_sensitivity)
	cfg.set_value(SECTION, "volumen_general", Game.master_volume)
	cfg.set_value(SECTION, "reducir_parpadeos", Game.reduce_flicker)
	cfg.set_value(SECTION, "subtitulos", Game.subtitles)
	return cfg.save(path)


## Lee el archivo (si existe) y aplica sus valores a Game y al volumen general. Sin archivo, deja los valores por defecto.
static func load_file(path: String = PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		apply()
		return false
	Game.mouse_sensitivity = clamp_sensitivity(float(cfg.get_value(SECTION, "sensibilidad_raton", Game.mouse_sensitivity)))
	Game.master_volume = clampf(float(cfg.get_value(SECTION, "volumen_general", Game.master_volume)), 0.0, 1.0)
	Game.reduce_flicker = bool(cfg.get_value(SECTION, "reducir_parpadeos", Game.reduce_flicker))
	Game.subtitles = bool(cfg.get_value(SECTION, "subtitulos", Game.subtitles))
	apply()
	return true


## Lleva el volumen general al bus Master (0 = silencio).
static func apply() -> void:
	var linear := clampf(Game.master_volume, 0.0, 1.0)
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(linear) if linear > 0.0 else -80.0)
