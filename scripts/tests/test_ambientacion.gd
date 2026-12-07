extends Node
## Pruebas de ambientación del edificio real (odd/tasks/edificio-ambientado.md, T2; S2, S4). Ejecutar desde juego/:
##   godot --headless --path . res://scenes/tests/test_ambientacion.tscn
## Mira el edificio construido por building_builder.gd (scenes/mapa/edificio_real.tscn), no el código: ventanas con cristal
## en la fachada de cada planta (antepecho a 0.90 m), azotea a +17.50, techo con material propio distinto del piso, luces
## por sala amueblable (las salas oscuras del GDD no tienen luz propia), el letrero de la EPIS en el vestíbulo N1-HALL, los
## pasamanos de la escalera en rojo, columnas blancas en el vestíbulo y marcos en los vanos interiores.
## Sale con código 0 si todo pasa, 1 si algo falla.

const EDIFICIO_SCENE := "res://scenes/mapa/edificio_real.tscn"
const DATA_RECINTOS := "res://data/edificio/recintos.json"
const LEVELS := ["SS", "N1", "N2", "N3", "N4"]
const NPT_M := {"SS": 0.0, "N1": 3.5, "N2": 7.0, "N3": 10.5, "N4": 14.0}
const AZOTEA_M := 17.5                 ## cubierta del edificio (brief: roof slab at +17.50)
const ANTEPECHO_M := 0.9               ## alféizar de cada ventana (brief: sill ~0.90 m)
const TOL_M := 0.02
const TIPOS_AMUEBLABLES := ["aula", "laboratorio", "oficina", "sala", "sshh", "data_center", "deposito", "auditorio", "otro"]
## Salas de los pasos 2, 4 y 6 (main.gd DARK_STEPS, GDD 10): sin luz propia; test_bloque_c exige 7 m de oscuridad.
const SALAS_OSCURAS := ["N3-R01", "N2-DATACENTER", "SS-DEPLIMPIEZA"]
const RADIO_OSCURO_M := 7.0
const LETRERO := "ESCUELA PROFESIONAL DE INGENIERÍA DE SISTEMAS"
const SALA_LETRERO := "N1-HALL"
const BUILD_MAX_MS := 2000             ## mismo presupuesto que test_edificio

var failures := 0
var edificio: Node3D = null
var b: Variant = null                  ## el constructor, con llamadas dinámicas (sin constructor, FAIL y no error de parseo)


func _ready() -> void:
	var escena := load(EDIFICIO_SCENE) as PackedScene
	if escena == null:
		_check(false, "existe la escena %s" % EDIFICIO_SCENE)
	else:
		edificio = escena.instantiate() as Node3D
		add_child(edificio)
		b = edificio
		await get_tree().physics_frame
		await get_tree().physics_frame
	var datos := _leer_json(DATA_RECINTOS)
	_test_construccion()
	_test_ventanas()
	_test_azotea()
	_test_techo_distinto_del_piso(datos)
	_test_luces(datos)
	_test_vestibulo()
	_test_letrero()
	_test_pasamanos()
	_test_marcos()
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


## Mundo -> plano: x = Este, y = Norte (Godot: x, -z).
func _plano(p: Vector3) -> Vector2:
	return Vector2(p.x, -p.z)


## Cara más baja y más alta de una malla en mundo (y).
func _y_min(mi: MeshInstance3D) -> float:
	return (mi.global_transform * mi.get_aabb()).position.y


func _y_max(mi: MeshInstance3D) -> float:
	return (mi.global_transform * mi.get_aabb()).end.y


## Huecos de escalera: su suelo y su techo los pone la geometría de escaleras (SS-ESCALERA, descansos y N1-R03).
func _es_hueco_de_escalera(codigo: String, tipo: String) -> bool:
	return tipo == "nucleo" or codigo.ends_with("-ESCALERA") or codigo.ends_with("-DESCANSO") or codigo == "N1-R03"


## Distancia mínima entre un recinto y una sala oscura (plano): vértice a vértice, dentro o al borde.
func _distancia_a_oscura(codigo: String, oscura: String) -> float:
	var a: PackedVector2Array = b.room_polygon(codigo)
	var o: PackedVector2Array = b.room_polygon(oscura)
	var d := INF
	for v in a:
		var dv := 0.0 if Geometry2D.is_point_in_polygon(v, o) else INF
		for i in o.size():
			var p := o[i]
			var q := o[(i + 1) % o.size()]
			var t := clampf((v - p).dot(q - p) / maxf((q - p).length_squared(), 1e-9), 0.0, 1.0)
			dv = minf(dv, v.distance_to(p + (q - p) * t))
		d = minf(d, dv)
	return d


## true si el recinto está a menos de RADIO_OSCURO_M de alguna sala oscura de su mismo nivel.
func _cerca_de_oscuras(codigo: String) -> bool:
	for oscura in SALAS_OSCURAS:
		if b.room_level(oscura) == b.room_level(codigo) and _distancia_a_oscura(codigo, oscura) < RADIO_OSCURO_M:
			return true
	return false


func _test_construccion() -> void:
	print("Construcción")
	if b == null:
		_check(false, "el constructor existe en %s" % EDIFICIO_SCENE)
		return
	var st: Dictionary = b.stats()
	var ms := int(st.get("build_ms", -1))
	_check(ms >= 0 and ms < BUILD_MAX_MS, "construcción en menos de %d ms (medido %d ms)" % [BUILD_MAX_MS, ms])
	var errores: PackedStringArray = st.get("errores", PackedStringArray(["sin dato"]))
	_check(errores.is_empty(), "sin errores de construcción (%s)" % ", ".join(errores))
	print("  info - build_ms=%d luces=%s luces_total=%s ventanas=%s" % [ms, str(st.get("luces", "n/a")), str(st.get("luces_total", "n/a")), str(st.get("ventanas", "n/a"))])


## S4: fachada con vanos acristalados en cada planta (muros exteriores), antepecho a 0.90 m, cristal con colisión.
func _test_ventanas() -> void:
	print("Ventanas: cada planta tiene vanos acristalados en su fachada")
	for nivel in LEVELS:
		var cristales := 0
		var exteriores := 0
		var alfeizar_mal := 0
		var sin_colision := 0
		for body in edificio.find_children("Ventana_%s_*" % nivel, "StaticBody3D", true, false):
			var vidrio := _cristal_de(body)
			if vidrio == null:
				continue
			cristales += 1
			if bool(body.get_meta("exterior", false)):
				exteriores += 1
			if absf(_y_min(vidrio) - (NPT_M[nivel] + ANTEPECHO_M)) > TOL_M:
				alfeizar_mal += 1
			if body.find_children("*", "CollisionShape3D", false, false).is_empty():
				sin_colision += 1
		_check(cristales >= 1 and exteriores == cristales,
			"%s: ventanas con cristal en la fachada (%d; exteriores %d)" % [nivel, cristales, exteriores])
		_check(cristales >= 1 and alfeizar_mal == 0,
			"%s: el antepecho de cada ventana está a %.2f m del piso (fuera de sitio: %d)" % [nivel, ANTEPECHO_M, alfeizar_mal])
		_check(cristales >= 1 and sin_colision == 0,
			"%s: cada cristal tiene colisión (sin colisión: %d)" % [nivel, sin_colision])


## Cristal de una ventana: su malla de material transparente.
func _cristal_de(body: Node) -> MeshInstance3D:
	for node in body.find_children("*", "MeshInstance3D", false, false):
		var mi := node as MeshInstance3D
		var mat := mi.get_active_material(0) as BaseMaterial3D
		if mat != null and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return mi
	return null


## S2/S4: la azotea cierra el edificio a +17.50 sobre la planta N4.
func _test_azotea() -> void:
	print("Azotea: la cubierta cierra el edificio a +17.50")
	var azotea := edificio.find_child("Azotea", true, false) as StaticBody3D
	_check(azotea != null, "existe la azotea (nodo Azotea)")
	if azotea == null:
		return
	var techo := -INF
	for node in azotea.find_children("*", "MeshInstance3D", false, false):
		techo = maxf(techo, _y_max(node as MeshInstance3D))
	_check(absf(techo - AZOTEA_M) <= TOL_M, "la cara superior de la azotea está a +%.2f m (medido %.2f)" % [AZOTEA_M, techo])
	_check(not azotea.find_children("*", "CollisionShape3D", false, false).is_empty(), "la azotea tiene colisión")


## S4: cada recinto con piso y techo; el techo lleva un material propio (placa acústica), distinto del piso.
func _test_techo_distinto_del_piso(datos: Dictionary) -> void:
	print("Techos: material propio, distinto del piso")
	var sin_piso := PackedStringArray()
	var sin_techo := PackedStringArray()
	var iguales := PackedStringArray()
	var total := 0
	for r in datos.get("recintos", []):
		var codigo := String(r["codigo"])
		if _es_hueco_de_escalera(codigo, String(r["tipo"])):
			continue
		total += 1
		var piso := edificio.find_child("Piso_" + codigo, true, false) as MeshInstance3D
		var techo := edificio.find_child("Techo_" + codigo, true, false) as MeshInstance3D
		if piso == null:
			sin_piso.append(codigo)
		if techo == null:
			sin_techo.append(codigo)
		if piso == null or techo == null:
			continue
		var mp := piso.get_active_material(0) as BaseMaterial3D
		var mt := techo.get_active_material(0) as BaseMaterial3D
		if mp == null or mt == null or (mp.albedo_texture == mt.albedo_texture and mp.albedo_color == mt.albedo_color):
			iguales.append(codigo)
	_check(sin_piso.is_empty(), "cada recinto tiene piso propio (%d recintos; sin piso: %s)" % [total, ", ".join(sin_piso)])
	_check(sin_techo.is_empty(), "cada recinto tiene techo propio (sin techo: %s)" % ", ".join(sin_techo))
	_check(iguales.is_empty(), "el techo tiene material distinto del piso (iguales: %s)" % ", ".join(iguales))


## S4: una o más luces de techo por sala amueblable; las salas oscuras del GDD no tienen luz propia; sin sombras. Una sala
## sin luz solo es válida si está a menos de 7 m de una sala oscura (salas_sin_luz() del constructor lo declara).
func _test_luces(datos: Dictionary) -> void:
	print("Luces: una o más por sala amueblable; salas oscuras sin luz propia")
	var sin_luz := PackedStringArray()
	var oscuras_con_luz := PackedStringArray()
	var exentas_lejos := PackedStringArray()
	var con_sombra := 0
	var amuebladas := 0
	var exentas: PackedStringArray = b.salas_sin_luz()
	for r in datos.get("recintos", []):
		var codigo := String(r["codigo"])
		var luces := edificio.find_children("LuzSala_%s_*" % codigo, "OmniLight3D", true, false)
		for l in luces:
			if (l as OmniLight3D).shadow_enabled:
				con_sombra += 1
		if codigo in SALAS_OSCURAS:
			if not luces.is_empty():
				oscuras_con_luz.append(codigo)
			continue
		if _es_hueco_de_escalera(codigo, String(r["tipo"])) or not (String(r["tipo"]) in TIPOS_AMUEBLABLES):
			continue
		amuebladas += 1
		if not luces.is_empty():
			continue
		if codigo in exentas:
			if not _cerca_de_oscuras(codigo):
				exentas_lejos.append(codigo)
		else:
			sin_luz.append(codigo)
	_check(sin_luz.is_empty(), "cada sala amueblable tiene al menos una luz (%d salas; sin luz: %s)" % [amuebladas, ", ".join(sin_luz)])
	_check(exentas_lejos.is_empty(), "las salas sin luz (%d) están a menos de 7 m de una sala oscura (lejos de ellas: %s)" % [exentas.size(), ", ".join(exentas_lejos)])
	_check(oscuras_con_luz.is_empty(), "las salas oscuras del GDD (%s) no tienen luz propia (con luz: %s)" % [", ".join(SALAS_OSCURAS), ", ".join(oscuras_con_luz)])
	_check(con_sombra == 0, "las luces del edificio no dan sombra (%d con sombra)" % con_sombra)
	print("  info - salas sin luz por el radio de 7 m de las oscuras: %s" % ", ".join(exentas))
	var por_nivel := {}
	for nivel in LEVELS:
		por_nivel[nivel] = edificio.find_children("LuzSala_%s-*" % nivel, "OmniLight3D", true, false).size()
	print("  info - luces de sala por nivel: %s" % str(por_nivel))


## S4: vestíbulo N1-HALL con piso de porcelana y columnas blancas.
func _test_vestibulo() -> void:
	print("Vestíbulo N1-HALL: porcelana y columnas blancas")
	var piso := edificio.find_child("Piso_" + SALA_LETRERO, true, false) as MeshInstance3D
	var baldosa := false
	if piso != null:
		var mat := piso.get_active_material(0) as BaseMaterial3D
		baldosa = mat != null and mat.albedo_texture != null and mat.albedo_color.r > 0.85 and mat.albedo_color.g > 0.85 and mat.albedo_color.b > 0.85
	_check(baldosa, "el piso del vestíbulo es porcelana (baldosa clara)")
	var columnas := edificio.find_children("Columna_%s_*" % SALA_LETRERO, "MeshInstance3D", true, false)
	var blancas := 0
	for mi in columnas:
		var mat := (mi as MeshInstance3D).get_active_material(0) as BaseMaterial3D
		if mat != null and mat.albedo_color.r > 0.85 and mat.albedo_color.g > 0.85 and mat.albedo_color.b > 0.85:
			blancas += 1
	_check(columnas.size() >= 2 and blancas == columnas.size(), "el vestíbulo tiene columnas blancas (%d; blancas %d)" % [columnas.size(), blancas])


## S4: letrero de letras doradas con el nombre de la escuela en un muro del vestíbulo.
func _test_letrero() -> void:
	print("Letrero: letras doradas con el nombre de la EPIS en el vestíbulo")
	var letrero := edificio.find_child("Letrero_" + SALA_LETRERO, true, false) as Label3D
	_check(letrero != null and letrero.text == LETRERO, "hay un Label3D con el texto \"%s\"" % LETRERO)
	if letrero == null:
		return
	var poli: PackedVector2Array = b.room_polygon(SALA_LETRERO)
	var y0: float = NPT_M["N1"]
	_check(Geometry2D.is_point_in_polygon(_plano(letrero.global_position), poli), "el letrero está dentro del vestíbulo N1-HALL")
	_check(letrero.global_position.y >= y0 + 1.5 and letrero.global_position.y <= y0 + 2.8, "el letrero va en el muro, a su altura de lectura (%.2f m)" % (letrero.global_position.y - y0))
	var c := letrero.modulate
	_check(c.r > 0.7 and c.g > 0.5 and c.b < 0.5, "las letras son doradas (%s)" % str(c))


## S4: pasamanos de la escalera pintados de rojo (acero rojo).
func _test_pasamanos() -> void:
	print("Escaleras: pasamanos de acero rojo")
	var pasamanos := edificio.find_children("Pasamanos_*", "MeshInstance3D", true, false)
	var rojos := 0
	for mi in pasamanos:
		var mat := (mi as MeshInstance3D).get_active_material(0) as BaseMaterial3D
		if mat != null and mat.albedo_color.r > 0.5 and mat.albedo_color.g < 0.3 and mat.albedo_color.b < 0.3:
			rojos += 1
	_check(pasamanos.size() >= 4 and rojos == pasamanos.size(), "los pasamanos son rojos (%d; rojos %d)" % [pasamanos.size(), rojos])


## S4: marcos en los vanos interiores: un dintel con marco por cada puerta interior del constructor (tras la regularización).
func _test_marcos() -> void:
	print("Vanos interiores: marco y dintel")
	var puertas := {}
	for codigo in b.room_codes():
		for pu in b.doors_of(codigo):
			if String(pu["hacia"]) != "EXTERIOR":
				puertas[String(pu["id"])] = true
	var dinteles := edificio.find_children("Dintel_*", "StaticBody3D", true, false).size()
	_check(dinteles == puertas.size(), "cada vano interior tiene su dintel (%d de %d)" % [dinteles, puertas.size()])
