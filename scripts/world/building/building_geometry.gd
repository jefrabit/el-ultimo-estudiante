extends RefCounted
## Geometría plana del edificio real (metros; x = Este, y = Norte). Port de las funciones auxiliares de
## docs/edificio/visor/plantilla.html: dist, distSeg, dentro, distBorde, unitario, sonGemelas, marco, tv, enPlano,
## tramoComun, quitarEspigas, areaFirmada, poligonoValido, interseccionSeg, repararPoligono, proyectarEnSeg, envolvente.
## Sin estado: todas las funciones son estáticas y operan sobre Array de Vector2 (polígonos antihorarios).

## Dos aristas son la misma pared si son paralelas (<= 8°) y cada punto medio está a <= MURO_TOL_GEMELA del otro (visor).
const MURO_TOL_GEMELA := 0.3


static func dist(a: Vector2, b: Vector2) -> float:
	return a.distance_to(b)


static func aristas(v: Array) -> Array:
	var out: Array = []
	for i in v.size():
		out.append([v[i], v[(i + 1) % v.size()]])
	return out


static func dist_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var d := b - a
	var l2 := d.length_squared()
	var t := 0.0
	if l2 > 0.0:
		t = clampf((p - a).dot(d) / l2, 0.0, 1.0)
	return p.distance_to(a + d * t)


## Ray casting (regla par-impar), igual que `dentro` del visor.
static func dentro(v: Array, p: Vector2) -> bool:
	var c := false
	var j := v.size() - 1
	for i in v.size():
		var xi: float = v[i].x
		var yi: float = v[i].y
		var xj: float = v[j].x
		var yj: float = v[j].y
		if (yi > p.y) != (yj > p.y) and p.x < (xj - xi) * (p.y - yi) / (yj - yi) + xi:
			c = not c
		j = i
	return c


static func dist_borde(v: Array, p: Vector2) -> float:
	var m := INF
	for e in aristas(v):
		m = minf(m, dist_seg(p, e[0], e[1]))
	return m


static func unitario(a: Vector2, b: Vector2) -> Vector2:
	var L := a.distance_to(b)
	if L == 0.0:
		L = 1.0
	return (b - a) / L


static func son_gemelas(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> bool:
	var u := unitario(a, b)
	var v := unitario(c, d)
	if absf(u.x * v.y - u.y * v.x) > sin(deg_to_rad(8.0)):
		return false
	var m1 := (a + b) * 0.5
	var m2 := (c + d) * 0.5
	return dist_seg(m1, c, d) <= MURO_TOL_GEMELA and dist_seg(m2, a, b) <= MURO_TOL_GEMELA


## Marco principal de un polígono: centro, eje largo u y perpendicular w (PCA, como `marco` del visor).
static func marco(v: Array) -> Dictionary:
	var n := v.size()
	var mx := 0.0
	var my := 0.0
	for p in v:
		mx += p.x
		my += p.y
	mx /= n
	my /= n
	var sxx := 0.0
	var syy := 0.0
	var sxy := 0.0
	for p in v:
		var dx: float = p.x - mx
		var dy: float = p.y - my
		sxx += dx * dx
		syy += dy * dy
		sxy += dx * dy
	var th := 0.5 * atan2(2.0 * sxy, sxx - syy)
	var u := Vector2(cos(th), sin(th))
	return {"c": Vector2(mx, my), "u": u, "w": Vector2(-u.y, u.x)}


static func tv(m: Dictionary, p: Vector2) -> Vector2:
	var d: Vector2 = p - m["c"]
	return Vector2(d.dot(m["u"]), d.dot(m["w"]))


static func en_plano(m: Dictionary, t: float, v: float) -> Vector2:
	return m["c"] + m["u"] * t + m["w"] * v


## Parte común de dos aristas casi paralelas (<= ~10°) y vecinas (<= 0.45 m); null si mide <= 0.3 m (visor: tramoComun).
static func tramo_comun(a1: Vector2, a2: Vector2, b1: Vector2, b2: Vector2) -> Variant:
	if a1.distance_to(a2) < 1e-6 or b1.distance_to(b2) < 1e-6:
		return null
	var L := a1.distance_to(a2)
	var u := unitario(a1, a2)
	var v := unitario(b1, b2)
	var w := Vector2(-u.y, u.x)
	if absf(u.x * v.y - u.y * v.x) > 0.17:
		return null
	if absf((b1 - a1).dot(w)) > 0.45 or absf((b2 - a1).dot(w)) > 0.45:
		return null
	var t1 := (b1 - a1).dot(u)
	var t2 := (b2 - a1).dot(u)
	var lo := maxf(0.0, minf(t1, t2))
	var hi := minf(L, maxf(t1, t2))
	if hi - lo > 0.3:
		return [a1 + u * lo, a1 + u * hi]
	return null


## Quita vértices repetidos y puntas de ida y vuelta (visor: quitarEspigas).
static func quitar_espigas(v0: Array) -> Array:
	var v: Array = []
	for q in v0:
		v.append(Vector2(q.x, q.y))
	var cambio := true
	while cambio and v.size() > 3:
		cambio = false
		var n := v.size()
		for i in n:
			var a: Vector2 = v[(i - 1 + n) % n]
			var b: Vector2 = v[i]
			var c: Vector2 = v[(i + 1) % n]
			var ab := b - a
			var bc := c - b
			var lab := ab.length()
			var lbc := bc.length()
			var vuelta := absf(ab.x * bc.y - ab.y * bc.x) <= 0.17 * lab * lbc and ab.dot(bc) < 0.0
			if lab < 0.035 or vuelta:
				v.remove_at(i)
				cambio = true
				break
	return v


static func area_firmada(v: Array) -> float:
	var s := 0.0
	for i in v.size():
		var p: Vector2 = v[i]
		var q: Vector2 = v[(i + 1) % v.size()]
		s += p.x * q.y - q.x * p.y
	return s / 2.0


static func poligono_valido(v: Array) -> bool:
	if v.size() < 3 or area_firmada(v) <= 1e-3:
		return false
	var n := v.size()
	for i in n:
		for j in range(i + 2, n):
			if i == 0 and j == n - 1:
				continue
			if interseccion_seg(v[i], v[(i + 1) % n], v[j], v[(j + 1) % n]) != null:
				return false
	return true


## Punto de cruce de dos segmentos (estrictamente interior a ambos), o null (visor: interseccionSeg).
static func interseccion_seg(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> Variant:
	var r := b - a
	var s2 := d - c
	var den := r.x * s2.y - r.y * s2.x
	if absf(den) < 1e-12:
		return null
	var t := ((c.x - a.x) * s2.y - (c.y - a.y) * s2.x) / den
	var u := ((c.x - a.x) * r.y - (c.y - a.y) * r.x) / den
	if t > 1e-9 and t < 1.0 - 1e-9 and u > 1e-9 and u < 1.0 - 1e-9:
		return a + r * t
	return null


## Corta los lazos de un polígono que se cruza consigo mismo; null si no se puede (visor: repararPoligono).
static func reparar_poligono(v0: Array) -> Variant:
	var v: Array = []
	for q in v0:
		v.append(Vector2(q.x, q.y))
	for _it in 30:
		var n := v.size()
		if n < 3:
			return null
		var cruce: Variant = null
		for i in n:
			if cruce != null:
				break
			for j in range(i + 2, n):
				if i == 0 and j == n - 1:
					continue
				var xc: Variant = interseccion_seg(v[i], v[(i + 1) % n], v[j], v[(j + 1) % n])
				if xc != null:
					cruce = {"i": i, "j": j, "x": xc}
					break
		if cruce == null:
			return v if area_firmada(v) > 1e-3 else null
		var i: int = cruce["i"]
		var j: int = cruce["j"]
		var x_cruce: Vector2 = cruce["x"]
		var sin_lazo: Array = v.slice(0, i + 1)
		sin_lazo.append(x_cruce)
		sin_lazo.append_array(v.slice(j + 1))
		var lazo: Array = [x_cruce]
		lazo.append_array(v.slice(i + 1, j + 1))
		v = sin_lazo if area_firmada(sin_lazo) >= area_firmada(lazo) else lazo
	return null


## Proyección de p sobre el segmento a-b: {q, t} con t en [0, 1] (visor: proyectarEnSeg).
static func proyectar_en_seg(p: Vector2, a: Vector2, b: Vector2) -> Dictionary:
	var ex := b.x - a.x
	var ey := b.y - a.y
	var l2 := ex * ex + ey * ey
	var t := 0.0
	if l2 != 0.0:
		t = clampf(((p.x - a.x) * ex + (p.y - a.y) * ey) / l2, 0.0, 1.0)
	return {"q": Vector2(a.x + t * ex, a.y + t * ey), "t": t}


## Casco convexo (cadena monótona), igual que `envolvente` del visor (huecos de losa).
static func envolvente(pts: Array) -> Array:
	var p: Array = pts.duplicate()
	p.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var lo: Array = []
	var hi: Array = []
	for q in p:
		while lo.size() >= 2 and _cr(lo[lo.size() - 2], lo[lo.size() - 1], q) <= 0.0:
			lo.pop_back()
		lo.append(q)
	p.reverse()
	for q in p:
		while hi.size() >= 2 and _cr(hi[hi.size() - 2], hi[hi.size() - 1], q) <= 0.0:
			hi.pop_back()
		hi.append(q)
	var out: Array = lo.slice(0, lo.size() - 1)
	out.append_array(hi.slice(0, hi.size() - 1))
	return out


static func _cr(o: Vector2, a: Vector2, b: Vector2) -> float:
	return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
