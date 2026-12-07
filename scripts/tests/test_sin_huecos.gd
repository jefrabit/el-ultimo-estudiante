extends Node
## Pruebas de huecos del mapa (odd/tasks/edificio-ambientado.md, T7; S9). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_sin_huecos.tscn
## Sale con código 0 si no hay huecos, 1 si hay alguno. Mira el edificio construido por building_builder.gd
## (scenes/mapa/edificio_real.tscn) con consultas de física sobre la capa 1 (piso, muros, barandillas) y una cápsula real:
##   a) suelo: rejilla de 0.25 m dentro de cada recinto (margen 0.05 m a las paredes) y cada vano; un rayo desde level_y+1.0
##      hacia abajo debe caer en el piso de su nivel (±0.12 m). En los núcleos de escalera vale cualquier piso caminable
##      hasta 1.8 m bajo el nivel (la rampa).
##   b) bordes: cada borde de un hueco de escalera o ascensor sin piso por dentro lleva barandilla o pared de 0.9 m.
##   c) fachada: cada vano de ventana y cada puerta exterior de N2..N4 bloquea una cápsula que sale 1 m hacia fuera
##      (las puertas exteriores de SS y N1, planta baja, son el acceso real).
##   d) caminata aleatoria de 3000 pasos por nivel: la cápsula del estudiante (radio 0.35 m, alto 1.8 m, scripts/main.gd)
##      no cae más de 0.5 m bajo el piso de su nivel y no se queda atascada.

const EDIFICIO_SCENE := "res://scenes/mapa/edificio_real.tscn"
const LEVELS := ["SS", "N1", "N2", "N3", "N4"]
const PASO_M := 0.25              ## rejilla de muestras de suelo y de bordes
const MARGEN_PARED_M := 0.05      ## muestras de suelo a esta distancia mínima de las paredes del recinto
const TOL_PISO_M := 0.12          ## tolerancia de la altura del piso frente al NPT del nivel
const PROFUNDIDAD_NUCLEO_M := 1.8 ## en un núcleo de escalera vale cualquier piso caminable hasta esta altura bajo el nivel
const ALTO_BARANDA_M := 0.9       ## barandilla o pared mínima en el borde de un hueco
const ALCANCE_BORDE_M := 0.25     ## la barandilla debe estar a esta distancia del borde para contar como su barandilla
const PASOS_CAMINATA := 3000      ## cuadros de física por nivel (tarea T7)
const CAIDA_MAX_M := 0.5          ## la cápsula no puede acabar más de esto bajo el piso de su nivel
const VENTANA_ATASCO := 360       ## cuadros (6 s) sin avanzar para decidir que la cápsula está atascada
const CONTROL_EMBEBIDO := 30      ## cada cuántos cuadros se comprueba que la cápsula no está metida en un muro o piso
const DESPLAZA_ATASCO_M := 0.3    ## si en VENTANA_ATASCO cuadros avanza menos que esto, está atascada
const RADIO_CAPSULA_M := 0.35     ## student/main.gd: cápsula de radio 0.35 m y alto 1.8 m
const ALTO_CAPSULA_M := 1.8
const VELOCIDAD_M_S := 2.2        ## velocidad de caminar del estudiante (student.gd WALK_SPEED)
const CAMBIO_RUMBO_CUADROS := 150
const PLANTA_BAJA := ["SS", "N1"] ## puertas exteriores de estos niveles son el acceso real (planta baja)
const LISTA_MAX := 30             ## líneas de huecos que se imprimen

var failures := 0
var edificio: Node3D = null
var b: Variant = null             ## el constructor, con llamadas dinámicas (sin constructor, FAIL y no error de parseo)
var _huecos: Array = []           ## {tipo, nivel, codigo, p (plano), y}
var _nucleos := {}                ## nivel -> PackedVector2Array de núcleos de escalera y ascensor (solo N1..N4)
var _recintos_plano: Array = []   ## {codigo, nivel, poli, nucleo}
var _ys := {}                     ## nivel -> NPT


## Cuerpo de prueba: cápsula del estudiante en la capa 1 que camina al azar con gravedad y registra caídas y atascos.
class Caminante extends CharacterBody3D:
	var activo := false
	var hecho := false
	var rng := RandomNumberGenerator.new()
	var estado: Callable
	var ys: Dictionary = {}
	var inicio := Vector3.ZERO
	var nivel_inicio := ""
	var nivel := ""
	var pasos := 0
	var caidas := 0
	var atascos := 0
	var feet_min := INF
	var rumbo := Vector2.RIGHT
	var cuadros_rumbo := 0
	var ventana_pos := Vector3.ZERO
	var cuadros_ventana := 0
	var en_caida := false
	var eventos: Array = []     ## {tipo, nivel, p}
	var embebidos := 0          ## controles en que la cápsula (un poco más estrecha) cortaba la geometría

	func _init() -> void:
		var forma := CollisionShape3D.new()
		var capsula := CapsuleShape3D.new()
		capsula.radius = RADIO_CAPSULA_M
		capsula.height = ALTO_CAPSULA_M
		forma.shape = capsula
		add_child(forma)
		collision_mask = 1
		floor_max_angle = deg_to_rad(45.0)

	## true si la cápsula (radio 0.3 m, alto 1.7 m, un poco más pequeña que el estudiante) corta la capa 1 en su posición.
	func _embebida() -> bool:
		var forma := CapsuleShape3D.new()
		forma.radius = RADIO_CAPSULA_M - 0.05
		forma.height = ALTO_CAPSULA_M - 0.1
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = forma
		q.transform = global_transform
		q.collision_mask = 1
		q.exclude = [get_rid()]
		return not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

	## Normal de la última pared tocada (normal casi horizontal); Vector3.ZERO si no toca ninguna. El piso no cuenta.
	func _normal_pared() -> Vector3:
		for i in get_slide_collision_count():
			var n := get_slide_collision(i).get_normal()
			if n.y < 0.5:
				return n
		return Vector3.ZERO

	## Tras tocar una pared el cuerpo se separa de ella: rumbo dentro de ±81° de la normal (como un jugador que se aparta).
	func _rebotar(n: Vector3) -> void:
		var base := atan2(-n.z, n.x)
		var a := base + rng.randf_range(-0.9, 0.9) * PI / 2.0
		rumbo = Vector2(cos(a), sin(a))
		cuadros_rumbo = 0

	func _nuevo_rumbo() -> void:
		var a := rng.randf_range(0.0, TAU)
		rumbo = Vector2(cos(a), sin(a))
		cuadros_rumbo = 0

	func _physics_process(delta: float) -> void:
		if not activo:
			return
		var g := global_position
		var p := Vector2(g.x, -g.z)
		var pies := g.y - ALTO_CAPSULA_M / 2.0
		var st: Dictionary = estado.call(p)
		if not bool(st["nucleo"]):
			var nv := String(st["nivel"])
			if nv != "" and absf(pies - float(ys[nv])) <= 0.3:
				nivel = nv
			var piso := float(ys[nivel])
			if pies < piso - CAIDA_MAX_M and not en_caida:
				caidas += 1
				en_caida = true
				eventos.append({"tipo": "caida", "nivel": nivel, "p": p, "pies": pies})
				global_position = inicio
				velocity = Vector3.ZERO
				nivel = nivel_inicio
				_nuevo_rumbo()
				return
			if pies >= piso - CAIDA_MAX_M:
				en_caida = false
		feet_min = minf(feet_min, pies)
		cuadros_rumbo += 1
		var pared := _normal_pared()
		if pared != Vector3.ZERO:
			_rebotar(pared)
		elif cuadros_rumbo >= CAMBIO_RUMBO_CUADROS:
			_nuevo_rumbo()
		velocity.x = rumbo.x * VELOCIDAD_M_S
		velocity.z = -rumbo.y * VELOCIDAD_M_S
		if is_on_floor():
			velocity.y = 0.0
		else:
			velocity.y -= 9.8 * delta
		move_and_slide()
		pasos += 1
		cuadros_ventana += 1
		if pasos % CONTROL_EMBEBIDO == 0 and _embebida():
			embebidos += 1
			eventos.append({"tipo": "embebida", "nivel": nivel, "p": Vector2(global_position.x, -global_position.z)})
		if cuadros_ventana >= VENTANA_ATASCO:
			var d := global_position - ventana_pos
			d.y = 0.0
			if d.length() < DESPLAZA_ATASCO_M and not bool(estado.call(Vector2(g.x, -g.z))["nucleo"]):
				atascos += 1
				var choques := []
				for i in get_slide_collision_count():
					choques.append(String(get_slide_collision(i).get_collider().name))
				eventos.append({"tipo": "atasco", "nivel": nivel, "p": Vector2(global_position.x, -global_position.z), "choques": choques})
				_nuevo_rumbo()
			ventana_pos = global_position
			cuadros_ventana = 0
		if pasos >= PASOS_CAMINATA:
			activo = false
			hecho = true


func _ready() -> void:
	var escena := load(EDIFICIO_SCENE) as PackedScene
	if escena == null:
		_check(false, "existe la escena %s" % EDIFICIO_SCENE)
		_fin()
		return
	edificio = escena.instantiate() as Node3D
	add_child(edificio)
	b = edificio
	await b.navigation_ready()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_preparar()
	_test_suelo()
	_test_bordes()
	_test_fachada()
	await _test_caminata()
	_informe()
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


## Datos del plano: NPT de cada nivel, núcleos (escalera, descanso y ascensor) y recintos sin núcleo.
func _preparar() -> void:
	for nivel in LEVELS:
		_ys[nivel] = float(b.level_y(nivel))
		var lista: Array = []
		for codigo in _nucleos_de(nivel):
			lista.append(b.room_polygon(codigo))
		_nucleos[nivel] = lista
		for codigo in b.rooms_on(nivel):
			_recintos_plano.append({"codigo": codigo, "nivel": nivel, "poli": b.room_polygon(codigo),
				"nucleo": codigo in _nucleos_de(nivel)})


## Códigos de núcleo de un nivel: escalera, descanso (N1-R03 en N1) y ascensor. SS no tiene hueco de losa.
func _nucleos_de(nivel: String) -> Array:
	var out: Array = []
	if nivel == "SS":
		return out
	var cand := [nivel + "-ESCALERA", "N1-R03" if nivel == "N1" else nivel + "-DESCANSO", nivel + "-ASCENSOR"]
	for c in cand:
		if c in b.room_codes():
			out.append(c)
	return out


# ---- rayos y muestras ----

func _rayo(desde: Vector3, hasta: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(desde, hasta, 1)
	return edificio.get_world_3d().direct_space_state.intersect_ray(q)


## Primer impacto de la capa 1 bajo p (plano), desde level_y+1.0 hasta level_y-bajo. Vacío si no hay nada.
func _rayo_suelo(p: Vector2, y: float, bajo: float) -> Dictionary:
	return _rayo(Vector3(p.x, y + 1.0, -p.y), Vector3(p.x, y - bajo, -p.y))


static func _caminable(hit: Dictionary) -> bool:
	return not hit.is_empty() and float(hit["normal"].y) > 0.7


static func _es_piso(hit: Dictionary, y: float) -> bool:
	return _caminable(hit) and absf(float(hit["position"].y) - y) <= TOL_PISO_M


func _en_alguno(polis: Array, p: Vector2) -> bool:
	for poli in polis:
		if Geometry2D.is_point_in_polygon(p, poli):
			return true
	return false


static func _dist_borde(poli: PackedVector2Array, p: Vector2) -> float:
	var d := INF
	for i in poli.size():
		var a := poli[i]
		var c := poli[(i + 1) % poli.size()]
		var t := clampf((p - a).dot(c - a) / maxf((c - a).length_squared(), 1e-9), 0.0, 1.0)
		d = minf(d, (p - (a + (c - a) * t)).length())
	return d


## Rejilla de PASO_M dentro del polígono, a MARGEN_PARED_M o más de sus bordes.
func _muestras(poli: PackedVector2Array) -> Array:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for v in poli:
		lo = Vector2(minf(lo.x, v.x), minf(lo.y, v.y))
		hi = Vector2(maxf(hi.x, v.x), maxf(hi.y, v.y))
	var out: Array = []
	var y := lo.y + PASO_M / 2.0
	while y < hi.y:
		var x := lo.x + PASO_M / 2.0
		while x < hi.x:
			var p := Vector2(x, y)
			if Geometry2D.is_point_in_polygon(p, poli) and _dist_borde(poli, p) >= MARGEN_PARED_M:
				out.append(p)
			x += PASO_M
		y += PASO_M
	return out


func _plano(v: Vector3) -> Vector2:
	return Vector2(v.x, -v.z)


func _anotar(tipo: String, nivel: String, codigo: String, p: Vector2, y: float) -> void:
	_huecos.append({"tipo": tipo, "nivel": nivel, "codigo": codigo, "p": p, "y": y})


# ---- (a) suelo ----

func _test_suelo() -> void:
	print("Suelo: cada punto de cada recinto y cada vano tiene piso a la altura de su nivel (rejilla 0.25 m, margen 0.05 m)")
	if b == null:
		_check(false, "constructor creado")
		return
	var n_suelo := 0
	var n_vano := 0
	var fallos_suelo := 0
	var fallos_vano := 0
	var aberturas := {}
	for nivel in LEVELS:
		var y: float = _ys[nivel]
		var nucleos: Array = _nucleos.get(nivel, [])
		for codigo in b.rooms_on(nivel):
			var poli: PackedVector2Array = b.room_polygon(codigo)
			var pts := _muestras(poli)
			for p in pts:
				n_suelo += 1
				if _en_alguno(nucleos, p):
					# Dentro de un núcleo de escalera vale su rampa o descanso; sin él, es la abertura del hueco de escalera,
					# que el borde comprueba con barandilla (apartado Bordes).
					if not _caminable(_rayo_suelo(p, y, PROFUNDIDAD_NUCLEO_M)):
						aberturas[nivel] = int(aberturas.get(nivel, 0)) + 1
				elif not _suelo_ok(p, y):
					fallos_suelo += 1
					_anotar("suelo", nivel, codigo, p, y)
			for d in b.doors_of(codigo):
				var pv := _plano(d["centro"])
				n_vano += 1
				if _en_alguno(nucleos, pv):
					continue
				if not _suelo_ok(pv, y):
					fallos_vano += 1
					_anotar("vano", nivel, codigo, pv, y)
	print("  muestras: %d de suelo, %d de vano" % [n_suelo, n_vano])
	print("  aberturas de escalera (sin piso bajo ellas en 1.8 m; cubiertas por barandilla en Bordes): %s" % str(aberturas))
	_check(fallos_suelo == 0, "suelo: ningún punto de recinto sin piso (%d huecos)" % fallos_suelo)
	_check(fallos_vano == 0, "vanos: ningún vano sin piso bajo su paso (%d huecos)" % fallos_vano)


## Un punto dentro del volumen de un muro o antepecho (la pared va centrada en el borde del recinto) no es espacio caminable:
## el rayo cae sobre el muro y no cuenta como hueco.
static func _dentro_de_muro(hit: Dictionary, y: float) -> bool:
	return not hit.is_empty() and float(hit["position"].y) > y + 0.05 and String(hit["collider"].name).begins_with("Ventana_")


## Primer impacto bajo p ignorando las rampas y los suelos de escalera que pasan por encima (un tramo que sube sobre un
## recinto de planta baja no es su piso: el piso del recinto queda debajo).
func _rayo_sin_escalera(p: Vector2, y: float) -> Dictionary:
	var excluir: Array[RID] = []
	for _i in 4:
		var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, y + 1.0, -p.y), Vector3(p.x, y - 1.0, -p.y), 1, excluir)
		var hit: Dictionary = edificio.get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty() or float(hit["position"].y) <= y + 0.05 or not _es_escalera(hit["collider"]):
			return hit
		excluir.append(hit["rid"])
	return {}


static func _es_escalera(col: Object) -> bool:
	var nombre := String(col.name)
	return nombre.begins_with("Rampa_") or nombre.begins_with("Suelo_")


func _suelo_ok(p: Vector2, y: float) -> bool:
	var hit := _rayo_sin_escalera(p, y)
	return _es_piso(hit, y) or _dentro_de_muro(hit, y)


# ---- (b) bordes de huecos ----

func _test_bordes() -> void:
	print("Bordes: cada borde de hueco de escalera o ascensor sin piso por dentro tiene barandilla o pared de 0.9 m")
	if b == null:
		_check(false, "constructor creado")
		return
	var n_bordes := 0
	var fallos := 0
	for nivel in ["N1", "N2", "N3", "N4"]:
		var y: float = _ys[nivel]
		var nucleos: Array = _nucleos.get(nivel, [])
		for poli in nucleos:
			for i in poli.size():
				var a: Vector2 = poli[i]
				var c: Vector2 = poli[(i + 1) % poli.size()]
				var largo := a.distance_to(c)
				var n := maxi(1, ceili(largo / PASO_M))
				var d := (c - a).normalized()
				for k in n:
					var p := a.lerp(c, (k + 0.5) / float(n))
					var nrm := Vector2(d.y, -d.x)
					if Geometry2D.is_point_in_polygon(p + nrm * 0.05, poli):
						nrm = -nrm
					if _en_otro_nucleo(nivel, poli, p + nrm * 0.15):
						continue  # el otro lado es otro recinto del mismo hueco: no es borde del hueco
					if _caminable(_rayo_suelo(p - nrm * 0.15, y, PROFUNDIDAD_NUCLEO_M)):
						continue  # por dentro hay piso o rampa: no es un lado que caiga
					n_bordes += 1
					if not _barandilla(p, nrm, y):
						fallos += 1
						_anotar("borde", nivel, _codigo_de(nivel, poli), p, y)
	print("  bordes abiertos comprobados: %d" % n_bordes)
	_check(fallos == 0, "bordes de hueco: todos con barandilla o pared de 0.9 m (%d sin ella)" % fallos)


## true si q cae dentro de otro núcleo del mismo nivel (los núcleos que se solapan forman un único hueco).
func _en_otro_nucleo(nivel: String, poli: PackedVector2Array, q: Vector2) -> bool:
	for otro in _nucleos.get(nivel, []):
		if otro != poli and Geometry2D.is_point_in_polygon(q, otro):
			return true
	return false


func _codigo_de(nivel: String, poli: PackedVector2Array) -> String:
	for codigo in _nucleos_de(nivel):
		if b.room_polygon(codigo) == poli:
			return codigo
	return "?"


## Una barandilla o pared a 0.9 m de altura cruza el borde p (rayo horizontal desde fuera hacia dentro del hueco).
func _barandilla(p: Vector2, nrm: Vector2, y: float) -> bool:
	var h := y + ALTO_BARANDA_M
	var hit := _rayo(Vector3(p.x + nrm.x * 0.6, h, -(p.y + nrm.y * 0.6)), Vector3(p.x - nrm.x * 0.2, h, -(p.y - nrm.y * 0.2)))
	return not hit.is_empty() and _plano(hit["position"]).distance_to(p) <= ALCANCE_BORDE_M


# ---- (c) fachada ----

func _en_recintos(nivel: String, p: Vector2) -> bool:
	for r in _recintos_plano:
		if r["nivel"] == nivel and Geometry2D.is_point_in_polygon(p, r["poli"]):
			return true
	return false


## Normal del borde más cercano de poli en p, apuntando fuera del polígono.
func _normal_fuera(poli: PackedVector2Array, p: Vector2) -> Vector2:
	var mejor := INF
	var nrm := Vector2.RIGHT
	for i in poli.size():
		var a := poli[i]
		var c := poli[(i + 1) % poli.size()]
		var t := clampf((p - a).dot(c - a) / maxf((c - a).length_squared(), 1e-9), 0.0, 1.0)
		var dist := (p - (a + (c - a) * t)).length()
		if dist < mejor:
			mejor = dist
			var d := (c - a).normalized()
			nrm = Vector2(d.y, -d.x)
	if Geometry2D.is_point_in_polygon(p + nrm * 0.05, poli):
		nrm = -nrm
	return nrm


func _test_fachada() -> void:
	print("Fachada: ventanas y puertas exteriores de N2..N4 bloquean una cápsula que sale 1 m hacia fuera")
	if b == null:
		_check(false, "constructor creado")
		return
	var n_ventanas := 0
	var fallos_ventana := 0
	for hijo in edificio.get_children():
		if not String(hijo.name).begins_with("Ventana_"):
			continue
		var cuerpo := hijo as Node3D
		var cristal := cuerpo.get_node_or_null("Cristal") as MeshInstance3D
		if cristal == null:
			continue
		var nivel := String(cuerpo.name).split("_")[1]
		var eje := cristal.transform.basis.z
		var nrm := Vector2(eje.x, -eje.z).normalized()
		var c := Vector2(cristal.position.x, -cristal.position.z)  # el cuerpo queda en el origen; el centro, en el cristal
		var y: float = _ys[nivel]
		var fuera := nrm if not _en_recintos(nivel, c + nrm * 0.6) else -nrm
		n_ventanas += 1
		if _rayo_salida(c, fuera, y).is_empty():
			fallos_ventana += 1
			_anotar("exterior", nivel, String(cuerpo.name), c, y)
	var n_puertas := 0
	var fallos_puerta := 0
	var exentas := 0
	for codigo in b.room_codes():
		var nivel: String = b.room_level(codigo)
		var poli: PackedVector2Array = b.room_polygon(codigo)
		for d in b.doors_of(codigo):
			if String(d["hacia"]) != "EXTERIOR":
				continue
			if nivel in PLANTA_BAJA:
				exentas += 1
				continue
			var pv := _plano(d["centro"])
			n_puertas += 1
			var fuera := _normal_fuera(poli, pv)
			var y: float = _ys[nivel]
			if _rayo_salida(pv, fuera, y).is_empty():
				fallos_puerta += 1
				_anotar("exterior", nivel, codigo, pv, y)
	print("  ventanas: %d, puertas exteriores de N2..N4: %d (planta baja exenta: %d)" % [n_ventanas, n_puertas, exentas])
	_check(fallos_ventana == 0, "ventanas de fachada: cada una bloquea la salida (%d sin bloqueo)" % fallos_ventana)
	_check(fallos_puerta == 0, "puertas exteriores de N2..N4: cada una bloquea la salida (%d sin bloqueo)" % fallos_puerta)


## Rayo a 1.0 m de altura desde 0.6 m dentro del vano hasta 1.0 m fuera. Vacío si no hay nada que lo bloquee.
func _rayo_salida(c: Vector2, fuera: Vector2, y: float) -> Dictionary:
	var h := y + 1.0
	return _rayo(Vector3(c.x - fuera.x * 0.6, h, -(c.y - fuera.y * 0.6)), Vector3(c.x + fuera.x * 1.0, h, -(c.y + fuera.y * 1.0)))


# ---- (d) caminata aleatoria ----

## Estado de un punto (plano) para el caminante: si cae en un núcleo y, si no, el nivel del recinto donde está.
func _estado(p: Vector2) -> Dictionary:
	var nucleo := false
	for nivel in _nucleos:
		if _en_alguno(_nucleos[nivel], p):
			nucleo = true
	var nivel := ""
	if not nucleo:
		for r in _recintos_plano:
			if not bool(r["nucleo"]) and Geometry2D.is_point_in_polygon(p, r["poli"]):
				nivel = String(r["nivel"])
				break
	return {"nucleo": nucleo, "nivel": nivel}


func _area(poli: PackedVector2Array) -> float:
	var s := 0.0
	for i in poli.size():
		var p := poli[i]
		var q := poli[(i + 1) % poli.size()]
		s += p.x * q.y - q.x * p.y
	return absf(s) * 0.5


func _test_caminata() -> void:
	print("Caminata: una cápsula de 0.35 m x 1.8 m camina %d cuadros por nivel sin caer ni atascarse" % PASOS_CAMINATA)
	if b == null:
		_check(false, "constructor creado")
		return
	var cuerpo := Caminante.new()
	cuerpo.estado = Callable(self, "_estado")
	cuerpo.ys = _ys
	edificio.add_child(cuerpo)
	var caidas_tot := 0
	var atascos_tot := 0
	for i in LEVELS.size():
		var nivel: String = LEVELS[i]
		var mayor := ""
		var area_max := -1.0
		for r in _recintos_plano:
			if r["nivel"] == nivel and not bool(r["nucleo"]) and float(_area(r["poli"])) > area_max:
				area_max = _area(r["poli"])
				mayor = r["codigo"]
		if mayor == "":
			_check(false, "%s: hay un recinto donde empezar la caminata" % nivel)
			continue
		var c: Vector3 = b.room_center(mayor)
		cuerpo.rng.seed = 1000 + i
		cuerpo.caidas = 0
		cuerpo.atascos = 0
		cuerpo.pasos = 0
		cuerpo.feet_min = INF
		cuerpo.eventos = []
		cuerpo.nivel = nivel
		cuerpo.nivel_inicio = nivel
		cuerpo.inicio = c + Vector3(0.0, ALTO_CAPSULA_M / 2.0 + 0.3, 0.0)
		cuerpo.global_position = cuerpo.inicio
		cuerpo.velocity = Vector3.ZERO
		cuerpo.hecho = false
		cuerpo.activo = false
		for k in 30:
			await get_tree().physics_frame
		cuerpo.ventana_pos = cuerpo.global_position
		cuerpo.activo = true
		var tope := 0
		while not cuerpo.hecho and tope < PASOS_CAMINATA * 2:
			await get_tree().physics_frame
			tope += 1
		var ok := cuerpo.hecho
		print("  %s desde %s: %d cuadros, caídas %d, atascos %d, embebidos %d, pies mínimo %.2f m (piso %.2f)" % [nivel, mayor,
			cuerpo.pasos, cuerpo.caidas, cuerpo.atascos, cuerpo.embebidos, cuerpo.feet_min, _ys[nivel]])
		for e in cuerpo.eventos:
			_anotar("caminata", String(e["nivel"]), String(e["tipo"]), e["p"], float(_ys[e["nivel"]]))
			if e.has("choques"):
				print("    atasco en %s (%.2f, %.2f) choques: %s" % [nivel, e["p"].x, -e["p"].y, str(e["choques"])])
		caidas_tot += cuerpo.caidas
		atascos_tot += cuerpo.atascos
		_check(ok and cuerpo.caidas == 0 and cuerpo.atascos == 0 and cuerpo.embebidos == 0,
			"%s: la caminata completa sin caer más de %.1f m, sin atascarse ni meterse en la geometría (%d caídas, %d atascos, %d embebidos)" % [nivel, CAIDA_MAX_M, cuerpo.caidas, cuerpo.atascos, cuerpo.embebidos])
	cuerpo.queue_free()


# ---- informe ----

func _informe() -> void:
	var por := {}
	for h in _huecos:
		por[h["tipo"]] = int(por.get(h["tipo"], 0)) + 1
	print("Huecos encontrados (hasta %d líneas, de cada tipo por turnos):" % LISTA_MAX)
	var por_tipo := {}
	for h in _huecos:
		if not por_tipo.has(h["tipo"]):
			por_tipo[h["tipo"]] = []
		por_tipo[h["tipo"]].append(h)
	var indice := {}
	var impresos := 0
	while impresos < LISTA_MAX and impresos < _huecos.size():
		for tipo in por_tipo:
			var k: int = indice.get(tipo, 0)
			if k < por_tipo[tipo].size() and impresos < LISTA_MAX:
				var h: Dictionary = por_tipo[tipo][k]
				var p: Vector2 = h["p"]
				print("  HUECO %s %s %s x=%.2f z=%.2f y=%.2f" % [h["tipo"], h["nivel"], h["codigo"], p.x, -p.y, float(h["y"])])
				indice[tipo] = k + 1
				impresos += 1
	if _huecos.size() > impresos:
		print("  ... %d más" % (_huecos.size() - impresos))
	var cuenta := {}
	for h in _huecos:
		var clave := "%s %s %s" % [h["tipo"], h["nivel"], h["codigo"]]
		cuenta[clave] = int(cuenta.get(clave, 0)) + 1
	for clave in cuenta:
		print("  POR RECINTO %s: %d" % [clave, cuenta[clave]])
	print("HUECOS total=%d suelo=%d vano=%d borde=%d exterior=%d caminata=%d" % [_huecos.size(),
		int(por.get("suelo", 0)), int(por.get("vano", 0)), int(por.get("borde", 0)),
		int(por.get("exterior", 0)), int(por.get("caminata", 0))])
