extends RefCounted
## Muros de un nivel (port de construirMuros, docs/edificio/visor/plantilla.html:1131).
## 1) Cada arista de recinto es un segmento; dos aristas gemelas (paralelas <= 8° y puntos medios a <= 0.3 m) son una sola
##    pared (un muro compartido se construye una vez).
## 2) Cada puerta abre un vano de su ancho en TODO segmento que cruce su hueco (no sólo en el más cercano): el hueco es el
##    rectángulo de ancho w + 2 x TOL_VANO_M a lo largo de la pared de la puerta y ± ESPESOR_VANO_M a cada lado. Así un muro
##    que atraviesa el vano (T) o una pared gemela no bloquea la puerta (defectos SS-P07 y N2-P14 de puertas, L5).
## 3) Reglas de escalera (reglas.sin_muro, reglas.baja, reglas.abiertos): ver building_stairs.gd. Entre la caja y su
##    descanso no hay muro; los muros de la caja y del descanso bajan media planta (base negativa); los lados abiertos
##    hacia la circulación se cortan, y se devuelven como "aberturas" para las barandas.
## 4) Los tramos entre vanos son muros de altura `altura` sobre el piso (más lo que bajan); en las esquinas se alarga
##    medio espesor para cerrar juntas. Espesor: exterior o interior de niveles[nivel].espesor_muro_m (centrado en la arista).

const Geo := preload("res://scripts/world/building/building_geometry.gd")

const MURO_PUERTA_MAX := 0.5   ## centro de puerta a muro para abrir el vano (el dato trae distancias de hasta ~0.5 m)
const CORTAR_PUERTAS_EXTERIORES := true
const SOLAPE_MIN_M := 0.2      ## solape colineal mínimo para tratar dos segmentos como una misma pared
const EXTERIOR := "EXTERIOR"
const TOL_VANO_M := 0.05       ## el vano se abre esto más a cada lado del ancho de la puerta
const MITAD_VANO_M := 0.5      ## semiancho del hueco perpendicular a la pared de la puerta (muros gemelos y paralelos)
const PASILLO_M := 1.0         ## profundidad del paso de una puerta con defecto de dato en T (VANOS_CON_PASILLO)
const VANOS_CON_PASILLO := ["SS-P07"]  ## vanos cuyo muro en T bloquea el paso (SS-P07, defecto de dato; decisión del padre)
const FACHADA_M := 0.35        ## ambos extremos a esta distancia del contorno del nivel: es fachada (no se abre)
const VENTANA_ANCHO_M := 1.4   ## ancho de cada vano de fachada (S4); el antepecho y el cristal los pone building_builder.gd
const VENTANA_PASO_M := 2.6    ## paso fijo entre vanos de un mismo tramo de fachada
const VENTANA_MARGEN_M := 0.6  ## pilar mínimo entre un vano y una puerta, una esquina o un lado abierto


## Dos segmentos sobre la misma línea: paralelos (<= 0.6°) y ambos extremos de t a <= 0.05 m de la línea de s.
static func _colineal(s: Dictionary, t: Dictionary) -> bool:
	var u := Geo.unitario(s["a"], s["b"])
	var v := Geo.unitario(t["a"], t["b"])
	if absf(u.x * v.y - u.y * v.x) > 0.01:
		return false
	var n := Vector2(-u.y, u.x)
	return absf((t["a"] - s["a"]).dot(n)) <= 0.05 and absf((t["b"] - s["a"]).dot(n)) <= 0.05


## Intervalo [lo, hi] (metros desde a, sobre a-b) de los puntos del segmento a-b que caen en el hueco de la puerta:
## |(p - c)·u| <= semi_u y |(p - c)·n| <= semi_n. null si no hay intersección.
static func _cruce_con_vano(a: Vector2, b: Vector2, c: Vector2, u: Vector2, n: Vector2, semi_u: float, semi_n: float) -> Variant:
	var d := b - a
	var L := d.length()
	if L < 1e-9:
		return null
	var t0 := 0.0
	var t1 := 1.0
	for par in [[(a - c).dot(u), d.dot(u), semi_u], [(a - c).dot(n), d.dot(n), semi_n]]:
		var g0: float = par[0]
		var g1: float = par[1]
		var s: float = par[2]
		if absf(g1) < 1e-12:
			if absf(g0) > s:
				return null
			continue
		var ta := (-s - g0) / g1
		var tb := (s - g0) / g1
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
	if t1 - t0 <= 1e-9:
		return null
	return [t0 * L, t1 * L]


## Fachada: los dos extremos están a FACHADA_M o menos del contorno del nivel (visor: enFachada).
static func _fachada(contorno: Array, p: Vector2, q: Vector2) -> bool:
	if contorno.is_empty():
		return false
	return Geo.dist_borde(contorno, p) <= FACHADA_M and Geo.dist_borde(contorno, q) <= FACHADA_M


## Huecos libres [lo, hi] de un tramo de longitud L, dados los cortes ocupados (ordenados por lo).
static func _huecos(ocupado: Array, L: float) -> Array:
	var out: Array = []
	var pos := 0.0
	for par in ocupado:
		if par[0] > pos:
			out.append([pos, par[0]])
		pos = maxf(pos, par[1])
	if pos < L:
		out.append([pos, L])
	return out


## Centros de vanos de fachada en un hueco [lo, hi]: a paso fijo y centrados en el hueco, con margen a sus extremos.
static func _centros_ventana(lo: float, hi: float) -> Array:
	var out: Array = []
	var libre := hi - lo - 2.0 * VENTANA_MARGEN_M
	if libre < VENTANA_ANCHO_M:
		return out
	var n := int(floor((libre - VENTANA_ANCHO_M) / VENTANA_PASO_M)) + 1
	var span := (n - 1) * VENTANA_PASO_M + VENTANA_ANCHO_M
	var primero := lo + (hi - lo - span) / 2.0 + VENTANA_ANCHO_M / 2.0
	for k in n:
		out.append(primero + k * VENTANA_PASO_M)
	return out


## Devuelve {piezas: Array, aberturas: Array, sin_puerta: Array, ventanas: Array}.
## ventanas (si reglas.ventanas): [{a, b, centro, largo, espesor, angulo, interior, salas}] vanos abiertos en la fachada.
## piezas: [{a, b, eje_a, eje_b, centro, largo, espesor, altura, base, angulo, interior, salas}], en metros de plano
## (x Este, y Norte). `altura` es el alto total desde `base` (relativo al NPT del nivel); base = -bajo para los muros
## de caja y descanso. aberturas: [{esc, a, u, lo, hi}] lados abiertos de escalera (para las barandas).
static func piezas(rooms: Array, esp_exterior: float, esp_interior: float, altura: float, reglas: Dictionary = {}) -> Dictionary:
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
	# Rectángulos de apertura (reglas.cortes_rect: p. ej. el extremo de la caja de la escalera SS->N1, para que el tramo
	# llegue al descanso): se corta todo muro que lo atraviese.
	for rc in reglas.get("cortes_rect", []):
		for ti in seg.size():
			var corte: Variant = _cruce_con_vano(seg[ti]["a"], seg[ti]["b"], rc["c"], rc["u"], rc["n"], rc["semi_u"], rc["semi_n"])
			if corte != null:
				cortes[ti].append(corte)
	# Lados abiertos de escalera (reglas.abiertos): sin muro en el tramo común con la circulación. Sólo se cortan muros
	# cuyos dueños son esa escalera o esa circulación, y nunca uno de fachada.
	var contorno: Array = reglas.get("contorno", [])
	var aberturas: Array = []
	for ab in reglas.get("abiertos", []):
		for ti in seg.size():
			var t: Dictionary = seg[ti]
			var solo_par := true
			for c in t["salas"]:
				if c != ab["a"] and c != ab["b"]:
					solo_par = false
			if not solo_par or _fachada(contorno, t["a"], t["b"]):
				continue
			var tc: Variant = Geo.tramo_comun(t["a"], t["b"], ab["p"], ab["q"])
			if tc == null:
				continue
			var u := Geo.unitario(t["a"], t["b"])
			var pr1: float = (tc[0] - t["a"]).dot(u)
			var pr2: float = (tc[1] - t["a"]).dot(u)
			var lo_ab := minf(pr1, pr2)
			var hi_ab := maxf(pr1, pr2)
			cortes[ti].append([lo_ab, hi_ab])
			aberturas.append({"esc": ab["a"], "a": t["a"], "u": u, "lo": lo_ab, "hi": hi_ab})
	# Vanos: cada puerta (una vez por id) abre su ancho en todo segmento que cruce su hueco. El muro más cercano define
	# la dirección del vano; el hueco es de ancho w + 2 x TOL_VANO_M (a lo largo) y ±MITAD_VANO (a través).
	var vistos := {}
	var sin_muro: Array = []
	for s in rooms:
		for p in s["puertas"]:
			if (p["hacia"] == EXTERIOR and not CORTAR_PUERTAS_EXTERIORES) or vistos.has(p["id"]):
				continue
			vistos[p["id"]] = true
			var dmin := INF
			var mejor := -1
			for ti in seg.size():
				var d := Geo.dist_seg(p["centro_m"], seg[ti]["a"], seg[ti]["b"])
				if d < dmin:
					dmin = d
					mejor = ti
			if mejor < 0 or dmin > MURO_PUERTA_MAX:
				sin_muro.append(p["id"])
				continue
			# Entre los muros a la distancia mínima, el que comparten el recinto y su vecino (visor).
			var candidatos: Array = []
			for ti in seg.size():
				if Geo.dist_seg(p["centro_m"], seg[ti]["a"], seg[ti]["b"]) <= dmin + 1e-3:
					candidatos.append(ti)
			for ti in candidatos:
				var sal: Array = seg[ti]["salas"]
				if sal.has(s["codigo"]) and (p["hacia"] == EXTERIOR or sal.has(p["hacia"])):
					mejor = ti
					break
			var u_v := Geo.unitario(seg[mejor]["a"], seg[mejor]["b"])
			var n_v := Vector2(-u_v.y, u_v.x)
			var semi_u: float = float(p["ancho_m"]) / 2.0 + TOL_VANO_M
			for ti in seg.size():
				var du: Vector2 = Geo.unitario(seg[ti]["a"], seg[ti]["b"])
				# Defecto de dato con T (SS-P07): un tabique transversal que nace cerca del centro del vano recibe el pasillo.
				# Sólo en esos vanos: un tabique igual dentro de otra sala (N1-SSHH-DISCAP/DAMAS) no se abre.
				var transversal: bool = String(p["id"]) in VANOS_CON_PASILLO and absf(du.dot(u_v)) < 0.5 and minf(seg[ti]["a"].distance_to(p["centro_m"]), seg[ti]["b"].distance_to(p["centro_m"])) <= 0.85
				var semi_n := PASILLO_M if transversal else MITAD_VANO_M
				var cruce: Variant = _cruce_con_vano(seg[ti]["a"], seg[ti]["b"], p["centro_m"], u_v, n_v, semi_u, semi_n)
				if cruce != null:
					cortes[ti].append(cruce)
	# Ventanas de fachada (S4): en cada tramo exterior (un solo recinto a cada lado y sobre el contorno del nivel) se abren
	# vanos de VENTANA_ANCHO_M a paso VENTANA_PASO_M, centrados en cada hueco libre entre puertas, esquinas y lados abiertos.
	var ventanas: Array = []
	if reglas.get("ventanas", false):
		var baja_v: Dictionary = reglas.get("baja", {})
		for ti in seg.size():
			var t: Dictionary = seg[ti]
			if t["interior"] or t["rendija"] or t["salas"].size() != 1 or not _fachada(contorno, t["a"], t["b"]):
				continue
			if baja_v.has(t["salas"][0]):
				continue
			var L_v: float = t["a"].distance_to(t["b"])
			var u_v := Geo.unitario(t["a"], t["b"])
			var ocupado: Array = []
			for par in cortes[ti]:
				ocupado.append([clampf(minf(par[0], par[1]), 0.0, L_v), clampf(maxf(par[0], par[1]), 0.0, L_v)])
			ocupado.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
			for hueco in _huecos(ocupado, L_v):
				for c in _centros_ventana(hueco[0], hueco[1]):
					cortes[ti].append([c - VENTANA_ANCHO_M / 2.0, c + VENTANA_ANCHO_M / 2.0])
					ventanas.append({
						"a": t["a"] + u_v * (c - VENTANA_ANCHO_M / 2.0),
						"b": t["a"] + u_v * (c + VENTANA_ANCHO_M / 2.0),
						"centro": t["a"] + u_v * c,
						"largo": VENTANA_ANCHO_M,
						"espesor": esp_exterior,
						"angulo": atan2(u_v.y, u_v.x),
						"interior": false,
						"salas": t["salas"],
					})
	# Piezas entre vanos.
	var sin_muro_pares: Array = reglas.get("sin_muro", [])
	var baja: Dictionary = reglas.get("baja", {})
	var out: Array = []
	for ti in seg.size():
		var t: Dictionary = seg[ti]
		if t["rendija"]:
			continue
		var omitir := false
		for par in sin_muro_pares:
			if t["salas"].has(par[0]) and t["salas"].has(par[1]):
				omitir = true  # caja <-> descanso: abierto (lámina)
		if omitir:
			continue
		var bajo := 0.0
		for c in t["salas"]:
			if baja.has(c):
				bajo = maxf(bajo, float(baja[c]))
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
				"altura": altura + bajo,
				"base": -bajo,
				"angulo": atan2(u.y, u.x),
				"interior": t["interior"],
				"salas": t["salas"],
			})
	var sin_puerta_ok: Array = []
	for id in sin_muro:
		sin_puerta_ok.append(id)
	return {"piezas": out, "aberturas": aberturas, "sin_puerta": sin_puerta_ok, "ventanas": ventanas}
