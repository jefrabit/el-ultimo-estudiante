# 03 · Geometría general, niveles y alturas

> **Fuente única de geometría y alturas del proyecto.** Todo modelo, plano o cálculo debe leer estos valores de aquí. Las coordenadas de recintos están en [05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md).
>
> **Resumen:** el edificio tiene **4 niveles + semisótano** (Oficial). Su huella de referencia es el polígono de **20 vértices** trazado a mano sobre la vista satelital: área **419.63 m²** (Medido en foto). Una medición procesada por imagen (sección 2.2) da **≈387 m²** (alternativa, no sustituye al polígono); la diferencia (8 %) procede de dos zonas dudosas, no de la escala. El rectángulo de 24 m de la versión anterior queda **retirado** (sección 8). Los NPT siguen el sistema de niveles de la reconciliación (C-16): 0.00 = piso del semisótano = nivel de calle; entrepisos de 3.50 m. Los niveles son **Medido en foto** (±0.3 m) y el cero es **Inferido**. La transformación satélite → planta se revisó con una prueba por imagen (sección 2.4): favorece un desfase de **+16.1 m** frente al origen del polígono (hipótesis B, ±0.5 m), no el de +14.1 m usado antes. El núcleo no se desplaza: la decisión queda en P-05 (C-20 en [08](08_supuestos_contradicciones_pendientes.md)).

## 1. Caja envolvente

| Magnitud | Valor | Cálculo | Confianza |
|---|---|---|---|
| Ancho máximo (x) | 25.1 m | max(x) - min(x) = 25.1 - 0.0 (vértice V10 y V01) | Medido en foto (contorno calcado sobre satélite) |
| Profundidad máxima (y) | 26.0 m | max(y) - min(y) = 26.0 - 0.0 | Medido en foto |
| Caja envolvente (área) | 652.6 m² | 25.1 × 26.0 | Medido en foto (cálculo) |
| Huella de referencia (polígono) | 419.63 m² | shoelace sobre la sección 2 | Medido en foto |
| Huella por medición procesada (alternativa) | ≈387 m² | ver sección 2.2 | Medido en imagen (procesado) |

**Ancho de la planta:** el ancho de la planta es el de la caja del contorno, **25.1 m** (x) por **26.0 m** (y). La versión anterior usaba 24 m; esa cifra queda retirada (sección 8 y C-02 en [08](08_supuestos_contradicciones_pendientes.md)).

**Origen:** esquina suroeste (0, 0) de la caja envolvente. x hacia el Este, y hacia el Norte, z hacia arriba.

## 2. Contorno de la huella (polígono de 20 vértices)

Fuente: contorno calcado del techo sobre la vista satelital de 10 m (`sat_z21.png`, `overlay.png`, `mask_vis.png`). Valores en metros, redondeados a 0.1 m. Confianza: **Medido en foto** (trazo visual; error estimado ±0.3 m en el trazo y ±1.5 m por la transformación satélite → planta, ver C-20).

| Vértice | x (m) | y (m) | Longitud a vértice siguiente (m) |
|---|---|---|---|
| V01 | 0.0 | 21.2 | 2.50 |
| V02 | 2.0 | 19.7 | 9.84 |
| V03 | 10.7 | 24.3 | 2.33 |
| V04 | 12.4 | 25.9 | 4.80 |
| V05 | 17.2 | 26.0 | 1.80 |
| V06 | 18.9 | 25.4 | 7.33 |
| V07 | 19.6 | 18.1 | 2.10 |
| V08 | 21.7 | 18.1 | 2.43 |
| V09 | 24.1 | 17.7 | 3.26 |
| V10 | 25.1 | 14.6 | 5.00 |
| V11 | 23.4 | 9.9 | 7.37 |
| V12 | 16.1 | 8.9 | 5.02 |
| V13 | 12.7 | 5.2 | 1.57 |
| V14 | 13.4 | 3.8 | 4.90 |
| V15 | 18.1 | 2.4 | 2.25 |
| V16 | 18.9 | 0.3 | 8.21 |
| V17 | 10.7 | 0.0 | 6.80 |
| V18 | 3.9 | 0.0 | 7.33 |
| V19 | 2.5 | 7.2 | 3.06 |
| V20 | 1.9 | 10.2 | 11.16 (cierra con V01) |

**Lista en orden (para copiar a un script o a Blender, sentido horario, según el orden de la fuente):**

```
(0.0,21.2) (2.0,19.7) (10.7,24.3) (12.4,25.9) (17.2,26.0) (18.9,25.4) (19.6,18.1)
(21.7,18.1) (24.1,17.7) (25.1,14.6) (23.4,9.9) (16.1,8.9) (12.7,5.2) (13.4,3.8)
(18.1,2.4) (18.9,0.3) (10.7,0.0) (3.9,0.0) (2.5,7.2) (1.9,10.2)
```

**Comprobación:** la lista de esta sección coincide con la de `PLANO_RELATIVO_PABELLON_NUEVO.md`, sección 7, en los 20 vértices y en su orden.

### 2.1 Descripción de la forma

- Masa principal con un ala hacia el **noreste** (V09 a V11 y V06 a V08).
- Bordes escalonados al **sur** y al **suroeste**, que corresponden a terrazas y voladizos (Inferido).
- Un entrante en el sur (V12 a V15) que coincide con el patio o área de servicio entre el núcleo y la escalera (Inferido). En la imagen, ese patio es una zona oscura sin cubierta visible.
- Perímetro del polígono: **99.07 m** (suma de longitudes de la tabla).

### 2.2 Medición procesada en imagen (alternativa, no sustituye al polígono)

**Objetivo:** contrastar el trazo a mano con un contorno obtenido por procesado de la imagen, y medir la escala y los elementos de cubierta en metros.

**Método** (cálculo en un directorio temporal fuera del repositorio; los scripts no se guardan en el proyecto):

1. **Contorno:** trazo rojo de `referencias_pabellon_una/mask_vis.png` (2880 × 1035 px), máscara RGB, cierre morfológico de 5 × 5 px y relleno de huecos. `grid.png` tiene la misma captura: una plantilla del edificio coincide en la misma posición y escala (correlación normalizada 0.957).
2. **Escala:** en `grid.png`, las etiquetas de la rejilla van cada 5 m y las líneas fuertes cada 10 m; separación medida **211.2 px / 10 m = 21.12 px/m** (Medido en imagen). Comprobación teórica: Web Mercator a zoom 20, latitud −15.82°, con resolución triple, da **20.9 px/m** (−1 %).
3. **Barra de escala de Google** ("10 m"): 226 px, es decir **22.6 px/m** (+7 %). No concuerda con la rejilla ni con la teoría, así que no se usa como escala primaria. La discrepancia entre barras y rejilla es la que se reporta en C-12.
4. **Conversión:** origen en el suroeste de la caja del contorno; y hacia el norte (la imagen tiene el norte arriba).
5. **Simplificación:** Douglas-Peucker a 0.3 m (96 vértices, con ruido de borde) y a 1.0 m (39 vértices).

**Resultados** (escala 21.12 px/m salvo que se indique):

| Variante | Área (m²) | Caja x × y (m) | Diferencia de área vs 419.63 | IoU con los 20 vértices | Solo en medición (m²) | Solo en los 20 vértices (m²) |
|---|---|---|---|---|---|---|
| Contorno rojo, DP 0.3 m (96 v.) | 389.7 | 27.08 × 25.95 | −29.9 (−7.1 %) | 0.73 | 50.1 | 77.8 |
| Contorno rojo, DP 1.0 m (39 v.) | 388.8 | 26.56 × 25.38 | −30.8 (−7.3 %) | 0.72 | 53.0 | 81.6 |
| Contorno rojo a 22.6 px/m (barra de Google) | 338.4 | 25.31 × 24.25 | −81.2 (−19.4 %) | 0.66 | 39.8 | 116.4 |
| Techo por color (saturación < 0.22, brillo > 0.55) | 334.8 | 26.68 × 25.55 | −84.8 (−20.2 %) | 0.69 | 30.3 | 111.5 |

**Distancia de vértices** (polígono de 20 vértices contra la medición, DP 0.3 m, 21.12 px/m): media **0.33 m**, máximo **0.97 m**. Los vértices medidos sobre el polígono a mano tienen media de 2.5 m, por las puntas de vegetación del sureste.

**Dónde difieren las dos huellas** (inspección visual de la superposición):

- El **polígono a mano** incluye la **sombra oscura** de la esquina noroeste (entre V01, V02 y V03) y el **patio oscuro** de la entrante sureste (V12 a V15). Eso explica unos 78 m² de diferencia.
- La **medición procesada** incluye una franja de **rocas y vegetación** al sureste (fuera de la cubierta), unos 50 m².
- Resultado neto: la medición (≈387 m²) es un **8 % menor** que el polígono (419.63 m²). Esa diferencia es mayor que la incertidumbre de escala (±1 %, lo que cambia el área un ±2 %).

**Incertidumbre estimada del área:** ±25 a 35 m² (±6 a 8 %), por la inclusión de zonas no cubiertas en ambos trazos y por la escala (21.12 frente a 22.6 px/m: 338 a 387 m²). Si la escala real fuera la de la barra, toda la medición bajaría a 338 m².

**Decisión:** el polígono de 20 vértices sigue siendo la **referencia** de [05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md). La medición procesada queda como **Medido en imagen (procesado)** para contraste. Para usarla como referencia habría que corregir a mano las dos zonas (sombra NO y patio SE) y decidirlo con el usuario.

### 2.3 Elementos de cubierta en metros (medición en imagen)

Calibrados con la rejilla de `grid.png` (21.12 px/m) y mostrados en el marco del polígono (origen SO del contorno, ver 2.2):

| Elemento | Posición (x, y) (m) | Tamaño en planta (m) | Método | Confianza |
|---|---|---|---|---|
| Grupo de equipos (unidades con sombra, centro-este) | x 14.3–19.0; y 11.2–16.6 | 4.7 × 5.4 | Zoom 3× con rejilla de 5 m | Medido en imagen (±0.5 m) |
| Volumen de cubierta con borde claro (posible cuarto de máquinas del ascensor o caja de escalera) | x 15.9–23.5; y 8.9–16.3 | 7.6 × 7.4 | Mismo método; la altura no se mide | Inferido |

**Marco vertical (revisado 2026-11-13):** la transformación de [11](11_distribucion_interior.md) §2.2 se sustituye por `y = N + 16.1` (hipótesis B), que coincide con esta tabla (y 11.2–16.6). La prueba por imagen (sección 2.4) favorece B frente a la hipótesis A (`y = 14.1 + N`, y 9.2–14.6). El núcleo no se desplaza (sección 4; C-20 en [08](08_supuestos_contradicciones_pendientes.md)).

### 2.4 Prueba por imagen de la transformación vertical (C-20, 2026-11-13)

Se comparan las dos hipótesis de desfase con el techo segmentado de `referencias_pabellon_una/sat_z21_grid.png` (escala declarada 27.6 px/m; marcador PGI en px 960, 345). Método y resultados completos en [11](11_distribucion_interior.md) §2.2.1.

| Hipótesis | Desfase efectivo | Fracción del polígono cubierta por techo (escala 27.6 / 26.25 px/m) |
|---|---|---|
| A: `y = 14.1 + N` | c ≈ 14.6 | 0.756 / 0.772 |
| B: `y = N + 16.1` | c ≈ 16.2 / 16.6 | 0.789 / 0.808 |

**Conclusión:** B es la hipótesis más consistente con la imagen (±0.5 m). El desfase en x (−10.8 a −11.2 m) confirma `x = E + 11.2` (A-28). Esta revisión adopta B para el marco vertical de la cubierta (sección 2.3). El núcleo no se mueve: el desplazamiento completo produce solape con el pasillo norte (ver [11](11_distribucion_interior.md) §2.2.1).

## 3. Área de la huella

### 3.1 Cálculo por fórmula de Gauss (shoelace)

Fórmula:

```
A = ½ · | Σ (xᵢ · yᵢ₊₁ - xᵢ₊₁ · yᵢ) |     para i = 1 … 20, con V21 = V01
```

Cálculo realizado con Python sobre los 20 vértices de la sección 2:

```
n vértices = 20
área (shoelace) = 419.63 m²
perímetro       = 99.07 m
centroide       = (5.80 m, 6.54 m)
```

**Resultado: 419.63 m² ≈ 420 m².** Confianza: **Medido en foto** (el valor depende del contorno visual).

### 3.2 Comparación con otras estimaciones

| Fuente de área | Valor (m²) | Diferencia frente a 419.63 | Confianza |
|---|---|---|---|
| Shoelace sobre el contorno (este documento) | 419.63 | — | Medido en foto |
| Medición procesada en imagen (sección 2.2) | ≈387 (388.8 a 389.7) | −30 a −31 m² (−7 %) | Medido en imagen (procesado) |
| Estimación de `PLANO_RELATIVO_PABELLON_NUEVO.md`, sección 7 ("unos 350 m2 ±80") | 350 | −69.63 m² (−16.6 %) | Baja-media |
| Rectángulo superado (sección 8) | 576 | +156.37 m² (+37.3 %) | Retirado |
| Caja envolvente 25.1 × 26.0 | 652.6 | +233.0 m² (+55.5 %) | Medido en foto |

**Conclusión:** el área de 350 m² de la fuente previa cae dentro del rango ±80 que la misma fuente declara (350 + 80 = 430 ≥ 419.6), pero está en el extremo bajo. **Para el modelo exterior usar el polígono de la sección 2 (419.63 m²).** La medición procesada confirma el orden de magnitud (≈387 m²) y no altera la decisión. Ver C-03 en [08](08_supuestos_contradicciones_pendientes.md).

## 4. Grilla estructural propuesta

**Supuesto.** No hay plano estructural público. La grilla se alinea con las caras de muros de los recintos y del núcleo de [11](11_distribucion_interior.md) (sección 6) y con el contorno de la sección 2. Reemplaza la grilla de 24 m de la versión anterior (sección 8).

**Ejes X** (de oeste a este; separación entre ejes consecutivos):

| Eje X (m) | Separación al eje anterior (m) | Criterio | Confianza |
|---|---|---|---|
| 0.0 | — | Límite O de la caja (solo V01 toca x = 0) | Medido en foto |
| 3.0 | 3.0 | Cara O del Aula Magna y del depósito SS-6 | Supuesto |
| 8.0 | 5.0 | Inicio del vidrio fumé y del vacío N2 sobre el vestíbulo (x 8.0–12.3) | Medido en foto (vidrio) |
| 11.0 | 3.0 | Cara O del pasillo vertical (x 11.0–13.0) | Supuesto |
| 13.0 | 2.0 | Cara O del núcleo (escalera y SS.HH.) | Supuesto |
| 16.4 | 3.4 | Cara O del ascensor y cara E de la escalera en 15.9 (eje secundario no incluido) | Supuesto |
| 18.4 | 2.0 | Cara E del núcleo (ascensor, ducto) | Supuesto |
| 22.6 | 4.2 | Cara E del bloque NE (x 18.4–22.6) | Supuesto |
| 25.1 | 2.5 | Vértice E del contorno (V10) | Medido en foto |

**Ejes Y** (de sur a norte):

| Eje Y (m) | Separación al eje anterior (m) | Criterio | Confianza |
|---|---|---|---|
| 0.0 | — | Borde S del contorno (V16 a V18) | Medido en foto |
| 6.0 | 6.0 | Límite N del vestíbulo y del Aula Magna (y 6.0) | Supuesto |
| 9.9 | 3.9 | Cara S del núcleo y del bloque NE (C-15) | Supuesto |
| 14.3 | 4.4 | Cara N del núcleo y de la caja de SS.HH. | Supuesto |
| 18.4 | 4.1 | Cara N de SS.HH. y del pasillo SS-7 | Supuesto |
| 20.4 | 2.0 | Pasillo norte (y 18.4–20.4) | Supuesto |
| 24.8 | 4.4 | Ala norte (x 8.9–18.6) | Supuesto |
| 26.0 | 1.2 | Límite N del contorno (V04 a V05) | Medido en foto |

**Núcleo fijado en esta grilla:** x 13.0–18.4, y 9.9–14.3 (escalera x 13.0–15.9; ascensor x 16.4–18.4). Las caras del núcleo caen sobre ejes de la grilla. Su posición vertical depende de C-20: la prueba de la sección 2.4 favorece B, pero desplazar el núcleo +2.0 m solapa 10.8 m² con el pasillo norte; por eso no se desplaza en esta revisión (ver [11](11_distribucion_interior.md) §2.2.1).

**Qué no es esta grilla:**

- Las 72 intersecciones posibles no son columnas. 33 caen dentro del contorno; las demás quedan en el perímetro o fuera de la huella en el entrante SE.
- Aula Magna (8 m × 12 m en planta) no tiene soporte intermedio en esta grilla; su solución estructural es una decisión que depende de los planos (P-01).
- Las columnas reales se deben medir (ver [09](09_checklist_levantamiento.md), sección 2).

## 5. Niveles, NPT y alturas

### 5.1 Tabla de niveles

**Cota de referencia (NPT 0.00):** **Inferido** (decisión C-16). El 0.00 es el **piso del semisótano**, que coincide con el nivel de la calle y el pavimento frente al podio: el garaje está a nivel de calle ([10](10_frontis_detallado.md), secciones 2.4 y 4.19). El nombre "Semisótano" se mantiene como término oficial. En el frente queda a nivel de calle; en el fondo puede quedar enterrado por la pendiente (Inferido). **C-10 abierta:** el umbral del portón queda a +0.3 a +0.5 m ([10](10_frontis_detallado.md) §2.4), así que el 0.00 es valor de modelo provisional hasta medir (ver [08](08_supuestos_contradicciones_pendientes.md), C-10 y C-21).

| Nivel | NPT (m) | Altura desde el nivel inferior (m) | Confianza NPT | Confianza altura |
|---|---|---|---|---|
| Semisótano | **0.00** | — | Inferido (cero; C-10 abierta: ver [08](08_supuestos_contradicciones_pendientes.md), C-10) | Inferido |
| Nivel 1 | **+3.50** | 3.50 (desde Semisótano) | Medido en foto (deck medido +3.75, rango 3.40–3.90; valor de modelo 3.50) | Medido en foto (rango 3.30 a 3.60 m); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Nivel 2 | **+7.00** | 3.50 | Medido en foto (forjado medido +7.25, rango 7.0–7.5) | Medido en foto (rango 3.30 a 3.60 m); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Nivel 3 | **+10.50** | 3.50 | Medido en foto (forjado medido +10.6, rango 10.3–10.9) | Medido en foto (rango 3.30 a 3.60 m); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Nivel 4 | **+14.00** | 3.50 | Medido en foto (forjado medido +13.9, rango 13.6–14.2) | Medido en foto (rango 3.30 a 3.60 m); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Azotea (losa de cubierta) | **+17.50** | 3.50 | Medido en foto (medido +17.5, rango 17.2–17.8) | Medido en foto (≈14 m desde N1) |
| Parapeto (cota superior, resto de zonas) | **+18.55** | 1.05 sobre la azotea | Supuesto (se mantiene el supuesto previo, relativo a la azotea) | Supuesto |
| Coronación del pórtico gris (torre izquierda) | **+19.70** | ≈2.20 sobre la azotea | Medido en foto (coronación medida 19.7) | Medido en foto (media) |

Los NPT sustituyen a los de `PLANO_RELATIVO_PABELLON_NUEVO.md`, sección 4 (historial en [08](08_supuestos_contradicciones_pendientes.md)). Entrepiso típico 3.50 m; la medición en foto da 3.44 m (ver [10](10_frontis_detallado.md), 2.3).

### 5.2 Espesores y altura libre (supuestos)

| Concepto | Valor (m) | Confianza | Justificación |
|---|---|---|---|
| Altura de entrepiso (piso a piso) | 3.50 | Supuesto (propuesta); Medido en foto (rango 3.3 a 3.6; escala calibrada con medidas supuestas, equivale a Inferido) | Fuente previa |
| Espesor de losa de entrepiso | 0.25 | Supuesto | Valor de referencia para losa de concreto |
| Altura libre del recinto (piso terminado a cielorraso) | 2.70 | Medido en foto (rango 2.6 a 2.8) | Lobby: placas de 0.60 × 0.60 y puerta de referencia |
| Espacio entre cielorraso y losa superior (plenum: instalaciones, ductos) | 0.55 | Supuesto (cálculo: 3.50 - 2.70 - 0.25) | Derivado |
| Altura del parapeto sobre la azotea | 1.05 | Supuesto (cálculo: 18.55 - 17.50) | Derivado de la propuesta; el pórtico de la torre izquierda es de ≈2.20 m (ver tabla 5.1) |
| Altura de equipos sobre la azotea (cuarto de máquinas del ascensor, equipos de aire) | 1.5 a 2.5 | Supuesto | Equipos visibles en el satélite, centro-este (Medido en foto); altura no medida |

**Verificación del entrepiso:** 2.70 (altura libre) + 0.25 (losa) + 0.55 (plenum) = 3.50 m. ✓

### 5.3 Alturas totales (cálculo)

| Magnitud | Cálculo | Resultado (m) | Confianza |
|---|---|---|---|
| Del piso del semisótano a la azotea | 17.50 - 0.00 | **17.50** | Medido en foto (≈17.5) |
| Del piso del semisótano a la coronación del pórtico | 19.70 - 0.00 | **19.70** | Medido en foto (media) |
| Del piso del semisótano al parapeto general | 18.55 - 0.00 | **18.55** | Supuesto |
| Del Nivel 1 al parapeto general | 18.55 - 3.50 | **15.05** | Supuesto |
| De la azotea al parapeto general | 18.55 - 17.50 | **1.05** | Supuesto |
| Del Nivel 1 a la losa de azotea | 17.50 - 3.50 | **14.00** | Medido en foto (rango 14 a 16 m) |
| Del Semisótano al Nivel 1 | 3.50 - 0.00 | **3.50** | Medido en foto (deck 3.75, rango 3.40–3.90), **equivale a Inferido** (escala calibrada con medidas supuestas: puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m); C-08 resuelta |
| Altura de la escalera exterior | desnivel de la vereda al Nivel 1 | **3.50** (modelo) | Medido en foto (3.75, rango 3.40–3.90), **equivale a Inferido** (escala calibrada con medidas supuestas: puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |

**Comparación con el modelo previo:** `modelo_3d/pabellon_una_puno.blend` (archivo no presente en el proyecto; datos tomados de una nota de trabajo; no verificable) declara "17.3 m a la azotea", sin punto de referencia. Con el sistema nuevo, la azotea queda a 17.50 m del piso del semisótano: coinciden dentro de 0.2 m. Es una coincidencia numérica y no prueba la referencia del modelo previo. Ver C-01 en [08](08_supuestos_contradicciones_pendientes.md).

### 5.4 Escalones y contrapasos (referencia en [06](06_circulacion_vertical_y_accesos.md))

| Tramo | Desnivel (m) | Contrapasos | Contrapaso resultante (m) | Confianza |
|---|---|---|---|---|
| Escalera exterior (vereda a N1) | 3.50 (modelo; medido 3.40–3.90) | 20 en 2 tramos de 10 | 0.175 | Inferido (desnivel medido en foto; contrapaso derivado del modelo, Supuesto) |
| Escalera principal, entrepiso típico | 3.50 | 20 (contrapaso 0.175) | 0.175 | Supuesto (contrapaso del modelo previo) |
| Escalera principal, SS a N1 | 3.50 | 20 (0.175) | 0.175 | Supuesto (igual al entrepiso típico; C-08 resuelta) |

## 6. Sección y elevación esquemática

Diagrama **no a escala**, para ubicar niveles. Los valores son los de la sección 5.1. El ancho de la planta es el de la caja envolvente de la sección 1 (25.1 m); el dibujo no reproduce esa dimensión.

```
  z (m)
  19.70 ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄   coronación del pórtico (torre izq., ≈ +2.2 m sobre azotea)
  18.55 ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄   parapeto general (Supuesto)
  17.50 ┌────────────────────────────────────────┐   azotea (losa de cubierta)
        │  equipos (1.5–2.5 m, centro-este)      │
  14.00 ├════════════════════════════════════════┤   Nivel 4          ─┐
        │ terraza (SO)  │  recintos N4  │  núcl. │                    │ 3.50
  10.50 ├════════════════════════════════════════┤   Nivel 3          ─┤
        │ terraza (SO)  │  recintos N3  │  núcl. │                    │ 3.50
   7.00 ├════════════════════════════════════════┤   Nivel 2          ─┤
        │ sala trabajo  │  recintos N2  │  núcl. │                    │ 3.50
   3.50 ├════════════════════════════════════════┤   Nivel 1          ─┤
        │ aula 101      │  hall / aula  │  núcl. │                    │ 3.50 (desde SS)
   0.00 ├════════════════════════════════════════┤   Semisótano (estac., rampa, depósito)
        │                                        │   piso = nivel de calle (cota 0.00, Inferido)
        └────────────────────────────────────────┘
          frente S (calle)                          ↑ y (norte)
          escalera exterior: N1 ← vereda (3.50 m; medido en foto 3.40–3.90)
```

Leyenda: `═` losa de entrepiso (espesor 0.25 m, supuesto). `─` cota. `núcl.` núcleo vertical (escalera, ascensor, ducto). La planta real es la de la sección 2 (no rectangular).

## 7. Resumen de datos para el modelo

| Dato | Valor | Confianza |
|---|---|---|
| Niveles sobre el semisótano | 4 (N1 a N4) | Oficial |
| Semisótano | 1 | Oficial |
| Forma de huella | polígono de 20 vértices (sección 2) | Medido en foto |
| Área de huella (referencia) | 419.63 m² | Medido en foto |
| Área por medición procesada (alternativa) | ≈387 m² (sección 2.2) | Medido en imagen (procesado) |
| Caja envolvente | 25.1 × 26.0 m | Medido en foto |
| Grilla estructural | ejes X 0, 3, 8, 11, 13, 16.4, 18.4, 22.6, 25.1; ejes Y 0, 6, 9.9, 14.3, 18.4, 20.4, 24.8, 26.0 (sección 4) | Supuesto |
| NPT (SS, N1, N2, N3, N4, azotea) | 0.00, +3.50, +7.00, +10.50, +14.00, +17.50 (parapeto +18.55; coronación del pórtico +19.70) | Inferido (cero); Medido en foto (niveles) |
| Entrepiso típico | 3.50 m | Supuesto (rango medido 3.3 a 3.6) |
| Altura libre | 2.70 m | Medido en foto (rango 2.6 a 2.8) |
| Losa | 0.25 m | Supuesto |
| Transformación satélite → planta (vertical) | y = N + 16.1 (B), ±0.5 m | Medido en imagen (ajuste; sección 2.4) |
| Contrapaso de la escalera principal (modelo previo) | 0.175 m | Supuesto (no verificado) |

## Checklist

- [x] Los 20 vértices coinciden con `PLANO_RELATIVO_PABELLON_NUEVO.md`, sección 7.
- [x] El área 419.63 m² está calculada con shoelace y su resultado es visible.
- [x] Los NPT coinciden con el sistema de niveles de la reconciliación (C-16; historial en [08](08_supuestos_contradicciones_pendientes.md)).
- [x] La contradicción de entrepiso SS–N1 está resuelta (C-08 y C-16: 3.50 m); confirmar con nivel láser.
- [x] El rectángulo de 24 m queda retirado y la diferencia con el contorno está registrada en la sección 8 (C-02 y C-05).
- [x] La medición procesada en imagen se compara con el polígono (sección 2.2); la decisión queda en el usuario.
- [x] La transformación satélite → planta se revisó por imagen (sección 2.4). El núcleo queda pendiente de P-05 (C-20).

## Siguiente paso

Usar la sección 2 para el contorno exterior y [05](05_plantas_por_nivel.md) o [11](11_distribucion_interior.md) para los recintos. Antes de cerrar la posición del núcleo, medir en sitio la distancia del muro S de la fachada a la caja de escalera (C-20, P-05). Las comprobaciones normativas de alturas y escaleras están en [12](12_normativa_aplicable.md). Revisar [08](08_supuestos_contradicciones_pendientes.md) antes de cerrar las alturas.

## 8. Historial: rectángulo superado (versión anterior)

- **Rectángulo simplificado de planta:** 24 × 24 m más una franja de 2 m al sur (Supuesto), área 576 m². Quedó retirado el 2026-11-13 porque sobrestimaba la huella en 37 % y su grilla de 24 m no coincidía con el contorno.
- **Qué quedaba fuera:** cerca del 30 % del cuadrado (174 m²) quedaba fuera del polígono de 20 vértices, y el polígono tenía 3.5 m² fuera del cuadrado (x > 24). Los recintos de la planta anterior tenían entre el 5 % y el 82 % de su área fuera del contorno. Esa planta fue reemplazada por [11](11_distribucion_interior.md); los datos por recinto de la versión anterior no se conservan aquí.
- **Grilla anterior:** ejes X 0, 8, 12, 18, 22, 24 y ejes Y 0, 2, 8, 11, 13.5, 26 (Supuesto). Reemplazada por la de la sección 4.
- **Ancho anterior:** 24 m frente a 25.1 m medidos en el contorno (diferencia de 1.1 m, 4.6 %). Resuelta a favor del contorno (C-02 en [08](08_supuestos_contradicciones_pendientes.md)).
