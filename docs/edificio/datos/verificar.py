#!/usr/bin/env python3
"""Verificador de la distribución interior (láminas 2024). Solo biblioteca estándar; no escribe nada.

Lee recintos.json (schema 2, generado por extraer.py), huella_satelite.json y los JSON de nivel
planos_2024/{ss,n1,n2,n3,n4}.json (conteos, áreas declaradas y rótulos).

Obligatorios (fallan el código de salida):
  1. códigos únicos y válidos (SS|N1..N4, guion, alfanumérico con guiones internos; el prefijo es el nivel)
  2. polígonos válidos: ≥3 vértices, sin vértices repetidos seguidos, sin autointersección,
     en sentido antihorario (recintos y contornos)
  3. área calculada = área declarada en la lámina (±0.05 m², por factor²) y área guardada = calculada (±0.01)
  4. cada recinto dentro del contorno de su nivel (≤0.05 m² fuera)
  5. sin solapes entre recintos del mismo nivel (≤0.05 m²)
  6. núcleo: centro del ascensor de SS..N4 a ≤0.15 m entre niveles
  7. conteo de recintos por nivel = JSON de nivel (y total)
  8. todo rótulo ambiental de rotulos_leidos tiene recinto o exterior del mismo nivel; todo rótulo
     de aforo numérico tiene un recinto con ese aforo

Informativos (no fallan):
  a. reciprocidad de puertas (id, destino y ancho)
  b. recintos sin puerta de uso
  c. conectividad: recintos sin camino de puertas a la escalera del mismo nivel
  d. aforo de lámina frente al área (m²/persona)
  e. contorno frente a huella_satelite.json (área y caja; los marcos difieren: se comparan
     área y dimensiones en ejes del edificio, supuestos alineados con los del satélite)
  f. centro de la escalera por nivel (distancia a la de SS)
  g. rótulos no ambientales: cajetín, equipos (RACK) y leyendas de aforo; aforo ilegible

Uso (desde la raíz del proyecto):
    PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/verificar.py [--json]

Método de áreas (exacto para polígonos simples):
  - área: fórmula de Gauss (shoelace);
  - intersección de polígonos: franjas verticales entre abscisas críticas (vértices y cruces de
    aristas); en cada franja la longitud de intersección es lineal en x, y el punto medio la integra.

Código de salida: 0 si pasan 1–8; 1 si alguno falla; 2 si falta un archivo.
"""
import argparse
import json
import math
import re
import sys
import unicodedata
from collections import Counter, deque
from pathlib import Path

DATOS = Path(__file__).resolve().parent
PLANOS = DATOS / "planos_2024"
NIVELES = [("SS", "ss.json"), ("N1", "n1.json"), ("N2", "n2.json"), ("N3", "n3.json"), ("N4", "n4.json")]
CODIGO_RE = re.compile(r"^(SS|N[1-4])-[A-Z0-9]+(-[A-Z0-9]+)*$")
TOL_AREA = 0.05
TOL_AREA_GUARDADA = 0.01
TOL_NUCLEO = 0.15
CAJETIN_RE = [re.compile(p) for p in (
    r"^MAPA DE RIESGOS", r"^PLANTA DE DISTRIBUCION", r"^ESCALA\s", r"^\d{1,2}$",
    r"^ARQUITECTURA$", r"^INGENIERIA DE SISTEMAS$", r"^[A-Z]+ - \d{4}$")]
EQUIPO_RE = re.compile(r"^RACK$")
AFORO_RE = re.compile(r"^\(CAPACIDAD DE AFORO (\d+|\?\?) PERS\.\)$")


# ---------------------------------------------------------------- geometría

def area_firmada(p):
    n = len(p)
    return sum(p[i][0] * p[(i + 1) % n][1] - p[(i + 1) % n][0] * p[i][1] for i in range(n)) / 2.0


def centroide(p):
    n = len(p)
    a = area_firmada(p)
    cx = cy = 0.0
    for i in range(n):
        x0, y0 = p[i]
        x1, y1 = p[(i + 1) % n]
        cr = x0 * y1 - x1 * y0
        cx += (x0 + x1) * cr
        cy += (y0 + y1) * cr
    return (cx / (6 * a), cy / (6 * a))


def caja(p):
    xs = [v[0] for v in p]
    ys = [v[1] for v in p]
    return (max(xs) - min(xs), max(ys) - min(ys))


def rotar(p, grados):
    t = math.radians(grados)
    c, s = math.cos(t), math.sin(t)
    return [(x * c + y * s, -x * s + y * c) for x, y in p]


def _orient(p, q, r):
    return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])


def _en_seg(p, q, r):
    return (min(p[0], q[0]) - 1e-9 <= r[0] <= max(p[0], q[0]) + 1e-9
            and min(p[1], q[1]) - 1e-9 <= r[1] <= max(p[1], q[1]) + 1e-9)


def segmentos_se_tocan(a, b, c, d):
    d1, d2 = _orient(c, d, a), _orient(c, d, b)
    d3, d4 = _orient(a, b, c), _orient(a, b, d)
    eps = 1e-12
    if ((d1 > eps and d2 < -eps) or (d1 < -eps and d2 > eps)) and \
       ((d3 > eps and d4 < -eps) or (d3 < -eps and d4 > eps)):
        return True
    if abs(d1) <= eps and _en_seg(c, d, a):
        return True
    if abs(d2) <= eps and _en_seg(c, d, b):
        return True
    if abs(d3) <= eps and _en_seg(a, b, c):
        return True
    if abs(d4) <= eps and _en_seg(a, b, d):
        return True
    return False


def autointerseccion(p):
    n = len(p)
    for i in range(n):
        for j in range(i + 1, n):
            if j == i + 1 or (i == 0 and j == n - 1):
                continue
            if segmentos_se_tocan(p[i], p[(i + 1) % n], p[j], p[(j + 1) % n]):
                return True
    return False


def problemas_poligono(p):
    n = len(p)
    if n < 3:
        return ["menos de 3 vértices"]
    out = []
    if any(p[i] == p[(i + 1) % n] for i in range(n)):
        out.append("vértice repetido")
    if autointerseccion(p):
        out.append("autointersección")
    if area_firmada(p) <= 0:
        out.append("sentido horario")
    return out


def aristas(p):
    return [(p[i], p[(i + 1) % len(p)]) for i in range(len(p))]


def seccion(ar, x):
    ys = []
    for (x1, y1), (x2, y2) in ar:
        if x1 == x2:
            continue
        if (x1 <= x < x2) or (x2 <= x < x1):
            ys.append(y1 + (x - x1) * (y2 - y1) / (x2 - x1))
    ys.sort()
    return [(ys[i], ys[i + 1]) for i in range(0, len(ys) - 1, 2)]


def solape_intervalos(I, J):
    tot = 0.0
    for a, b in I:
        for c, d in J:
            tot += max(0.0, min(b, d) - max(a, c))
    return tot


def cruce_x(a, b, c, d):
    r = (b[0] - a[0], b[1] - a[1])
    s = (d[0] - c[0], d[1] - c[1])
    den = r[0] * s[1] - r[1] * s[0]
    if abs(den) < 1e-12:
        return None
    t = ((c[0] - a[0]) * s[1] - (c[1] - a[1]) * s[0]) / den
    u = ((c[0] - a[0]) * r[1] - (c[1] - a[1]) * r[0]) / den
    if -1e-12 <= t <= 1 + 1e-12 and -1e-12 <= u <= 1 + 1e-12:
        return a[0] + t * r[0]
    return None


def area_interseccion(partes_a, partes_b):
    ea = [aristas(p) for p in partes_a]
    eb = [aristas(p) for p in partes_b]
    xs = set()
    for p in list(partes_a) + list(partes_b):
        for x, _ in p:
            xs.add(x)
    for A in ea:
        for B in eb:
            for a, b in A:
                for c, d in B:
                    x = cruce_x(a, b, c, d)
                    if x is not None:
                        xs.add(x)
    xs = sorted(xs)
    total = 0.0
    for x0, x1 in zip(xs, xs[1:]):
        if x1 - x0 < 1e-12:
            continue
        xm = (x0 + x1) / 2.0
        sa = [seccion(e, xm) for e in ea]
        sb = [seccion(e, xm) for e in eb]
        g = 0.0
        for I in sa:
            for J in sb:
                g += solape_intervalos(I, J)
        total += (x1 - x0) * g
    return total


# ---------------------------------------------------------------- utilidades

def cargar(ruta):
    try:
        return json.loads(ruta.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as e:
        print(f"ERROR verificar.py: no se pudo leer {ruta}: {e}", file=sys.stderr)
        sys.exit(2)


def sin_acentos(s):
    s = "".join(ch for ch in unicodedata.normalize("NFKD", s) if not unicodedata.combining(ch))
    return s.upper().strip()


def clave(s):
    return re.sub(r"[^A-Z0-9]", "", sin_acentos(s))


def clasificar(rot):
    s = sin_acentos(rot)
    if any(p.match(s) for p in CAJETIN_RE):
        return "cajetin", None
    if EQUIPO_RE.match(s):
        return "equipo", None
    m = AFORO_RE.match(s)
    if m:
        return "aforo", m.group(1)
    return "ambiente", None


def estado(ok):
    return "OK" if ok else "FALLA"


# ---------------------------------------------------------------- verificación

def verificar():
    R = cargar(DATOS / "recintos.json")
    sat = cargar(DATOS / "huella_satelite.json")
    niv_json = {c: cargar(PLANOS / a) for c, a in NIVELES}
    f = float(R.get("factor_escala_correccion", 1.0))
    recintos = R["recintos"]
    niveles = R["niveles"]
    theta = float(R["marco"]["norte_medio_deg"])
    por_cod = {r["codigo"]: r for r in recintos}
    decl = {r["codigo"]: r for c, _ in NIVELES for r in niv_json[c]["recintos"]}
    obl, inf = {}, {}

    # 1. códigos
    fallos = []
    cuenta = Counter(r["codigo"] for r in recintos)
    for r in recintos:
        cod = r["codigo"]
        if not CODIGO_RE.match(cod):
            fallos.append(f"{cod}: formato no válido")
        elif cod.split("-")[0] != r["nivel"]:
            fallos.append(f"{cod}: prefijo distinto del nivel {r['nivel']}")
        if cuenta[cod] > 1:
            fallos.append(f"{cod}: código repetido")
    obl["1_codigos"] = {"ok": not fallos, "fallos": fallos, "n": len(recintos)}

    # 2. polígonos
    fallos = []
    for r in recintos:
        for p in problemas_poligono(r["vertices"]):
            fallos.append(f"{r['codigo']}: {p}")
    for c, _ in NIVELES:
        for p in problemas_poligono(niveles[c]["contorno"]):
            fallos.append(f"contorno {c}: {p}")
    obl["2_poligonos"] = {"ok": not fallos, "fallos": fallos}

    # 3. áreas
    fallos, filas = [], {}
    max_dif = 0.0
    for r in recintos:
        cod = r["codigo"]
        calc = abs(area_firmada(r["vertices"]))
        d = decl.get(cod, {}).get("area_m2")
        if d is None:
            fallos.append(f"{cod}: sin área declarada en la lámina")
            filas[cod] = {"calc": calc, "lamina": None, "guardada": r["area_m2"]}
            continue
        esperada = d * f * f
        dif = calc - esperada
        dif_g = calc - r["area_m2"]
        max_dif = max(max_dif, abs(dif))
        filas[cod] = {"calc": calc, "lamina": esperada, "guardada": r["area_m2"]}
        if abs(dif) > TOL_AREA or abs(dif_g) > TOL_AREA_GUARDADA:
            fallos.append(f"{cod}: calculada {calc:.2f}, lámina {esperada:.2f}, guardada {r['area_m2']:.2f}")
    obl["3_areas"] = {"ok": not fallos, "fallos": fallos, "max_dif_m2": round(max_dif, 4),
                      "tolerancia_m2": TOL_AREA, "filas": filas}

    # 4. dentro del contorno; 5. solapes
    fuera, solape_max = {}, {r["codigo"]: 0.0 for r in recintos}
    fallos4 = []
    for r in recintos:
        calc = abs(area_firmada(r["vertices"]))
        dentro = area_interseccion([r["vertices"]], [niveles[r["nivel"]]["contorno"]])
        fuera[r["codigo"]] = max(0.0, calc - dentro)
        if fuera[r["codigo"]] > TOL_AREA:
            fallos4.append(f"{r['codigo']}: {fuera[r['codigo']]:.3f} m² fuera del contorno")
    obl["4_dentro_contorno"] = {"ok": not fallos4, "fallos": fallos4,
                                "max_m2": round(max(fuera.values()), 6), "tolerancia_m2": TOL_AREA}

    fallos5, max_sol = [], 0.0
    for c, _ in NIVELES:
        grupo = [r for r in recintos if r["nivel"] == c]
        for i in range(len(grupo)):
            for j in range(i + 1, len(grupo)):
                a, b = grupo[i], grupo[j]
                s = area_interseccion([a["vertices"]], [b["vertices"]])
                if s > 1e-9:
                    max_sol = max(max_sol, s)
                    solape_max[a["codigo"]] = max(solape_max[a["codigo"]], s)
                    solape_max[b["codigo"]] = max(solape_max[b["codigo"]], s)
                if s > TOL_AREA:
                    fallos5.append(f"{a['codigo']} / {b['codigo']}: {s:.3f} m²")
    obl["5_solapes"] = {"ok": not fallos5, "fallos": fallos5, "max_m2": round(max_sol, 6),
                        "tolerancia_m2": TOL_AREA}

    # 6. núcleo
    asc = {}
    for r in recintos:
        if r["codigo"].endswith("-ASCENSOR"):
            asc[r["nivel"]] = centroide(r["vertices"])
    faltan = [c for c, _ in NIVELES if c not in asc]
    if asc:
        max_par = max(math.dist(a, b) for a in asc.values() for b in asc.values())
        dist_ss = {c: math.dist(v, asc["SS"]) for c, v in asc.items()} if "SS" in asc else {}
    else:
        max_par, dist_ss = None, {}
    obl["6_nucleo"] = {"ok": not faltan and max_par is not None and max_par <= TOL_NUCLEO,
                       "faltan": faltan, "centros_m": {c: [round(v[0], 3), round(v[1], 3)] for c, v in asc.items()},
                       "max_separacion_m": round(max_par, 4) if max_par is not None else None,
                       "distancia_a_SS_m": {c: round(v, 4) for c, v in dist_ss.items()},
                       "tolerancia_m": TOL_NUCLEO}

    # 7. conteo
    conteo = {c: sum(1 for r in recintos if r["nivel"] == c) for c, _ in NIVELES}
    conteo_json = {c: len(niv_json[c]["recintos"]) for c, _ in NIVELES}
    obl["7_conteo"] = {"ok": conteo == conteo_json and R.get("total") == len(recintos),
                       "por_nivel": conteo, "json_nivel": conteo_json, "total": len(recintos)}

    # 8. rótulos
    fallos8, clasif, aforos_ilegibles, no_ambientales = [], Counter(), [], []
    for c, _ in NIVELES:
        claves = {clave(r["nombre_lamina"]) for r in recintos if r["nivel"] == c and r["nombre_lamina"]}
        claves |= {clave(e["nombre_lamina"]) for e in niveles[c]["exteriores"] if e.get("nombre_lamina")}
        aforos = {r["aforo_lamina"] for r in recintos if r["nivel"] == c and r["aforo_lamina"] is not None}
        for rot in niv_json[c]["rotulos_leidos"]:
            tipo, valor = clasificar(rot)
            clasif[tipo] += 1
            if tipo == "ambiente":
                if clave(rot) not in claves:
                    fallos8.append(f"{c}: '{rot}' sin recinto ni exterior")
            elif tipo == "aforo":
                if valor == "??":
                    aforos_ilegibles.append(f"{c}: '{rot}'")
                elif int(valor) not in aforos:
                    fallos8.append(f"{c}: '{rot}' sin recinto con aforo {valor}")
            else:
                no_ambientales.append(f"{c}: '{rot}' ({tipo})")
    obl["8_rotulos"] = {"ok": not fallos8, "fallos": fallos8, "clasificacion": dict(clasif)}

    # ---------- informativos
    # a. reciprocidad
    avisos = []
    for r in recintos:
        for p in r["puertas"]:
            h = p["hacia"]
            if h == "EXTERIOR":
                continue
            if h not in por_cod:
                avisos.append(f"{r['codigo']}: puerta {p['id']} hacia '{h}' inexistente")
                continue
            vuelta = [q for q in por_cod[h]["puertas"] if q["id"] == p["id"]]
            if not vuelta:
                avisos.append(f"{r['codigo']} -> {h} ({p['id']}, {p['ancho_m']:.2f} m): no aparece en {h}")
            elif vuelta[0]["hacia"] != r["codigo"]:
                avisos.append(f"{r['codigo']} -> {h} ({p['id']}): en {h} apunta a {vuelta[0]['hacia']}")
            elif abs(vuelta[0]["ancho_m"] - p["ancho_m"]) > 1e-9:
                avisos.append(f"{r['codigo']} -> {h} ({p['id']}): {p['ancho_m']:.2f} m frente a {vuelta[0]['ancho_m']:.2f} m")
    inf["a_reciprocidad_puertas"] = avisos

    # b. sin puerta
    sin_puerta = [r["codigo"] for r in recintos
                  if not r["puertas"] and r["tipo"] != "exterior" and not r["codigo"].endswith("-ASCENSOR")]
    inf["b_sin_puerta"] = sin_puerta

    # c. conectividad por nivel
    conect = {}
    for c, _ in NIVELES:
        nodos = [r for r in recintos if r["nivel"] == c]
        codes = {r["codigo"] for r in nodos}
        adj = {x: set() for x in codes}
        for r in nodos:
            for p in r["puertas"]:
                if p["hacia"] in adj:
                    adj[r["codigo"]].add(p["hacia"])
                    adj[p["hacia"]].add(r["codigo"])
        inicio = sorted(x for x in codes if x.endswith("-ESCALERA"))
        vis, cola = set(inicio), deque(inicio)
        while cola:
            x = cola.popleft()
            for y in adj[x]:
                if y not in vis:
                    vis.add(y)
                    cola.append(y)
        excluir = {x for x in codes if por_cod[x]["tipo"] == "exterior" or x.endswith("-ASCENSOR")}
        conect[c] = {"escalera": inicio, "sin_camino": sorted(codes - vis - excluir)}
    inf["c_conectividad"] = conect

    # d. aforo vs área
    aforo = []
    for r in recintos:
        if r["aforo_lamina"]:
            a = abs(area_firmada(r["vertices"]))
            aforo.append({"codigo": r["codigo"], "aforo": r["aforo_lamina"], "area_m2": round(a, 2),
                          "m2_por_persona": round(a / r["aforo_lamina"], 2)})
    inf["d_aforo_area"] = aforo

    # e. contorno vs satelital (marcos distintos: área y dimensiones en ejes del edificio)
    sat_v = [tuple(v) for v in sat["vertices"]]
    sat_area = abs(area_firmada(sat_v))
    sat_caja = sat["caja_m"]
    e_niv = {}
    for c, _ in NIVELES:
        C = niveles[c]["contorno"]
        A = abs(area_firmada(C))
        w, h = caja(rotar(C, theta))
        e_niv[c] = {"area_m2": round(A, 2), "dif_area_pct": round(100 * (A / sat_area - 1), 1),
                    "caja_marco_m": [round(v, 2) for v in caja(C)],
                    "caja_ejes_edificio_m": [round(w, 2), round(h, 2)],
                    "dif_ancho_pct": round(100 * (w / sat_caja[0] - 1), 1),
                    "dif_fondo_pct": round(100 * (h / sat_caja[1] - 1), 1)}
    inf["e_contorno_vs_satelital"] = {
        "satelital": {"area_m2": round(sat_area, 2), "caja_m": sat_caja},
        "nota": ("Marco de planos_2024 distinto del de 03: se comparan área y dimensiones en ejes del "
                 "edificio (girados -θ). Supone que el satélite está alineado con sus ejes."),
        "theta_deg": theta, "niveles": e_niv}

    # f. escaleras
    esc = {}
    for c, _ in NIVELES:
        cs = [r for r in recintos if r["nivel"] == c and r["codigo"].endswith("-ESCALERA")]
        esc[c] = centroide(cs[0]["vertices"]) if cs else None
    ref = esc.get("SS")
    inf["f_centro_escalera"] = {c: (None if v is None else
                                    {"centro_m": [round(v[0], 3), round(v[1], 3)],
                                     "dist_a_SS_m": round(math.dist(v, ref), 3) if ref else None})
                                for c, v in esc.items()}

    # g. rótulos no ambientales
    inf["g_rotulos"] = {"clasificacion": dict(clasif), "aforo_ilegible": aforos_ilegibles,
                        "no_ambientales": no_ambientales}

    filas_tabla = []
    for r in recintos:
        cod = r["codigo"]
        filas_tabla.append({
            "codigo": cod, "nivel": r["nivel"], "tipo": r["tipo"],
            "area": filas[cod]["calc"], "lamina": filas[cod]["lamina"],
            "fuera": fuera[cod], "solape": solape_max[cod],
            "acceso": ("(exterior)" if r["tipo"] == "exterior" else
                       ("(ascensor)" if cod.endswith("-ASCENSOR") else
                        ("NO" if cod in conect[r["nivel"]]["sin_camino"] else "sí"))),
        })
    return {"obligatorios": obl, "informativos": inf, "_filas": filas_tabla,
            "_meta": {"factor": f, "theta": theta, "n": len(recintos), "total": R.get("total")}}


# ---------------------------------------------------------------- salida

def imprimir(res):
    o, i = res["obligatorios"], res["informativos"]
    m = res["_meta"]
    print("== verificar.py · distribución interior (láminas OGIU jun-2024, marco planos_2024) ==")
    print(f"factor de escala {m['factor']} · rotación de ejes del edificio {m['theta']} °")
    print()
    print(f"{'Código':30}{'Nivel':6}{'Tipo':16}{'Área':>9}{'Lámina':>9}{'Fuera':>8}{'Solape':>8}  Acceso")
    print("-" * 98)
    for r in res["_filas"]:
        lam = f"{r['lamina']:.2f}" if r["lamina"] is not None else "-"
        print(f"{r['codigo']:30}{r['nivel']:6}{str(r['tipo'])[:15]:16}{r['area']:9.2f}{lam:>9}"
              f"{r['fuera']:8.3f}{r['solape']:8.3f}  {r['acceso']}")
    print("-" * 98)
    print()
    print("OBLIGATORIOS")
    o1 = o["1_codigos"]
    print(f"1) Códigos únicos y válidos: {o1['n']} recintos [{estado(o1['ok'])}]" + "".join(f"\n   - {x}" for x in o1["fallos"]))
    o2 = o["2_poligonos"]
    print(f"2) Polígonos válidos (≥3 vértices, sin autointersección, antihorarios; recintos y contornos) [{estado(o2['ok'])}]"
          + "".join(f"\n   - {x}" for x in o2["fallos"]))
    o3 = o["3_areas"]
    print(f"3) Área calculada = lámina (±{TOL_AREA} m²) y guardada = calculada: máx |Δ| {o3['max_dif_m2']:.4f} m² "
          f"[{estado(o3['ok'])}]" + "".join(f"\n   - {x}" for x in o3["fallos"]))
    o4 = o["4_dentro_contorno"]
    print(f"4) Dentro del contorno (≤{TOL_AREA} m² fuera): máx {o4['max_m2']:.6f} m² [{estado(o4['ok'])}]"
          + "".join(f"\n   - {x}" for x in o4["fallos"]))
    o5 = o["5_solapes"]
    print(f"5) Sin solapes en un mismo nivel (≤{TOL_AREA} m²): máx {o5['max_m2']:.6f} m² [{estado(o5['ok'])}]"
          + "".join(f"\n   - {x}" for x in o5["fallos"]))
    o6 = o["6_nucleo"]
    print(f"6) Núcleo: centro del ascensor SS–N4 a ≤{TOL_NUCLEO} m: separación máx {o6['max_separacion_m']} m; "
          f"distancia a SS {o6['distancia_a_SS_m']} [{estado(o6['ok'])}]")
    o7 = o["7_conteo"]
    print("7) Conteo por nivel = JSON de nivel: " + ", ".join(f"{c} {o7['por_nivel'][c]}" for c, _ in NIVELES)
          + f"; total {o7['total']} [{estado(o7['ok'])}]")
    o8 = o["8_rotulos"]
    print(f"8) Rótulos ambientales con recinto o exterior [{estado(o8['ok'])}] · clasificación {o8['clasificacion']}"
          + "".join(f"\n   - {x}" for x in o8["fallos"]))
    print()
    print("INFORMATIVOS (no fallan)")
    print(f"a) Reciprocidad de puertas: {len(i['a_reciprocidad_puertas'])} avisos")
    for x in i["a_reciprocidad_puertas"]:
        print(f"   - {x}")
    print(f"b) Recintos sin puerta de uso ({len(i['b_sin_puerta'])}): {', '.join(i['b_sin_puerta'])}")
    print("c) Conectividad a la escalera del mismo nivel:")
    for c, _ in NIVELES:
        cc = i["c_conectividad"][c]
        print(f"   {c}: escalera {', '.join(cc['escalera']) or '—'}; sin camino ({len(cc['sin_camino'])}): "
              f"{', '.join(cc['sin_camino']) or '—'}")
    print("d) Aforo de lámina frente al área:")
    for x in i["d_aforo_area"]:
        print(f"   {x['codigo']}: {x['aforo']} pers. en {x['area_m2']:.2f} m² → {x['m2_por_persona']:.2f} m²/pers.")
    e = i["e_contorno_vs_satelital"]
    print(f"e) Contorno frente a huella_satelite.json (área {e['satelital']['area_m2']:.2f} m², caja "
          f"{e['satelital']['caja_m'][0]} × {e['satelital']['caja_m'][1]} m). {e['nota']}")
    for c, _ in NIVELES:
        v = e["niveles"][c]
        print(f"   {c}: área {v['area_m2']:.2f} m² ({v['dif_area_pct']:+.1f} %); caja en marco "
              f"{v['caja_marco_m'][0]} × {v['caja_marco_m'][1]} m; en ejes del edificio "
              f"{v['caja_ejes_edificio_m'][0]} × {v['caja_ejes_edificio_m'][1]} m "
              f"(ancho {v['dif_ancho_pct']:+.1f} %, fondo {v['dif_fondo_pct']:+.1f} %)")
    print("f) Centro de la escalera por nivel:")
    for c, _ in NIVELES:
        v = i["f_centro_escalera"][c]
        if v is None:
            print(f"   {c}: sin escalera")
        else:
            print(f"   {c}: {v['centro_m'][0]:.3f}, {v['centro_m'][1]:.3f} m; a SS {v['dist_a_SS_m']} m")
    g = i["g_rotulos"]
    print(f"g) Rótulos no ambientales: {g['clasificacion']}; aforo ilegible: {g['aforo_ilegible'] or '—'}")
    for x in g["no_ambientales"]:
        print(f"   - {x}")
    print()
    obl_ok = all(v["ok"] for v in o.values())
    print(f"RESULTADO: {'PASA' if obl_ok else 'FALLA'} (obligatorios 1–8; código de salida {0 if obl_ok else 1})")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--json", action="store_true", help="salida JSON para máquina")
    args = ap.parse_args()
    res = verificar()
    ok = all(v["ok"] for v in res["obligatorios"].values())
    if args.json:
        salida = {"resultado_ok": ok, "codigo_salida": 0 if ok else 1,
                  "obligatorios": res["obligatorios"], "informativos": res["informativos"],
                  "meta": res["_meta"]}
        print(json.dumps(salida, ensure_ascii=False, indent=2))
    else:
        imprimir(res)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
