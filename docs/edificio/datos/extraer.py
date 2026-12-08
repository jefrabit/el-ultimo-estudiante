#!/usr/bin/env python3
"""Regenera recintos.json (schema 2) y huella.json desde planos_2024/.

Fuente única de la distribución interior desde 2026-11-13: las láminas OGIU de junio
de 2024, rectificadas en el marco planos_2024 (ver planos_2024/README.md).

Lee en cada ejecución: ss.json, n1.json, n2.json, n3.json, n4.json, marco.json y
huella_satelite.json. Escribe recintos.json, huella.json y el bloque de tablas entre
<!-- TABLAS:INICIO --> y <!-- TABLAS:FIN --> de docs/edificio/15_distribucion_planos_2024.md.
Idempotente: regenerar sin cambios produce bytes idénticos. Solo biblioteca estándar.
No modifica planos_2024/*.json ni los digitalizar_*.py.

Uso (desde la raíz del proyecto):
    PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/extraer.py

Código de salida: 0 correcto; 2 si falta un archivo o un campo obligatorio.
"""
import json
import math
import re
import sys
from pathlib import Path

DATOS = Path(__file__).resolve().parent
EDIFICIO = DATOS.parent
PLANOS = DATOS / "planos_2024"
DOC15 = EDIFICIO / "15_distribucion_planos_2024.md"
INICIO = "<!-- TABLAS:INICIO -->"
FIN = "<!-- TABLAS:FIN -->"

# Factor de corrección de escala. 1.0 = escala por lámina tal como se midió.
# Si una medida de campo (P-02) da otra escala, cambiar aquí y regenerar: las
# coordenadas se multiplican por el factor y las áreas por su cuadrado.
FACTOR_ESCALA_CORRECCION = 1.0
EXPLICACION_FACTOR = (
    "1.0 = escala de cada lámina tal como se calibró (huella de escalera supuesta de 0.29 m; "
    "incertidumbre por lectura ±3.5–3.9 %). No está validada en campo: la escala absoluta queda "
    "sin calibrar hasta medir al menos una dimensión larga (P-02). Si una medida indica otra escala, "
    "cambiar FACTOR_ESCALA_CORRECCION en extraer.py y regenerar: las coordenadas se multiplican por "
    "el factor y las áreas por su cuadrado."
)

NIVELES = [
    ("SS", "ss.json", "Semisótano"),
    ("N1", "n1.json", "Primer nivel"),
    ("N2", "n2.json", "Segundo nivel"),
    ("N3", "n3.json", "Tercer nivel"),
    ("N4", "n4.json", "Cuarto nivel"),
]
LAMINA_RE = re.compile(r"lámina (\d+)")
FOTO_RE = re.compile(r"(\w+?)(?:_rect)?\.(?:jpg|png)\b")
RAMPA_RE = re.compile(r"RAMPA\s*(\d+)\s*%")


def fallo(msg):
    print(f"ERROR extraer.py: {msg}", file=sys.stderr)
    sys.exit(2)


def leer_json(ruta):
    try:
        return json.loads(ruta.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as e:
        fallo(f"no se pudo leer {ruta.name}: {e}")


def escribir_json(ruta, obj):
    ruta.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def area_firmada(p):
    n = len(p)
    return sum(p[i][0] * p[(i + 1) % n][1] - p[(i + 1) % n][0] * p[i][1] for i in range(n)) / 2.0


def orientar(p):
    """Vértices en sentido antihorario; devuelve (puntos, si hubo que invertirlos)."""
    pts = [[float(x), float(y)] for x, y in p]
    if area_firmada(pts) < 0:
        return pts[::-1], True
    return pts, False


def escalar(p, f):
    if f == 1.0:
        return p
    return [[round(x * f, 6), round(y * f, 6)] for x, y in p]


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
    return [round(cx / (6 * a), 4), round(cy / (6 * a), 4)]


def caja(p):
    xs = [v[0] for v in p]
    ys = [v[1] for v in p]
    return [round(max(xs) - min(xs), 2), round(max(ys) - min(ys), 2)]


def caja_ejes_edificio(p, grados):
    """Caja envolvente tras girar -grados: ejes del edificio (norte del marco vs. muros)."""
    t = math.radians(grados)
    c, s = math.cos(t), math.sin(t)
    return caja([[x * c + y * s, -x * s + y * c] for x, y in p])


def puerta(p, archivo):
    for k in ("id", "hacia", "ancho_m"):
        if k not in p:
            fallo(f"{archivo}: puerta sin '{k}': {p}")
    return {
        "id": p["id"],
        "hacia": p["hacia"],
        "ancho_m": p["ancho_m"],
        "tipo": p.get("tipo"),
        "hojas": p.get("hojas"),
        "centro_m": p.get("centro"),
    }


def construir():
    marco = leer_json(PLANOS / "marco.json")
    theta = marco["marco"]["norte_medio_deg"]
    f = FACTOR_ESCALA_CORRECCION
    recintos, niveles = [], {}
    for codigo, archivo, nombre in NIVELES:
        d = leer_json(PLANOS / archivo)
        for k in ("nivel", "npt", "fuente", "contorno", "recintos"):
            if k not in d:
                fallo(f"{archivo}: falta el campo '{k}'")
        if d["nivel"] != codigo:
            fallo(f"{archivo}: nivel '{d['nivel']}' distinto de {codigo}")
        m_lam = LAMINA_RE.search(d["fuente"])
        m_foto = FOTO_RE.search(d["fuente"])
        if not (m_lam and m_foto):
            fallo(f"{archivo}: 'fuente' no permite leer lámina y foto")
        lamina = int(m_lam.group(1))
        foto = m_foto.group(1) + ".jpg"
        fuente = f"lámina {lamina}, {foto}, OGIU jun-2024"
        if isinstance(d.get("transform"), list):
            transform, t_fuente = d["transform"], f"{archivo}: transform"
        else:
            transform = marco["niveles"][codigo]["homografia_rect_px_a_marco_m"]
            t_fuente = f"marco.json: homografia_rect_px_a_marco_m ({archivo} la refiere como texto)"

        reorientados = []
        contorno, rev = orientar(d["contorno"])
        if rev:
            reorientados.append("contorno")
        contorno = escalar(contorno, f)

        recs = []
        for r in d["recintos"]:
            for k in ("codigo", "tipo", "vertices"):
                if k not in r:
                    fallo(f"{archivo}: recinto sin '{k}'")
            v, rev = orientar(r["vertices"])
            if rev:
                reorientados.append(r["codigo"])
            v = escalar(v, f)
            rec = {
                "codigo": r["codigo"],
                "nivel": codigo,
                "npt_m": d["npt"],
                "nombre_lamina": r.get("nombre_lamina"),
                "tipo": r["tipo"],
                "vertices": v,
                "area_m2": round(abs(area_firmada(v)), 2),
                "area_lamina_m2": r.get("area_m2"),
                "aforo_lamina": r.get("aforo_lamina"),
                "puertas": [puerta(p, archivo) for p in r.get("puertas", [])],
                "confianza": r.get("confianza"),
                "notas": r.get("notas", ""),
                "fuente": fuente,
            }
            if "funcion_inferida" in r:
                rec["funcion_inferida"] = r["funcion_inferida"]
            recs.append(rec)

        exteriores = []
        for e in d.get("exteriores", []):
            if "codigo" not in e or "vertices" not in e:
                fallo(f"{archivo}: exterior sin 'codigo' o 'vertices'")
            ev, rev = orientar(e["vertices"])
            if rev:
                reorientados.append(e["codigo"])
            ev = escalar(ev, f)
            exteriores.append({
                "codigo": e["codigo"],
                "nombre_lamina": e.get("nombre_lamina"),
                "tipo": e.get("tipo"),
                "vertices": ev,
                "area_m2": round(abs(area_firmada(ev)), 2),
                "pendiente_rotulada_pct": e.get("pendiente_rotulada_pct"),
                "notas": e.get("notas", ""),
            })

        pendientes = [
            {"codigo": e["codigo"], "pendiente_pct": e["pendiente_rotulada_pct"], "origen": "exterior"}
            for e in exteriores if e["pendiente_rotulada_pct"] is not None
        ]
        for rec in recs:
            m = RAMPA_RE.search(rec["nombre_lamina"] or "")
            if m:
                pendientes.append({"codigo": rec["codigo"], "pendiente_pct": int(m.group(1)),
                                   "origen": "recinto (rótulo)"})

        nucleo = {}
        for rec in recs:
            if rec["codigo"].endswith("-ASCENSOR"):
                nucleo["ascensor_centro_m"] = centroide(rec["vertices"])
            if rec["codigo"].endswith("-ESCALERA"):
                nucleo["escalera_centro_m"] = centroide(rec["vertices"])

        niveles[codigo] = {
            "nombre": nombre,
            "lamina": lamina,
            "foto": foto,
            "fuente": d["fuente"],
            "npt_m": d["npt"],
            "escala_m_px": round(d.get("escala_m_px", 0) * f, 8),
            "incertidumbre_pct": d.get("incertidumbre_pct"),
            "transform": transform,
            "transform_fuente": t_fuente,
            "contorno": contorno,
            "contorno_area_m2": round(abs(area_firmada(contorno)), 2),
            "contorno_caja_m": caja(contorno),
            "contorno_caja_ejes_edificio_m": caja_ejes_edificio(contorno, theta),
            "espesor_muro_m": d.get("espesor_muro", {}),
            "n_recintos": len(recs),
            "nucleo": nucleo,
            "exteriores": exteriores,
            "pendientes": pendientes,
            "rotulos_leidos": d.get("rotulos_leidos", []),
            "dudas_lamina": d.get("pendientes", []),
            "reorientados_antihorario": reorientados,
        }
        recintos.extend(recs)

    marco_b = {
        "nombre": marco.get("marco_adoptado", "planos_2024"),
        "descripcion": ("Marco común de las cinco láminas: origen en la esquina SO de la caja de "
                        "referencia del semisótano; +x Este, +y Norte; metros. Rectificación por "
                        "similaridad (rotación media de los cuatro muros) y escala por lámina."),
        "origen": marco["marco"]["origen"],
        "ejes": {"x": marco["marco"]["x"], "y": marco["marco"]["y"]},
        "unidades": marco["marco"]["unidades"],
        "norte_medio_deg": theta,
        "norte_dispersion_deg": marco["marco"]["norte_dispersion_deg"],
        "norte_por_nivel_deg": {k: v["norte_deg"] for k, v in marco["niveles"].items()},
        "ejes_edificio_rotacion_deg": theta,
        "ancla_nucleo": ("centro del ascensor (SS, N2–N4); N1 no tiene ascensor y se ancla por "
                         "su esquina SO (provisional)"),
        "residuo_ascensor_m": {k: v["rms_m"] for k, v in marco["alineacion_nucleo"]["residuos_ascensor"].items()},
        "contraste_03": {
            "referencia": "huella_satelite.json",
            "umbral_rms_m": marco["contorno_vs_huella"]["umbral_rms_m"],
            "rms_ajustado_m": {k: round(v["ajustado"]["rms"], 2)
                               for k, v in marco["contorno_vs_huella"]["ajustes"].items()},
            "decision": "marco propio; el polígono de 03 no coincide (RMS > umbral)",
        },
        "fuente": "planos_2024/marco.json",
    }
    return recintos, niveles, marco_b


def celda(x):
    return str(x).replace("|", "/")


def nombre_mostrado(r):
    if r["nombre_lamina"]:
        return r["nombre_lamina"]
    if r.get("funcion_inferida"):
        return f"(sin rótulo) {r['funcion_inferida']}"
    return "(sin rótulo)"


def bloque_tablas(niveles, recintos):
    L = []
    for codigo, _, nombre in NIVELES:
        n = niveles[codigo]
        esp = n["espesor_muro_m"]
        cj = n["contorno_caja_ejes_edificio_m"]
        L.append(f"### {nombre} ({codigo})")
        L.append("")
        L.append(f"- Lámina {n['lamina']:02d} · NPT {n['npt_m']:.2f} m · {n['n_recintos']} recintos")
        L.append(f"- Contorno: {n['contorno_area_m2']:.2f} m² · caja en ejes del edificio "
                 f"{cj[0]:.2f} × {cj[1]:.2f} m · muro exterior {esp.get('exterior')} m, "
                 f"interior {esp.get('interior')} m")
        L.append(f"- Escala {n['escala_m_px']:.5f} m/px (incertidumbre ±{n['incertidumbre_pct']} %)")
        L.append("")
        L.append("| Código | Nombre en lámina | Tipo | Área (m²) | Aforo lámina | Puertas (hacia, ancho) | Confianza (nombre / geometría) |")
        L.append("|---|---|---|---:|---:|---|---|")
        for r in (x for x in recintos if x["nivel"] == codigo):
            puertas = "; ".join(f"{p['hacia']} ({p['ancho_m']:.2f} m)" for p in r["puertas"]) or "—"
            c = r["confianza"] or {}
            conf = f"{c.get('nombre', '—')} / {c.get('geometria', '—')}"
            aforo = r["aforo_lamina"] if r["aforo_lamina"] is not None else "—"
            L.append(f"| {celda(r['codigo'])} | {celda(nombre_mostrado(r))} | {celda(r['tipo'])} | "
                     f"{r['area_m2']:.2f} | {aforo} | {celda(puertas)} | {celda(conf)} |")
        L.append("")
        if n["exteriores"]:
            L.append("Exteriores de la lámina (fuera de la tabla de recintos):")
            L.append("")
            L.append("| Código | Rótulo | Tipo | Área (m²) | Pendiente rotulada |")
            L.append("|---|---|---|---:|---:|")
            for e in n["exteriores"]:
                pend = f"{e['pendiente_rotulada_pct']} %" if e["pendiente_rotulada_pct"] is not None else "—"
                L.append(f"| {celda(e['codigo'])} | {celda(e['nombre_lamina'] or '(sin rótulo)')} | "
                         f"{celda(e['tipo'])} | {e['area_m2']:.2f} | {pend} |")
            L.append("")
        if n["pendientes"]:
            L.append("Pendientes de rampa:")
            L.append("")
            for p in n["pendientes"]:
                L.append(f"- {p['codigo']}: {p['pendiente_pct']} % ({p['origen']})")
            L.append("")
    return "\n".join(L).rstrip() + "\n"


def actualizar_doc15(bloque):
    if not DOC15.exists():
        fallo(f"no existe {DOC15.name}")
    texto = DOC15.read_text(encoding="utf-8")
    if texto.count(INICIO) != 1 or texto.count(FIN) != 1:
        fallo(f"{DOC15.name}: se esperan un marcador {INICIO} y uno {FIN}")
    i = texto.index(INICIO) + len(INICIO)
    j = texto.index(FIN)
    if j < i:
        fallo(f"{DOC15.name}: los marcadores están en orden inverso")
    nuevo = texto[:i] + "\n\n" + bloque + "\n" + texto[j:]
    if nuevo != texto:
        DOC15.write_text(nuevo, encoding="utf-8")


def main():
    recintos, niveles, marco_b = construir()
    f = FACTOR_ESCALA_CORRECCION
    sat = leer_json(DATOS / "huella_satelite.json")

    rec_doc = {
        "schema_version": 2,
        "nota": ("DERIVADO de planos_2024/{ss,n1,n2,n3,n4}.json (láminas OGIU jun-2024, marco "
                 "planos_2024). Fuente única de la distribución desde 2026-11-13 (doc 15). Regenerar "
                 "con extraer.py. La propuesta 05/11 anterior queda en recintos_propuesta_2026-11.json "
                 "(histórico, no se regenera)."),
        "marco": marco_b,
        "factor_escala_correccion": f,
        "factor_escala_explicacion": EXPLICACION_FACTOR,
        "total": len(recintos),
        "niveles": niveles,
        "recintos": recintos,
    }
    huella = {
        "schema_version": 2,
        "nombre": "Contornos por nivel (planos 2024)",
        "fuente": ("planos_2024/{ss,n1,n2,n3,n4}.json, campo 'contorno' de cada nivel (caja de los "
                   "cuatro muros principales; aproximado, sin entrantes ni rampas)"),
        "marco": "planos_2024 (ver recintos.json → marco)",
        "unidades": "m",
        "factor_escala_correccion": f,
        "niveles": {
            c: {
                "npt_m": niveles[c]["npt_m"],
                "vertices": niveles[c]["contorno"],
                "area_m2": niveles[c]["contorno_area_m2"],
                "caja_m": niveles[c]["contorno_caja_m"],
                "caja_ejes_edificio_m": niveles[c]["contorno_caja_ejes_edificio_m"],
            } for c, _, _ in NIVELES
        },
        "referencia_satelital": {
            "archivo": "huella_satelite.json",
            "descripcion": ("Polígono de 20 vértices de 03 §2 (medido en imagen satelital) con su propio "
                            "marco (SO de la caja envolvente). Contraste informativo en verificar.py."),
            "area_m2": sat.get("area_esperada_m2"),
            "caja_m": sat.get("caja_m"),
        },
    }
    escribir_json(DATOS / "recintos.json", rec_doc)
    escribir_json(DATOS / "huella.json", huella)
    actualizar_doc15(bloque_tablas(niveles, recintos))

    print(f"escrito: recintos.json (schema 2): {len(recintos)} recintos")
    print(f"escrito: huella.json (contornos por nivel)")
    print(f"actualizado: 15_distribucion_planos_2024.md (bloque TABLAS)")
    for c, _, _ in NIVELES:
        reo = niveles[c]["reorientados_antihorario"]
        print(f"  {c}: {niveles[c]['n_recintos']} recintos · contorno {niveles[c]['contorno_area_m2']:.2f} m² · "
              f"reorientados a antihorario: {len(reo)}")
    print(f"factor_escala_correccion: {f}")


if __name__ == "__main__":
    main()
