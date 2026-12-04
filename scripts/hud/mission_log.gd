extends RefCounted
## Registro de misiones del teléfono (GDD 11, 6.12): la ruta con las salas del GDD, las herramientas por nombre, las llaves
## y la pista de la llave final según el preset. Solo texto: hud.gd lo muestra con el teléfono subido (Tab).

const TITLE := "REGISTRO DE MISIONES"
const OPTIONAL_MISSIONS := preload("res://scripts/missions/optional_missions.gd") ## catálogo de las opcionales (GDD 6.8)
const NARRATIVA := preload("res://scripts/narrative/narrative_data.gd") ## páginas de diario de las recompensas
## Sala de cada paso de la ruta con los nombres del GDD (8.1, 8.2).
const ROUTE_ROOMS := {
	"p3_sala_estudio_llave": "Sala de investigación (piso 3): tarjeta y nota",
	"p3_laboratorio_herramienta": "Laboratorio (piso 3): herramienta",
	"p4_secretaria_herramienta": "Secretaría de Dirección de Estudios (piso 4): herramienta",
	"p2_coordinacion_herramienta": "Data center (piso 2): herramienta",
	"p1_aula_herramienta": "Aula 01 (piso 1): herramienta",
	"subsuelo_almacen_herramienta": "Almacén y mesa de ajedrez (sótano): herramienta",
	"p3_pizarra_codigo": "Sala de investigación (piso 3): código en la pizarra",
	"p1_hall_salida": "Hall (piso 1): salida",
}


## Texto del registro con el estado actual de Game.
static func text() -> String:
	var lines := PackedStringArray([TITLE, "Ruta:"])
	for step in Game.DEMO_ROUTE:
		var mark := "[x]" if Game.completed_steps.has(step) else "[ ]"
		lines.append("%s %s" % [mark, String(ROUTE_ROOMS.get(step, step))])
	var tools_listed := "ninguna" if Game.tools.is_empty() else ", ".join(PackedStringArray(Game.tools))
	lines.append("Herramientas: %s (%d/%d)" % [tools_listed, Game.tools_collected, Game.TOOLS_REQUIRED])
	var keys_listed: Array[String] = []
	for key_id in Game.keys:
		keys_listed.append(String(Game.KEY_NAMES.get(key_id, key_id)))
	lines.append("Llaves: " + ("ninguna" if keys_listed.is_empty() else ", ".join(PackedStringArray(keys_listed))))
	# GDD 6.8: las opcionales se marcan aparte, pendientes o hechas; ninguna es necesaria para salir.
	lines.append("Opcionales (no son necesarias para salir):")
	for def: Dictionary in OPTIONAL_MISSIONS.DEFS:
		lines.append(_optional_line(def))
	# GDD 6.12: la pista de la llave final va en el teléfono solo en Novato y mientras falte la llave. En Normal sale
	# en la pantalla del data center (piso 2); en Pesadilla no hay pista en pantalla (solo la nota de la sala de investigación).
	if Game.difficulty == Game.Difficulty.NOVATO and not Game.has_key(Game.FINAL_KEY):
		var hint := Game.final_key_hint_for(Game.Difficulty.NOVATO)
		if hint != "":
			lines.append(hint)
	return "\n".join(lines)


## Línea de una opcional: pendiente (con su piso y su pista) o hecha (con su recompensa).
static func _optional_line(def: Dictionary) -> String:
	var title := String(def["title"])
	if Game.optional_done.has(String(def["id"])):
		return "[x] Opcional · %s: %s" % [title, _reward_line(OPTIONAL_MISSIONS.reward_for(def, Game.difficulty))]
	return "[ ] Opcional · %s (piso %d): %s" % [title, int(def["floor"]), String(def["clue"])]


## Texto de la recompensa de una opcional hecha (GDD 6.8): batería, página de diario o dato de la llave final.
static func _reward_line(reward: Dictionary) -> String:
	match String(reward["kind"]):
		"battery":
			return "recompensa: batería +%d %%" % int(reward["amount"])
		"diary":
			return "diario: " + String(NARRATIVA.DIARY_PAGES.get(String(reward["page"]), ""))
	var spot: Dictionary = Game.FINAL_KEY_SPOTS[Game.final_key_index()]
	return "dato: la llave final está en %s." % String(spot["floor"])
