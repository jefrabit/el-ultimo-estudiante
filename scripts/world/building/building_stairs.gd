extends RefCounted
## Escaleras del edificio real (odd/tasks/edificio-real.md, T2; S4). Port de la escalera de lámina del visor
## (docs/edificio/visor/plantilla.html): calcularEscaleraEO (:961), zonasEO (:988), mallaEscaleraEO (:1317), las reglas de
## muro de escalera de construirMuros (:1131), abiertoPar (:800), ladoCaminable (:818) y alturaLadoEscalera (:1122).
##
## Cada par de niveles SS-N1, N1-N2, N2-N3 y N3-N4 tiene dos tramos de CONTRAPASOS = 10 contrapasos de 0.175 m (la mitad
## de cada NPT) con un descanso a media altura: tramo 1 en el carril sur de la caja del nivel de abajo, descanso (recinto de
## la lámina del nivel de arriba; N1-R03 para SS), tramo 2 en el carril norte de la caja del nivel de arriba. Entre los dos
## carriles hay un muro central; en la cota del nivel hay una franja de piso (FRANJA_M) que une los tramos con el hall.
##
## Colisión: una rampa invisible por tramo (cuerpo convexo, como scripts/world/stair_ramps.gd) y los escalones visibles como
## mallas sin colisión. Planta: metros (x Este, y Norte); la conversión a Godot está en building_builder.gd.

const Geo := preload("res://scripts/world/building/building_geometry.gd")

const LEVELS := ["SS", "N1", "N2", "N3", "N4"]
const FRANJA_M := 0.6          ## piso de entrada a la caja, a la cota del nivel (une los dos tramos); máximo
const MEDIO_PISO_M := 1.75     ## rise / 2 de cada tramo (dos tramos de 10 contrapasos de 0.175 m)
const PENDIENTE_MAX_GRADOS := 42.0  ## pendiente máxima de un tramo (floor_max_angle del estudiante: 45°)
const GAP_M := 0.10            ## muro central entre tramos
const LATERAL_M := 0.10        ## separación mínima a la pared lateral (salvo junto a una puerta o un lado abierto)
const PUERTA_RADIO_M := 0.6    ## radio para entrar por la puerta de la escalera
const CONTRAPASOS := 10        ## por tramo (06 §3.3; C-16)
const LLANO_M := 0.35          ## tramo plano al final de cada tramo, a la cota del piso que lo recibe (≥ radio del estudiante)
const ESPESOR_RAMPA_M := 0.10  ## grosor bajo la superficie de la rampa de colisión
const ESPESOR_SUELO_M := 0.25  ## losa de los suelos de escalera (franja, descanso, puente)
const ALTURA_MURO_M := 3.25    ## alto de muro sobre el NPT (14 §4.6)
const BARANDA_M := 0.95        ## altura del panel de baranda (visor: 0.95 m)
const BARANDA_GROSOR_M := 0.03
const PASAMANOS_M := 0.05
const MUESTRA_M := 0.25        ## paso de muestreo a lo largo de un lado abierto (visor)
const ABIERTO_TOL_M := 0.15    ## a este borde de un lado abierto la escalera se pisa sin margen lateral


## Plano de la escalera: vuelos por nivel de abajo, lados abiertos y datos para las reglas de muro.
## rooms: recintos ({codigo, nivel, tipo, vertices, puertas}); contornos: nivel -> contorno; npt: nivel -> NPT (m).
static func planear(rooms: Array, contornos: Dictionary, npt: Dictionary) -> Dictionary:
	var byc := {}
	var verts := {}
	for r in rooms:
		byc[r["codigo"]] = r
		verts[r["codigo"]] = r["vertices"]
	var plan := {"vuelos": {}, "abiertos": [], "npt": npt, "contornos": contornos, "verts": verts,
		"errores": PackedStringArray(), "rooms": rooms}
	for i in LEVELS.size() - 1:
		var L: String = LEVELS[i]
		var U: String = LEVELS[i + 1]
		var box_L: String = "N1-ESCALERA" if L == "SS" else L + "-ESCALERA"  # SS: la caja de la escalera SS->N1 está en N1
		var box_U: String = U + "-ESCALERA"
		var desc: String = "N1-R03" if L == "SS" else U + "-DESCANSO"  # SS: el descanso es N1-R03 (testimonio, L9-L10)
		var e_code: String = L + "-ESCALERA"
		if not (byc.has(box_L) and byc.has(box_U) and byc.has(desc) and byc.has(e_code)):
			plan["errores"].append("faltan recintos de la escalera %s->%s" % [L, U])
			continue
		var fl := marco_caja(byc[box_L]["vertices"])
		var fu := marco_caja(byc[box_U]["vertices"])
		var rise: float = float(npt[U]) - float(npt[L])
		var h2 := rise / 2.0
		var dv: Array = byc[desc]["vertices"]
		# Puente (C-30): distancia del extremo este del carril sur de la caja L al descanso (0 si lo toca).
		var pe := deca(fl, fl["W"], -fl["H"] / 4.0)
		var puente := 0.0 if Geo.dentro(dv, pe) else Geo.dist_borde(dv, pe)
		plan["vuelos"][L] = {"L": L, "U": U, "fl": fl, "fu": fu, "rise": rise, "h2": h2, "npt": float(npt[L]),
			"puente": puente, "puerta": _puerta_hall(byc[e_code]), "desc": desc, "desc_verts": dv,
			"desc_pts": _desc_recortado(dv, fl, fu),
			"e_code": e_code, "rest_plano": box_L != e_code}
	for nivel in LEVELS:
		if not contornos.has(nivel):
			continue
		for E in rooms:
			if E["nivel"] != nivel or not es_escalera_ppal(E["codigo"]):
				continue
			for B in rooms:
				if B["nivel"] != nivel or B["codigo"] == E["codigo"] or not abierto_par(E, B):
					continue
				for ea in Geo.aristas(E["vertices"]):
					for eb in Geo.aristas(B["vertices"]):
						var t: Variant = Geo.tramo_comun(ea[0], ea[1], eb[0], eb[1])
						if t == null:
							continue
						if _fachada(contornos[nivel], t[0], t[1]):
							continue
						if not lado_caminable(E["vertices"], B["vertices"], t[0], t[1]):
							continue
						plan["abiertos"].append({"nivel": nivel, "a": E["codigo"], "b": B["codigo"], "p": t[0], "q": t[1]})
	return plan


## Reglas de muro de un nivel para building_walls.gd: sin_muro (caja <-> descanso), baja (medio nivel) y abiertos.
static func reglas(plan: Dictionary, nivel: String) -> Dictionary:
	var out := {"sin_muro": [], "baja": {}, "abiertos": [], "cortes_rect": [], "contorno": plan["contornos"].get(nivel, [])}
	for ab in plan["abiertos"]:
		if ab["nivel"] == nivel:
			out["abiertos"].append(ab)
	# Corte N1 (plantilla.html, Seo): en SS los muros de la caja de SS-ESCALERA que quedan en el extremo este de la caja
	# de N1 cortan el tramo SS->N1 (el visor los baja a rise/2 - 0.05). Aquí se abren: el tramo debe llegar al descanso
	# N1-R03 a pie, y un muro de 1.70 m todavía bloquea a 1.1 m de altura.
	# Además, los muros de SS-ESCALERA que cruzan las dos mitades de la caja (desde la franja hasta el extremo este) son la
	# pared del cuarto de escalera: el visor los deja, pero aquí bloquean los carriles, así que se abren también.
	if nivel == "SS" and plan["vuelos"].has("SS"):
		var F: Dictionary = plan["vuelos"]["SS"]["fl"]
		var s_ini: float = F["FR"]
		var s_fin := float(F["W"]) + 0.3
		out["cortes_rect"].append({"c": deca(F, (s_ini + s_fin) / 2.0, 0.0), "u": F["u"], "n": F["w"],
			"semi_u": (s_fin - s_ini) / 2.0, "semi_n": float(F["H"]) / 2.0 + 0.3})
	var i := LEVELS.find(nivel)
	if i >= 1 and plan["vuelos"].has(LEVELS[i - 1]):
		var V: Dictionary = plan["vuelos"][LEVELS[i - 1]]
		var caja := nivel + "-ESCALERA"
		var medio := _medio(plan, nivel)
		out["sin_muro"].append([caja, V["desc"]])
		out["baja"][V["desc"]] = medio  # sólo el descanso: la caja no baja (su muro bajo el nivel de arriba tapa la entrada)
	return out


## Geometría 3D de todas las escaleras: suelos (franja, descanso, puente, suelo sin azotea de N4), rampas de colisión con
## sus escalones visibles, y muros centrales. Coordenadas de mundo (Vector3); muros en planta con base relativa al NPT.
static func geometria(plan: Dictionary) -> Dictionary:
	var out := {"suelos": [], "rampas": [], "muros": []}
	var npt: Dictionary = plan["npt"]
	for nivel in LEVELS:
		var F := _caja_de(plan, nivel)
		if F.is_empty():
			continue
		var nN: float = float(npt[nivel])
		var W: float = F["W"]
		var H: float = F["H"]
		var fr: float = F["FR"]
		if nivel != "SS":
			out["suelos"].append(_suelo_caja(F, 0.0, fr, -H / 2.0, H / 2.0, nN, "Franja " + nivel))
		# Muro central entre carriles desde el piso del nivel: el visor lo baja medio piso para cerrar los carriles a la
		# vista, pero aquí quedaría sobre la cabeza de quien sube el carril de abajo (cota 5.25 bajo la entrada de N1).
		# Termina 0.7 m antes del extremo este: en el tope de cada tramo se cruza de carril hacia el descanso.
		var a := deca(F, fr, 0.0)
		var b := deca(F, W - 0.7, 0.0)
		out["muros"].append(_pieza_muro(a, b, GAP_M, ALTURA_MURO_M, 0.0, nivel, "central " + nivel))
		if nivel == "N4" and not plan["vuelos"].has("N4") and plan["vuelos"].has("N3"):
			# S9: carril sur de N4 (sin vuelo hacia arriba). Su piso llega hasta donde la rampa N3->N4 (que sube por debajo) deja
			# 1.8 m de cabeza; más allá, un muro a lo ancho del carril impide bajar al hueco que queda sobre el último tramo.
			var s_cap := _s_carril_sur_n4(plan)
			if s_cap > fr:
				out["suelos"].append(_llano(F, fr, s_cap, -H / 2.0, -GAP_M / 2.0, nN, "Carril sur N4"))
			out["muros"].append(_pieza_muro(deca(F, s_cap, -H / 2.0), deca(F, s_cap, -GAP_M / 2.0), 0.1,
				ALTURA_MURO_M, 0.0, nivel, "barrera del carril sur N4"))
	for L in LEVELS:
		if not plan["vuelos"].has(L):
			continue
		var V: Dictionary = plan["vuelos"][L]
		var fl: Dictionary = V["fl"]
		var fu: Dictionary = V["fu"]
		var nL: float = V["npt"]
		var h2: float = V["h2"]
		var rise: float = V["rise"]
		var W: float = fl["W"]
		var H: float = fl["H"]
		var y_desc := nL + h2
		# Tramo 1: carril sur de la caja de L, sube de 0 a h2 hacia el este; el último LLANO_M es plano a h2 (el descanso
		# queda a la misma altura, así el cuerpo no choca con la cara del descanso a 0.3 m del piso).
		out["rampas"].append(_tramo(fl, fl["FR"], W - LLANO_M, -H / 2.0, -GAP_M / 2.0, nL, 0.0, h2, "%s-TRAMO-1" % L))
		out["suelos"].append(_llano(fl, W - LLANO_M, W, -H / 2.0, -GAP_M / 2.0, nL + h2, "Llano %s-TRAMO-1" % L))
		# Descanso: recinto de la lámina del nivel de arriba, a h2 sobre L.
		# El descanso empieza en el extremo este de las cajas L y U: la parte que entra en una caja queda debajo de su tramo
		# y su cara taparía el tramo (el cuerpo se quedaría a 0.2 m del descanso). Se recorta por esos bordes.
		out["suelos"].append({"nombre": String(V["desc"]), "puntos": _mundo_poli(V["desc_pts"], y_desc), "espesor": ESPESOR_SUELO_M})
		if V["puente"] > 0.0:
			out["suelos"].append(_suelo_caja(fl, W, W + V["puente"] + 0.12, -H / 2.0, -GAP_M / 2.0, y_desc, "Puente " + L))
		# Tramo 2: carril norte de la caja de U, sube de h2 a rise hacia el oeste (se recorre desde el descanso).
		var Wu: float = fu["W"]
		var Hu: float = fu["H"]
		# Tramo 2: el primer LLANO_M, junto a la franja del nivel de arriba, es plano a rise; luego baja hacia el descanso.
		var fr_u: float = fu["FR"]
		out["suelos"].append(_llano(fu, fr_u, fr_u + LLANO_M, GAP_M / 2.0, Hu / 2.0, nL + rise, "Llano %s-TRAMO-2" % L))
		out["rampas"].append(_tramo(fu, fr_u + LLANO_M, Wu, GAP_M / 2.0, Hu / 2.0, nL, rise, h2, "%s-TRAMO-2" % L))
	return out


## Hasta dónde llega el piso del carril sur de N4 (s desde el borde oeste de su caja): la altura libre bajo él sobre la
## rampa N3->N4 (tramo 1, en la caja de N3) no baja de 1.8 m. La rampa sube linealmente de la franja (FR) a W - LLANO_M.
static func _s_carril_sur_n4(plan: Dictionary) -> float:
	var V3: Dictionary = plan["vuelos"]["N3"]
	var F3: Dictionary = V3["fl"]
	var s_ini: float = F3["FR"]
	var s_fin: float = float(F3["W"]) - LLANO_M
	var h2: float = V3["h2"]
	var h_max := 1.45  # piso a 14.00 con 0.10 m de espesor (13.90) menos 1.8 m de cabeza y 0.15 m de margen sobre la rampa a 10.50
	if h2 <= 0.0:
		return s_ini
	return clampf(s_ini + (h_max / h2) * (s_fin - s_ini), s_ini, s_fin)


## Barandas (0.95 m) y pasamanos en los lados abiertos de un nivel: sólo donde del lado de la escalera hay desnivel.
## aberturas: [{esc, a, u, lo, hi}] de building_walls.gd. Devuelve piezas de muro con base relativa al NPT del nivel.
static func barandas(plan: Dictionary, nivel: String, aberturas: Array) -> Array:
	var out: Array = []
	var medio := _medio(plan, nivel)
	for ab in aberturas:
		var E: String = ab["esc"]
		var u: Vector2 = ab["u"]
		var w := Vector2(-u.y, u.x)
		var a: Vector2 = ab["a"]
		var lo: float = ab["lo"]
		var hi: float = ab["hi"]
		var N := maxi(2, ceili((hi - lo) / MUESTRA_M))
		var alt: Array = []
		for k in range(N + 1):
			alt.append(altura_lado(plan, nivel, E, a + u * (lo + (hi - lo) * k / N), w, medio))
		for k in N:
			var hs: Array = []
			for v in [alt[k], alt[k + 1]]:
				if v != null:
					hs.append(float(v))
			if hs.is_empty():
				continue
			# La baranda se apoya en el piso del nivel (no en el de la escalera): una baranda que cuelga sobre el paso
			# bajaría hasta la escalera y taparía la entrada de la planta de abajo (la puerta de N1 bajo la de N2).
			var y0 := 0.0
			var y1 := 0.0
			for h in hs:
				y1 = maxf(y1, h)
			y1 += BARANDA_M
			var c0 := lo + (hi - lo) * k / N
			var c1 := lo + (hi - lo) * (k + 1) / N
			var p0 := a + u * c0
			var p1 := a + u * c1
			out.append(_pieza_pared(p0, p1, BARANDA_GROSOR_M, y1 - y0, y0, nivel, "baranda " + E, "baranda"))
			out.append(_pieza_pared(p0, p1, 0.06, PASAMANOS_M, y1 - PASAMANOS_M, nivel, "pasamanos " + E, "pasamanos"))
	return out


## Ruta a pie de una escalera (nivel de abajo -> nivel de arriba): franja, carril sur, descanso, carril norte, franja.
## Coordenadas de mundo; vacía si no hay escalera desde ese nivel.
static func ruta(plan: Dictionary, nivel: String) -> PackedVector3Array:
	var pts := PackedVector3Array()
	if not plan["vuelos"].has(nivel):
		return pts
	var V: Dictionary = plan["vuelos"][nivel]
	var fl: Dictionary = V["fl"]
	var fu: Dictionary = V["fu"]
	var nL: float = V["npt"]
	var h2: float = V["h2"]
	var rise: float = V["rise"]
	# Los carriles se recorren por su mitad exterior (0.6 m del muro externo): en la línea central, el cuerpo tocaría la cara
	# del otro tramo, que sube por la caja de al lado (las cajas de N1 y N2 están desfasadas ~0.5 m en planta).
	var c := Vector2.ZERO
	for v in V["desc_pts"]:
		c += v
	c /= float(V["desc_pts"].size())
	pts.append(_mundo(deca(fl, fl["FR"] * 0.5, 0.0), nL))
	pts.append(_mundo(deca(fl, fl["FR"] + 0.3, -(fl["H"] / 2.0 - 0.6)), nL))
	pts.append(_mundo(deca(fl, fl["W"] - 0.25, -(fl["H"] / 2.0 - 0.6)), nL + h2))
	pts.append(_mundo(c, nL + h2))
	# Entrada al carril norte de U desde el descanso: por el lado de fuera de la caja, en la línea central, para no cruzar
	# la cara del tramo 2 (que queda al descubierto desde la cota del descanso).
	pts.append(_mundo(deca(fu, fu["W"] + 0.25, 0.0), nL + h2))
	pts.append(_mundo(deca(fu, fu["W"] - 0.25, (fu["H"] / 2.0 - 0.6)), nL + h2))
	pts.append(_mundo(deca(fu, fu["FR"] + 0.3, (fu["H"] / 2.0 - 0.6)), nL + rise))
	pts.append(_mundo(deca(fu, fu["FR"] * 0.5, 0.0), nL + rise))
	return pts


# ---------- planta: caja, zonas y lados abiertos ----------

## Marco de una caja de escalera (port de marcoCaja): u = lado más horizontal (E-W), w = perpendicular.
## s = metros desde el borde oeste (s0..s1), n = metros desde el eje (nm = centro).
static func marco_caja(verts: Array) -> Dictionary:
	var u := Vector2.ZERO
	var n := verts.size()
	for i in n:
		var d: Vector2 = (verts[(i + 1) % n] - verts[i]).normalized()
		if d.x < 0.0:
			d = -d
		if u == Vector2.ZERO or absf(d.x) > absf(u.x):
			u = d
	var c := Vector2.ZERO
	for v in verts:
		c += v
	c /= float(n)
	var M := {"c": c, "u": u, "w": Vector2(-u.y, u.x), "verts": verts}
	var s0 := INF
	var s1 := -INF
	var n0 := INF
	var n1 := -INF
	for v in verts:
		var q := tv(M, v)
		s0 = minf(s0, q.x)
		s1 = maxf(s1, q.x)
		n0 = minf(n0, q.y)
		n1 = maxf(n1, q.y)
	M["s0"] = s0
	M["s1"] = s1
	M["n0"] = n0
	M["n1"] = n1
	M["nm"] = (n0 + n1) / 2.0
	M["W"] = s1 - s0
	M["H"] = n1 - n0
	M["FR"] = _franja_de(M["W"])
	return M


## Franja de entrada de una caja: la más ancha (FRANJA_M) que deja a cada tramo una pendiente de como mucho
## PENDIENTE_MAX_GRADOS (la caja de N2 mide 2.67 m; sin esto, el tramo pasa de 45° y el cuerpo no lo sube).
static func _franja_de(W: float) -> float:
	return clampf(W - LLANO_M - MEDIO_PISO_M / tan(deg_to_rad(PENDIENTE_MAX_GRADOS)), 0.3, FRANJA_M)


static func tv(M: Dictionary, p: Vector2) -> Vector2:
	var d: Vector2 = p - M["c"]
	return Vector2(d.dot(M["u"]), d.dot(M["w"]))


## Posición de la caja: s desde el borde oeste, n desde el eje (n > 0 = norte). null si p cae fuera (con tolerancia).
static func en_caja(M: Dictionary, p: Vector2, tol: float) -> Variant:
	var q := tv(M, p)
	if q.x < M["s0"] - tol or q.x > M["s1"] + tol or q.y < M["n0"] - tol or q.y > M["n1"] + tol:
		return null
	return {"s": q.x - M["s0"], "n": q.y - M["nm"]}


## Punto de plano a partir de (s, n) relativos a la caja (inversa de en_caja).
static func deca(M: Dictionary, s: float, n: float) -> Vector2:
	return M["c"] + M["u"] * (M["s0"] + s) + M["w"] * (M["nm"] + n)


static func es_escalera_ppal(codigo: String) -> bool:
	return codigo.ends_with("-ESCALERA") or codigo.ends_with("-DESCANSO")


## Un lado de escalera (E) que puede abrirse a la circulación (B) del mismo nivel (port de abiertoPar).
static func abierto_par(E: Dictionary, B: Dictionary) -> bool:
	if not es_escalera_ppal(E["codigo"]) or es_escalera_ppal(B["codigo"]):
		return false
	var tipo := String(B.get("tipo", ""))
	var codigo := String(B["codigo"])
	return (tipo == "circulacion" or tipo == "estacionamiento") and not ("RAMPA" in codigo) and not codigo.ends_with("-R01")


## ¿Hay espacio caminable del lado de B frente al tramo p-q de E? (port de ladoCaminable, tres puntos a 0.9 m).
static func lado_caminable(e_verts: Array, b_verts: Array, p: Vector2, q: Vector2) -> bool:
	var u := (q - p).normalized()
	var w := Vector2(-u.y, u.x)
	for f in [0.25, 0.5, 0.75]:
		var m: Vector2 = p + (q - p) * float(f)
		var sg: float = -1.0 if Geo.dentro(e_verts, m + 0.3 * w) else 1.0
		var o: Vector2 = m + 0.9 * sg * w
		if not (Geo.dentro(b_verts, o) and Geo.dist_borde(b_verts, o) >= 0.3):
			return false
	return true


## Altura relativa al NPT del nivel del lado abierto de la escalera E en q (port de alturaLadoEscalera).
## null: sin desnivel (no hace falta baranda). -medio: el lado cae al piso de abajo (descanso o sin zona).
static func altura_lado(plan: Dictionary, nivel: String, E: String, q: Vector2, w: Vector2, medio: float) -> Variant:
	var sg := 1.0 if Geo.dentro(plan["verts"][E], q + 0.25 * w) else -1.0
	var qi := q + 0.25 * sg * w
	if E.ends_with("-DESCANSO"):
		return -medio
	var zs := zonas_caja(plan, nivel, qi, E)
	if zs.is_empty():
		return -(medio if medio != 0.0 else 1.0)
	var mejor: Dictionary = zs[0]
	for z in zs:
		if absf(float(z["h"])) < absf(float(mejor["h"])):
			mejor = z
	if absf(float(mejor["h"])) <= 0.05:
		return null
	return float(mejor["h"])


## Zonas de la escalera de un nivel en p (alturas relativas al NPT del nivel): {h, z} con z P franja, 1 tramo 1, D
## descanso, 2 tramo 2. Incluye los vuelos de abajo que llegan a la caja (descanso y tramo 2), relativos a este nivel.
static func zonas_caja(plan: Dictionary, nivel: String, p: Vector2, E: String) -> Array:
	var out: Array = []
	var i := LEVELS.find(nivel)
	var ab_e: Array = []
	for ab in plan["abiertos"]:
		if ab["a"] == E:
			ab_e.append(ab)
	if plan["vuelos"].has(nivel):
		var V: Dictionary = plan["vuelos"][nivel]
		out.append_array(_zonas_vuelo(V, p, ab_e, plan["verts"][E]))
	if i >= 1 and plan["vuelos"].has(LEVELS[i - 1]):
		var Vb: Dictionary = plan["vuelos"][LEVELS[i - 1]]
		var a_b = en_caja(Vb["fl"], p, 0.12)
		for z in _d_y_2(Vb, p, a_b):
			out.append({"h": float(z["h"]) - float(Vb["rise"]), "z": z["z"]})
	if nivel == "N4" and not plan["vuelos"].has("N4") and plan["vuelos"].has("N3"):
		var fb: Dictionary = plan["vuelos"]["N3"]["fu"]
		var a = en_caja(fb, p, 0.12)
		if a != null and a["s"] >= 0.0 and a["s"] <= fb["W"] and (a["s"] <= fb["FR"] or a["n"] <= -GAP_M / 2.0):
			out.append({"h": 0.0, "z": "P"})
	return out


static func _zonas_vuelo(V: Dictionary, p: Vector2, ab_e: Array, e_verts: Array) -> Array:
	var out: Array = []
	var fl: Dictionary = V["fl"]
	var h2: float = V["h2"]
	var W: float = fl["W"]
	var cerca := (V["puerta"] != null and p.distance_to(V["puerta"]) <= PUERTA_RADIO_M) or _junto_borde(ab_e, p)
	var a = en_caja(fl, p, 0.12)
	if a != null and (a["s"] >= 0.0 or cerca) and (_lat(fl, a["n"]) or cerca) and a["s"] <= W:
		if a["s"] <= fl["FR"]:
			out.append({"h": 0.0, "z": "P"})
		elif a["n"] <= -GAP_M / 2.0:
			out.append({"h": h2 * (a["s"] - fl["FR"]) / (W - fl["FR"]), "z": "1"})
	if V["rest_plano"] and en_caja(fl, p, 0.0) == null and Geo.dentro(e_verts, p) \
			and (Geo.dist_borde(e_verts, p) >= LATERAL_M or cerca):
		out.append({"h": 0.0, "z": "P"})
	out.append_array(_d_y_2(V, p, a))
	return out


## Descanso (D) y tramo 2 (2) de un vuelo; h relativo al NPT de su nivel de abajo.
static func _d_y_2(V: Dictionary, p: Vector2, a) -> Array:
	var out: Array = []
	var fl: Dictionary = V["fl"]
	var fu: Dictionary = V["fu"]
	var h2: float = V["h2"]
	var W: float = fl["W"]
	var en_d := Geo.dentro(V["desc_verts"], p) or Geo.dist_borde(V["desc_verts"], p) <= 0.15
	if not en_d and float(V["puente"]) > 0.0:
		var b = en_caja(fl, p, float(V["puente"]) + 0.15)
		en_d = b != null and b["s"] >= W and b["n"] <= -GAP_M / 2.0 and _lat(fl, b["n"]) \
			and Geo.dist_borde(V["desc_verts"], p) <= float(V["puente"]) + 0.15
	var c = en_caja(fu, p, 0.15)
	var en_t2: bool = c != null and c["s"] >= fu["FR"] and c["n"] >= GAP_M / 2.0 and _lat(fu, c["n"])
	var en_t1: bool = a != null and a["s"] > fl["FR"] and a["s"] < W - 0.02 and a["n"] <= -GAP_M / 2.0
	if en_d and not en_t1 and not (en_t2 and c["s"] < float(fu["W"]) - 0.02):
		out.append({"h": h2, "z": "D"})
	if en_t2:
		var t := minf(1.0, (c["s"] - float(fu["FR"])) / (float(fu["W"]) - float(fu["FR"])))
		out.append({"h": float(V["rise"]) - h2 * t, "z": "2"})
	return out


static func _junto_borde(ab_e: Array, p: Vector2) -> bool:
	for ab in ab_e:
		if Geo.dist_seg(p, ab["p"], ab["q"]) <= ABIERTO_TOL_M:
			return true
	return false


static func _lat(M: Dictionary, n: float) -> bool:
	return absf(n) <= float(M["H"]) / 2.0 - LATERAL_M


static func _fachada(contorno: Array, p: Vector2, q: Vector2) -> bool:
	if contorno.is_empty():
		return false
	return Geo.dist_borde(contorno, p) <= 0.35 and Geo.dist_borde(contorno, q) <= 0.35


static func _puerta_hall(e: Dictionary) -> Variant:
	var puertas: Array = e.get("puertas", [])
	for p in puertas:
		if String(p["hacia"]).ends_with("-HALL"):
			return p["centro_m"]
	for p in puertas:
		if p["hacia"] != "EXTERIOR":
			return p["centro_m"]
	return null


static func _medio(plan: Dictionary, nivel: String) -> float:
	var i := LEVELS.find(nivel)
	if i <= 0:
		return 0.0
	var npt: Dictionary = plan["npt"]
	return (float(npt[nivel]) - float(npt[LEVELS[i - 1]])) / 2.0


## Caja de escalera del nivel: N1..N3 su fl, N4 la de la escalera N3->N4; SS usa la caja de N1 (ver planear).
static func _caja_de(plan: Dictionary, nivel: String) -> Dictionary:
	if plan["vuelos"].has(nivel):
		return plan["vuelos"][nivel]["fl"]
	var i := LEVELS.find(nivel)
	if i >= 1 and plan["vuelos"].has(LEVELS[i - 1]):
		return plan["vuelos"][LEVELS[i - 1]]["fu"]
	return {}


# ---------- piezas 3D ----------

static func _mundo(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, -p.y)


static func _mundo_poli(poli: Array, y: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for v in poli:
		out.append(_mundo(v, y))
	return out


## Descanso recortado al borde este de las dos cajas que conecta (L y U): la parte dentro de una caja queda bajo su tramo.
static func _desc_recortado(dv: Array, fl: Dictionary, fu: Dictionary) -> Array:
	var poli := _recortar_este(dv, fl, float(fl["W"]))
	if poli.size() < 3:
		poli = dv
	var poli_u := _recortar_este(poli, fu, float(fu["W"]))
	return poli_u if poli_u.size() >= 3 else poli


## Parte de un polígono convexo que queda al este (s >= s_min) del eje de la caja F (recorte de Sutherland-Hodgman).
static func _recortar_este(poli: Array, F: Dictionary, s_min: float) -> Array:
	var out: Array = []
	var n := poli.size()
	for i in n:
		var a: Vector2 = poli[i]
		var b: Vector2 = poli[(i + 1) % n]
		var sa: float = (a - F["c"]).dot(F["u"]) - (s_min + F["s0"])
		var sb: float = (b - F["c"]).dot(F["u"]) - (s_min + F["s0"])
		if sa >= 0.0:
			out.append(a)
		if (sa >= 0.0) != (sb >= 0.0):
			var t := sa / (sa - sb)
			out.append(a + (b - a) * t)
	return out


## Llano de un tramo: su grosor es el de la rampa (ESPESOR_RAMPA_M), para que la cara de su borde no quede al descubierto
## bajo la superficie de la rampa (un escalón de 0.15 m a la altura del pie frena al cuerpo).
static func _llano(F: Dictionary, s0: float, s1: float, n0: float, n1: float, y: float, nombre: String) -> Dictionary:
	var suelo := _suelo_caja(F, s0, s1, n0, n1, y, nombre)
	suelo["espesor"] = ESPESOR_RAMPA_M
	return suelo


static func _suelo_caja(F: Dictionary, s0: float, s1: float, n0: float, n1: float, y: float, nombre: String) -> Dictionary:
	var pts := PackedVector3Array([
		_mundo(deca(F, s0, n0), y), _mundo(deca(F, s1, n0), y),
		_mundo(deca(F, s1, n1), y), _mundo(deca(F, s0, n1), y)])
	return {"nombre": nombre, "puntos": pts, "espesor": ESPESOR_SUELO_M}


## Tramo de escalera sobre la caja F entre s0 y s1 (líneas n0..n1). La superficie es lineal: hA en s0 y hB en s1 (sobre el
## NPT nL). Los escalones son CONTRAPASOS tramos de la misma longitud; el paso k se apoya en la altura de la superficie en su
## punto medio, así cada contrapaso mide (hB - hA) / CONTRAPASOS = 0.175 m exactos (tramo 1: hA 0, hB h2; tramo 2: hA rise,
## hB h2).
static func _tramo(F: Dictionary, s0: float, s1: float, n0: float, n1: float, nL: float, hA: float, hB: float,
		nombre: String) -> Dictionary:
	var pts := PackedVector3Array([
		_mundo(deca(F, s0, n0), nL + hA), _mundo(deca(F, s1, n0), nL + hB),
		_mundo(deca(F, s1, n1), nL + hB), _mundo(deca(F, s0, n1), nL + hA)])
	var tread := (s1 - s0) / float(CONTRAPASOS)
	var rumbo := atan2(float(F["u"].y), float(F["u"].x))
	var pasos: Array = []
	for k in CONTRAPASOS:
		var sa := s0 + k * tread
		var sm := sa + tread / 2.0
		var top := hA + (hB - hA) * (sm - s0) / (s1 - s0)
		var cp := deca(F, sm, (n0 + n1) / 2.0)
		pasos.append({"xf": Transform3D(Basis(Vector3.UP, rumbo), Vector3(cp.x, nL + top / 2.0, -cp.y)),
			"tam": Vector3(tread, top, n1 - n0), "alto": top})
	return {"nombre": nombre, "puntos": pts, "espesor": ESPESOR_RAMPA_M, "pasos": pasos}


static func _pieza_muro(a: Vector2, b: Vector2, grosor: float, alto: float, base: float, nivel: String, tipo: String) -> Dictionary:
	var L := a.distance_to(b)
	var u := (b - a) / maxf(L, 1e-9)
	return {"a": a, "b": b, "eje_a": a, "eje_b": b, "centro": (a + b) / 2.0, "largo": L, "espesor": grosor,
		"altura": alto, "base": base, "angulo": atan2(u.y, u.x), "interior": true, "salas": [], "nivel": nivel, "tipo": tipo}


## Pieza de pared (baranda o pasamanos) entre a y b, para otros constructores (building_builder.gd).
static func pared(a: Vector2, b: Vector2, grosor: float, alto: float, base: float, nivel: String, nombre: String, tipo: String) -> Dictionary:
	return _pieza_pared(a, b, grosor, alto, base, nivel, nombre, tipo)


static func _pieza_pared(a: Vector2, b: Vector2, grosor: float, alto: float, base: float, nivel: String, nombre: String, tipo: String) -> Dictionary:
	var pieza := _pieza_muro(a, b, grosor, alto, base, nivel, tipo)
	pieza["nombre"] = nombre
	pieza["salas"] = []
	return pieza
