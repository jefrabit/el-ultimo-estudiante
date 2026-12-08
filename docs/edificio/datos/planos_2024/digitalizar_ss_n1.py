#!/usr/bin/env python3
"""Digitalización de Semisótano (SS) y Primer nivel (N1) de las láminas OGIU 2024.

Regenera:
  - ss.json, n1.json (esta carpeta)
  - referencias_pabellon_una/planos_2024/rectificadas/mapaSotano_digital.png
  - referencias_pabellon_una/planos_2024/rectificadas/mapaPrimerNivel_digital.png

Entrada:
  - marco.json (transformación SS y ascensores N2-N4 como referencia)
  - imágenes rectificadas <foto>_rect.png
  - vértices en píxeles de la imagen rectificada, definidos abajo (lecturas visuales,
    precisión ±3 px en muros; ±5 px en curvas aproximadas).

Uso:  python3 docs/edificio/datos/planos_2024/digitalizar_ss_n1.py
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

ROUND = 2  # redondeo 0.01 m
TOL_M2 = 0.05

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


def ss_matrix():
    return MARCO["niveles"]["SS"]["homografia_rect_px_a_marco_m"]


def n2_ascensor_center_m():
    """Centro del ascensor en N2-N4 (referencia común del núcleo)."""
    pts = []
    for nivel in ("N2", "N3", "N4"):
        pts.append(np.mean(np.array(MARCO["niveles"][nivel]["nucleo"]["ascensor_m"]), axis=0))
    return tuple(np.mean(np.array(pts), axis=0))


N1_SCALE = 0.01415        # m/px: ancho total de N1 ≈ 23 m (ver notas_transform)


def n1_matrix(anchor_px, anchor_m, scale=N1_SCALE):
    """Similaridad con la misma rotación de marco que N2 (θ = atan2(b, a) de N2),
    escala N1_SCALE y traslación que lleva el centro del ascensor de N1 al centro
    común de N2-N4."""
    h2 = MARCO["niveles"]["N2"]["homografia_rect_px_a_marco_m"]
    theta = math.atan2(h2[1][0], h2[0][0])
    A = scale * math.cos(theta)
    B = scale * math.sin(theta)
    u, v = anchor_px
    X, Y = anchor_m
    tx = X - (A * u + B * v)
    ty = Y - (B * u - A * v)
    return [[A, B, tx], [B, -A, ty], [0.0, 0.0, 1.0]], math.degrees(theta)


# ---------------------------------------------------------------- geometría de cada nivel

def arc(cx, cy, a, b, t0, t1, n):
    """Puntos de elipse desde ángulo t0 a t1 (grados, y hacia abajo en imagen)."""
    pts = []
    for i in range(n + 1):
        t = math.radians(t0 + (t1 - t0) * i / n)
        pts.append((cx + a * math.cos(t), cy + b * math.sin(t)))
    return pts


# Semisótano (píxeles de mapaSotano_rect.png)
SS_CONTORNO = [(393, 373), (2135, 373), (2135, 1930), (1680, 1930), (1680, 2400), (393, 2400)]
SS_PLAYA = [(418, 397), (2110, 397), (2110, 690), (1565, 690), (1565, 1027), (1572, 1027),
            (1572, 1900), (1548, 1900), (1548, 2380), (418, 2380)]
# Depósito de limpieza: cara interior, muro curvo (cuarto de elipse) en NE
SS_DEP = [(1585, 1055), (1630, 1045)] + arc(1630, 1215, 147, 170, -90, 0, 8)[1:] + \
         [(1777, 1312), (1585, 1312)]
SS_ASCENSOR = [(1600, 1333), (1772, 1333), (1772, 1497), (1600, 1497)]
SS_ESCALERA = [(1600, 1520), (1800, 1520), (1800, 1900), (1600, 1900)]
# Rampa vehicular curva 21 %: anillo entre el muro curvo exterior del depósito y la pared E
SS_RAMPA21 = [(1565, 690), (2110, 690), (2110, 1930), (1810, 1930), (1810, 1520), (1795, 1520),
              (1795, 1215)] + list(reversed(arc(1630, 1215, 165, 188, -90, 0, 8)))[1:] + [(1565, 1027)]
SS_RAMPABAJA = [(1548, 1930), (1665, 1930), (1665, 2380), (1548, 2380)]
SS_ACCESOVEH = [(1905, 1935), (1955, 1935), (1955, 2110), (1905, 2110)]

# Primer nivel (píxeles de mapaPrimerNivel_rect.png)
N1_CONTORNO = [(690, 302), (1565, 302), (1565, 195), (2315, 195), (2315, 1050), (1985, 1050),
               (1985, 1315), (1645, 1315), (1645, 1605), (690, 1605)]
N1_AULA01 = [(702, 320), (1338, 320), (1338, 725), (702, 725)]
N1_AULA02 = [(1348, 320), (1958, 320), (1958, 738), (1348, 738)]
N1_CONTROL = [(702, 738), (935, 738), (930, 780), (900, 808), (850, 838), (800, 866),
              (750, 893), (702, 912)]
N1_AULAMAGNA = [(935, 738), (1185, 738), (1185, 1460), (702, 1460), (702, 912), (750, 893),
                (800, 866), (850, 838), (900, 808), (930, 780)]
N1_DEPOSITO = [(702, 1460), (1185, 1460), (1185, 1605), (702, 1605)]
N1_HALL = [(1185, 738), (1967, 738), (1967, 912), (1564, 912), (1564, 1310), (1645, 1310),
           (1645, 1605), (1185, 1605)]
N1_ESCALERA = [(1570, 1051), (1794, 1051), (1794, 1296), (1570, 1296)]
N1_ASCENSOR = [(1578, 926), (1714, 926), (1714, 1032), (1578, 1032)]
N1_DISCAP = [(1730, 912), (1965, 912), (1965, 1035), (1730, 1035)]
N1_VARONES = [(1979, 738), (2208, 738), (2208, 907), (1979, 907)]
N1_DAMAS = [(1979, 912), (2208, 912), (2208, 1035), (1979, 1035)]
N1_R03 = [(1794, 1051), (1965, 1051), (1965, 1296), (1794, 1296)]
N1_R01 = [(2040, 195), (2309, 195), (2309, 1040), (2216, 1040), (2216, 728), (1990, 728),
          (1990, 320), (2040, 320)]
N1_R02 = [(1580, 195), (2040, 195), (2040, 302), (1580, 302)]
# Exteriores (fuera del contorno)
N1_RAMPA_A = [(774, 1625), (1100, 1625), (1100, 1828), (774, 1828)]
N1_RAMPA_B = [(730, 1900), (776, 1851), (1031, 1999), (1035, 2016), (1002, 2072)]
N1_PLATAFORMA = [(776, 1833), (1164, 1828), (1148, 1847), (1031, 1999), (922, 1907), (802, 1847)]
N1_ESCEXT = [(1163, 1866), (1379, 2009), (1251, 2159), (1035, 2016)]
N1_ACCPRINCIPAL = [(1290, 1600), (1370, 1600), (1370, 1640), (1290, 1640)]
N1_ACCVEH = [(1740, 1420), (1810, 1420), (1810, 1460), (1740, 1460)]

# Puertas de SS (ver aplicar_puertas): vanos a la playa, depósito, exteriores y portón.
PUERTAS_SS = [
    dict(id="SS-P01", a="SS-ESCALERA", b="SS-PLAYA", tipo="vano", hojas=0, seg=[(1600, 1640), (1600, 1700)]),
    dict(id="SS-P02", a="SS-DEPLIMPIEZA", b="SS-PLAYA", tipo="batiente", hojas=1, seg=[(1578, 1062), (1578, 1140)]),
    dict(id="SS-P03", a="SS-PLAYA", b="EXTERIOR", tipo="vano", hojas=0, seg=[(965, 386), (1085, 386)]),
    dict(id="SS-P04", a="SS-PLAYA", b="EXTERIOR", tipo="vano", hojas=0, seg=[(1000, 2378), (1060, 2378)]),
    dict(id="SS-P05", a="SS-R01", b="EXTERIOR", tipo="vano", hojas=0, seg=[(1548, 2378), (1612, 2378)]),
    dict(id="SS-P06", a="SS-RAMPA21", b="EXTERIOR", tipo="porton", hojas=2, seg=[(1905, 1932), (1990, 1932)]),
    dict(id="SS-P07", a="SS-PLAYA", b="SS-RAMPA21", tipo="vano", hojas=0, seg=[(1566, 1018), (1566, 1062)]),
]

# Puertas de N1 (ver aplicar_puertas).
PUERTAS_N1 = [
    dict(id="N1-P01", a="N1-AULA01", b="N1-HALL", tipo="batiente", hojas=2, seg=[(1262, 742), (1338, 742)]),
    dict(id="N1-P02", a="N1-AULA02", b="N1-HALL", tipo="batiente", hojas=2, seg=[(1348, 742), (1424, 742)]),
    dict(id="N1-P03", a="N1-AULA01", b="EXTERIOR", tipo="batiente", hojas=2, seg=[(1122, 312), (1214, 312)]),
    dict(id="N1-P04", a="N1-AULA02", b="EXTERIOR", tipo="batiente", hojas=1, seg=[(1534, 312), (1583, 312)]),
    dict(id="N1-P05", a="N1-AULAMAGNA", b="N1-HALL", tipo="batiente", hojas=1, seg=[(1182, 1355), (1182, 1425)]),
    dict(id="N1-P06", a="N1-HALL", b="N1-ESCALERA", tipo="vano", hojas=0, seg=[(1566, 1202), (1566, 1272)]),
    dict(id="N1-P07", a="N1-HALL", b="EXTERIOR", tipo="batiente", hojas=2, seg=[(1260, 1610), (1345, 1610)]),
    dict(id="N1-P08", a="N1-HALL", b="N1-SSHH-VARONES", tipo="vano", hojas=0, seg=[(1973, 866), (1973, 905)]),
    # Segunda pasada (T3c): puertas visibles en la foto original que faltaban. Ids nuevos.
    dict(id="N1-P09", a="N1-CONTROLSONIDO", b="N1-AULAMAGNA", tipo="batiente", hojas=1, seg=[(935, 738), (930, 780)]),
    dict(id="N1-P10", a="N1-DEPOSITO", b="N1-AULAMAGNA", tipo="batiente", hojas=1, seg=[(881, 1570), (935, 1570)]),
    dict(id="N1-P11", a="N1-SSHH-DISCAP", b="N1-HALL", tipo="batiente", hojas=1, seg=[(1730, 912), (1784, 912)]),
    dict(id="N1-P12", a="N1-SSHH-DISCAP", b="N1-HALL", tipo="batiente", hojas=1, seg=[(1908, 912), (1964, 912)]),
    dict(id="N1-P13", a="N1-AULAMAGNA", b="N1-HALL", tipo="batiente", hojas=2, seg=[(1185, 899), (1185, 987)]),
    dict(id="N1-P14", a="N1-AULAMAGNA", b="N1-HALL", tipo="batiente", hojas=2, seg=[(1185, 987), (1185, 1077)]),
    dict(id="N1-P15", a="N1-AULAMAGNA", b="N1-HALL", tipo="batiente", hojas=2, seg=[(1185, 1270), (1185, 1357)]),
]

# ---------------------------------------------------------------- construcción

def ccw_marco(poly):
    """Vértices en metros, redondeo 0.01, antihorario, sin repetir el primero."""
    pts = [(round(x, ROUND), round(y, ROUND)) for x, y in poly]
    if len(pts) > 1 and pts[0] == pts[-1]:
        pts = pts[:-1]
    if shoelace(pts) < 0:
        pts = list(reversed(pts))
    return [[p[0], p[1]] for p in pts]


def shoelace(pts):
    a = 0.0
    for i in range(len(pts)):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % len(pts)]
        a += x1 * y2 - x2 * y1
    return a / 2.0


def area_m2(vert):
    return round(abs(shoelace([tuple(p) for p in vert])), 2)


def rec(codigo, nombre, tipo, px, H, aforo=None, puertas=None, conf_nombre="oficial",
        notas="", funcion=None):
    vm = ccw_marco(apply_h(H, px))
    d = {
        "codigo": codigo,
        "nombre_lamina": nombre,
        "tipo": tipo,
        "vertices": vm,
        "area_m2": area_m2(vm),
        "aforo_lamina": aforo,
        "puertas": puertas or [],
        "confianza": {"nombre": conf_nombre, "geometria": "medido_imagen"},
        "notas": notas,
        "_px": px,
    }
    if funcion:
        d["funcion_inferida"] = funcion
    return d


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


def build_ss():
    H = ss_matrix()
    s = scale_of(H)
    recintos = [
        rec("SS-PLAYA", None, "estacionamiento", SS_PLAYA, H, conf_nombre="inferido",
            notas="Sin rótulo de texto en la lámina; nombre inferido de la playa de "
                  "estacionamiento (libre, sin tabiques). Incluye la franja de circulación "
                  "entre el núcleo y el muro O del sótano. Límite E del tramo S con el "
                  "vacío de la rampa 2 (sin muro)."),
        rec("SS-DEPLIMPIEZA", "DEP. DE LIMPIEZA", "deposito", SS_DEP, H,
            notas="Muro curvo NE (cuarto de elipse, 1.6 m de radio aprox.). Rótulo 'DEP. DE LIMPIEZA'."),
        rec("SS-ESCALERA", None, "nucleo", SS_ESCALERA, H, conf_nombre="inferido",
            notas="Tramos de huellas verticales (lecturas de 5 huellas a 21.8 px). Vano a la playa en muro O "
                  "(SS-P01)."),
        rec("SS-ASCENSOR", None, "nucleo", SS_ASCENSOR, H, conf_nombre="inferido",
            notas="Hueco con aspa (símbolo ascensor). Medido 2.30 x 2.16 m (frente a 2.02 x 1.88 m en N2-N4): ver escala."),
        rec("SS-RAMPA21", "RAMPA 21 %", "circulacion", SS_RAMPA21, H,
            notas="Rampa vehicular curva con pendiente rotulada 21 %; trama radial. Límite N abierto "
                  "con la playa (sin muro)."),
        rec("SS-R01", None, "circulacion", SS_RAMPABAJA, H, conf_nombre="inferido",
            funcion="rampa vehicular de bajada / acceso a playa (trama diagonal)",
            notas="Lectura parcial de un rótulo girado 'RAMPA' junto a la trama; no se confirma. Sin pendiente rotulada."),
    ]
    exteriores = [
        {"codigo": "SS-ACCESOVEH", "nombre_lamina": "ACCESO VEHICULAR", "tipo": "exterior",
         "vertices": ccw_marco(apply_h(H, SS_ACCESOVEH)), "pendiente_rotulada_pct": None,
         "notas": "Flecha de salida hacia el acceso vehicular. Rótulo 'ACCESO VEHICULAR'.", "_px": SS_ACCESOVEH},
    ]
    return H, recintos, exteriores


def build_n1():
    # ancla: centro del hueco del ascensor de N1 (interior) -> centro común de N2-N4
    asc_px = (sum(p[0] for p in N1_ASCENSOR) / 4.0, sum(p[1] for p in N1_ASCENSOR) / 4.0)
    H, theta = n1_matrix(asc_px, n2_ascensor_center_m())
    H_ss = ss_matrix()
    recintos = [
        rec("N1-AULA01", "AULA 01", "aula", N1_AULA01, H, aforo=40,
            notas="Rótulo 'AULA 01' y 'CAPACIDAD DE AFORO 40 PERS.'."),
        rec("N1-AULA02", "AULA 02", "aula", N1_AULA02, H, aforo=40,
            notas="Rótulo 'AULA 02' y 'CAPACIDAD DE AFORO 40 PERS.'."),
        rec("N1-CONTROLSONIDO", "CONTROL DE SONIDO", "sala", N1_CONTROL, H,
            notas="Límite SE curvo (muro de la platea del auditorio). Área aprox."),
        rec("N1-AULAMAGNA", "AULA MAGNA", "auditorio", N1_AULAMAGNA, H, aforo=72,
            notas="Platea en semicírculo con filas concéntricas (trama de butacas); límite NO curvo "
                  "(muro de control de sonido). Tarima rectangular al E (x 1140-1185 px) incluida."),
        rec("N1-DEPOSITO", "DEPOSITO", "deposito", N1_DEPOSITO, H,
            notas="Rótulo 'DEPOSITO'. Sin puerta visible: la curva del muro N no se toma como hoja (ver pendientes)."),
        rec("N1-HALL", "HALL DE CIRCULACIÓN", "circulacion", N1_HALL, H,
            notas="Rótulo 'HALL DE CIRCULACIÓN'. Contorno cóncavo que rodea el ascensor y los SS.HH. PERS. DISCAP. y la escalera."),
        rec("N1-ESCALERA", None, "nucleo", N1_ESCALERA, H, conf_nombre="inferido",
            notas="Escalera de dos tramos con descanso intermedio (y ≈1162-1178 px); huellas verticales (19.1 px/10 huellas). "
                  "Vano al hall por el muro O (N1-P06)."),
        rec("N1-ASCENSOR", None, "nucleo", N1_ASCENSOR, H, conf_nombre="inferido",
            notas="Rectángulo vacío (sin aspa) a la izquierda de SS.HH. PERS. DISCAP., encima de la escalera. "
                  "Interior medido; el muro exterior tiene 0.25 m más de cada lado."),
        rec("N1-SSHH-DISCAP", "SS.HH. PERS. DISCAP.", "sshh", N1_DISCAP, H,
            notas="Rótulo 'SS.HH. PERS. DISCAP.'."),
        rec("N1-SSHH-VARONES", "SS.HH. VARONES", "sshh", N1_VARONES, H,
            notas="Rótulo 'SS.HH. VARONES'."),
        rec("N1-SSHH-DAMAS", "SS.HH. DAMAS", "sshh", N1_DAMAS, H,
            notas="Rótulo 'SS.HH. DAMAS'."),
        rec("N1-R01", None, "exterior", N1_R01, H, conf_nombre="inferido",
            funcion="patio/terraza descubierta junto al SS.HH. (trama punteada)",
            notas="Sin rótulo. Área cubierta por el contorno pero sin muros interiores; no es aula ni SS.HH. "
                  "Sin rótulo: no se asigna recinto de uso."),
        rec("N1-R02", None, "exterior", N1_R02, H, conf_nombre="inferido",
            funcion="área con trama cruzada (cubierta o vacío) al N del muro superior",
            notas="Sin rótulo. Trama cruzada; no se interpreta el uso."),
        rec("N1-R03", None, "otro", N1_R03, H, conf_nombre="inferido",
            funcion="espacio residual junto a la escalera (sin acceso visible)",
            notas="Sin rótulo. Cerrado por muros en 4 lados según la lámina; no se identifica acceso."),
    ]
    exteriores = [
        {"codigo": "N1-RAMPA10-A", "nombre_lamina": "RAMPA 10%", "tipo": "exterior",
         "vertices": ccw_marco(apply_h(H, N1_RAMPA_A)), "pendiente_rotulada_pct": 10,
         "notas": "Trama de rampa con 3 rótulos 'RAMPA 10%' dentro (en y ≈1650, 1714, 1785 px). "
                  "No se separa en tres rampas por falta de líneas divisorias.", "_px": N1_RAMPA_A},
        {"codigo": "N1-RAMPA10-B", "nombre_lamina": "RAMPA 10%", "tipo": "exterior",
         "vertices": ccw_marco(apply_h(H, N1_RAMPA_B)), "pendiente_rotulada_pct": 10,
         "notas": "Rampa diagonal con rótulo 'RAMPA 10%' girado.", "_px": N1_RAMPA_B},
        {"codigo": "N1-R04", "nombre_lamina": None, "tipo": "exterior",
         "vertices": ccw_marco(apply_h(H, N1_PLATAFORMA)), "pendiente_rotulada_pct": None,
         "notas": "Plataforma con trama punteada entre rampas; sin rótulo. Funcion inferida: descanso de rampas.",
         "_px": N1_PLATAFORMA},
        {"codigo": "N1-ESCEXT", "nombre_lamina": None, "tipo": "exterior",
         "vertices": ccw_marco(apply_h(H, N1_ESCEXT)), "pendiente_rotulada_pct": None,
         "notas": "Escalera exterior diagonal (huellas en trama) con flechas de descenso. Sin rótulo. "
                  "Número de tramos y huellas no contado.", "_px": N1_ESCEXT},
        {"codigo": "N1-ACCESOPRINCIPAL", "nombre_lamina": "ACCESO PRINCIPAL", "tipo": "exterior",
         "vertices": ccw_marco(apply_h(H, N1_ACCPRINCIPAL)), "pendiente_rotulada_pct": None,
         "notas": "Símbolo de acceso y flechas de evacuación. Ancho de vano no acotado.", "_px": N1_ACCPRINCIPAL},
        {"codigo": "N1-ACCESOVEHICULAR", "nombre_lamina": "ACCESO VEHICULAR", "tipo": "exterior",
         "vertices": ccw_marco(apply_h(H, N1_ACCVEH)), "pendiente_rotulada_pct": None,
         "notas": "Símbolo de acceso vehicular sobre el borde SE; el trazo diagonal no se interpreta como muro.",
         "_px": N1_ACCVEH},
    ]
    return H, theta, recintos, exteriores


# ---------------------------------------------------------------- autocontrol

def raster(shape_hw, polys):
    m = np.zeros(shape_hw, dtype=np.uint8)
    for p in polys:
        cv2.fillPoly(m, [np.round(np.array(p)).astype(np.int32)], 1)
    return m


def autocontrol(nivel, H, contorno_px, recs, exts, rotulos_map, shape_hw, rotulos_leidos):
    s2 = scale_of(H) ** 2
    m_cont = raster(shape_hw, [contorno_px])
    contorno_m2 = area_m2(ccw_marco(apply_h(H, contorno_px)))
    # máscaras sin borde (erosión 1 px) para que los lados compartidos no cuenten como solape
    kern = np.ones((3, 3), np.uint8)
    ms = {r["codigo"]: raster(shape_hw, [r["_px"]]) for r in recs}
    mse = {k: cv2.erode(v, kern) for k, v in ms.items()}
    fuera = {}
    for c, m in ms.items():
        px_fuera = int((m & (1 - m_cont)).sum())
        fuera[c] = round(px_fuera * s2, 3)
    solapes = []
    codes = list(ms)
    for i in range(len(codes)):
        for j in range(i + 1, len(codes)):
            inter = int((mse[codes[i]] & mse[codes[j]]).sum()) * s2
            if inter > TOL_M2:
                solapes.append((codes[i], codes[j], round(inter, 3)))
    suma = sum(r["area_m2"] for r in recs)
    dif = round(contorno_m2 - suma, 2)
    perim_m = 0.0
    for i in range(len(contorno_px)):
        (x1, y1), (x2, y2) = contorno_px[i], contorno_px[(i + 1) % len(contorno_px)]
        perim_m += math.hypot(x2 - x1, y2 - y1) * scale_of(H)
    e_ext = 0.25 if nivel == "N1" else 0.32
    muros_perim = round(perim_m * e_ext, 2)
    codigos = {r["codigo"] for r in recs} | {e["codigo"] for e in exts}
    sin_recinto = [t for t in rotulos_leidos if rotulos_map.get(t) not in codigos]
    return {
        "nivel": nivel,
        "contorno_m2": contorno_m2,
        "suma_recintos_m2": round(suma, 2),
        "diferencia_contorno_menos_recintos_m2": dif,
        "muros_perimetrales_estimados_m2": muros_perim,
        "resto_muros_interiores_y_sin_recinto_m2": round(dif - muros_perim, 2),
        "fuera_del_contorno_m2": {k: v for k, v in fuera.items() if v > TOL_M2},
        "solapes_m2": solapes,
        "rotulos_sin_recinto": sin_recinto,
    }


# ---------------------------------------------------------------- salida

ROTULOS_SS = {
    "DEP. DE LIMPIEZA": "SS-DEPLIMPIEZA",
    "RAMPA 21 %": "SS-RAMPA21",
    "ACCESO VEHICULAR": "SS-ACCESOVEH",
}
ROTULOS_N1 = {
    "AULA 01": "N1-AULA01",
    "AULA 02": "N1-AULA02",
    "AULA MAGNA": "N1-AULAMAGNA",
    "CONTROL DE SONIDO": "N1-CONTROLSONIDO",
    "DEPOSITO": "N1-DEPOSITO",
    "HALL DE CIRCULACIÓN": "N1-HALL",
    "SS.HH. VARONES": "N1-SSHH-VARONES",
    "SS.HH. DAMAS": "N1-SSHH-DAMAS",
    "SS.HH. PERS. DISCAP.": "N1-SSHH-DISCAP",
    "ACCESO PRINCIPAL": "N1-ACCESOPRINCIPAL",
    "ACCESO VEHICULAR": "N1-ACCESOVEHICULAR",
    "RAMPA 10%": "N1-RAMPA10-A",
}
ROTULOS_LEIDOS_SS = ["DEP. DE LIMPIEZA", "RAMPA 21 %", "ACCESO VEHICULAR"]
ROTULOS_LEIDOS_N1 = ["AULA 01", "AULA 02", "AULA MAGNA", "CONTROL DE SONIDO", "DEPOSITO",
                     "HALL DE CIRCULACIÓN", "SS.HH. VARONES", "SS.HH. DAMAS",
                     "SS.HH. PERS. DISCAP.", "ACCESO PRINCIPAL", "ACCESO VEHICULAR", "RAMPA 10%"]


def draw(img_path, out_path, contorno_px, recs, exts, puertas_px=()):
    im = cv2.imread(str(img_path))
    cv2.polylines(im, [np.array(contorno_px, np.int32)], True, (0, 0, 255), 6)
    for r in recs:
        p = np.array(r["_px"], np.int32)
        cv2.polylines(im, [p], True, (0, 200, 0), 4)
        cx, cy = p.mean(axis=0).astype(int)
        cv2.putText(im, r["codigo"], (cx - 60, cy + 40), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (0, 90, 0), 3)
    for e in exts:
        p = np.array(e["_px"], np.int32)
        cv2.polylines(im, [p], True, (255, 120, 0), 4)
        cx, cy = p.mean(axis=0).astype(int)
        cv2.putText(im, e["codigo"], (cx - 60, cy + 40), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (200, 70, 0), 3)
    for pid, tipo, seg in puertas_px:
        col = {"batiente": (255, 0, 255), "vano": (255, 255, 0), "porton": (0, 128, 255)}[tipo]
        (x1, y1), (x2, y2) = seg
        cv2.line(im, (x1, y1), (x2, y2), col, 10)
        mx, my = (x1 + x2) // 2, (y1 + y2) // 2
        cv2.putText(im, pid, (mx - 70, my - 25), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (0, 0, 0), 7)
        cv2.putText(im, pid, (mx - 70, my - 25), cv2.FONT_HERSHEY_SIMPLEX, 0.9, col, 3)
    cv2.imwrite(str(out_path), im)


def strip_px(lst):
    for d in lst:
        d.pop("_px", None)
    return lst


def main():
    # ---- SS
    H_ss, recs_ss, exts_ss = build_ss()
    img_ss = RECT / "mapaSotano_rect.png"
    shape_ss = cv2.imread(str(img_ss), cv2.IMREAD_GRAYSCALE).shape
    pu_ss = aplicar_puertas(H_ss, PUERTAS_SS, recs_ss)
    ac_ss = autocontrol("SS", H_ss, SS_CONTORNO, recs_ss, exts_ss, ROTULOS_SS, shape_ss, ROTULOS_LEIDOS_SS)
    ac_ss["puertas"] = control_puertas(recs_ss, "SS-ESCALERA")
    draw(img_ss, RECT / "mapaSotano_digital.png", SS_CONTORNO, recs_ss, exts_ss, pu_ss)

    ss = {
        "nivel": "SS",
        "npt": 0.00,
        "fuente": "mapaSotano.jpg (lámina 01, 'Planta de distribución – Semi-sótano'), "
                  "rectificada mapaSotano_rect.png",
        "escala_m_px": round(scale_of(H_ss), 6),
        "incertidumbre_pct": 3.9,
        "transform": H_ss,
        "notas_transform": "Matriz heredada de marco.json (escala validada por 5 huellas de escalera a 21.8 px = 0.29 m). "
                           "Ancho exterior 1742 px = 23.2 m (coherente con caja 22.9 m de marco.json). "
                           "No se recalibra: ver 'escala_dudosa' en pendientes.",
        "contorno": ccw_marco(apply_h(H_ss, SS_CONTORNO)),
        "espesor_muro": {"exterior": 0.32, "interior": 0.27},
        "recintos": strip_px(recs_ss),
        "exteriores": strip_px(exts_ss),
        "rotulos_leidos": ROTULOS_LEIDOS_SS,
        "autocontrol": ac_ss,
        "pendientes": [
            "Escala SS dudosa: el ascensor mide 2.30 x 2.16 m (173 x 164 px) frente a 2.02 x 1.88 m en N2-N4 (+14 %). "
            "Opción A (adoptada, 0.01330 m/px): huella 21.8 px = 0.29 m; contorno 23.2 x 27.0 m; ancho de escalera 2.7 m, "
            "coherente con N2 (2.6 m); ascensor 2.30 x 2.16 m. "
            "Opción B (0.01168 m/px, ajustada al ascensor): ascensor 2.02 x 1.92 m, huella 0.255 m (fuera de 0.28-0.30), "
            "contorno 20.3 x 23.7 m, escalera 2.3 m (frente a 2.6 m de N2). Se descarta B: las huellas y el ancho de escalera "
            "no lo sostienen; la diferencia del ascensor se registra como particularidad de SS.",
            "Lámina sin rótulo para la playa y el núcleo (nombres inferidos).",
            "Textos no ambientes: 'E-08' (cerca del muro N) y 'Granalla Blanca' (x2, acabado): no se asignan a recinto.",
            "Dobles líneas verticales en x≈500-520 px: no se interpretan como muro.",
            "Señales de piso y pilares de señalización en la playa: no modeladas.",
            "Puertas: lectura aproximada. SS-P07 (0.60 m) es un paso angosto entre playa y rampa (vano sin hoja): fuera de 0.70 m explicado.",
        ],
    }

    ss["pendientes"] += [f"sin puerta visible tras segunda pasada: {c}" for c in ac_ss["puertas"]["recintos_sin_puerta"]]
    ss["pendientes"] += [
        "sin puerta visible tras segunda pasada: SS-R01 (no hay muro ni arco entre SS-R01 y SS-PLAYA: "
        "la rampa continúa abierta hacia la playa, y el muro sur de la escalera no tiene vano). "
        "La ruta dibujada (flecha) baja por el borde O hacia SS-R01 desde la playa: camino a la escalera = "
        "SS-R01 -> SS-PLAYA -> SS-P01. Inalcanzable desde la escalera hasta que se confirme un vano.",
    ]

    # ---- N1
    H_n1, theta, recs_n1, exts_n1 = build_n1()
    img_n1 = RECT / "mapaPrimerNivel_rect.png"
    shape_n1 = cv2.imread(str(img_n1), cv2.IMREAD_GRAYSCALE).shape
    pu_n1 = aplicar_puertas(H_n1, PUERTAS_N1, recs_n1)
    ac_n1 = autocontrol("N1", H_n1, N1_CONTORNO, recs_n1, exts_n1, ROTULOS_N1, shape_n1, ROTULOS_LEIDOS_N1)
    ac_n1["puertas"] = control_puertas(recs_n1, "N1-ESCALERA")
    draw(img_n1, RECT / "mapaPrimerNivel_digital.png", N1_CONTORNO, recs_n1, exts_n1, pu_n1)

    n1 = {
        "nivel": "N1",
        "npt": 3.50,
        "fuente": "mapaPrimerNivel.jpg (lámina 01, 'Planta de distribución – Primer nivel'), "
                  "rectificada mapaPrimerNivel_rect.png",
        "escala_m_px": N1_SCALE,
        "incertidumbre_pct": 4.0,
        "transform": H_n1,
        "notas_transform": (
            "Corrección respecto de T2 (0.01518 m/px, anclaje por esquina SO). Similaridad con la rotación de N2 "
            f"(θ={theta:.2f}°) y escala {N1_SCALE} m/px. El centro del hueco del ascensor de N1 "
            f"({asc_center_text()}) se lleva a ({n2_ascensor_center_m()[0]:.2f}, {n2_ascensor_center_m()[1]:.2f}) m, "
            "centro común de N2-N4. Escala elegida por el ancho exterior: 1625 px = 23.0 m (N2 ≈1960 px por lectura visual = 23.9 m; caja de marco 23.5 m). "
            "Con 0.01518 m/px el ancho sería 24.7 m. La huella de 19.1 px da 0.270 m con 0.01415 m/px (0.290 m con 0.01518): "
            "conflicto registrado en pendientes."),
        "contorno": ccw_marco(apply_h(H_n1, N1_CONTORNO)),
        "espesor_muro": {"exterior": 0.25, "interior": 0.14},
        "recintos": strip_px(recs_n1),
        "exteriores": strip_px(exts_n1),
        "rotulos_leidos": ROTULOS_LEIDOS_N1,
        "autocontrol": ac_n1,
        "pendientes": [
            "Conflicto de escala N1: el ancho (23.0 m) pide 0.01415 m/px; la huella de la escalera (19.1 px) pide 0.01518 m/px "
            "(T2). Con 0.01518 el ancho sería 24.7 m, más que los 23.5 m de N2. "
            "Se adopta 0.01415 por el ancho y la longitud del tramo de escalera (3.17 m, similar a N2 3.22 m); "
            "la huella queda en 0.27 m (por debajo de 0.28-0.30).",
            "Rótulos 'RAMPA 10%': se leen 4 (3 dentro de la trama superior y 1 en la diagonal); L4 registraba 3.",
            "Trama cruzada (N1-R02) y trama punteada (N1-R01): áreas sin rótulo; uso no identificado.",
            "Espacio N1-R03 cerrado por muros: no se encuentra acceso.",
            "Auditorio: butacas y arcos aproximados por un semicírculo (±0.2 m).",
            "Ascensor N1 sin aspa: medido el hueco interior 136 x 106 px (1.92 x 1.50 m); no se alinea por núcleo "
            "con el ancho de N2-N4 (2.02 x 1.88 m).",
            "Residuo núcleo: distancia borde superior de escalera - centro de ascensor = 1.02 m en N1, 1.40 m en SS y 2.32 m en N2 "
            "(en N2 el ascensor queda 1.4 m por encima de la escalera; en N1 y SS, ~0.3 m). N1 se parece a SS, no a N2.",
            "Diagonal fina desde (1985,1315) hacia el SO: se interpreta como límite de terreno, no como muro.",
            "Puertas: lectura aproximada (anchos ±0.2 m; arcos a ojo sobre la lámina rectificada). N1-P08 (0.55 m) es un vano estrecho al SS.HH. varones: queda fuera de 0.70 m por lectura, no por hoja.",
        ],
    }

    n1["pendientes"] += [f"sin puerta visible tras segunda pasada: {c}" for c in ac_n1["puertas"]["recintos_sin_puerta"]]
    n1["pendientes"] += [
        "Segunda pasada de puertas (T3c): N1-P09 (control de sonido -> Aula Magna), N1-P10 (depósito -> Aula Magna), "
        "N1-P11 y N1-P12 (SS.HH. discapacitados -> hall), N1-P13 a N1-P15 (Aula Magna -> hall, muro E: tres arcos "
        "además de N1-P05). Anchos y hojas por lectura visual; N1-P13 a N1-P15 con hojas=2 por ancho (~1.25 m), "
        "no verificado. Ninguna puerta nueva entre Aula 01 y Aula 02 (muro continuo).",
        "Arco visible no agregado (fuera de la lista de T3c): muro O de la escalera, lado hall, tramo y=1052-1147 px "
        "(doble hoja, ~1.3 m). Pendiente de decisión.",
        "Lectura pendiente: N1-P08 (hall -> SS.HH. varones) se dibuja como vano de 0.55 m sin hoja; la lámina "
        "muestra un arco de hoja abriendo hacia varones. No se modifica (id existente).",
    ]
    (HERE / "ss.json").write_text(json.dumps(ss, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (HERE / "n1.json").write_text(json.dumps(n1, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print("SS contorno m2", ac_ss["contorno_m2"], "suma", ac_ss["suma_recintos_m2"],
          "dif", ac_ss["diferencia_contorno_menos_recintos_m2"], "solapes", ac_ss["solapes_m2"],
          "fuera", ac_ss["fuera_del_contorno_m2"], "sin rótulo", ac_ss["rotulos_sin_recinto"])
    print("N1 contorno m2", ac_n1["contorno_m2"], "suma", ac_n1["suma_recintos_m2"],
          "dif", ac_n1["diferencia_contorno_menos_recintos_m2"], "solapes", ac_n1["solapes_m2"],
          "fuera", ac_n1["fuera_del_contorno_m2"], "sin rótulo", ac_n1["rotulos_sin_recinto"])


def asc_center_text():
    cx = sum(p[0] for p in N1_ASCENSOR) / 4.0
    cy = sum(p[1] for p in N1_ASCENSOR) / 4.0
    return f"{cx:.0f}, {cy:.0f} px"


if __name__ == "__main__":
    main()
