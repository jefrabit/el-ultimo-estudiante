extends RefCounted
## Tipo de mobiliario de cada recinto del edificio real (T1, S3): traduce el `tipo` y el nombre de data/edificio/recintos.json
## al tipo de sala de furniture.gd. La tabla es la de la especificación (ODD edificio-ambientado, T1); scripts/tests/
## test_muebles_reales.gd la comprueba recinto por recinto. "" = el recinto no lleva mobiliario (circulación, núcleos,
## SS.HH., exteriores) o su uso no está en los datos (otro, sin nombre).
##
## Kinds: aula, estudio, laboratorio, datacenter, sigilo (secretaría de ruta), oficina, reunion, deposito, hall.

const RECINTOS := "res://data/edificio/recintos.json"


## Tipo de sala de un recinto por su tipo y su nombre de lámina ("" si no lleva mobiliario).
static func kind_of(tipo: String, nombre: String) -> String:
	var n := nombre.to_upper()
	match tipo:
		"aula", "auditorio":
			return "aula"
		"laboratorio":
			return "laboratorio"
		"oficina":
			return "oficina"
		"data_center":
			return "datacenter"
		"deposito":
			return "deposito"
		"sala":
			if "REUNIONES" in n:
				return "reunion"
			if "CONTROL" in n:
				return "oficina"
			return "estudio"
		"circulacion":
			return "hall" if "HALL" in n else ""
		"otro":
			return "oficina" if "GABINETE" in n else ""
	return ""


## Todos los recintos de recintos.json (diccionarios con codigo y area_m2); vacío si no se puede leer.
static func room_list() -> Array:
	var f := FileAccess.open(RECINTOS, FileAccess.READ)
	if f == null:
		return []
	var data = JSON.parse_string(f.get_as_text())
	if not (data is Dictionary) or not data.has("recintos"):
		return []
	return data["recintos"]


## Recintos del edificio con su tipo de sala, en el orden de recintos.json: [[tipo_de_sala, código], ...].
## Se saltan los códigos de `exclude` (los pasos de la ruta, que tienen su propio tipo en main.gd).
static func plan(exclude: Array) -> Array:
	var out: Array = []
	var f := FileAccess.open(RECINTOS, FileAccess.READ)
	if f == null:
		return out
	var data = JSON.parse_string(f.get_as_text())
	if not (data is Dictionary) or not data.has("recintos"):
		return out
	for r in data["recintos"]:
		var code := str(r["codigo"])
		if code in exclude:
			continue
		var nombre = r.get("nombre_lamina")
		var kind := kind_of(str(r["tipo"]), "" if nombre == null else str(nombre))
		if kind != "":
			out.append([kind, code])
	return out
