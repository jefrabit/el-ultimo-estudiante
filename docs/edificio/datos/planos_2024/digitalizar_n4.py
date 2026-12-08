#!/usr/bin/env python3
"""Digitalización de Cuarto nivel (N4) de la lámina OGIU jun. 2024 (04, 'Planta de distribución cuarto nivel').

Regenera:
  - n4.json (esta carpeta)
  - referencias_pabellon_una/planos_2024/rectificadas/mapaCuartoNivel_digital.png (control visual)

Entrada:
  - marco.json: homografía píxel rectificado -> metros del marco común planos_2024 (nivel N4)
  - imagen rectificada mapaCuartoNivel_rect.png
  - recintos definidos abajo como rectángulos (x0, x1, y0, y1) en píxeles de la imagen rectificada
    (origen arriba-izquierda, x1/y1 exclusivos). Cada recinto es la unión de uno o más rectángulos y
    representa la CARA INTERIOR de sus muros. Lectura visual: ±8 px en muros (≈0.10 m) y ±12 px en
    contornos. Escala N4 = 0.01189 m/px (marco.json).

Convenciones: metros, +x Este, +y Norte, redondeo 0.01 m, polígonos antihorarios sin repetir el primer
vértice. Contorno = cara exterior de los muros perimetrales, derivado como dilatación de recintos y
ductos con el espesor de muro exterior. Las zonas exteriores (balcón norte y terraza sur) no entran en
el contorno.

Uso:  python3 docs/edificio/datos/planos_2024/digitalizar_n4.py
"""
import json
import math
import pathlib

import cv2
import numpy as np

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[3]
RECT = ROOT / "referencias_pabellon_una" / "planos_2024" / "rectificadas"
MARCO = json.loads((HERE / "marco.json").read_text(encoding="utf-8"))

ROUND = 2
TOL_M2 = 0.05
MURO_EXT_M = 0.24   # medido en zoom: muros de bloque (stipple) 18-24 px ≈ 0.21-0.29 m
MURO_INT_M = 0.14   # medido: muros de tabique doble 10-14 px ≈ 0.12-0.17 m; tabiques finos 6-8 px ≈ 0.08 m
NIVEL = "N4"

# Núcleo de referencia (marco.json, N4): centro del ascensor y polígono de escalera
ASC_REF_M = (14.432, 15.845)

# ---------------------------------------------------------------- transformaciones


def apply_h(H, pts):
    out = []
    for u, v in pts:
        x = H[0][0] * u + H[0][1] * v + H[0][2]
        y = H[1][0] * u + H[1][1] * v + H[1][2]
        out.append((x, y))
    return out


def scale_of(H):
    return math.hypot(H[0][0], H[1][0])


def shoelace(pts):
    a = 0.0
    for i in range(len(pts)):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % len(pts)]
        a += x1 * y2 - x2 * y1
    return a / 2.0


def ccw_marco(poly_m):
    pts = [(round(x, ROUND), round(y, ROUND)) for x, y in poly_m]
    if len(pts) > 1 and pts[0] == pts[-1]:
        pts = pts[:-1]
    if shoelace(pts) < 0:
        pts = list(reversed(pts))
    return [[p[0], p[1]] for p in pts]


def area_m2(vert):
    return round(abs(shoelace([tuple(p) for p in vert])), 2)


def centroid(vert):
    n = len(vert)
    xs = sum(p[0] for p in vert) / n
    ys = sum(p[1] for p in vert) / n
    return xs, ys


# ---------------------------------------------------------------- geometría en píxeles
# Rectángulos (x0, x1, y0, y1) en píxeles de la imagen rectificada.

N4_RECINTOS = [
    dict(codigo="N4-C01", nombre="C-01", tipo="oficina", conf="oficial",
         rects=[(816, 1070, 838, 1066)],
         notas="Rótulo 'C-01'. Muro S en y≈1075 (compartido con la franja de cubículos y C-11/C-10). Puerta en arco hacia el pasillo."),
    dict(codigo="N4-C02", nombre="C-02", tipo="oficina", conf="oficial",
         rects=[(556, 806, 838, 1046)],
         notas="Rótulo 'C-02'. Muro N en y≈835 con abertura de puerta (arco) hacia el pasillo."),
    dict(codigo="N4-C03", nombre="C-03", tipo="oficina", conf="oficial",
         rects=[(333, 543, 756, 1046)],
         notas="Rótulo 'C-03'. Muro O (cara interior x≈333) con retranqueo de fachada en y≈770-790. Muro S en y≈1050."),
    dict(codigo="N4-C04", nombre="C-04", tipo="oficina", conf="oficial",
         rects=[(320, 543, 458, 742)],
         notas="Rótulo 'C-04'. Fachada O (muro de bloque) y fachada N con ventanas (líneas finas) en y≈440-455. "
               "Muro S en y≈745-750. Lado E abierto al pasillo entre y≈670 y 742 (arco de puerta)."),
    dict(codigo="N4-C05", nombre="C-05", tipo="oficina", conf="oficial",
         rects=[(556, 800, 458, 668)],
         notas="Rótulo 'C-05'. Muro S en y≈670 con arco de puerta hacia el pasillo (x≈740-810)."),
    dict(codigo="N4-C06", nombre="C-06", tipo="oficina", conf="oficial",
         rects=[(814, 1068, 458, 668)],
         notas="Rótulo 'C-06'. Muro S en y≈670; arco de puerta en x≈1000-1073."),
    dict(codigo="N4-C07", nombre="C-07", tipo="oficina", conf="oficial",
         rects=[(1078, 1328, 458, 672)],
         notas="Rótulo 'C-07'. Arco de puerta sobre el muro S (x≈1078-1250)."),
    dict(codigo="N4-C08", nombre="C-08", tipo="oficina", conf="oficial",
         rects=[(1338, 1586, 458, 672)],
         notas="Rótulo 'C-08'. Muro N de bloque en y≈440-467 sólo entre x≈1387-1513; por encima está N4-R01 (sin rótulo)."),
    dict(codigo="N4-C09", nombre="C-09", tipo="oficina", conf="oficial",
         rects=[(1598, 1964, 316, 672)],
         notas="Rótulo 'C-09'. Incluye la franja norte del volumen saliente (y≈316-455, x≈1598-1900) sin muro "
               "intermedio dibujado; muro E doble en x≈1964-1983 (sólo en la parte norte, ver ductos). Muro S en y≈680."),
    dict(codigo="N4-C10", nombre="C-10", tipo="oficina", conf="oficial",
         rects=[(1676, 1949, 840, 1076)],
         notas="Rótulo 'C-10'. Muro N en y≈837 con arco de puerta hacia el pasillo (x≈1670-1745)."),
    dict(codigo="N4-C11", nombre="C-11", tipo="oficina", conf="oficial",
         rects=[(1378, 1662, 840, 1076)],
         notas="Rótulo 'C-11'. Muro N en y≈837 (x≈1378-1667). Muro E en x≈1662-1670."),
    dict(codigo="N4-CUBICULOS", nombre="CUBICULOS PARA DOCENTES", tipo="oficina", conf="oficial",
         rects=[(1124, 1328, 838, 1074)],
         notas="Rótulo 'CUBICULOS PARA DOCENTES' (dos líneas). Zona común entre dos muros/ductos con trama "
               "de relleno (x≈1073-1124 y x≈1328-1378). Abierta al pasillo por el N (y≈835)."),
    dict(codigo="N4-SALAREUNIONES", nombre="SALA DE REUNIONES - DOCENTES", tipo="sala", conf="oficial",
         rects=[(336, 934, 1064, 1636)], aforo=40,
         notas="Rótulo 'SALA DE REUNIONES - DOCENTES' y '(CAPACIDAD DE AFORO 40 PERS.)' (leído en zoom: 40 legible). "
               "Muros: O x≈320-335, E x≈940-948, N y≈1050-1060 (compartido con C-02/C-03), S y≈1640-1650."),
    dict(codigo="N4-DEPOSITO", nombre="DEPOSITO", tipo="deposito", conf="oficial",
         rects=[(336, 486, 1652, 1898)],
         notas="Rótulo 'DEPOSITO'. Muro E en x≈490-505 sólo desde y≈1720; el tramo y 1652-1720 no tiene muro E dibujado (se asume cerrado a H2)."),
    dict(codigo="N4-SECRETARIA", nombre="SECRETARIA", tipo="oficina", conf="oficial",
         rects=[(336, 930, 1934, 2176)],
         notas="Rótulo 'SECRETARIA'. Muro N (compartido con depósito y hall) en y≈1900-1935; muro S en y≈2176-2184 "
               "con arco de puerta en x≈550-715. Muro E x≈935-945 (fachada E del cuerpo)."),
    dict(codigo="N4-DIRESTUDIOS", nombre="DIRECCION DE ESTUDIOS", tipo="oficina", conf="oficial",
         rects=[(336, 622, 2184, 2606)],
         notas="Rótulo 'DIRECCION DE ESTUDIOS' (dos líneas). Muro E en x≈625-640 (doble, de tramo largo)."),
    dict(codigo="N4-DIRDEPARTAMENTO", nombre="DIRECCION DE DEPARTAMENTO", tipo="oficina", conf="oficial",
         rects=[(646, 930, 2184, 2606)],
         notas="Rótulo 'DIRECCION DE DEPARTAMENTO' (dos líneas). Muro E x≈935-945; ensanche de muro con 'S' en y≈2360-2400."),
    dict(codigo="N4-SSHH-VARONES", nombre="SS.HH. VARONES", tipo="sshh", conf="oficial",
         rects=[(1960, 2234, 1084, 1334)],
         notas="Rótulo 'SS.HH. VARONES'. Acceso desde el hall por el O (flechas de evacuación en y≈1200)."),
    dict(codigo="N4-SSHH-DAMAS", nombre="SS.HH. DAMAS", tipo="sshh", conf="oficial",
         rects=[(1884, 2234, 1350, 1514)],
         notas="Rótulo 'SS.HH. DAMAS'. Muro N en y≈1336-1345 (compartido con VARONES), muro S en y≈1516-1540."),
    dict(codigo="N4-SSHH-DOCENTES", nombre="SS.HH. DOCENTES", tipo="sshh", conf="oficial",
         rects=[(1653, 1878, 1350, 1514)],
         notas="Rótulo 'SS.HH. DOCENTES'. Muro O x≈1634-1650 (contra el ascensor), muro E x≈1878-1884."),
    dict(codigo="N4-ASCENSOR", nombre=None, tipo="nucleo", conf="inferido",
         rects=[(1457, 1634, 1357, 1515)],
         notas="Hueco con aspa (símbolo de ascensor). Aristas del polígono en el marco: 2.09 y 1.86 m (marco.json N4: 2.02 x 1.88 m)."),
    dict(codigo="N4-ESCALERA", nombre=None, tipo="nucleo", conf="inferido",
         rects=[(1462, 1733, 1540, 1898)],
         notas="Tramos con huellas (treads O-E) desde el hall (acceso por el O con flechas verdes) hasta el descanso (E). "
               "Ancho de tramo no acotado."),
    dict(codigo="N4-DESCANSO", nombre="DESCANSO", tipo="circulacion", conf="oficial",
         rects=[(1738, 1948, 1540, 1906)],
         notas="Rótulo 'DESCANSO' en el descanso de escalera (vuelta en U, flecha verde). Borde S en línea fina doble (y≈1908-1933)."),
    dict(codigo="N4-DUCTO", nombre="DUCTO", tipo="otro", conf="oficial",
         rects=[(1985, 2043, 320, 460)],
         notas="Rótulo tenue 'DUCTO' (legible sólo en zoom, texto pequeño). Recinto con trama de aspa, ≈0.7 x 1.7 m."),
    dict(codigo="N4-R01", nombre=None, tipo="otro", conf="inferido",
         rects=[(1460, 1586, 316, 440)],
         funcion="ambiente del volumen norte sin rótulo; uso no identificado",
         notas="Sin rótulo. Volumen saliente al N, al O de la franja de C-09. Muro O en x≈1437-1460; muro N en y≈290-312; "
               "muro S en y≈440-467 sólo entre x≈1387-1513; partición E x≈1592. Sin mobiliario ni puertas visibles."),
    dict(codigo="N4-R02", nombre=None, tipo="circulacion", conf="inferido",
         rects=[(546, 1949, 676, 834)],
         funcion="pasillo de circulación entre las aulas-cubículos del norte y los del sur (N4-C02 a N4-C11)",
         notas="Sin rótulo. Franja libre de ≈1.6-1.8 m entre los muros S de C-04..C-09 (y≈670-680) y los muros N de "
               "C-02, C-01, C-11 y C-10 (y≈835). Señales de salida ➔/← en el muro N y en el S."),
    dict(codigo="N4-HALL", nombre="HALL DE CIRCULACION", tipo="circulacion", conf="oficial",
         rects=[(945, 1949, 1084, 1340), (945, 1452, 1340, 1898), (500, 945, 1652, 1898)],
         notas="Rótulo 'HALL DE CIRCULACION' (dos líneas, junto al tramo de flechas). Espacio en L: franja N (y 1084-1340) "
               "entre SALA/CUBICULOS y núcleo, brazo S-O (x 500-1452, y 1652-1898) y brazo central (x 945-1452, y 1340-1898). "
               "Flechas verdes de evacuación. Borde S entre x 945 y 1437 sin muro dibujado (supuesto cerrado)."),
]

# Muros, ductos y columnas dibujados que no son recintos (incluidos en la huella del contorno).
N4_DUCTOS = [
    dict(nombre="trama de relleno O (muro/ducto ≈0.55 m)", rects=[(1073, 1124, 838, 1080)]),
    dict(nombre="trama de relleno E (muro/ducto ≈0.55 m)", rects=[(1328, 1378, 838, 1080)]),
    dict(nombre="muro E doble del volumen norte y C-09 (≈0.2 m)", rects=[(1964, 1983, 316, 672)]),
    dict(nombre="muro grueso de trama punteada entre hall/depósito y secretaría (≈0.36 m)", rects=[(327, 942, 1898, 1934)]),
]

# Zonas fuera del cuerpo principal (no entran en el contorno).
N4_EXTERIORES = [
    dict(codigo="N4-EXT01", nombre=None, tipo="exterior",
         rects=[(656, 1437, 352, 436)],
         notas="Franja al N del cuerpo, delante de C-05..C-08: limitada al N por línea fina doble (y≈345-352) y "
               "al O por línea doble (x≈645-652). Pegada al muro N de C-04..C-08 (ventanas en y≈440-455). Sin "
               "rótulo. Interpretada como balcón/terraza o voladizo exterior (no confirmado)."),
    dict(codigo="N4-EXT02", nombre=None, tipo="exterior",
         rects=[(954, 1690, 1932, 2442)],
         notas="Zona al S del hall (bajo el muro S del hall/descanso y al E de la secretaría y direcciones). Bordes "
               "en líneas finas dobles (y≈2380-2395 y 2440-2450; x≈1530 y 1690), sin muro grueso, sin mobiliario ni rótulo. "
               "Interpretada como terraza/espacio exterior cubierto o descubierto (no recinto). Confianza media."),
]

ROTULOS_LEIDOS = [
    "MAPA DE RIESGOS - ING. DE SISTEMAS",
    "C-04", "C-05", "C-06", "C-07", "C-08", "C-09",
    "C-03", "C-02", "C-01", "C-11", "C-10",
    "CUBICULOS PARA DOCENTES",
    "SALA DE REUNIONES - DOCENTES",
    "(CAPACIDAD DE AFORO 40 PERS.)",
    "DEPOSITO",
    "SECRETARIA",
    "DIRECCION DE ESTUDIOS",
    "DIRECCION DE DEPARTAMENTO",
    "SS.HH. VARONES", "SS.HH. DAMAS", "SS.HH. DOCENTES",
    "HALL DE CIRCULACION",
    "DESCANSO",
    "DUCTO",
    "PLANTA DE DISTRIBUCION - CUARTO NIVEL",
    "ESCALA 1/50",
    "04", "ARQUITECTURA", "INGENIERIA DE SISTEMAS", "JUNIO - 2024",
]

PENDIENTES = [
    "Puertas: segunda pasada (T3c) sobre la foto original, zoom ×2–×6. Arcos o vanos visibles: N4-P01..P22. Anchos aproximados (±0.1 m). Sin puerta visible: N4-R01 (ver abajo).",
    "Secretaría (N4-SECRETARIA): sin arco ni vano visible hacia el hall; el muro N (y≈1900–1934) se dibuja continuo. Sus dos puertas (N4-P18, N4-P19) dan a las direcciones. Sin camino visible desde la escalera hacia secretaría ni hacia las direcciones.",
    "Arco no asignado: muro E de secretaría (x≈945, y≈1932–2092), dos hojas en el pivote central. El otro lado cae en la zona N4-EXT02 (no es recinto y no está confirmada como espacio del hall). No se registra como puerta.",
    "N4-R01: sin arco visible. Posible vano sin muro entre R01 y N4-C08 (x≈1513–1586, y≈440–458); no confirmado como puerta, no se registra.",
    "Sin rótulo: N4-R01 (volumen norte O) y N4-R02 (pasillo) con nombre null y función inferida; uso de R01 no identificado.",
    "Oficina sin rótulo junto al depósito: no existe en esta lámina. El área entre depósito y dirección (N4-SECRETARIA) es un único recinto rotulado; no se inventa una oficina.",
    "Dirección de Estudios y Dirección de Departamento: sus rótulos están en dos líneas en la lámina; se transcriben como una sola cadena.",
    "N4-DUCTO: rótulo tenue 'DUCTO' legible sólo en zoom; confianza de nombre oficial con reserva.",
    "N4-HALL: el borde S entre x≈945 y 1437 (y≈1898-1930) no tiene muro dibujado; se asume cerrado y el contorno lo incluye.",
    "N4-EXT02 (terraza S) y N4-EXT01 (balcón N): clasificación como exterior no confirmada por la lámina; ver notas.",
    "N4-C09 incluye la franja norte del volumen saliente sin muro intermedio dibujado; si la lámina separa ambas zonas, dividir en dos recintos.",
    "Escalera: no se distingue el número de tramos ni el ancho; núcleo con medida sólo del hueco (píxeles).",
    "Lectura de textos ±1 línea en zoom; ningún rótulo ilegible salvo 'DUCTO' (tenue).",
]

# ---------------------------------------------------------------- construcción


# ---------------------------------------------------------------- puertas (T3b)
# seg = extremos del vano en píxeles rectificados (cara interior del muro).
# a: recinto interior; b: recinto de enfrente o "EXTERIOR" (sólo se registra en a).
# Cada puerta queda en ambos recintos con el mismo id (reciprocidad). hojas = 0: vano sin hoja.
EXCLUIDOS_PUERTA = ("DUCTO", "ASCENSOR")


def aplicar_puertas(H, puertas, recintos):
    por_codigo = {r["codigo"]: r for r in recintos}
    dibujo = []
    for p in puertas:
        (u1, v1), (u2, v2) = p["seg"]
        (x1, y1), (x2, y2) = apply_h(H, [(u1, v1), (u2, v2)])
        centro = [round((x1 + x2) / 2, ROUND), round((y1 + y2) / 2, ROUND)]
        luz = math.hypot(u2 - u1, v2 - v1) * scale_of(H)
        ancho = round(round(luz / 0.05) * 0.05, 2)
        muro = [[round(x1, ROUND), round(y1, ROUND)], [round(x2, ROUND), round(y2, ROUND)]]
        lados = [(p["a"], p["b"])]
        if p["b"] != "EXTERIOR":
            lados.append((p["b"], p["a"]))
        for lado, otro in lados:
            por_codigo[lado]["puertas"].append({
                "id": p["id"], "centro": centro, "ancho_m": ancho, "hojas": p["hojas"],
                "tipo": p["tipo"], "hacia": otro, "muro": muro,
            })
        dibujo.append((p["id"], p["tipo"], p["seg"]))
    return dibujo


def control_puertas(recintos, escalera):
    def excluido(r):
        return r["tipo"] == "exterior" or any(k in r["codigo"] for k in EXCLUIDOS_PUERTA)
    incluidos = [r for r in recintos if not excluido(r)]
    sin = [r["codigo"] for r in incluidos if not r["puertas"]]
    por_id = {}
    for r in recintos:
        for d in r["puertas"]:
            por_id.setdefault(d["id"], []).append((r["codigo"], d))
    reciprocidad = []
    grafo = {r["codigo"]: set() for r in recintos}
    for pid, lst in por_id.items():
        if len(lst) == 2:
            (c1, d1), (c2, d2) = lst
            if d1["hacia"] != c2 or d2["hacia"] != c1:
                reciprocidad.append(pid)
            grafo[c1].add(c2)
            grafo[c2].add(c1)
        elif not (len(lst) == 1 and lst[0][1]["hacia"] == "EXTERIOR"):
            reciprocidad.append(pid)
    anchos = [f"{pid}={lst[0][1]['ancho_m']}" for pid, lst in por_id.items()
              if not 0.70 <= lst[0][1]["ancho_m"] <= 3.00]
    alcanzables = {escalera}
    pila = [escalera]
    while pila:
        for v in grafo[pila.pop()]:
            if v not in alcanzables:
                alcanzables.add(v)
                pila.append(v)
    return {
        "n_puertas": len(por_id),
        "ids": sorted(por_id),
        "recintos_sin_puerta": sin,
        "reciprocidad_errores": reciprocidad,
        "anchos_fuera_0.70_3.00_m": anchos,
        "inalcanzables_desde_escalera": [r["codigo"] for r in incluidos if r["codigo"] not in alcanzables],
    }


# Puertas de N4. N4-P01..P10: primera pasada. N4-P11..P22: segunda pasada sobre la foto original (zoom ×2–×6),
# arcos o vanos visibles; medidas en píxeles rectificados (cara interior del muro del recinto 'a').
# Ver PENDIENTES para lo no asignado (secretaría sin acceso visible al hall, R01, arco E de secretaría).
PUERTAS_N4 = [
    dict(id="N4-P01", a="N4-C04", b="N4-R02", tipo="batiente", hojas=1, seg=[(543, 670), (543, 742)]),
    dict(id="N4-P02", a="N4-C05", b="N4-R02", tipo="batiente", hojas=1, seg=[(740, 670), (800, 670)]),
    dict(id="N4-P03", a="N4-C06", b="N4-R02", tipo="batiente", hojas=1, seg=[(1000, 670), (1068, 670)]),
    dict(id="N4-P04", a="N4-C07", b="N4-R02", tipo="batiente", hojas=1, seg=[(1262, 672), (1328, 672)]),
    dict(id="N4-P05", a="N4-C10", b="N4-R02", tipo="batiente", hojas=1, seg=[(1680, 837), (1745, 837)]),
    dict(id="N4-P06", a="N4-SALAREUNIONES", b="N4-HALL", tipo="batiente", hojas=1, seg=[(944, 1455), (944, 1530)]),
    dict(id="N4-P07", a="N4-HALL", b="N4-ESCALERA", tipo="vano", hojas=0, seg=[(1460, 1600), (1460, 1670)]),
    dict(id="N4-P08", a="N4-CUBICULOS", b="N4-R02", tipo="vano", hojas=0, seg=[(1124, 838), (1328, 838)]),
    dict(id="N4-P09", a="N4-CUBICULOS", b="N4-HALL", tipo="vano", hojas=0, seg=[(1124, 1076), (1328, 1076)]),
    dict(id="N4-P10", a="N4-ESCALERA", b="N4-DESCANSO", tipo="vano", hojas=0, seg=[(1735, 1600), (1735, 1700)]),
    # --- segunda pasada (T3c) ---
    dict(id="N4-P11", a="N4-C01", b="N4-R02", tipo="batiente", hojas=1, seg=[(1001, 838), (1070, 838)]),
    dict(id="N4-P12", a="N4-C02", b="N4-R02", tipo="batiente", hojas=1, seg=[(737, 838), (806, 838)]),
    dict(id="N4-P13", a="N4-C03", b="N4-R02", tipo="batiente", hojas=1, seg=[(543, 754), (543, 829)]),
    dict(id="N4-P14", a="N4-C11", b="N4-R02", tipo="batiente", hojas=1, seg=[(1380, 838), (1450, 838)]),
    dict(id="N4-P15", a="N4-C08", b="N4-R02", tipo="batiente", hojas=1, seg=[(1516, 672), (1590, 672)]),
    dict(id="N4-P16", a="N4-C09", b="N4-R02", tipo="batiente", hojas=1, seg=[(1594, 672), (1668, 672)]),
    dict(id="N4-P17", a="N4-DEPOSITO", b="N4-HALL", tipo="batiente", hojas=1, seg=[(486, 1654), (486, 1720)]),
    dict(id="N4-P18", a="N4-DIRESTUDIOS", b="N4-SECRETARIA", tipo="batiente", hojas=1, seg=[(551, 2184), (622, 2184)]),
    dict(id="N4-P19", a="N4-DIRDEPARTAMENTO", b="N4-SECRETARIA", tipo="batiente", hojas=1, seg=[(640, 2184), (713, 2184)]),
    dict(id="N4-P20", a="N4-SSHH-VARONES", b="N4-HALL", tipo="batiente", hojas=1, seg=[(1960, 1262), (1960, 1330)]),
    dict(id="N4-P21", a="N4-SSHH-DAMAS", b="N4-HALL", tipo="batiente", hojas=1, seg=[(1884, 1350), (1952, 1350)]),
    dict(id="N4-P22", a="N4-SSHH-DOCENTES", b="N4-HALL", tipo="batiente", hojas=1, seg=[(1655, 1350), (1723, 1350)]),
]


def rect_mask(shape, rects):
    m = np.zeros(shape, dtype=np.uint8)
    for x0, x1, y0, y1 in rects:
        m[y0:y1, x0:x1] = 1
    return m


def contour_px(mask):
    cnts, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    c = max(cnts, key=cv2.contourArea)
    c = cv2.approxPolyDP(c, 1.0, True)
    return [(float(p[0][0]), float(p[0][1])) for p in c]


def poly_metros(H, pts_px):
    return ccw_marco(apply_h(H, pts_px))


def build(cfg, H, shape):
    recs = []
    masks = {}
    for r in cfg["recintos"]:
        m = rect_mask(shape, r["rects"])
        masks[r["codigo"]] = m
        px = contour_px(m)
        vm = poly_metros(H, px)
        d = {
            "codigo": r["codigo"],
            "nombre_lamina": r["nombre"],
            "tipo": r["tipo"],
            "vertices": vm,
            "area_m2": area_m2(vm),
            "aforo_lamina": r.get("aforo"),
            "puertas": [],
            "confianza": {"nombre": r["conf"], "geometria": "medido_imagen"},
            "notas": r["notas"],
            "_px": px,
        }
        if r.get("funcion"):
            d["funcion_inferida"] = r["funcion"]
        recs.append(d)
    exts = []
    for e in cfg["exteriores"]:
        m = rect_mask(shape, e["rects"])
        px = contour_px(m)
        vm = poly_metros(H, px)
        exts.append({
            "codigo": e["codigo"], "nombre_lamina": e["nombre"], "tipo": e["tipo"],
            "vertices": vm, "area_m2": area_m2(vm), "notas": e["notas"], "_px": px,
        })
    return recs, exts, masks


def contorno_px(shape, masks, ductos_mask, scale):
    u = ductos_mask.copy()
    for m in masks.values():
        u |= m
    r = int(round(MURO_EXT_M / scale))
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
    dil = cv2.dilate(u, k)
    return contour_px(dil), u


def autocontrol(H, shape, recs, masks, ductos_mask, cont_px, exts):
    s2 = scale_of(H) ** 2
    m_cont = np.zeros(shape, dtype=np.uint8)
    cv2.fillPoly(m_cont, [np.round(np.array(cont_px)).astype(np.int32)], 1)
    cont_m2 = area_m2(poly_metros(H, cont_px))
    codes = [r["codigo"] for r in recs]
    solapes = []
    for i in range(len(codes)):
        for j in range(i + 1, len(codes)):
            inter = int((masks[codes[i]] & masks[codes[j]]).sum()) * s2
            if inter > TOL_M2:
                solapes.append((codes[i], codes[j], round(inter, 3)))
    fuera = {}
    for c in codes:
        f = int((masks[c] & (1 - m_cont)).sum()) * s2
        if f > TOL_M2:
            fuera[c] = round(f, 3)
    # exteriores no deben solapar el contorno ni los recintos
    ext_solape = {}
    for e in exts:
        ext_m = np.zeros(shape, dtype=np.uint8)
        cv2.fillPoly(ext_m, [np.round(np.array(e["_px"])).astype(np.int32)], 1)
        s_cont = int((ext_m & m_cont).sum()) * s2
        s_rec = sum(int((ext_m & masks[c]).sum()) for c in codes) * s2
        if s_cont > TOL_M2 or s_rec > TOL_M2:
            ext_solape[e["codigo"]] = {"con_contorno_m2": round(s_cont, 3), "con_recintos_m2": round(s_rec, 3)}
    suma = round(sum(r["area_m2"] for r in recs), 2)
    dif = round(cont_m2 - suma, 2)
    u_recintos = np.zeros(shape, dtype=np.uint8)
    for c in codes:
        u_recintos |= masks[c]
    perim = 0.0
    for i in range(len(cont_px)):
        (x1, y1), (x2, y2) = cont_px[i], cont_px[(i + 1) % len(cont_px)]
        perim += math.hypot(x2 - x1, y2 - y1) * scale_of(H)
    muro_ext_teorico = round(perim * MURO_EXT_M, 2)
    # resto = contorno - recintos - ductos: muros exteriores + interiores + huecos reales
    resto = (m_cont & (1 - u_recintos) & (1 - ductos_mask)).astype(np.uint8)
    op = cv2.morphologyEx(resto, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_RECT, (31, 31)))
    n, _, st, cen = cv2.connectedComponentsWithStats(op)
    huecos = []
    for i in range(1, n):
        a = st[i, cv2.CC_STAT_AREA] * s2
        if a >= 0.3:
            cx, cy = apply_h(H, [(cen[i][0], cen[i][1])])[0]
            huecos.append({"area_m2": round(a, 2), "centro_m": [round(cx, 2), round(cy, 2)],
                           "bbox_px": [int(st[i, 0]), int(st[i, 1]), int(st[i, 0] + st[i, 2]), int(st[i, 1] + st[i, 3])]})
    resto_m2 = round(float(resto.sum()) * s2, 2)
    huecos_m2 = round(sum(h["area_m2"] for h in huecos), 2)
    dpx = int((ductos_mask & (1 - u_recintos)).sum()) * s2
    return {
        "contorno_m2": cont_m2,
        "perimetro_contorno_m": round(perim, 2),
        "suma_recintos_m2": suma,
        "diferencia_contorno_menos_recintos_m2": dif,
        "ductos_muros_dibujados_m2": round(dpx, 2),
        "resto_sin_recinto_ni_ducto_m2": resto_m2,
        "muro_exterior_teorico_m2": muro_ext_teorico,
        "muros_interiores_y_relleno_m2": round(resto_m2 - muro_ext_teorico - huecos_m2, 2),
        "huecos_sin_recinto": huecos,
        "solapes_mayores_a_0.05_m2": solapes,
        "fuera_de_contorno_m2": fuera,
        "exteriores_que_solapan": ext_solape,
    }


def rotulos_check(rotulos, recs):
    """Un rótulo queda cubierto si coincide con nombre_lamina de un recinto. Los títulos, cajetín,
    escala y el aforo (que pertenece al recinto de la sala) no cuentan como ambiente."""
    no_recinto = {
        "MAPA DE RIESGOS - ING. DE SISTEMAS", "(CAPACIDAD DE AFORO 40 PERS.)",
        "PLANTA DE DISTRIBUCION - CUARTO NIVEL", "ESCALA 1/50", "04", "ARQUITECTURA",
        "INGENIERIA DE SISTEMAS", "JUNIO - 2024",
    }
    nombres = {r["nombre_lamina"] for r in recs if r["nombre_lamina"]}
    sin = [t for t in rotulos if t not in no_recinto and t not in nombres]
    return {"leidos": rotulos, "sin_recinto": sin}


def sanitize(items):
    return [{k: v for k, v in r.items() if not k.startswith("_")} for r in items]


def dibujar(img, recs, exts, cont_px, path, puertas_px=()):
    ov = img.copy()
    cv2.polylines(ov, [np.round(np.array(cont_px)).astype(np.int32)], True, (0, 0, 255), 6)
    for e in exts:
        cv2.polylines(ov, [np.round(np.array(e["_px"])).astype(np.int32)], True, (255, 160, 0), 4)
    for r in recs:
        pts = np.round(np.array(r["_px"])).astype(np.int32)
        col = (255, 0, 255)
        if r["tipo"] == "nucleo":
            col = (0, 200, 255)
        elif r["tipo"] == "circulacion":
            col = (0, 170, 0)
        cv2.polylines(ov, [pts], True, col, 4)
        cx, cy = pts.mean(axis=0).astype(int)
        cv2.putText(ov, r["codigo"], (cx - 150, cy), cv2.FONT_HERSHEY_SIMPLEX, 1.0, (0, 0, 0), 9)
        cv2.putText(ov, r["codigo"], (cx - 150, cy), cv2.FONT_HERSHEY_SIMPLEX, 1.0, (255, 255, 255), 3)
    for e in exts:
        pts = np.round(np.array(e["_px"])).astype(np.int32)
        cx, cy = pts.mean(axis=0).astype(int)
        cv2.putText(ov, e["codigo"], (cx - 150, cy), cv2.FONT_HERSHEY_SIMPLEX, 1.0, (0, 0, 0), 9)
        cv2.putText(ov, e["codigo"], (cx - 150, cy), cv2.FONT_HERSHEY_SIMPLEX, 1.0, (255, 220, 120), 3)
    for pid, tipo, seg in puertas_px:
        col = {"batiente": (255, 0, 255), "vano": (255, 255, 0), "porton": (0, 128, 255)}[tipo]
        (x1, y1), (x2, y2) = seg
        cv2.line(ov, (x1, y1), (x2, y2), col, 10)
        mx, my = (x1 + x2) // 2, (y1 + y2) // 2
        cv2.putText(ov, pid, (mx - 70, my - 25), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (0, 0, 0), 7)
        cv2.putText(ov, pid, (mx - 70, my - 25), cv2.FONT_HERSHEY_SIMPLEX, 0.9, col, 3)
    cv2.imwrite(str(path), ov)


def residuo_nucleo(H, recs):
    """Compara el centro del ascensor digitalizado con el de marco.json (N4)."""
    asc = next(r for r in recs if r["codigo"] == "N4-ASCENSOR")
    cx, cy = centroid(asc["vertices"])
    dx, dy = cx - ASC_REF_M[0], cy - ASC_REF_M[1]
    ref_esc = MARCO["niveles"]["N4"]["nucleo"]["escalera_m"]
    rx, ry = centroid(ref_esc)
    esc = next(r for r in recs if r["codigo"] == "N4-ESCALERA")
    ex, ey = centroid(esc["vertices"])
    return {
        "ascensor_centro_digital_m": [round(cx, 3), round(cy, 3)],
        "ascensor_centro_marco_m": list(ASC_REF_M),
        "ascensor_residuo_m": round(math.hypot(dx, dy), 3),
        "ascensor_residuo_xy_m": [round(dx, 3), round(dy, 3)],
        "escalera_centro_digital_m": [round(ex, 3), round(ey, 3)],
        "escalera_centro_marco_m": [round(rx, 3), round(ry, 3)],
        "escalera_residuo_m": round(math.hypot(ex - rx, ey - ry), 3),
        "ascensor_dim_digital_m": [
            round(math.dist(asc["vertices"][0], asc["vertices"][1]), 2),
            round(math.dist(asc["vertices"][1], asc["vertices"][2]), 2),
        ],
    }


def procesar():
    marco = MARCO["niveles"][NIVEL]
    H = marco["homografia_rect_px_a_marco_m"]
    scale = scale_of(H)
    imagen = "mapaCuartoNivel_rect.png"
    digital = "mapaCuartoNivel_digital.png"
    img = cv2.imread(str(RECT / imagen))
    shape = img.shape[:2]
    cfg = dict(recintos=N4_RECINTOS, exteriores=N4_EXTERIORES)
    recs, exts, masks = build(cfg, H, shape)
    pu_px = aplicar_puertas(H, PUERTAS_N4, recs)
    ductos_mask = np.zeros(shape, dtype=np.uint8)
    for d in N4_DUCTOS:
        ductos_mask |= rect_mask(shape, d["rects"])
    cont_px, _ = contorno_px(shape, masks, ductos_mask, scale)
    contorno = poly_metros(H, cont_px)
    rot = rotulos_check(ROTULOS_LEIDOS, recs)
    ac = autocontrol(H, shape, recs, masks, ductos_mask, cont_px, exts)
    ac["rotulos_sin_recinto"] = rot["sin_recinto"]
    ac["puertas"] = control_puertas(recs, "N4-ESCALERA")
    nuc = residuo_nucleo(H, recs)
    dibujar(img, recs, exts, cont_px, RECT / digital, pu_px)
    out = {
        "nivel": NIVEL,
        "npt": 14.00,
        "fuente": "mapaCuartoNivel_rect.png (lámina 04, OGIU jun. 2024, 'Planta de distribución cuarto nivel'; "
                  "fotografía original mapaCuartoNivel.jpg para textos)",
        "escala_m_px": round(scale, 6),
        "incertidumbre_pct": marco["incertidumbre_pct"],
        "transform": "homografia_rect_px_a_marco_m de marco.json (sin corrección adicional)",
        "notas_transform": "Sin corrección: se usa la similaridad de marco.json. Residuo del núcleo (ascensor y "
                           "escalera) en autocontrol.nucleo. Lecturas en píxeles ±8 px (≈0.10 m) en muros y ±12 px en contornos.",
        "contorno": contorno,
        "espesor_muro": {"exterior": MURO_EXT_M, "interior": MURO_INT_M},
        "recintos": sanitize(recs),
        "exteriores": sanitize(exts),
        "rotulos_leidos": ROTULOS_LEIDOS,
        "pendientes": PENDIENTES + [f"sin puerta visible tras segunda pasada: {c}" for c in ac["puertas"]["recintos_sin_puerta"]],
        "autocontrol": dict(ac, nucleo=nuc),
    }
    (HERE / "n4.json").write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return out


if __name__ == "__main__":
    out = procesar()
    ac = out["autocontrol"]
    print("contorno_m2", ac["contorno_m2"], "suma", ac["suma_recintos_m2"],
          "dif", ac["diferencia_contorno_menos_recintos_m2"],
          "resto", ac["resto_sin_recinto_ni_ducto_m2"], "huecos", [h["area_m2"] for h in ac["huecos_sin_recinto"]])
    print("solapes", ac["solapes_mayores_a_0.05_m2"], "fuera", ac["fuera_de_contorno_m2"],
          "ext_solape", ac["exteriores_que_solapan"], "rot_sin", ac["rotulos_sin_recinto"])
    print("nucleo", ac["nucleo"])
