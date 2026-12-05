extends RefCounted
## Muros de un nivel (port de construirMuros, docs/edificio/visor/plantilla.html:1131), sin la parte de escaleras.
## 1) Cada arista de recinto es un segmento; dos aristas gemelas (paralelas <= 8° y puntos medios a <= 0.3 m) son una sola
##    pared (un muro compartido se construye una vez).
## 2) Cada puerta abre un vano de su ancho en el segmento más cercano (si está a <= MURO_PUERTA_MAX).
## 3) Los tramos entre vanos son muros de altura ALTURA_MURO_M; en las esquinas se alarga medio espesor para cerrar juntas.
## Espesor: exterior o interior de niveles[nivel].espesor_muro_m (centrado en la arista, como el visor).
## Diferencias deliberadas con el visor (ver docs de T1 en el informe): las puertas EXTERIOR también abren vano
## (CORTAR_PUERTAS_EXTERIORES); la altura es 3.50 - 0.25 = 3.25 m (14 §4.6), no 2.70 m; no se construyen las reglas de
## escalera (caja/descanso sin muro, lados abiertos, baranda, bajada a media planta): son de T2.

const Geo := preload("res://scripts/world/building/building_geometry.gd")

const MURO_PUERTA_MAX := 0.5   ## centro de puerta a muro para abrir el vano (el dato trae distancias de hasta ~0.5 m)
const CORTAR_PUERTAS_EXTERIORES := true
const SOLAPE_MIN_M := 0.2      ## solape colineal mínimo para tratar dos segmentos como una misma pared
const EXTERIOR := "EXTERIOR"


## Dos segmentos sobre la misma línea: paralelos (<= 0.6°) y ambos extremos de t a <= 0.05 m de la línea de s.
static func _colineal(s: Dictionary, t: Dictionary) -> bool:
	var u := Geo.unitario(s["a"], s["b"])
	var v := Geo.unitario(t["a"], t["b"])
	if absf(u.x * v.y - u.y * v.x) > 0.01:
		return false
	var n := Vector2(-u.y, u.x)
	return absf((t["a"] - s["a"]).dot(n)) <= 0.05 and absf((t["b"] - s["a"]).dot(n)) <= 0.05


## Devuelve las piezas de muro del nivel: [{a, b, eje_a, eje_b, centro, largo, espesor, altura, angulo, interior, salas}],
## en metros de plano (x Este, y Norte). a/b: caja del muro (con extensión de esquina); eje_a/eje_b: tramo del eje.
static func piezas(rooms: Array, esp_exterior: float, esp_interior: float, altura: float) -> Array:
	var seg: Array = []  # {a, b, interior, salas, rendija}
	for s in rooms:
		for e in Geo.aristas(s["vertices"]):
			var a: Vector2 = e[0]
			var b: Vector2 = e[1]
			var gemela := -1
			for ti in seg.size():
				if Geo.son_gemelas(a, b, seg[ti]["a"], seg[ti]["b"]):
					gemela = ti
					break
			if gemela >= 0:
				var g: Dictionary = seg[gemela]
				if g["salas"].has(s["codigo"]):
					g["rendija"] = true  # dos bordes del mismo recinto: sin muro (visor)
				g["interior"] = true
				g["salas"].append(s["codigo"])
				continue
			seg.append({"a": a, "b": b, "interior": false, "salas": [s["codigo"]], "rendija": false})
	# Solape colineal: dos segmentos sobre la misma línea (ambos extremos a <= 0.05 m) son una pared. El segundo deja
	# su tramo solapado al primero (corte), así la pared se construye una vez y los vanos van en esa copia.
	var cortes: Array = []
	for _i in seg.size():
		cortes.append([])
	for j in seg.size():
		for i in j:
			if not _colineal(seg[i], seg[j]):
				continue
			var u_i := Geo.unitario(seg[i]["a"], seg[i]["b"])
			var L_i: float = seg[i]["a"].distance_to(seg[i]["b"])
			var ta: float = (seg[j]["a"] - seg[i]["a"]).dot(u_i)
			var tb: float = (seg[j]["b"] - seg[i]["a"]).dot(u_i)
			var lo := maxf(0.0, minf(ta, tb))
			var hi := minf(L_i, maxf(ta, tb))
			if hi - lo <= SOLAPE_MIN_M:
				continue
			var u_j := Geo.unitario(seg[j]["a"], seg[j]["b"])
			var p1: float = (seg[i]["a"] + u_i * lo - seg[j]["a"]).dot(u_j)
			var p2: float = (seg[i]["a"] + u_i * hi - seg[j]["a"]).dot(u_j)
			cortes[j].append([minf(p1, p2), maxf(p1, p2)])
	# Vanos: cada puerta (una vez por id) abre su ancho en el segmento más cercano; en un empate, el que comparten
	# el recinto y su vecino. El vano se abre en todas las copias colineales de ese muro.
	var vistos := {}
	var sin_muro: Array = []
	for s in rooms:
		for p in s["puertas"]:
			if (p["hacia"] == EXTERIOR and not CORTAR_PUERTAS_EXTERIORES) or vistos.has(p["id"]):
				continue
			vistos[p["id"]] = true
			var dmin := INF
			for ti in seg.size():
				dmin = minf(dmin, Geo.dist_seg(p["centro_m"], seg[ti]["a"], seg[ti]["b"]))
			if dmin > MURO_PUERTA_MAX:
				sin_muro.append(p["id"])
				continue
			var candidatos: Array = []
			for ti in seg.size():
				if Geo.dist_seg(p["centro_m"], seg[ti]["a"], seg[ti]["b"]) <= dmin + 1e-3:
					candidatos.append(ti)
			var mejor: int = candidatos[0]
			for ti in candidatos:
				var sal: Array = seg[ti]["salas"]
				if sal.has(s["codigo"]) and (p["hacia"] == EXTERIOR or sal.has(p["hacia"])):
					mejor = ti
					break
			for ti in seg.size():
				if ti != mejor and not (_colineal(seg[mejor], seg[ti]) and Geo.dist_seg(p["centro_m"], seg[ti]["a"], seg[ti]["b"]) <= 0.05):
					continue
				var t: Dictionary = seg[ti]
				var u := Geo.unitario(t["a"], t["b"])
				var c: float = (p["centro_m"] - t["a"]).dot(u)
				cortes[ti].append([c - p["ancho_m"] / 2.0, c + p["ancho_m"] / 2.0])
	# Piezas entre vanos.
	var out: Array = []
	for ti in seg.size():
		var t: Dictionary = seg[ti]
		if t["rendija"]:
			continue
		var th: float = esp_interior if t["interior"] else esp_exterior
		var L: float = t["a"].distance_to(t["b"])
		var u := Geo.unitario(t["a"], t["b"])
		var cs: Array = []
		for par in cortes[ti]:
			if par[1] <= 0.0 or par[0] >= L:
				continue  # el corte cae fuera de este segmento
			cs.append([maxf(0.0, par[0]), minf(L, par[1])])
		cs.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		var tramos: Array = []
		var ini := 0.0
		for par in cs:
			if par[0] > ini:
				tramos.append([ini, par[0]])
			ini = maxf(ini, par[1])
		if ini < L:
			tramos.append([ini, L])
		for par in tramos:
			var p0: float = par[0]
			var q0: float = par[1]
			var e0 := th / 2.0 if p0 == 0.0 else 0.0
			var e1 := th / 2.0 if q0 == L else 0.0
			var largo := q0 - p0 + e0 + e1
			var m := (p0 + q0) / 2.0 + (e1 - e0) / 2.0
			out.append({
				"a": t["a"] + u * (p0 - e0),  # extremos de la caja (con la extensión de esquina)
				"b": t["a"] + u * (q0 + e1),
				"eje_a": t["a"] + u * p0,     # extremos del tramo sobre el eje, sin extensión de esquina
				"eje_b": t["a"] + u * q0,
				"centro": t["a"] + u * m,
				"largo": largo,
				"espesor": th,
				"altura": altura,
				"angulo": atan2(u.y, u.x),
				"interior": t["interior"],
				"salas": t["salas"],
			})
	return out
