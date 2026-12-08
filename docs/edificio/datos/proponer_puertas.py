#!/usr/bin/env python3
"""Propone puertas para los recintos que quedan sin acceso en las láminas OGIU 2024.

Las láminas no dibujan puerta en 10 recintos (verificar.py, informativo b) y dejan
clusters enteros sin camino a la escalera (N3 completo, Secretaría y Direcciones de
N4, SS-R01). Este script NO modifica `recintos.json` (fuente única): escribe
`puertas_propuesta.json`, una propuesta explícita marcada como **Supuesto** que el
visor 3D usa para poder recorrer el edificio.

Reglas (deterministas):

1. El objetivo de cada nivel es la escalera (`<NIVEL>-ESCALERA`), que es la que
   conecta con el resto del edificio. El ascensor también es un objetivo: su puerta
   se propone hacia el hall (vestíbulo del núcleo) y, si no hay muro compartido con
   él, hacia la escalera. Una puerta hacia la escalera se coloca en el descanso de
   piso (junto al acceso de la lámina), nunca a media altura de un tramo.
2. Un recinto necesita puerta si no es de tipo `exterior` y no es alcanzable con las
   puertas de la lámina.
3. La puerta nueva se abre al vecino con mejor puntaje: (a) ya alcanzable desde la
   escalera; (b) de circulación (hall, pasillo, descanso); (c) el muro compartido más
   largo. Se exige un muro compartido de al menos 1.10 m.
4. El ancho sigue el proyecto y el RNE (12 §2.6): 1.20 m en aulas, laboratorios,
   auditorio y salas de reunión; 1.00 m en el resto; 0.90 m en la cabina del
   ascensor (A.120 art. 8 e); 0.80 m en ductos, gabinetes y recintos técnicos.
   Si el muro no alcanza, el ancho se reduce hasta 0.20 m menos que el muro
   compartido, con un mínimo de 0.70 m; si no entra, se prueba otro vecino.
5. El centro de la puerta va en la mitad del tramo de muro compartido, sobre la
   línea media entre las dos aristas (los polígonos de la lámina dejan huecos de
   0.05 a 0.30 m entre recintos vecinos).
6. Se itera hasta que no queden recintos alcanzables por agregar. Lo que no se
   pueda resolver se informa en `sin_acceso` y no se inventa.

Uso (desde la raíz del proyecto):
    python3 docs/edificio/datos/proponer_puertas.py
"""

from __future__ import annotations

import json
import math
import pathlib
from collections import deque

AQUI = pathlib.Path(__file__).resolve().parent
ORIGEN = AQUI / "recintos.json"
SALIDA = AQUI / "puertas_propuesta.json"

TOL_MURO_M = 0.60  # separación máxima entre aristas gemelas (misma pared)
TOL_MURO_TECNICO_M = 0.65  # ductos y gabinetes: el dato deja huecos mayores
MURO_MIN_M = 1.10  # muro compartido mínimo para abrir una puerta
MARGEN_JAMBA_M = 0.20  # a cada lado del vano debe quedar muro
ANCHO_MIN_M = 0.70
CERCA_ACCESO_M = 4.0  # puerta a la escalera: a lo sumo a esta distancia del acceso de piso (descanso)

# Anchos del proyecto y del RNE (docs/edificio/12_normativa_aplicable.md §2.6).
ANCHO_POR_TIPO = {
    "aula": 1.20,
    "laboratorio": 1.20,
    "auditorio": 1.20,
    "sala": 1.00,
    "oficina": 1.00,
    "circulacion": 1.00,
    "nucleo": 0.90,  # cabina de ascensor (A.120 art. 8 e)
    "sshh": 0.80,
    "data_center": 0.90,
    "deposito": 0.80,
    "otro": 0.80,
}
TECNICOS = {"ducto", "gabinete"}
CIRCULACION = {"circulacion"}


def aristas(verts):
    return [(verts[i], verts[(i + 1) % len(verts)]) for i in range(len(verts))]


def unitario(a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    largo = math.hypot(dx, dy) or 1.0
    return (dx / largo, dy / largo), largo


def dist_seg(p, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    l2 = dx * dx + dy * dy
    if not l2:
        return math.hypot(p[0] - a[0], p[1] - a[1])
    t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / l2))
    return math.hypot(p[0] - (a[0] + t * dx), p[1] - (a[1] + t * dy))


def dist_linea(p, a, u):
    """Distancia perpendicular del punto p a la recta que pasa por a con dirección u."""
    return abs((p[0] - a[0]) * u[1] - (p[1] - a[1]) * u[0])


def punto_en_arista(a, b, t):
    u, _ = unitario(a, b)
    return [a[0] + u[0] * t, a[1] + u[1] * t]


def centro_en(a, b, c, d, t):
    """Centro del vano a la altura t del muro: punto medio entre las dos aristas (mitad del hueco)."""
    u, _ = unitario(a, b)
    v, _ = unitario(c, d)
    propio = [a[0] + u[0] * t, a[1] + u[1] * t]
    tv = (propio[0] - c[0]) * v[0] + (propio[1] - c[1]) * v[1]
    vecino = [c[0] + v[0] * tv, c[1] + v[1] * tv]
    return [(propio[0] + vecino[0]) / 2, (propio[1] + vecino[1]) / 2]


def centro_cerca_de(geom, ancla, ancho):
    """Mueve el vano dentro del muro compartido al punto más cercano al acceso de piso (ancla).

    Así la puerta cae en el descanso de la escalera y no a media altura del tramo.
    """
    a, b, c, d = geom["a"], geom["b"], geom["c"], geom["d"]
    lo, hi, u = geom["lo"], geom["hi"], geom["u"]
    t = (ancla[0] - a[0]) * u[0] + (ancla[1] - a[1]) * u[1]
    medio = ancho / 2 + MARGEN_JAMBA_M
    t = max(lo + medio, min(hi - medio, t))
    return centro_en(a, b, c, d, t)


def muro_compartido(a, b, c, d, tol):
    """Devuelve (largo, centro) del tramo de pared común entre las aristas a-b y c-d.

    Las aristas pueden tener largos distintos: se comparan por proyección sobre la
    dirección común y por distancia perpendicular a la línea de la otra arista.
    """
    u, l1 = unitario(a, b)
    v, l2 = unitario(c, d)
    if abs(u[0] * v[1] - u[1] * v[0]) > math.sin(math.radians(8)):
        return None
    # Distancia perpendicular de los extremos de cada arista a la recta de la otra.
    if max(dist_linea(c, a, u), dist_linea(d, a, u)) > tol:
        return None
    if max(dist_linea(a, c, v), dist_linea(b, c, v)) > tol:
        return None
    t0 = (c[0] - a[0]) * u[0] + (c[1] - a[1]) * u[1]
    t1 = (d[0] - a[0]) * u[0] + (d[1] - a[1]) * u[1]
    lo, hi = max(0.0, min(t0, t1)), min(l1, max(t0, t1))
    if hi - lo < MURO_MIN_M:
        return None
    centro = centro_en(a, b, c, d, (lo + hi) / 2)
    return hi - lo, centro, {"a": a, "b": b, "c": c, "d": d, "lo": lo, "hi": hi, "u": u, "v": v}


def vecinos(rec, otros):
    """[(largo, centro, vecino)] de muros compartidos con los otros recintos del nivel."""
    tol = TOL_MURO_TECNICO_M if rec["tipo"] in TECNICOS or rec["area_m2"] < 3.0 else TOL_MURO_M
    salida = []
    for n in otros:
        if n is rec:
            continue
        mejor = None
        for a, b in aristas(rec["vertices"]):
            for c, d in aristas(n["vertices"]):
                m = muro_compartido(a, b, c, d, tol)
                if m and (mejor is None or m[0] > mejor[0]):
                    mejor = m
        if mejor:
            salida.append((mejor[0], mejor[1], n, mejor[2]))
    return salida


def alcanzables(recs, extra):
    """Códigos alcanzables desde la escalera con las puertas de la lámina y las extra."""
    por_codigo = {r["codigo"]: r for r in recs}
    escaleras = [c for c in por_codigo if c.endswith("-ESCALERA")]
    ady = {c: set() for c in por_codigo}
    for r in recs:
        for p in r.get("puertas", []):
            if p["hacia"] in por_codigo:
                ady[r["codigo"]].add(p["hacia"])
    for d in extra:
        if d["desde"] in ady and d["hacia"] in ady:
            ady[d["desde"]].add(d["hacia"])
            ady[d["hacia"]].add(d["desde"])
    vistos = set(escaleras)
    cola = deque(escaleras)
    while cola:
        c = cola.popleft()
        for n in ady[c]:
            if n not in vistos:
                vistos.add(n)
                cola.append(n)
    return vistos


def ancho_para(rec, muro_m):
    ancho = ANCHO_POR_TIPO.get(rec["tipo"], 1.00)
    if rec.get("funcion_inferida") and rec["tipo"] == "otro":
        ancho = 0.80
    ancho = min(ancho, muro_m - MARGEN_JAMBA_M)
    return ancho if ancho >= ANCHO_MIN_M else 0.0


def tiene_puerta(rec, extra):
    if rec.get("puertas"):
        return True
    return any(d["desde"] == rec["codigo"] or d["hacia"] == rec["codigo"] for d in extra)


def main() -> int:
    datos = json.loads(ORIGEN.read_text(encoding="utf-8"))
    recs = datos["recintos"]
    por_nivel = {}
    for r in recs:
        por_nivel.setdefault(r["nivel"], []).append(r)

    propuestas = []
    sin_acceso = []
    for nivel, rs in por_nivel.items():
        extra = []
        # Acceso de piso de la escalera: puerta al HALL (o la primera puerta de la lámina).
        escalera = next((r for r in rs if r["codigo"] == f"{nivel}-ESCALERA"), None)
        ancla = None
        if escalera and escalera.get("puertas"):
            pd = next((p for p in escalera["puertas"] if p["hacia"] == f"{nivel}-HALL"), escalera["puertas"][0])
            ancla = pd["centro_m"]
        pendientes = [r for r in rs if r["tipo"] != "exterior"]
        # Una puerta por iteración: cada una cambia la alcanzabilidad del nivel.
        while True:
            ok = alcanzables(rs, extra)
            faltan = [r for r in pendientes if r["codigo"] not in ok or not tiene_puerta(r, extra)]
            # Primero los recintos sin ninguna puerta; después los inalcanzables.
            faltan.sort(key=lambda r: (0 if not tiene_puerta(r, extra) else 1, -r["area_m2"]))
            if not faltan:
                break
            resuelto = False
            for rec in faltan:
                candidatos = []
                for muro_m, centro, n, geom in vecinos(rec, rs):
                    if n["tipo"] == "exterior" or n["codigo"] not in ok:
                        continue
                    ancho = ancho_para(rec, muro_m)
                    if not ancho:
                        continue
                    # Puerta a la escalera: sólo en el descanso de piso (junto al acceso), no a media altura
                    # de un tramo: una puerta sobre el tramo no es practicable.
                    en_escalera = rec["codigo"].endswith("-ESCALERA") or n["codigo"].endswith("-ESCALERA")
                    if en_escalera:
                        if not ancla:
                            continue
                        centro = centro_cerca_de(geom, ancla, ancho)
                        if math.dist(centro, ancla) > CERCA_ACCESO_M:
                            continue
                    score = (200 if n["tipo"] in CIRCULACION else 0) + muro_m
                    # El ascensor abre al hall (vestíbulo del núcleo), no a una rampa; a la escalera sólo si no hay hall.
                    if rec["codigo"].endswith("-ASCENSOR") and n["codigo"].endswith("-HALL"):
                        score += 400
                    candidatos.append((score, muro_m, centro, n, ancho))
                if not candidatos:
                    continue
                candidatos.sort(key=lambda c: -c[0])
                _, muro_m, centro, n, ancho = candidatos[0]
                num = sum(1 for d in extra if d["nivel"] == nivel) + 1
                extra.append({
                    "id": f"{nivel}-PROP-{num:02d}",
                    "nivel": nivel,
                    "desde": rec["codigo"],
                    "hacia": n["codigo"],
                    "ancho_m": round(ancho, 2),
                    "tipo": "propuesta",
                    "hojas": 1,
                    "centro_m": [round(centro[0], 2), round(centro[1], 2)],
                    "muro_compartido_m": round(muro_m, 2),
                    "motivo": (
                        "el recinto no tiene puerta en la lámina"
                        if not rec.get("puertas")
                        else "el recinto no tiene camino de puertas a la escalera del nivel"
                    ),
                })
                propuestas.append(extra[-1])
                resuelto = True
                break
            if not resuelto:
                break
        ok = alcanzables(rs, extra)
        for r in pendientes:
            if r["codigo"] not in ok:
                sin_acceso.append({"nivel": nivel, "codigo": r["codigo"], "area_m2": r["area_m2"],
                                   "motivo": "sin muro compartido con un recinto alcanzable"})
            elif not tiene_puerta(r, extra):
                sin_acceso.append({"nivel": nivel, "codigo": r["codigo"], "area_m2": r["area_m2"],
                                   "motivo": "alcanzable sólo por un ámbito abierto (sin puerta)"})

    salida = {
        "schema_version": 1,
        "nota": (
            "PROPUESTA derivada de recintos.json para poder recorrer el edificio en el visor. "
            "No reemplaza la fuente única: las puertas de la lámina manda. Cada entrada es un "
            "Supuesto de acceso con su regla y su motivo; se revisa en sitio (08 P-27)."
        ),
        "fecha": "2026-11-18",
        "origen": "recintos.json",
        "reglas": {
            "objetivo": "escalera y ascensor del mismo nivel",
            "prioridad_vecino": "recinto ya alcanzable; tipo circulación; muro compartido más largo",
            "puerta_a_escalera": "sólo en el descanso de piso, con el vano desplazado hacia el acceso de la lámina",
            "ascensor": "abre al hall; a la escalera sólo si no hay muro compartido con el hall",
            "muro_minimo_m": MURO_MIN_M,
            "margen_jamba_m": MARGEN_JAMBA_M,
            "ancho_minimo_m": ANCHO_MIN_M,
            "anchos_m": ANCHO_POR_TIPO,
            "tolerancia_muro_m": {"normal": TOL_MURO_M, "tecnico": TOL_MURO_TECNICO_M},
        },
        "total": len(propuestas),
        "resumen": {
            nivel: {
                "propuestas": sum(1 for d in propuestas if d["nivel"] == nivel),
                "alcanzables_lamina": len(alcanzables(por_nivel[nivel], [])),
                "alcanzables_con_propuesta": len(alcanzables(por_nivel[nivel], [d for d in propuestas if d["nivel"] == nivel])),
                "recintos": len([r for r in por_nivel[nivel] if r["tipo"] != "exterior"]),
            }
            for nivel in por_nivel
        },
        "sin_acceso": sin_acceso,
        "puertas": propuestas,
    }
    SALIDA.write_text(json.dumps(salida, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"OK: {SALIDA} ({len(propuestas)} puertas propuestas)")
    for nivel, res in salida["resumen"].items():
        print(f"  {nivel}: {res['alcanzables_lamina']}/{res['recintos']} alcanzables en lámina"
              f" -> {res['alcanzables_con_propuesta']}/{res['recintos']} con propuesta"
              f" ({res['propuestas']} puertas nuevas)")
    if sin_acceso:
        print("  SIN ACCESO:", ", ".join(f"{s['nivel']}-{s['codigo']}" for s in sin_acceso))
    else:
        print("  Todos los recintos interiores quedan alcanzables.")
    return 0


def _necesita_puerta(rec):
    return not rec.get("puertas")


if __name__ == "__main__":
    raise SystemExit(main())
