extends RefCounted
## Regularización de la planta y parches manuales del visor (port de docs/edificio/visor/plantilla.html):
##   regularizarNivel (:451): juntar esquinas casi coincidentes, cerrar rincones en T, pegar esquinas sueltas,
##   reparar polígonos cruzados, vestíbulo de puerta en esquina (2c) y reproyección de puertas al muro común (3).
##   abrirSalaAlHall (:676), reubicarEntradaR01 (:721) y entradaAscensoresOeste (:745).
## Opera sobre los recintos de data.recintos (Dictionary con "vertices": Array[Vector2] y "puertas": Array).
## Los recintos se modifican en sitio; `rep` recoge lo que el visor registra (REGULARIZACION) para el informe.

const Geo := preload("res://scripts/world/building/building_geometry.gd")

const SNAP_M := 0.45           ## juntar esquinas de recintos distintos a menos de esto (m)
const SNAP_PUERTA := 0.60      ## entre recintos unidos por una puerta
const PUERTA_TRASLADO_M := 2.0 ## una puerta interior va al muro común aunque el dato la dibuje hasta esto
const VESTIBULO_M := 1.0
const EXTERIOR := "EXTERIOR"
const EXTENSION_HALL_M := 0.60 ## N2-P16 (modelo): 0.57 m del centro de la puerta al extremo sur del hall
const ANCHO_HALL_M := 1.50     ## franja de R05 que pasa al hall (1 m de la puerta + holgura 0.30 m)
const ENTRADA_R01_M := 0.5     ## distancia del extremo norte del muro oeste de SS-R01 (la entrada de la escalera)


## Ancla (visor: anclaRegular): cajas de escalera y descansos no se mueven. DESCANSO_ESCALERA = {SS: N1-R03}.
static func ancla(codigo: String) -> bool:
	return codigo.ends_with("-ESCALERA") or codigo.ends_with("-DESCANSO") or codigo == "N1-R03"


static func regularizar_nivel(todos: Array, nivel: String, rep: Dictionary) -> void:
	var rs: Array = []
	for r in todos:
		if r["nivel"] == nivel:
			rs.append(r)
	var n := rs.size()
	var originales: Array = []
	for r in rs:
		originales.append(r["vertices"].duplicate())
		r["vertices"] = r["vertices"].duplicate()
	# Pares de recintos unidos por una puerta (no EXTERIOR), en ambos sentidos.
	var unidas := {}
	for r in rs:
		for p in r["puertas"]:
			if p["hacia"] != EXTERIOR:
				unidas[r["codigo"] + "|" + p["hacia"]] = true
				unidas[p["hacia"] + "|" + r["codigo"]] = true
	var radios: Array = []
	for i in n:
		var fila: Array = []
		for j in n:
			var union: bool = unidas.has(rs[i]["codigo"] + "|" + rs[j]["codigo"])
			var ambas_anclas: bool = ancla(rs[i]["codigo"]) and ancla(rs[j]["codigo"])
			fila.append(SNAP_PUERTA if (union and not ambas_anclas) else SNAP_M)
		radios.append(fila)
	for _pasada in 3:
		_juntar_esquinas(rs, radios)
		_cerrar_t(rs, radios)
		_cerrar_t_anclas(rs, radios)
	_juntar_esquinas(rs, radios)
	_pegar_esquinas_sueltas(rs, radios)
	_cerrar_t(rs, radios)
	for k in n:
		var r: Dictionary = rs[k]
		r["vertices"] = Geo.quitar_espigas(r["vertices"])
		if not Geo.poligono_valido(r["vertices"]):
			var rp: Variant = Geo.reparar_poligono(r["vertices"])
			var arreglado: Variant = Geo.quitar_espigas(rp) if rp != null else null
			if arreglado != null and Geo.poligono_valido(arreglado):
				r["vertices"] = arreglado
				rep["reparados"].append(r["codigo"])
			else:
				r["vertices"] = originales[k]  # inválido: vuelve a la forma del dato
				rep["revertidos"].append(r["codigo"])
	_puertas_en_esquina(rs, rep)
	_reproyectar_puertas(rs, rep)


## (1) esquinas casi coincidentes de recintos distintos -> su centroide (o el del ancla).
static func _juntar_esquinas(rs: Array, radios: Array) -> void:
	var V: Array = []
	for ri in rs.size():
		var vs: Array = rs[ri]["vertices"]
		for vi in vs.size():
			V.append({"ri": ri, "vi": vi, "p": vs[vi]})
	var usado: Array = []
	usado.resize(V.size())
	usado.fill(false)
	for i in V.size():
		if usado[i]:
			continue
		var g: Array = [i]
		usado[i] = true
		for j in range(i + 1, V.size()):
			if usado[j] or _tiene_recinto(g, V, V[j]["ri"]):
				continue
			if V[i]["p"].distance_to(V[j]["p"]) < radios[V[i]["ri"]][V[j]["ri"]]:
				g.append(j)
				usado[j] = true
		if g.size() < 2:
			continue
		var base: Array = []
		for k in g:
			if ancla(rs[V[k]["ri"]]["codigo"]):
				base.append(k)
		if base.is_empty():
			base = g
		var c := Vector2.ZERO
		for k in base:
			c += V[k]["p"]
		c /= float(base.size())
		for k in g:
			rs[V[k]["ri"]]["vertices"][V[k]["vi"]] = c


static func _tiene_recinto(g: Array, V: Array, ri: int) -> bool:
	for k in g:
		if V[k]["ri"] == ri:
			return true
	return false


## (2) rincones en T: el vértice pasa al borde del otro recinto y se inserta en ese borde.
static func _cerrar_t(rs: Array, radios: Array) -> void:
	for ri in rs.size():
		var r: Dictionary = rs[ri]
		if ancla(r["codigo"]):
			continue
		var n0: int = r["vertices"].size()
		for vi in n0:
			var v: Vector2 = r["vertices"][vi]
			var mejor: Variant = null
			for oi in rs.size():
				if oi == ri:
					continue
				var ov: Array = rs[oi]["vertices"]
				for k in ov.size():
					var pr: Dictionary = Geo.proyectar_en_seg(v, ov[k], ov[(k + 1) % ov.size()])
					if pr["t"] <= 0.02 or pr["t"] >= 0.98:
						continue
					var dd: float = v.distance_to(pr["q"])
					if dd < radios[ri][oi] and (mejor == null or dd < mejor["dd"]):
						mejor = {"dd": dd, "q": pr["q"], "oi": oi, "k": k}
			if mejor == null:
				continue
			# Se mueve el grupo entero de esquinas que ya coinciden con v (si alguna es de un ancla, no se mueve).
			var juntas := _coincidentes(rs, v, mejor["oi"])
			var bloquea := false
			for par in juntas:
				if ancla(rs[par[0]]["codigo"]):
					bloquea = true
			if bloquea:
				continue
			var q: Vector2 = mejor["q"]
			for par in juntas:
				rs[par[0]]["vertices"][par[1]] = q
			rs[mejor["oi"]]["vertices"].insert(mejor["k"] + 1, q)


static func _coincidentes(rs: Array, v: Vector2, excluir: int) -> Array:
	var out: Array = []
	for xi in rs.size():
		if xi == excluir:
			continue
		var vs: Array = rs[xi]["vertices"]
		for xk in vs.size():
			if vs[xk].distance_to(v) < 1e-6:
				out.append([xi, xk])
	return out


## (2b) esquinas de un ancla junto al interior de un borde de otro recinto: se insertan en ese borde (no se mueven).
static func _cerrar_t_anclas(rs: Array, radios: Array) -> void:
	for ai in rs.size():
		if not ancla(rs[ai]["codigo"]):
			continue
		var vs: Array = rs[ai]["vertices"].duplicate()
		for v in vs:
			var mejor: Variant = null
			for oi in rs.size():
				if oi == ai or ancla(rs[oi]["codigo"]):
					continue
				var ov: Array = rs[oi]["vertices"]
				var coincide := false
				for x in ov:
					if x.distance_to(v) < 1e-6:
						coincide = true
				if coincide:
					continue
				for k in ov.size():
					var pr: Dictionary = Geo.proyectar_en_seg(v, ov[k], ov[(k + 1) % ov.size()])
					if pr["t"] <= 0.02 or pr["t"] >= 0.98:
						continue
					var dd: float = v.distance_to(pr["q"])
					if dd < radios[ai][oi] and (mejor == null or dd < mejor["dd"]):
						mejor = {"dd": dd, "oi": oi, "k": k}
			if mejor != null:
				rs[mejor["oi"]]["vertices"].insert(mejor["k"] + 1, v)


## (4) esquinas sueltas: una esquina a menos de SNAP de una esquina de otro recinto (fuera de su borde) se lleva a ella.
static func _pegar_esquinas_sueltas(rs: Array, radios: Array) -> void:
	for ri in rs.size():
		var n0: int = rs[ri]["vertices"].size()
		for vi in n0:
			var v: Vector2 = rs[ri]["vertices"][vi]
			var mejor: Variant = null
			for oi in rs.size():
				if oi == ri or _en_borde_de(v, rs[oi]):
					continue
				for w in rs[oi]["vertices"]:
					var dd: float = v.distance_to(w)
					if dd > 0.02 and dd < radios[ri][oi] and (mejor == null or dd < mejor["dd"]):
						mejor = {"dd": dd, "w": w}
			if mejor == null:
				continue
			var juntas: Array = []
			for xi in rs.size():
				var vs: Array = rs[xi]["vertices"]
				for xk in vs.size():
					if vs[xk].distance_to(v) < 1e-6:
						juntas.append([xi, xk])
			var bloquea := false
			for par in juntas:
				if ancla(rs[par[0]]["codigo"]) and _esquina_real(rs[par[0]]["vertices"], par[1]):
					bloquea = true
			if bloquea:
				continue
			var destino: Vector2 = mejor["w"]
			for par in juntas:
				rs[par[0]]["vertices"][par[1]] = destino


static func _en_borde_de(q: Vector2, r: Dictionary) -> bool:
	for e in Geo.aristas(r["vertices"]):
		if Geo.dist_seg(q, e[0], e[1]) <= 0.02:
			return true
	return false


static func _esquina_real(v: Array, i: int) -> bool:
	var n := v.size()
	var a: Vector2 = v[(i - 1 + n) % n]
	var b: Vector2 = v[i]
	var c: Vector2 = v[(i + 1) % n]
	var cruz := (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x)
	return absf(cruz) > 1e-3 * a.distance_to(b) * b.distance_to(c)


## (2c) puertas en esquina: se recorta de C un vestíbulo junto a J y la puerta pasa al muro lejos-cerca (Supuesto del visor).
static func _puertas_en_esquina(rs: Array, rep: Dictionary) -> void:
	var vistas := {}
	for r in rs:
		for pu in r["puertas"]:
			if pu["hacia"] == EXTERIOR or vistas.has(pu["id"]):
				continue
			vistas[pu["id"]] = true
			var X: Variant = _buscar(rs, pu["hacia"])
			var ancho: float = pu["ancho_m"]
			var p0: Vector2 = pu["centro_m"]
			if X == null or _comparten(r, X) >= ancho:
				continue
			var cerca: Dictionary = r if Geo.dist_borde(r["vertices"], p0) <= Geo.dist_borde(X["vertices"], p0) else X
			var lejos: Dictionary = X if cerca["codigo"] == r["codigo"] else r
			if Geo.dist_borde(cerca["vertices"], p0) > 0.2 or Geo.dist_borde(lejos["vertices"], p0) > 0.8:
				continue
			var J: Variant = null
			for v in lejos["vertices"]:
				if _idx(cerca, v) >= 0 and v.distance_to(p0) <= 0.8 and (J == null or v.distance_to(p0) < J.distance_to(p0)):
					J = v
			if J == null:
				continue
			J = Vector2(J.x, J.y)
			var C: Variant = null
			for x in rs:
				if x["codigo"] != cerca["codigo"] and x["codigo"] != lejos["codigo"] and not ancla(x["codigo"]) \
						and Geo.dist_borde(x["vertices"], p0) <= 0.2 and _idx(x, J) >= 0:
					C = x
					break
			if C == null:
				continue
			var nC: int = C["vertices"].size()
			var jc := _idx(C, J)
			var prev: Vector2 = C["vertices"][(jc - 1 + nC) % nC]
			var next: Vector2 = C["vertices"][(jc + 1) % nC]
			var sobre_next: bool = Geo.dist_seg(p0, J, next) <= 0.2
			var sobre_prev: bool = Geo.dist_seg(p0, J, prev) <= 0.2
			if sobre_next == sobre_prev:
				continue
			var Kc: Vector2 = next if sobre_next else prev
			var Kl: Vector2 = prev if sobre_next else next
			var u := Geo.unitario(J, Kc)
			var v2 := Geo.unitario(J, Kl)
			var d := maxf(VESTIBULO_M, ancho + 0.2)
			var w := VESTIBULO_M
			if d > J.distance_to(Kc) - 0.3 or w > J.distance_to(Kl) - 0.3:
				continue
			var P: Vector2 = J + u * d
			var R: Vector2 = J + v2 * w
			var Q: Vector2 = P + v2 * w
			var reemplazo: Array = [R, Q, P] if sobre_next else [P, Q, R]
			var nuevoC := _splice(C["vertices"], jc, 1, reemplazo)
			var jl := _idx(lejos, J)
			var lado := _vecino_en(lejos, jl, v2, w + 0.05)
			var jk := _idx(cerca, J)
			var ladoK := _vecino_en(cerca, jk, u, d + 0.05)
			if lado == "" or ladoK == "":
				continue
			var nuevoL: Array
			if lado == "prev":
				nuevoL = _splice(lejos["vertices"], jl, 0, [R, Q, P])
			else:
				nuevoL = _splice(lejos["vertices"], jl + 1, 0, [P, Q, R])
			var nuevoK: Array
			if ladoK == "next":
				nuevoK = _splice(cerca["vertices"], jk + 1, 0, [P])
			else:
				nuevoK = _splice(cerca["vertices"], jk, 0, [P])
			if not (Geo.poligono_valido(nuevoC) and Geo.poligono_valido(nuevoL) and Geo.poligono_valido(nuevoK)):
				rep["vestibulos_rechazados"].append(pu["id"])
				continue
			C["vertices"] = nuevoC
			lejos["vertices"] = nuevoL
			cerca["vertices"] = nuevoK
			var t0: float = (p0 - J).dot(u)
			var tc := clampf(t0, ancho / 2.0 + 0.05, d - ancho / 2.0 - 0.05)
			var c: Vector2 = J + u * tc
			for x in [r, X]:
				for q in x["puertas"]:
					if q["id"] == pu["id"]:
						q["centro_m"] = c
			rep["vestibulos"].append({"puerta": pu["id"], "recinto": lejos["codigo"], "hacia": cerca["codigo"], "recorte_de": C["codigo"]})


## (3) puertas: el centro pasa al borde común (interior) o al borde más cercano (exterior); mismo id -> mismo centro.
static func _reproyectar_puertas(rs: Array, rep: Dictionary) -> void:
	var info := {}
	for r in rs:
		for p in r["puertas"]:
			if not info.has(p["id"]):
				info[p["id"]] = {"p0": p["centro_m"], "salas": {}, "c": null}
			info[p["id"]]["salas"][r["codigo"]] = true
			if p["hacia"] != EXTERIOR:
				info[p["id"]]["salas"][p["hacia"]] = true
	for id in info:
		var it: Dictionary = info[id]
		var salas: Array = []
		for c in it["salas"].keys():
			var s: Variant = _buscar(rs, c)
			if s != null:
				salas.append(s)
		var p0: Vector2 = it["p0"]
		var mejor: Variant = null
		if salas.size() >= 2:
			for e1 in Geo.aristas(salas[0]["vertices"]):
				for e2 in Geo.aristas(salas[1]["vertices"]):
					var tc: Variant = Geo.tramo_comun(e1[0], e1[1], e2[0], e2[1])
					if tc == null:
						continue
					var q: Vector2 = Geo.proyectar_en_seg(p0, tc[0], tc[1])["q"]
					var dd := p0.distance_to(q)
					if mejor == null or dd < mejor["dd"]:
						mejor = {"dd": dd, "q": q}
		elif salas.size() == 1:
			for e in Geo.aristas(salas[0]["vertices"]):
				var q2: Vector2 = Geo.proyectar_en_seg(p0, e[0], e[1])["q"]
				var dd2 := p0.distance_to(q2)
				if mejor == null or dd2 < mejor["dd"]:
					mejor = {"dd": dd2, "q": q2}
		var tope: float = PUERTA_TRASLADO_M if salas.size() >= 2 else 0.8
		if mejor != null and mejor["dd"] <= tope:
			it["c"] = mejor["q"]
			if mejor["dd"] > 0.8:
				rep["puertas_trasladadas"].append({"id": id, "m": snappedf(mejor["dd"], 0.01)})
	for r in rs:
		for p in r["puertas"]:
			var it: Dictionary = info[p["id"]]
			if it["c"] != null:
				p["centro_m"] = it["c"]


## Sala de trabajo abierta al hall (visor: abrirSalaAlHall). cfg: {puerta, desde, modelo}.
static func abrir_sala_al_hall(todos: Array, nivel: String, cfg: Dictionary, rep: Dictionary) -> bool:
	var H: Variant = _buscar(todos, nivel + "-HALL")
	var R: Variant = _buscar(todos, cfg["desde"])
	var S: Variant = null
	for r in todos:
		if r["nivel"] == nivel and r["codigo"] != cfg["desde"] and _tiene_puerta(r, cfg["puerta"]):
			S = r
			break
	var pu: Variant = _puerta_de(S, cfg["puerta"]) if S != null else null
	if H == null or R == null or pu == null:
		return false
	var n: int = R["vertices"].size()
	var iB := -1
	for i in n:
		if _en_borde(R["vertices"][i], H) and _en_borde(R["vertices"][i], S):
			iB = i
			break
	if iB < 0:
		return false
	var B: Vector2 = R["vertices"][iB]
	var vA: Vector2 = R["vertices"][(iB + 1) % n]
	var vN: Vector2 = R["vertices"][(iB - 1 + n) % n]
	var next_es_N := _en_borde(vA, H) and not _en_borde(vA, S)
	var N: Vector2 = vA if next_es_N else vN
	var A: Vector2 = vN if next_es_N else vA
	var u := Geo.unitario(B, A)
	var nrm0 := Vector2(-u.y, u.x)
	var s := 1.0 if (N - B).dot(nrm0) >= 0.0 else -1.0
	var nrm := nrm0 * s
	var uN := Geo.unitario(B, N)
	var cos_ := uN.dot(nrm)
	var tP: float = (pu["centro_m"] - B).dot(u)
	var W := ANCHO_HALL_M
	var tQ := tP + EXTENSION_HALL_M
	if cos_ < 0.2 or tQ > B.distance_to(A) - 0.3 or W > B.distance_to(N) - 0.3:
		rep["salas_rechazadas"].append(cfg["puerta"])
		return false
	var Q := B + u * tQ
	var Qp := Q + nrm * W
	var tb := W / cos_
	var Bp := B + uN * tb
	var nuevoR: Array
	if next_es_N:
		nuevoR = _splice(R["vertices"], iB, 1, [Q, Qp, Bp])
	else:
		nuevoR = _splice(R["vertices"], iB, 1, [Bp, Qp, Q])
	var iBh := -1
	for i in H["vertices"].size():
		if H["vertices"][i].distance_to(B) < 1e-6:
			iBh = i
			break
	if iBh < 0:
		rep["salas_rechazadas"].append(cfg["puerta"])
		return false
	var nh: int = H["vertices"].size()
	var nuevoH: Array
	if H["vertices"][(iBh + 1) % nh].distance_to(N) < 1e-6:
		nuevoH = _splice(H["vertices"], iBh + 1, 0, [Q, Qp, Bp])
	else:
		nuevoH = _splice(H["vertices"], iBh, 0, [Bp, Qp, Q])
	if not (Geo.poligono_valido(nuevoR) and Geo.poligono_valido(nuevoH)):
		rep["salas_rechazadas"].append(cfg["puerta"])
		return false
	R["vertices"] = nuevoR
	H["vertices"] = nuevoH
	var nota := "Supuesto: %s une la sala de trabajo y el hall, como %s en N2 (decisión del usuario). La lámina la dibuja a %s; el visor amplía el hall %.2f m por el borde de la sala y le pasa una franja de %.2f m de %s." % [cfg["puerta"], cfg["modelo"], cfg["desde"], EXTENSION_HALL_M, W, cfg["desde"]]
	var quitadas: Array = []
	for p in R["puertas"]:
		if p["id"] != cfg["puerta"]:
			quitadas.append(p)
	R["puertas"] = quitadas
	var copia: Dictionary = pu.duplicate()
	copia["hacia"] = S["codigo"]
	copia["nota_visor"] = nota
	H["puertas"].append(copia)
	pu["hacia"] = H["codigo"]
	pu["nota_visor"] = nota
	rep["salas_abiertas"].append({"nivel": nivel, "puerta": cfg["puerta"], "sala": S["codigo"], "hall": H["codigo"], "desde": R["codigo"]})
	return true


## Entrada de la escalera SS-R01 (visor: reubicarEntradaR01): SS-PROP-02 pasa al extremo norte del muro oeste.
static func reubicar_entrada_r01(todos: Array, rep: Dictionary) -> void:
	var r01: Variant = _buscar(todos, "SS-R01")
	if r01 == null:
		return
	var M := Geo.marco(r01["vertices"])
	var q: Array = []
	for v in r01["vertices"]:
		q.append(Geo.tv(M, v))
	var tmin := INF
	var tmax := -INF
	var vmin := INF
	var vmax := -INF
	for p in q:
		tmin = minf(tmin, p.x)
		tmax = maxf(tmax, p.x)
		vmin = minf(vmin, p.y)
		vmax = maxf(vmax, p.y)
	var t_norte := tmax if Geo.en_plano(M, tmax, 0.0).y > Geo.en_plano(M, tmin, 0.0).y else tmin
	var tm := (tmin + tmax) / 2.0
	var v_oeste := vmin if Geo.en_plano(M, tm, vmin).x < Geo.en_plano(M, tm, vmax).x else vmax
	var t_ent := tmax - ENTRADA_R01_M if t_norte == tmax else tmin + ENTRADA_R01_M
	var c := Geo.en_plano(M, t_ent, v_oeste)
	var nuevo := Vector2(roundf(c.x * 100.0) / 100.0, roundf(c.y * 100.0) / 100.0)
	for r in todos:
		for p in r["puertas"]:
			if p["id"] == "SS-PROP-02":
				p["centro_m"] = nuevo
				p["nota_visor"] = "Trasladada por el visor al extremo norte del muro oeste de SS-R01 (entrada de la escalera, flechas de la lámina SS)."
	rep["entrada_r01"] = nuevo


## Entrada de los ascensores hacia el oeste (visor: entradaAscensoresOeste), en SS..N4.
static func entrada_ascensores_oeste(todos: Array, niveles: Array, rep: Dictionary) -> void:
	for code in niveles:
		var asc: Variant = _buscar(todos, code + "-ASCENSOR")
		if asc == null:
			continue
		var v: Array = asc["vertices"]
		var n := v.size()
		var cara: Variant = null
		for i in n:
			var a: Vector2 = v[i]
			var b: Vector2 = v[(i + 1) % n]
			var L := a.distance_to(b)
			if L < 0.6:
				continue
			var nx := (b.y - a.y) / L
			var ny := -(b.x - a.x) / L
			if cara == null or nx < cara["nx"]:
				cara = {"a": a, "b": b, "L": L, "nx": nx, "ny": ny}
		if cara == null or cara["nx"] > -0.7:
			continue
		var centro: Vector2 = (cara["a"] + cara["b"]) / 2.0
		var afuera: Vector2 = centro + Vector2(cara["nx"], cara["ny"]) * 0.6
		var vecino: Variant = null
		for r in todos:
			if r["nivel"] == code and r["codigo"] != asc["codigo"] and Geo.dentro(r["vertices"], afuera):
				vecino = r
				break
		if vecino == null:
			continue
		var ids := {}
		for p in asc["puertas"]:
			if p["hacia"] != EXTERIOR:
				ids[p["id"]] = true
		for r in todos:
			if r["nivel"] == code:
				var quedan: Array = []
				for p in r["puertas"]:
					if not ids.has(p["id"]):
						quedan.append(p)
				r["puertas"] = quedan
		var base := {"id": code + "-ASC-OESTE", "ancho_m": minf(1.0, cara["L"] - 0.3), "tipo": "propuesta", "hojas": 1,
			"centro_m": centro, "supuesto": true,
			"motivo": "Entrada del ascensor hacia el oeste, al hall de la entrada (decisión del usuario); la lámina no dibuja esta puerta."}
		var en_asc := base.duplicate()
		en_asc["hacia"] = vecino["codigo"]
		asc["puertas"].append(en_asc)
		var en_v := base.duplicate()
		en_v["hacia"] = asc["codigo"]
		vecino["puertas"].append(en_v)
		rep["ascensores"].append(code)


# ---- utilidades de recintos ----

static func _buscar(rs: Array, codigo: String) -> Variant:
	for r in rs:
		if r["codigo"] == codigo:
			return r
	return null


static func _tiene_puerta(r: Dictionary, id: String) -> bool:
	return _puerta_de(r, id) != null


static func _puerta_de(r: Variant, id: String) -> Variant:
	if r == null:
		return null
	for p in r["puertas"]:
		if p["id"] == id:
			return p
	return null


static func _en_borde(q: Vector2, X: Dictionary) -> bool:
	return Geo.dist_borde(X["vertices"], q) <= 0.02


static func _idx(r: Dictionary, J: Vector2) -> int:
	var vs: Array = r["vertices"]
	for i in vs.size():
		if vs[i].distance_to(J) < 1e-6:
			return i
	return -1


static func _vecino_en(r: Dictionary, j: int, e: Vector2, minimo: float) -> String:
	var vs: Array = r["vertices"]
	var n := vs.size()
	var J: Vector2 = vs[j]
	var opciones := [[(j + 1) % n, "next"], [(j - 1 + n) % n, "prev"]]
	for op in opciones:
		var K: Vector2 = vs[op[0]]
		var f := Geo.unitario(J, K)
		if f.dot(e) > 0.999 and J.distance_to(K) > minimo:
			return op[1]
	return ""


static func _comparten(A: Dictionary, B: Dictionary) -> float:
	var L := 0.0
	for e1 in Geo.aristas(A["vertices"]):
		for e2 in Geo.aristas(B["vertices"]):
			var tc: Variant = Geo.tramo_comun(e1[0], e1[1], e2[0], e2[1])
			if tc != null:
				L = maxf(L, tc[0].distance_to(tc[1]))
	return L


## Inserta/reemplaza en un Array sin mutar el original: arr[0:i] + items + arr[i+borrar:].
static func _splice(arr: Array, i: int, borrar: int, items: Array) -> Array:
	var out: Array = arr.slice(0, i)
	out.append_array(items)
	out.append_array(arr.slice(i + borrar))
	return out
