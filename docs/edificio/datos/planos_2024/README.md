# Planos 2024: rectificación y marco común

Entrada: `referencias_pabellon_una/planos_2024/*.jpg` (fotos sin modificar).
Salida: `referencias_pabellon_una/planos_2024/rectificadas/` y los JSON de esta carpeta.
Regenerar todo: `python3 docs/edificio/datos/planos_2024/rectificar.py todo`.

## Archivos

| Archivo | Contenido |
|---|---|
| `rectificar.py` | Detección de muros (LSD), homografía, escala, norte, marco, grillas |
| `rectificacion.json` | Guías visuales, esquinas refinadas, homografías |
| `mediciones.json` | Lecturas manuales en píxeles rectificados (huellas, ascensor, escalera, norte) |
| `marco.json` | Resultado: escala, incertidumbre, norte, matriz 3×3, contorno, núcleo, residuos |
| `../../../../referencias_pabellon_una/planos_2024/rectificadas/` | `<foto>_rect.png` y `<foto>_grilla.png` |

## Método

1. **Esquinas.** Cada lámina tiene cuatro muros principales casi ortogonales. Se refinan con LSD (segmentos cerca de guías visuales) y se intersecan. Los cuatro lados comparten una rotación θ (media de los cuatro) y cada lado se ubica por el centroide de sus segmentos.
2. **Homografía.** Las esquinas se llevan a un rectángulo de lados medios. Los puntos de fuga de las dos direcciones ortogonales caen a más de 10⁵ px, así que la perspectiva residual es despreciable: la transformación es de similaridad (rotación < 0.3°).
3. **Escala por lámina.** Estándar de huella 0.29 m (rango 0.28–0.30) dividido por el intervalo medido entre huellas en píxeles. Cada foto tiene magnificación distinta, por eso no hay un único m/px.
4. **Norte.** Ángulo de la flecha N.M. respecto de la vertical de la lámina (sentido horario).
5. **Marco.** Origen en la esquina SO de la caja de referencia del semisótano; +x Este, +y Norte (rotado 10.4°). Los niveles con ascensor se anclan por el centro del ascensor. N1 no tiene ascensor y se ancla por su esquina SO.
6. **Contorno.** Caja de los cuatro muros principales. No incluye entrantes ni rampas.

## Resultados

| Nivel | Escala (m/px) | Incertidumbre | Norte (°) | Caja de referencia (m, ancho × fondo) | Ascensor (m) |
|---|---|---|---|---|---|
| SS | 0.01330 | ±3.9 % | 12 | 22.9 × 26.8 | 2.30 × 2.16 |
| N1 | 0.01518 | ±3.6 % | 11 | 19.5 × 19.8 (cuerpo principal) | — |
| N2 | 0.01218 | ±3.5 % | 10 | 23.5 × 25.0 | 2.02 × 1.88 |
| N3 | 0.01245 | ±3.5 % | 8 | 23.2 × 25.9 | 2.02 × 1.87 |
| N4 | 0.01188 | ±3.5 % | 11 | 23.3 × 25.8 | 2.02 × 1.88 |

- **Norte:** 8° a 12° (media 10.4°). Dispersión de 4°, compatible con ±2.5° de lectura. No es idéntica en las cinco.
- **Residuos entre niveles (ascensor):** 0.20 m RMS en N2, N3 y N4 por diferencia de tamaño del hueco. La forma es consistente: residuo de similaridad 0.006–0.009 m.
- **Huella 03 (20 vértices):** SS RMS 2.42 m (máx. 6.9 m); N1 RMS 1.43 m (máx. 3.3 m, rotación en el límite de búsqueda). Ambos superan 0.5 m, así que se adopta el **marco propio `planos_2024`**.

## Supuestos y límites

- Hoja A1 (841 × 594 mm): **no evaluable**. Las fotos cortan la lámina (cajetín y borde derecho).
- Evidencia de escala: huellas de escalera en SS, N2, N3 y N4 (y N1 con dispersión). Puertas de hoja: dispersión grande, no usada.
- **N1:** escalera con huellas verticales de 19.1 px. Da 0.0152 m/px; la puerta doble da ≈0.010 m/px. Sin ascensor, el marco de N1 es provisional.
- **SS:** el ascensor mide 2.30 × 2.16 m frente a 2.02 m en los demás. El 14 % de diferencia queda sin explicar.
- Contorno aproximado (caja de 4 muros). La digitalización de recintos, muros y puertas corresponde a T3.
- Lecturas visuales de coordenadas ±2 px en rectificado.
