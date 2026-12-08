#!/usr/bin/env python3
"""Rectificación y marco común de las 5 plantas de las láminas OGIU 2024.

Subcomandos:
  detectar    Refina las 4 líneas de muro de cada lámina (LSD sobre las guías
              visuales de rectificacion.json) y calcula las esquinas subpíxel.
  rectificar  Calcula la homografía desde las esquinas guardadas, genera
              <foto>_rect.png y guarda la homografía en rectificacion.json.
  medir       Usa mediciones.json para escala por nivel (huellas de escalera),
              norte, marco común anclado en el ascensor, residuos entre niveles
              y ajuste del contorno a huella.json. Escribe marco.json.
  grilla      Genera <foto>_grilla.png (contorno, núcleo y grilla de 1 m).
  todo        rectificar + medir + grilla.

Uso: python3 docs/edificio/datos/planos_2024/rectificar.py todo
Requiere: Python 3, OpenCV, NumPy. No instala nada ni usa red.
"""
import json
import sys
from pathlib import Path

import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]  # docs/edificio/datos/planos_2024 -> raíz del proyecto
FOTOS = ROOT / "referencias_pabellon_una" / "planos_2024"
RECT = FOTOS / "rectificadas"
RECTIF_JSON = HERE / "rectificacion.json"
MEDICIONES_JSON = HERE / "mediciones.json"
MARCO_JSON = HERE / "marco.json"
HUELLA_JSON = ROOT / "docs" / "edificio" / "datos" / "huella.json"

# Niveles en el orden del edificio. Clave -> nombre de la foto (sin .jpg).
NIVELES = [
    ("SS", "mapaSotano"),
    ("N1", "mapaPrimerNivel"),
    ("N2", "mapaSegundoNivel"),
    ("N3", "mapaTercerNivel"),
    ("N4", "mapaCuartoNivel"),
]
LINEAS = ["top", "bottom", "left", "right"]
CORNERS = ["TL", "TR", "BR", "BL"]


def cargar_json(path):
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def guardar_json(path, data):
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=2)
        fh.write("\n")


def leer_foto(nombre):
    img = cv2.imread(str(FOTOS / (nombre + ".jpg")))
    if img is None:
        raise SystemExit("no se pudo leer la foto " + nombre)
    return img


# ----------------------------------------------------------------- detección

def recta_de_puntos(pts, pesos):
    """Recta total least squares: (a, b, c) con a²+b²=1 y a·x+b·y+c=0."""
    pts = np.asarray(pts, float)
    w = np.asarray(pesos, float)
    c = (pts * w[:, None]).sum(0) / w.sum()
    X = (pts - c) * np.sqrt(w)[:, None]
    _, _, vt = np.linalg.svd(X, full_matrices=False)
    a, b = vt[-1]
    return np.array([a, b, -(a * c[0] + b * c[1])]), c


def interseccion(l1, l2):
    p = np.cross(l1, l2)
    return p[:2] / p[2]


def angulo_recta(l):
    """Ángulo de la dirección de la recta a·x+b·y+c=0, en grados mod 180."""
    return np.degrees(np.arctan2(l[0], -l[1])) % 180.0


def refinar_linea(segs, guia, banda=25.0, tol_ang=3.0, min_long=40.0):
    """Ajusta una recta a los segmentos LSD cercanos a la guía (P, Q).

    Devuelve (recta, centroide, n_segmentos).
    """
    P, Q = np.asarray(guia[0], float), np.asarray(guia[1], float)
    d = (Q - P) / np.linalg.norm(Q - P)
    n = np.array([-d[1], d[0]])
    ang_g = angulo_recta(np.array([n[0], n[1], 0.0]))
    pts, pesos = [], []
    for x1, y1, x2, y2 in segs:
        L = np.hypot(x2 - x1, y2 - y1)
        if L < min_long:
            continue
        ang = np.degrees(np.arctan2(y2 - y1, x2 - x1)) % 180.0
        dif = abs(((ang - ang_g) + 90) % 180 - 90)
        if dif > tol_ang:
            continue
        e1 = np.array([x1, y1]) - P
        e2 = np.array([x2, y2]) - P
        if abs(e1 @ n) > banda or abs(e2 @ n) > banda:
            continue
        t1, t2 = e1 @ d, e2 @ d
        if max(t1, t2) < -banda or min(t1, t2) > np.linalg.norm(Q - P) + banda:
            continue
        pts += [[x1, y1], [x2, y2]]
        pesos += [L, L]
    if len(pts) < 4:
        raise SystemExit("LSD: muy pocos segmentos cerca de la guía %s" % (guia,))
    line, cent = recta_de_puntos(pts, pesos)
    return line, cent, len(pts) // 2


def rectangulo_desde_lineas(lineas, cents):
    """Marco rectangular con una sola rotación θ (media de los 4 lados).

    Cada lado se ubica por el centroide de sus segmentos; así no se extrapola
    un lado corto. Devuelve (esquinas TL,TR,BR,BL en px originales, θ en grados).
    """
    th_h = [angulo_recta(lineas[k]) for k in ("top", "bottom")]
    th_v = [(angulo_recta(lineas[k]) - 90.0) % 180.0 for k in ("left", "right")]

    def dif(a, b):
        return ((a - b + 90) % 180) - 90

    base = th_h[0]
    th = base + 0.25 * (dif(th_h[1], base) + dif(th_v[0], base) + dif(th_v[1], base))
    t = np.radians(th)
    d_h = np.array([np.cos(t), np.sin(t)])     # dirección horizontal del marco
    d_v = np.array([-np.sin(t), np.cos(t)])    # dirección vertical del marco
    rects = {}
    for k in ("top", "bottom"):
        rects[k] = np.array([d_v[0], d_v[1], -(d_v @ cents[k])])
    for k in ("left", "right"):
        rects[k] = np.array([d_h[0], d_h[1], -(d_h @ cents[k])])
    top, bot, left, right = (rects[k] for k in LINEAS)
    esq = np.array([
        interseccion(top, left),
        interseccion(top, right),
        interseccion(bot, right),
        interseccion(bot, left),
    ])
    return esq, float(th % 180.0)


def homografia_desde_esquinas(esq):
    """Lleva las esquinas (TL, TR, BR, BL) a un rectángulo de lados medios."""
    TL, TR, BR, BL = esq
    W = 0.5 * (np.linalg.norm(TR - TL) + np.linalg.norm(BR - BL))
    Hh = 0.5 * (np.linalg.norm(BL - TL) + np.linalg.norm(BR - TR))
    dst = np.array([[0, 0], [W, 0], [W, Hh], [0, Hh]], np.float32)
    H = cv2.getPerspectiveTransform(esq.astype(np.float32), dst)
    return H, W, Hh


def angulos_lados(esq):
    """Inclinación de cada lado respecto de la horizontal/vertical (grados)."""
    TL, TR, BR, BL = esq
    res = {}
    for nombre, a, b in [("top", TL, TR), ("bottom", BL, BR),
                         ("left", TL, BL), ("right", TR, BR)]:
        dx, dy = b - a
        if nombre in ("top", "bottom"):
            res[nombre] = float(np.degrees(np.arctan2(dy, dx)))
        else:
            res[nombre] = float(np.degrees(np.arctan2(-dx, dy)))
    return res


def cmd_detectar():
    cfg = cargar_json(RECTIF_JSON)
    detectado = {}
    for clave, nombre in NIVELES:
        img = leer_foto(nombre)
        g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        lsd = cv2.createLineSegmentDetector(cv2.LSD_REFINE_STD)
        segs = lsd.detect(g)[0].reshape(-1, 4)
        guias = cfg["guias"][clave]
        s = guias["escala_vista"]
        lineas, cents, cuenta, raw = {}, {}, {}, {}
        for k in LINEAS:
            P, Q = np.array(guias[k][0]) / s, np.array(guias[k][1]) / s
            lineas[k], cents[k], cuenta[k] = refinar_linea(segs, (P, Q))
            ang = angulo_recta(lineas[k])
            ref = 0.0 if k in ("top", "bottom") else 90.0
            raw[k] = float(((ang - ref + 90) % 180) - 90)
        esq, theta = rectangulo_desde_lineas(lineas, cents)
        detectado[clave] = {
            "foto": nombre + ".jpg",
            "tamano_px": [int(img.shape[1]), int(img.shape[0])],
            "esquinas_px": {nm: [round(float(x), 2), round(float(y), 2)]
                            for nm, (x, y) in zip(CORNERS, esq)},
            "segmentos_usados": cuenta,
            "rotacion_marco_deg": round(theta, 4),
            "inclinacion_lados_LSD_crudo_deg": {k: round(v, 3) for k, v in raw.items()},
            "inclinacion_lados_marco_deg": {k: round(v, 3)
                                            for k, v in angulos_lados(esq).items()},
        }
        print(clave, "θ=%.3f" % theta, {k: [round(float(a), 1), round(float(b), 1)]
                                        for k, (a, b) in zip(CORNERS, esq)})
    cfg["detectado"] = detectado
    guardar_json(RECTIF_JSON, cfg)


def cmd_rectificar():
    cfg = cargar_json(RECTIF_JSON)
    RECT.mkdir(parents=True, exist_ok=True)
    for clave, nombre in NIVELES:
        det = cfg["detectado"][clave]
        esq = np.array([det["esquinas_px"][k] for k in CORNERS], float)
        img = leer_foto(nombre)
        H, W, Hh = homografia_desde_esquinas(esq)
        h, w = img.shape[:2]
        corners = np.array([[0, 0], [w, 0], [w, h], [0, h]], float)
        proj = cv2.perspectiveTransform(corners[None], H)[0]
        x0, y0 = proj.min(0)
        T = np.array([[1, 0, -x0], [0, 1, -y0], [0, 0, 1]])
        H2 = T @ H
        ancho = int(np.ceil(proj[:, 0].max() - x0))
        alto = int(np.ceil(proj[:, 1].max() - y0))
        warped = cv2.warpPerspective(img, H2, (ancho, alto), flags=cv2.INTER_CUBIC,
                                     borderMode=cv2.BORDER_CONSTANT,
                                     borderValue=(255, 255, 255))
        cv2.imwrite(str(RECT / (nombre + "_rect.png")), warped)
        ref = cv2.perspectiveTransform(esq[None].astype(np.float32), H2)[0]
        det["homografia_original_a_rectificado"] = [
            [round(float(v), 10) for v in row] for row in H2]
        det["rectangulo_referencia_rect_px"] = {
            "ancho": round(float(W), 2), "alto": round(float(Hh), 2),
            "esquinas_TL_TR_BR_BL": [[round(float(x), 2), round(float(y), 2)] for x, y in ref]}
        det["tamano_rect_px"] = [ancho, alto]
        print(clave, "->", nombre + "_rect.png", ancho, "x", alto)
    cfg["metodo_rectificacion"] = (
        "Homografía entre las 4 esquinas del marco de referencia (líneas de muro) y un "
        "rectángulo de lados medios. Puntos de fuga de las dos direcciones ortogonales "
        "a >1e5 px: perspectiva residual despreciable; la homografía es de similaridad "
        "(rotación < 0.3°, escala isótropa).")
    guardar_json(RECTIF_JSON, cfg)


# -------------------------------------------------------------------- medición

def matriz_rect_a_marco(s, ax, ay, phi_deg):
    """Matriz 3×3 de píxel rectificado a marco común antes de desplazar el origen.

    Coordenadas de la lámina (u derecha, v arriba) en metros, con origen en
    el ancla (ax, ay); luego rotación para que +y apunte al norte (φ desde la
    vertical de la lámina, sentido horario).
    """
    p = np.radians(phi_deg)
    e = np.array([np.cos(p), -np.sin(p)])   # Este
    n = np.array([np.sin(p), np.cos(p)])    # Norte
    M = np.array([
        [s * e[0], -s * e[1], -s * (e[0] * ax - e[1] * ay)],
        [s * n[0], -s * n[1], -s * (n[0] * ax - n[1] * ay)],
        [0.0, 0.0, 1.0],
    ])
    return M


def aplicar(M, pts):
    pts = np.asarray(pts, float)
    h = np.column_stack([pts, np.ones(len(pts))]) @ M.T
    return h[:, :2] / h[:, 2:3]


def centro(pts):
    return np.mean(np.asarray(pts, float), axis=0)


def dist_puntos_poligono(P, poly):
    """Distancia de cada punto de P al borde del polígono cerrado poly (N×2)."""
    A = poly
    B = np.roll(poly, -1, axis=0)
    AB = B - A                       # E×2
    AP = P[:, None, :] - A[None]     # N×E×2
    t = np.clip((AP * AB[None]).sum(-1) / (AB ** 2).sum(-1)[None], 0, 1)
    proj = A[None] + t[..., None] * AB[None]
    d = np.linalg.norm(P[:, None, :] - proj, axis=-1)
    return d.min(axis=1)


def muestrear_borde(poly, paso=0.25):
    pts = []
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]
        L = np.linalg.norm(b - a)
        k = max(int(np.ceil(L / paso)), 1)
        for j in range(k):
            pts.append(a + (b - a) * (j / k))
    return np.array(pts)


def ajustar_a_huella(contorno, huella):
    """Busca rotación y traslación (escala 1) que minimiza el RMS de
    distancias del contorno a la huella. Devuelve dict con residuos."""
    P0 = muestrear_borde(contorno)
    H = np.asarray(huella, float)
    residuo0 = dist_puntos_poligono(P0, H)
    best = None
    c0 = centro(P0)
    ch = centro(H)
    for th in np.arange(-15.0, 15.01, 0.5):
        t = np.radians(th)
        R = np.array([[np.cos(t), -np.sin(t)], [np.sin(t), np.cos(t)]])
        Q = (P0 - c0) @ R.T + ch
        for dx in np.arange(-1.5, 1.51, 0.1):
            for dy in np.arange(-1.5, 1.51, 0.1):
                d = dist_puntos_poligono(Q + [dx, dy], H)
                rms = float(np.sqrt(np.mean(d ** 2)))
                if best is None or rms < best["rms"]:
                    best = {"rms": rms, "max": float(d.max()), "rot_deg": float(th),
                            "dx": float(dx), "dy": float(dy)}
    return {"sin_ajuste": {"rms": float(np.sqrt(np.mean(residuo0 ** 2))),
                           "max": float(residuo0.max())},
            "ajustado": best}


def cmd_medir():
    cfg = cargar_json(RECTIF_JSON)
    med = cargar_json(MEDICIONES_JSON)
    huella = cargar_json(HUELLA_JSON)
    tread_std = med["huella_estandar_m"]
    normas = [med["niveles"][k]["norte_deg"] for k, _ in NIVELES]
    phi = float(np.mean(normas))
    niveles = {}
    for clave, nombre in NIVELES:
        m = med["niveles"][clave]
        det = cfg["detectado"][clave]
        s = tread_std / m["huella_intervalo_px"]
        ref = np.array(det["rectangulo_referencia_rect_px"]["esquinas_TL_TR_BR_BL"])
        if m["ascensor_px"] is not None:
            ax, ay = centro(m["ascensor_px"])
            ancla = "centro del ascensor (núcleo común)"
        else:
            # Sin ascensor: se ancla por la esquina SO de su caja, que coincide con SS.
            ax, ay = ref[3]
            ancla = "esquina SO de la caja (sin ascensor: posición provisional, sin validación por núcleo)"
        niveles[clave] = {"s": s, "ax": ax, "ay": ay, "ancla": ancla, "m": m, "det": det}

    # Origen común: esquina SO de la caja de referencia del semisótano.
    M0 = matriz_rect_a_marco(niveles["SS"]["s"], niveles["SS"]["ax"], niveles["SS"]["ay"], phi)
    ref_ss = np.array(niveles["SS"]["det"]["rectangulo_referencia_rect_px"]["esquinas_TL_TR_BR_BL"])
    origen = aplicar(M0, [ref_ss[3]])[0]   # BL = esquina SO

    salida = {"niveles": {}}
    for clave, _ in NIVELES:
        L = niveles[clave]
        M = matriz_rect_a_marco(L["s"], L["ax"], L["ay"], phi)
        if L["m"]["ascensor_px"] is not None:
            M[0, 2] -= origen[0]
            M[1, 2] -= origen[1]
        else:
            # sin núcleo común: esquina SO de su caja en el origen
            pbl = aplicar(M, [[L["ax"], L["ay"]]])[0]
            M[0, 2] -= pbl[0]
            M[1, 2] -= pbl[1]
        ref_rect = np.array(L["det"]["rectangulo_referencia_rect_px"]["esquinas_TL_TR_BR_BL"])
        caja = aplicar(M, ref_rect)
        ancho = 0.5 * (np.linalg.norm(caja[1] - caja[0]) + np.linalg.norm(caja[2] - caja[3]))
        fondo = 0.5 * (np.linalg.norm(caja[3] - caja[0]) + np.linalg.norm(caja[2] - caja[1]))
        m = L["m"]
        nucleo = {}
        if m["ascensor_px"] is not None:
            nucleo["ascensor_m"] = np.round(aplicar(M, m["ascensor_px"]), 3).tolist()
            w = np.linalg.norm(np.array(m["ascensor_px"][1]) - m["ascensor_px"][0])
            hgt = np.linalg.norm(np.array(m["ascensor_px"][3]) - m["ascensor_px"][0])
            nucleo["ascensor_dim_m"] = [round(w * L["s"], 2), round(hgt * L["s"], 2)]
        nucleo["escalera_m"] = np.round(aplicar(M, m["escalera_px"]), 3).tolist()
        n_int = m["huella_intervalos_n"]
        err_px = 2.0 / (n_int * m["huella_intervalo_px"])
        unc = 100.0 * np.hypot(0.01 / tread_std, err_px)
        salida["niveles"][clave] = {
            "foto": nombre + ".jpg",
            "confianza": "medido_imagen",
            "escala_m_por_px": round(L["s"], 6),
            "incertidumbre_pct": round(float(unc), 1),
            "evidencia_escala": {
                "huella_px": m["huella_intervalo_px"],
                "intervalos": n_int,
                "fuente": m["huella_fuente"],
                "huella_m": tread_std,
            },
            "norte_deg": m["norte_deg"],
            "norte_incertidumbre_deg": m["norte_inc_deg"],
            "ancla_marco": L["ancla"],
            "homografia_rect_px_a_marco_m": [[round(float(v), 8) for v in row] for row in M],
            "contorno_exterior_m": np.round(caja, 3).tolist(),
            "contorno_tipo": "caja de referencia de 4 muros principales (aproximado; sin entrantes ni rampas)",
            "dimensiones_caja_m": [round(float(ancho), 2), round(float(fondo), 2)],
            "nucleo": nucleo,
        }

    # Residuos de alineación entre niveles con ascensor (mismo núcleo)
    con_ascensor = [k for k, _ in NIVELES if salida["niveles"][k]["nucleo"].get("ascensor_m")]
    ref = np.array(salida["niveles"]["SS"]["nucleo"]["ascensor_m"])
    residuos = {}
    for k in con_ascensor:
        A = np.array(salida["niveles"][k]["nucleo"]["ascensor_m"])
        d = np.linalg.norm(A - ref, axis=1)
        residuos[k] = {"rms_m": round(float(np.sqrt(np.mean(d ** 2))), 3),
                       "max_m": round(float(d.max()), 3),
                       "similaridad_rms_m": round(similaridad_rms(A, ref), 3)}

    # Ajuste de contornos a huella.json (SS y N1)
    ajustes = {}
    for k in ("SS", "N1"):
        c = np.array(salida["niveles"][k]["contorno_exterior_m"])
        ajustes[k] = ajustar_a_huella(c, huella["vertices"])
    umbral = 0.5
    usar_huella = all(ajustes[k]["ajustado"]["rms"] <= umbral for k in ajustes)

    marco = {
        "proyecto": "Pabellón EPIS (planos 2024)",
        "generado_por": "docs/edificio/datos/planos_2024/rectificar.py medir",
        "marco_adoptado": "huella_03" if usar_huella else "planos_2024",
        "marco": {
            "origen": "esquina SO de la caja de referencia del semisótano (contorno SS)",
            "x": "Este (positivo)",
            "y": "Norte (positivo)",
            "unidades": "m",
            "norte_medio_deg": round(phi, 2),
            "norte_dispersion_deg": [round(float(min(normas)), 1), round(float(max(normas)), 1)],
        },
        "escala": {
            "criterio": "Escala por lámina: 0.29 m por huella de escalera / intervalo medido en px. "
                        "Las fotos tienen magnificación distinta (intervalos de huella 19.1 a 24.4 px), "
                        "por eso no existe un único m/px común; la escala común es el estándar 1/50 "
                        "validado por el núcleo en metros.",
            "evidencia_a_hoja_A1": "no evaluable: las fotos cortan la lámina (cajetín y borde derecho)",
            "incertidumbre_pct_nota": "±3.4 % por rango de huella 0.28–0.30 m, combinado con ±2 px en la medida",
        },
        "niveles": salida["niveles"],
        "alineacion_nucleo": {
            "referencia": "SS",
            "residuos_ascensor": residuos,
            "nota": "N1 no tiene ascensor: no se alinea por núcleo. Los residuos miden diferencia de "
                    "tamaño del ascensor entre niveles (mismo núcleo), no error de posición.",
        },
        "contorno_vs_huella": {
            "huella_fuente": "docs/edificio/datos/huella.json (20 vértices, Medida en imagen satelital)",
            "umbral_rms_m": umbral,
            "ajustes": ajustes,
        },
    }
    guardar_json(MARCO_JSON, marco)
    print("marco adoptado:", marco["marco_adoptado"], "norte", round(phi, 2))
    for k, v in salida["niveles"].items():
        print(k, "s=%.5f" % v["escala_m_por_px"], "inc=%.1f%%" % v["incertidumbre_pct"],
              "caja m", v["dimensiones_caja_m"])
    print("residuos ascensor:", residuos)
    print("ajustes a huella:", json.dumps(ajustes, ensure_ascii=False))


def similaridad_rms(A, B):
    """RMS tras la mejor similaridad (rotación, traslación, escala) de A a B."""
    a, b = A - A.mean(0), B - B.mean(0)
    H = a.T @ b
    U, S, Vt = np.linalg.svd(H)
    R = (U @ Vt)
    if np.linalg.det(R) < 0:
        Vt[-1] *= -1
        R = U @ Vt
        S[-1] *= -1
    k = S.sum() / (a ** 2).sum()
    fit = k * a @ R + B.mean(0)
    return float(np.sqrt(np.mean(np.sum((fit - B) ** 2, axis=1))))


# ----------------------------------------------------------------- grilla

def cmd_grilla():
    marco = cargar_json(MARCO_JSON)
    for clave, nombre in NIVELES:
        nv = marco["niveles"][clave]
        img = cv2.imread(str(RECT / (nombre + "_rect.png")))
        M = np.array(nv["homografia_rect_px_a_marco_m"])
        Minv = np.linalg.inv(M)
        f = min(1.0, 1800.0 / max(img.shape[:2]))
        vis = cv2.resize(img, None, fx=f, fy=f, interpolation=cv2.INTER_AREA)
        S = np.array([[f, 0, 0], [0, f, 0], [0, 0, 1.0]])
        Mi = S @ Minv   # marco (m) -> píxel de la vista
        caja = np.array(nv["contorno_exterior_m"])
        x0, y0 = caja.min(0) - 2.0
        x1, y1 = caja.max(0) + 2.0
        overlay = vis.copy()
        for X in np.arange(np.floor(x0), x1 + 0.01, 1.0):
            p = aplicar(Mi, [[X, y0 - 1], [X, y1 + 1]])
            col = (200, 200, 0) if int(X) % 5 == 0 else (170, 170, 170)
            cv2.line(overlay, tuple(np.round(p[0]).astype(int)), tuple(np.round(p[1]).astype(int)),
                     col, 1)
        for Y in np.arange(np.floor(y0), y1 + 0.01, 1.0):
            p = aplicar(Mi, [[x0 - 1, Y], [x1 + 1, Y]])
            col = (200, 200, 0) if int(Y) % 5 == 0 else (170, 170, 170)
            cv2.line(overlay, tuple(np.round(p[0]).astype(int)), tuple(np.round(p[1]).astype(int)),
                     col, 1)
        for X in np.arange(np.floor(x0), x1 + 0.01, 5.0):
            p = aplicar(Mi, [[X, y0]])[0]
            cv2.putText(overlay, "%d" % X, (int(p[0]) + 2, int(p[1]) - 2),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.5, (0, 90, 255), 1)
        for Y in np.arange(np.floor(y0), y1 + 0.01, 5.0):
            p = aplicar(Mi, [[x0, Y]])[0]
            cv2.putText(overlay, "%d" % Y, (int(p[0]) + 2, int(p[1]) - 2),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.5, (0, 90, 255), 1)
        vis2 = cv2.addWeighted(vis, 0.55, overlay, 0.45, 0)
        pc = aplicar(Mi, caja)
        cv2.polylines(vis2, [np.round(pc).astype(np.int32)], True, (0, 0, 255), 3)
        if "ascensor_m" in nv["nucleo"]:
            pa = aplicar(Mi, nv["nucleo"]["ascensor_m"])
            cv2.polylines(vis2, [np.round(pa).astype(np.int32)], True, (0, 200, 0), 3)
        pe = aplicar(Mi, nv["nucleo"]["escalera_m"])
        cv2.polylines(vis2, [np.round(pe).astype(np.int32)], True, (255, 0, 255), 3)
        cv2.putText(vis2, clave + "  x: Este, y: Norte (m), grilla 1 m", (12, 30),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 0, 0), 3)
        cv2.putText(vis2, clave + "  x: Este, y: Norte (m), grilla 1 m", (12, 30),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 255, 255), 1)
        cv2.imwrite(str(RECT / (nombre + "_grilla.png")), vis2)
        print(clave, "grilla ->", nombre + "_grilla.png")


def main(argv):
    cmd = argv[1] if len(argv) > 1 else "todo"
    if cmd == "detectar":
        cmd_detectar()
    elif cmd == "rectificar":
        cmd_rectificar()
    elif cmd == "medir":
        cmd_medir()
    elif cmd == "grilla":
        cmd_grilla()
    elif cmd == "todo":
        cmd_rectificar()
        cmd_medir()
        cmd_grilla()
    else:
        raise SystemExit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
