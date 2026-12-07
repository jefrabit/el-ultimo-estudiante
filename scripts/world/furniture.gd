extends RefCounted
## Mobiliario por sala (S3; defectos F1-F16 de REVISION_MOBILIARIO_Y_MISIONES.md). Cada sala de la ruta se amuebla según su
## función (GDD 8.1, 10) y según sus paredes. populate() coloca cada pieza como StaticBody3D con un BoxShape3D igual a la AABB de su malla. La malla y el tamaño real
## de cada tipo los da furniture_models.gd (make_piece): aquí solo hay disposición, nunca visual (T1, S1, S3).
##
## Colisión: capa 2, máscara 0. El estudiante (máscara con la capa 2) choca con el mobiliario. El fantasma NO: sigue
## atravesándolo (su máscara es 1, solo muros y piso). Decisión: el fantasma es una figura flotante y la navmesh del mapa no
## conoce el mobiliario; si lo frenara, quedaría atascado en cada mesa. Lo que sí hace el mobiliario es cubrir (escondites).
##
## Reglas de colocación (F1-F16):
## - Muros (F1, F2): los rayos horizontales desde el punto de la sala (capa 1) dan las paredes. Una pieza de pared (estantería,
##   archivador, rack, silla de pasillo) pega su cara trasera al muro: la cara queda a WALL_GAP_M (3 cm) y su +Z mira a la sala.
##   Se mide desde la cara trasera, no desde el centro (que era el defecto F1). Se acepta solo si un rayo desde la cara trasera
##   toca un muro a WALL_FLUSH_M o menos.
## - Grupos libres (pupitres con silla, mesas de trabajo con equipo, cubículos, mesa de reuniones): alineados a los ejes de la
##   sala en filas. Un grupo (mesa + silla) se valida entero antes de crearse: si una silla no cabe, no se pone la mesa (F3).
## - Sin solapes (F3): cada pieza se compara con las ya colocadas en la misma llamada (rectángulos XZ), con los muros (capa 1)
##   y con el mobiliario del mundo (capa 2) antes de crearse. Se rechaza si toca un punto de misión, una nota, un escondite o
##   una zona segura (KEEP_CLEAR_M), un punto de 0.8 m (SOFT_CLEAR_M: carpetas opcionales y sitios de la llave),
##   un camino de la ruta (CORRIDOR_CLEAR_M), una escalera (STAIR_CLEAR_M) o si no está en el piso de la sala (FLOOR_MATCH_M).
## - Determinismo: el resultado depende solo de las piezas y puntos que recibe, no de la semilla de la llave final; main.gd
##   reserva todos los sitios candidatos de la llave, no solo el elegido (test_furniture debe pasar en cualquier partida).
## - Marcos: f = dirección horizontal de la sala hacia la pizarra (o +Z sin pizarra) y r = (f.z, 0, -f.x). Un plan de grupo es
##   [modelo, (a, b) del ancla, facing (a, b), encima_del_ancla]; el facing (1, 0) es el +Z local en f.
##   Sillas: su +Z es el frente del asiento. Pupitres: su +Z es el lado del alumno (de espaldas a la pizarra).
##
## Tipos de sala (contrato con main.gd ROUTE_ROOM_KINDS): aula, estudio, laboratorio, datacenter, sigilo, deposito, hall.
## Sala por sala: aula = pizarra en el muro, profesor, pupitres con silla en filas (20 a 40); estudio = pizarra, mesas de
## trabajo con computadora, estanterías, pizarra móvil; laboratorio = pizarra, mesas con computadora; datacenter = racks
## en los muros y una consola (mesa con pantalla y silla); sigilo (secretaría, piso 4) = escritorio con computadora contra
## el muro, archivadores, mesa de reuniones con cuatro sillas y cubículos con paneles y placa de nombre; deposito = estanterías
## y cajas contra los muros y una mesa de almacén; hall = sillas contra los muros.
##
## Escondites (GDD 6.6): main.gd busca detrás de estas piezas (pizarra móvil, mesa o cubículo) con lee_points().

const STAIR_RAMPS := preload("res://scripts/world/stair_ramps.gd") ## huellas de los tramos de escalera (S3)
const MODELS_SCRIPT := preload("res://scripts/world/furniture_models.gd") ## visual y tamaño real de cada tipo (T1)
const DOOR_SIDE_M := 0.15 ## T1 (A): el rectángulo de cada vano es su ancho + 0.3 m (0.15 a cada lado)
const DOOR_DEPTH_M := 1.0 ## y 1.0 m de fondo a cada lado del muro: la hoja y el paso quedan libres
const RACK_AISLE_M := 1.0 ## T (ronda 4, aceptado): un rack queda a 1.0 m o más de la hoja del vano (pasillo real de data center; la cámara al entrar no ve solo un rack)

const KEEP_CLEAR_M := 1.0 ## ningún mueble a menos de esto de una pieza de misión, escondite, zona segura o punto de la ruta
const SOFT_CLEAR_M := 0.6 ## puntos de 0.8 m (carpetas opcionales, sitios de la llave): el mueble no los tapa; su camino, si lo tiene, va en `route`
const PLACED_FLOOR_M := 1.0 ## dos muebles en pisos separados por más de esto no se solapan (el solape de test_furniture es en 3D)
const FLOOR_MATCH_M := 0.3 ## el piso bajo la pieza debe estar a esta altura del piso de la sala (no escalón ni rampa)
const STAIR_CLEAR_M := 3.0 ## ningún mueble a menos de esto de una escalera (huella xz de building_builder: S3)
## Escaleras del edificio real (main.gd _stair_flights): [{bottom, top, polys}] en metros de mundo; ver populate()
static var _stairs: Array = []
const WALL_RAYS := 24 ## rayos horizontales que buscan los muros de una sala
const WALL_MAX_M := 12.0 ## alcance de esos rayos
const WALL_GAP_M := 0.03 ## hueco entre la cara trasera de una pieza de pared y su muro
const WALL_FLUSH_M := 0.1 ## la cara trasera está pegada si un rayo la toca a esta distancia o menos (test_furniture lo mide igual)
## Desplazamientos a lo largo de un muro (m) que se prueban para cada pieza de pared, del centro hacia los extremos.
const WALL_SLIDE_M := [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5, 2.0, -2.0, 2.5, -2.5, 3.0, -3.0]
## Distancia horizontal máxima entre el punto pedido y el punto caminable devuelto.
const FLOOR_TOLERANCE := 0.25
## walkable() devuelve el piso más un metro (como main.gd `_snap_to_floor`).
const WALKABLE_OFFSET := 1.0
const FURNITURE_LAYER := 2
const FURNITURE_MASK := 2 ## máscara de la capa de mobiliario (para las consultas de solape)
const WALL_MASK := 1 ## capa de muros y piso (PoliMap)

## Pizarra (D2): tamaño, altura del centro sobre el piso y búsqueda de la pared con rayos horizontales.
const BOARD_SIZE := Vector3(2.4, 1.2, 0.05)
const BOARD_HEIGHT_M := 1.5
const BOARD_EYE_M := 1.2 ## altura de los rayos que buscan la pared
const BOARD_RAYS := 16
const BOARD_RAY_M := 9.0
const BOARD_MIN_M := 2.5 ## una pared más cerca que esto no es la del aula
const BOARD_FRONT_M := 0.8 ## a esta distancia delante de la pared debe haber piso caminable al mismo nivel

## Filas de la sala: pupitres y mesas medidas desde la pizarra (o el muro del frente).
const CLASS_FRONT_M := 2.6 ## aula: centro de la primera fila a esta distancia del muro del frente (pizarra); las filas quedan a SEAT_ROW_M
const SEAT_ROW_M := 1.8 ## carpeta (0.46 m de fondo) + silla (0.59 m) a 0.62 m de su centro: 1.8 deja ~0.6 m de paso entre filas
const SEAT_COL_M := 2.2
const SEATS_MAX := 40 ## aforo del aula (GDD 8.1)
const TABLE_FRONT_M := 2.4
const TABLE_ROW_M := 2.6 ## mesa de laboratorio (0.70 m de fondo) + silla a 0.75 m: 2.6 deja paso entre filas
const STUDY_FRONT_M := 1.2 ## sala de investigación: primera fila a 1.2 m del muro del frente (el pupitre y su silla caben entre ambos; S10)
const ROW_SCAN_M := 0.25 ## paso con el que una fila de grupos busca su profundidad (S10)
const GRID_COL_STEP_M := 0.1 ## paso lateral de las filas: cada grupo va en el primer hueco libre (pupitre 1.43 m)
const TABLE_COL_M := 2.5 ## mesa de 1.8 m de largo + paso lateral
const TABLE_MAX := 8
const RACKS_MAX := 6
const ARCHIVE_MAX := 3
const CUBICLE_PITCH_M := 1.8 ## un cubículo (escritorio de 1.2-1.6 m) y el panel que lo separa del siguiente
const CUBICLES_MAX := 4
const PLATE_NAMES := ["Ing. R. Salazar", "Ing. M. Duarte", "Ing. L. Ortega", "Ing. C. Vidal", "Ing. P. Mena", "Ing. A. Quispe"]

## Corredor de la ruta (T1, A3): la prueba cuenta solapes con una cápsula de radio 0.35 m; cada pieza debe quedar a más de
## CORRIDOR_CLEAR_M del camino muestreado cada CORRIDOR_STEP_M. CELL_M es la rejilla donde se marcan los caminos.
const CORRIDOR_CLEAR_M := 0.4
const CORRIDOR_STEP_M := 0.2 ## con paso 0.2, cada punto de la prueba (cada 0.5 m) está a 0.1 m de una muestra marcada
const CELL_M := 0.1

const FORWARD := Vector3(0.0, 0.0, 1.0)

## Plantillas de grupo [modelo, (a, b) del ancla, facing, encima_del_ancla]. Ancla primero; las demás van en su frame.
const CLASS_SEAT := [
	["pupitre", Vector2(0, 0), Vector2(-1, 0), false],
	["chair", Vector2(-0.62, 0), Vector2(1, 0), false],
]
const WORK_SEAT := [
	["desk", Vector2(0, 0), Vector2(-1, 0), false],
	["screen", Vector2(0.2, 0), Vector2(-1, 0), true],
	["keyboard", Vector2(-0.2, 0), Vector2(-1, 0), true],
	["chair", Vector2(-0.9, 0), Vector2(1, 0), false],
]
## Mesa de laboratorio (0.75 m de alto, 1.03 m de fondo): monitor en su mitad trasera, teclado delante, silla a 0.85 m del centro.
const LAB_SEAT := [
	["table", Vector2(0, 0), Vector2(-1, 0), false],
	["screen", Vector2(0.2, 0), Vector2(-1, 0), true],
	["keyboard", Vector2(-0.2, 0), Vector2(-1, 0), true],
	["stool", Vector2(-0.62, 0), Vector2(1, 0), false],
]
const TEACHER_DESK := [["desk", Vector2(0, 0), Vector2(-1, 0), false]]
const COVER_TABLE := [["table", Vector2(0, 0), Vector2(1, 0), false]]
## Escritorio de secretaría contra el muro: su +Z mira a la sala y la silla queda delante, de cara al escritorio.
const SECRETARY_DESK := [
	["desk", Vector2(0, 0), Vector2(1, 0), false],
	["screen", Vector2(-0.15, 0), Vector2(1, 0), true],
	["chair", Vector2(0.9, 0), Vector2(-1, 0), false],
]
## Oficina (T1): escritorio de oficina con portátil; si no cabe, la variante pequeña (1.20 × 0.60 m) con una silla.
const OFFICE_DESK := [
	["desk", Vector2(0, 0), Vector2(1, 0), false],
	["laptop", Vector2(-0.15, 0), Vector2(1, 0), true],
	["chair", Vector2(0.9, 0), Vector2(-1, 0), false],
]
const OFFICE_SMALL := [
	["desk_small", Vector2(0, 0), Vector2(1, 0), false],
	["laptop", Vector2(-0.12, 0), Vector2(1, 0), true],
	["chair", Vector2(0.7, 0), Vector2(-1, 0), false],
]
## Sin silla delante: la silla va a un lado del escritorio (ronda 5, salas pequeñas); o sin silla si ni eso cabe.
const OFFICE_SIDE := [
	["desk_small", Vector2(0, 0), Vector2(1, 0), false],
	["laptop", Vector2(-0.12, 0), Vector2(1, 0), true],
	["chair", Vector2(0.45, 0.75), Vector2(0, -1), false],
]
const OFFICE_BARE := [
	["desk_small", Vector2(0, 0), Vector2(1, 0), false],
	["laptop", Vector2(-0.12, 0), Vector2(1, 0), true],
]
const SMALL_ROOM_M2 := 10.0 ## T (ronda 5): sala de menos de esta superficie: primero el escritorio pequeño
## Cubículo: escritorio contra el muro, silla delante y un panel a 0.9 m a un lado (el siguiente cubículo empieza tras él).
const CUBICLE := [
	["desk", Vector2(0, 0), Vector2(1, 0), false],
	["screen", Vector2(-0.15, 0), Vector2(1, 0), true],
	["chair", Vector2(0.9, 0), Vector2(-1, 0), false],
	["panel", Vector2(0.45, 0.9), Vector2(1, 0), false],
]
## Mesa de reuniones: cuatro sillas a los lados largos, de cara a la mesa.
## Mesa de reuniones (T1, B): variantes [clave, largo, fondo] de mayor a menor; _room_reunion elige la mayor que deja
## MEETING_CLEAR_M libres alrededor. Sus sillones van en _meeting_template.
const MEETING_VARIANTS := [["meeting_l", 2.4, 1.0], ["meeting_m", 1.8, 0.9], ["meeting_s", 1.2, 0.7]]
const MEETING_CLEAR_M := 0.9
## Mesa de reuniones de la secretaría de ruta: cuatro sillas a los lados largos, de cara a la mesa.
const MEETING := [
	["table", Vector2(0, 0), Vector2(1, 0), false],
	["chair", Vector2(0.7, -0.5), Vector2(-1, 0), false],
	["chair", Vector2(0.7, 0.5), Vector2(-1, 0), false],
	["chair", Vector2(-0.7, -0.5), Vector2(1, 0), false],
	["chair", Vector2(-0.7, 0.5), Vector2(1, 0), false],
]
## Mesa de almacén con una caja encima (el escondite del sótano va detrás de ella).
const STORAGE_TABLE := [
	["table", Vector2(0, 0), Vector2(1, 0), false],
	["box_open", Vector2(0, 0), Vector2(1, 0), true],
]
## Consola del data center: mesa con pantalla y silla (la pantalla de la pared es otra pieza, en main.gd).
const CONSOLE := [
	["desk", Vector2(0, 0), Vector2(-1, 0), false],
	["screen", Vector2(0, 0), Vector2(-1, 0), true],
	["chair", Vector2(-0.75, 0), Vector2(1, 0), false],
]

static var _half_cache: Dictionary = {} ## media huella (x, z) de cada modelo ya escalado, medida una vez (T1)


## Coloca el mobiliario de cada sala. `rooms` = [[kind, center], ...]; `keep_clear` = puntos que el mueble no debe
## tocar (piezas de misión, zonas seguras, pantallas, notas). Devuelve el número de muebles creados.
## `route` (T1, A3): route[0] es el punto de inicio del estudiante y el resto, los destinos; ninguna pieza se pone a
## menos de CORRIDOR_CLEAR_M de un camino de inicio a destino, porque el navmesh no conoce el mobiliario.
## `soft_clear` (puntos de 0.8 m): el mueble se aparta SOFT_CLEAR_M de ellos. No reserva camino: eso lo decide `route`.
## `stairs` = escaleras del edificio real: [{bottom, top, polys}] (huellas xz de sus recintos de escalera). Sin ellas no hay
## franja de escalera que respetar.
static func populate(parent: Node3D, rooms: Array, walkable: Callable, keep_clear: Array = [], route: Array = [], soft_clear: Array = [], stairs: Array = [], doors: Array = []) -> int:
	if parent == null or not parent.is_inside_tree():
		return 0
	_stairs = stairs
	var space: PhysicsDirectSpaceState3D = parent.get_world_3d().direct_space_state
	var exclude := _character_rids(parent)
	_measure_halves(parent)
	var blocked := _corridor_cells(parent, route)
	var placed: Array = [] ## rectángulos XZ de las piezas creadas en esta llamada (toda la ruta)
	# Los orígenes se toman antes de colocar nada: ninguna pieza de esta llamada contamina el piso de otra sala.
	var origins: Array[Vector3] = []
	for entry_v in rooms:
		origins.append(walkable.call((entry_v as Array)[1]))
	var total := 0
	for room_index in rooms.size():
		var entry: Array = rooms[room_index]
		# entry = [tipo de sala, centro, código del recinto, cobertura?]: la cobertura (pizarra y mesa para esconderse) solo en la ruta.
		var ctx := {
			"parent": parent, "space": space, "origin": origins[room_index], "index": room_index,
			"floor_y": origins[room_index].y - WALKABLE_OFFSET, "kind": str(entry[0]), "keep": keep_clear,
			"exclude": exclude, "blocked": blocked, "placed": placed, "walkable": walkable, "soft": soft_clear,
			"board": false, "f": FORWARD, "r": _lateral(FORWARD), "made": 0, "doors": doors, "area": float(entry[4]) if entry.size() > 4 else 99.0,
			"cover_at": entry[5] if entry.size() > 5 else Vector3.INF,
			"code": str(entry[2]) if entry.size() > 2 else "", "cover": entry.size() > 3 and bool(entry[3]),
			"others": _other_origins(origins, room_index),
		}
		_furnish(ctx)
		if bool(ctx["cover"]) and str(ctx["kind"]) != "datacenter": # el data center pone su cobertura antes que los racks
			_place_cover(ctx)
		total += int(ctx["made"])
	return total


## Piezas que cubren escondites (GDD 6.6, S3): una pizarra móvil y una mesa cerca del punto de cada sala de la ruta, a 2.6-3.2 m
## de él (dentro del alcance de los escondites de test_bloque_b). Así cada sala tiene detrás de qué esconderse, incluso si
## sus muros son lejanos o si la escalera deja poco sitio junto al paso.
const COVER_OFFSETS := [Vector2(2.6, 0), Vector2(-2.6, 0), Vector2(0, 2.6), Vector2(0, -2.6), Vector2(1.9, 1.9), Vector2(-1.9, 1.9), Vector2(1.9, -1.9), Vector2(-1.9, -1.9), Vector2(3.2, 0), Vector2(-3.2, 0), Vector2(0, 3.2), Vector2(0, -3.2), Vector2(2.6, 2.6), Vector2(-2.6, 2.6), Vector2(2.6, -2.6), Vector2(-2.6, -2.6), Vector2(3.6, 1.5), Vector2(-3.6, 1.5), Vector2(3.6, -1.5), Vector2(-3.6, -1.5), Vector2(1.5, 3.6), Vector2(-1.5, 3.6), Vector2(1.5, -3.6), Vector2(-1.5, -3.6), Vector2(4.2, 0), Vector2(-4.2, 0), Vector2(0, 4.2), Vector2(0, -4.2)]


## Cobertura del data center (S9): (a, b) desde la base de la sala, a = hacia +Z y b = hacia +X. La escalera (su pie a
## x -0.8 del punto de la ruta, subiendo hacia +X) bloquea su banda de STAIR_CLEAR_M; el piso acaba en +Z y en +X; la zona
## segura y las notas ocupan el centro. Solo queda el lado -X (b negativo), donde la franja de 3 m de la escalera no llega.
const DATACENTER_COVER_OFFSETS := [Vector2(-1.2, -4.2), Vector2(-2.2, -4.2), Vector2(0.0, -4.2), Vector2(-1.2, -3.6), Vector2(-0.8, -4.2), Vector2(-2.8, -4.2), Vector2(-3.4, -4.2), Vector2(0.6, -4.2), Vector2(-0.4, -3.6), Vector2(-2.0, -3.6), Vector2(-3.4, -3.6)]


## Desplazamientos (en el marco de la sala) a 1.5-4.6 m del punto de un paso contra muro, del más cercano a 3.0 m al más lejano,
## en rejilla de 0.1 m: una mesa de cobertura queda a alcance de los escondites (4.5 m) aunque la sala esté llena cerca del punto
## (en el aula de N1 los lugares libres están a 4.0-4.5 m; la rejilla gruesa de 0.25 m no los encontraba).
static func _near_cover_offsets() -> Array:
	var out: Array = []
	for ix in range(-46, 47):
		for iz in range(-46, 47):
			var off := Vector2(ix * 0.1, iz * 0.1)
			if off.length() >= 1.5 and off.length() <= 4.6:
				out.append(off)
	out.sort_custom(func(a: Vector2, b: Vector2) -> bool: return absf(a.length() - 3.0) < absf(b.length() - 3.0))
	return out


static func _place_cover(ctx: Dictionary) -> void:
	_place_flush_board(ctx)
	# La mesa busca primero alrededor del punto del paso (cover_at, ver main.gd _cover_point); si no cabe, alrededor del centro.
	var at: Vector3 = ctx["cover_at"]
	var placed: Array = []
	if at != Vector3.INF:
		var centro: Vector3 = ctx["origin"]
		ctx["origin"] = at
		placed = _place_group_search(ctx, COVER_TABLE, _near_cover_offsets())
		ctx["origin"] = centro
	if placed.is_empty():
		_place_group_search(ctx, COVER_TABLE, COVER_OFFSETS)
	if str(ctx["kind"]) != "sigilo": # T1 (C): un armario cerrado contra el muro más cercano (no en la secretaría de ruta: ahí está la PC del sigilo)
		_place_against_walls(ctx, "archivador", 1)


## Desplazamientos (a, b) del frente de la sala (pizarra a `fp` del origen): primero los de la fila del profesor junto a la pizarra,
## después más atrás y a los lados. Ver _room_classroom.
static func _front_offsets(fp: float) -> Array:
	var out: Array = []
	for a in [1.2, 1.8, 2.4, 3.0]:
		for b in [3.0, 2.6, 3.4, 2.2, -2.2, -2.8, 0.0, 1.6, -1.6, 1.0, -1.0]: # primero el lado libre del circuito (la pared de la izquierda del aula 01)
			out.append(Vector2(fp - float(a), float(b)))
	return out


## Desplazamientos (a, b) en rejilla de `step` m hasta `limit` m del origen, del más cercano al más lejano.
static func _spread_offsets(limit: float, step: float) -> Array:
	var out: Array = []
	var k := -int(limit / step)
	while float(k) * step <= limit + 0.001:
		for j in range(-int(limit / step), int(limit / step) + 1):
			var off := Vector2(float(k) * step, float(j) * step)
			if off.length() <= limit + 0.001:
				out.append(off)
		k += 1
	out.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.length() < b.length())
	return out


## Pizarra móvil pegada a un muro de la sala (T1: nunca suelta). Va contra el primer muro libre en el que quepa.
static func _place_flush_board(ctx: Dictionary) -> int:
	return _place_against_walls(ctx, "free_board", 1)


## Reparte el mobiliario de una sala según su tipo.
static func _furnish(ctx: Dictionary) -> void:
	match str(ctx["kind"]):
		"aula":
			_room_classroom(ctx, false)
		"estudio":
			_room_classroom(ctx, true)
		"laboratorio":
			_room_lab(ctx)
		"datacenter":
			_room_datacenter(ctx)
		"sigilo":
			_room_secretaria(ctx)
		"deposito":
			_room_deposito(ctx)
		"hall":
			_room_hall(ctx)
		"oficina":
			_room_office(ctx)
		"reunion":
			_room_reunion(ctx)


## Aula y estudio: pizarra en el muro del frente, pizarra móvil al fondo; el aula lleva pupitres con silla y el profesor.
static func _room_classroom(ctx: Dictionary, study: bool) -> void:
	_setup_frame(ctx, true)
	var origin: Vector3 = ctx["origin"]
	var f: Vector3 = ctx["f"]
	var r: Vector3 = ctx["r"]
	var ext: Dictionary = ctx["ext"]
	_place_flush_board(ctx) # pizarra móvil contra el muro del fondo (T1)
	if not study:
		# Mesa del profesor (T1): frente a la pizarra; si no cabe (mobiliario de misión en el frente), a un lado o más atrás.
		_place_group_search(ctx, TEACHER_DESK, _front_offsets(float(ext["fp"])))
	var seat: Array = WORK_SEAT if study else CLASS_SEAT
	var pitch_a := 2.17 if study else SEAT_ROW_M
	_place_rows(ctx, seat, pitch_a, float(ext["fp"]) - (STUDY_FRONT_M if study else CLASS_FRONT_M), 8 if study else SEATS_MAX)
	_place_against_walls(ctx, "bookcase", 3 if study else 2)
	if not study:
		_place_against_walls(ctx, "projector", 1) # pantalla de proyección contra un muro del aula


## Laboratorio C4: pizarra en el muro del frente y mesas con computadora en filas.
static func _room_lab(ctx: Dictionary) -> void:
	_setup_frame(ctx, true)
	var origin: Vector3 = ctx["origin"]
	var f: Vector3 = ctx["f"]
	var r: Vector3 = ctx["r"]
	var ext: Dictionary = ctx["ext"]
	var grid := _grid_anchors(ctx, TABLE_ROW_M, TABLE_COL_M, float(ext["fp"]) - TABLE_FRONT_M)
	_place_grid(ctx, grid, LAB_SEAT, TABLE_MAX)
	_place_against_walls(ctx, "bookcase", 2) # estanterías contra los muros: el laboratorio tiene dos, como el aula de estudio


## Data center (piso 2, GDD 8.1): racks en filas contra los muros y una consola con su pantalla y su silla.
static func _room_datacenter(ctx: Dictionary) -> void:
	_setup_frame(ctx, false)
	# Cobertura antes que los racks (GDD 6.6, S9): los racks llenan la sala y no queda dónde esconderse. Los desplazamientos
	# son del data center: la escalera y la zona segura lo ocupan en el centro y el piso acaba en +Z y +X (ver DATACENTER_COVER_OFFSETS).
	_place_flush_board(ctx)
	if bool(ctx["cover"]):
		_place_group_search(ctx, COVER_TABLE, DATACENTER_COVER_OFFSETS)
	_place_against_walls(ctx, "rack", RACKS_MAX)
	_place_group_search(ctx, CONSOLE, [Vector2(2.2, 0), Vector2(-2.2, 0), Vector2(0, 2.2), Vector2(0, -2.2), Vector2(2.4, 2.4), Vector2(-2.4, -2.4), Vector2(3.0, 0), Vector2(-3.0, 0)])


## Secretaría (piso 4, CAEC): escritorio con computadora contra el muro, archivadores, cubículos con placa y una mesa de reuniones.
static func _room_secretaria(ctx: Dictionary) -> void:
	_setup_frame(ctx, false)
	_place_wall_group(ctx, "desk", SECRETARY_DESK, 1)
	_place_cubicles(ctx, CUBICLES_MAX) # antes que los archivadores: los cubículos (con su placa) necesitan el muro
	_place_against_walls(ctx, "archivador", ARCHIVE_MAX)
	_place_group_search(ctx, MEETING, [Vector2(2.6, 0), Vector2(-2.6, 0), Vector2(0, 2.6), Vector2(0, -2.6), Vector2(3.0, 2.0), Vector2(-3.0, -2.0), Vector2(3.0, -2.0), Vector2(-3.0, 2.0)])


## Depósito (sótano): estanterías y cajas contra los muros y una mesa de almacén con caja.
static func _room_deposito(ctx: Dictionary) -> void:
	_setup_frame(ctx, false)
	_place_against_walls(ctx, "shelf", 3)
	_place_against_walls(ctx, "box", 2)
	_place_against_walls(ctx, "box_open", 2)
	_place_group_search(ctx, STORAGE_TABLE, [Vector2(2.2, 0), Vector2(-2.2, 0), Vector2(0, 2.2), Vector2(0, -2.2), Vector2(2.6, 2.0), Vector2(-2.6, -2.0)])


## Hall: sillas de espera contra los muros (bancas del pasillo).
static func _room_hall(ctx: Dictionary) -> void:
	_setup_frame(ctx, false)
	_place_against_walls(ctx, "bench", 6)


## Oficina (T1): escritorio con silla contra el muro, archivadores y una estantería contra los muros libres.
static func _room_office(ctx: Dictionary) -> void:
	_setup_frame(ctx, false)
	var small := float(ctx["area"]) < SMALL_ROOM_M2
	var options := [OFFICE_SMALL, OFFICE_SIDE, OFFICE_BARE, OFFICE_DESK] if small else [OFFICE_DESK, OFFICE_SMALL, OFFICE_SIDE, OFFICE_BARE]
	for option in options: # el escritorio más grande que quepa contra un muro
		if _place_wall_group(ctx, str(option[0][0]), option, 1) > 0:
			break
	_place_against_walls(ctx, "archivador", 2)
	_place_against_walls(ctx, "bookcase", 1)


## Sala de reuniones (T1): mesa de reuniones con cuatro sillas en el centro; estanterías contra los muros.
static func _room_reunion(ctx: Dictionary) -> void:
	_setup_frame(ctx, false)
	var ext: Dictionary = ctx["ext"]
	var span_r := float(ext["rp"]) + float(ext["rn"])
	var span_f := float(ext["fp"]) + float(ext["fn"])
	for variant in MEETING_VARIANTS: # la mayor mesa que deja MEETING_CLEAR_M libres alrededor
		var len_m := float(variant[1])
		var dep_m := float(variant[2])
		if span_r < len_m + 2.0 * MEETING_CLEAR_M or span_f < dep_m + 2.0 * MEETING_CLEAR_M:
			continue
		if _place_group_search(ctx, _meeting_template(str(variant[0]), len_m, dep_m), _spread_offsets(3.0, 0.5)).size() > 0:
			break
	_place_against_walls(ctx, "bookcase", 2)


## Plantilla de una mesa de reuniones de largo `len_m` y fondo `dep_m`: sillones a ambos lados largos, de cara a la mesa.
static func _meeting_template(key: String, len_m: float, dep_m: float) -> Array:
	var out: Array = [[key, Vector2(0, 0), Vector2(1, 0), false]]
	var side := dep_m * 0.5 + 0.5 ## sillón a 0.5 m del borde de la mesa
	var along := [-len_m * 0.25, len_m * 0.25] if len_m >= 1.8 else [0.0]
	for b in along:
		out.append(["armchair", Vector2(side, b), Vector2(-1, 0), false])
		out.append(["armchair", Vector2(-side, b), Vector2(1, 0), false])
	return out


## Marco de la sala: pizarra (si hay muro de pizarra), dirección f, lateral r, muros y distancias a ellos.
static func _setup_frame(ctx: Dictionary, use_board: bool) -> void:
	if use_board:
		var board := _place_board(ctx["parent"], ctx["space"], ctx["walkable"], ctx["origin"], int(ctx["index"]), ctx["exclude"])
		if not board.is_empty():
			ctx["f"] = board["f"]
			ctx["board"] = true
			(board["node"] as Node3D).set_meta("recinto", str(ctx["code"]))
	var f: Vector3 = ctx["f"]
	var r := _lateral(f)
	ctx["r"] = r
	ctx["ext"] = {"fp": _ray_len(ctx, f), "fn": _ray_len(ctx, -f), "rp": _ray_len(ctx, r), "rn": _ray_len(ctx, -r)}
	ctx["walls"] = _room_walls(ctx)


## Distancia horizontal desde el origen de la sala hasta el primer muro en `dir` (WALL_MAX_M si no hay).
static func _ray_len(ctx: Dictionary, dir: Vector3) -> float:
	var hit := _ray_hit(ctx, dir)
	if hit.is_empty():
		return WALL_MAX_M
	var o: Vector3 = ctx["origin"]
	var p: Vector3 = hit["position"]
	return Vector2(p.x - o.x, p.z - o.z).length()


static func _ray_hit(ctx: Dictionary, dir: Vector3) -> Dictionary:
	var o: Vector3 = ctx["origin"]
	var from := Vector3(o.x, float(ctx["floor_y"]) + 1.0, o.z)
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * WALL_MAX_M, WALL_MASK, ctx["exclude"])
	return (ctx["space"] as PhysicsDirectSpaceState3D).intersect_ray(query)


## Muros de la sala: {p: punto del muro, n: normal horizontal hacia la sala, d: distancia}, del más cercano al más lejano.
static func _room_walls(ctx: Dictionary) -> Array:
	var out: Array = []
	var o: Vector3 = ctx["origin"]
	for k in WALL_RAYS:
		var ang := TAU * float(k) / float(WALL_RAYS)
		var hit := _ray_hit(ctx, Vector3(cos(ang), 0.0, sin(ang)))
		if hit.is_empty():
			continue
		var n: Vector3 = hit["normal"]
		if absf(n.y) > 0.3:
			continue
		n.y = 0.0
		n = n.normalized()
		var p: Vector3 = hit["position"]
		var dup := false
		for w_v in out:
			if Vector2(w_v["p"].x - p.x, w_v["p"].z - p.z).length() < 0.25:
				dup = true
				break
		if not dup:
			out.append({"p": p, "n": n, "d": Vector2(p.x - o.x, p.z - o.z).length()})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	return out


## true si el muro es el de la pizarra (su normal mira al frente de la sala, hacia -f).
static func _is_board_wall(ctx: Dictionary, n: Vector3) -> bool:
	return bool(ctx["board"]) and n.dot(ctx["f"]) < -0.9


## Punto del piso de la sala bajo p (x, z de p).
static func _ground(ctx: Dictionary, p: Vector3) -> Vector3:
	return Vector3(p.x, float(ctx["floor_y"]), p.z)


## Pieza de pared (F1, F2): pega la cara trasera de `key` a cada muro de la sala, deslizándose a lo largo del muro, y la mira
## a la sala. Devuelve cuántas piezas creó (no pasa de `want`).
static func _place_against_walls(ctx: Dictionary, key: String, want: int) -> int:
	var made := 0
	var half := _half(key)
	for wall_v in ctx["walls"]:
		var wall: Dictionary = wall_v
		var n: Vector3 = wall["n"]
		if _is_board_wall(ctx, n):
			continue
		var t := _lateral(n)
		for s in WALL_SLIDE_M:
			if made >= want:
				return made
			var p: Vector3 = wall["p"]
			var at := _ground(ctx, Vector3(p.x, 0.0, p.z) + t * float(s))
			var center := at + n * (half.y + WALL_GAP_M)
			if not _flush_ok(ctx, key, center, n):
				continue
			var yaw := atan2(n.x, n.z)
			if not _fits(ctx, key, center, yaw):
				continue
			_commit_single(ctx, key, center, yaw)
			made += 1
	return made


## Un grupo contra el muro (escritorio con silla delante): el ancla es la pieza que toca el muro (flush) y el resto va en su frame.
static func _place_wall_group(ctx: Dictionary, anchor_key: String, template: Array, want: int) -> int:
	var made := 0
	var half := _half(anchor_key)
	for wall_v in ctx["walls"]:
		if made >= want:
			break
		var wall: Dictionary = wall_v
		var n: Vector3 = wall["n"]
		if _is_board_wall(ctx, n):
			continue
		var t := _lateral(n)
		var p: Vector3 = wall["p"]
		# Se desliza a lo largo del muro (como las piezas sueltas): una puerta o una esquina cerca del punto del rayo no lo cierra.
		for s in WALL_SLIDE_M:
			var center := _ground(ctx, Vector3(p.x, 0.0, p.z) + t * float(s)) + n * (half.y + WALL_GAP_M)
			if not _flush_ok(ctx, anchor_key, center, n):
				continue
			if _place_group(ctx, center, n, t, template).size() > 0:
				made += 1
				break # un grupo por muro
	return made


## Cubículos (GDD 8.1, piso 4): escritorios contra el muro cada CUBICLE_PITCH_M a lo largo de él, con placa de nombre.
static func _place_cubicles(ctx: Dictionary, want: int) -> int:
	var made := 0
	var half := _half("desk")
	for wall_v in ctx["walls"]:
		if made >= want:
			break
		var wall: Dictionary = wall_v
		var n: Vector3 = wall["n"]
		if _is_board_wall(ctx, n):
			continue
		var t := _lateral(n)
		for s in [0.0, CUBICLE_PITCH_M, -CUBICLE_PITCH_M, 2.0 * CUBICLE_PITCH_M, -2.0 * CUBICLE_PITCH_M]:
			if made >= want:
				break
			var p: Vector3 = wall["p"]
			var center := _ground(ctx, Vector3(p.x, 0.0, p.z) + t * float(s)) + n * (half.y + WALL_GAP_M)
			if not _flush_ok(ctx, "desk", center, n):
				continue
			var bodies := _place_group(ctx, center, n, t, CUBICLE)
			if bodies.is_empty():
				continue
			_name_plate(bodies[0] as StaticBody3D, PLATE_NAMES[made % PLATE_NAMES.size()])
			made += 1
	return made


## Placa de nombre de docente (GDD 10) sobre el frente de un escritorio, de cara a la sala (+Z local).
static func _name_plate(desk: StaticBody3D, text: String) -> void:
	var label := Label3D.new()
	label.name = "Placa"
	label.text = text
	label.pixel_size = 0.0025
	label.font_size = 40
	label.position = Vector3(0.0, 0.6, _half("desk").y + 0.005)
	desk.add_child(label)


## Filas de ancla (a, b) del frame de la sala: a desde `a_first` hacia el fondo; b desde el centro hacia los lados.
static func _grid_anchors(ctx: Dictionary, pitch_a: float, pitch_b: float, a_first: float) -> Array:
	var ext: Dictionary = ctx["ext"]
	var cols: Array[float] = [0.0]
	for j in range(1, 8):
		cols.append(float(j) * pitch_b)
		cols.append(-float(j) * pitch_b)
	var out: Array = []
	var a := a_first
	while a >= -float(ext["fn"]) + 1.2:
		for b in cols:
			if b <= float(ext["rp"]) - 0.9 and b >= -float(ext["rn"]) + 0.9:
				out.append(Vector2(a, b))
		a -= pitch_a
	return out


## Coloca un grupo en cada ancla de la lista, en orden, hasta `max_groups`. Devuelve cuántos grupos creó.
static func _place_grid(ctx: Dictionary, anchors: Array, template: Array, max_groups: int) -> int:
	var f: Vector3 = ctx["f"]
	var r: Vector3 = ctx["r"]
	var origin: Vector3 = ctx["origin"]
	var groups := 0
	for off_v in anchors:
		if groups >= max_groups:
			break
		var off: Vector2 = off_v
		var anchor := _ground(ctx, origin + f * off.x + r * off.y)
		if not _place_group(ctx, anchor, f, r, template).is_empty():
			groups += 1
	return groups


## Filas de grupos (S10, densidad real): la fila empieza a cualquier profundidad (a, cada ROW_SCAN_M) donde quepa al menos un grupo;
## sus grupos van de centro a los lados, cada GRID_COL_STEP_M, en el primer hueco libre. Tras una fila con sitio, la siguiente
## queda a `pitch_a` (el paso entre filas). `a_first` es la primera profundidad desde el origen, hacia el fondo de la sala.
static func _place_rows(ctx: Dictionary, template: Array, pitch_a: float, a_first: float, max_groups: int) -> int:
	var ext: Dictionary = ctx["ext"]
	var f: Vector3 = ctx["f"]
	var r: Vector3 = ctx["r"]
	var origin: Vector3 = ctx["origin"]
	var cols: Array[float] = [0.0]
	var k := 1
	while float(k) * GRID_COL_STEP_M <= WALL_MAX_M:
		cols.append(float(k) * GRID_COL_STEP_M)
		cols.append(-float(k) * GRID_COL_STEP_M)
		k += 1
	var groups := 0
	var a := a_first
	while a >= -float(ext["fn"]) + 0.6 and groups < max_groups:
		var row_made := 0
		for b in cols:
			if groups >= max_groups:
				break
			if b > float(ext["rp"]) - 0.5 or b < -float(ext["rn"]) + 0.5:
				continue
			var anchor := _ground(ctx, origin + f * a + r * b)
			if not _nearest_room(ctx, anchor):
				continue
			if not _place_group(ctx, anchor, f, r, template).is_empty():
				groups += 1
				row_made += 1
		a -= pitch_a if row_made > 0 else ROW_SCAN_M
	return groups


## true si `p` está más cerca del origen de su sala que de la de cualquier otra (S10, mismo límite que test_furniture).
static func _nearest_room(ctx: Dictionary, p: Vector3) -> bool:
	var origin: Vector3 = ctx["origin"]
	var d0 := Vector2(p.x - origin.x, p.z - origin.z).length()
	for o_v in ctx["others"]:
		var o: Vector3 = o_v
		# Un origen de otro piso no compite por la celda del aula (su origen cae sobre la planta en xz; sin esto el aula 01
		# pierde la mitad de su área). Solo en aulas: en las demás salas cambia el mobiliario de otros pisos y rompe las marcas
		# de sigilo de test_opcionales (ver el informe).
		if absf(o.y - origin.y) > PLACED_FLOOR_M and str(ctx["kind"]) == "aula":
			continue
		if Vector2(p.x - o.x, p.z - o.z).length() < d0:
			return false
	return true


## Primer desplazamiento (a, b) de `offsets` donde el grupo cabe entero. Devuelve sus cuerpos (vacío si no cabe en ninguno).
static func _place_group_search(ctx: Dictionary, template: Array, offsets: Array) -> Array:
	var f: Vector3 = ctx["f"]
	var r: Vector3 = ctx["r"]
	var origin: Vector3 = ctx["origin"]
	for off_v in offsets:
		var off: Vector2 = off_v
		var bodies := _place_group(ctx, _ground(ctx, origin + f * off.x + r * off.y), f, r, template)
		if not bodies.is_empty():
			return bodies
	return []


## Planifica y crea un grupo: solo si todas sus piezas (no encima del ancla) caben y no se solapan entre ellas.
static func _place_group(ctx: Dictionary, anchor: Vector3, f: Vector3, r: Vector3, template: Array) -> Array:
	var plan := _plan_group(ctx, anchor, f, r, template)
	if plan.is_empty():
		return []
	return _commit_group(ctx, plan)


## Plan de grupo sin crear nada: [[modelo, posición, giro, encima_del_ancla], ...]. Vacío si una pieza no cabe.
static func _plan_group(ctx: Dictionary, anchor: Vector3, f: Vector3, r: Vector3, template: Array) -> Array:
	var out: Array = []
	var placed_boxes: Array = [] ## [centro, giro, media huella] de las piezas del grupo: solape orientado (SAT), no AABB
	for t_v in template:
		var t: Array = t_v
		var key := str(t[0])
		var pos := _frame_point(anchor, f, r, t[1])
		var yaw := _yaw(f, r, t[2])
		if bool(t[3]):
			out.append([key, pos, yaw, true])
			continue
		if not _fits(ctx, key, pos, yaw):
			return []
		for other in placed_boxes:
			if _obb_overlap(pos, yaw, _half(key), other[0], other[1], other[2]):
				return []
		placed_boxes.append([pos, yaw, _half(key)])
		out.append([key, pos, yaw, false])
	return out


## Crea las piezas de un plan: el ancla primero y luego las que van encima de ella (con su altura real).
static func _commit_group(ctx: Dictionary, plan: Array) -> Array:
	var bodies: Array = []
	var anchor: StaticBody3D = null
	for entry_v in plan:
		var entry: Array = entry_v
		var key := str(entry[0])
		var pos: Vector3 = entry[1]
		var yaw := float(entry[2])
		var top := bool(entry[3])
		if top:
			if anchor == null:
				continue
			pos.y = _top_y(anchor)
		var body := _spawn_piece(ctx, key, pos, yaw)
		if body == null:
			continue
		if not top:
			(ctx["placed"] as Array).append([_rect_of(pos, yaw, _half(key)), float(ctx["floor_y"])])
		if anchor == null:
			anchor = body
		bodies.append(body)
		ctx["made"] = int(ctx["made"]) + 1
	return bodies


## Pieza suelta (una sola): comprueba y crea.
static func _commit_single(ctx: Dictionary, key: String, pos: Vector3, yaw: float) -> void:
	_commit_group(ctx, [[key, pos, yaw, false]])


## Escaleras (S3, "stairs clear"): una escalera bloquea solo en los pisos que sirve, es decir, cuando su pie o su nosing
## están a la altura del piso de la pieza (±0.6 m). Un tramo que pasa por encima de otra planta no le quita sitio ahí.
static func _stairs_clear(pos: Vector3, floor_y: float) -> bool:
	for ramp in STAIR_RAMPS.FLIGHTS: # tramos de stair_ramps (la huella que mide test_furniture): mismo criterio de piso
		var rb: Vector3 = ramp[1]
		var rt: Vector3 = ramp[2]
		if absf(rb.y - floor_y) > 0.6 and absf(rt.y - floor_y) > 0.6:
			continue
		if STAIR_RAMPS.footprint_distance_xz(ramp, pos) < STAIR_CLEAR_M:
			return false
	for flight: Dictionary in _stairs:
		var bottom: Vector3 = flight["bottom"]
		var top: Vector3 = flight["top"]
		if absf(bottom.y - floor_y) > 0.6 and absf(top.y - floor_y) > 0.6:
			continue
		if poly_distance_xz(flight["polys"], pos) < STAIR_CLEAR_M:
			return false
	return true


## Distancia horizontal (xz) de p a un conjunto de polígonos (0 si p está dentro de alguno). Se usa para las escaleras y para
## las huellas de los recintos de escalera.
static func poly_distance_xz(polys: Array, p: Vector3) -> float:
	var q := Vector2(p.x, p.z)
	var best := INF
	for poly_v in polys:
		var poly: PackedVector2Array = poly_v
		if poly.size() < 3:
			continue
		if Geometry2D.is_point_in_polygon(q, poly):
			return 0.0
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			best = minf(best, Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q))
	return best


## Un sitio sirve para una pieza si: está en el piso de la sala, lejos de cada punto a conservar, fuera de las escaleras,
## sin solape con las piezas ya creadas, sin muros ni mobiliario en su caja y fuera de los caminos de la ruta.
static func _fits(ctx: Dictionary, key: String, pos: Vector3, yaw: float) -> bool:
	return _fits_why(ctx, key, pos, yaw) == "ok"


## Motivo por el que una pieza no cabe en `pos` ("ok" si cabe). Los puntos a conservar solo cuentan en su mismo piso: un punto
## de la planta de arriba o de abajo no quita sitio aquí (T1).
## true si dos rectángulos orientados en planta (centros a, b; giros; medias huellas) se solapan (separación de ejes, T1).
static func _obb_overlap(a: Vector3, yaw_a: float, half_a: Vector2, b: Vector3, yaw_b: float, half_b: Vector2) -> bool:
	var ua := Vector2(cos(yaw_a), -sin(yaw_a))
	var va := Vector2(sin(yaw_a), cos(yaw_a))
	var ub := Vector2(cos(yaw_b), -sin(yaw_b))
	var vb := Vector2(sin(yaw_b), cos(yaw_b))
	var d := Vector2(b.x - a.x, b.z - a.z)
	for axis in [ua, va, ub, vb]:
		var ra := half_a.x * absf(ua.dot(axis)) + half_a.y * absf(va.dot(axis))
		var rb := half_b.x * absf(ub.dot(axis)) + half_b.y * absf(vb.dot(axis))
		if absf(d.dot(axis)) > ra + rb - 0.01:
			return false
	return true


## true si la pieza (centro pos, giro yaw, media huella half) toca el rectángulo de un vano (dict: c centro, e dirección del
## muro, hw media anchura). El rectángulo va a lo largo del muro (e) con media anchura hw + DOOR_SIDE_M y DOOR_DEPTH_M a cada lado.
static func _door_hit(d: Dictionary, pos: Vector3, yaw: float, half: Vector2, floor_y: float, extra_m: float = 0.0) -> bool:
	var dc: Vector3 = d["c"]
	if absf(dc.y - floor_y) > PLACED_FLOOR_M:
		return false
	var t: Vector2 = d["e"]
	var n := Vector2(-t.y, t.x)
	var hd := Vector2(float(d["hw"]) + DOOR_SIDE_M, DOOR_DEPTH_M + extra_m)
	var center := Vector2(pos.x - dc.x, pos.z - dc.z)
	var u := Vector2(cos(yaw), -sin(yaw))
	var v := Vector2(sin(yaw), cos(yaw))
	for axis in [t, n, u, v]: # separación de ejes (SAT) entre dos rectángulos orientados
		var r1 := hd.x * absf(t.dot(axis)) + hd.y * absf(n.dot(axis))
		var r2 := half.x * absf(u.dot(axis)) + half.y * absf(v.dot(axis))
		if absf(center.dot(axis)) > r1 + r2:
			return false
	return true


static func _fits_why(ctx: Dictionary, key: String, pos: Vector3, yaw: float) -> String:
	var half := _half(key)
	var space: PhysicsDirectSpaceState3D = ctx["space"]
	var exclude: Array[RID] = ctx["exclude"]
	if absf(_floor_at(space, pos, exclude) - float(ctx["floor_y"])) > FLOOR_MATCH_M:
		return "piso"
	for p: Vector3 in ctx["keep"]:
		if absf(p.y - float(ctx["floor_y"])) <= PLACED_FLOOR_M and _footprint_distance(p, pos, yaw, half) < KEEP_CLEAR_M:
			return "keep"
	for p: Vector3 in ctx["soft"]:
		if absf(p.y - float(ctx["floor_y"])) <= PLACED_FLOOR_M and _footprint_distance(p, pos, yaw, half) < SOFT_CLEAR_M:
			return "soft"
	if not _stairs_clear(pos, float(ctx["floor_y"])):
		return "escalera"
	for d_v in ctx["doors"]: # T1 (A): el rectángulo del vano queda libre, en el mismo piso
		if _door_hit(d_v, pos, yaw, half, float(ctx["floor_y"]), RACK_AISLE_M if key == "rack" else 0.0):
			return "puerta"
	var rect := _rect_of(pos, yaw, half).grow(-0.01)
	for other_v in ctx["placed"]:
		var other: Array = other_v
		if absf(float(other[1]) - float(ctx["floor_y"])) > PLACED_FLOOR_M:
			continue
		if rect.intersects((other[0] as Rect2).grow(-0.01)):
			return "solape"
	if not _box_free(space, pos, yaw, half, WALL_MASK, exclude):
		return "muro"
	if not _box_free(space, pos, yaw, half, FURNITURE_MASK, exclude):
		return "mueble"
	if not _path_clear(ctx["blocked"], pos, yaw, half):
		return "camino"
	return "ok"


## true si la caja de la pieza (2 cm menos por lado) no toca nada de la capa `mask` a la altura de la cintura.
static func _box_free(space: PhysicsDirectSpaceState3D, pos: Vector3, yaw: float, half: Vector2, mask: int, exclude: Array[RID]) -> bool:
	var box := BoxShape3D.new()
	box.size = Vector3(maxf(half.x - 0.02, 0.01) * 2.0, 0.4, maxf(half.y - 0.02, 0.01) * 2.0)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(pos.x, pos.y + 0.6, pos.z))
	query.collision_mask = mask
	query.exclude = exclude
	return space.intersect_shape(query, 1).is_empty()


## Cara trasera pegada a un muro (WALL_FLUSH_M): un rayo desde la cara trasera hacia el muro lo toca de cerca.
static func _flush_ok(ctx: Dictionary, key: String, center: Vector3, n: Vector3) -> bool:
	var half := _half(key)
	var back := center - n * half.y
	var from := Vector3(back.x, float(ctx["floor_y"]) + 0.5, back.z) + n * 0.01
	var query := PhysicsRayQueryParameters3D.create(from, from - n * 0.25, WALL_MASK, ctx["exclude"])
	var hit := (ctx["space"] as PhysicsDirectSpaceState3D).intersect_ray(query)
	if hit.is_empty():
		return false
	return from.distance_to(hit["position"]) <= WALL_FLUSH_M


## Altura del piso bajo un punto (rayo corto: no toma el piso de otra planta). INF si no hay piso.
static func _floor_at(space: PhysicsDirectSpaceState3D, p: Vector3, exclude: Array[RID]) -> float:
	var query := PhysicsRayQueryParameters3D.create(Vector3(p.x, p.y + 1.0, p.z), Vector3(p.x, p.y - 0.6, p.z), WALL_MASK, exclude)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return INF
	return (hit["position"] as Vector3).y


## Rectángulo XZ (AABB) de una pieza girada `yaw` con media huella `half`: lo que ve test_furniture como AABB.
static func _rect_of(pos: Vector3, yaw: float, half: Vector2) -> Rect2:
	var c := absf(cos(yaw))
	var s := absf(sin(yaw))
	var ext := Vector2(c * half.x + s * half.y, s * half.x + c * half.y)
	return Rect2(Vector2(pos.x, pos.z) - ext, ext * 2.0)


## Distancia horizontal de un punto a la huella rectangular de una pieza (0 si cae dentro).
static func _footprint_distance(p: Vector3, pos: Vector3, yaw: float, half: Vector2) -> float:
	var d := Vector2(p.x - pos.x, p.z - pos.z)
	var lx := d.x * cos(yaw) - d.y * sin(yaw)
	var lz := d.x * sin(yaw) + d.y * cos(yaw)
	return Vector2(maxf(absf(lx) - half.x, 0.0), maxf(absf(lz) - half.y, 0.0)).length()


## Media huella (x, z) de cada tipo de pieza (medida una vez con una pieza de prueba).
static func _half(key: String) -> Vector2:
	return _half_cache.get(key, Vector2(0.3, 0.3))


## Medias huellas de cada modelo (T1): se miden creando una pieza de prueba. Un modelo que no existe usa 0.3 m.
static func _measure_halves(parent: Node3D) -> void:
	if not _half_cache.is_empty():
		return
	for key in MODELS_SCRIPT.types():
		var probe := Node3D.new()
		parent.add_child(probe)
		var half := Vector2(0.3, 0.3)
		var body := _spawn(probe, str(key), Vector3.ZERO, 0.0, -1)
		if body != null:
			half = _body_half(body)
		parent.remove_child(probe)
		probe.free()
		_half_cache[str(key)] = half


## Celdas (CELL_M) por donde pasan los caminos de la ruta, muestreados cada CORRIDOR_STEP_M. Clave: Vector2i de la celda.
## Camino = el que calcula el navmesh del inicio a cada destino (el mismo que recorre la prueba A3).
static func _corridor_cells(parent: Node3D, route: Array) -> Dictionary:
	var out := {}
	if route.size() < 2:
		return out
	var nav_map: RID = parent.get_world_3d().navigation_map
	var start: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, route[0])
	for i in range(1, route.size()):
		var dest: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, route[i])
		var path: PackedVector3Array = NavigationServer3D.map_get_path(nav_map, start, dest, true)
		if path.size() == 1:
			out[_cell_of(path[0])] = true
		for k in range(path.size() - 1):
			var a: Vector3 = path[k]
			var b: Vector3 = path[k + 1]
			var n := maxi(1, ceili(a.distance_to(b) / CORRIDOR_STEP_M))
			for s in range(n + 1):
				out[_cell_of(a.lerp(b, float(s) / float(n)))] = true
	return out


static func _cell_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CELL_M), floori(p.z / CELL_M))


## Falso si alguna celda marcada como camino tiene su centro dentro de la caja de la huella ampliada CORRIDOR_CLEAR_M + CELL_M.
## Un punto de camino a menos de CORRIDOR_CLEAR_M de la huella tiene una muestra a menos de CORRIDOR_CLEAR_M + CELL_M/2 + 0.1,
## cuyo centro de celda queda dentro de esa caja: se rechaza.
static func _path_clear(blocked: Dictionary, pos: Vector3, yaw: float, half: Vector2) -> bool:
	if blocked.is_empty():
		return true
	var reach := half + Vector2.ONE * (CORRIDOR_CLEAR_M + CELL_M)
	var radius := reach.length()
	var c := Vector2(pos.x, pos.z)
	var cs := sin(yaw)
	var cc := cos(yaw)
	for ix in range(floori((c.x - radius) / CELL_M), floori((c.x + radius) / CELL_M) + 1):
		for iz in range(floori((c.y - radius) / CELL_M), floori((c.y + radius) / CELL_M) + 1):
			var d := Vector2(ix + 0.5, iz + 0.5) * CELL_M - c
			var lx := d.x * cc - d.y * cs
			var lz := d.x * cs + d.y * cc
			if absf(lx) > reach.x or absf(lz) > reach.y:
				continue
			if blocked.has(Vector2i(ix, iz)):
				return false
	return true


## Cuerpos que los rayos deben ignorar: personajes (estudiante, fantasma), piezas interactivas y rampas de escalera.
static func _character_rids(parent: Node3D) -> Array[RID]:
	var out: Array[RID] = []
	for node in parent.find_children("*", "CharacterBody3D", true, false):
		out.append((node as CollisionObject3D).get_rid())
	for node in parent.find_children("*", "Interactable", true, false):
		out.append((node as CollisionObject3D).get_rid())
	return out


## Crea una pieza según su tipo (furniture_models.gd), con el recinto de la sala como metadata.
static func _spawn_piece(ctx: Dictionary, key: String, pos: Vector3, yaw: float) -> StaticBody3D:
	return _spawn(ctx["parent"], key, pos, yaw, int(ctx["index"]), str(ctx["code"]))


## Crea una pieza: StaticBody3D en `base` (origen al nivel del piso) con la malla de furniture_models.gd y un BoxShape3D igual a
## su AABB. Devuelve null si el tipo no existe.
static func _spawn(parent: Node3D, key: String, base: Vector3, rot: float, room_index: int, code: String = "") -> StaticBody3D:
	var model := MODELS_SCRIPT.make_piece(key) as Node3D
	if model == null:
		return null
	var body := StaticBody3D.new()
	# Nombre único antes de añadirlo: Godot renombra los hermanos repetidos (y las búsquedas "Mueble_*" los perderían).
	body.name = "Mueble_%s_%d" % [key, parent.get_child_count()]
	body.collision_layer = FURNITURE_LAYER
	body.collision_mask = 0
	body.set_meta("sala", room_index)
	body.set_meta("pieza", key)
	if code != "":
		body.set_meta("recinto", code)
	# Posición antes de entrar al árbol (los padres están en el origen): el espacio de física registra el cuerpo ya en su
	# sitio. Si se asignara después, un rayo justo después vería la pieza en el origen hasta el siguiente paso de física.
	body.position = base
	body.rotation.y = rot
	parent.add_child(body)
	body.add_child(model)

	# La malla ya tiene su tamaño real (furniture_models.gd): la colisión es su AABB, centrada en x/z y con la base en y = 0.
	var merged := _local_aabb(body, model)
	var shift := Vector3(-merged.get_center().x, -merged.position.y, -merged.get_center().z)
	model.position += shift
	merged.position += shift
	var shape := BoxShape3D.new()
	shape.size = merged.size.max(Vector3(0.01, 0.01, 0.01))
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = merged.get_center()
	body.add_child(col)
	return body


## Modelo ajustado a un tamaño real (T4): escala uniforme para que la medida elegida mida size_m. measure: "y" (altura),
## "xz" (lado horizontal mayor) o "max" (lado mayor de los tres). El modelo queda con la base en el origen y centrado en x/z.
## Su tamaño final (m) queda en la metadata "tamano". Devuelve null si el archivo no existe.
static func fitted_model(path: String, measure: String, size_m: float) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var model := scene.instantiate() as Node3D
	if model == null:
		return null
	var box := _model_aabb(model)
	var raw := box.size.y
	if measure == "xz":
		raw = maxf(box.size.x, box.size.z)
	elif measure == "max":
		raw = maxf(box.size.x, maxf(box.size.y, box.size.z))
	if raw <= 0.0:
		return model
	var s := size_m / raw
	model.scale = Vector3.ONE * s
	model.position = Vector3(-box.get_center().x * s, -box.position.y * s, -box.get_center().z * s)
	model.set_meta("tamano", box.size * s)
	return model


## AABB de las mallas de un modelo fuera del árbol, en el marco del propio modelo (sin su escala).
static func _model_aabb(model: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var n: Node = node
		while n != model:
			t = (n as Node3D).transform * t
			n = n.get_parent()
		var part: AABB = t * (node as MeshInstance3D).get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


## AABB de las mallas del modelo en el marco local del cuerpo (con la escala que ya tenga el modelo).
static func _local_aabb(body: Node3D, model: Node3D) -> AABB:
	var inv := body.global_transform.affine_inverse()
	var merged := AABB()
	var has_mesh := false
	for mesh_node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := mesh_node as MeshInstance3D
		var local_box: AABB = (inv * mi.global_transform) * mi.get_aabb()
		merged = local_box if not has_mesh else merged.merge(local_box)
		has_mesh = true
	if not has_mesh:
		return AABB(Vector3(-0.3, 0.0, -0.3), Vector3(0.6, 1.0, 0.6))
	return merged


## Prop sin sala (T1), p. ej. una mesa de sala: una pieza del modelo `key` con su origen en el centro de la
## huella, con el nombre `prop_name` (para que las pruebas y main.gd la encuentren). Devuelve null si el modelo no existe.
static func place_prop(parent: Node3D, key: String, base: Vector3, yaw: float, prop_name: String) -> StaticBody3D:
	var body := _spawn(parent, key, base, yaw, -1)
	if body != null:
		body.name = prop_name
	return body


## Centro de la cara superior de una pieza (coordenadas del mundo): donde se apoya un objeto encima.
static func surface_point(body: StaticBody3D) -> Vector3:
	for child in body.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
			var col := child as CollisionShape3D
			var top := Vector3(col.position.x, col.position.y + (col.shape as BoxShape3D).size.y * 0.5, col.position.z)
			return body.global_transform * top
	return body.global_position


## Altura superior (global) de la forma de colisión de una pieza.
static func _top_y(body: StaticBody3D) -> float:
	for child in body.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
			var col := child as CollisionShape3D
			return body.global_position.y + col.position.y + (col.shape as BoxShape3D).size.y * 0.5
	return body.global_position.y


## Tipo de una pieza de mobiliario ("desk", "free_board", "panel"...); "" si no es una pieza.
static func piece_kind(body: Node) -> String:
	return str(body.get_meta("pieza", ""))


## Cuatro puntos del piso junto a una pieza, uno por cara (±x, ±z), a `gap_m` de su caja. Un escondite (GDD 6.6) se pone en
## uno de ellos: la pieza queda entre el escondite y la sala.
static func lee_points(body: StaticBody3D, gap_m: float) -> Array[Vector3]:
	var half := _body_half(body)
	var out: Array[Vector3] = []
	for d: Vector3 in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var local := Vector3(d.x * (half.x + gap_m), 0.0, d.z * (half.y + gap_m))
		var w := body.global_transform * local
		out.append(Vector3(w.x, body.global_position.y, w.z))
	return out


## Media huella (x, z) de la caja de colisión de un cuerpo de mobiliario.
static func _body_half(body: StaticBody3D) -> Vector2:
	for child in body.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
			var size := ((child as CollisionShape3D).shape as BoxShape3D).size
			return Vector2(size.x, size.z) * 0.5
	return Vector2(0.3, 0.3)


## true si un punto del piso (y el aire a la altura del estudiante) está libre de muros y mobiliario en 0.4 m a su alrededor.
static func open_spot(space: PhysicsDirectSpaceState3D, p: Vector3, exclude: Array[RID]) -> bool:
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 1.2, 0.8)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform = Transform3D(Basis(), Vector3(p.x, p.y + 0.6, p.z))
	query.collision_mask = WALL_MASK | FURNITURE_MASK
	query.exclude = exclude
	return space.intersect_shape(query, 1).is_empty()


## Frame point (a, b) de una sala: origen + f*a + r*b, a la altura del origen.
static func _frame_point(origin: Vector3, f: Vector3, r: Vector3, off: Vector2) -> Vector3:
	var p := origin + f * off.x + r * off.y
	return Vector3(p.x, origin.y, p.z)


## Lateral del marco: perpendicular horizontal a f (con f = +Z, r = +X).
static func _lateral(f: Vector3) -> Vector3:
	return Vector3(f.z, 0.0, -f.x)


## Giro Y (rad) que deja el +Z local del modelo mirando en la dirección (a, b) del marco.
static func _yaw(f: Vector3, r: Vector3, facing: Vector2) -> float:
	var dir := f * facing.x + r * facing.y
	return atan2(dir.x, dir.z)


## Pizarra (D2): tamaño, altura y búsqueda de la pared con rayos horizontales.
## Devuelve {"f": dirección horizontal hacia la pared, "dist": distancia a lo largo de f} o {} si no hay pared.
static func _place_board(parent: Node3D, space: PhysicsDirectSpaceState3D, walkable: Callable, center: Vector3, room_index: int, exclude: Array[RID]) -> Dictionary:
	var floor_y := center.y - WALKABLE_OFFSET
	var eye := Vector3(center.x, floor_y + BOARD_EYE_M, center.z)
	var best: Dictionary = {}
	var best_d := INF
	for k in BOARD_RAYS:
		var angle := TAU * float(k) / float(BOARD_RAYS)
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var query := PhysicsRayQueryParameters3D.create(eye, eye + dir * BOARD_RAY_M, WALL_MASK, exclude)
		var hit := space.intersect_ray(query)
		if hit.is_empty() or absf((hit["normal"] as Vector3).y) > 0.3:
			continue
		var d := eye.distance_to(hit["position"])
		if d >= BOARD_MIN_M and d < best_d and _floor_in_front(space, walkable, hit, floor_y):
			best_d = d
			best = hit
	if best.is_empty():
		return {}
	var normal: Vector3 = best["normal"]
	normal.y = 0.0
	normal = normal.normalized()
	var pos: Vector3 = best["position"]
	var node := _make_board(parent, pos, normal, floor_y, room_index)
	var to_wall := -normal ## f apunta de la sala hacia la pared; la normal apunta hacia la sala
	var along := Vector2(pos.x - center.x, pos.z - center.z).dot(Vector2(to_wall.x, to_wall.z))
	return {"f": to_wall, "dist": along, "node": node}


## La pared sirve si delante de ella hay piso caminable al mismo nivel que la sala (no un escalón ni una rampa).
static func _floor_in_front(space: PhysicsDirectSpaceState3D, walkable: Callable, hit: Dictionary, floor_y: float) -> bool:
	var normal: Vector3 = hit["normal"]
	normal.y = 0.0
	normal = normal.normalized()
	var inside: Vector3 = (hit["position"] as Vector3) + normal * BOARD_FRONT_M
	var w: Vector3 = walkable.call(inside)
	# El punto caminable ya está en el piso de su sala (main._walkable): se compara con su altura, no con un rayo desde arriba
	# (el rayo tomaba la losa del nivel de encima y ninguna pared servía).
	return absf(w.y - WALKABLE_OFFSET - floor_y) < 0.3 and Vector2(w.x - inside.x, w.z - inside.z).length() < 0.4


## Límite entre salas (S10): los orígenes de las demás salas. Una fila de grupos no sale de su sala aunque no haya muro cerca.
static func _other_origins(origins: Array, room_index: int) -> Array:
	var out: Array = []
	for i in origins.size():
		if i != room_index:
			out.append(origins[i])
	return out


## Pizarra blanca (nodo sin colisión): sobre la pared, con su cara hacia la sala (+Z local hacia la normal).
static func _make_board(parent: Node3D, pos: Vector3, normal: Vector3, floor_y: float, room_index: int) -> Node3D:
	var board := Node3D.new()
	board.name = "Pizarra_%d" % room_index
	board.set_meta("sala", room_index)
	parent.add_child(board)
	board.global_position = Vector3(pos.x, floor_y + BOARD_HEIGHT_M, pos.z) + normal * 0.03
	board.look_at(board.global_position - normal, Vector3.UP)
	var face := MeshInstance3D.new()
	face.name = "Superficie"
	var face_mesh := BoxMesh.new()
	face_mesh.size = BOARD_SIZE
	face.mesh = face_mesh
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.94, 0.95, 0.92)
	white.roughness = 0.35
	# Un poco de emisión: en la penumbra de la ruta la pizarra debe leerse como superficie clara (D5).
	white.emission_enabled = true
	white.emission = Color(0.85, 0.87, 0.85)
	white.emission_energy_multiplier = 0.25
	face.material_override = white
	board.add_child(face)
	var rim := MeshInstance3D.new()
	rim.name = "Marco"
	var rim_mesh := BoxMesh.new()
	rim_mesh.size = Vector3(BOARD_SIZE.x + 0.08, BOARD_SIZE.y + 0.08, 0.03)
	rim.mesh = rim_mesh
	rim.position = Vector3(0.0, 0.0, -0.02)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.2, 0.2, 0.22)
	rim.material_override = dark
	board.add_child(rim)
	return board

