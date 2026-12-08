#!/usr/bin/env python3
"""Digitalización de Segundo nivel (N2) y Tercer nivel (N3) de las láminas OGIU 2024.

Regenera:
  - n2.json, n3.json (esta carpeta)
  - referencias_pabellon_una/planos_2024/rectificadas/mapaSegundoNivel_digital.png
  - referencias_pabellon_una/planos_2024/rectificadas/mapaTercerNivel_digital.png

Entrada:
  - marco.json: homografía píxel rectificado -> metros del marco común planos_2024
  - imágenes rectificadas <foto>_rect.png
  - recintos definidos abajo como rectángulos en píxeles de la imagen rectificada
    (coordenadas absolutas, origen arriba-izquierda). Cada recinto es la unión de
    uno o más rectángulos y representa la CARA INTERIOR de sus muros.
    Precisión de lectura visual: ±8 px en muros (≈0.10 m); ±12 px en contornos.

Convenciones: metros, +x Este, +y Norte, redondeo 0.01 m, polígonos antihorarios
sin repetir el primer vértice. Contorno = cara exterior de los muros perimetrales,
derivado como dilatación de recintos y ductos con el espesor de muro exterior.

Uso:  python3 docs/edificio/datos/planos_2024/digitalizar_n2_n3.py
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
MURO_EXT_M = 0.28   # medido: 24-25 px (N2) y 22-24 px (N3) cara a cara ≈ 0.28-0.30 m
MURO_INT_M = 0.16   # medido: 12 px (N2) y 14 px (N3) cara a cara ≈ 0.15-0.17 m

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


# ---------------------------------------------------------------- geometría en píxeles
# Rectángulos (x0, x1, y0, y1) en píxeles de la imagen rectificada.

N2_RECINTOS = [
    dict(codigo="N2-R01", nombre=None, tipo="laboratorio", conf="inferido",
         rects=[(443, 1028, 420, 1462)],
         funcion="laboratorio probable: puestos de cómputo en filas (sin rótulo en la lámina)",
         notas="Ambiente grande izquierdo: sin rótulo ni capacidad legible. Inferido por la trama de "
               "puestos en filas, igual que N2-R02. No contiene el rótulo de aforo (ese está en N2-R02)."),
    dict(codigo="N2-GABINETE", nombre="GABINETE", tipo="otro", conf="oficial",
         rects=[(762, 1525, 340, 408)],
         notas="Rótulo 'GABINETE'. Cara interior del muro superior (y≈335 px) y del muro sur (y≈410 px)."),
    dict(codigo="N2-DATACENTER", nombre="DATA CENTER", tipo="data_center", conf="oficial",
         rects=[(1545, 2054, 282, 500)],
         notas="Rótulo 'DATA CENTER' y 4 racks rotulados 'RACK'. Contiene el sector de racks (y≈290-370 px)."),
    dict(codigo="N2-DUCTOPARAINSTALACIONES", nombre="DUCTO PARA INSTALACIONES", tipo="otro", conf="oficial",
         rects=[(2075, 2126, 284, 408)],
         notas="Rótulo 'DUCTO PARA INSTALACIONES' (texto fino, baja legibilidad). Recinto cerrado de ≈1.2 x 3.0 m."),
    dict(codigo="N2-R02", nombre=None, tipo="laboratorio", conf="inferido",
         rects=[(1045, 2054, 512, 1010), (1045, 1530, 420, 512)],
         aforo=None,
         funcion="laboratorio probable: puestos de cómputo en filas (sin rótulo en la lámina)",
         notas="Ambiente grande central-superior con el rótulo '(CAPACIDAD DE AFORO ... PERS.)' en "
               "x≈1150-1340, y≈520 px. La cifra está tapada por un reflejo: no legible, aforo_lamina null. "
               "Este ambiente NO es el 'izquierdo' mencionado en la tarea (ver pendientes)."),
    dict(codigo="N2-HALL", nombre="HALL DE CIRCULACION", tipo="circulacion", conf="oficial",
         rects=[(1050, 1990, 1020, 1290), (1050, 1552, 1290, 1862), (1050, 1420, 1862, 1975)],
         notas="Rótulo 'HALL DE CIRCULACION' (sin tilde visible). Contorno cóncavo alrededor del núcleo, "
               "SS.HH. y descanso. Flechas verdes de evacuación en la lámina (no son muros)."),
    dict(codigo="N2-SSHH-VARONES", nombre="SS.HH. VARONES", tipo="sshh", conf="oficial",
         rects=[(1995, 2330, 1040, 1290)], notas="Rótulo 'SS.HH. VARONES'."),
    dict(codigo="N2-SSHH-DAMAS", nombre="SS.HH. DAMAS", tipo="sshh", conf="oficial",
         rects=[(1900, 2280, 1300, 1470)],
         notas="Rótulo 'SS.HH. DAMAS'. Franja x≈2280-2330 px junto al muro E: no asignada (ver autocontrol)."),
    dict(codigo="N2-SSHH-DOCENTES", nombre="SS.HH. DOCENTES", tipo="sshh", conf="oficial",
         rects=[(1750, 1893, 1300, 1468)], notas="Rótulo 'SS.HH. DOCENTES'."),
    dict(codigo="N2-ASCENSOR", nombre=None, tipo="nucleo", conf="inferido",
         rects=[(1562, 1728, 1308, 1462)],
         notas="Hueco con aspa (símbolo de ascensor). Medido 2.02 x 1.88 m, igual que marco.json (N2)."),
    dict(codigo="N2-ESCALERA", nombre=None, tipo="nucleo", conf="inferido",
         rects=[(1555, 1775, 1497, 1855)],
         notas="Dos tramos paralelos con huellas (treads E-O) y descanso al E (N2-DESCANSO). "
               "Acceso desde el hall por el O (flechas verdes). Ancho de tramo no acotado."),
    dict(codigo="N2-DESCANSO", nombre="DESCANSO", tipo="circulacion", conf="oficial",
         rects=[(1785, 2050, 1497, 1862)],
         notas="Rótulo 'DESCANSO' en el descanso de escalera (vuelta en U, flecha verde)."),
    dict(codigo="N2-S03", nombre="S-03", tipo="sala", conf="oficial",
         rects=[(443, 738, 1490, 1797)],
         notas="Rótulo 'S-03'. Separado de S-04 por tabique ligero (≈0.15 m) en x≈740 px."),
    dict(codigo="N2-S04", nombre="S-04", tipo="sala", conf="oficial",
         rects=[(742, 1036, 1490, 1797)],
         notas="Rótulo 'S-04'. Muro E en x≈1037 px (cara interior ≈1036 px)."),
    dict(codigo="N2-S02", nombre="S-02", tipo="sala", conf="oficial",
         rects=[(443, 738, 1805, 2198)], notas="Rótulo 'S-02'."),
    dict(codigo="N2-S01", nombre="S-01", tipo="sala", conf="oficial",
         rects=[(443, 738, 2202, 2330)], notas="Rótulo 'S-01'."),
    dict(codigo="N2-SALATRABAJO", nombre="SALA DE TRABAJO PARA ESTUDIANTES", tipo="sala", conf="oficial",
         rects=[(745, 990, 1800, 2295)], aforo=24,
         notas="Rótulo 'SALA DE TRABAJO PARA ESTUDIANTES' y '(CAPACIDAD DE AFORO 24 PERS.)'. Sub-zona S-01..S-04 "
               "fuera de este recinto (ver notas de N2-S0x)."),
    dict(codigo="N2-SECRETARIADECANO", nombre="SECRETARIA DECANO", tipo="oficina", conf="oficial",
         rects=[(1040, 1420, 1975, 2300)],
         notas="Rótulo 'SECRETARIA DECANO'. Muros de estantes/bancos (barras hatched) en y≈2255-2300 px, no separados."),
    dict(codigo="N2-OFDECANO", nombre="OFICINA DE DECANO", tipo="oficina", conf="oficial",
         rects=[(1440, 1735, 1870, 2360)],
         notas="Rótulo 'OFICINA DE DECANO' con mobiliario. Límite SO parcial (bloque 1395-1640 x 2295-2440 no asignado)."),
    dict(codigo="N2-R04", nombre=None, tipo="otro", conf="inferido",
         rects=[(443, 1035, 2335, 2440)],
         notas="Sin rótulo. Bordes parciales (muro O y lado S incompletos). Posible patio o área de servicio; "
               "no confirmado."),
]

N2_MUROS_DUCTOS = [
    dict(nombre="franja E: muros/ducto estrecho (≈0.4 m), sin recinto", rects=[(2058, 2146, 662, 1012)]),
]

N2_EXTERIORES = [
    dict(codigo="N2-EXT01", nombre=None, tipo="exterior",
         rects=[(530, 945, 2462, 2538)],
         notas="Trazo en U de líneas finas al S del edificio, abierto hacia N2-R04. Sin rótulo; "
               "¿rampa o pasillo exterior? no confirmado."),
]

N3_RECINTOS = [
    dict(codigo="N3-R01", nombre=None, tipo="laboratorio", conf="inferido",
         rects=[(430, 1004, 458, 1478)],
         funcion="laboratorio probable: puestos/mesas en filas (sin rótulo en la lámina)",
         notas="Ambiente grande izquierdo: sin rótulo. Trama de mesas y puestos en filas. Inferido."),
    dict(codigo="N3-GABINETE", nombre="GABINETE", tipo="otro", conf="oficial",
         rects=[(1010, 1490, 402, 470)], notas="Rótulo 'GABINETE' en verde."),
    dict(codigo="N3-R02", nombre=None, tipo="data_center", conf="inferido",
         rects=[(1500, 2050, 342, 452)],
         funcion="cuarto de racks (3 racks rotulados RACK)",
         notas="Sin rótulo de recinto. Los textos 'RACK' (x3) son de equipos, no del ambiente. Inferido como cuarto de racks."),
    dict(codigo="N3-R03", nombre=None, tipo="laboratorio", conf="inferido",
         rects=[(1025, 1985, 472, 1055)],
         funcion="laboratorio probable: puestos de cómputo en filas (sin rótulo en la lámina)",
         notas="Ambiente grande central-superior: sin rótulo ni aforo. Trama de puestos en filas. Inferido."),
    dict(codigo="N3-HALL", nombre="HALL DE CIRCULACION", tipo="circulacion", conf="oficial",
         rects=[(1020, 1985, 1060, 1295), (1020, 1508, 1295, 1870), (1508, 1995, 1856, 1870)],
         notas="Rótulo 'HALL DE CIRCULACION' (sin tilde visible). Flechas verdes de evacuación."),
    dict(codigo="N3-SSHH-VARONES", nombre="SS.HH. VARONES", tipo="sshh", conf="oficial",
         rects=[(1985, 2262, 1062, 1290)], notas="Rótulo 'SS.HH. VARONES'."),
    dict(codigo="N3-SSHH-DAMAS", nombre="SS.HH. DAMAS", tipo="sshh", conf="oficial",
         rects=[(1905, 2262, 1300, 1468)], notas="Rótulo 'SS.HH. DAMAS'."),
    dict(codigo="N3-SSHH-DOCENTES", nombre="SS.HH. DOCENTES", tipo="sshh", conf="oficial",
         rects=[(1700, 1900, 1300, 1470)], notas="Rótulo 'SS.HH. DOCENTES'."),
    dict(codigo="N3-ASCENSOR", nombre=None, tipo="nucleo", conf="inferido",
         rects=[(1508, 1670, 1316, 1466)],
         notas="Hueco con aspa. Medido 2.02 x 1.87 m (marco.json N3)."),
    dict(codigo="N3-ESCALERA", nombre=None, tipo="nucleo", conf="inferido",
         rects=[(1512, 1770, 1497, 1852)],
         notas="Dos tramos con huellas (treads E-O) y descanso al E (N3-DESCANSO). Acceso desde el hall por el O."),
    dict(codigo="N3-DESCANSO", nombre="DESCANSO", tipo="circulacion", conf="oficial",
         rects=[(1775, 1995, 1497, 1855)], notas="Rótulo 'DESCANSO' (vuelta en U)."),
    dict(codigo="N3-S03", nombre="S-03", tipo="sala", conf="oficial",
         rects=[(445, 722, 1490, 1800)], notas="Rótulo 'S-03'."),
    dict(codigo="N3-S04", nombre="S-04", tipo="sala", conf="oficial",
         rects=[(732, 1004, 1490, 1797)], notas="Rótulo 'S-04'. Separado de S-03 por tabique ligero en x≈727 px."),
    dict(codigo="N3-S02", nombre="S-02", tipo="sala", conf="oficial",
         rects=[(445, 722, 1805, 2198)], notas="Rótulo 'S-02'."),
    dict(codigo="N3-S01", nombre="S-01", tipo="sala", conf="oficial",
         rects=[(445, 722, 2202, 2312)], notas="Rótulo 'S-01'."),
    dict(codigo="N3-SALATRABAJO", nombre="SALA DE TRABAJO PARA ESTUDIANTES", tipo="sala", conf="oficial",
         rects=[(745, 965, 1802, 2295)], aforo=24,
         notas="Rótulo 'SALA DE TRABAJO PARA ESTUDIANTES' y '(CAPACIDAD DE AFORO 24 PERS.)'. Sub-zona S-01..S-04 "
               "fuera de este recinto (ver notas de N3-S0x)."),
    dict(codigo="N3-OFICINA", nombre=None, tipo="oficina", conf="inferido",
         rects=[(1500, 1690, 1870, 2318)],
         notas="Oficina sin rótulo al S del hall. Contiene subrectángulo de mobiliario (x 1570-1680, y 2060-2190 px). Inferido."),
    dict(codigo="N3-R05", nombre=None, tipo="otro", conf="inferido",
         rects=[(1010, 1490, 1870, 2330)],
         funcion="ámbito sin uso identificado (barras de mobiliario en y≈2265-2310 px)",
         notas="Sin rótulo. Límites parciales en el lado E; uso no identificado."),
    dict(codigo="N3-R06", nombre=None, tipo="otro", conf="inferido",
         rects=[(430, 1005, 2318, 2480)],
         notas="Sin rótulo. Trazos finos y bordes parciales al SO, equivalente a N2-R04. "
               "Uso no identificado; posible patio o área de servicio, no confirmado."),
]

N3_MUROS_DUCTOS = [
    dict(nombre="franja E: muros/ducto estrecho (≈0.3 m), sin recinto", rects=[(2052, 2076, 690, 1030)]),
]

N3_EXTERIORES = [
    dict(codigo="N3-EXT01", nombre=None, tipo="exterior",
         rects=[(500, 925, 2502, 2540)],
         notas="Trazo en U de líneas finas al S del edificio (equivalente a N2-EXT01). Sin rótulo; no confirmado."),
]

NIVELES = {
    "N2": dict(
        nivel="N2", npt=7.00, fuente="mapaSegundoNivel_rect.png (lámina 02, OGIU jun. 2024, 'Planta de distribución segundo nivel')",
        recintos=N2_RECINTOS, ductos=N2_MUROS_DUCTOS, exteriores=N2_EXTERIORES,
        imagen="mapaSegundoNivel_rect.png", digital="mapaSegundoNivel_digital.png",
        rotulos=[
            "MAPA DE RIESGOS - ING. DE SISTEMAS", "GABINETE", "DATA CENTER", "RACK", "RACK", "RACK", "RACK",
            "(CAPACIDAD DE AFORO ?? PERS.)", "DUCTO PARA INSTALACIONES", "SS.HH. VARONES", "SS.HH. DAMAS",
            "SS.HH. DOCENTES", "HALL DE CIRCULACION", "DESCANSO", "S-03", "S-04", "S-02", "S-01",
            "SALA DE TRABAJO PARA ESTUDIANTES", "(CAPACIDAD DE AFORO 24 PERS.)", "SECRETARIA DECANO",
            "OFICINA DE DECANO",
        ],
        pendientes=[
            "Aforo de N2-R02 ilegible: '(CAPACIDAD DE AFORO ?? PERS.)' tapado por reflejo. Requiere foto nueva o consulta a OGIU.",
            "El rótulo de aforo está en el ambiente central-superior (N2-R02), no en el 'ambiente grande izquierdo' (N2-R01, sin rótulo).",
            "N2-R01 y N2-R02: uso de laboratorio inferido (trama de puestos), no rotulado.",
            "Puertas: P01..P04 de la primera pasada; P05..P16 de la segunda pasada sobre fotos originales (arcos de giro y vanos). Anchos ±0.05 m por lectura de arco; ubicación ±8 px.",
            "N2-GABINETE: límite con R01 y con R02 sin muro dibujado ni arco visible; no se agrega puerta.",
            "N2-R04: límite sur y oeste abiertos o sin muro; sin arco ni vano visible; no se agrega puerta.",
            "Arco SO del hall (x≈1000–1095, y≈1876–2062) asignado a N2-P16 (SALATRABAJO-HALL): el tramo sur queda sobre el muro continuo; destino del tramo sur no confirmado.",
            "N2-P03 y N2-P07 se tocan en x≈1115–1125 (muro norte de R02): dos vanos contiguos, no fusionados.",
            "Franja E (x≈2058-2146, y≈662-1012 px, ≈0.4 m de ancho) tratada como muro/ducto, no como recinto. N2-R04 (área SO) con uso no determinado.",
            "Muros curvos: ninguno en el contorno; sólo arcos de giro de puerta (no se digitalizan).",
            "Bloque 1395-1640 x 2295-2440 px (SO de OFDECANO) sin asignar.",
            "Lectura de 'HALL DE CIRCULACION' sin tilde: confirmar en la foto original.",
        ],
    ),
    "N3": dict(
        nivel="N3", npt=10.50, fuente="mapaTercerNivel_rect.png (lámina 03, OGIU jun. 2024, 'Planta de distribución tercer nivel')",
        recintos=N3_RECINTOS, ductos=N3_MUROS_DUCTOS, exteriores=N3_EXTERIORES,
        imagen="mapaTercerNivel_rect.png", digital="mapaTercerNivel_digital.png",
        rotulos=[
            "MAPA DE RIESGOS - ING. DE SISTEMAS", "GABINETE", "RACK", "RACK", "RACK", "SS.HH. VARONES",
            "SS.HH. DAMAS", "SS.HH. DOCENTES", "HALL DE CIRCULACION", "DESCANSO", "S-03", "S-04", "S-02", "S-01",
            "SALA DE TRABAJO PARA ESTUDIANTES", "(CAPACIDAD DE AFORO 24 PERS.)",
        ],
        pendientes=[
            "Oficina sin rótulo (N3-OFICINA) y N3-R05: nombre no leído; no se inventa.",
            "N3-R02 (cuarto de racks) sin rótulo de recinto; los textos RACK son de equipos.",
            "N3-R01 y N3-R03: uso de laboratorio inferido (trama de puestos), no rotulado.",
            "Puertas: P01..P03 de la primera pasada; P04..P14 de la segunda pasada sobre fotos originales. P12 y P13 son vanos sin hoja visible (ancho ±0.05 m).",
            "N3-GABINETE: límite con R03 sin muro dibujado ni arco visible; no se agrega puerta.",
            "N3-R02: arco de hoja en el ángulo NE (x≈1922–1984, y≈336) sin recinto de destino inequívoco (muro norte macizo, cuarto DUCTO al E); no agregado.",
            "N3-R06: bordes finos sin muro ni arco visible; no se agrega puerta.",
            "N3-P14 (R05 a EXTERIOR): destino supuesto como exterior por el patio del sur; no confirmado.",
            "N3-R05: barras de mobiliario sin uso identificado.",
            "Franja de muros/ducto E (x≈2052-2076 px) tratada como muro/ducto, no como recinto.",
            "N3-R06 (área SO, bordes finos) con uso no determinado, igual que N2-R04.",
        ],
    ),
}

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


# Puertas por nivel (lectura parcial; ver pendientes de cada nivel).
PUERTAS = {
    "N2": [
        dict(id="N2-P01", a="N2-HALL", b="N2-ESCALERA", tipo="vano", hojas=0, seg=[(1556, 1555), (1556, 1615)]),
        dict(id="N2-P02", a="N2-HALL", b="N2-SSHH-VARONES", tipo="batiente", hojas=1, seg=[(1995, 1230), (1995, 1290)]),
        dict(id="N2-P03", a="N2-HALL", b="N2-R02", tipo="batiente", hojas=2, seg=[(1062, 1015), (1125, 1015)]),
        dict(id="N2-P04", a="N2-ESCALERA", b="N2-DESCANSO", tipo="vano", hojas=0, seg=[(1780, 1540), (1780, 1640)]),
        dict(id="N2-P05", a="N2-SECRETARIADECANO", b="N2-HALL", tipo="batiente", hojas=1, seg=[(1203, 1975), (1277, 1975)]),
        dict(id="N2-P06", a="N2-OFDECANO", b="N2-HALL", tipo="batiente", hojas=2, seg=[(1430, 1871), (1430, 1975)]),
        dict(id="N2-P07", a="N2-R02", b="N2-HALL", tipo="batiente", hojas=2, seg=[(1115, 1015), (1236, 1015)]),
        dict(id="N2-P08", a="N2-R01", b="N2-HALL", tipo="batiente", hojas=1, seg=[(1043, 1363), (1043, 1458)]),
        dict(id="N2-P09", a="N2-DATACENTER", b="N2-R02", tipo="batiente", hojas=1, seg=[(1600, 503), (1674, 503)]),
        dict(id="N2-P10", a="N2-S04", b="N2-SALATRABAJO", tipo="batiente", hojas=1, seg=[(752, 1793), (824, 1793)]),
        dict(id="N2-P11", a="N2-S03", b="N2-SALATRABAJO", tipo="batiente", hojas=1, seg=[(750, 1797), (750, 1865)]),
        dict(id="N2-P12", a="N2-S02", b="N2-SALATRABAJO", tipo="batiente", hojas=1, seg=[(747, 2125), (747, 2197)]),
        dict(id="N2-P13", a="N2-S01", b="N2-SALATRABAJO", tipo="batiente", hojas=1, seg=[(747, 2207), (747, 2280)]),
        dict(id="N2-P14", a="N2-SSHH-DAMAS", b="N2-HALL", tipo="batiente", hojas=1, seg=[(1972, 1296), (2040, 1296)]),
        dict(id="N2-P15", a="N2-SSHH-DOCENTES", b="N2-HALL", tipo="batiente", hojas=1, seg=[(1748, 1298), (1815, 1298)]),
        dict(id="N2-P16", a="N2-SALATRABAJO", b="N2-HALL", tipo="batiente", hojas=1, seg=[(999, 1879), (999, 1971)]),
    ],
    "N3": [
        dict(id="N3-P01", a="N3-HALL", b="N3-ESCALERA", tipo="vano", hojas=0, seg=[(1510, 1555), (1510, 1615)]),
        dict(id="N3-P02", a="N3-HALL", b="N3-SSHH-VARONES", tipo="batiente", hojas=1, seg=[(1985, 1230), (1985, 1290)]),
        dict(id="N3-P03", a="N3-ESCALERA", b="N3-DESCANSO", tipo="vano", hojas=0, seg=[(1772, 1540), (1772, 1640)]),
        dict(id="N3-P04", a="N3-R03", b="N3-HALL", tipo="batiente", hojas=2, seg=[(1020, 1056), (1141, 1056)]),
        dict(id="N3-P05", a="N3-R01", b="N3-HALL", tipo="batiente", hojas=1, seg=[(1012, 1376), (1012, 1468)]),
        dict(id="N3-P06", a="N3-SALATRABAJO", b="N3-R05", tipo="batiente", hojas=1, seg=[(972, 1872), (972, 1965)]),
        dict(id="N3-P07", a="N3-R05", b="N3-OFICINA", tipo="batiente", hojas=1, seg=[(1493, 1864), (1493, 1938)]),
        dict(id="N3-P08", a="N3-S04", b="N3-SALATRABAJO", tipo="batiente", hojas=1, seg=[(730, 1795), (800, 1795)]),
        dict(id="N3-P09", a="N3-S03", b="N3-SALATRABAJO", tipo="batiente", hojas=1, seg=[(730, 1797), (730, 1865)]),
        dict(id="N3-P10", a="N3-S02", b="N3-SALATRABAJO", tipo="batiente", hojas=1, seg=[(727, 2117), (727, 2195)]),
        dict(id="N3-P11", a="N3-S01", b="N3-SALATRABAJO", tipo="batiente", hojas=1, seg=[(727, 2200), (727, 2267)]),
        dict(id="N3-P12", a="N3-SSHH-DAMAS", b="N3-HALL", tipo="vano", hojas=0, seg=[(1901, 1301), (1972, 1301)]),
        dict(id="N3-P13", a="N3-SSHH-DOCENTES", b="N3-HALL", tipo="vano", hojas=0, seg=[(1700, 1301), (1755, 1301)]),
        dict(id="N3-P14", a="N3-R05", b="EXTERIOR", tipo="batiente", hojas=1, seg=[(1020, 2345), (1080, 2345)]),
    ],
}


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


def build(nivel_cfg, H, shape):
    recs = []
    masks = {}
    for r in nivel_cfg["recintos"]:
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
    for e in nivel_cfg["exteriores"]:
        m = rect_mask(shape, e["rects"])
        px = contour_px(m)
        vm = poly_metros(H, px)
        exts.append({
            "codigo": e["codigo"], "nombre_lamina": e["nombre"], "tipo": e["tipo"],
            "vertices": vm, "area_m2": area_m2(vm), "notas": e["notas"], "_px": px,
        })
    return recs, exts, masks


def contorno_px(nivel_cfg, shape, masks, scale):
    u = np.zeros(shape, dtype=np.uint8)
    for m in masks.values():
        u |= m
    for d in nivel_cfg["ductos"]:
        u |= rect_mask(shape, d["rects"])
    r = int(round(MURO_EXT_M / scale))
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
    dil = cv2.dilate(u, k)
    return contour_px(dil), u


def autocontrol(nivel, H, shape, recs, masks, ductos_mask, cont_px, exts, rotulos_map):
    s2 = scale_of(H) ** 2
    m_cont = np.zeros(shape, dtype=np.uint8)  # contorno rasterizado
    cv2.fillPoly(m_cont, [np.round(np.array(cont_px)).astype(np.int32)], 1)
    cont_m2 = area_m2(poly_metros(H, cont_px))
    # solapes entre recintos (rasters completos, sin erosión)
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
    suma = round(sum(r["area_m2"] for r in recs), 2)
    dif = round(cont_m2 - suma, 2)
    # área sin asignar dentro del contorno: muros interiores, ductos y residuo sin recinto
    u_recintos = np.zeros(shape, dtype=np.uint8)
    for c in codes:
        u_recintos |= masks[c]
    sin_asignar_px = int((m_cont & (1 - u_recintos)).sum())
    sin_asignar_m2 = round(sin_asignar_px * s2, 2)  # incluye ductos, muros y huecos
    # perímetro del contorno en metros → muro exterior teórico
    perim = 0.0
    for i in range(len(cont_px)):
        (x1, y1), (x2, y2) = cont_px[i], cont_px[(i + 1) % len(cont_px)]
        perim += math.hypot(x2 - x1, y2 - y1) * scale_of(H)
    muro_ext_teorico = round(perim * MURO_EXT_M, 2)
    rot_sin = [t for t in rotulos_map["leidos"] if t in rotulos_map["sin_recinto"]]
    # resto = contorno - recintos - ductos: muros exteriores + muros interiores (rellenados por la
    # dilatación) + huecos reales. Los huecos son componentes que sobreviven a una apertura de 31 px.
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
    return {
        "contorno_m2": cont_m2,
        "perimetro_contorno_m": round(perim, 2),
        "suma_recintos_m2": suma,
        "diferencia_contorno_menos_recintos_m2": dif,
        "resto_sin_recinto_ni_ducto_m2": resto_m2,
        "muro_exterior_teorico_m2": muro_ext_teorico,
        "muros_interiores_y_relleno_m2": round(resto_m2 - muro_ext_teorico - huecos_m2, 2),
        "huecos_sin_recinto": huecos,
        "solapes_mayores_a_0.05_m2": solapes,
        "fuera_de_contorno_m2": fuera,
        "rotulos_sin_recinto": rot_sin,
    }


def rotulos_check(rotulos, recs, exts):
    """Mapa rótulo -> recinto. Un rótulo queda cubierto si su texto está en nombre_lamina de un recinto
    o en una nota de recinto. Los textos de equipos ('RACK'), aforos y títulos se marcan como no-recinto."""
    no_recinto = {"MAPA DE RIESGOS - ING. DE SISTEMAS", "RACK", "(CAPACIDAD DE AFORO ?? PERS.)",
                  "(CAPACIDAD DE AFORO 24 PERS.)"}
    nombres = {r["nombre_lamina"] for r in recs if r["nombre_lamina"]}
    nombres |= {e["nombre_lamina"] for e in exts if e["nombre_lamina"]}
    sin = []
    for t in rotulos:
        if t in no_recinto:
            continue
        if t not in nombres:
            sin.append(t)
    return {"leidos": rotulos, "sin_recinto": sin}


def sanitize(recs):
    out = []
    for r in recs:
        d = {k: v for k, v in r.items() if not k.startswith("_")}
        out.append(d)
    return out


def dibujar(img, recs, exts, cont_px, path, puertas_px=()):
    ov = img.copy()
    cv2.polylines(ov, [np.round(np.array(cont_px)).astype(np.int32)], True, (0, 0, 255), 6)
    for e in exts:
        cv2.polylines(ov, [np.round(np.array(e["_px"])).astype(np.int32)], True, (255, 160, 0), 4)
    for r in recs:
        pts = np.round(np.array(r["_px"])).astype(np.int32)
        col = (0, 170, 0) if r["codigo"].split("-")[1].startswith("S0") else (255, 0, 255)
        if r["tipo"] == "nucleo":
            col = (0, 200, 255)
        cv2.polylines(ov, [pts], True, col, 4)
        cx, cy = pts.mean(axis=0).astype(int)
        cv2.putText(ov, r["codigo"], (cx - 180, cy), cv2.FONT_HERSHEY_SIMPLEX, 1.1, (0, 0, 0), 10)
        cv2.putText(ov, r["codigo"], (cx - 180, cy), cv2.FONT_HERSHEY_SIMPLEX, 1.1, (255, 255, 255), 3)
    for pid, tipo, seg in puertas_px:
        col = {"batiente": (255, 0, 255), "vano": (255, 255, 0), "porton": (0, 128, 255)}[tipo]
        (x1, y1), (x2, y2) = seg
        cv2.line(ov, (x1, y1), (x2, y2), col, 10)
        mx, my = (x1 + x2) // 2, (y1 + y2) // 2
        cv2.putText(ov, pid, (mx - 70, my - 25), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (0, 0, 0), 7)
        cv2.putText(ov, pid, (mx - 70, my - 25), cv2.FONT_HERSHEY_SIMPLEX, 0.9, col, 3)
    cv2.imwrite(str(path), ov)


def procesar(clave):
    cfg = NIVELES[clave]
    marco = MARCO["niveles"][cfg["nivel"]]
    H = marco["homografia_rect_px_a_marco_m"]
    scale = scale_of(H)
    img = cv2.imread(str(RECT / cfg["imagen"]))
    shape = img.shape[:2]
    recs, exts, masks = build(cfg, H, shape)
    pu_px = aplicar_puertas(H, PUERTAS[clave], recs)
    cont_px, u = contorno_px(cfg, shape, masks, scale)
    contorno = poly_metros(H, cont_px)
    rot = rotulos_check(cfg["rotulos"], recs, exts)
    ductos_mask = np.zeros(shape, dtype=np.uint8)
    for d in cfg["ductos"]:
        ductos_mask |= rect_mask(shape, d["rects"])
    ac = autocontrol(cfg["nivel"], H, shape, recs, masks, ductos_mask, cont_px, exts, rot)
    ac["puertas"] = control_puertas(recs, f"{cfg['nivel']}-ESCALERA")
    dibujar(img, recs, exts, cont_px, RECT / cfg["digital"], pu_px)
    out = {
        "nivel": cfg["nivel"],
        "npt": cfg["npt"],
        "fuente": cfg["fuente"],
        "escala_m_px": round(scale, 6),
        "incertidumbre_pct": marco["incertidumbre_pct"],
        "transform": "homografia_rect_px_a_marco_m de marco.json (sin corrección adicional)",
        "notas_transform": "Sin corrección: se usa la similaridad de marco.json. Las lecturas en píxeles "
                           "tienen ±8 px (≈0.10 m) en muros y ±12 px en contornos.",
        "contorno": contorno,
        "espesor_muro": {"exterior": MURO_EXT_M, "interior": MURO_INT_M},
        "recintos": sanitize(recs),
        "exteriores": [{k: v for k, v in e.items() if not k.startswith("_")} for e in exts],
        "rotulos_leidos": cfg["rotulos"],
        "pendientes": cfg["pendientes"] + [f"sin puerta visible tras segunda pasada: {c}" for c in ac["puertas"]["recintos_sin_puerta"]],
        "autocontrol": ac,
    }
    (HERE / f"{cfg['nivel'].lower()}.json").write_text(
        json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return out, recs


if __name__ == "__main__":
    for clave in ("N2", "N3"):
        out, recs = procesar(clave)
        ac = out["autocontrol"]
        print(clave, "contorno_m2", ac["contorno_m2"], "suma", ac["suma_recintos_m2"],
              "dif", ac["diferencia_contorno_menos_recintos_m2"],
              "resto", ac["resto_sin_recinto_ni_ducto_m2"], "huecos", [h["area_m2"] for h in ac["huecos_sin_recinto"]],
              "solapes", ac["solapes_mayores_a_0.05_m2"], "fuera", ac["fuera_de_contorno_m2"],
              "rot_sin", ac["rotulos_sin_recinto"])
