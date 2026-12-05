extends RefCounted
## Losas de un nivel (port de losaGeom, docs/edificio/visor/plantilla.html:1380): el contorno del nivel con el hueco de
## escalera (envolvente de los recintos de escalera y descanso) y, como en el visor, los recintos que se salen del contorno
## llevan losa propia. La losa del nivel tiene la cara superior en el NPT y espesor ESPESOR_LOSA_M por debajo.
## El hueco se resta con un puente hueco -> contorno y triangulación; el área de las caras se comprueba contra la esperada.

const Geo := preload("res://scripts/world/building/building_geometry.gd")


## Devuelve {faces: PackedVector3Array, normals: PackedVector3Array, hueco: bool, area: float, area_esperada: float, error: String}.
## `hueco` se usa sólo si toda su envolvente cae dentro del contorno (visor: h.every(dentro(C, v))).
static func construir(contorno: Array, hueco: Array, extras: Array, y_top: float, espesor: float) -> Dictionary:
	var faces := PackedVector3Array()
	var normales := PackedVector3Array()
	var usa_hueco := not hueco.is_empty() and _todos_dentro(contorno, hueco)
	var tris: Variant
	var area_esperada := absf(Geo.area_firmada(contorno))
	if usa_hueco:
		tris = triangulos_con_hueco(contorno, hueco)
		area_esperada -= absf(Geo.area_firmada(hueco))
	else:
		tris = triangulos(contorno)
	if tris == null:
		return {"faces": faces, "normals": normales, "hueco": usa_hueco, "area": 0.0, "area_esperada": area_esperada,
			"error": "no se pudo triangular la losa del contorno"}
	_anadir_pieza(faces, normales, tris, y_top, espesor)
	var area := _area_tris(tris)
	for ex in extras:
		var t_ex: Variant = triangulos(ex)
		if t_ex == null:
			return {"faces": faces, "normals": normales, "hueco": usa_hueco, "area": area, "area_esperada": area_esperada,
				"error": "no se pudo triangular un recinto fuera del contorno"}
		_anadir_pieza(faces, normales, t_ex, y_top - 0.002, espesor)
	var error := ""
	if absf(area - area_esperada) > 1e-3 * maxf(1.0, area_esperada):
		error = "área de losa %.4f m² distinta de la esperada %.4f m²" % [area, area_esperada]
	return {"faces": faces, "normals": normales, "hueco": usa_hueco, "area": area, "area_esperada": area_esperada, "error": error}


static func triangulos(poly: Array) -> Variant:
	var idx: PackedInt32Array = Geometry2D.triangulate_polygon(PackedVector2Array(poly))
	if idx.is_empty():
		return null
	var out: Array = []
	for i in range(0, idx.size(), 3):
		out.append([poly[idx[i]], poly[idx[i + 1]], poly[idx[i + 2]]])
	return out


## Contorno con hueco: puente del vértice más a la derecha del hueco a un vértice del contorno visible desde él.
static func triangulos_con_hueco(outer: Array, hole: Array) -> Variant:
	var h := hole.size()
	var im := 0
	for i in h:
		if hole[i].x > hole[im].x:
			im = i
	var M: Vector2 = hole[im]
	var orden: Array = range(outer.size())
	orden.sort_custom(func(a: int, b: int) -> bool: return outer[a].distance_squared_to(M) < outer[b].distance_squared_to(M))
	var iV := -1
	for k in orden:
		if _visible(M, outer[k], outer, hole, k):
			iV = k
			break
	if iV < 0:
		return null
	# El hueco se recorre en sentido contrario al contorno: así el puente lo resta en vez de rellenarlo.
	var ring: Array = []
	for k in range(iV + 1):
		ring.append(outer[k])
	ring.append(M)
	for k in range(1, h):
		ring.append(hole[(im - k + h) % h])
	ring.append(M)
	ring.append(outer[iV])
	for k in range(iV + 1, outer.size()):
		ring.append(outer[k])
	return triangulos(ring)


static func _visible(M: Vector2, V: Vector2, outer: Array, hole: Array, iV: int) -> bool:
	for k in outer.size():
		if k == iV or (k + 1) % outer.size() == iV:
			continue
		if Geo.interseccion_seg(M, V, outer[k], outer[(k + 1) % outer.size()]) != null:
			return false
	for k in hole.size():
		var a: Vector2 = hole[k]
		var b: Vector2 = hole[(k + 1) % hole.size()]
		if a.distance_to(M) < 1e-9 or b.distance_to(M) < 1e-9:
			continue
		if Geo.interseccion_seg(M, V, a, b) != null:
			return false
	return Geo.dentro(outer, (M + V) * 0.5)


static func _todos_dentro(contorno: Array, pts: Array) -> bool:
	for p in pts:
		if not (Geo.dentro(contorno, p) or Geo.dist_borde(contorno, p) <= 0.05):
			return false
	return true


static func _area_tris(tris: Array) -> float:
	var s := 0.0
	for t in tris:
		s += absf(Geo.area_firmada([t[0], t[1], t[2]]))
	return s


## Caras superior e inferior de cada triángulo, y costados en los bordes que sólo usa un triángulo (contorno y hueco).
static func _anadir_pieza(faces: PackedVector3Array, normales: PackedVector3Array, tris: Array, y_top: float, espesor: float) -> void:
	var y_bot := y_top - espesor
	var cuenta := {}
	var orient := {}
	for t in tris:
		for k in 3:
			var a: Vector2 = t[k]
			var b: Vector2 = t[(k + 1) % 3]
			var clave := _clave(a, b)
			cuenta[clave] = int(cuenta.get(clave, 0)) + 1
			orient[clave] = [a, b]
		# _p3 refleja el plano (y -> -z): el orden antihorario del plano es horario visto desde arriba. La cara superior se
		# escribe en orden (A, C, B) para que su normal de triángulo (regla de la mano derecha) apunte arriba: la navegación
		# (NavigationServer3D) sólo camina sobre caras con ese orden.
		var A := _p3(t[0], y_top)
		var B := _p3(t[1], y_top)
		var C := _p3(t[2], y_top)
		_tri(faces, normales, A, C, B, Vector3.UP)
		_tri(faces, normales, _p3(t[0], y_bot), _p3(t[1], y_bot), _p3(t[2], y_bot), Vector3.DOWN)
	for clave in cuenta:
		if cuenta[clave] != 1:
			continue
		var ab: Array = orient[clave]
		var a: Vector2 = ab[0]
		var b: Vector2 = ab[1]
		var at := _p3(a, y_top)
		var bt := _p3(b, y_top)
		var ab_ := _p3(a, y_bot)
		var bb := _p3(b, y_bot)
		var n := (bt - at).cross(Vector3.UP).normalized()
		_tri(faces, normales, at, ab_, bb, n)
		_tri(faces, normales, at, bb, bt, n)


static func _tri(faces: PackedVector3Array, normales: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, n_ref: Vector3) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot(n_ref) < 0.0:
		n = -n
	faces.append_array([a, b, c])
	normales.append_array([n, n, n])


static func _p3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, -p.y)


static func _clave(a: Vector2, b: Vector2) -> String:
	var ka := "%.4f,%.4f" % [a.x, a.y]
	var kb := "%.4f,%.4f" % [b.x, b.y]
	return ka + "|" + kb if ka < kb else kb + "|" + ka
