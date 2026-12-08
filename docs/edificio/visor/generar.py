#!/usr/bin/env python3
"""Genera visor_pabellon.html: incrusta los datos de docs/edificio/datos/ en la
plantilla three.js. Sin dependencias fuera de la biblioteca estándar.

Incluye:
- `recintos.json` completo (área, aforo, tipo, confianza, notas, función inferida,
  puertas) más medidas derivadas por recinto: centro del polígono, caja en ejes del
  edificio y perímetro.
- `niveles` con escala, incertidumbre, caja, rótulos leídos y dudas de cada lámina.
- `puertas_propuesta.json` (Supuesto): puertas agregadas por `proponer_puertas.py`
  para que todo recinto tenga acceso. Se marcan con `supuesto: true` y `origen`.

Uso (desde la raíz del proyecto):
    python3 docs/edificio/datos/proponer_puertas.py   # si cambian las puertas
    python3 docs/edificio/visor/generar.py
"""
import json
import math
import pathlib

AQUI = pathlib.Path(__file__).resolve().parent
DATOS = AQUI.parent / "datos"
ORIGEN = DATOS / "recintos.json"
PROPUESTA = DATOS / "puertas_propuesta.json"
PLANTILLA = AQUI / "plantilla.html"
SALIDA = AQUI / "visor_pabellon.html"

# Ejes del edificio (marco de planos_2024): giro del norte medio.
GIRO_EJES_DEG = 10.4


def area(verts):
    s = 0.0
    for i, (x, y) in enumerate(verts):
        x2, y2 = verts[(i + 1) % len(verts)]
        s += x * y2 - x2 * y
    return abs(s) / 2


def centro(verts):
    """Centroide del polígono (no del rectángulo envolvente)."""
    a = 0.0
    cx = cy = 0.0
    for i, (x, y) in enumerate(verts):
        x2, y2 = verts[(i + 1) % len(verts)]
        f = x * y2 - x2 * y
        a += f
        cx += (x + x2) * f
        cy += (y + y2) * f
    if abs(a) < 1e-9:
        return [sum(v[0] for v in verts) / len(verts), sum(v[1] for v in verts) / len(verts)]
    a *= 0.5
    return [cx / (6 * a), cy / (6 * a)]


def caja_ejes(verts, grados=GIRO_EJES_DEG):
    """Ancho × largo del rectángulo envolvente en ejes del edificio (m)."""
    r = math.radians(-grados)
    c, s = math.cos(r), math.sin(r)
    xs = [x * c - y * s for x, y in verts]
    ys = [x * s + y * c for x, y in verts]
    return [round(max(xs) - min(xs), 2), round(max(ys) - min(ys), 2)]


def perimetro(verts):
    return round(sum(math.hypot(verts[(i + 1) % len(verts)][0] - v[0],
                                verts[(i + 1) % len(verts)][1] - v[1])
                     for i, v in enumerate(verts)), 2)


def main() -> int:
    d = json.loads(ORIGEN.read_text(encoding="utf-8"))
    propuesta = json.loads(PROPUESTA.read_text(encoding="utf-8")) if PROPUESTA.exists() else None

    recintos = []
    for r in d["recintos"]:
        item = {k: r.get(k) for k in (
            "codigo", "nivel", "npt_m", "nombre_lamina", "tipo", "vertices",
            "area_m2", "area_lamina_m2", "aforo_lamina", "confianza", "notas",
            "funcion_inferida", "fuente")}
        item["puertas"] = [
            {k: p.get(k) for k in ("id", "hacia", "ancho_m", "tipo", "hojas", "centro_m")}
            for p in (r.get("puertas") or [])
        ]
        item["centro_m"] = [round(v, 2) for v in centro(r["vertices"])]
        item["caja_m"] = caja_ejes(r["vertices"])
        item["perimetro_m"] = perimetro(r["vertices"])
        recintos.append(item)

    # Puertas propuestas (Supuesto): se agregan a los dos recintos que comunican.
    por_codigo = {r["codigo"]: r for r in recintos}
    agregadas = 0
    if propuesta:
        for p in propuesta.get("puertas", []):
            a, b = por_codigo.get(p["desde"]), por_codigo.get(p["hacia"])
            if not a or not b:
                continue
            base = {
                "id": p["id"], "ancho_m": p["ancho_m"], "tipo": "propuesta", "hojas": 1,
                "centro_m": p["centro_m"], "supuesto": True,
                "motivo": p.get("motivo"), "muro_compartido_m": p.get("muro_compartido_m"),
            }
            a["puertas"].append({**base, "hacia": b["codigo"]})
            b["puertas"].append({**base, "hacia": a["codigo"]})
            agregadas += 1

    niveles = {}
    for code, n in d["niveles"].items():
        item = {k: n.get(k) for k in (
            "nombre", "npt_m", "contorno", "contorno_area_m2", "contorno_caja_m",
            "contorno_caja_ejes_edificio_m", "nucleo", "exteriores", "espesor_muro_m",
            "escala_m_px", "incertidumbre_pct", "lamina", "foto", "fuente",
            "pendientes", "rotulos_leidos", "dudas_lamina")}
        niveles[code] = item

    datos = {
        "recintos": recintos,
        "niveles": niveles,
        "marco": d.get("marco"),
        "factor_escala_correccion": d.get("factor_escala_correccion"),
        "factor_escala_explicacion": d.get("factor_escala_explicacion"),
        "puertas_propuesta": {
            "nota": propuesta.get("nota") if propuesta else None,
            "fecha": propuesta.get("fecha") if propuesta else None,
            "reglas": propuesta.get("reglas") if propuesta else None,
            "resumen": propuesta.get("resumen") if propuesta else None,
            "sin_acceso": propuesta.get("sin_acceso") if propuesta else [],
            "total": propuesta.get("total") if propuesta else 0,
            "agregadas": agregadas,
        },
    }
    # Evita que el JSON cierre el <script> por accidente.
    payload = json.dumps(datos, ensure_ascii=False).replace("</", "<\\/")
    html = PLANTILLA.read_text(encoding="utf-8").replace("__DATA__", payload, 1)
    SALIDA.write_text(html, encoding="utf-8")
    print(f"OK: {SALIDA} ({len(datos['recintos'])} recintos, {len(datos['niveles'])} niveles, "
          f"{agregadas} puertas propuestas)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
