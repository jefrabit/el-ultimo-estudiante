#!/usr/bin/env python3
"""Pruebas de recorrido del visor (visor_pabellon.html) en Chromium headless.

Uso (desde la raíz del proyecto, con el visor ya generado):
    python3 docs/edificio/visor/generar.py
    python3 docs/edificio/visor/pruebas/recorrido.py [ruta/al/visor_pabellon.html]

Necesita el paquete python `playwright` con Chromium instalado. three.js se carga del CDN (hace falta red).
Imprime una línea PASA/FALLA por comprobación y sale con código 1 si alguna falla.
Usa el gancho de prueba window.__visor que define plantilla.html.
"""
import asyncio
import json
import math
import pathlib
import sys

from playwright.async_api import async_playwright

AQUI = pathlib.Path(__file__).resolve().parent
VISOR = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else AQUI.parent / "visor_pabellon.html"
DATOS = AQUI.parent.parent / "datos"
NIVELES = ["SS", "N1", "N2", "N3", "N4"]
NPT = {"SS": 0.0, "N1": 3.5, "N2": 7.0, "N3": 10.5, "N4": 14.0}
ESPECIALES = ("-ESCALERA", "-DESCANSO", "-ASCENSOR")
# Puertas de lámina que no se pueden cruzar en el visor por un defecto del dato (anterior a estas pruebas): su centro
# digitalizado queda fuera del recinto de origen, a más distancia que el radio de cruce. Los recintos siguen
# alcanzables por otras puertas. Se informan como AVISO; una puerta nueva que no se cruce es FALLA.
PUERTAS_CONOCIDAS = {
    "N2-P16": "centro a 0.62 m de N2-HALL (radio de cruce 0.60 m)",
    "N2-P11": "centro a 0.46 m de N2-S03",
    "N3-P09": "centro a 0.41 m de N3-S03",
}

resultados = []
PLANTA = None  # geometría regularizada del visor (window.__visor.planta); si no hay, la del JSON


def recintos_actuales():
    """Recintos con la geometría que usa el visor (regularizada) o, si no la expone, la de recintos.json."""
    if PLANTA is not None:
        return {r["codigo"]: r for r in PLANTA}
    d = json.loads((DATOS / "recintos.json").read_text(encoding="utf-8"))
    return {r["codigo"]: r for r in d["recintos"]}


def defectos_geometria(rec):
    """S1 (geometría limpia): por nivel, cuenta esquinas de recintos distintos casi coincidentes (0.02-0.40 m), rincones
    en T sin cerrar (vértice a 0.02-0.40 m del interior de una arista de otro recinto) y pares de aristas vecinas
    paralelas que no coinciden (hueco 0.02-0.45 m con solape > 0.3 m)."""
    def dseg(p, a, b):
        ex, ey = b[0] - a[0], b[1] - a[1]; L2 = ex * ex + ey * ey
        t = max(0.0, min(1.0, ((p[0] - a[0]) * ex + (p[1] - a[1]) * ey) / L2)) if L2 else 0.0
        return math.hypot(p[0] - a[0] - t * ex, p[1] - a[1] - t * ey), t
    out = {}
    for L in NIVELES:
        rs = [r for r in rec.values() if r["nivel"] == L]
        V = [(r["codigo"], v) for r in rs for v in r["vertices"]]
        E = [(r["codigo"], r["vertices"][i], r["vertices"][(i + 1) % len(r["vertices"])]) for r in rs for i in range(len(r["vertices"]))]
        bordes = {r["codigo"]: [(r["vertices"][i], r["vertices"][(i + 1) % len(r["vertices"])]) for i in range(len(r["vertices"]))] for r in rs}
        fuera = lambda v, c: min(dseg(v, a, b)[0] for a, b in bordes[c]) > 0.02  # v no está sobre el borde del recinto c
        # esquina mal puesta: cerca de una esquina de otro recinto pero fuera de su borde (si cae sobre su pared, encaja)
        casi = sum(1 for i in range(len(V)) for j in range(i + 1, len(V))
                   if V[i][0] != V[j][0] and 0.02 < math.hypot(V[i][1][0] - V[j][1][0], V[i][1][1] - V[j][1][1]) < 0.40
                   and (fuera(V[i][1], V[j][0]) or fuera(V[j][1], V[i][0])))
        tsin = 0
        for c, v in V:
            for (cb, a, b) in E:
                if cb == c:
                    continue
                dd, t = dseg(v, a, b)
                if 0.02 < dd < 0.40 and 0.05 < t < 0.95:
                    tsin += 1
        huecos = 0
        for i in range(len(E)):
            ca, a1, a2 = E[i]; La = math.hypot(a2[0] - a1[0], a2[1] - a1[1])
            if La < 0.3:
                continue
            u = ((a2[0] - a1[0]) / La, (a2[1] - a1[1]) / La); w = (-u[1], u[0])
            for j in range(i + 1, len(E)):
                cb, b1, b2 = E[j]; Lb = math.hypot(b2[0] - b1[0], b2[1] - b1[1])
                if cb == ca or Lb < 0.3 or abs(u[0] * (b2[1] - b1[1]) / Lb - u[1] * (b2[0] - b1[0]) / Lb) > 0.05:
                    continue
                o = (abs((b1[0] - a1[0]) * w[0] + (b1[1] - a1[1]) * w[1]) + abs((b2[0] - a1[0]) * w[0] + (b2[1] - a1[1]) * w[1])) / 2
                t1 = (b1[0] - a1[0]) * u[0] + (b1[1] - a1[1]) * u[1]; t2 = (b2[0] - a1[0]) * u[0] + (b2[1] - a1[1]) * u[1]
                if min(La, max(t1, t2)) - max(0.0, min(t1, t2)) > 0.3 and 0.02 < o < 0.45:
                    huecos += 1
        out[L] = {"esquinas_casi": casi, "t_abiertas": tsin, "bordes_con_hueco": huecos}
    return out




def check(nombre, ok, detalle=""):
    resultados.append(ok)
    print(f"{'PASA' if ok else 'FALLA'} {nombre}" + (f" :: {detalle}" if detalle else ""))


# Ayudas JS comunes: estado, movimiento recto y centro de un recinto (coordenadas de escena: x Este, z = -Norte).
H = """
const V = window.__visor;
const st = () => V.estado;
const ir = (q) => { const s = st(); const dx = q[0] - s.x, dz = q[1] - s.z, L = Math.hypot(dx, dz); if (L > 1e-6) V.mover(dx / L, dz / L, L); };
const cen = (c) => { const v = V.salaPorCodigo(c).verts; const m = v.reduce((a, p) => [a[0] + p[0] / v.length, a[1] + p[1] / v.length], [0, 0]); return [m[0], -m[1]]; };
const foto = () => { const s = st(); return { nivel: s.nivel, sala: s.sala, y: +s.y.toFixed(3), zona: s.zona }; };
"""
SUBIR = "(L) => {" + H + """
  const r = V.rutaEscalera(L, 'subir'); const pasos = [];
  if (!r) return { pasos, hall: false, caminable: false, error: 'sin ruta de escalera de lámina' };
  V.irA(st().nivel, r[0][0], r[0][1]); pasos.push(foto());
  for (let i = 1; i < r.length; i++) { ir(r[i]); pasos.push(foto()); }
  const U = st().nivel, ll = V.llegada(U); const b = V.irA(U, ll[0], ll[1]); pasos.push(foto());
  return { pasos, hall: b.llegado, caminable: V.caminable(st().nivel, st().x, st().z).ok }; }"""
BAJAR = "(L) => {" + H + """
  const r = V.rutaEscalera(L, 'bajar'); const pasos = [];
  if (!r) return { pasos, hall: false, caminable: false, error: 'sin ruta de escalera de lámina' };
  V.irA(st().nivel, r[0][0], r[0][1]); pasos.push(foto());
  for (let i = 1; i < r.length; i++) { ir(r[i]); pasos.push(foto()); }
  const ll = V.llegada(L); const b = V.irA(st().nivel, ll[0], ll[1]); pasos.push(foto());
  return { pasos, hall: b.llegado, caminable: V.caminable(st().nivel, st().x, st().z).ok }; }"""
# SS-R01: desde la playa, por la entrada norte (SS-PROP-02 trasladada), sube a N1 (sólo subida).
R01 = "() => {" + H + """
  const o = {};
  const ll = V.llegada('SS'); V.teletransportar('SS', ll[0], ll[1]);
  const R = V.escalera('SS-R01'), d = V.direccionTau('SS-R01');
  const a = V.puntoRampa('SS-R01', 'A', 0.15, 0.5); o.entra = V.irA('SS', a[0], a[1]).llegado; o.tramoA = foto();
  V.mover(d[0], d[1], R.M + R.Ld * 0.5); o.rellano = foto();
  ir(V.puntoRampa('SS-R01', 'B', R.M + R.Ld * 0.5, 0.5)); V.mover(-d[0], -d[1], R.M + R.Ld + 1.0);
  o.arriba = foto(); return o; }"""
LOSAS = "() => {" + H + """
  const p = (n, c) => { const q = cen(c); return V.losaEn(n, q[0], q[1]); };
  return { losas: V.losas, muros: V.muros,
    sin: { 'N1-ESCALERA': p('N1', 'N1-ESCALERA'), 'N2-ESCALERA': p('N2', 'N2-ESCALERA'), 'N2-DESCANSO': p('N2', 'N2-DESCANSO'),
           'N3-ESCALERA': p('N3', 'N3-ESCALERA'), 'N4-ESCALERA': p('N4', 'N4-ESCALERA') },
    con: { 'SS-ESCALERA': p('SS', 'SS-ESCALERA'), 'N2-HALL': p('N2', 'N2-HALL'), 'N1-AULA01': p('N1', 'N1-AULA01'),
           'N4-SALAREUNIONES': p('N4', 'N4-SALAREUNIONES') } }; }"""
# Cruce recto de una puerta: de pA (lado A) a pB (lado B) en pasos de 2 cm; cuenta cambios de recinto.
CRUCE = """(casos) => { const V = window.__visor; const out = [];
  for (const c of casos) {
    if (!V.teletransportar(c.nivel, c.pa[0], c.pa[1]) || V.estado.sala !== c.a) { out.push({ id: c.id, saltada: true }); continue; }
    const dx = c.pb[0] - c.pa[0], dz = c.pb[1] - c.pa[1], L = Math.hypot(dx, dz), n = Math.ceil(L / 0.02);
    const salas = [V.estado.sala];
    for (let i = 0; i < n; i++) { V.mover(dx / L, dz / L, L / n); const s = V.estado.sala; if (s !== salas[salas.length - 1]) salas.push(s); }
    out.push({ id: c.id, salas, fin: V.estado.sala });
  }
  return out; }"""


def dentro(p, poly):
    x, y = p
    c = False
    for i in range(len(poly)):
        x1, y1 = poly[i]
        x2, y2 = poly[(i + 1) % len(poly)]
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
            c = not c
    return c


def dist_borde(p, poly):
    m = float("inf")
    for i in range(len(poly)):
        p1, p2 = poly[i], poly[(i + 1) % len(poly)]
        ex, ey = p2[0] - p1[0], p2[1] - p1[1]
        L2 = ex * ex + ey * ey
        t = max(0.0, min(1.0, ((p[0] - p1[0]) * ex + (p[1] - p1[1]) * ey) / L2)) if L2 else 0.0
        m = min(m, math.hypot(p[0] - p1[0] - t * ex, p[1] - p1[1] - t * ey))
    return m


def punto_holgado(c, poly, holgura=0.35):
    """Punto de poly más cercano a c con al menos `holgura` m al borde (búsqueda radial hasta 1.5 m)."""
    for k in range(4, 16):
        r = k * 0.1
        for j in range(72):
            a = 2 * math.pi * j / 72
            p = (c[0] + r * math.cos(a), c[1] + r * math.sin(a))
            if dentro(p, poly) and dist_borde(p, poly) >= holgura:
                return p
    return None


def casos_puertas():
    """Puertas internas entre recintos planos (lámina + propuestas), con un punto caminable a cada lado."""
    rec = recintos_actuales()
    puertas = []
    for r in rec.values():
        for p in r.get("puertas", []):
            if p["hacia"] != "EXTERIOR":
                puertas.append((p["id"], r["codigo"], p["hacia"], p["centro_m"]))
    prop = DATOS / "puertas_propuesta.json"
    if PLANTA is None and prop.exists():  # el visor ya incluye las propuestas en sus recintos
        for p in json.loads(prop.read_text(encoding="utf-8")).get("puertas", []):
            puertas.append((p["id"], p["desde"], p["hacia"], p["centro_m"]))
    vistos, casos = set(), []
    for pid, a, b, c in puertas:
        if pid in vistos or a not in rec or b not in rec or pid == "SS-PROP-02":
            continue
        if a.endswith(ESPECIALES) or b.endswith(ESPECIALES) or "SS-R01" in (a, b):
            continue
        vistos.add(pid)
        # Se cruza en línea recta desde el punto caminable de A más cercano a la puerta hasta el de B (pasando por la
        # puerta): así sirve también para puertas en esquinas o junto a aristas cortas del polígono.
        pb = punto_holgado(c, rec[b]["vertices"])
        if pb is None:
            continue
        dx, dy = pb[0] - c[0], pb[1] - c[1]
        L = math.hypot(dx, dy)
        pa = (c[0] - dx / L * max(L, 0.8), c[1] - dy / L * max(L, 0.8))
        if not (dentro(pa, rec[a]["vertices"]) and dist_borde(pa, rec[a]["vertices"]) >= 0.35):
            pa = punto_holgado(c, rec[a]["vertices"])
            if pa is None:
                continue
        casos.append({"id": pid, "nivel": rec[a]["nivel"], "a": a, "b": b, "pa": [pa[0], -pa[1]], "pb": [pb[0], -pb[1]]})
    return casos


def entradas_ascensor(rec):
    """S2 (decisión del usuario): la entrada de cada ascensor está en su cara oeste y da al recinto de ese lado (HALL; en
    el SS, la playa). Devuelve por nivel las puertas interiores del ascensor con la cara en la que están."""
    out = {}
    for L in NIVELES:
        a = rec.get(f"{L}-ASCENSOR")
        if not a:
            continue
        v = a["vertices"]; n = len(v)
        puertas = []
        for q in a.get("puertas", []):
            if q["hacia"] == "EXTERIOR":
                continue
            mejor = None
            for i in range(n):
                p1, p2 = v[i], v[(i + 1) % n]; Lg = math.hypot(p2[0] - p1[0], p2[1] - p1[1])
                if Lg < 1e-6:
                    continue
                t = max(0.0, min(1.0, ((q["centro_m"][0] - p1[0]) * (p2[0] - p1[0]) + (q["centro_m"][1] - p1[1]) * (p2[1] - p1[1])) / Lg ** 2))
                dd = math.hypot(q["centro_m"][0] - p1[0] - t * (p2[0] - p1[0]), q["centro_m"][1] - p1[1] - t * (p2[1] - p1[1]))
                nx = (p2[1] - p1[1]) / Lg  # normal exterior (polígono antihorario)
                if mejor is None or dd < mejor[0]:
                    mejor = (dd, nx, ((p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2))
            puertas.append({"id": q["id"], "hacia": q["hacia"], "oeste": mejor[1] < -0.7, "centro": q["centro_m"]})
        out[L] = puertas
    return out


def marco_caja(verts):
    """Marco de una caja de escalera como marcoCaja() del visor: s = metros al este desde el borde oeste, n desde el eje."""
    u = None
    for i in range(len(verts)):
        a, b = verts[i], verts[(i + 1) % len(verts)]
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        d = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
        if d[0] < 0:
            d = (-d[0], -d[1])
        if u is None or abs(d[0]) > abs(u[0]):
            u = d
    w = (-u[1], u[0])
    c = (sum(v[0] for v in verts) / len(verts), sum(v[1] for v in verts) / len(verts))
    q = [((v[0] - c[0]) * u[0] + (v[1] - c[1]) * u[1], (v[0] - c[0]) * w[0] + (v[1] - c[1]) * w[1]) for v in verts]
    s0, s1 = min(x[0] for x in q), max(x[0] for x in q)
    n0, n1 = min(x[1] for x in q), max(x[1] for x in q)
    nm = (n0 + n1) / 2
    return {"W": s1 - s0, "H": n1 - n0,
            "punto": lambda s, n: (c[0] + (s0 + s) * u[0] + (nm + n) * w[0], c[1] + (s0 + s) * u[1] + (nm + n) * w[1])}


def casos_escalera_abierta():
    """S2 (escalera abierta al hall): del hall (en el SS, la playa) a la franja de entrada, cruzando el borde oeste de la
    caja en varios puntos, no sólo por la puerta de lámina."""
    rec = recintos_actuales()
    casos = []
    for L in NIVELES:
        caja = rec[f"{L}-ESCALERA"]
        M = marco_caja(caja["vertices"])
        puertas = [p["centro_m"] for p in caja["puertas"]]
        for f in ([0.85] if L == "SS" else [0.15, 0.5, 0.85]):  # SS: sólo la meseta de piso, al norte de la puerta
            n = -M["H"] / 2 + f * M["H"]
            ini, fin = M["punto"](-0.9, n), M["punto"](0.3, n)
            lejos = min(math.hypot(ini[0] - q[0], ini[1] - q[1]) for q in puertas) if puertas else 9.0
            casos.append({"nivel": L, "caja": f"{L}-ESCALERA", "f": f, "lejos_puerta": round(lejos, 2),
                          "ini": [ini[0], -ini[1]], "fin": [fin[0], -fin[1]]})
    return casos


def caso_resto_ss():
    """S4: la escalera SS<->N1 va en la caja de N1; el resto del recinto SS-ESCALERA (al sur, fuera de esa caja) es piso
    del sótano y se entra desde la playa."""
    caja = recintos_actuales()["SS-ESCALERA"]
    M = marco_caja(caja["vertices"])
    n = -M["H"] / 2 + 0.2 * M["H"]
    ini, fin = M["punto"](-0.9, n), M["punto"](0.6, n)
    return {"nivel": "SS", "ini": [ini[0], -ini[1]], "fin": [fin[0], -fin[1]]}


def bajada_entre_escalera_y_ascensor():
    """S4: en N1 la bajada al sótano arranca en el carril norte de la caja (n > 0), entre el tramo que sube (carril sur,
    donde está la puerta N1-P06) y el ascensor (al norte). Devuelve las coordenadas n de cada cosa en la caja de N1."""
    rec = recintos_actuales()
    v = rec["N1-ESCALERA"]["vertices"]
    u = None
    for i in range(len(v)):
        a, b = v[i], v[(i + 1) % len(v)]
        L = math.hypot(b[0] - a[0], b[1] - a[1]); dd = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
        if dd[0] < 0:
            dd = (-dd[0], -dd[1])
        if u is None or abs(dd[0]) > abs(u[0]):
            u = dd
    w = (-u[1], u[0]); c = (sum(x[0] for x in v) / len(v), sum(x[1] for x in v) / len(v))
    qs = [((x[0] - c[0]) * u[0] + (x[1] - c[1]) * u[1], (x[0] - c[0]) * w[0] + (x[1] - c[1]) * w[1]) for x in v]
    nm = (min(q[1] for q in qs) + max(q[1] for q in qs)) / 2
    ncoord = lambda p: (p[0] - c[0]) * w[0] + (p[1] - c[1]) * w[1] - nm
    asc = rec["N1-ASCENSOR"]["vertices"]; ca = (sum(x[0] for x in asc) / len(asc), sum(x[1] for x in asc) / len(asc))
    p06 = next(p for p in rec["N1-ESCALERA"]["puertas"] if p["id"] == "N1-P06")["centro_m"]
    return {"ncoord": ncoord, "n_ascensor": ncoord(ca), "n_puerta_sube": ncoord(p06)}


# S1 (transiciones suaves): sube de N1 a N2 por la escalera en pasos de 10 cm, esperando dos fotogramas por paso, y
# registra la altura del corte, la altura visual del personaje, las plantas visibles y las atenuadas.
SUBIDA_SUAVE = """async () => { const V = window.__visor; const frame = () => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
  V.setCaminar(true); const ll = V.llegada('N1'); V.teletransportar('N1', ll[0], ll[1]); await frame();
  const r = V.rutaEscalera('N1', 'subir'); V.irA('N1', r[0][0], r[0][1]); await frame(); await frame();
  const m = []; const leer = () => { const c = V.corte; m.push({ nivel: V.estado.nivel, y: V.estado.y, yv: V.alturaVisual,
    corte: c ? c.altura : null, activo: c ? c.activo : false, visibles: V.plantasVisibles, atenuadas: V.atenuadas }); };
  leer();
  for (let i = 1; i < r.length; i++) {
    for (;;) { const s = V.estado; const dx = r[i][0] - s.x, dz = r[i][1] - s.z, L = Math.hypot(dx, dz); if (L < 0.02) break;
      V.mover(dx / L, dz / L, Math.min(0.1, L)); await frame(); leer(); if (m.length > 400) break; }
  }
  for (let k = 0; k < 20; k++) { await frame(); } leer();
  return m; }"""


# S1 (sin escalones): sube cada escalera (SS->N1, N1->N2, N2->N3, N3->N4) en pasos de 1 cm por la ruta de lámina y
# mide el mayor cambio de altura entre dos pasos (las uniones tramo/descanso no deben tener escalón).
SIN_ESCALONES = """() => { const V = window.__visor; const out = {};
  for (const L of ['SS', 'N1', 'N2', 'N3']) {
    const r = V.rutaEscalera(L, 'subir'); if (!r) { out[L] = null; continue; }
    const ll = V.llegada(L); V.teletransportar(L, ll[0], ll[1]); V.irA(L, r[0][0], r[0][1]);
    let prev = V.estado.y, max = 0, donde = null;
    for (let i = 1; i < r.length; i++) {
      for (let k = 0; k < 3000; k++) {
        const s = V.estado; const dx = r[i][0] - s.x, dz = r[i][1] - s.z, Ld = Math.hypot(dx, dz); if (Ld < 0.012) break;
        V.mover(dx / Ld, dz / Ld, 0.01); const y = V.estado.y, d = Math.abs(y - prev);
        if (d > max) { max = d; donde = [V.estado.nivel, V.estado.zona, +y.toFixed(3)]; } prev = y;
      }
    }
    out[L] = { max: +max.toFixed(3), donde, fin: [V.estado.nivel, +V.estado.y.toFixed(2)] };
  }
  return out; }"""


# S1 (azotea): sube de N4 a la azotea por la escalera de lámina y sale caminando a la terraza (al oeste de la caja).
AZOTEA = """() => { const V = window.__visor; const st = () => V.estado; const o = { pasos: [] };
  const foto = () => { const s = st(); return { nivel: s.nivel, sala: s.sala, y: +s.y.toFixed(3), zona: s.zona }; };
  const ir = (q) => { const s = st(); const dx = q[0] - s.x, dz = q[1] - s.z, L = Math.hypot(dx, dz); if (L > 1e-6) V.mover(dx / L, dz / L, L); };
  const r = V.rutaEscalera('N4', 'subir'); if (!r) { o.error = 'sin escalera N4 -> azotea'; return o; }
  V.irA('N4', r[0][0], r[0][1]); o.pasos.push(foto());
  for (let i = 1; i < r.length; i++) { ir(r[i]); o.pasos.push(foto()); }
  const ox = r[0][0] - r[1][0], oz = r[0][1] - r[1][1], L = Math.hypot(ox, oz);
  V.mover(ox / L, oz / L, 2.0); o.terraza = foto();
  o.muros = V.muros.AZ ? { parapetos: V.muros.AZ.parapetos, segmentos: V.muros.AZ.segmentos } : null;
  return o; }"""


# Acceso a todos los recintos: desde el hall de cada planta (en el SS, la playa) se llega caminando al punto más
# interior de cada recinto (salvo cajas de escalera, descansos y N1-R03, que son parte de la escalera).
ALCANCE = """() => { const V = window.__visor; const out = {}; const planta = V.planta; const sin = [];
  const interior = (L, r) => { const xs = r.vertices.map((v) => v[0]), ys = r.vertices.map((v) => v[1]); let best = null, bd = -1;
    for (let x = Math.min(...xs); x <= Math.max(...xs); x += 0.2) for (let y = Math.min(...ys); y <= Math.max(...ys); y += 0.2) {
      const c = V.caminable(L, x, -y); if (!c.ok || c.codigo !== r.codigo) continue;
      let d = Infinity; for (let i = 0; i < r.vertices.length; i++) { const a = r.vertices[i], b = r.vertices[(i + 1) % r.vertices.length];
        const ex = b[0] - a[0], ey = b[1] - a[1], L2 = ex * ex + ey * ey, t = L2 ? Math.max(0, Math.min(1, ((x - a[0]) * ex + (y - a[1]) * ey) / L2)) : 0;
        d = Math.min(d, Math.hypot(x - a[0] - t * ex, y - a[1] - t * ey)); }
      if (d > bd) { bd = d; best = [x, -y]; } }
    return best; };
  for (const L of ['SS', 'N1', 'N2', 'N3', 'N4']) {
    const hall = planta.find((r) => r.codigo === (L === 'SS' ? 'SS-PLAYA' : `${L}-HALL`)); const ini = interior(L, hall); const malos = [];
    for (const r of planta) {
      if (r.nivel !== L || r === hall || /ESCALERA|DESCANSO/.test(r.codigo) || r.codigo === 'N1-R03') continue;
      if (!(r.puertas || []).length) { sin.push(r.codigo); continue; } // sin puerta en la lámina ni propuesta: aviso aparte
      const obj = interior(L, r); if (!obj) { malos.push(r.codigo + ': sin punto caminable'); continue; }
      V.teletransportar(L, ini[0], ini[1]); const res = V.irA(L, obj[0], obj[1]);
      if (V.estado.sala !== r.codigo) malos.push(`${r.codigo}: queda en ${V.estado.sala} a ${res.distancia_objetivo_m.toFixed(2)} m`);
    }
    out[L] = malos;
  }
  out.sin_puerta = sin;
  return out; }"""


CRUZA = """(casos) => { const V = window.__visor; return casos.map((c) => {
  if (!V.teletransportar(c.nivel, c.ini[0], c.ini[1])) return { ...c, saltado: true };
  const desde = V.estado.sala;
  const dx = c.fin[0] - c.ini[0], dz = c.fin[1] - c.ini[1], L = Math.hypot(dx, dz);
  V.mover(dx / L, dz / L, L);
  const s = V.estado; return { ...c, desde, sala: s.sala, zona: s.zona, nivelFin: s.nivel, y: +s.y.toFixed(3) }; }); }"""


# S2 (odd/tasks/visor-acceso-recintos.md, T5): camina en pasos de 2 cm en línea recta de un punto a otro del mismo nivel y
# registra los recintos por los que pasa (sin repetir el actual) y el recinto final.
ENTRAR = """(a) => { const V = window.__visor;
  if (!V.teletransportar(a.nivel, a.ini[0], a.ini[1])) return { error: 'punto de partida no caminable', ini: a.ini };
  const salas = [V.estado.sala];
  const dx = a.fin[0] - a.ini[0], dz = a.fin[1] - a.ini[1], L = Math.hypot(dx, dz), ux = dx / L, uz = dz / L;
  let rest = L, pasos = 0;
  while (rest > 1e-3 && pasos < 1000) { const s = Math.min(0.02, rest); V.mover(ux, uz, s); rest -= s; pasos++;
    const cur = V.estado.sala; if (cur !== salas[salas.length - 1]) salas.push(cur); }
  return { salas, fin: V.estado.sala, x: +V.estado.x.toFixed(2), z: +V.estado.z.toFixed(2), pasos }; }"""


async def main():
    async with async_playwright() as p:
        nav = await p.chromium.launch(args=["--use-gl=swiftshader", "--enable-webgl", "--ignore-gpu-blocklist"])
        pg = await nav.new_page(viewport={"width": 1400, "height": 850})
        errores = []
        pg.on("pageerror", lambda e: errores.append("pageerror: " + str(e)))
        pg.on("console", lambda m: errores.append("console.error: " + m.text) if m.type == "error" else None)
        await pg.goto(VISOR.as_uri(), wait_until="load")
        await pg.wait_for_function("window.__visor !== undefined", timeout=20000)
        await pg.wait_for_timeout(1500)
        global PLANTA
        PLANTA = await pg.evaluate("window.__visor.planta || null")

        # S1 (geometría limpia): sin huecos entre recintos vecinos, sin esquinas mal puestas, sin muros dobles.
        dg = defectos_geometria(recintos_actuales())
        check("geometría: los bordes de recintos vecinos coinciden (sin huecos entre ellos)",
              PLANTA is not None and all(v["bordes_con_hueco"] == 0 for v in dg.values()), json.dumps(dg))
        check("geometría: sin esquinas casi coincidentes ni rincones en T abiertos",
              PLANTA is not None and all(v["esquinas_casi"] == 0 and v["t_abiertas"] == 0 for v in dg.values()), json.dumps(dg))

        # Losas y huecos (antes del modo caminar: sin atenuado).
        o = await pg.evaluate(LOSAS)
        check("losas: una losa opaca por nivel", all(o["losas"][n]["mallas"] >= 1 and o["losas"][n]["opacas"] for n in NIVELES),
              json.dumps(o["losas"]))
        check("losas: hueco sobre la caja de escalera de N1..N4 y el descanso de N2", not any(o["sin"].values()), json.dumps(o["sin"]))
        check("losas: hay losa en halls, aulas y bajo la escalera del SS", all(o["con"].values()), json.dumps(o["con"]))
        check("muros: sin muros dobles (una sola pared entre recintos vecinos)",
              all(o["muros"][n].get("dobles") == 0 for n in NIVELES), json.dumps({k: v.get("dobles") for k, v in o["muros"].items()}))
        check("muros: ninguna puerta queda sin vano", all(not v["puertas_sin_muro"] for v in o["muros"].values()),
              json.dumps({k: v["puertas_sin_muro"] for k, v in o["muros"].items()}))
        check("escalera abierta: cada nivel tiene tramos de muro abiertos entre escalera y circulación",
              all((o["muros"][n].get("abiertos") or 0) > 0 for n in NIVELES),
              json.dumps({k: v.get("abiertos") for k, v in o["muros"].items()}))

        # S2: escalera abierta al hall (testimonio del usuario). Se entra a la franja por el borde oeste, no sólo por la puerta.
        res = await pg.evaluate(CRUZA, casos_escalera_abierta())
        malos = [x for x in res if x.get("saltado") or x["sala"] != x["caja"] or x["zona"] != "P"]
        check(f"escalera abierta: del hall a la franja por el borde oeste ({len(res)} puntos, en cada nivel)", not malos,
              json.dumps([{k: x.get(k) for k in ('nivel', 'f', 'lejos_puerta', 'desde', 'sala', 'zona', 'saltado')} for x in malos], ensure_ascii=False))
        r = (await pg.evaluate(CRUZA, [caso_resto_ss()]))[0]
        check("SS: el resto del recinto de escalera (fuera de la caja de N1) es piso del sótano y se entra desde la playa",
              not r.get("saltado") and r["desde"] == "SS-PLAYA" and r["sala"] == "SS-ESCALERA" and r["zona"] == "P" and abs(r["y"]) < 0.01,
              json.dumps(r, ensure_ascii=False))

        # S1 (transiciones suaves): edificio completo al caminar y corte continuo en la escalera.
        m = await pg.evaluate(SUBIDA_SUAVE)
        todos = await pg.evaluate("window.__visor.niveles || ['SS','N1','N2','N3','N4']")
        ok_vis = bool(m) and all(x["visibles"] is not None and len(x["visibles"]) == len(todos) and x["atenuadas"] == 0 for x in m)
        check("edificio completo al caminar: todas las plantas visibles y ninguna atenuada, también al cambiar de planta en la escalera",
              ok_vis, json.dumps(m[:2] + m[-2:], ensure_ascii=False) if m else "sin muestras")
        cortes = [x["corte"] for x in m if x["corte"] is not None]
        saltos = [round(abs(b - a), 3) for a, b in zip(cortes, cortes[1:])]
        ok_corte = (len(cortes) == len(m) and all(x["activo"] for x in m) and max(saltos or [9]) < 0.5
                    and abs(cortes[0] - (3.5 + 3.0)) < 0.3 and abs(cortes[-1] - (7.0 + 3.0)) < 0.3 and m[-1]["nivel"] == "N2")
        check("corte continuo: al subir de N1 a N2 el corte sube sin saltos (de N1+3.0 a N2+3.0 m)", ok_corte,
              json.dumps({"muestras": len(m), "corte_ini": cortes[0] if cortes else None, "corte_fin": cortes[-1] if cortes else None,
                          "salto_max": max(saltos) if saltos else None, "nivel_fin": m[-1]["nivel"] if m else None}))
        se = await pg.evaluate(SIN_ESCALONES)
        sig = {"SS": "N1", "N1": "N2", "N2": "N3", "N3": "N4"}
        check("sin escalones: subiendo cada escalera en pasos de 1 cm la altura cambia menos de 3 cm por paso",
              all(se.get(L) and se[L]["max"] < 0.03 and se[L]["fin"][0] == sig[L] for L in sig), json.dumps(se, ensure_ascii=False))
        yv = [x["yv"] for x in m if x["yv"] is not None]
        sy = [abs(b - a) for a, b in zip(yv, yv[1:])]
        check("altura visual sin saltos: cambia menos de 0.25 m por paso y termina igual a la real",
              len(yv) == len(m) and max(sy or [9]) < 0.25 and abs(yv[-1] - m[-1]["y"]) < 0.05,
              json.dumps({"salto_max": round(max(sy), 3) if sy else None, "fin_visual": yv[-1] if yv else None, "fin_real": m[-1]["y"] if m else None}))

        await pg.evaluate("window.__visor.setCaminar(true)")
        await pg.evaluate("(() => { const V = window.__visor; const ll = V.llegada('N1'); V.teletransportar('N1', ll[0], ll[1]); })()")
        # Subida N1 -> N4 y bajada N4 -> N1 por la escalera de lámina.
        esperado_sub = {"N1": "N2", "N2": "N3", "N3": "N4"}
        for L in ["N1", "N2", "N3"]:
            r = await pg.evaluate(SUBIR, L)
            U, ps = esperado_sub[L], r["pasos"]
            desc = next((x for x in ps if x["zona"] == "D"), None)
            ok = (desc is not None and abs(desc["y"] - (NPT[L] + 1.75)) < 0.05 and ps[-2]["nivel"] == U and ps[-2]["zona"] == "P"
                  and abs(ps[-2]["y"] - NPT[U]) < 0.01 and r["hall"] and r["caminable"] and ps[-1]["sala"] == f"{U}-HALL")
            check(f"subir {L} -> {U} (tramo 1, descanso, tramo 2, hall)", ok, json.dumps(ps, ensure_ascii=False))
        # S1 (azotea): de N4 a la terraza por la escalera de lámina, y de vuelta a N4.
        r = await pg.evaluate(AZOTEA)
        ps = r.get("pasos", [])
        ok = (not r.get("error") and any(x["zona"] == "D" and abs(x["y"] - 15.75) < 0.05 for x in ps) and ps[-1]["nivel"] == "AZ"
              and ps[-1]["zona"] == "P" and abs(ps[-1]["y"] - 17.5) < 0.01 and r["terraza"]["sala"] == "AZ-AZOTEA" and abs(r["terraza"]["y"] - 17.5) < 0.01)
        check("azotea: se sube caminando de N4 a la azotea (+17.50; descanso a +15.75) y se sale a la terraza", ok, json.dumps(r, ensure_ascii=False))
        check("azotea: tiene parapeto en el borde y caseta sobre la escalera", bool(r.get("muros")) and (r["muros"]["parapetos"] or 0) > 0,
              json.dumps(r.get("muros")))
        r = await pg.evaluate(BAJAR, "N4")
        ps = r["pasos"]
        ok = (len(ps) >= 7 and ps[1]["nivel"] == "N4" and ps[1]["zona"] == "2" and ps[-2]["nivel"] == "N4" and ps[-2]["zona"] == "P"
              and abs(ps[-2]["y"] - 14.0) < 0.01 and r["hall"] and ps[-1]["sala"] == "N4-HALL")
        check("azotea: se baja caminando de la azotea a N4", ok, json.dumps(r, ensure_ascii=False))

        for L in ["N3", "N2", "N1"]:
            r = await pg.evaluate(BAJAR, L)
            ps = r["pasos"]
            ok = (ps[1]["nivel"] == L and ps[1]["zona"] == "2" and any(x["zona"] == "D" for x in ps) and ps[-2]["zona"] == "P"
                  and abs(ps[-2]["y"] - NPT[L]) < 0.01 and r["hall"] and r["caminable"] and ps[-1]["sala"] == f"{L}-HALL")
            check(f"bajar a {L} (tramo 2, descanso, tramo 1, hall)", ok, json.dumps(ps, ensure_ascii=False))

        # S4: SS <-> N1 caminando por la caja de N1; la bajada arranca entre la escalera que sube y el ascensor.
        g = bajada_entre_escalera_y_ascensor()
        r = await pg.evaluate(BAJAR, "SS")
        ps = r["pasos"]
        ok = (len(ps) >= 7 and ps[1]["nivel"] == "SS" and ps[1]["zona"] == "2" and any(x["zona"] == "D" and abs(x["y"] - 1.75) < 0.05 for x in ps)
              and ps[-2]["nivel"] == "SS" and ps[-2]["zona"] == "P" and abs(ps[-2]["y"]) < 0.01 and r["hall"] and ps[-1]["sala"] == "SS-PLAYA")
        check("bajar N1 -> SS caminando (carril norte de la caja de N1, descanso, carril sur, playa)", ok, json.dumps(r, ensure_ascii=False))
        ruta = await pg.evaluate("window.__visor.rutaEscalera('SS', 'bajar')")
        n_boca = g["ncoord"]((ruta[1][0], -ruta[1][1])) if ruta else None
        check("la bajada al sótano arranca entre la escalera que sube (carril sur) y el ascensor de N1 (al norte)",
              n_boca is not None and n_boca > 0 and g["n_puerta_sube"] < 0 and g["n_ascensor"] > n_boca,
              json.dumps({"n_boca": n_boca, "n_puerta_sube": g["n_puerta_sube"], "n_ascensor": g["n_ascensor"]}))
        r = await pg.evaluate(SUBIR, "SS")
        ps = r["pasos"]
        ok = (len(ps) >= 7 and any(x["zona"] == "D" and abs(x["y"] - 1.75) < 0.05 for x in ps) and ps[-2]["nivel"] == "N1"
              and ps[-2]["zona"] == "P" and abs(ps[-2]["y"] - 3.5) < 0.01 and r["hall"] and ps[-1]["sala"] == "N1-HALL")
        check("subir SS -> N1 caminando (carril sur, descanso, carril norte, hall de N1)", ok, json.dumps(r, ensure_ascii=False))
        r = await pg.evaluate(R01)
        check("SS-R01: de la playa a N1 (sólo subida)",
              r["entra"] and r["tramoA"]["sala"] == "SS-R01" and abs(r["rellano"]["y"] - 1.75) < 0.05 and r["arriba"]["nivel"] == "N1",
              json.dumps(r, ensure_ascii=False))

        # Cruce recto de puertas entre recintos planos: un único cambio de recinto (A -> B), sin oscilar.
        casos = casos_puertas()
        res = await pg.evaluate(CRUCE, casos)
        hechos = [x for x in res if not x.get("saltada")]
        oscilan = [x for x in hechos if len(x["salas"]) > 2]
        no_cruza = [x for x in hechos if x["fin"] == x["salas"][0]]
        check(f"puertas: cruce recto sin oscilar ({len(hechos)} probadas, {len(res) - len(hechos)} sin punto de partida caminable)",
              not oscilan, json.dumps(oscilan[:8], ensure_ascii=False))
        for x in no_cruza:
            if x["id"] in PUERTAS_CONOCIDAS:
                print(f"AVISO puerta {x['id']} no se cruza (defecto conocido del dato: {PUERTAS_CONOCIDAS[x['id']]})")
        nuevas = [x for x in no_cruza if x["id"] not in PUERTAS_CONOCIDAS]
        check("puertas: el cruce recto llega al otro recinto (salvo defectos conocidos del dato)", not nuevas,
              json.dumps(nuevas[:8], ensure_ascii=False))

        # S2: la entrada del ascensor mira al oeste (hall de la entrada; en el SS, la playa) y se entra caminando por ahí.
        ea = entradas_ascensor(recintos_actuales())
        esperado = {L: ("SS-PLAYA" if L == "SS" else f"{L}-HALL") for L in NIVELES}
        check("ascensor: una sola entrada por planta, en la cara oeste, hacia el hall (en el SS, la playa)",
              all(len(ea.get(L, [])) == 1 and ea[L][0]["oeste"] and ea[L][0]["hacia"] == esperado[L] for L in NIVELES),
              json.dumps({L: [(x["id"], x["hacia"], "oeste" if x["oeste"] else "otra cara") for x in ea.get(L, [])] for L in NIVELES}, ensure_ascii=False))
        casos_asc = []
        for L in NIVELES:
            if len(ea.get(L, [])) != 1:
                continue
            c = ea[L][0]["centro"]
            casos_asc.append({"nivel": L, "ini": [c[0] - 1.1, -c[1]], "fin": [c[0] + 0.7, -c[1]]})
        res_asc = await pg.evaluate(CRUZA, casos_asc)
        check("ascensor: se entra caminando desde el oeste en cada planta",
              len(res_asc) == len(NIVELES) and all(not x.get("saltado") and x["sala"] == f"{x['nivel']}-ASCENSOR" for x in res_asc),
              json.dumps([{k: x.get(k) for k in ("nivel", "desde", "sala", "saltado")} for x in res_asc], ensure_ascii=False))

        al = await pg.evaluate(ALCANCE)
        for c in al.pop("sin_puerta", []):
            print(f"AVISO recinto {c} sin ninguna puerta (ni en la lámina ni propuesta): no se puede entrar")
        check("acceso: todos los recintos de cada planta se alcanzan caminando desde su hall (en el SS, la playa)",
              all(not v for v in al.values()), json.dumps(al, ensure_ascii=False))

        # S2 (T5): la sala de trabajo de N3 abre al hall como en N2 (N3-P06 une sala e hall; se entra sin pasar por R05).
        pl = {r["codigo"]: r for r in (PLANTA or [])}
        def puerta_de(sala, pid):
            return next((q for q in pl.get(sala, {}).get("puertas", []) if q["id"] == pid), None)
        p06 = puerta_de("N3-SALATRABAJO", "N3-P06")
        c06 = p06["centro_m"] if p06 else [0.0, 0.0]
        r = await pg.evaluate(ENTRAR, {"nivel": "N3", "ini": [c06[0] + 1.0, -c06[1]], "fin": [c06[0] - 1.0, -c06[1]]})
        check("N3: la sala de trabajo abre al hall como en N2 (P06 hacia el hall; del hall a 1 m de la puerta, a la sala, sin pasar por R05)",
              bool(p06) and p06["hacia"] == "N3-HALL" and r.get("salas", [None])[0] == "N3-HALL" and r.get("fin") == "N3-SALATRABAJO"
              and "N3-R05" not in r.get("salas", []),
              json.dumps({"puerta": p06, "recorrido": r}, ensure_ascii=False))
        p16s = puerta_de("N2-SALATRABAJO", "N2-P16")
        p16h = puerta_de("N2-HALL", "N2-P16")
        c16 = p16s["centro_m"] if p16s else [0.0, 0.0]
        r = await pg.evaluate(ENTRAR, {"nivel": "N2", "ini": [c16[0] + 1.0, -c16[1]], "fin": [c16[0] - 1.0, -c16[1]]})
        check("N2 sin cambios: N2-P16 une la sala de trabajo y el hall (y se cruza del hall a la sala)",
              bool(p16s) and p16s["hacia"] == "N2-HALL" and bool(p16h) and p16h["hacia"] == "N2-SALATRABAJO"
              and r.get("salas", [None])[0] == "N2-HALL" and r.get("fin") == "N2-SALATRABAJO",
              json.dumps({"puerta_sala": p16s, "puerta_hall": p16h, "recorrido": r}, ensure_ascii=False))

        # Ascensor: E sube de SS a N4 (teleport simplificado).
        await pg.evaluate("""(() => { const V = window.__visor; const s = V.salaPorCodigo('SS-ASCENSOR');
          const c = s.verts.reduce((a, v) => [a[0] + v[0] / s.verts.length, a[1] + v[1] / s.verts.length], [0, 0]);
          V.teletransportar('SS', c[0], -c[1]); })()""")
        niveles = []
        for _ in range(4):
            await pg.keyboard.press("KeyE")
            await pg.wait_for_timeout(250)
            niveles.append(await pg.evaluate("window.__visor.estado.nivel"))
        check("ascensor: E sube de SS a N4", niveles == ["N1", "N2", "N3", "N4"], str(niveles))

        check("sin errores de página ni de consola", not errores, "; ".join(errores[:5]))
        await nav.close()
    print(f"\n{sum(resultados)}/{len(resultados)} comprobaciones pasan")
    return 0 if all(resultados) else 1


if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))
