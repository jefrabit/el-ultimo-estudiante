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
## Qué construye: losas con el hueco exacto de cada escalera (S9, no su envolvente) y piso en todo recinto, parches bajo los
## vanos, barandillas en los bordes de los huecos, plazas a la salida de planta baja, muros compartidos una vez con vanos de puerta (en todo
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
const PLANTA_BAJA := ["SS", "N1"]
const PLAZA_PROFUNDA_M := 3.0  ## plaza de una salida de planta baja: hacia fuera (S9)
const PLAZA_MARGEN_M := 0.5     ## a cada lado del vano de la salida  ## puertas a la fachada de estos niveles son el acceso real (S9); en el resto, cristal
const TEX_PARED := "res://assets_externos/texturas/paredes_pintadas/PaintedPlaster017_1K"
const TEX_CONCRETO := "res://assets_externos/texturas/concreto/Concrete034_1K"
const TEX_BALDOSA := "res://assets_externos/texturas/pisos_baldosas/Tiles140_1K"
const SPAN_PARED_M := 2.0      ## metros reales que cubre una imagen 1K (como building_textures.gd)
const SPAN_CONCRETO_M := 2.0
const SPAN_BALDOSA_M := 3.3
## Ambientación (odd/tasks/edificio-ambientado.md, T2; S2, S4). Alturas sobre el NPT de cada planta.
const AZOTEA_M := 17.5          ## cara superior de la cubierta (brief: roof slab at +17.50); la losa baja a 17.25, sobre los muros de N4
const ALTURA_LIBRE_M := 2.70    ## altura libre de cada planta: placa acústica del techo (brief: 2.70 m)
const ALTURA_LUMINARIA_M := 2.55  ## luz de techo de sala, justo bajo la placa
const ALTURA_EMERGENCIA_M := 2.35 ## luz roja de emergencia de pasillo y vestíbulo
const OFFSET_PISO_M := 0.004    ## acabado del piso sobre la losa (sin z-fighting)
const ANTEPECHO_M := 0.9        ## alféizar de las ventanas (brief: ~0.90 m)
const ALTURA_VENTANA_M := 1.5   ## alto del vano acristalado (0.90 -> 2.40 m)
const DINTEL_M := 2.25          ## alto libre de una puerta interior; encima, un dintel de muro
const TINTE_FACHADA := Color(0.85, 0.85, 0.97)  ## concreto tintado a violeta grisáceo (#6b6b7a sobre la textura)
const TINTE_TECHO := Color(0.93, 0.93, 0.91)    ## placa acústica (pintura clara)
const COLOR_ORO := Color(0.9, 0.72, 0.3)        ## letras doradas del letrero
const COLUMNA_RADIO_M := 0.2
const COLUMNAS_MAX := 4
const PASO_MUESTRA_M := 0.5     ## rejilla con la que se buscan posiciones de luces y columnas
const VESTIBULO := "N1-HALL"
const LETRERO := "ESCUELA PROFESIONAL DE INGENIERÍA DE SISTEMAS"
## Salas de los pasos 2, 4 y 6 (main.gd DARK_STEPS, GDD 10): sin luz propia, ni luz a menos de RADIO_OSCURO_M de su polígono.
const SALAS_OSCURAS := ["N3-R01", "N2-DATACENTER", "SS-DEPLIMPIEZA"]
const RADIO_OSCURO_M := 7.0     ## test_bloque_c exige 7 m de oscuridad alrededor de esos puntos
const TIPOS_AMUEBLABLES := ["aula", "laboratorio", "oficina", "sala", "sshh", "data_center", "deposito", "auditorio", "otro"]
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
var _mat_acero_rojo: StandardMaterial3D
var _mat_fachada: StandardMaterial3D
var _mat_techo: StandardMaterial3D
var _mat_piso_porcelana: StandardMaterial3D
var _mat_piso_vinilo: StandardMaterial3D
var _mat_piso_sshh: StandardMaterial3D
var _mat_piso_deposito: StandardMaterial3D
var _mat_marco: StandardMaterial3D
var _mat_alfeizar: StandardMaterial3D
var _mat_columna: StandardMaterial3D
var _mat_marco_puerta: StandardMaterial3D
var _mat_luminaria: StandardMaterial3D
var _mat_luminaria_roja: StandardMaterial3D
var _ventanas: Dictionary = {}     ## nivel -> vanos de fachada (building_walls.gd)
var _extras_nivel: Dictionary = {} ## nivel -> recintos fuera del contorno (losa propia)
var _luces_nivel: Dictionary = {}  ## nivel -> luces de sala y de emergencia creadas
var _sin_luz := PackedStringArray() ## salas amueblables sin luz: no cabe ninguna posición a RADIO_OSCURO_M de las salas oscuras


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
	_ventanas = {}
	_extras_nivel = {}
	_luces_nivel = {}
	_sin_luz = PackedStringArray()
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
		reglas["ventanas"] = true  # vanos de fachada (S4)
		var muros: Dictionary = Muros.piezas(rs_nivel, nd["espesor_exterior_m"], nd["espesor_interior_m"], ALTURA_MURO_M, reglas)
		var piezas: Array = muros["piezas"]
		piezas.append_array(Esc.barandas(_plan_escalera, nivel, muros["aberturas"]))
		for m in geo["muros"]:
			if m["nivel"] == nivel:
				piezas.append(m)
		piezas.append_array(_barandas_huecos(nivel, geo))
		piezas.append_array(_barandas_plazas(nivel, rs_nivel))
		_muros[nivel] = piezas
		_ventanas[nivel] = muros["ventanas"]
		total_muros += piezas.size()
		var hueco := _hueco_losa(nivel)
		var nucleo := _codigos_nucleo(nivel)
		# Pisos de recinto (S9): todo recinto que no es núcleo de escalera lleva su piso, también el ascensor (fuera de servicio,
		# L5: su losa va cerrada) y lo que se sale del contorno. La losa del contorno cubre el resto, sin el hueco de la envolvente.
		var extras: Array = []
		for r in rs_nivel:
			if not (r["codigo"] in nucleo):
				extras.append(r["vertices"])
		extras.append_array(_parches_puertas(rs_nivel, nucleo))
		var losa: Dictionary = Losas.construir(nd["contorno"], hueco, extras, npt, ESPESOR_LOSA_M)
		if String(losa["error"]) != "":
			_errores.append("%s: %s" % [nivel, losa["error"]])
		_extras_nivel[nivel] = extras
		_nodos_losa("Losa_" + nivel, losa, _mat_concreto)
		_nodos_plazas(nivel, rs_nivel, npt)
		_nodos_muros(nivel, piezas, npt)
		_nodos_ventanas(nivel, muros["ventanas"], npt)
		_nodos_acabados(nivel, rs_nivel, npt, nucleo)
		_luces_nivel[nivel] = _nodos_luces(nivel, rs_nivel, npt, nucleo)
	if _niveles_datos.has("N4"):
		# Azotea (S4): cubierta sobre los muros de N4, cara superior a +17.50 (los muros de N4 terminan en 17.25).
		var azotea: Dictionary = Losas.construir(_niveles_datos["N4"]["contorno"], [], _extras_nivel.get("N4", []), AZOTEA_M, ESPESOR_LOSA_M)
		if String(azotea["error"]) != "":
			_errores.append("azotea: %s" % azotea["error"])
		_nodos_losa("Azotea", azotea, _mat_fachada)
	_nodos_escalera(geo)
	_nodos_recintos()
	_nodos_puertas(rooms)
	_nodos_columnas(VESTIBULO)
	_nodos_letrero(VESTIBULO)
	_publicar_stats(t0, total_muros)
	_stats["luces"] = _luces_nivel.duplicate()
	var luces_total := 0
	for n in _luces_nivel.values():
		luces_total += int(n)
	_stats["luces_total"] = luces_total
	var cuenta_v := {}
	for nivel in LEVELS:
		cuenta_v[nivel] = (_ventanas.get(nivel, []) as Array).size()
	_stats["ventanas"] = cuenta_v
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


## Barandillas en los bordes de los huecos de escalera que dan a un vacío (S9): un borde de un núcleo sin piso ni rampa
## por dentro, que no es un lado abierto hacia la circulación, ni va junto a un vano, ni es el límite compartido con otro
## núcleo, lleva un panel de 0.95 m (como las barandas de la escalera). Devuelve piezas de muro con base relativa al NPT.
func _barandas_huecos(nivel: String, geo: Dictionary) -> Array:
	var out: Array = []
	var pisos: Array = []
	for s in geo["suelos"]:
		pisos.append(_plano_de(s["puntos"]))
	for r in geo["rampas"]:
		pisos.append(_plano_de(r["puntos"]))
	var nucleos: Array = []
	var vanos: Array = []
	for codigo in _codigos_nucleo(nivel):
		nucleos.append(_rooms[codigo]["vertices"])
		for pu in _rooms[codigo]["puertas"]:
			vanos.append(pu["centro_m"])
	for poli in nucleos:
		for e in Geo.aristas(poli):
			var a: Vector2 = e[0]
			var c: Vector2 = e[1]
			var largo := a.distance_to(c)
			var n := maxi(1, ceili(largo / Esc.MUESTRA_M))
			var d := (c - a) / maxf(largo, 1e-9)
			var nrm := Vector2(d.y, -d.x)
			for k in n:
				var t0 := a.lerp(c, float(k) / float(n))
				var t1 := a.lerp(c, float(k + 1) / float(n))
				var m := a.lerp(c, (float(k) + 0.5) / float(n))
				var sgn := -1.0 if Geo.dentro(poli, m + nrm * 0.05) else 1.0  # sgn * nrm apunta fuera del núcleo
				var fuera := m + nrm * sgn * 0.15
				var dentro_p := m - nrm * sgn * 0.15
				if _en_alguno(pisos, dentro_p) or _en_alguno(nucleos, fuera):
					continue  # piso o rampa por dentro, o límite compartido con otro núcleo
				if _junto_a(vanos, m, 0.6) or _junto_a_abierto(nivel, m):
					continue  # un paso (vano o lado abierto de la escalera) no se cierra
				out.append(Esc.pared(t0, t1, 0.05, Esc.BARANDA_M, 0.0, nivel, "baranda hueco", "baranda"))
	return out


static func _plano_de(pts: PackedVector3Array) -> Array:
	var out: Array = []
	for v in pts:
		out.append(Vector2(v.x, -v.z))
	return out


static func _en_alguno(polis: Array, p: Vector2) -> bool:
	for poli in polis:
		if Geo.dentro(poli, p):
			return true
	return false


static func _junto_a(puntos: Array, p: Vector2, radio: float) -> bool:
	for q in puntos:
		if (q as Vector2).distance_to(p) <= radio:
			return true
	return false


func _junto_a_abierto(nivel: String, p: Vector2) -> bool:
	for ab in _plan_escalera.get("abiertos", []):
		if ab["nivel"] == nivel and Geo.dist_seg(p, ab["p"], ab["q"]) <= 0.3:
			return true
	return false


## Plazas exteriores (S9): tras cada salida a la fachada de planta baja (SS y N1) hay un piso de 3 m hacia fuera, al nivel de
## su planta, con barandilla en los tres lados libres. Sin ella el estudiante que sale cae al vacío fuera del mapa.
## Plazas de las salidas de planta baja de un nivel: [{p (plano), u, n, a}] (a: medio ancho de la salida + margen).
func _plazas_de(rs_nivel: Array) -> Array:
	var out: Array = []
	for r in rs_nivel:
		for pu in r["puertas"]:
			if String(pu["hacia"]) != "EXTERIOR" or not (String(r["nivel"]) in PLANTA_BAJA):
				continue
			var p: Vector2 = pu["centro_m"]
			var u := _direccion_pared(r["vertices"], p)
			var n := Vector2(-u.y, u.x)
			if Geo.dentro(r["vertices"], p + n * 0.2):
				n = -n  # apunta fuera del recinto
			var a := float(pu["ancho_m"]) / 2.0 + PLAZA_MARGEN_M
			if _pisa_recinto(rs_nivel, p, u, n, a):
				continue  # la plaza caería sobre otro recinto (su piso ya cubre la salida): no hay plaza
			out.append({"p": p, "u": u, "n": n, "a": a})
	return out


## Código del recinto de rs que contiene p (plano), o "" si ninguno.
static func _recinto_en(rs: Array, p: Vector2) -> String:
	for r in rs:
		if Geo.dentro(r["vertices"], p):
			return String(r["codigo"])
	return ""


## true si algún punto de la plaza prevista (salida ± a, hasta PLAZA_PROFUNDA_M hacia fuera) cae en otro recinto del nivel.
static func _pisa_recinto(rs: Array, p: Vector2, u: Vector2, n: Vector2, a: float) -> bool:
	var s := -a
	while s <= a + 1e-6:
		var t := 0.1
		while t <= PLAZA_PROFUNDA_M + 1e-6:
			if _recinto_en(rs, p + u * s + n * t) != "":
				return true
			t += 0.2
		s += 0.2
	return false


func _nodos_plazas(nivel: String, rs_nivel: Array, npt: float) -> void:
	for k in _plazas_de(rs_nivel).size():
		var z: Dictionary = _plazas_de(rs_nivel)[k]
		var p: Vector2 = z["p"]
		var u: Vector2 = z["u"]
		var n: Vector2 = z["n"]
		var a: float = z["a"]
		var pts := PackedVector3Array()
		for c in [p - u * a, p + u * a, p + u * a + n * PLAZA_PROFUNDA_M, p - u * a + n * PLAZA_PROFUNDA_M]:
			pts.append(Vector3(c.x, npt, -c.y))
		var body := StaticBody3D.new()
		body.name = "Plaza_%s_%d" % [nivel, k]
		body.collision_layer = CAPA_COLISION
		body.add_child(_forma_convexa(pts, ESPESOR_LOSA_M))
		body.add_child(_malla_superficie(pts, _mat_concreto))
		add_child(body)


func _barandas_plazas(nivel: String, rs_nivel: Array) -> Array:
	var out: Array = []
	for z in _plazas_de(rs_nivel):
		var p: Vector2 = z["p"]
		var u: Vector2 = z["u"]
		var n: Vector2 = z["n"]
		var a: float = z["a"]
		var lejos_a := p - u * a + n * PLAZA_PROFUNDA_M
		var lejos_b := p + u * a + n * PLAZA_PROFUNDA_M
		out.append(Esc.pared(lejos_a, lejos_b, 0.05, Esc.BARANDA_M, 0.0, nivel, "baranda plaza", "baranda"))
		out.append(Esc.pared(p - u * a, p - u * a + n * PLAZA_PROFUNDA_M, 0.05, Esc.BARANDA_M, 0.0, nivel, "baranda plaza", "baranda"))
		out.append(Esc.pared(p + u * a, p + u * a + n * PLAZA_PROFUNDA_M, 0.05, Esc.BARANDA_M, 0.0, nivel, "baranda plaza", "baranda"))
	return out


## Parches de piso bajo cada vano que no es de escalera (S9): la junta entre dos recintos (o el vano a la fachada) cae sobre
## la pared, y un milímetro de hueco entre dos polígonos basta para que el pie caiga. Cada parche cubre el ancho del vano
## y 0.35 m a cada lado del muro. Los vanos de núcleo no llevan parche: su hueco es el de la escalera.
func _parches_puertas(rs_nivel: Array, nucleo: Array) -> Array:
	var out: Array = []
	for r in rs_nivel:
		if r["codigo"] in nucleo:
			continue
		for pu in r["puertas"]:
			var hacia := String(pu["hacia"])
			if hacia != "EXTERIOR" and (not _rooms.has(hacia) or hacia in nucleo or _rooms[hacia]["tipo"] == "nucleo"):
				continue
			var p: Vector2 = pu["centro_m"]
			var u := _direccion_pared(r["vertices"], p)
			var v := Vector2(-u.y, u.x)
			var a := float(pu["ancho_m"]) / 2.0 + 0.1
			var parche: Array = [p + u * a + v * 0.35, p - u * a + v * 0.35, p - u * a - v * 0.35, p + u * a - v * 0.35]
			if Geo.area_firmada(parche) < 0.0:
				parche.reverse()
			out.append(parche)
	return out


## Huecos de la losa (S9): el polígono exacto de cada recinto del núcleo (escalera y descanso), no su envolvente convexa.
## El visor cortaba la envolvente y dejaba huecos en las salas de su alrededor. SS no tiene hueco en planta baja.
func _hueco_losa(nivel: String) -> Array:
	var out: Array = []
	if nivel == "SS":
		return out
	for codigo in _codigos_nucleo(nivel):
		out.append(_rooms[codigo]["vertices"])
	return out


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
	_mat_fachada = _material_tinte(TEX_CONCRETO, SPAN_CONCRETO_M, TINTE_FACHADA, false)
	_mat_techo = _material_tinte(TEX_PARED, SPAN_PARED_M, TINTE_TECHO, true)
	_mat_piso_porcelana = _material_tinte(TEX_BALDOSA, SPAN_BALDOSA_M, Color(0.95, 0.95, 0.94), true)
	_mat_piso_vinilo = _material_tinte(TEX_BALDOSA, SPAN_BALDOSA_M, Color(0.66, 0.58, 0.48), true)
	_mat_piso_sshh = _material_tinte(TEX_BALDOSA, SPAN_BALDOSA_M, Color(0.58, 0.66, 0.72), true)
	_mat_piso_deposito = _material_tinte(TEX_CONCRETO, SPAN_CONCRETO_M, Color(0.7, 0.7, 0.7), true)
	# Cristal de noche: azul apagado con un brillo tenue (cielo y luna en el vidrio; compatible con el renderer Compatibility).
	_mat_vidrio = StandardMaterial3D.new()
	_mat_vidrio.albedo_color = Color(0.3, 0.38, 0.5, 0.45)
	_mat_vidrio.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_vidrio.roughness = 0.15
	_mat_vidrio.emission_enabled = true
	_mat_vidrio.emission = Color(0.25, 0.32, 0.5)
	_mat_vidrio.emission_energy_multiplier = 0.6
	_mat_acero_rojo = _material_pintado(Color(0.62, 0.08, 0.06), 0.3, 0.45)
	_mat_marco = _material_pintado(Color(0.16, 0.17, 0.19), 0.6, 0.4)
	_mat_alfeizar = _material_pintado(Color(0.78, 0.6, 0.25), 0.7, 0.35)
	_mat_columna = _material_pintado(Color(0.94, 0.94, 0.93), 0.0, 0.5)
	_mat_marco_puerta = _material_pintado(Color(0.34, 0.22, 0.14), 0.0, 0.7)
	_mat_luminaria = _material_emision(Color(1.0, 0.86, 0.62), 1.5)
	_mat_luminaria_roja = _material_emision(Color(1.0, 0.28, 0.2), 1.2)


## Material de textura CC0 con un tinte de color (multiplica la textura).
func _material_tinte(base: String, span_m: float, tinte: Color, doble_cara: bool) -> StandardMaterial3D:
	var m := _material_textura(base, span_m, doble_cara)
	m.albedo_color = tinte
	return m


## Material liso (sin textura) de color, metal y rugosidad dados.
func _material_pintado(color: Color, metalico: float, rugosidad: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metalico
	m.roughness = rugosidad
	return m


## Material que brilla (luminaria): color base blanco con emisión del color dado.
func _material_emision(color: Color, energia: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.WHITE
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energia
	return m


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


func _nodos_losa(nombre: String, losa: Dictionary, material: Material) -> void:
	var body := StaticBody3D.new()
	body.name = nombre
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
	mi.material_override = material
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
	var interior: StandardMaterial3D = _mat_concreto if nivel == "SS" else _mat_muro
	var k := 0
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
		var tipo := String(p.get("tipo", ""))
		var mat: Material = interior
		var nombre := "Muro_%s_%d" % [nivel, k]
		if not bool(p.get("interior", true)) and (p.get("salas", []) as Array).size() == 1:
			mat = _mat_fachada  # muro de fachada: concreto violeta grisáceo
		if tipo == "baranda":
			mat = _mat_vidrio
			nombre = "Baranda_%s_%d" % [nivel, k]
		elif tipo == "pasamanos":
			mat = _mat_acero_rojo  # acero pintado de rojo (identidad de la escalera, S4)
			nombre = "Pasamanos_%s_%d" % [nivel, k]
		mi.name = nombre
		mi.material_override = mat
		k += 1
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


# ---- ambientación (S4): acabados, ventanas, luces, columnas, letrero y marcos ----

## Piso y techo de cada recinto amueblable o de circulación (los núcleos de escalera tienen sus propios suelos). El piso
## es un acabado por tipo (porcelana en el vestíbulo y pasillos, vinilo en las salas, baldosa en los baños, concreto en
## depósitos); el techo es una placa acústica a la altura libre. Son mallas sin colisión: la losa sigue siendo la que camina.
func _nodos_acabados(nivel: String, rs_nivel: Array, npt: float, nucleo: Array) -> void:
	for r in rs_nivel:
		var codigo := String(r["codigo"])
		var tipo := String(r["tipo"])
		if codigo in nucleo or tipo == "nucleo" or (tipo == "exterior" and not _es_interior(nivel, r["vertices"])):
			continue  # el hueco de la escalera o un patio fuera del contorno (sin acabado propio)
		var tris: Variant = Losas.triangulos(r["vertices"])
		if tris == null:
			_errores.append("no se pudo triangular el acabado de %s (%s)" % [codigo, nivel])
			continue
		var piso := MeshInstance3D.new()
		piso.name = "Piso_" + codigo
		piso.mesh = _malla_plana(tris, npt + OFFSET_PISO_M, Vector3.UP)
		piso.material_override = _material_piso(tipo)
		add_child(piso)
		var techo := MeshInstance3D.new()
		techo.name = "Techo_" + codigo
		techo.mesh = _malla_plana(tris, npt + ALTURA_LIBRE_M, Vector3.DOWN)
		techo.material_override = _mat_techo
		add_child(techo)


## Material del piso según el tipo de recinto.
func _material_piso(tipo: String) -> StandardMaterial3D:
	match tipo:
		"circulacion", "exterior":
			return _mat_piso_porcelana  # vestíbulo y pasillos (N1-R01 es el acceso cubierto)
		"sshh":
			return _mat_piso_sshh
		"deposito", "estacionamiento":
			return _mat_piso_deposito
		_:
			return _mat_piso_vinilo


## Malla plana de triángulos a la altura y (metros de mundo) con la normal dada. Sin cara trasera (cull disabled en el material).
static func _malla_plana(tris: Array, y: float, normal: Vector3) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normales := PackedVector3Array()
	for t in tris:
		for p in t:
			verts.append(Vector3(p.x, y, -p.y))
			normales.append(normal)
	var malla := ArrayMesh.new()
	if verts.is_empty():
		return malla
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normales
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return malla


## Ventanas de un nivel: cada vano lleva un cristal con colisión (el estudiante no sale), antepecho y dintel de fachada,
## alféizar dorado y marco de acero. Cada ventana es un StaticBody3D "Ventana_<nivel>_<k>" en la capa 1.
func _nodos_ventanas(nivel: String, ventanas: Array, npt: float) -> void:
	var k := 0
	for v in ventanas:
		var c: Vector2 = v["centro"]
		var w := float(v["largo"])
		var esp := float(v["espesor"])
		var yaw := float(v["angulo"])
		var ex := Vector3(cos(yaw), 0.0, -sin(yaw))  # eje del muro en mundo (como Basis(UP, yaw))
		var body := StaticBody3D.new()
		body.name = "Ventana_%s_%d" % [nivel, k]
		body.collision_layer = CAPA_COLISION
		body.set_meta("exterior", true)
		var base := Vector3(c.x, npt, -c.y)
		_caja(body, base + Vector3(0.0, ANTEPECHO_M + ALTURA_VENTANA_M / 2.0, 0.0), yaw, Vector3(w, ALTURA_VENTANA_M, esp * 0.35), _mat_vidrio, true, "Cristal")
		_caja(body, base + Vector3(0.0, ANTEPECHO_M / 2.0, 0.0), yaw, Vector3(w, ANTEPECHO_M, esp), _mat_fachada, true, "Antepecho")
		var alto_dintel := ALTURA_MURO_M - ANTEPECHO_M - ALTURA_VENTANA_M
		_caja(body, base + Vector3(0.0, ANTEPECHO_M + ALTURA_VENTANA_M + alto_dintel / 2.0, 0.0), yaw, Vector3(w, alto_dintel, esp), _mat_fachada, true, "Dintel")
		_caja(body, base + Vector3(0.0, ANTEPECHO_M + 0.02, 0.0), yaw, Vector3(w + 0.10, 0.04, esp + 0.06), _mat_alfeizar, false, "Alfeizar")
		var y_medio := ANTEPECHO_M + ALTURA_VENTANA_M / 2.0
		_caja(body, base + ex * (-w / 2.0 + 0.025) + Vector3(0.0, y_medio, 0.0), yaw, Vector3(0.05, ALTURA_VENTANA_M, esp * 0.5), _mat_marco, false, "Marco_izq")
		_caja(body, base + ex * (w / 2.0 - 0.025) + Vector3(0.0, y_medio, 0.0), yaw, Vector3(0.05, ALTURA_VENTANA_M, esp * 0.5), _mat_marco, false, "Marco_der")
		_caja(body, base + Vector3(0.0, ANTEPECHO_M + ALTURA_VENTANA_M - 0.025, 0.0), yaw, Vector3(w, 0.05, esp * 0.5), _mat_marco, false, "Marco_sup")
		add_child(body)
		k += 1


## Caja de tamaño tam centrada en centro (rotada con yaw), con colisión opcional. Cuelga de padre.
func _caja(padre: Node3D, centro: Vector3, yaw: float, tam: Vector3, mat: Material, colision: bool, nombre: String) -> void:
	var xf := Transform3D(Basis(Vector3.UP, yaw), centro)
	var bm := BoxMesh.new()
	bm.size = tam
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = bm
	mi.transform = xf
	mi.material_override = mat
	padre.add_child(mi)
	if colision:
		var forma := BoxShape3D.new()
		forma.size = tam
		var cs := CollisionShape3D.new()
		cs.name = nombre + "_col"
		cs.shape = forma
		cs.transform = xf
		padre.add_child(cs)


## Luces de techo (S4): en cada sala amueblable, una por cada 30 m² (1 a 3), cálidas y tenues, sin sombra. Los pasillos
## (circulación) llevan luz roja de emergencia, una por cada 40 m². Las salas oscuras del GDD (SALAS_OSCURAS) no tienen luz
## propia, y ninguna luz cae a menos de RADIO_OSCURO_M de su polígono. Devuelve cuántas luces se crearon en el nivel.
func _nodos_luces(nivel: String, rs_nivel: Array, npt: float, nucleo: Array) -> int:
	var oscuros: Array = []
	for codigo in SALAS_OSCURAS:
		if _rooms.has(codigo) and _rooms[codigo]["nivel"] == nivel:
			oscuros.append(_rooms[codigo]["vertices"])
	var n := 0
	for r in rs_nivel:
		var codigo := String(r["codigo"])
		var tipo := String(r["tipo"])
		if codigo in nucleo or tipo == "nucleo" or codigo in SALAS_OSCURAS:
			continue
		var poli: Array = r["vertices"]
		var area := absf(Geo.area_firmada(poli))
		if tipo in TIPOS_AMUEBLABLES:
			var creadas := 0
			for p in _puntos_luz(poli, clampi(roundi(area / 30.0), 1, 3), oscuros):
				_crear_luz("LuzSala_%s_%d" % [codigo, creadas], codigo, nivel, npt, p, ALTURA_LUMINARIA_M,
					Color(1.0, 0.84, 0.6), 0.7, clampf(sqrt(area) * 1.3, 4.5, 9.0), _mat_luminaria)
				creadas += 1
			n += creadas
			if creadas == 0 and not (codigo in _sin_luz):
				_sin_luz.append(codigo)
		elif tipo == "circulacion" or (tipo == "exterior" and _es_interior(nivel, poli)):
			var k := 0
			for p in _puntos_luz(poli, clampi(roundi(area / 40.0), 1, 4), oscuros):
				_crear_luz("LuzEmergEdif_%s_%d" % [codigo, k], codigo, nivel, npt, p, ALTURA_EMERGENCIA_M,
					Color(1.0, 0.28, 0.2), 0.35, 5.0, _mat_luminaria_roja)
				k += 1
			n += k
	return n


## Salas amueblables que no reciben luz porque cualquier punto de ellas queda a menos de RADIO_OSCURO_M de una sala oscura.
func salas_sin_luz() -> PackedStringArray:
	return _sin_luz.duplicate()


## true si el polígono (plano) del nivel cae dentro del contorno del edificio (su punto interior).
func _es_interior(nivel: String, poli: Array) -> bool:
	return Geo.dentro(_niveles_datos[nivel]["contorno"], _centro_interior(poli))


## Crea una luz omni sin sombra en p (plano) a y_luz sobre el piso, con su placa de techo como malla sin colisión.
func _crear_luz(nombre: String, codigo: String, nivel: String, npt: float, p: Vector2, y_luz: float, color: Color,
		energia: float, alcance: float, mat_placa: Material) -> void:
	var luz := OmniLight3D.new()
	luz.name = nombre
	luz.light_color = color
	luz.light_energy = energia
	luz.omni_range = alcance
	luz.shadow_enabled = false
	luz.position = Vector3(p.x, npt + y_luz, -p.y)
	luz.set_meta("nivel", nivel)
	luz.set_meta("codigo", codigo)
	luz.set_meta("piso_y", npt)
	add_child(luz)
	_caja(self, Vector3(p.x, npt + ALTURA_LIBRE_M - 0.07, -p.y), 0.0, Vector3(0.5, 0.03, 0.5), mat_placa, false, "Placa_" + nombre)


## Hasta n puntos (plano) de luz dentro de poli, a 0.5 m de sus bordes, separados al menos 3 m y a RADIO_OSCURO_M o más
## de las salas oscuras. Ver _puntos_separados.
static func _puntos_luz(poli: Array, n: int, oscuros: Array) -> Array:
	return _puntos_separados(poli, n, oscuros, 0.5, 3.0)


## Hasta n puntos (plano) dentro de poli a `margen` o más de sus bordes, a `sep_min` o más entre sí y a RADIO_OSCURO_M o más
## de los polígonos oscuros. Muestreo en rejilla de PASO_MUESTRA_M; el primero es el más cercano al centro y los siguientes, los
## más alejados de los ya elegidos. Vacía si no cabe ninguno.
static func _puntos_separados(poli: Array, n: int, oscuros: Array, margen: float, sep_min: float) -> Array:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for v in poli:
		lo = Vector2(minf(lo.x, v.x), minf(lo.y, v.y))
		hi = Vector2(maxf(hi.x, v.x), maxf(hi.y, v.y))
	var cands := _candidatos_luz(poli, oscuros, lo, hi, margen)
	if cands.is_empty():
		cands = _candidatos_luz(poli, oscuros, lo, hi, minf(margen, 0.1))  # recinto estrecho (ducto): margen menor
	if cands.is_empty():
		return []
	var c := _centro_interior(poli)
	var primero: Vector2 = cands[0]
	for p in cands:
		if (p as Vector2).distance_to(c) < primero.distance_to(c):
			primero = p
	var elegidos: Array = [primero]
	while elegidos.size() < n:
		var mejor := Vector2.ZERO
		var mejor_d := -1.0
		for p in cands:
			var d := INF
			for q in elegidos:
				d = minf(d, (p as Vector2).distance_to(q))
			if d > mejor_d:
				mejor_d = d
				mejor = p
		if mejor_d < sep_min:
			break
		elegidos.append(mejor)
	return elegidos


## Puntos de la rejilla dentro de poli a `margen` o más de sus bordes y RADIO_OSCURO_M o más de las salas oscuras.
static func _candidatos_luz(poli: Array, oscuros: Array, lo: Vector2, hi: Vector2, margen: float) -> Array:
	var cands: Array = []
	var y := lo.y + PASO_MUESTRA_M / 2.0
	while y < hi.y:
		var x := lo.x + PASO_MUESTRA_M / 2.0
		while x < hi.x:
			var p := Vector2(x, y)
			if Geo.dentro(poli, p) and Geo.dist_borde(poli, p) >= margen and _dist_oscuro(oscuros, p) >= RADIO_OSCURO_M:
				cands.append(p)
			x += PASO_MUESTRA_M
		y += PASO_MUESTRA_M
	return cands


## Distancia de p a la sala oscura más cercana (0 si cae dentro de una); INF si no hay salas oscuras.
static func _dist_oscuro(oscuros: Array, p: Vector2) -> float:
	var d := INF
	for poli in oscuros:
		d = minf(d, 0.0 if Geo.dentro(poli, p) else Geo.dist_borde(poli, p))
	return d


## Columnas blancas del vestíbulo: en esquinas convexas, a 0.8 m hacia el centro, de hasta COLUMNAS_MAX, con colisión.
func _nodos_columnas(codigo: String) -> int:
	if not _rooms.has(codigo):
		return 0
	var poli: Array = _rooms[codigo]["vertices"]
	var npt := level_y(String(_rooms[codigo]["nivel"]))
	var puestas: Array = _puntos_separados(poli, COLUMNAS_MAX, [], 1.2, 4.0)
	for k in puestas.size():
		var p: Vector2 = puestas[k]
		var body := StaticBody3D.new()
		body.name = "Cuerpo_Columna_%s_%d" % [codigo, k]
		body.collision_layer = CAPA_COLISION
		var cilindro := CylinderMesh.new()
		cilindro.top_radius = COLUMNA_RADIO_M
		cilindro.bottom_radius = COLUMNA_RADIO_M
		cilindro.height = ALTURA_LIBRE_M
		var mi := MeshInstance3D.new()
		mi.name = "Columna_%s_%d" % [codigo, k]
		mi.mesh = cilindro
		mi.material_override = _mat_columna
		mi.position = Vector3(p.x, npt + ALTURA_LIBRE_M / 2.0, -p.y)
		var forma := CylinderShape3D.new()
		forma.radius = COLUMNA_RADIO_M
		forma.height = ALTURA_LIBRE_M
		var cs := CollisionShape3D.new()
		cs.shape = forma
		cs.position = mi.position
		body.add_child(mi)
		body.add_child(cs)
		add_child(body)
	return puestas.size()


## Letrero de letras doradas con el nombre de la EPIS en el muro más largo del recinto, mirando hacia dentro. Label3D
## (texto exacto, fuente del motor) a 2.30 m sobre el piso.
func _nodos_letrero(codigo: String) -> void:
	if not _rooms.has(codigo):
		return
	var poli: Array = _rooms[codigo]["vertices"]
	var npt := level_y(String(_rooms[codigo]["nivel"]))
	var mejor := -1.0
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	for e in Geo.aristas(poli):
		var L: float = (e[0] as Vector2).distance_to(e[1])
		if L > mejor:
			mejor = L
			a = e[0]
			b = e[1]
	var d := (b - a).normalized()
	var m := (a + b) * 0.5
	var nrm := Vector2(-d.y, d.x)
	if nrm.dot(_centro_interior(poli) - m) < 0.0:
		nrm = -nrm
	var p := m + nrm * 0.03
	var dentro_mundo := Vector3(nrm.x, 0.0, -nrm.y)
	var letrero := Label3D.new()
	letrero.name = "Letrero_" + codigo
	letrero.text = LETRERO
	letrero.font_size = 48
	letrero.pixel_size = 0.0045
	letrero.modulate = COLOR_ORO
	letrero.outline_modulate = Color(0.28, 0.2, 0.06)
	letrero.outline_size = 6
	letrero.shaded = false
	letrero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letrero.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Label3D se lee desde +Z: +Z apunta hacia la sala.
	letrero.transform = Transform3D(Basis.looking_at(-dentro_mundo, Vector3.UP), Vector3(p.x, npt + 2.3, -p.y))
	add_child(letrero)


## Marcos de los vanos interiores: un dintel de muro sobre cada puerta (colisión, a 2.25 m) y dos jambas de madera
## (sin colisión) a cada lado del paso libre. Una puerta por id; las de salida al exterior no llevan marco.
func _nodos_puertas(rooms: Array) -> int:
	var vistos := {}
	var n := 0
	for r in rooms:
		var nivel := String(r["nivel"])
		var esp := float(_niveles_datos[nivel]["espesor_interior_m"])
		var npt: float = NPT_M[nivel]
		for pu in r["puertas"]:
			var id := String(pu["id"])
			if vistos.has(id):
				continue
			vistos[id] = true
			var p: Vector2 = pu["centro_m"]
			var w := float(pu["ancho_m"])
			var u := _direccion_pared(r["vertices"], p)
			var yaw := atan2(u.y, u.x)
			if String(pu["hacia"]) == "EXTERIOR":
				# Salida a la fachada: en planta baja es el acceso real; en N2..N4 el vano se cierra con cristal (S9: no se sale al vacío).
				if not (nivel in PLANTA_BAJA):
					var cierre := StaticBody3D.new()
					cierre.name = "Puerta_ext_" + id
					cierre.collision_layer = CAPA_COLISION
					_caja(cierre, Vector3(p.x, npt + DINTEL_M / 2.0, -p.y), yaw, Vector3(w, DINTEL_M, esp * 0.5), _mat_vidrio, true, "Cristal_puerta_ext")
					add_child(cierre)
				continue
			var ex := Vector3(cos(yaw), 0.0, -sin(yaw))
			var base := Vector3(p.x, npt, -p.y)
			var body := StaticBody3D.new()
			body.name = "Dintel_" + id
			body.collision_layer = CAPA_COLISION
			# Solo visual: un dintel con colisión sobre un tramo de escalera (suelo a 1.75 m) estorbaría el paso del estudiante.
			_caja(body, base + Vector3(0.0, (DINTEL_M + ALTURA_MURO_M) / 2.0, 0.0), yaw, Vector3(w + 0.16, ALTURA_MURO_M - DINTEL_M, esp), _mat_marco_puerta, false, "Dintel_muro_" + id)
			for s in [-1.0, 1.0]:
				_caja(self, base + ex * (s * (w / 2.0 + 0.04)) + Vector3(0.0, DINTEL_M / 2.0, 0.0), yaw, Vector3(0.06, DINTEL_M, esp + 0.04), _mat_marco_puerta, false, "Marco_%s_%d" % [id, int(s) + 2])
			add_child(body)
			n += 1
	return n


## Dirección unitaria del borde de poli más cercano a p (la pared donde está el vano).
static func _direccion_pared(verts: Array, p: Vector2) -> Vector2:
	var mejor := INF
	var u := Vector2.RIGHT
	for e in Geo.aristas(verts):
		var d: float = Geo.dist_seg(p, e[0], e[1])
		if d < mejor:
			mejor = d
			u = (e[1] - e[0]).normalized()
	return u
