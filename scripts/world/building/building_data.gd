extends RefCounted
## Carga de la distribución del edificio desde las copias en res://data/edificio/ (fuente de verdad: docs/edificio/datos/).
## Replica la fusión de docs/edificio/visor/generar.py: cada puerta propuesta (Supuesto A-31) se añade a los dos recintos
## que comunica, como dos objetos distintos (uno por lado), con `supuesto: true`.

const RECINTOS_PATH := "res://data/edificio/recintos.json"
const PROPUESTA_PATH := "res://data/edificio/puertas_propuesta.json"
## Sin ancho en el dato, la puerta mide 1.00 m (docs/edificio/08 C-24; el visor no lo tenía definido).
const ANCHO_DEFECTO_M := 1.0
## Mínimo de cada vano en el juego (decisión del padre, edificio-real T2; 1.00 m desde T2 cierre: C-24 pone en duda < 1 m): un vano más estrecho se ensancha alrededor de su
## centro, a lo largo de su muro. El dato de docs/ y de res://data/edificio no cambia; el ancho original queda en ancho_dato_m.
const ANCHO_MINIMO_JUEGO_M := 1.0


## Devuelve {"ok": bool, "error": String, "recintos": Array, "niveles": Dictionary}.
## Cada recinto: {codigo, nivel, tipo, nombre_lamina, vertices: Array[Vector2], puertas: Array}.
## Cada puerta: {id, hacia, ancho_m, supuesto, centro_m: Vector2, centro_m_dato: Vector2 (igual que centro_m al cargar)}.
static func cargar() -> Dictionary:
	var salida := {"ok": false, "error": "", "recintos": [], "niveles": {}}
	var d: Variant = _leer_json(RECINTOS_PATH)
	if not (d is Dictionary):
		salida["error"] = "no se pudo leer %s" % RECINTOS_PATH
		return salida
	var propuesta: Variant = _leer_json(PROPUESTA_PATH)  # ausente: sin puertas propuestas
	var por_codigo := {}
	var recintos: Array = []
	for r in d.get("recintos", []):
		var rec := {
			"codigo": String(r["codigo"]),
			"nivel": String(r["nivel"]),
			"tipo": String(r.get("tipo", "")),
			"nombre_lamina": str(r.get("nombre_lamina", "")),
			"vertices": _vertices(r["vertices"]),
			"puertas": [],
		}
		for p in r.get("puertas", []):
			rec["puertas"].append(_puerta(p))
		recintos.append(rec)
		por_codigo[rec["codigo"]] = rec
	if propuesta is Dictionary:
		for p in propuesta.get("puertas", []):
			var a: Variant = por_codigo.get(String(p["desde"]))
			var b: Variant = por_codigo.get(String(p["hacia"]))
			if a == null or b == null:
				continue
			var ancho_p := float(p.get("ancho_m", ANCHO_DEFECTO_M))
			var base := {
				"id": String(p["id"]),
				"ancho_m": maxf(ancho_p, ANCHO_MINIMO_JUEGO_M),
				"ancho_dato_m": ancho_p,
				"tipo": "propuesta",
				"hojas": 1,
				"centro_m": _punto(p["centro_m"]),
				"supuesto": true,
				"motivo": String(p.get("motivo", "")),
			}
			var en_a := base.duplicate()
			en_a["hacia"] = b["codigo"]
			a["puertas"].append(en_a)
			var en_b := base.duplicate()
			en_b["hacia"] = a["codigo"]
			b["puertas"].append(en_b)
	var niveles := {}
	for code in d.get("niveles", {}):
		var n: Dictionary = d["niveles"][code]
		var esp: Dictionary = n.get("espesor_muro_m", {})
		niveles[code] = {
			"npt_m": float(n.get("npt_m", 0.0)),
			"contorno": _vertices(n.get("contorno", [])),
			"espesor_exterior_m": float(esp.get("exterior", 0.25)),
			"espesor_interior_m": float(esp.get("interior", 0.15)),
		}
	salida["ok"] = not recintos.is_empty()
	salida["recintos"] = recintos
	salida["niveles"] = niveles
	if not salida["ok"]:
		salida["error"] = "recintos.json sin recintos"
	return salida


static func _leer_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	return JSON.parse_string(f.get_as_text())


static func _puerta(p: Dictionary) -> Dictionary:
	var c := _punto(p.get("centro_m", [0.0, 0.0]))
	var ancho = p.get("ancho_m")
	var ancho_dato := float(ancho) if ancho != null else ANCHO_DEFECTO_M
	return {
		"id": String(p["id"]),
		"hacia": String(p["hacia"]),
		"ancho_m": maxf(ancho_dato, ANCHO_MINIMO_JUEGO_M),
		"ancho_dato_m": ancho_dato,
		"tipo": String(p.get("tipo", "")),
		"hojas": int(p.get("hojas", 1)),
		"centro_m": c,
		"centro_m_dato": c,
		"supuesto": false,
	}


static func _vertices(lista: Array) -> Array:
	var out: Array = []
	for v in lista:
		out.append(_punto(v))
	return out


static func _punto(v: Variant) -> Vector2:
	return Vector2(float(v[0]), float(v[1]))
