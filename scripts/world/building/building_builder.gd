extends Node3D
## Edificio real de la Facultad (UNA Puno): se construye al arrancar desde las copias de docs/edificio/datos/
## (res://data/edificio/recintos.json y puertas_propuesta.json). La fuente de verdad son los docs; estas copias se
## regeneran a mano si cambian. Tareas: odd/tasks/edificio-real.md, T1 (S1, S2, S4) y T2 (escaleras, vanos y navegación).
##
## Mapeo de coordenadas (docs/edificio/03 §5 y 15 §3):
##   plano (x = Este, y = Norte; metros, origen en la esquina SO del semisótano) -> Godot (x = +X, z = -Y), y = altura.
##   Alturas: SS 0.00, N1 3.50, N2 7.00, N3 10.50, N4 14.00 (NPT, cara superior de la losa del nivel).
##   Losa de 0.25 m bajo el NPT; muros de 3.50 - 0.25 = 3.25 m sobre el NPT (14 §4.6).
##
## Qué construye: losas con hueco de escalera (como el visor), muros compartidos una vez con vanos de puerta (en todo
## muro que el vano cruce), las escaleras SS-N1-N2-N3-N4 (building_stairs.gd: rampas invisibles, escalones visibles,
## descansos, barandas), colisión StaticBody3D en la capa 1 (WALL_MASK del juego), un nodo por recinto con su código y
## la malla de navegación horneada al arrancar (NavigationRegion3D, agente de 0.35 m como el estudiante).
## No cambia main.tscn (T3). El ascensor no tiene hueco en la losa (L5, GDD: fuera de servicio).

const Data := preload("res://scripts/world/building/building_data.gd")
const Reg := preload("res://scripts/world/building/building_regularize.gd")
const Muros := preload("res://scripts/world/building/building_walls.gd")
const Losas := preload("res://scripts/world/building/building_slabs.gd")
const Geo := preload("res://scripts/world/building/building_geometry.gd")
const Esc := preload("res://scripts/world/building/building_stairs.gd")

const LEVELS := ["SS", "N1", "N2", "N3", "N4"]
## NPT de cada nivel (03 §5.1). La azotea (+17.50) no está en recintos.json: no se construye.
const NPT_M := {"SS": 0.0, "N1": 3.5, "N2": 7.0, "N3": 10.5, "N4": 14.0}
const ALTURA_PISO_M := 3.5     ## entrepiso piso a piso (03 §5.2)
const ESPESOR_LOSA_M := 0.25   ## losa de entrepiso (03 §5.2, Supuesto)
const ALTURA_MURO_M := ALTURA_PISO_M - ESPESOR_LOSA_M  ## 3.25 m (14 §4.6)
const CAPA_COLISION := 1       ## capa de muros y piso (WALL_MASK en scripts/world/furniture.gd)
const TEX_PARED := "res://assets_externos/texturas/paredes_pintadas/PaintedPlaster017_1K"
const TEX_CONCRETO := "res://assets_externos/texturas/concreto/Concrete034_1K"
const TEX_BALDOSA := "res://assets_externos/texturas/pisos_baldosas/Tiles140_1K"
const SPAN_PARED_M := 2.0      ## metros reales que cubre una imagen 1K (como building_textures.gd)
const SPAN_CONCRETO_M := 2.0
const SPAN_BALDOSA_M := 3.3
## Manual del visor para abrir la sala de trabajo N3 al hall (plantilla.html: SALA_AL_HALL).
const SALA_AL_HALL := {"N3": {"puerta": "N3-P06", "desde": "N3-R05", "modelo": "N2-P16"}}
## Agente de navegación: el fantasma (scripts/main.gd: cápsula de radio 0.4 m y 1.8 m de alto). Decisión del padre: con
## vanos de al menos 0.90 m (Data.ANCHO_MINIMO_JUEGO_M) caben el estudiante (0.35 m) y el fantasma (0.4 m).
const RADIO_AGENTE_M := 0.4
const ALTO_AGENTE_M := 1.8
const CELDA_NAV_M := 0.025     ## celda fina: con radio 0.4 m, el vano de 1.00 m deja 0.2 m libres; con 0.05 m la cuenta cierra mal en esquinas
const SUBIDA_NAV_M := 0.3      ## desnivel que se sube sin rampa (escalón); las escaleras son rampas de pendiente < 45°
const PENDIENTE_NAV_GRADOS := 45.0
const ENLACE_PUERTA_M := 0.5   ## cada enlace de puerta ancla a 0.5 m de la cara del vano, a cada lado
const SINCRO_NAV_MAX_CUADROS := 60  ## cuadros de física máximos para que el mapa resuelva la malla horneada

## Si es true, el constructor se arma en _ready(). Las pruebas pueden desactivarlo y llamar a build().
@export var construir_al_iniciar := true

## Se emite cuando la malla de navegación ya está sincronizada con el servidor (ver navigation_ready()).
signal navegacion_lista

var _rooms: Dictionary = {}       ## codigo -> recinto (ver building_data.gd)
var _orden := PackedStringArray()
var _por_nivel: Dictionary = {}   ## nivel -> PackedStringArray de códigos
var _muros: Dictionary = {}       ## nivel -> piezas de muro
var _niveles_datos: Dictionary = {}
var _informe: Dictionary = {}     ## lo que el visor registra en REGULARIZACION (para el informe)
var _stats: Dictionary = {}
var _errores := PackedStringArray()
var _plan_escalera: Dictionary = {}  ## plan de building_stairs.gd (vuelos, lados abiertos)
var _pares_puerta: Array = []        ## un par por vano: {id, a, b, p, n, nivel} (n: normal saliente de a)
var _nav_lista := false
var _mat_muro: StandardMaterial3D
var _mat_concreto: StandardMaterial3D
var _mat_baldosa: StandardMaterial3D
var _mat_vidrio: StandardMaterial3D
var _mat_pasamanos: StandardMaterial3D


func _ready() -> void:
	if construir_al_iniciar:
		build()


## Convierte un punto de plano (metros) y una altura a coordenadas de mundo de Godot.
static func plan_to_world(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, -p.y)


## Construye (o reconstruye) el edificio. Deja los datos en memoria y los nodos bajo este Node3D.
## La malla de navegación se hornea al final; navigation_ready() espera a que esté lista.
func build() -> void:
	var t0 := Time.get_ticks_msec()
	for hijo in get_children():
		remove_child(hijo)
		hijo.free()
	_errores = PackedStringArray()
	_rooms = {}
	_orden = PackedStringArray()
	_por_nivel = {}
	_muros = {}
	_nav_lista = false
	_informe = {"revertidos": [], "reparados": [], "vestibulos": [], "vestibulos_rechazados": [],
		"puertas_trasladadas": [], "salas_abiertas": [], "salas_rechazadas": [], "ascensores": [], "entrada_r01": null}
	var datos: Dictionary = Data.cargar()
	if not datos["ok"]:
		_errores.append(String(datos["error"]))
		_publicar_stats(t0)
		return
	_niveles_datos = datos["niveles"]
	var rooms: Array = datos["recintos"]
	for nivel in LEVELS:
		Reg.regularizar_nivel(rooms, nivel, _informe)
	for nivel in SALA_AL_HALL:
		Reg.abrir_sala_al_hall(rooms, nivel, SALA_AL_HALL[nivel], _informe)
	Reg.reubicar_entrada_r01(rooms, _informe)
	Reg.entrada_ascensores_oeste(rooms, LEVELS, _informe)
	for nivel in LEVELS:
		_por_nivel[nivel] = []
	for r in rooms:
		_rooms[r["codigo"]] = r
		_orden.append(r["codigo"])
		_por_nivel[r["nivel"]].append(r["codigo"])
	_pares_puerta = _pares_de_puertas(rooms)
	var contornos := {}
	for nivel in LEVELS:
		if _niveles_datos.has(nivel):
			contornos[nivel] = _niveles_datos[nivel]["contorno"]
	_plan_escalera = Esc.planear(rooms, contornos, NPT_M)
	for e in _plan_escalera["errores"]:
		_errores.append(String(e))
	var geo: Dictionary = Esc.geometria(_plan_escalera)
	_crear_materiales()
	var total_muros := 0
	for nivel in LEVELS:
		if not _niveles_datos.has(nivel):
			_errores.append("falta el nivel %s en recintos.json" % nivel)
			continue
		var nd: Dictionary = _niveles_datos[nivel]
		var npt: float = NPT_M[nivel]
		if absf(float(nd["npt_m"]) - npt) > 0.01:
			_errores.append("NPT de %s en el dato (%.2f) distinto de 03 §5 (%.2f)" % [nivel, nd["npt_m"], npt])
		var rs_nivel: Array = []
		for r in rooms:
			if r["nivel"] == nivel:
				rs_nivel.append(r)
		var reglas := Esc.reglas(_plan_escalera, nivel)
		var muros: Dictionary = Muros.piezas(rs_nivel, nd["espesor_exterior_m"], nd["espesor_interior_m"], ALTURA_MURO_M, reglas)
		var piezas: Array = muros["piezas"]
		piezas.append_array(Esc.barandas(_plan_escalera, nivel, muros["aberturas"]))
		for m in geo["muros"]:
			if m["nivel"] == nivel:
				piezas.append(m)
		_muros[nivel] = piezas
		total_muros += piezas.size()
		var hueco := _hueco_losa(nivel)
		var nucleo := _codigos_nucleo(nivel)
		var extras: Array = []
		for r in rs_nivel:
			if r["codigo"] in nucleo:
				continue
			var fuera := false
			for v in r["vertices"]:
				if not (Geo.dentro(nd["contorno"], v) or Geo.dist_borde(nd["contorno"], v) <= 0.05):
					fuera = true
			if fuera:
				extras.append(r["vertices"])  # recinto fuera del contorno: losa propia (visor)
		var losa: Dictionary = Losas.construir(nd["contorno"], hueco, extras, npt, ESPESOR_LOSA_M)
		if String(losa["error"]) != "":
			_errores.append("%s: %s" % [nivel, losa["error"]])
		_nodos_losa(nivel, losa)
		_nodos_muros(nivel, piezas, npt)
	_nodos_escalera(geo)
	_nodos_recintos()
	_publicar_stats(t0, total_muros)
	_stats["escaleras"] = geo["rampas"].size()
	_stats["escalones"] = _contar_escalones(geo)
	_stats["suelos_escalera"] = geo["suelos"].size()
	_stats["lados_abiertos"] = _plan_escalera["abiertos"].size()
	_stats["barandas"] = _contar_tipo(total_piezas_muros(), "baranda")
	var ms_nav := _hornear_navegacion()
	_stats["nav_bake_ms"] = ms_nav
	_stats["puertas_ensanchadas"] = _puertas_ensanchadas(rooms)
	_sincronizar_navegacion()


# ---- API pública ----

func stats() -> Dictionary:
	return _stats.duplicate()


func informe() -> Dictionary:
	return _informe.duplicate(true)


## true cuando la malla de navegación ya está horneada y sincronizada (ver navigation_ready()).
func navigation_is_ready() -> bool:
	return _nav_lista


## Espera a que la malla de navegación esté horneada y sincronizada en el mapa del mundo (ver build()).
func navigation_ready() -> void:
	if _nav_lista:
		return
	await navegacion_lista


func room_codes() -> PackedStringArray:
	return _orden


func room_level(codigo: String) -> String:
	return String(_rooms[codigo]["nivel"]) if _rooms.has(codigo) else ""


func rooms_on(nivel: String) -> PackedStringArray:
	return PackedStringArray(_por_nivel.get(nivel, []))


func level_y(nivel: String) -> float:
	return float(NPT_M.get(nivel, 0.0))


## Polígono del recinto en metros de plano, ya regularizado (el mismo que usan los muros).
func room_polygon(codigo: String) -> PackedVector2Array:
	if not _rooms.has(codigo):
		return PackedVector2Array()
	return PackedVector2Array(_rooms[codigo]["vertices"])


## Centroide del recinto sobre su piso. Si el centroide cae fuera (recintos en L), el centro del mayor triángulo
## de su triangulación, que siempre queda dentro del polígono.
func room_center(codigo: String) -> Vector3:
	if not _rooms.has(codigo):
		return Vector3.ZERO
	var r: Dictionary = _rooms[codigo]
	return plan_to_world(_centro_interior(r["vertices"]), level_y(r["nivel"]))


## Vanos del recinto: [{id, hacia, ancho_m, supuesto, centro_plan (Vector2), centro (Vector3 sobre el piso)}].
func doors_of(codigo: String) -> Array:
	var out: Array = []
	if not _rooms.has(codigo):
		return out
	var r: Dictionary = _rooms[codigo]
	for p in r["puertas"]:
		out.append({"id": p["id"], "hacia": p["hacia"], "ancho_m": p["ancho_m"], "supuesto": p["supuesto"],
			"centro_plan": p["centro_m"], "centro": plan_to_world(p["centro_m"], level_y(r["nivel"]))})
	return out


## Piezas de muro de un nivel (con vanos): [{a, b, centro, largo, espesor, altura, base, angulo, interior, salas}] en plano.
## altura y base son relativas al NPT del nivel; base < 0 en los muros de caja y descanso (bajan media planta).
func wall_segments(nivel: String) -> Array:
	return _muros.get(nivel, [])


## Núcleo de escalera de un nivel: polígonos de su ESCALERA y del descanso que recibe.
func stair_polygons(nivel: String) -> Array:
	var out: Array = []
	for codigo in _codigos_nucleo(nivel):
		out.append(room_polygon(codigo))
	return out


## Polígono del ascensor de un nivel, o vacío si no existe. Su losa no tiene hueco (L5).
func elevator_polygon(nivel: String) -> PackedVector2Array:
	return room_polygon(nivel + "-ASCENSOR")


## Ruta a pie de la escalera que sube desde `nivel` (SS, N1, N2 o N3) al siguiente: franja del nivel de abajo, tramo 1,
## descanso, tramo 2 y franja del nivel de arriba (coordenadas de mundo, puntos en orden de paso).
## Vacía si no hay escalera desde ese nivel.
func stair_route(nivel: String) -> PackedVector3Array:
	return Esc.ruta(_plan_escalera, nivel)


## Lados abiertos de escalera: [{nivel, escalera, circulacion, p, q}] en plano (metros).
func open_sides() -> Array:
	var out: Array = []
	for ab in _plan_escalera.get("abiertos", []):
		out.append({"nivel": ab["nivel"], "escalera": ab["a"], "circulacion": ab["b"], "p": ab["p"], "q": ab["q"]})
	return out


# ---- geometría por nivel ----

## Códigos del núcleo de escalera de un nivel: su escalera y el descanso que llega a ella (SS: sin hueco).
## N1: su escalera y N1-R03 (descanso de SS); N2..N4: escalera y su descanso (DESCANSO).
func _codigos_nucleo(nivel: String) -> Array:
	var out: Array = []
	if not _por_nivel.has(nivel):
		return out
	var esc := nivel + "-ESCALERA"
	if _rooms.has(esc):
		out.append(esc)
	if nivel != "SS":
		var desc := "N1-R03" if nivel == "N1" else nivel + "-DESCANSO"
		if _rooms.has(desc):
			out.append(desc)
	return out


## Hueco de la losa: envolvente de los recintos del núcleo; el visor no lo hace en SS (no hay hueco en planta baja).
func _hueco_losa(nivel: String) -> Array:
	if nivel == "SS":
		return []
	var pts: Array = []
	for codigo in _codigos_nucleo(nivel):
		pts.append_array(_rooms[codigo]["vertices"])
	if pts.is_empty():
		return []
	return Geo.envolvente(pts)


## Punto interior representativo (ver room_center).
static func _centro_interior(poli: Array) -> Vector2:
	var a := 0.0
	var c := Vector2.ZERO
	for i in poli.size():
		var p: Vector2 = poli[i]
		var q: Vector2 = poli[(i + 1) % poli.size()]
		var f := p.x * q.y - q.x * p.y
		a += f
		c += (p + q) * f
	if absf(a) > 1e-9:
		c /= 3.0 * a
		if Geo.dentro(poli, c):
			return c
	var idx: PackedInt32Array = Geometry2D.triangulate_polygon(PackedVector2Array(poli))
	var mejor := Vector2.ZERO
	var mejor_area := -1.0
	for i in range(0, idx.size(), 3):
		var t0: Vector2 = poli[idx[i]]
		var t1: Vector2 = poli[idx[i + 1]]
		var t2: Vector2 = poli[idx[i + 2]]
		var area := absf(Geo.area_firmada([t0, t1, t2]))
		if area > mejor_area:
			mejor_area = area
			mejor = (t0 + t1 + t2) / 3.0
	return mejor


# ---- nodos ----

func _crear_materiales() -> void:
	_mat_muro = _material_textura(TEX_PARED, SPAN_PARED_M, false)
	_mat_concreto = _material_textura(TEX_CONCRETO, SPAN_CONCRETO_M, false)
	_mat_baldosa = _material_textura(TEX_BALDOSA, SPAN_BALDOSA_M, true)
	_mat_vidrio = StandardMaterial3D.new()
	_mat_vidrio.albedo_color = Color(0.62, 0.78, 0.85, 0.4)
	_mat_vidrio.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_vidrio.roughness = 0.2
	_mat_pasamanos = StandardMaterial3D.new()
	_mat_pasamanos.albedo_color = Color(0.42, 0.44, 0.48)
	_mat_pasamanos.roughness = 0.4


func _material_textura(base: String, span_m: float, doble_cara: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var color := load(base + "_Color.jpg") as Texture2D
	if color == null:
		_errores.append("falta la textura %s_Color.jpg" % base)
	m.albedo_texture = color
	m.normal_enabled = true
	m.normal_texture = load(base + "_NormalGL.jpg") as Texture2D
	m.roughness_texture = load(base + "_Roughness.jpg") as Texture2D
	m.roughness = 1.0
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / span_m
	if doble_cara:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _nodos_losa(nivel: String, losa: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "Losa_" + nivel
	body.collision_layer = CAPA_COLISION
	var mi := MeshInstance3D.new()
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = losa["faces"]
	arrays[Mesh.ARRAY_NORMAL] = losa["normals"]
	var malla := ArrayMesh.new()
	if not (losa["faces"] as PackedVector3Array).is_empty():
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mi.mesh = malla
	mi.material_override = _mat_concreto if nivel == "SS" else _mat_baldosa
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(losa["faces"])
	forma.backface_collision = true
	var cs := CollisionShape3D.new()
	cs.shape = forma
	body.add_child(mi)
	body.add_child(cs)
	add_child(body)


func _nodos_muros(nivel: String, piezas: Array, npt: float) -> void:
	var body := StaticBody3D.new()
	body.name = "Muros_" + nivel
	body.collision_layer = CAPA_COLISION
	var mat := _mat_concreto if nivel == "SS" else _mat_muro
	for p in piezas:
		var y_centro := npt + float(p["base"]) + float(p["altura"]) / 2.0
		var xf := Transform3D(Basis(Vector3.UP, float(p["angulo"])),
			Vector3(p["centro"].x, y_centro, -p["centro"].y))
		var tam := Vector3(float(p["largo"]), float(p["altura"]), float(p["espesor"]))
		var caja := BoxShape3D.new()
		caja.size = tam
		var cs := CollisionShape3D.new()
		cs.shape = caja
		cs.transform = xf
		var bm := BoxMesh.new()
		bm.size = tam
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.transform = xf
		mi.material_override = mat
		var tipo := String(p.get("tipo", ""))
		if tipo == "baranda":
			mi.material_override = _mat_vidrio
		elif tipo == "pasamanos":
			mi.material_override = _mat_pasamanos
		body.add_child(cs)
		body.add_child(mi)
	add_child(body)


## Suelos (franja, descanso, puente y carril sur de N4) y tramos de escalera: rampa de colisión invisible y escalones
## visibles sin colisión (como scripts/world/stair_ramps.gd). Todo en la capa 1.
func _nodos_escalera(geo: Dictionary) -> void:
	for s in geo["suelos"]:
		var pts: PackedVector3Array = s["puntos"]
		var esp := float(s["espesor"])
		var body := StaticBody3D.new()
		body.name = "Suelo_" + String(s["nombre"]).replace(" ", "_")
		body.collision_layer = CAPA_COLISION
		body.add_child(_forma_convexa(pts, esp))
		body.add_child(_malla_superficie(pts, _mat_baldosa))
		add_child(body)
	for r in geo["rampas"]:
		var pts: PackedVector3Array = r["puntos"]
		var body := StaticBody3D.new()
		body.name = "Rampa_" + String(r["nombre"])
		body.collision_layer = CAPA_COLISION
		body.add_child(_forma_convexa(pts, float(r["espesor"])))
		for paso in r["pasos"]:
			var bm := BoxMesh.new()
			bm.size = paso["tam"]
			var mi := MeshInstance3D.new()
			mi.mesh = bm
			mi.transform = paso["xf"]
			mi.material_override = _mat_baldosa
			body.add_child(mi)
		add_child(body)


## Cuerpo convexo de la superficie pts (planas) y su grosor bajo ella.
func _forma_convexa(pts: PackedVector3Array, grosor: float) -> CollisionShape3D:
	var todos := PackedVector3Array(pts)
	for p in pts:
		todos.append(p - Vector3(0.0, grosor, 0.0))
	var forma := ConvexPolygonShape3D.new()
	forma.points = todos
	var cs := CollisionShape3D.new()
	cs.shape = forma
	return cs


## Malla de la cara superior de un polígono convexo (abanico desde el primer vértice), visible desde arriba.
func _malla_superficie(pts: PackedVector3Array, material: Material) -> MeshInstance3D:
	var verts := PackedVector3Array()
	var normales := PackedVector3Array()
	var normal := (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
	if normal.y < 0.0:
		normal = -normal
	for k in range(1, pts.size() - 1):
		verts.append(pts[0])
		verts.append(pts[k])
		verts.append(pts[k + 1])
		normales.append(normal)
		normales.append(normal)
		normales.append(normal)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normales
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = material
	return mi


func _nodos_recintos() -> void:
	var raiz := Node3D.new()
	raiz.name = "Recintos"
	add_child(raiz)
	for codigo in _orden:
		var r: Dictionary = _rooms[codigo]
		var centro_plano := _centro_interior(r["vertices"])
		var n := Node3D.new()
		n.name = codigo
		n.position = plan_to_world(centro_plano, level_y(r["nivel"]))
		n.set_meta("nivel", r["nivel"])
		n.set_meta("tipo", r["tipo"])
		n.set_meta("poligono", PackedVector2Array(r["vertices"]))
		n.set_meta("centro_plano", centro_plano)
		raiz.add_child(n)


## Malla de navegación horneada desde la geometría de capa 1 (muros, losas, escaleras). Devuelve el tiempo en ms.
func _hornear_navegacion() -> int:
	var t0 := Time.get_ticks_usec()
	for hijo in get_children():
		if hijo is NavigationRegion3D:
			remove_child(hijo)
			hijo.free()
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = CAPA_COLISION
	nm.cell_size = CELDA_NAV_M
	nm.cell_height = CELDA_NAV_M
	nm.agent_radius = RADIO_AGENTE_M
	nm.agent_height = ALTO_AGENTE_M
	nm.agent_max_climb = SUBIDA_NAV_M
	nm.agent_max_slope = PENDIENTE_NAV_GRADOS
	var fuente := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, fuente, self)
	NavigationServer3D.bake_from_source_geometry_data(nm, fuente)
	var region := NavigationRegion3D.new()
	region.name = "NavegacionEdificio"
	region.navigation_mesh = nm
	add_child(region)
	return int((Time.get_ticks_usec() - t0) / 1000)


## Enlaces de navegación por tramo (NavigationLink3D, bidireccionales): cada rellano se une al piso de la franja de abajo
## y a la de arriba. No dependen del horneado bajo las escaleras superpuestas (un tramo sobre otro); las rampas siguen
## horneadas para el movimiento local. Devuelve el número de enlaces creados.
func _crear_enlaces_escalera(mapa: RID) -> int:
	var n := 0
	for nivel in ["SS", "N1", "N2", "N3"]:
		var ruta: PackedVector3Array = Esc.ruta(_plan_escalera, nivel)
		if ruta.size() < 7:
			continue
		# ruta: [franja de abajo, carril sur, fin tramo 1, rellano, inicio tramo 2, fin tramo 2, franja de arriba]
		var pares := [[ruta[0], ruta[3], "a"], [ruta[3], ruta[ruta.size() - 1], "b"]]
		for par in pares:
			# Cada extremo se ancla al punto de la malla horneada más cercano (un punto fuera de la malla no enlaza).
			var inicio := _sobre_malla(mapa, par[0])
			var fin := _sobre_malla(mapa, par[1])
			var enlace := NavigationLink3D.new()
			enlace.name = "Enlace_%s_%s" % [nivel, par[2]]
			enlace.start_position = inicio
			enlace.end_position = fin
			enlace.bidirectional = true
			enlace.enabled = true
			add_child(enlace)
			n += 1
	return n


## Un par por vano del dato (un id cuenta una vez): la sala de origen (a) y la de destino (b), y la normal saliente de a en
## el vano. Los vanos exteriores no tienen sala al otro lado y no entran.
func _pares_de_puertas(rooms: Array) -> Array:
	var out: Array = []
	var vistos := {}
	for r in rooms:
		for pu in r["puertas"]:
			var id := String(pu["id"])
			var hacia := String(pu["hacia"])
			if vistos.has(id) or hacia == "EXTERIOR" or not _rooms.has(hacia):
				continue
			vistos[id] = true
			var p: Vector2 = pu["centro_m"]
			out.append({"id": id, "a": r["codigo"], "b": hacia, "p": p,
				"n": _normal_saliente(r["vertices"], p), "nivel": r["nivel"]})
	return out


## Normal saliente del borde más cercano de un polígono antihorario en el punto p (plano, unitaria).
static func _normal_saliente(verts: Array, p: Vector2) -> Vector2:
	var mejor := INF
	var n := Vector2.RIGHT
	for e in Geo.aristas(verts):
		var d: float = Geo.dist_seg(p, e[0], e[1])
		if d < mejor:
			mejor = d
			var dir: Vector2 = (e[1] - e[0]).normalized()
			n = Vector2(dir.y, -dir.x)
	return n


## Enlaces de puerta (NavigationLink3D bidireccionales): uno por vano, de un lado al otro, a ENLACE_PUERTA_M de la cara del
## vano; cada extremo se ancla a la malla horneada más cercana. Así la conexión entre salas no depende del horneado de un
## vano estrecho. Devuelve el número de enlaces.
func _crear_enlaces_puertas(mapa: RID) -> int:
	var n := 0
	for par in _pares_puerta:
		var y: float = level_y(String(par["nivel"]))
		var p: Vector2 = par["p"]
		var nrm: Vector2 = par["n"]
		var enlace := NavigationLink3D.new()
		enlace.name = "EnlacePuerta_%s" % String(par["id"])
		enlace.start_position = _sobre_malla(mapa, plan_to_world(p - nrm * ENLACE_PUERTA_M, y))
		enlace.end_position = _sobre_malla(mapa, plan_to_world(p + nrm * ENLACE_PUERTA_M, y))
		enlace.bidirectional = true
		enlace.enabled = true
		add_child(enlace)
		n += 1
	return n


## Punto de la malla horneada más cercano a p (si está a menos de 1 m; si no, p).
func _sobre_malla(mapa: RID, p: Vector3) -> Vector3:
	var q := NavigationServer3D.map_get_closest_point(mapa, p)
	return q if q.distance_to(p) < 1.0 else p


## Vanos del dato más estrechos que el mínimo de juego (ensanchados): cuántos vanos (ids únicos) y su ancho original.
func _puertas_ensanchadas(rooms: Array) -> Dictionary:
	var out := {}
	for r in rooms:
		for p in r["puertas"]:
			var dato := float(p.get("ancho_dato_m", p["ancho_m"]))
			if dato < Data.ANCHO_MINIMO_JUEGO_M - 1e-6:
				out[String(p["id"])] = dato
	return out


## Marca la navegación lista cuando el mapa ya resuelve un punto de la malla (el servidor incorpora la región en un
## cuadro posterior al horneado y a veces tarda más de uno: se fuerza la sincronización cuadro a cuadro, con un máximo).
func _sincronizar_navegacion() -> void:
	if not is_inside_tree():
		_nav_lista = true
		navegacion_lista.emit()
		return
	var mapa := get_world_3d().navigation_map
	var sonda := room_center("N1-HALL")
	for i in SINCRO_NAV_MAX_CUADROS:
		await get_tree().physics_frame
		NavigationServer3D.map_force_update(mapa)
		# Consultar solo tras la primera sincronización del mapa: antes el servidor registra un ERROR (NavigationServer).
		if NavigationServer3D.map_get_iteration_id(mapa) > 0 and NavigationServer3D.map_get_closest_point(mapa, sonda).distance_to(sonda) < 0.5:
			break
	# Enlaces de escalera: se anclan a la malla ya sincronizada y el mapa se vuelve a sincronizar con ellos.
	_stats["enlaces_escalera"] = _crear_enlaces_escalera(mapa)
	_stats["enlaces_puertas"] = _crear_enlaces_puertas(mapa)
	_stats["enlaces"] = int(_stats["enlaces_escalera"]) + int(_stats["enlaces_puertas"])
	NavigationServer3D.map_force_update(mapa)
	await get_tree().physics_frame
	_nav_lista = true
	navegacion_lista.emit()


func total_piezas_muros() -> Array:
	var out: Array = []
	for nivel in LEVELS:
		out.append_array(_muros.get(nivel, []))
	return out


func _contar_tipo(piezas: Array, tipo: String) -> int:
	var n := 0
	for p in piezas:
		if String(p.get("tipo", "")) == tipo:
			n += 1
	return n


func _contar_escalones(geo: Dictionary) -> int:
	var n := 0
	for r in geo["rampas"]:
		n += (r["pasos"] as Array).size()
	return n


func _publicar_stats(t0: int, muros: int = 0) -> void:
	_stats = {
		"build_ms": Time.get_ticks_msec() - t0,
		"errores": _errores,
		"recintos": _orden.size(),
		"muros": muros,
		"losas": LEVELS.size(),
	}
