extends Node
## Pruebas del edificio real (odd/tasks/edificio-real.md, T1; S1, S2, S4). Ejecutar:
##   godot --headless --path juego res://scenes/tests/test_edificio.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Sólo usa la API pública del constructor
## (scripts/world/building/building_builder.gd) y consultas de física (ray casts sobre la capa 1).

const EDIFICIO_SCENE := "res://scenes/mapa/edificio_real.tscn"
const DATA_RECINTOS := "res://data/edificio/recintos.json"
const LEVELS := ["SS", "N1", "N2", "N3", "N4"]
const ESPERADO_POR_NIVEL := {"SS": 6, "N1": 14, "N2": 20, "N3": 19, "N4": 27}
const NPT_ESPERADO := {"SS": 0.0, "N1": 3.5, "N2": 7.0, "N3": 10.5, "N4": 14.0}
## Recintos que nombra la tarea (y su nivel): deben existir y su centro caer dentro de su polígono, en su piso.
const CASOS_CENTRO := {
	"N3-SALATRABAJO": "N3", "N3-R01": "N3", "N2-DATACENTER": "N2", "N2-OFDECANO": "N2",
	"N4-SECRETARIA": "N4", "N1-AULA01": "N1", "N1-HALL": "N1", "SS-DEPLIMPIEZA": "SS",
}
## Vanos que el rayo no cruza por un defecto de datos (no del constructor). Se reportan; cualquier otro vano bloqueado falla.
const DEFECTOS_DATO_PUERTA := {
	"SS-P07": "SS-PLAYA<->SS-RAMPA21: el muro SS-DEPLIMPIEZA/SS-RAMPA21 cruza el vano en su propia línea (T en el muro).",
	"N2-P14": "N2-HALL<->N2-SSHH-DAMAS: el muro N2-HALL/N2-SSHH-DAMAS termina 0.4 m antes de la puerta; la puerta cae sobre el muro de los SS.HH.",
}
const BUILD_MAX_MS := 2000        ## tiempo máximo de construcción (ms) en el headless de referencia
const ALTO_RAYO_M := 1.0          ## altura de los rayos horizontales (cruce de puertas y muros)
const CRUCE_M := 0.4              ## el rayo cruza el muro 0.4 m a cada lado (el espesor va de 0.14 a 0.32 m)
const LEJOS_PUERTA_M := 1.0       ## un muro se considera "sin puerta" si no hay puerta a menos de esta distancia
const LARGO_MIN_MURO_M := 1.0

var failures := 0
var edificio: Node3D = null
var b: Variant = null             ## el constructor, con llamadas dinámicas (así el fallo sin constructor es un FAIL, no un error de parseo)


func _ready() -> void:
	var escena := load(EDIFICIO_SCENE) as PackedScene
	if escena == null:
		_check(false, "existe la escena %s" % EDIFICIO_SCENE)
	else:
		edificio = escena.instantiate() as Node3D
		add_child(edificio)
		b = edificio
		# La física registra los cuerpos del constructor en el siguiente paso.
		await get_tree().physics_frame
		await get_tree().physics_frame
	var datos := _leer_recintos()
	_test_construccion()
	_test_recintos(datos)
	_test_pisos()
	_test_puertas_cruzables()
	_test_muros_sin_puerta_bloquean()
	_test_muros_sin_duplicar()
	_test_centros_en_su_piso()
	_test_hueco_de_escalera()
	_test_ganchos_de_nucleo()
	_fin()


func _fin() -> void:
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALLOS" % failures))
	get_tree().quit(1 if failures > 0 else 0)


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   - " + msg)
	else:
		print("  FAIL - " + msg)
		failures += 1


func _leer_recintos() -> Dictionary:
	var f := FileAccess.open(DATA_RECINTOS, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


func _rayo(desde: Vector3, hasta: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, 1)
	return edificio.get_world_3d().direct_space_state.intersect_ray(q)


func _mundo(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, -p.y)  # plano: x = Este, y = Norte; Godot: +X, -Z


## Normal hacia afuera del borde a-b de un polígono antihorario (plano, unitaria).
func _normal_saliente(a: Vector2, c: Vector2) -> Vector2:
	var d := c - a
	var n := Vector2(d.y, -d.x)
	return n.normalized()


## Borde del polígono más cercano al punto (plano) y su normal saliente.
func _borde_cercano(poli: PackedVector2Array, p: Vector2) -> Array:
	var mejor_d := INF
	var mejor: Array = []
	for i in poli.size():
		var a := poli[i]
		var c := poli[(i + 1) % poli.size()]
		var t := clampf((p - a).dot(c - a) / maxf((c - a).length_squared(), 1e-9), 0.0, 1.0)
		var d := (p - (a + (c - a) * t)).length()
		if d < mejor_d:
			mejor_d = d
			mejor = [a, c]
	return mejor


func _test_construccion() -> void:
	print("Construcción")
	if b == null:
		_check(false, "el constructor existe en %s (script building_builder.gd)" % EDIFICIO_SCENE)
		return
	var st: Dictionary = b.stats()
	var ms := int(st.get("build_ms", -1))
	_check(ms >= 0 and ms < BUILD_MAX_MS, "construcción en menos de %d ms (medido %d ms)" % [BUILD_MAX_MS, ms])
	var errores: PackedStringArray = st.get("errores", PackedStringArray(["sin dato"]))
	_check(errores.is_empty(), "sin errores de construcción (%s)" % ", ".join(errores))
	var alturas_ok := true
	for nivel in LEVELS:
		alturas_ok = alturas_ok and is_equal_approx(float(b.level_y(nivel)), float(NPT_ESPERADO[nivel]))
	_check(alturas_ok, "NPT de cada nivel: SS 0.00, N1 3.50, N2 7.00, N3 10.50, N4 14.00 (03 §5)")


func _test_recintos(datos: Dictionary) -> void:
	print("Recintos (86, con su nivel)")
	if b == null or datos.is_empty():
		_check(false, "recintos.json disponible y constructor creado")
		return
	var lista: Array = datos.get("recintos", [])
	_check(lista.size() == 86, "recintos.json tiene 86 recintos (%d)" % lista.size())
	var existen := 0
	var nivel_ok := 0
	for r in lista:
		var codigo: String = r["codigo"]
		if b.room_level(codigo) == r["nivel"]:
			nivel_ok += 1
		if codigo in b.room_codes():
			existen += 1
	_check(existen == lista.size(), "los %d recintos del JSON existen en el constructor (%d)" % [lista.size(), existen])
	_check(nivel_ok == lista.size(), "cada recinto está en el nivel de su JSON (%d de %d)" % [nivel_ok, lista.size()])
	_check((b.room_codes() as PackedStringArray).size() == 86, "el constructor no crea recintos extra (%d)" % (b.room_codes() as PackedStringArray).size())
	for nivel in LEVELS:
		var n: int = (b.rooms_on(nivel) as PackedStringArray).size()
		_check(n == ESPERADO_POR_NIVEL[nivel], "%s tiene %d recintos (%d)" % [nivel, ESPERADO_POR_NIVEL[nivel], n])


func _test_pisos() -> void:
	print("Pisos: la losa de cada nivel está a su altura")
	if b == null:
		_check(false, "constructor creado")
		return
	for nivel in LEVELS:
		var y: float = b.level_y(nivel)
		# El recinto más grande del nivel, con su centro (no está en un hueco de escalera).
		var mayor := ""
		var area_max := -1.0
		for codigo in b.rooms_on(nivel):
			var poli: PackedVector2Array = b.room_polygon(codigo)
			var area := absf(_area(poli))
			if area > area_max:
				area_max = area
				mayor = codigo
		var c: Vector3 = b.room_center(mayor)
		var hit := _rayo(Vector3(c.x, y + 1.5, c.z), Vector3(c.x, y - 1.0, c.z))
		var ok := not hit.is_empty() and absf(float(hit.get("position", Vector3.ZERO).y) - y) < 0.01
		_check(ok, "%s: un rayo hacia abajo en %s (%s) cae en la losa a y=%.2f" % [nivel, mayor, str(c), y])
		if ok:
			var col: Object = hit.get("collider")
			_check(col is StaticBody3D and (col as StaticBody3D).collision_layer & 1 != 0,
				"%s: la losa es StaticBody3D en la capa 1" % nivel)


func _area(poli: PackedVector2Array) -> float:
	var s := 0.0
	for i in poli.size():
		var p := poli[i]
		var q := poli[(i + 1) % poli.size()]
		s += p.x * q.y - q.x * p.y
	return s * 0.5


func _test_puertas_cruzables() -> void:
	print("Puertas: un rayo a través de cada vano pasa (todos los niveles; vanos interiores, exteriores y propuestos)")
	if b == null:
		_check(false, "constructor creado")
		return
	var total := 0
	var pasan := 0
	var conocidos := PackedStringArray()
	var inesperados := PackedStringArray()
	for codigo in b.room_codes():
		var nivel: String = b.room_level(codigo)
		var poli: PackedVector2Array = b.room_polygon(codigo)
		for pu in b.doors_of(codigo):
			total += 1
			var p: Vector2 = pu["centro_plan"]
			var borde := _borde_cercano(poli, p)
			var n := _normal_saliente(borde[0], borde[1])
			var y: float = b.level_y(nivel) + ALTO_RAYO_M
			var hit := _rayo(_mundo(p - n * CRUCE_M, y), _mundo(p + n * CRUCE_M, y))
			if hit.is_empty():
				pasan += 1
			elif DEFECTOS_DATO_PUERTA.has(pu["id"]):
				conocidos.append("%s/%s" % [codigo, pu["id"]])
			else:
				inesperados.append("%s %s (%s)" % [codigo, pu["id"], str(p)])
	_check(total > 0, "hay puertas que probar (%d)" % total)
	_check(inesperados.is_empty(), "todos los vanos dejan pasar el rayo, salvo los defectos de datos conocidos (%d de %d pasan); bloqueados sin explicar: %s" % [pasan, total, ", ".join(inesperados)])
	print("  info - defectos de datos conocidos sin paso: %s" % ", ".join(conocidos))


func _test_muros_sin_puerta_bloquean() -> void:
	print("Muros: un rayo contra un muro sin puerta queda bloqueado")
	if b == null:
		_check(false, "constructor creado")
		return
	var prueba := 0
	var bloquean := 0
	var fallos: PackedStringArray = []
	for codigo in b.room_codes():
		var nivel: String = b.room_level(codigo)
		var poli: PackedVector2Array = b.room_polygon(codigo)
		var puertas_nivel: Array = []
		for c2 in b.rooms_on(nivel):
			for pu in b.doors_of(c2):
				puertas_nivel.append(pu["centro_plan"])
		for i in poli.size():
			var a := poli[i]
			var c := poli[(i + 1) % poli.size()]
			if (c - a).length() < LARGO_MIN_MURO_M:
				continue
			var m := (a + c) * 0.5
			var sin_puerta := true
			for pc in puertas_nivel:
				if (pc as Vector2).distance_to(m) < LEJOS_PUERTA_M:
					sin_puerta = false
					break
			if not sin_puerta:
				continue
			prueba += 1
			var n := _normal_saliente(a, c)
			var y: float = b.level_y(nivel) + ALTO_RAYO_M
			var hit := _rayo(_mundo(m - n * CRUCE_M, y), _mundo(m + n * CRUCE_M, y))
			if not hit.is_empty():
				bloquean += 1
			elif fallos.size() < 12:
				fallos.append("%s en %s" % [str(m), codigo])
	_check(prueba > 0, "hay muros sin puerta que probar (%d)" % prueba)
	_check(bloquean == prueba, "todos los muros sin puerta bloquean (%d de %d); sin bloqueo: %s" % [bloquean, prueba, ", ".join(fallos)])


func _test_muros_sin_duplicar() -> void:
	print("Muros: una sola copia de cada pared compartida")
	if b == null:
		_check(false, "constructor creado")
		return
	var total := 0
	var duplicados := 0
	for nivel in LEVELS:
		var segs: Array = b.wall_segments(nivel)
		total += segs.size()
		# Se mide sobre el eje de cada pieza (sin la extensión de esquina, que no es muro extra).
		for i in segs.size():
			for j in range(i + 1, segs.size()):
				var s: Dictionary = segs[i]
				var t: Dictionary = segs[j]
				var u: Vector2 = (s["eje_b"] - s["eje_a"]).normalized()
				var v: Vector2 = (t["eje_b"] - t["eje_a"]).normalized()
				if absf(u.cross(v)) > 0.01:
					continue  # no paralelos
				var ruta: Vector2 = (t["eje_a"] - s["eje_a"])
				var separacion: float = absf(ruta.dot(Vector2(-u.y, u.x)))
				if separacion > 0.05:
					continue  # otra pared
				var fin_t: float = (t["eje_b"] - s["eje_a"]).dot(u)
				var lo: float = maxf(0.0, minf(ruta.dot(u), fin_t))
				var hi: float = minf((s["eje_b"] - s["eje_a"]).length(), maxf(ruta.dot(u), fin_t))
				if hi - lo > 0.2:
					duplicados += 1
	_check(total > 0, "hay muros construidos (%d)" % total)
	_check(duplicados == 0, "ningún muro duplicado en la misma línea (%d duplicados)" % duplicados)


func _test_centros_en_su_piso() -> void:
	print("Centros: cada recinto nombrado cae dentro de su polígono, en su piso")
	if b == null:
		_check(false, "constructor creado")
		return
	for codigo in CASOS_CENTRO:
		var nivel: String = CASOS_CENTRO[codigo]
		var existe: bool = codigo in b.room_codes()
		_check(existe and b.room_level(codigo) == nivel, "%s existe y está en %s" % [codigo, nivel])
		if not existe:
			continue
		var c: Vector3 = b.room_center(codigo)
		var poli: PackedVector2Array = b.room_polygon(codigo)
		var dentro := Geometry2D.is_point_in_polygon(Vector2(c.x, -c.z), poli)
		_check(dentro, "%s: room_center %s dentro de su polígono" % [codigo, str(c)])
		_check(is_equal_approx(c.y, float(b.level_y(nivel))), "%s: centro a la altura de su piso (y=%.2f)" % [codigo, c.y])


func _test_hueco_de_escalera() -> void:
	print("Losas: el núcleo de escalera deja hueco en la losa del nivel")
	if b == null:
		_check(false, "constructor creado")
		return
	var esc: PackedVector2Array = b.room_polygon("N2-ESCALERA")
	var c := Vector2.ZERO
	for v in esc:
		c += v
	c /= maxf(1.0, float(esc.size()))
	var y: float = b.level_y("N2")
	var hit := _rayo(Vector3(c.x, y + 1.5, -c.y), Vector3(c.x, y - 1.0, -c.y))
	var y_hit: float = float(hit["position"].y) if not hit.is_empty() else -1.0
	_check(hit.is_empty() or y_hit < y - 0.5, "N2-ESCALERA: la losa de N2 tiene hueco (el rayo baja sin parar en la losa de y=%.2f; impacto: %s)" % [y, "ninguno" if hit.is_empty() else "y=%.2f" % y_hit])


func _test_ganchos_de_nucleo() -> void:
	print("Ganchos: escalera y ascensor por nivel (para T2)")
	if b == null:
		_check(false, "constructor creado")
		return
	var ok := true
	for nivel in ["N1", "N2", "N3", "N4"]:
		ok = ok and (b.stair_polygons(nivel) as Array).size() > 0
	_check(ok, "cada nivel N1..N4 expone su escalera (stair_polygons)")
	var asc: PackedVector2Array = b.elevator_polygon("N2")
	_check(asc.size() >= 3, "N2 expone el polígono del ascensor (elevator_polygon)")
