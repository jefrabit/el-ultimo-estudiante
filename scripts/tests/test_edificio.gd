extends Node
## Pruebas del edificio real (odd/tasks/edificio-real.md, T1 y T2; S1, S2, S4). Ejecutar:
##   godot --headless --path juego res://scenes/tests/test_edificio.tscn
## Sale con código 0 si todo pasa, 1 si algo falla. Usa la API pública del constructor
## (scripts/world/building/building_builder.gd), consultas de física (ray casts sobre la capa 1), un CharacterBody3D
## real que camina por las escaleras y la malla de navegación horneada en tiempo de ejecución.

const EDIFICIO_SCENE := "res://scenes/mapa/edificio_real.tscn"
const DATA_RECINTOS := "res://data/edificio/recintos.json"
const DATA_PROPUESTA := "res://data/edificio/puertas_propuesta.json"
const LEVELS := ["SS", "N1", "N2", "N3", "N4"]
const ESPERADO_POR_NIVEL := {"SS": 6, "N1": 14, "N2": 20, "N3": 19, "N4": 27}
const NPT_ESPERADO := {"SS": 0.0, "N1": 3.5, "N2": 7.0, "N3": 10.5, "N4": 14.0}
## Recintos que nombra la tarea (y su nivel): deben existir y su centro caer dentro de su polígono, en su piso.
const CASOS_CENTRO := {
	"N3-SALATRABAJO": "N3", "N3-R01": "N3", "N2-DATACENTER": "N2", "N2-OFDECANO": "N2",
	"N4-SECRETARIA": "N4", "N1-AULA01": "N1", "N1-HALL": "N1", "SS-DEPLIMPIEZA": "SS",
}
## Destinos de navegación que nombra la tarea desde N1-HALL.
const DESTINOS_NAV := ["N3-SALATRABAJO", "N3-R01", "N2-DATACENTER", "N2-OFDECANO", "N4-SECRETARIA", "N1-AULA01", "SS-DEPLIMPIEZA"]
const BUILD_MAX_MS := 2000        ## tiempo máximo de construcción (ms) en el headless de referencia
const BAKE_MAX_MS := 10000        ## tiempo máximo de la malla de navegación horneada al arrancar (ms)
const ALTO_RAYO_M := 1.0          ## altura de los rayos horizontales (cruce de puertas y muros)
const CRUCE_M := 0.4              ## el rayo cruza el muro 0.4 m a cada lado (el espesor va de 0.14 a 0.32 m)
const LEJOS_PUERTA_M := 1.0       ## un muro se considera "sin puerta" si no hay puerta a menos de esta distancia
## Recintos con puerta donde el agente del fantasma (radio 0.4 m) no cabe; medidos en T2 (odd/tasks/edificio-real.md, L8).
## El estudiante y el resto del juego no los usan: no están en la ruta ni tienen misiones.
const NAV_EXENTOS := {
	"N2-GABINETE": "radio inscrito 0.41 m: no hay malla dentro para un agente de 0.4 m",
	"N2-S03": "la entrada conecta con la sala por una garganta de ~1 m entre dos esquinas",
}
const LARGO_MIN_MURO_M := 1.0
const CAMINANTE_RADIO_M := 0.35   ## radio de la cápsula del estudiante (scripts/main.gd)
const CERCA_ESCALERA_M := 0.35    ## los bordes a menos de esta distancia de una escalera o su descanso no son muro (sin muro por diseño)
## Caminante: el estudiante real mide cápsula de radio 0.35 m y alto 1.8 m (scripts/main.gd).
const CAMINANTE_ALTO_M := 1.8
const RAPIDEZ_M_S := 2.2          ## velocidad de caminar del estudiante (student.gd WALK_SPEED)
const LLEGADA_M := 0.3            ## a esta distancia horizontal de un punto de la ruta, el cuerpo lo ha pasado
const PASO_MAX_FRAMES := 360      ## cuadros de física máximos para llegar a un punto de la ruta (6 s; un tramo tarda ~1-3 s)
const ANCHO_MINIMO_M := 1.0       ## ancho mínimo de todo vano en el juego (decisión del padre; C-24)
const VANOS_CAMINABLES := ["N1-P08", "N1-P09", "SS-P07"]  ## los más estrechos del dato (0.55-0.60 m): a pie con el cuerpo de 0.35 m
const LADO_PUERTA_M := 0.8        ## distancia a cada lado del vano para empezar y terminar el cruce
const TOL_PISO_M := 0.15          ## tolerancia de la altura de los pies frente al NPT del nivel

var failures := 0
var edificio: Node3D = null
var b: Variant = null             ## el constructor, con llamadas dinámicas (así el fallo sin constructor es un FAIL, no un error de parseo)


## Cuerpo de prueba: CharacterBody3D con la cápsula del estudiante, colisión en la capa 1 (pisos, muros) y gravedad.
class Caminante extends CharacterBody3D:
	var destino := Vector3.ZERO
	var caminando := false

	func _init() -> void:
		var forma := CollisionShape3D.new()
		var capsula := CapsuleShape3D.new()
		capsula.radius = 0.35
		capsula.height = 1.8
		forma.shape = capsula
		add_child(forma)
		collision_mask = 1

	func _physics_process(delta: float) -> void:
		var v := Vector3.ZERO
		if caminando:
			var d := destino - global_position
			d.y = 0.0
			if d.length() > 0.05:
				v = d.normalized() * 2.2
		velocity.x = v.x
		velocity.z = v.z
		if not is_on_floor():  # como scripts/player/student.gd: la gravedad sólo en el aire
			velocity.y -= 9.8 * delta
		move_and_slide()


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
	var datos := _leer_json(DATA_RECINTOS)
	var propuesta := _leer_json(DATA_PROPUESTA)
	_test_construccion()
	_test_recintos(datos)
	_test_pisos()
	_test_puertas_cruzables()
	_test_ancho_minimo()
	_test_muros_sin_puerta_bloquean()
	_test_muros_sin_duplicar()
	_test_centros_en_su_piso()
	_test_hueco_de_escalera()
	_test_ascensor_sin_hueco()
	_test_ganchos_de_nucleo()
	await _test_escaleras_caminables()
	await _test_puertas_caminables()
	await _test_navegacion(datos, propuesta)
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


func _leer_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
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


func _distancia_segmento(p: Vector2, a: Vector2, c: Vector2) -> float:
	var t := clampf((p - a).dot(c - a) / maxf((c - a).length_squared(), 1e-9), 0.0, 1.0)
	return (p - (a + (c - a) * t)).length()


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
	var bloqueados := PackedStringArray()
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
			# S9: las salidas a fachada de N2..N4 se cierran con cristal (no se sale al vacío); las de planta baja son el acceso.
			var cerrada := String(pu["hacia"]) == "EXTERIOR" and not (nivel in ["SS", "N1"])
			if hit.is_empty() != cerrada:
				pasan += 1
			else:
				bloqueados.append("%s %s (%s)" % [codigo, pu["id"], str(p)])
	_check(total > 0, "hay puertas que probar (%d)" % total)
	_check(bloqueados.is_empty(), "vanos: pasa el rayo, SS-P07 y N2-P14 incluidos; las salidas a fachada de N2..N4 cierran con cristal (%d de %d bien; mal: %s)" % [pasan, total, ", ".join(bloqueados)])


func _test_ancho_minimo() -> void:
	print("Vanos: ningún vano del juego mide menos de 1.00 m (decisión del padre; el dato no cambia)")
	if b == null:
		_check(false, "constructor creado")
		return
	var total := 0
	var estrechos := PackedStringArray()
	for codigo in b.room_codes():
		for pu in b.doors_of(codigo):
			total += 1
			if float(pu["ancho_m"]) < ANCHO_MINIMO_M - 1e-6:
				estrechos.append("%s %s %.2f" % [codigo, pu["id"], float(pu["ancho_m"])])
	_check(total > 0 and estrechos.is_empty(), "todos los vanos miden al menos 1.00 m (%d vanos; estrechos: %s)" % [total, ", ".join(estrechos)])
	var ens: Dictionary = b.stats().get("puertas_ensanchadas", {})
	var lista := PackedStringArray()
	for id in ens:
		lista.append("%s %.2f" % [id, float(ens[id])])
	print("  info - vanos ensanchados desde el dato (%d): %s" % [ens.size(), ", ".join(lista)])
	_check(ens.size() > 0, "los vanos del dato más estrechos que 1.00 m se ensanchan (%d)" % ens.size())


## Un CharacterBody3D con la cápsula del estudiante cruza a pie los vanos más estrechos: de un lado del vano al otro.
func _test_puertas_caminables() -> void:
	print("Puertas a pie: un CharacterBody3D cruza N1-P08, N1-P09 y SS-P07 (vano de 1.00 m mínimo)")
	if b == null:
		_check(false, "constructor creado")
		return
	var cuerpo := Caminante.new()
	add_child(cuerpo)
	for id in VANOS_CAMINABLES:
		var hallado := false
		for codigo in b.room_codes():
			if hallado:
				break
			var poli: PackedVector2Array = b.room_polygon(codigo)
			for pu in b.doors_of(codigo):
				if pu["id"] != id:
					continue
				hallado = true
				var p: Vector2 = pu["centro_plan"]
				var borde := _borde_cercano(poli, p)
				var n := _normal_saliente(borde[0], borde[1])
				var u := Vector2(-n.y, n.x)
				var nivel: String = b.room_level(codigo)
				var y: float = b.level_y(nivel)
				var poli_b: PackedVector2Array = b.room_polygon(String(pu["hacia"]))
				# Desplazamiento a lo largo del vano en el que el punto de salida cae en la sala de destino (el vano puede
				# tocar dos salas en su esquina, como SS-P07): primero en el centro, luego a ambos lados.
				# Cruce válido: el punto de partida está en su sala y el de llegada en la sala de destino, ambos con el margen
				# del cuerpo (0.4 m) a sus muros, y la línea recta a la altura del pecho deja pasar el cuerpo (_paso_libre).
				var par := _cruce_valido(poli, poli_b, p, n, u, y)
				_check(not par.is_empty(), "%s: hay un cruce libre de muros de %s a %s (el cuerpo cabe en el paso)" % [id, codigo, pu["hacia"]])
				if par.is_empty():
					break
				var ruta_plano: Array = par
				var puntos := PackedVector3Array()
				for q in ruta_plano.slice(1):
					puntos.append(_mundo(q, y))
				await _colocar(cuerpo, _mundo(ruta_plano[0], y))
				var cruzo: bool = await _caminar(cuerpo, puntos, "%s cruce" % id)
				var pies := _altura_pies(cuerpo)
				_check(cruzo and absf(pies - y) <= TOL_PISO_M, "%s (%s -> %s, ancho %.2f m): el cuerpo cruza a pie de una sala a la otra (pies a %.2f m; piso %.2f)" % [id, codigo, pu["hacia"], float(pu["ancho_m"]), pies, y])
				break
		_check(hallado, "%s existe en el constructor" % id)
	cuerpo.queue_free()


## Cruce de una sala a la otra (ver _test_puertas_caminables): el origen está en su sala y el destino en la otra con el
## dentro de ella. El camino es recto o pasa por un punto de la línea del vano (a lo largo de
## él, donde la abertura queda libre). Cada tramo debe dejar pasar el cuerpo (_paso_libre). Devuelve [a, (m), c] o [].
func _cruce_valido(poli: PackedVector2Array, poli_b: PackedVector2Array, p: Vector2, n: Vector2, u: Vector2, nivel_y: float) -> Array:
	for da in [0.5, 0.6, 0.7, 0.8, 1.0, 1.2]:
		var a: Vector2 = p - n * float(da)
		if not Geometry2D.is_point_in_polygon(a, poli):
			continue
		for d in [0.5, 0.6, 0.8, 1.0, 1.2, 1.5, 1.8]:
			var c: Vector2 = p + n * float(d)
			if not Geometry2D.is_point_in_polygon(c, poli_b):
				continue
			if _paso_libre(a, c, nivel_y, u):
				return [a, c]
			for tm in [0.3, 0.4, 0.5, -0.3, -0.4, -0.5]:
				var m: Vector2 = p + u * float(tm)
				if _paso_libre(a, m, nivel_y, u) and _paso_libre(m, c, nivel_y, u):
					return [a, m, c]
	return []


## Distancia de q al borde más cercano del polígono (negativa si q está fuera).
func _margen(poli: PackedVector2Array, q: Vector2) -> float:
	var m := INF
	for i in poli.size():
		m = minf(m, _distancia_segmento(q, poli[i], poli[(i + 1) % poli.size()]))
	return m if Geometry2D.is_point_in_polygon(q, poli) else -m


## Paso libre del cuerpo entre a y c (plano) a la altura del pecho: tres rayos paralelos separados por el radio del cuerpo.
func _paso_libre(a: Vector2, c: Vector2, y: float, u: Vector2) -> bool:
	for k in [-1.0, 0.0, 1.0]:
		var off: Vector2 = u * (float(k) * CAMINANTE_RADIO_M)
		if not _rayo(_mundo(a + off, y + CAMINANTE_ALTO_M * 0.5), _mundo(c + off, y + CAMINANTE_ALTO_M * 0.5)).is_empty():
			return false
	return true


## Bordes que no llevan muro por diseño: los de escalera y descanso (caja <-> descanso, lados abiertos al hall).
func _cerca_de_escalera(nivel: String, a: Vector2, c: Vector2) -> bool:
	var m := (a + c) * 0.5
	for codigo in b.rooms_on(nivel):
		if not ("-ESCALERA" in codigo or "-DESCANSO" in codigo or codigo == "N1-R03"):
			continue
		var poli: PackedVector2Array = b.room_polygon(codigo)
		for i in poli.size():
			if _distancia_segmento(m, poli[i], poli[(i + 1) % poli.size()]) <= CERCA_ESCALERA_M:
				return true
	return false


func _test_muros_sin_puerta_bloquean() -> void:
	print("Muros: un rayo contra un muro sin puerta queda bloqueado (salvo bordes de escalera sin muro por diseño)")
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
			if not sin_puerta or _cerca_de_escalera(nivel, a, c):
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
		var segs: Array = []  # muros: sin barandas ni pasamanos (van por el mismo lado abierto que su muro)
		for pz in b.wall_segments(nivel):
			if not (String(pz.get("tipo", "")) in ["baranda", "pasamanos"]):
				segs.append(pz)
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


func _test_ascensor_sin_hueco() -> void:
	print("Ascensor: la losa no tiene hueco de ascensor (GDD: fuera de servicio, L5)")
	if b == null:
		_check(false, "constructor creado")
		return
	for nivel in ["N1", "N2", "N3", "N4"]:
		var codigo: String = nivel + "-ASCENSOR"
		if not (codigo in b.room_codes()):
			_check(false, "%s existe" % codigo)
			continue
		var c: Vector3 = b.room_center(codigo)
		var y: float = b.level_y(nivel)
		var hit := _rayo(Vector3(c.x, y + 1.5, c.z), Vector3(c.x, y - 1.0, c.z))
		var ok := not hit.is_empty() and absf(float(hit["position"].y) - y) < 0.01
		_check(ok, "%s: la losa de %s está entera (rayo cae en y=%.2f)" % [codigo, nivel, y])


func _test_ganchos_de_nucleo() -> void:
	print("Ganchos: escalera y ascensor por nivel")
	if b == null:
		_check(false, "constructor creado")
		return
	var ok := true
	for nivel in ["N1", "N2", "N3", "N4"]:
		ok = ok and (b.stair_polygons(nivel) as Array).size() > 0
	_check(ok, "cada nivel N1..N4 expone su escalera (stair_polygons)")
	var asc: PackedVector2Array = b.elevator_polygon("N2")
	_check(asc.size() >= 3, "N2 expone el polígono del ascensor (elevator_polygon)")


## Espera a que el cuerpo asiente de pie sobre el piso en p (origen a 1 m sobre el piso).
func _colocar(cuerpo: Caminante, p: Vector3) -> void:
	cuerpo.caminando = false
	cuerpo.velocity = Vector3.ZERO
	cuerpo.global_position = p + Vector3(0.0, CAMINANTE_ALTO_M * 0.5 + 0.5, 0.0)
	for i in 40:
		await get_tree().physics_frame


## Camina por los puntos de la ruta en orden. Devuelve false si algún punto no se alcanza a tiempo.
func _caminar(cuerpo: Caminante, puntos: PackedVector3Array, etiqueta: String) -> bool:
	for p in puntos:
		cuerpo.destino = p
		cuerpo.caminando = true
		var frames := 0
		var llego := false
		while frames < PASO_MAX_FRAMES:
			await get_tree().physics_frame
			frames += 1
			var d := cuerpo.global_position - p
			d.y = 0.0
			if d.length() <= LLEGADA_M:
				llego = true
				break
		cuerpo.caminando = false
		if not llego:
			var g := cuerpo.global_position
			print("   %s: se detuvo en (%.2f, %.2f, %.2f) rumbo a (%.2f, %.2f, %.2f); pies a %.2f m" % [etiqueta, g.x, g.y, g.z, p.x, p.y, p.z, g.y - CAMINANTE_ALTO_M * 0.5])
			for i in cuerpo.get_slide_collision_count():
				var choque := cuerpo.get_slide_collision(i)
				var obj := choque.get_collider() as Node
				print("      choque: %s/%s normal %s" % [obj.get_parent().name if obj and obj.get_parent() else "?", obj.name if obj else "?", str(choque.get_normal())])
			return false
	return true


func _altura_pies(cuerpo: Caminante) -> float:
	return cuerpo.global_position.y - CAMINANTE_ALTO_M * 0.5


## Un CharacterBody3D real sube y baja cada tramo de escalera SS->N1->N2->N3->N4 caminando (move_and_slide, gravedad)
## y llega a la altura del piso de cada nivel.
func _test_escaleras_caminables() -> void:
	print("Escaleras: un CharacterBody3D sube y baja SS..N4 caminando y llega al piso de cada nivel")
	if b == null or not b.has_method("stair_route"):
		_check(false, "el constructor expone las rutas de escalera (stair_route)")
		return
	var cuerpo := Caminante.new()
	add_child(cuerpo)
	for i in LEVELS.size() - 1:
		var bajo: String = LEVELS[i]
		var alto: String = LEVELS[i + 1]
		var ruta: PackedVector3Array = b.stair_route(bajo)
		_check(ruta.size() >= 3, "%s->%s: hay ruta de escalera (%d puntos)" % [bajo, alto, ruta.size()])
		if ruta.size() < 3:
			continue
		await _colocar(cuerpo, ruta[0])
		var pies_ini := _altura_pies(cuerpo)
		_check(cuerpo.is_on_floor() and absf(pies_ini - float(b.level_y(bajo))) <= TOL_PISO_M,
			"%s->%s: el cuerpo asienta de pie en %s (pies a %.2f m)" % [bajo, alto, bajo, pies_ini])
		var subio: bool = await _caminar(cuerpo, ruta.slice(1), "%s->%s subida" % [bajo, alto])
		var pies_sube := _altura_pies(cuerpo)
		_check(subio and absf(pies_sube - float(b.level_y(alto))) <= TOL_PISO_M,
			"%s->%s: sube caminando y pisa %s (pies a %.2f m; piso %.2f)" % [bajo, alto, alto, pies_sube, float(b.level_y(alto))])
		var vuelta := PackedVector3Array()
		for k in range(ruta.size() - 2, -1, -1):
			vuelta.append(ruta[k])
		await _colocar(cuerpo, ruta[ruta.size() - 1])
		var bajo_ok: bool = await _caminar(cuerpo, vuelta, "%s->%s bajada" % [bajo, alto])
		var pies_baja := _altura_pies(cuerpo)
		_check(bajo_ok and absf(pies_baja - float(b.level_y(bajo))) <= TOL_PISO_M,
			"%s->%s: baja caminando de vuelta a %s (pies a %.2f m)" % [bajo, alto, bajo, pies_baja])
	cuerpo.queue_free()


## Malla de navegación horneada al arrancar: camino desde N1-HALL a los destinos que nombra la tarea y a todos los
## recintos con puerta (en el dato o en puertas_propuesta.json). Los recintos sin puerta en ninguno se listan.
func _test_navegacion(datos: Dictionary, propuesta: Dictionary) -> void:
	print("Navegación: malla horneada al arrancar; camino a pie desde N1-HALL")
	if b == null or not b.has_method("navigation_ready") or not b.has_method("navigation_is_ready"):
		_check(false, "el constructor expone navigation_ready() y navigation_is_ready()")
		return
	var listo := false
	for i in PASO_MAX_FRAMES:  # espera acotada: sin malla lista el fallo se reporta, no se cuelga
		if b.navigation_is_ready():
			listo = true
			break
		await get_tree().physics_frame
	_check(listo, "la malla de navegación queda lista (navigation_ready)")
	if not listo:
		return
	var st: Dictionary = b.stats()
	var bake := int(st.get("nav_bake_ms", -1))
	_check(bake > 0 and bake < BAKE_MAX_MS, "malla de navegación horneada en menos de %d ms (medido %d ms)" % [BAKE_MAX_MS, bake])
	var mapa := edificio.get_world_3d().navigation_map
	var origen: Vector3 = b.room_center("N1-HALL")
	for codigo in DESTINOS_NAV:
		var destino: Vector3 = b.room_center(codigo)
		_check(_llega(mapa, origen, destino), "camino a pie desde N1-HALL hasta el centro de %s (%s)" % [codigo, str(destino)])
	# Recintos sin puerta en el dato ni en la propuesta: no tienen acceso y se listan (no se cuentan como fallo).
	var con_puerta := {}
	for r in datos.get("recintos", []):
		if not (r.get("puertas", []) as Array).is_empty():
			con_puerta[r["codigo"]] = true
	for p in propuesta.get("puertas", []):
		con_puerta[p["desde"]] = true
		con_puerta[p["hacia"]] = true
	var sin_puerta := PackedStringArray()
	var alcanzables := 0
	var fallan := PackedStringArray()
	var exentos_sin_camino := PackedStringArray()
	for codigo in b.room_codes():
		if not con_puerta.has(codigo):
			sin_puerta.append(codigo)
			continue
		if _llega(mapa, origen, _destino_navegable(mapa, codigo)):
			alcanzables += 1
		elif NAV_EXENTOS.has(codigo):
			exentos_sin_camino.append(codigo)
		else:
			fallan.append(codigo)
	print("  info - recintos sin puerta ni en la lámina ni en puertas_propuesta.json (no se exigen): %s" % ", ".join(sin_puerta))
	print("  info - recintos demasiado chicos para el agente del fantasma (no se exigen): %s" % ", ".join(exentos_sin_camino))
	_check(fallan.is_empty(), "todos los recintos con puerta son alcanzables a pie desde N1-HALL (%d de %d, %d exentos por tamaño); sin camino: %s" % [alcanzables, alcanzables + fallan.size(), exentos_sin_camino.size(), ", ".join(fallan)])
	# La excepción no puede crecer en silencio: solo valen los recintos medidos en NAV_EXENTOS.
	_check(exentos_sin_camino.size() <= NAV_EXENTOS.size(), "la excepción por tamaño se limita a %s" % ", ".join(NAV_EXENTOS.keys()))


## Punto navegable de un recinto: su centro si la malla lo tiene; si no (escaleras: el centro cae en el muro central o en
## el rellano), el punto de la malla más cercano al centro, que debe quedar dentro del propio recinto (margen 0.3 m).
func _destino_navegable(mapa: RID, codigo: String) -> Vector3:
	var c: Vector3 = b.room_center(codigo)
	var q := NavigationServer3D.map_get_closest_point(mapa, c)
	if q.distance_to(c) <= 0.3:
		return c
	var poli: PackedVector2Array = b.room_polygon(codigo)
	var plano := Vector2(q.x, -q.z)
	if Geometry2D.is_point_in_polygon(plano, poli):
		return q
	return c


## Camino de navegación de a a b que termina en b (a su altura y a 0.5 m horizontales). Vacío o lejos = sin camino.
func _llega(mapa: RID, a: Vector3, c: Vector3) -> bool:
	var camino: PackedVector3Array = NavigationServer3D.map_get_path(mapa, a, c, true)
	if camino.is_empty():
		return false
	var fin := camino[camino.size() - 1]
	return Vector2(fin.x - c.x, fin.z - c.z).length() <= 0.5 and absf(fin.y - c.y) <= 0.3
