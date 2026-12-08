# 11 · Distribución interior ajustada a la huella real

> **HISTÓRICO (2026-11-13).** La distribución de este documento era una propuesta sin planos. Queda **superada** por las láminas oficiales OGIU de junio de 2024, digitalizadas en [15](15_distribucion_planos_2024.md). Se conserva como registro. No usar como fuente de distribución.

> **Nota de procedencia de recortes:** los recortes (crops) y scripts citados se generaron en `/tmp` y no se conservaron; derivan de `gob1.jpg` y `lobby_left.jpg` de `referencias_pabellon_una/` (y de `campus_1.webp` para los recortes `c1_*`). Verificado con `ls` (2026-11-13): ninguno de los recortes citados existe en `referencias_pabellon_una/`.

> **Resumen:** propuesta de distribución de **todos los ambientes oficiales** de SS, N1, N2, N3 y N4 dentro del contorno real de 20 vértices (419.63 m², [03](03_geometria_general.md)). Cada recinto tiene vértices, área, dimensiones, NPT, altura, puertas, ventanas, acabados, equipamiento, aforo y etiqueta de confianza. Es para modelado posterior en Blender; **no es un plano oficial**. Solo la existencia de cada recinto en cada nivel es **Oficial** ([02](02_programa_arquitectonico.md), sección 1).

## 0. Cómo leer este documento

- **Etiquetas:** Oficial · Medido en foto · Inferido · Supuesto (leyenda en [README](README.md)). Si una propiedad no lleva etiqueta, es **Supuesto**.
- **Normas:** los valores normativos y su comprobación contra este diseño están en [12](12_normativa_aplicable.md). Las correcciones de aforo de la sección 6 siguen su criterio de redondeo a la baja.
- **Coordenadas:** x Este, y Norte, m, origen SO de la huella ([03](03_geometria_general.md), §1). Las plantas ASCII y las tablas de vértices están en [05](05_plantas_por_nivel.md).
- **Códigos:** `101`, `102` (aulas), `AM-101` (Aula Magna), `L-2xx` / `L-3xx` (laboratorios), `DC-201` (data center), `20x`/`30x`/`40x` (oficinas), `T-3xx`/`T-401` (terrazas). Son **propuesta (Supuesto)**. El código `L-101` aparece en la página de eventos de la EPIS (`sistemasunap.com.pe/events/e-2`, citada en la investigación previa) sin indicar edificio; no se adopta como convención confirmada.

## 1. Resumen ejecutivo

- **La lista oficial cabe en la huella, pero con áreas menores** que en el programa de [02](02_programa_arquitectonico.md): la suma de recintos por nivel es de 288.43 a 325.39 m² (contando vacíos y núcleo), frente a los 576 m² del plano 24 × 24 anterior. Las áreas por recinto están en la sección 9.
- **Núcleo vertical en una sola posición para SS–N4:** escalera (x 13.0–15.9, y 9.9–14.3), ascensor (x 16.4–18.4, y 12.5–14.3) y ducto (x 16.0–18.2, y 10.2–12.5). Está **sobre el grupo de equipos del satélite** (x 15–19, y 9–14.6). La posición de la versión anterior (SE, x 18–22, y 2–8) queda fuera del contorno.
- **Vestíbulo N1** (x 4.2–12.3, y 0.3–6.0) detrás del **vidrio fumé** de la fachada S; el **Aula Magna** (x 3.0–11.0, y 6.0–18.2) queda contigua, con **dos puertas** desde el vestíbulo, como muestra la foto de las placas AULA MAGNA.
- **Decisión que requiere confirmación humana:** las dos aulas de N1 quedan en **≈31 y ≈37 m²** (no 68 y 72 m²). La forma en “L” de la huella norte y la entrante SE no admiten más. Alternativas en la sección 9.
- **Terrazas:** N3 sobre el vestíbulo (x 8.0–12.3, y 0.3–6.0, bajo el vidrio fumé) y N4 sobre la oficina de Tutoría (x 4.2–8.0). N4 deja sin forjado el vacío de la terraza N3.
- **Área libre por nivel** (muros, huecos, pasillos residuales): de 94 a 131 m². Es reserva para instalaciones, shafts o cuartos técnicos (Supuesto).

## 2. Método

### 2.1 Fuentes y uso

| Fuente | Qué aportó | Tratamiento | Confianza |
|---|---|---|---|
| `referencias_pabellon_una/lobby_left.jpg` (1728 × 2560) | Vestíbulo: puerta AULA MAGNA, mampara de vidrio sobre la puerta, cielorraso de placas, letras, señales | Recortes ImageMagick (`lobby_ceiling`, `lobby_doorL`, `lobby_floor`); lectura de coordenadas en la imagen; escala con la puerta (2.10 m, supuesto) | Medido en foto (media) |
| `referencias_pabellon_una/campus_1.webp` (1920 × 1280) | Vestíbulo completo en plano frontal: dos puertas AULA MAGNA simétricas, muro de letras, placa de obra, emblemas, detector de humo, señalética | Recortes (`c1_ceiling`, `c1_leftdoor`, `c1_rightdoor`); perfil de brillo de juntas (solo control, muy ruidoso); conteo de módulos | Medido en foto (media) |
| `gob1.jpg`, `fb_1..fb_5`, `fb1_bottom`, `fb5_stair` (exterior) | Fachada S: vidrio fumé, panel gris opaco, piedra “7”, muro cortina de la torre izquierda, volumen blanco con ventanas, garaje a la derecha | Tomado de [10](10_frontis_detallado.md) y **proyectado** a la planta con offset 0 (ver 4) | Medido en foto (media) |
| `sat_z21_grid.png`, `overlay.png`, `sat_nuevo_z20.png` | Cubierta: grupo de equipos (centro-este), patio oscuro de la entrante SE, escalón del ala NE | Transformación de la rejilla (2.4) | Inferido (±1.5 m) |
| [02](02_programa_arquitectonico.md) §1 (gob.pe, 28/04/2021) | Lista de ambientes por nivel | Recintos obligatorios; textos verbatim en la sección 11 | Oficial |
| Internet (EPIS, 2026) | Aulas climatizadas, auditorio aislado, laboratorios de redes y ciberseguridad, accesibilidad, laboratorio de cloud/big data | Requisitos cualitativos; no aportan planta | Institucional (promocional, T2) / Inferido (ubicación) |

### 2.2 Transformación satélite → planta (Inferido)

La rejilla de `sat_z21_grid.png` tiene escala ≈27.6 px/m. El marcador PGI está en (960, 345) px y la rejilla mide este (+x) y sur (+y). Con los vértices V01 (0.0, 21.2) y V10 (25.1, 14.6) de [03](03_geometria_general.md) se obtiene:
- `x_planta = E + 11.2` y `y_planta = N + 16.1` (transformación **B**, revisada el 2026-11-13; la versión anterior `y = 14.1 + N` es la hipótesis **A**), con `N = −(py − 345)/27.6` (norte positivo). La prueba de imagen de la sección 2.2.1 favorece B.
- Control: el borde E de la cubierta (grilla +13.9 m E) corresponde a V10 (x = 25.1). El error de la versión inicial era ±1.5 m; la prueba de la sección 2.2.1 lo reduce a ±0.5 m.

Con la transformación B, el grupo de equipos de azotea (px 1060–1180, 330–480) queda en **x ≈ 14.3–19.0, y ≈ 11.2–16.6** (igual que [03](03_geometria_general.md) §2.3). Con la transformación A quedaba en x 14.8–19.1, y 9.2–14.6. **El grupo ya no queda encima del núcleo**: está 1.8 a 2.5 m al norte de él (ver sección 2.2.1 y C-20).

### 2.2.1 Prueba por imagen y decisión sobre el núcleo (C-20, 2026-11-13)

**Método.** Se segmentó el techo blanco de `referencias_pabellon_una/sat_z21_grid.png` (1920 × 690 px; brillo > 150 y saturación baja; se excluyen la interfaz de Google Maps y el rótulo). Se muestreó el polígono de 20 vértices de [03](03_geometria_general.md) §2 a 0.1 m y se buscó la traslación (y la escala) que maximiza la fracción del polígono cubierta por el techo. Script en una carpeta temporal fuera del repositorio.

| Hipótesis | Escala (px/m) | Desfase vertical efectivo (y = N + c) | Desfase en x (m) | Fracción del polígono cubierta por techo |
|---|---|---|---|---|
| A (c = 14.1) | 27.6 (declarada) | 14.6 | — | 0.756 |
| B (c = 16.1) | 27.6 (declarada) | 16.2 | −10.8 | 0.789 |
| A (c = 14.1) | 26.25 (ajustada) | 14.6 | — | 0.772 |
| B (c = 16.1) | 26.25 (ajustada) | 16.6 | −11.2 | 0.808 |

**Lectura.** B encaja mejor con las dos escalas (+0.03 de fracción). El desfase en x (−11.0 ± 0.4 m) confirma A-28 (`x = E + 11.2`). La incertidumbre es de ±0.5 m: la escala declarada (27.6) y la ajustada (26.25) difieren un 5 %, y el umbral no ve las sombras de la esquina NO y del patio SE, que están dentro del polígono. **Clasificación: Medido en imagen (ajuste); no es levantamiento.**

**Núcleo desplazado +2.0 m (B), comprobado con los recintos de [05](05_plantas_por_nivel.md) (N1; el núcleo es igual en todos los niveles):**

| Caso | Dentro del contorno | Solape con recintos N1 |
|---|---|---|
| Núcleo actual (escalera, ascensor, ducto) | Sí (0 m² fuera) | 0 m² |
| Escalera, ascensor y ducto +2.0 m (SS.HH. y enlace sin mover) | Sí | 9.8 m² (SS.HH. 5.9 m²; enlace de pasillo 4.0 m²) |
| Bloque completo +2.0 m (núcleo, SS.HH. y enlace) | Sí | 10.8 m² con el pasillo norte (x 11–19, y 18.4–20.4), que recorre los cinco niveles |

**Decisión: no se desplaza el núcleo en esta revisión.** Desplazarlo no es un cambio pequeño: obliga a rehacer el pasillo norte y a correr el Aula 101 en los cinco niveles. Opciones para la decisión (P-05):

1. Mantener el núcleo y tratar el cuarto de máquinas de azotea como elemento desplazado 1.8 a 2.5 m al norte. No cambia la planta.
2. Desplazar el bloque +2.0 m y rehacer el pasillo norte y el Aula 101 (cascada en cinco niveles).

**Recomendación técnica:** opción 1 hasta medir en sitio la distancia del muro S de la fachada a la caja de escalera (P-05, P-02). La posición del núcleo sigue **Supuesto**.

### 2.3 Reglas de diseño (aplicadas y comprobadas)

| Regla | Contenido | Comprobación |
|---|---|---|
| R1 | Todo recinto dentro del contorno, ≥ 0.20 m al perímetro (muro exterior de 0.20 m) | Muestreo de 0.05 m por recinto: 0 muestras fuera; distancia mínima al contorno 0.22–0.32 m (verificación 2026-11-13, áreas exactas) |
| R2 | Núcleo vertical idéntico en SS, N1, N2, N3 y N4 | Mismos vértices en los cinco niveles |
| R3 | SS.HH. apilados en la misma caja (x 13.0–16.4, y 14.3–18.4) en N1–N3; N4 con servicio no listado (Supuesto) | Mismo polígono |
| R4 | Pasillo vertical (x 11.0–13.0, y 6.0–18.4), pasillo norte (x 11.0–19.0, y 18.4–20.4), enlace (x 16.4–18.4, y 14.3–18.4) y pasillo SO (x 3.0–11.0, y 6.0–7.8, N2–N4). Anchos 2.0 m (SO 1.8 m) | Medido en el polígono |
| R5 | Vestíbulo N1 detrás de la fachada de vidrio fumé (x 8.0–12.3) | Coincidencia en planta |
| R6 | Aula Magna contigua al vestíbulo, con dos puertas de 1.20 m desde el vestíbulo y sin ventanas | Adyacencia calculada |
| R7 | Aulas, laboratorios, oficinas y salas con fachada exterior tienen ventanas; data center, depósitos, SS.HH. y Aula Magna no | Fachadas calculadas (contacto ≤ 1.0 m del contorno) |
| R8 | Terrazas N3 y N4 donde el frontis muestra retiros: sobre el vestíbulo y sobre la oficina de Tutoría | Coincidencia de vacíos y terrazas |
| R9 | Escalera exterior fuera del contorno (sobre la vereda, frente S) y llega al deck de N1 | [10](10_frontis_detallado.md) §5 |
| R10 | Ingreso de garaje en la esquina SE (x 16–18.9 de la fachada) | [10](10_frontis_detallado.md) §4.19 |

### 2.4 Comprobaciones automáticas

Scripts en `/tmp/distint_6yzC` (fuera del workspace). Resultados en la sección 10.

## 3. Análisis del vestíbulo (N1-7) a partir de las fotos

**Identificación (Inferido):** el muro de fondo con letras doradas “Ingeniería de Sistemas”, el escudo de la UNA y las dos puertas AULA MAGNA está en el vestíbulo de N1. Las fotos muestran la misma escena de dos ángulos. La vista de `campus_1.webp` es frontal; `lobby_left.jpg` es más cercana y en retrato.

| Elemento | Dato obtenido | Método | Confianza |
|---|---|---|---|
| Altura libre (piso a cielorraso) | **2.6–2.7 m** | Relación con la puerta: 2.10 m (supuesto) = 610 px en campus_1 (290 px/m) → cielorraso en y ≈ 320 px → 2.62 m; en lobby_left 552 px/m → 2.67 m | Medido en foto (media); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Módulo del cielorraso | **0.60 × 0.60 m**, juntas en T | Conteo de placas en el muro de fondo; coincide con la nota del trabajo | Medido en foto (media) |
| Muro de letras entre puertas | **4.3–4.8 m** (sin recorte de ejes) | Ancho en px del muro (≈1235 px ÷ 290 px/m = 4.3 m) y conteo de ≈8 módulos de 0.60 m (4.8 m) | Medido en foto (baja-media) |
| Puertas AULA MAGNA | Par de hojas de madera con paños de vidrio. **1.20–1.40 m** por par, hojas de 0.60–0.70 m | Escala de la puerta (2.10 m supuesto) | Medido en foto (baja-media) |
| Mampara de vidrio esmerilado sobre cada puerta | Desde el dintel de la puerta (~2.10 m) hasta el cielorraso, marco de aluminio | Foto | Medido en foto (media) |
| Placa “AULA MAGNA” | ≈0.20–0.26 m × 0.08–0.10 m, fondo claro y letra oscura, sobre el marco | Relación con el ancho de la hoja | Medido en foto (media) |
| Downlights | Ø ≈0.15–0.20 m, en la malla de placas (≈1 cada 2–3 módulos) | 60 px ÷ 290 px/m | Medido en foto (media) |
| Detector de humo | Blanco, cerca del centro del cielorraso | Foto | Medido en foto (alta) |
| Letras “Ingeniería de Sistemas” | ≈2.7 m de ancho × 0.4 m de alto, dorado | 790 px ÷ 290 px/m | Medido en foto (baja-media) |
| Escudo UNA dorado | ≈0.6 × 0.7 m | Relación con las letras | Medido en foto (baja) |
| Placa de obra | ≈0.5 × 0.35 m, metálica clara | Foto | Medido en foto (baja) |
| Señal S (zona segura) | ≈0.15 × 0.24 m, verde con letra blanca | Foto | Medido en foto (media) |
| Señal SALIDA | ≈0.25 × 0.15 m; flecha a la izquierda; una azul y una verde | Foto | Medido en foto (media) |
| Piso | Porcelanato claro (~0.60 m, juntas finas), muy reflectante | Foto | Medido en foto (baja-media) |
| Muros | Pintura blanca lisa, sin zócalo visible | Foto | Medido en foto (alta) |
| Mobiliario visible | Sillas metálicas (presentes para la foto), bandera del Perú con pie de madera oscura, estandarte de la EPIS | Foto | Medido en foto (alta) |
| Ventilación | No visible rejilla | Foto (ausencia) | Medido en foto (ausencia) |

**Dimensiones del vestíbulo en planta (adoptadas):** 8.10 × 5.70 m = **46.17 m²**, altura libre **2.70 m**. Su muro de fondo (norte) es el muro de letras entre las puertas. La medida de 8.1 m en x viene de la huella, no de la foto; la foto solo fija el muro (4.3–4.8 m) y la altura. En el plano adoptado el muro de letras mide **3.8 m** (entre puertas de 1.20 m), por debajo del 4.3–4.8 m de la foto: se adopta el valor geométrico y la diferencia queda en la sección 12.

**Doble altura:** el vidrio fumé de la fachada va de z 3.75 a 10.40 (doc. 10). La foto muestra una altura libre de 2.7 m en el vestíbulo. Se interpreta como **vacío doble altura N1–N2** delante del vestíbulo (ver 4 y C-17 en [08](08_supuestos_contradicciones_pendientes.md)).

## 4. Evidencia exterior y decisiones de planta

| Evidencia (fachada/cubierta) | Decisión de planta | Confianza |
|---|---|---|
| Vidrio fumé x 8.0–12.7, z 3.75–10.4 (doc. 10 §4.8) | Vestíbulo N1; vacío N2 (x 8.0–12.3, y 0.3–6.0); terraza N3 sobre el vacío | Medido en foto (vidrio); Inferido (uso) |
| Panel gris opaco x 0.5–8.2, z 3.75–7.2 (doc. 10 §4.7) | Oficina de Acreditación N2 (fachada S opaca, sin ventana) | Medido en foto (existencia); Inferido (uso) |
| Torre izquierda, muro cortina de 5 columnas, z 7.2–19.7 (doc. 10 §6.1) | Oficina de Tutoría N3 y terraza N4 en el frente O con fachada S de cortina (3 módulos de 1.10 m) | Medido en foto (media); Inferido (planta) |
| Piedra en “7”: banda z 10.4–12.0 (x 8.3–15.1) y pierna hasta z 2.8 (x 13.0–15.5) | Cierre NO del patio SE: el muro de la pierna va sobre el perímetro NO de la entrante (V12–V13) | Medido en foto (forma); Inferido (coincidencia en planta) |
| Volumen blanco de planta baja (x 13.5–15.5, z 0–2.8) | Muro ciego del patio en SS | Medido en foto (media) |
| Garaje a la derecha del frente, vano 2.6 × 2.2 m, a nivel de calle (x 16–18.9) | Ingreso vehicular SS-5 en la esquina SE (x 12.5–17.6, y 0.6–2.0) | Medido en foto (media) |
| Volumen blanco derecho con cuatro ventanas en su cara lateral (fb_3, x 18–20.6) | Fachada del patio del ala NE (ventanas hacia el patio, N1–N3 bloque NE) | Inferido (baja) |
| Balcón N4 (x 8.6–16.2, z 13.5–14.9) y franja azul N3 (z 11.6–13.5) | Terraza N4 sobre la oficina de Tutoría y cubierta libre N4 sobre la terraza N3 | Inferido (baja) |
| Equipos de azotea en el satélite (x 14.3–19.0, y 11.2–16.6 con la transformación B; sección 2.2.1) | Cuarto de máquinas del ascensor en azotea, **1.8 a 2.5 m al norte del núcleo** (Inferido) | Inferido (±0.5 m con B) |
| Entrante SE (patio oscuro en el satélite, x ≈13–19, y ≈2–9) | Patio abierto fuera del contorno; el bloque NE y el núcleo lo enfrentan por el sur y el oeste | Medido en foto (forma del contorno); Inferido (patio) |
| Escalera exterior de la fachada (x 0–13.4, desnivel 3.5–3.75 m) | Fuera del contorno, al sur de la vereda, proyección 5.5–7 m; llega al deck N1 a y ≈ 0 (no ocupa recinto) | Medido en foto (existencia); Inferido (proyección) |

## 5. Distribución vertical (qué hay encima de qué)

| Zona en planta | SS | N1 | N2 | N3 | N4 |
|---|---|---|---|---|---|
| Núcleo (escalera, ascensor, ducto) | igual | igual | igual | igual | igual |
| Caja de SS.HH. (x 13.0–16.4, y 14.3–18.4) | cuarto de instalaciones | SS.HH. V/M | SS.HH. V/M | SS.HH. V/M | SS.HH. (no listado) |
| Pasillo vertical (x 11–13) y norte (y 18.4–20.4) | pasillo | pasillo principal | pasillo principal | pasillo principal | pasillo principal |
| Bloque O alto (x 1.8–11, y 13–18.2) | playa | Aula Magna (y ≤ 18.2) | sala de trabajo / lab IA | sala de estudiantes | sala de docentes |
| Bloque O medio (x 1.8–11, y 7.8–13) | playa | Aula Magna (y ≥ 6) | sala de trabajo | sala de estudiantes | secretaría / cubículos |
| Bloque NE (x 18.4–22.6, y 10.1–17.6) | playa | aula 102 | lab sistemas informáticos | lab telecom y seguridad | Dir. Estudios / Dir. Departamento |
| Ala norte (x 8.9–18.6, y 20.4–24.8) | playa | aula 101 | data center | lab automatización | coordinación de investigación |
| Cajón NO (x 4.0–11.0, y 18.2–20.4) | depósito | cabina de sonido | depósito | cuarto técnico | depósito |
| Frente SO (x 4.2–8.0, y 0.3–6.0) | playa | vestíbulo | oficina de Acreditación | oficina de Tutoría | terraza |
| Frente SE (x 8.0–12.3, y 0.3–6.0) | playa / depósito | vestíbulo | vacío sobre vestíbulo | terraza | cubierta libre |

**Lectura:** el vacío de N2 y la terraza de N3 están sobre el vestíbulo; la oficina de Tutoría (N3) tiene encima la terraza N4; el bloque O de N2–N4 tiene piso completo sobre el Aula Magna de N1. El apoyo estructural de esta distribución es **Supuesto** ([03](03_geometria_general.md) §4 no se actualizó en esta tarea).

## 6. Por nivel

### 6.1 Semisótano (NPT 0.00)

suma de recintos 288.43 m² (incluye vacíos 0.00 m²); área libre/muros/huecos 131.20 m². Recintos: 8.

| ID | Recinto | Código | Área (m²) | NPT | Fachadas |
|---|---|---|---|---|---|
| SS-1 | Escalera principal | SS-E | 12.76 | +0.00 | sin fachada (interior) |
| SS-2 | Ascensor (hueco y cabina) | SS-A | 3.60 | +0.00 | sin fachada (interior) |
| SS-3 | Ducto de instalaciones | SS-D | 5.06 | +0.00 | sin fachada (interior) |
| SS-4 | Playa de estacionamiento | SS-4 | 181.53 | +0.00 | este (4.4 m), norte (4.2 m), sur (12.5 m), oeste (4.7 m) |
| SS-5 | Ingreso vehicular y maniobra interior | SS-5 | 7.14 | +0.00 | este (1.4 m), sur (5.1 m) |
| SS-6 | Depósito | SS-6 | 15.40 | +0.00 | sin fachada (interior) |
| SS-7 | Pasillo de acceso a núcleo (SS) | SS-P | 49.00 | +0.00 | este (2.0 m) |
| SS-8 | Cuarto de instalaciones (bombeo, tablero) | SS-I | 13.94 | +0.00 | sin fachada (interior) |

### SS-1 · Escalera principal
- **Texto oficial (02):** escaleras · **Código propuesto:** SS-E (Supuesto)
- **NPT:** +0.00 m (SS) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (13.00, 9.90)–(15.90, 14.30)
- **Área:** 12.76 m² (shoelace) · **Dimensiones:** 2.90 × 4.40 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo de acceso a núcleo (SS) (SS-7); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escalera de 2 tramos de 10 contrapasos, huella 0.28 m, ancho 1.20 m (Supuesto; doc. 06); baranda 1.00 m con pasamanos (Supuesto)
- **Adyacencias:** SS-7, SS-8
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

### SS-2 · Ascensor (hueco y cabina)
- **Texto oficial (02):** ducto de ascensor · **Código propuesto:** SS-A (Supuesto)
- **NPT:** +0.00 m (SS) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.40, 12.50)–(18.40, 14.30)
- **Área:** 3.60 m² (shoelace) · **Dimensiones:** 2.00 × 1.80 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo de acceso a núcleo (SS) (SS-7); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** cabina de referencia 1.10 × 1.40 m (Supuesto; doc. 06); puerta de cabina 0.90 m, depende de capacidad (C-23) (Supuesto)
- **Adyacencias:** SS-3, SS-4, SS-7
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

### SS-3 · Ducto de instalaciones
- **Texto oficial (02):** ducto · **Código propuesto:** SS-D (Supuesto)
- **NPT:** +0.00 m (SS) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.00, 10.20)–(18.20, 12.50)
- **Área:** 5.06 m² (shoelace) · **Dimensiones:** 2.20 × 2.30 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** sin puerta de uso; registros de inspección hacia el recinto vecino (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** SS-2
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### SS-4 · Playa de estacionamiento
- **Texto oficial (02):** playa de estacionamiento · **Código propuesto:** SS-4 (Supuesto)
- **NPT:** +0.00 m (SS) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (4.20, 0.30)–(12.50, 5.00); (3.40, 5.00)–(9.00, 18.20); (18.40, 10.10)–(22.60, 17.60); [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)]
- **Área:** 181.53 m² (shoelace) · **Dimensiones:** 8.30 × 4.70 m + 5.60 × 13.20 m + 4.20 × 7.50 m + polígono de 6 vértices
- **Fachadas (contacto con el perímetro o el patio):** este (4.4 m), norte (4.2 m), sur (12.5 m), oeste (4.7 m)
- **Puertas:** portón de garaje 2.60 × 2.20 m en fachada S a nivel de calle, en el extremo SE (Medido en foto; doc. 10 §4.19) · puerta 2.60 m hacia Ingreso vehicular y maniobra interior (SS-5); muro compartido de 1.4 m, centro en (12.50, 1.30); abre hacia el recinto de uso (Supuesto) · puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Depósito (SS-6); muro compartido de 5.0 m, centro en (6.50, 18.20); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Pasillo de acceso a núcleo (SS) (SS-7); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** ventilación alta en fachada (Supuesto); portón en fachada S (Medido en foto)
- **Acabados (Supuesto salvo indicado):** piso hormigón pulido gris (Supuesto; doc. 07); muro muro de hormigón visto (Supuesto); cielorraso losa vista, sin cielorraso (Supuesto); luz luminarias de techo (Supuesto)
- **Aforo:** 6 · método: plazas = área ÷ 27 m² por auto con circulación, redondeo a la baja (Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** plazas de auto 2.50 × 5.00 m (con circulación): 6 (Supuesto); columnas de hormigón (Supuesto); señalización de sentido y extintores (Supuesto)
- **Adyacencias:** SS-2, SS-5, SS-6, SS-7
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### SS-5 · Ingreso vehicular y maniobra interior
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** SS-5 (Supuesto)
- **NPT:** +0.00 m (SS) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (12.50, 0.60)–(17.60, 2.00)
- **Área:** 7.14 m² (shoelace) · **Dimensiones:** 5.10 × 1.40 m
- **Fachadas (contacto con el perímetro o el patio):** este (1.4 m), sur (5.1 m)
- **Puertas:** puerta 1.20 m hacia Playa de estacionamiento (SS-4); muro compartido de 1.4 m, centro en (12.50, 1.30); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** ventanas altas hacia el patio / exterior del borde (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario (circulación)
- **Adyacencias:** SS-4
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

### SS-6 · Depósito
- **Texto oficial (02):** depósito · **Código propuesto:** SS-6 (Supuesto)
- **NPT:** +0.00 m (SS) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (4.00, 18.20)–(11.00, 20.40)
- **Área:** 15.40 m² (shoelace) · **Dimensiones:** 7.00 × 2.20 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Playa de estacionamiento (SS-4); muro compartido de 5.0 m, centro en (6.50, 18.20); abre hacia el recinto de uso (Supuesto) · puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo de acceso a núcleo (SS) (SS-7); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cemento pulido (Supuesto); muro pintura o bloque visto (Supuesto); cielorraso losa vista con tubos (Supuesto); luz tubo LED (Supuesto)
- **Aforo:** no aplica · método: no aplica
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** estantería metálica 1.00 × 0.40 m: 4 (Supuesto); extintor 1 (Supuesto)
- **Adyacencias:** SS-4, SS-7
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### SS-7 · Pasillo de acceso a núcleo (SS)
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** SS-P (Supuesto)
- **NPT:** +0.00 m (SS) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (11.00, 6.00)–(13.00, 18.40); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40)
- **Área:** 49.00 m² (shoelace) · **Dimensiones:** 2.00 × 12.40 m + 8.00 × 2.00 m + 2.00 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** este (2.0 m)
- **Puertas:** puerta 1.20 m hacia Escalera principal (SS-1); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Ascensor (hueco y cabina) (SS-2); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Playa de estacionamiento (SS-4); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Depósito (SS-6); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Cuarto de instalaciones (bombeo, tablero) (SS-8); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** ventanas altas hacia el patio / exterior del borde (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario (circulación)
- **Adyacencias:** SS-1, SS-2, SS-4, SS-6, SS-8
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

### SS-8 · Cuarto de instalaciones (bombeo, tablero)
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** SS-I (Supuesto)
- **NPT:** +0.00 m (SS) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (13.00, 14.30)–(16.40, 18.40)
- **Área:** 13.94 m² (shoelace) · **Dimensiones:** 3.40 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo de acceso a núcleo (SS) (SS-7); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** tablero eléctrico 1 (Supuesto); bomba de agua y tanque hidroneumático 1 (Supuesto)
- **Adyacencias:** SS-1, SS-7
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### 6.2 Nivel 1 (NPT +3.50)

suma de recintos 312.13 m² (incluye vacíos 0.00 m²); área libre/muros/huecos 107.50 m². Recintos: 10.

| ID | Recinto | Código | Área (m²) | NPT | Fachadas |
|---|---|---|---|---|---|
| N1-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | +3.50 | sin fachada (interior) |
| N1-C2 | Ascensor (hueco) | ASC | 3.60 | +3.50 | sin fachada (interior) |
| N1-C3 | Ducto de instalaciones | DUC | 5.06 | +3.50 | sin fachada (interior) |
| N1-7 | Hall de ingreso (vestíbulo) | 101-H | 46.17 | +3.50 | sur (8.1 m), oeste (5.7 m) |
| N1-9 | Sala de conferencias - Aula Magna | AM-101 | 97.60 | +3.50 | sin fachada (interior) |
| N1-B | Cabina de sonido y video | AM-C | 15.40 | +3.50 | sin fachada (interior) |
| N1-8 | SS.HH. (varones / mujeres) | SSHH-N1 | 13.94 | +3.50 | sin fachada (interior) |
| N1-6 | Aula 101 (nombre de propuesta) | 101 | 37.10 | +3.50 | este (4.4 m) |
| N1-A | Aula 102 (nombre de propuesta) | 102 | 31.50 | +3.50 | norte (4.2 m), sur (4.2 m) |
| N1-4 | Pasillo principal N1 | P-N1 | 49.00 | +3.50 | este (2.0 m) |

### N1-C1 · Escalera principal (2 tramos de 10 contrapasos)
- **Texto oficial (02):** escaleras · **Código propuesto:** ESC (Supuesto)
- **NPT:** +3.50 m (N1) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (13.00, 9.90)–(15.90, 14.30)
- **Área:** 12.76 m² (shoelace) · **Dimensiones:** 2.90 × 4.40 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N1 (N1-4); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escalera de 2 tramos de 10 contrapasos, huella 0.28 m, ancho 1.20 m (Supuesto; doc. 06); baranda 1.00 m con pasamanos (Supuesto)
- **Adyacencias:** N1-8, N1-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N1-C2 · Ascensor (hueco)
- **Texto oficial (02):** ducto de ascensor · **Código propuesto:** ASC (Supuesto)
- **NPT:** +3.50 m (N1) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.40, 12.50)–(18.40, 14.30)
- **Área:** 3.60 m² (shoelace) · **Dimensiones:** 2.00 × 1.80 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N1 (N1-4); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** cabina de referencia 1.10 × 1.40 m (Supuesto; doc. 06); puerta de cabina 0.90 m, depende de capacidad (C-23) (Supuesto)
- **Adyacencias:** N1-C3, N1-A, N1-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N1-C3 · Ducto de instalaciones
- **Texto oficial (02):** ducto · **Código propuesto:** DUC (Supuesto)
- **NPT:** +3.50 m (N1) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.00, 10.20)–(18.20, 12.50)
- **Área:** 5.06 m² (shoelace) · **Dimensiones:** 2.20 × 2.30 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** sin puerta de uso; registros de inspección hacia el recinto vecino (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N1-C2
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N1-7 · Hall de ingreso (vestíbulo)
- **Texto oficial (02):** no listado (hall; foto de lobby) · **Código propuesto:** 101-H (Supuesto)
- **NPT:** +3.50 m (N1) · **altura libre 2.70 m (Medido en foto: 2.6–2.7 m; ver sección 3)**
- **Vértices (x, y, m):** (4.20, 0.30)–(12.30, 6.00)
- **Área:** 46.17 m² (shoelace) · **Dimensiones:** 8.10 × 5.70 m
- **Fachadas (contacto con el perímetro o el patio):** sur (8.1 m), oeste (5.7 m)
- **Puertas:** puerta principal doble 1.80 m en fachada S (vidrio) en x 8.0–9.8 (Supuesto; sobre la fachada fumé, doc. 10); acceso desde escalera exterior · dos puertas de 1.20 m hacia el Aula Magna (N1-9), una a cada lado del muro de letras (Medido en foto; C-14) · puerta 1.20 m hacia Pasillo principal N1 (N1-4); muro compartido de 1.3 m, centro en (11.65, 6.00); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada S: vidrio fumé con 4 columnas y 5 hileras (Medido en foto); fachada O: panel gris opaco del podio (Medido en foto, doc. 10 §4.3)
- **Acabados (Supuesto salvo indicado):** piso porcelanato claro pulido (Medido en foto, media); muro pintura blanca lisa (Medido en foto, alta); letras doradas y escudo en el muro de fondo (Medido en foto); cielorraso placas 0.60 × 0.60 m con downlights (Medido en foto, media); luz downlights circulares Ø ≈0.15–0.20 m (Medido en foto)
- **Aforo:** 30 · método: sin dato oficial; referencia de espera 1 persona/1.5 m², redondeo a la baja = 30 (Supuesto). Corregido de 31
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sillas metálicas de espera: 6 (Medido en foto: sillas metálicas); mostrador de recepción 1.60 × 0.60 m: 1 (Supuesto); asta de bandera del Perú con pie de madera oscura: 1 (Medido en foto); placa de obra y letras doradas en el muro de fondo: 1 conjunto (Medido en foto); señalización SALIDA y zona segura: 4 (Medido en foto)
- **Adyacencias:** N1-9, N1-4
- **Evidencia y confianza:** Medido en foto (existencia del vestíbulo, letras, placa AULA MAGNA, puertas, señalética) · Supuesto (planta y medidas) · Inferido (posición respecto al frontis)

### N1-9 · Sala de conferencias - Aula Magna
- **Texto oficial (02):** sala de conferencias con control de sonido y video · **Código propuesto:** AM-101 (Supuesto)
- **NPT:** +3.50 m (N1) · **altura libre 3.50 m (altura de referencia; Supuesto)**
- **Vértices (x, y, m):** (3.00, 6.00)–(11.00, 18.20)
- **Área:** 97.60 m² (shoelace) · **Dimensiones:** 8.00 × 12.20 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** dos puertas de 1.20 m desde el vestíbulo (N1-7), una a cada lado del muro de letras; muro compartido de 6.8 m con el vestíbulo (Medido en foto: dos placas AULA MAGNA; C-14) · nota: puerta no recíproca, ver C-26 en [08](08_supuestos_contradicciones_pendientes.md)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso alfombra o vinílico acústico (Supuesto); muro paneles acústicos perforados en tonos oscuros (Supuesto); cielorraso placas acústicas 0.60 × 0.60 m (Supuesto); luz downlight y luz escénica sobre el estrado (Supuesto)
- **Aforo:** 85 · método: butacas: (área − estrado 12 m²) ÷ 1.0 m² por butaca con pasillos (Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** butacas fijas 0.55 × 0.55 m: 85 (Supuesto; (97.60 − 12) ÷ 1.0 = 85.6, redondeado a la baja); estrado o tarima 4.00 × 1.20 m: 1 (Supuesto); pantalla grande y proyector: 1 cada uno; cabina de sonido y video (ver N1-B)
- **Adyacencias:** N1-7, N1-B, N1-4
- **Evidencia y confianza:** Oficial (sala de conferencias con control de sonido y video) · Medido en foto (placa AULA MAGNA en puerta) · Inferido (asignación de la placa a esta sala y ubicación) · Supuesto (planta)

### N1-B · Cabina de sonido y video
- **Texto oficial (02):** control de sonido y video (depósito Supuesto) · **Código propuesto:** AM-C (Supuesto)
- **NPT:** +3.50 m (N1) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (4.00, 18.20)–(11.00, 20.40)
- **Área:** 15.40 m² (shoelace) · **Dimensiones:** 7.00 × 2.20 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N1 (N1-4); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N1-9, N1-6, N1-4
- **Evidencia y confianza:** Oficial (2 aulas / control de sonido y video; número de aula Supuesto) · Supuesto (planta y medidas)

### N1-8 · SS.HH. (varones / mujeres)
- **Texto oficial (02):** SS.HH. · **Código propuesto:** SSHH-N1 (Supuesto)
- **NPT:** +3.50 m (N1) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (13.00, 14.30)–(16.40, 18.40)
- **Área:** 13.94 m² (shoelace) · **Dimensiones:** 3.40 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N1 (N1-4); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N1-C1, N1-4
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### N1-6 · Aula 101 (nombre de propuesta)
- **Texto oficial (02):** 2 aulas · **Código propuesto:** 101 (Supuesto)
- **NPT:** +3.50 m (N1) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)]
- **Área:** 37.10 m² (shoelace) · **Dimensiones:** polígono de 6 vértices
- **Fachadas (contacto con el perímetro o el patio):** este (4.4 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N1 (N1-4); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada este (4.4 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o vinílico claro (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz tubo LED o downlight (Supuesto)
- **Aforo:** 24 · método: área ÷ 1.5 m² por alumno, redondeo a la baja (criterio de 02; Supuesto). Corregido de 25; ver [12](12_normativa_aplicable.md) §2.1
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** carpetas universitarias 0.70 × 0.50 m: 24 (Supuesto); escritorio docente 1.20 × 0.60 m: 1; pizarra o pantalla 2.40 × 1.20 m: 1; proyector 0.30 × 0.25 m: 1
- **Adyacencias:** N1-B, N1-4
- **Evidencia y confianza:** Oficial (2 aulas / control de sonido y video; número de aula Supuesto) · Supuesto (planta y medidas)

### N1-A · Aula 102 (nombre de propuesta)
- **Texto oficial (02):** 2 aulas · **Código propuesto:** 102 (Supuesto)
- **NPT:** +3.50 m (N1) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (18.40, 10.10)–(22.60, 17.60)
- **Área:** 31.50 m² (shoelace) · **Dimensiones:** 4.20 × 7.50 m
- **Fachadas (contacto con el perímetro o el patio):** norte (4.2 m), sur (4.2 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N1 (N1-4); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada norte (4.2 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1); fachada sur (4.2 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o vinílico claro (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz tubo LED o downlight (Supuesto)
- **Aforo:** 21 · método: área ÷ 1.5 m² por alumno (criterio de 02; Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** carpetas universitarias 0.70 × 0.50 m: 21 (Supuesto); escritorio docente 1.20 × 0.60 m: 1; pizarra o pantalla 2.40 × 1.20 m: 1; proyector 0.30 × 0.25 m: 1
- **Adyacencias:** N1-C2, N1-4
- **Evidencia y confianza:** Oficial (2 aulas / control de sonido y video; número de aula Supuesto) · Supuesto (planta y medidas)

### N1-4 · Pasillo principal N1
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** P-N1 (Supuesto)
- **NPT:** +3.50 m (N1) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (11.00, 6.00)–(13.00, 18.40); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40)
- **Área:** 49.00 m² (shoelace) · **Dimensiones:** 2.00 × 12.40 m + 8.00 × 2.00 m + 2.00 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** este (2.0 m)
- **Puertas:** puerta 1.20 m hacia Escalera principal (2 tramos de 10 contrapasos) (N1-C1); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Ascensor (hueco) (N1-C2); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Hall de ingreso (vestíbulo) (N1-7); muro compartido de 1.3 m, centro en (11.65, 6.00); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Sala de conferencias - Aula Magna (N1-9); muro compartido de 12.2 m, centro en (11.00, 12.10); abre hacia el recinto de uso (Supuesto) · nota: puerta no recíproca, ver C-26 en [08](08_supuestos_contradicciones_pendientes.md) · puerta 1.20 m hacia Cabina de sonido y video (N1-B); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia SS.HH. (varones / mujeres) (N1-8); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Aula 101 (nombre de propuesta) (N1-6); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Aula 102 (nombre de propuesta) (N1-A); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** ventanas altas hacia el patio / exterior del borde (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario (circulación)
- **Adyacencias:** N1-C1, N1-C2, N1-7, N1-9, N1-B, N1-8, N1-6, N1-A
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

### 6.3 Nivel 2 (NPT +7.00)

suma de recintos 323.32 m² (incluye vacíos 24.51 m²); área libre/muros/huecos 96.31 m². Recintos: 12.

| ID | Recinto | Código | Área (m²) | NPT | Fachadas |
|---|---|---|---|---|---|
| N2-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | +7.00 | sin fachada (interior) |
| N2-C2 | Ascensor (hueco) | ASC | 3.60 | +7.00 | sin fachada (interior) |
| N2-C3 | Ducto de instalaciones | DUC | 5.06 | +7.00 | sin fachada (interior) |
| N2-6 | Oficina de Acreditación | 202 | 21.66 | +7.00 | sur (3.8 m), oeste (5.7 m) |
| N2-V | Vacío sobre vestíbulo (doble altura) | V-N2 | 24.51 | +7.00 | sur (4.3 m) |
| N2-5 | Sala de trabajo de estudiantes | 201 | 45.89 | +7.00 | oeste (5.3 m) |
| N2-A | Laboratorio de Inteligencia Artificial | L-201 | 48.50 | +7.00 | oeste (5.1 m) |
| N2-B | Laboratorio de Sistemas Informáticos | L-202 | 31.50 | +7.00 | norte (4.2 m), sur (4.2 m) |
| N2-C | Data center (laboratorio de sistemas informáticos) | DC-201 | 37.10 | +7.00 | este (4.4 m) |
| N2-7 | Depósito | 203 | 15.40 | +7.00 | sin fachada (interior) |
| N2-9 | SS.HH. (varones / mujeres) | SSHH-N2 | 13.94 | +7.00 | sin fachada (interior) |
| N2-4 | Pasillo principal N2 | P-N2 | 63.40 | +7.00 | este (2.0 m), oeste (1.8 m) |

### N2-C1 · Escalera principal (2 tramos de 10 contrapasos)
- **Texto oficial (02):** escaleras · **Código propuesto:** ESC (Supuesto)
- **NPT:** +7.00 m (N2) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (13.00, 9.90)–(15.90, 14.30)
- **Área:** 12.76 m² (shoelace) · **Dimensiones:** 2.90 × 4.40 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N2 (N2-4); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escalera de 2 tramos de 10 contrapasos, huella 0.28 m, ancho 1.20 m (Supuesto; doc. 06); baranda 1.00 m con pasamanos (Supuesto)
- **Adyacencias:** N2-9, N2-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N2-C2 · Ascensor (hueco)
- **Texto oficial (02):** ducto de ascensor · **Código propuesto:** ASC (Supuesto)
- **NPT:** +7.00 m (N2) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.40, 12.50)–(18.40, 14.30)
- **Área:** 3.60 m² (shoelace) · **Dimensiones:** 2.00 × 1.80 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N2 (N2-4); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** cabina de referencia 1.10 × 1.40 m (Supuesto; doc. 06); puerta de cabina 0.90 m, depende de capacidad (C-23) (Supuesto)
- **Adyacencias:** N2-C3, N2-B, N2-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N2-C3 · Ducto de instalaciones
- **Texto oficial (02):** ducto · **Código propuesto:** DUC (Supuesto)
- **NPT:** +7.00 m (N2) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.00, 10.20)–(18.20, 12.50)
- **Área:** 5.06 m² (shoelace) · **Dimensiones:** 2.20 × 2.30 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** sin puerta de uso; registros de inspección hacia el recinto vecino (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N2-C2
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N2-6 · Oficina de Acreditación
- **Texto oficial (02):** oficina de Acreditación · **Código propuesto:** 202 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (4.20, 0.30)–(8.00, 6.00)
- **Área:** 21.66 m² (shoelace) · **Dimensiones:** 3.80 × 5.70 m
- **Fachadas (contacto con el perímetro o el patio):** sur (3.8 m), oeste (5.7 m)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N2 (N2-4); muro compartido de 3.8 m, centro en (6.10, 6.00); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada S: panel gris opaco (cuerpo gris N1–N2 de doc. 10 §4.7; sin ventana); fachada O: ventana módulo 1.10 m (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso cerámica o alfombra en oficinas (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 2 · método: 9.5 m²/persona (A.040 Cuadro 3, copia secundaria), redondeo a la baja
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escritorio 1.40 × 0.70 m: 4; archivador 0.90 × 0.45 × 1.30 m: 2 (Supuesto); mesa de atención o mostrador: 1 (Supuesto)
- **Adyacencias:** N2-V, N2-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N2-V · Vacío sobre vestíbulo (doble altura)
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** V-N2 (Supuesto)
- **NPT:** +7.00 m (N2) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (8.00, 0.30)–(12.30, 6.00)
- **Área:** 24.51 m² (shoelace) · **Dimensiones:** 4.30 × 5.70 m
- **Fachadas (contacto con el perímetro o el patio):** sur (4.3 m)
- **Puertas:** sin puerta (vacío sin piso)
- **Ventanas:** abierto al cielo; sin ventana; baranda o vidrio fumé en el borde (Medido en foto para el fumé)
- **Acabados (Supuesto salvo indicado):** piso no hay forjado en este tramo (Inferido, doc. 10); muro vidrio fumé en fachada S (Medido en foto, doc. 10); cielorraso sin cielorraso (vacío); luz luz natural por el vidrio fumé
- **Aforo:** no aplica · método: no aplica
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario
- **Adyacencias:** N2-6, N2-4
- **Evidencia y confianza:** Inferido (vacío o terraza según vidrio fumé z 3.75–10.4 y alturas del frontis) · Supuesto (planta)

### N2-5 · Sala de trabajo de estudiantes
- **Texto oficial (02):** sala de trabajo de estudiantes · **Código propuesto:** 201 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(2.60, 7.80), (11.00, 7.80), (11.00, 13.00), (1.75, 13.00)]
- **Área:** 45.89 m² (shoelace) · **Dimensiones:** polígono de 4 vértices
- **Fachadas (contacto con el perímetro o el patio):** oeste (5.3 m)
- **Puertas:** puerta 1.00 m hacia Pasillo principal N2 (N2-4); muro compartido de 8.0 m, centro en (7.00, 7.80); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada oeste (5.3 m): 5 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso porcelanato (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 30 · método: área ÷ 1.5 m² por puesto, redondeo a la baja (Supuesto). Corregido de 31
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** puestos sentados: 31 (Supuesto); mesa colectiva 1.20 × 2.40 m (6 puestos): 5 (Supuesto); estantería lineal 0.40 × 2.00 m: 2 (Supuesto); tomacorrientes en mesas (Supuesto)
- **Adyacencias:** N2-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N2-A · Laboratorio de Inteligencia Artificial
- **Texto oficial (02):** laboratorio de inteligencia artificial · **Código propuesto:** L-201 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(1.80, 13.20), (11.00, 13.20), (11.00, 18.20), (0.80, 18.20)]
- **Área:** 48.50 m² (shoelace) · **Dimensiones:** polígono de 4 vértices
- **Fachadas (contacto con el perímetro o el patio):** oeste (5.1 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N2 (N2-4); muro compartido de 5.0 m, centro en (11.00, 15.70); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada oeste (5.1 m): 5 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso vinílico antiestático (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m y tubo LED (Supuesto); luz tubo LED 0.60 m (Supuesto)
- **Aforo:** 16 · método: área ÷ 3.0 m² por puesto (criterio de 02; Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** puestos de cómputo (mesa 1.40 × 0.70 m, una mesa por 2 puestos): 16 puestos / 8 mesas; silla giratoria 0.55 × 0.55 m: 16; escritorio docente 1.20 × 0.60 m: 1; proyector y pantalla: 1 cada uno
- **Adyacencias:** N2-7, N2-4
- **Evidencia y confianza:** Oficial (nombre) · Supuesto (planta, tamaño, aforo, equipo)

### N2-B · Laboratorio de Sistemas Informáticos
- **Texto oficial (02):** laboratorio de sistemas informáticos (data center) · **Código propuesto:** L-202 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (18.40, 10.10)–(22.60, 17.60)
- **Área:** 31.50 m² (shoelace) · **Dimensiones:** 4.20 × 7.50 m
- **Fachadas (contacto con el perímetro o el patio):** norte (4.2 m), sur (4.2 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N2 (N2-4); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada norte (4.2 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1); fachada sur (4.2 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso vinílico antiestático (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m y tubo LED (Supuesto); luz tubo LED 0.60 m (Supuesto)
- **Aforo:** 10 · método: área ÷ 3.0 m² por puesto, redondeo a la baja (criterio de 02; Supuesto). Corregido de 11
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** puestos de cómputo (mesa 1.40 × 0.70 m, una mesa por 2 puestos): 11 puestos / 6 mesas; silla giratoria 0.55 × 0.55 m: 11; escritorio docente 1.20 × 0.60 m: 1; proyector y pantalla: 1 cada uno
- **Adyacencias:** N2-C2, N2-4
- **Evidencia y confianza:** Oficial (nombre) · Supuesto (planta, tamaño, aforo, equipo)

### N2-C · Data center (laboratorio de sistemas informáticos)
- **Texto oficial (02):** laboratorio de sistemas informáticos (data center) · **Código propuesto:** DC-201 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 3.00 m (incluye 0.30 m de piso técnico; Supuesto)**
- **Vértices (x, y, m):** [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)]
- **Área:** 37.10 m² (shoelace) · **Dimensiones:** polígono de 6 vértices
- **Fachadas (contacto con el perímetro o el patio):** este (4.4 m)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N2 (N2-4); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (muro E y N opacos; recomendado en 02)
- **Acabados (Supuesto salvo indicado):** piso piso técnico 0.30 m con losetas 0.60 m (Supuesto); muro pintura blanca o panel metálico (Supuesto); cielorraso sin cielorraso; losa vista y tubos LED (Supuesto); luz tubo LED y emergencia (Supuesto)
- **Aforo:** no aplica · método: no aplica (personal mínimo)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** rack de 42 U 0.60 × 1.00 × 2.00 m: 7 (Supuesto); UPS 1 (Supuesto); equipos de precisión de climatización 2 (Supuesto); extinción de incendios limpia 1 sistema (Supuesto)
- **Adyacencias:** N2-7, N2-4
- **Evidencia y confianza:** Oficial (nombre) · Supuesto (planta, tamaño, aforo, equipo)

### N2-7 · Depósito
- **Texto oficial (02):** depósito · **Código propuesto:** 203 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (4.00, 18.20)–(11.00, 20.40)
- **Área:** 15.40 m² (shoelace) · **Dimensiones:** 7.00 × 2.20 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N2 (N2-4); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cemento pulido (Supuesto); muro pintura o bloque visto (Supuesto); cielorraso losa vista con tubos (Supuesto); luz tubo LED (Supuesto)
- **Aforo:** no aplica · método: no aplica
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** estantería metálica 1.00 × 0.40 m: 4 (Supuesto); extintor 1 (Supuesto)
- **Adyacencias:** N2-A, N2-C, N2-4
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### N2-9 · SS.HH. (varones / mujeres)
- **Texto oficial (02):** SS.HH. · **Código propuesto:** SSHH-N2 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (13.00, 14.30)–(16.40, 18.40)
- **Área:** 13.94 m² (shoelace) · **Dimensiones:** 3.40 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N2 (N2-4); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N2-C1, N2-4
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### N2-4 · Pasillo principal N2
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** P-N2 (Supuesto)
- **NPT:** +7.00 m (N2) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (11.00, 6.00)–(13.00, 18.40); (3.00, 6.00)–(11.00, 7.80); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40)
- **Área:** 63.40 m² (shoelace) · **Dimensiones:** 2.00 × 12.40 m + 8.00 × 1.80 m + 8.00 × 2.00 m + 2.00 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** este (2.0 m), oeste (1.8 m)
- **Puertas:** puerta 1.20 m hacia Escalera principal (2 tramos de 10 contrapasos) (N2-C1); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Ascensor (hueco) (N2-C2); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Oficina de Acreditación (N2-6); muro compartido de 3.8 m, centro en (6.10, 6.00); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Sala de trabajo de estudiantes (N2-5); muro compartido de 8.0 m, centro en (7.00, 7.80); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Laboratorio de Inteligencia Artificial (N2-A); muro compartido de 5.0 m, centro en (11.00, 15.70); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Laboratorio de Sistemas Informáticos (N2-B); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Data center (laboratorio de sistemas informáticos) (N2-C); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Depósito (N2-7); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia SS.HH. (varones / mujeres) (N2-9); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** ventanas altas hacia el patio / exterior del borde (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario (circulación)
- **Adyacencias:** N2-C1, N2-C2, N2-6, N2-V, N2-5, N2-A, N2-B, N2-C, N2-7, N2-9
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

### 6.4 Nivel 3 (NPT +10.50)

suma de recintos 325.39 m² (incluye vacíos 0.00 m²); área libre/muros/huecos 94.24 m². Recintos: 11.

| ID | Recinto | Código | Área (m²) | NPT | Fachadas |
|---|---|---|---|---|---|
| N3-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | +10.50 | sin fachada (interior) |
| N3-C2 | Ascensor (hueco) | ASC | 3.60 | +10.50 | sin fachada (interior) |
| N3-C3 | Ducto de instalaciones | DUC | 5.06 | +10.50 | sin fachada (interior) |
| N3-6 | Oficina de Tutoría | 302 | 21.66 | +10.50 | sur (3.8 m), oeste (5.7 m) |
| N3-T | Terraza (abierta) | T-301 | 24.51 | +10.50 | sur (4.3 m) |
| N3-5 | Sala de estudiantes | 301 | 96.46 | +10.50 | oeste (10.6 m) |
| N3-9 | Laboratorio de Automatización y Control | L-301 | 37.10 | +10.50 | este (4.4 m) |
| N3-A | Laboratorio de Telecomunicaciones y Seguridad de Datos | L-302 | 31.50 | +10.50 | norte (4.2 m), sur (4.2 m) |
| N3-8 | SS.HH. (varones / mujeres) | SSHH-N3 | 13.94 | +10.50 | sin fachada (interior) |
| N3-7 | Cuarto técnico (no listado) | 303-I | 15.40 | +10.50 | sin fachada (interior) |
| N3-4 | Pasillo principal N3 | P-N3 | 63.40 | +10.50 | este (2.0 m), oeste (1.8 m) |

### N3-C1 · Escalera principal (2 tramos de 10 contrapasos)
- **Texto oficial (02):** escaleras · **Código propuesto:** ESC (Supuesto)
- **NPT:** +10.50 m (N3) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (13.00, 9.90)–(15.90, 14.30)
- **Área:** 12.76 m² (shoelace) · **Dimensiones:** 2.90 × 4.40 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N3 (N3-4); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escalera de 2 tramos de 10 contrapasos, huella 0.28 m, ancho 1.20 m (Supuesto; doc. 06); baranda 1.00 m con pasamanos (Supuesto)
- **Adyacencias:** N3-8, N3-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N3-C2 · Ascensor (hueco)
- **Texto oficial (02):** ducto de ascensor · **Código propuesto:** ASC (Supuesto)
- **NPT:** +10.50 m (N3) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.40, 12.50)–(18.40, 14.30)
- **Área:** 3.60 m² (shoelace) · **Dimensiones:** 2.00 × 1.80 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N3 (N3-4); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** cabina de referencia 1.10 × 1.40 m (Supuesto; doc. 06); puerta de cabina 0.90 m, depende de capacidad (C-23) (Supuesto)
- **Adyacencias:** N3-C3, N3-A, N3-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N3-C3 · Ducto de instalaciones
- **Texto oficial (02):** ducto · **Código propuesto:** DUC (Supuesto)
- **NPT:** +10.50 m (N3) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.00, 10.20)–(18.20, 12.50)
- **Área:** 5.06 m² (shoelace) · **Dimensiones:** 2.20 × 2.30 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** sin puerta de uso; registros de inspección hacia el recinto vecino (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N3-C2
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N3-6 · Oficina de Tutoría
- **Texto oficial (02):** oficina de Tutoría · **Código propuesto:** 302 (Supuesto)
- **NPT:** +10.50 m (N3) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (4.20, 0.30)–(8.00, 6.00)
- **Área:** 21.66 m² (shoelace) · **Dimensiones:** 3.80 × 5.70 m
- **Fachadas (contacto con el perímetro o el patio):** sur (3.8 m), oeste (5.7 m)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N3 (N3-4); muro compartido de 3.8 m, centro en (6.10, 6.00); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada S: muro cortina de la torre izquierda, módulo 1.10 × 0.85 m (Medido en foto, doc. 10 §6.1; 3 módulos en 3.8 m); fachada O: módulo 1.10 m (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso cerámica o alfombra en oficinas (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 2 · método: 9.5 m²/persona (A.040 Cuadro 3, copia secundaria), redondeo a la baja
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escritorio 1.40 × 0.70 m: 4; archivador 0.90 × 0.45 × 1.30 m: 2 (Supuesto); mesa de atención o mostrador: 1 (Supuesto)
- **Adyacencias:** N3-T, N3-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N3-T · Terraza (abierta)
- **Texto oficial (02):** terraza · **Código propuesto:** T-301 (Supuesto)
- **NPT:** +10.50 m (N3) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (8.00, 0.30)–(12.30, 6.00)
- **Área:** 24.51 m² (shoelace) · **Dimensiones:** 4.30 × 5.70 m
- **Fachadas (contacto con el perímetro o el patio):** sur (4.3 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N3 (N3-4); muro compartido de 3.0 m, centro en (9.50, 6.00); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** abierto al cielo; sin ventana; baranda o vidrio fumé en el borde (Medido en foto para el fumé)
- **Acabados (Supuesto salvo indicado):** piso hormigón o cerámica exterior (Supuesto); muro baranda perimetral de 1.00 m (Supuesto; doc. 06); cielorraso al aire libre; luz exterior (Supuesto)
- **Aforo:** no aplica · método: no estimado (aforo de paso)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** baranda perimetral 1.00 m (Supuesto); bancas 2 (Supuesto)
- **Adyacencias:** N3-6, N3-4
- **Evidencia y confianza:** Oficial (existencia de terraza) · Inferido (posición sobre el vestíbulo y la oficina de Tutoría) · Supuesto (planta, baranda)
- **Nota:** losa de la terraza sobre el vacío N2-V sin apoyo estructural documentado (vigas o voladizo); ver P-25 en [08](08_supuestos_contradicciones_pendientes.md).

### N3-5 · Sala de estudiantes
- **Texto oficial (02):** sala de estudiantes · **Código propuesto:** 301 (Supuesto)
- **NPT:** +10.50 m (N3) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(2.60, 7.80), (11.00, 7.80), (11.00, 18.20), (0.80, 18.20), (1.75, 13.00)]
- **Área:** 96.46 m² (shoelace) · **Dimensiones:** polígono de 5 vértices
- **Fachadas (contacto con el perímetro o el patio):** oeste (10.6 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N3 (N3-4); muro compartido de 10.4 m, centro en (11.00, 13.00); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada oeste (10.6 m): 10 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso porcelanato (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 64 · método: área ÷ 1.5 m² por puesto (Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** puestos sentados: 64 (Supuesto); mesa colectiva 1.20 × 2.40 m (6 puestos): 11 (Supuesto); estantería lineal 0.40 × 2.00 m: 2 (Supuesto); tomacorrientes en mesas (Supuesto)
- **Adyacencias:** N3-7, N3-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N3-9 · Laboratorio de Automatización y Control
- **Texto oficial (02):** laboratorio de automatización y control · **Código propuesto:** L-301 (Supuesto)
- **NPT:** +10.50 m (N3) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)]
- **Área:** 37.10 m² (shoelace) · **Dimensiones:** polígono de 6 vértices
- **Fachadas (contacto con el perímetro o el patio):** este (4.4 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N3 (N3-4); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada este (4.4 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso vinílico antiestático (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m y tubo LED (Supuesto); luz tubo LED 0.60 m (Supuesto)
- **Aforo:** 12 · método: área ÷ 3.0 m² por puesto (criterio de 02; Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** puestos de cómputo (mesa 1.40 × 0.70 m, una mesa por 2 puestos): 12 puestos / 6 mesas; silla giratoria 0.55 × 0.55 m: 12; escritorio docente 1.20 × 0.60 m: 1; proyector y pantalla: 1 cada uno
- **Adyacencias:** N3-7, N3-4
- **Evidencia y confianza:** Oficial (nombre) · Supuesto (planta, tamaño, aforo, equipo)

### N3-A · Laboratorio de Telecomunicaciones y Seguridad de Datos
- **Texto oficial (02):** laboratorio de telecomunicaciones y seguridad de datos · **Código propuesto:** L-302 (Supuesto)
- **NPT:** +10.50 m (N3) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (18.40, 10.10)–(22.60, 17.60)
- **Área:** 31.50 m² (shoelace) · **Dimensiones:** 4.20 × 7.50 m
- **Fachadas (contacto con el perímetro o el patio):** norte (4.2 m), sur (4.2 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N3 (N3-4); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada norte (4.2 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1); fachada sur (4.2 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso vinílico antiestático (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m y tubo LED (Supuesto); luz tubo LED 0.60 m (Supuesto)
- **Aforo:** 10 · método: área ÷ 3.0 m² por puesto, redondeo a la baja (criterio de 02; Supuesto). Corregido de 11
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** puestos de cómputo (mesa 1.40 × 0.70 m, una mesa por 2 puestos): 11 puestos / 6 mesas; silla giratoria 0.55 × 0.55 m: 11; escritorio docente 1.20 × 0.60 m: 1; proyector y pantalla: 1 cada uno
- **Adyacencias:** N3-C2, N3-4
- **Evidencia y confianza:** Oficial (nombre) · Supuesto (planta, tamaño, aforo, equipo)

### N3-8 · SS.HH. (varones / mujeres)
- **Texto oficial (02):** SS.HH. · **Código propuesto:** SSHH-N3 (Supuesto)
- **NPT:** +10.50 m (N3) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (13.00, 14.30)–(16.40, 18.40)
- **Área:** 13.94 m² (shoelace) · **Dimensiones:** 3.40 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N3 (N3-4); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N3-C1, N3-4
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### N3-7 · Cuarto técnico (no listado)
- **Texto oficial (02):** no listado (cuarto técnico) · **Código propuesto:** 303-I (Supuesto)
- **NPT:** +10.50 m (N3) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (4.00, 18.20)–(11.00, 20.40)
- **Área:** 15.40 m² (shoelace) · **Dimensiones:** 7.00 × 2.20 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N3 (N3-4); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** tablero eléctrico 1 (Supuesto); bomba de agua y tanque hidroneumático 1 (Supuesto)
- **Adyacencias:** N3-5, N3-9, N3-4
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### N3-4 · Pasillo principal N3
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** P-N3 (Supuesto)
- **NPT:** +10.50 m (N3) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (11.00, 6.00)–(13.00, 18.40); (3.00, 6.00)–(11.00, 7.80); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40)
- **Área:** 63.40 m² (shoelace) · **Dimensiones:** 2.00 × 12.40 m + 8.00 × 1.80 m + 8.00 × 2.00 m + 2.00 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** este (2.0 m), oeste (1.8 m)
- **Puertas:** puerta 1.20 m hacia Escalera principal (2 tramos de 10 contrapasos) (N3-C1); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Ascensor (hueco) (N3-C2); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Oficina de Tutoría (N3-6); muro compartido de 3.8 m, centro en (6.10, 6.00); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Terraza (abierta) (N3-T); muro compartido de 3.0 m, centro en (9.50, 6.00); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Sala de estudiantes (N3-5); muro compartido de 10.4 m, centro en (11.00, 13.00); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Laboratorio de Automatización y Control (N3-9); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Laboratorio de Telecomunicaciones y Seguridad de Datos (N3-A); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia SS.HH. (varones / mujeres) (N3-8); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Cuarto técnico (no listado) (N3-7); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** ventanas altas hacia el patio / exterior del borde (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario (circulación)
- **Adyacencias:** N3-C1, N3-C2, N3-6, N3-T, N3-5, N3-9, N3-A, N3-8, N3-7
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

### 6.5 Nivel 4 (NPT +14.00)

suma de recintos 322.28 m² (incluye vacíos 24.51 m²); área libre/muros/huecos 97.35 m². Recintos: 14.

| ID | Recinto | Código | Área (m²) | NPT | Fachadas |
|---|---|---|---|---|---|
| N4-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | +14.00 | sin fachada (interior) |
| N4-C2 | Ascensor (hueco) | ASC | 3.60 | +14.00 | sin fachada (interior) |
| N4-C3 | Ducto de instalaciones | DUC | 5.06 | +14.00 | sin fachada (interior) |
| N4-6 | Secretaría | 403 | 26.13 | +14.00 | oeste (5.3 m) |
| N4-B | Cubículos docentes | 406 | 18.72 | +14.00 | sin fachada (interior) |
| N4-A | Sala de docentes | 405 | 48.50 | +14.00 | oeste (5.1 m) |
| N4-7 | Dirección de Estudios | 401 | 16.50 | +14.00 | norte (2.2 m), sur (2.2 m) |
| N4-8 | Dirección de Departamento | 402 | 15.00 | +14.00 | norte (2.0 m), sur (2.0 m) |
| N4-C | Coordinación de Investigación | 404 | 37.10 | +14.00 | este (4.4 m) |
| N4-9 | Depósito | 407 | 15.40 | +14.00 | sin fachada (interior) |
| N4-5 | Terraza (abierta) | T-401 | 21.66 | +14.00 | sur (3.8 m), oeste (5.7 m) |
| N4-V | Cubierta libre sobre terraza N3 (sin forjado) | V-N4 | 24.51 | +14.00 | sur (4.3 m) |
| N4-SS | SS.HH. (no listado en N4) | SSHH-N4 | 13.94 | +14.00 | sin fachada (interior) |
| N4-4 | Pasillo principal N4 | P-N4 | 63.40 | +14.00 | este (2.0 m), oeste (1.8 m) |

### N4-C1 · Escalera principal (2 tramos de 10 contrapasos)
- **Texto oficial (02):** escaleras · **Código propuesto:** ESC (Supuesto)
- **NPT:** +14.00 m (N4) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (13.00, 9.90)–(15.90, 14.30)
- **Área:** 12.76 m² (shoelace) · **Dimensiones:** 2.90 × 4.40 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N4 (N4-4); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escalera de 2 tramos de 10 contrapasos, huella 0.28 m, ancho 1.20 m (Supuesto; doc. 06); baranda 1.00 m con pasamanos (Supuesto)
- **Adyacencias:** N4-SS, N4-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N4-C2 · Ascensor (hueco)
- **Texto oficial (02):** ducto de ascensor · **Código propuesto:** ASC (Supuesto)
- **NPT:** +14.00 m (N4) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.40, 12.50)–(18.40, 14.30)
- **Área:** 3.60 m² (shoelace) · **Dimensiones:** 2.00 × 1.80 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N4 (N4-4); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** cabina de referencia 1.10 × 1.40 m (Supuesto; doc. 06); puerta de cabina 0.90 m, depende de capacidad (C-23) (Supuesto)
- **Adyacencias:** N4-C3, N4-7, N4-4
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N4-C3 · Ducto de instalaciones
- **Texto oficial (02):** ducto · **Código propuesto:** DUC (Supuesto)
- **NPT:** +14.00 m (N4) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (16.00, 10.20)–(18.20, 12.50)
- **Área:** 5.06 m² (shoelace) · **Dimensiones:** 2.20 × 2.30 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** sin puerta de uso; registros de inspección hacia el recinto vecino (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N4-C2
- **Evidencia y confianza:** Oficial (escaleras, ducto de ascensor, ducto) · Inferido (núcleo sobre la azotea y la cota de equipos del satélite) · Supuesto (planta, medidas)

### N4-6 · Secretaría
- **Texto oficial (02):** Secretaría · **Código propuesto:** 403 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(2.60, 7.80), (7.20, 7.80), (7.20, 13.00), (1.75, 13.00)]
- **Área:** 26.13 m² (shoelace) · **Dimensiones:** polígono de 4 vértices
- **Fachadas (contacto con el perímetro o el patio):** oeste (5.3 m)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N4 (N4-4); muro compartido de 4.2 m, centro en (5.10, 7.80); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada oeste (5.3 m): 5 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso cerámica o alfombra en oficinas (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 2 · método: 9.5 m²/persona (A.040 Cuadro 3, copia secundaria), redondeo a la baja
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escritorio 1.40 × 0.70 m: 4; archivador 0.90 × 0.45 × 1.30 m: 2 (Supuesto); mesa de atención o mostrador: 1 (Supuesto)
- **Adyacencias:** N4-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N4-B · Cubículos docentes
- **Texto oficial (02):** cubículos · **Código propuesto:** 406 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (7.40, 7.80)–(11.00, 13.00)
- **Área:** 18.72 m² (shoelace) · **Dimensiones:** 3.60 × 5.20 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N4 (N4-4); muro compartido de 5.2 m, centro en (11.00, 10.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso alfombra o vinílico (Supuesto); muro tabiques divisorios bajos 1.20 m + pintura (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 6 · método: floor(área ÷ 3.0 m²) cubículos de 1.5 × 2.0 m (Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** cubículos 1.50 × 2.00 m: 6 (Supuesto); escritorio 1.20 × 0.60 m por cubículo (Supuesto); silla y estante bajo por cubículo (Supuesto)
- **Adyacencias:** N4-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N4-A · Sala de docentes
- **Texto oficial (02):** sala de docentes · **Código propuesto:** 405 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(1.80, 13.20), (11.00, 13.20), (11.00, 18.20), (0.80, 18.20)]
- **Área:** 48.50 m² (shoelace) · **Dimensiones:** polígono de 4 vértices
- **Fachadas (contacto con el perímetro o el patio):** oeste (5.1 m)
- **Puertas:** puerta 1.00 m hacia Pasillo principal N4 (N4-4); muro compartido de 5.0 m, centro en (11.00, 15.70); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada oeste (5.1 m): 5 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso porcelanato (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 24 · método: no estimado en 02; referencia de mesas de trabajo (Supuesto)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** mesa de trabajo 1.40 × 0.70 m: 6 (Supuesto); sillas: 24 (Supuesto); casilleros 0.40 × 0.40 m: 6 (Supuesto); dispensador de agua y cafetera: 1 (Supuesto)
- **Adyacencias:** N4-9, N4-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N4-7 · Dirección de Estudios
- **Texto oficial (02):** Dirección de Estudios · **Código propuesto:** 401 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (18.40, 10.10)–(20.60, 17.60)
- **Área:** 16.50 m² (shoelace) · **Dimensiones:** 2.20 × 7.50 m
- **Fachadas (contacto con el perímetro o el patio):** norte (2.2 m), sur (2.2 m)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Dirección de Departamento (N4-8); muro compartido de 7.5 m, centro en (20.60, 13.85); abre hacia el recinto de uso (Supuesto) · puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N4 (N4-4); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada norte (2.2 m): 2 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1); fachada sur (2.2 m): 2 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso cerámica o alfombra (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 1 · método: 9.5 m²/persona (A.040 Cuadro 3, copia secundaria), redondeo a la baja
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escritorio 1.40 × 0.70 m: 1; mesa de reunión pequeña 1.20 × 0.80 m con 2 sillas: 1 (Supuesto); archivador 0.90 × 0.45 × 1.30 m: 1 (Supuesto)
- **Adyacencias:** N4-C2, N4-8, N4-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N4-8 · Dirección de Departamento
- **Texto oficial (02):** Dirección de Departamento · **Código propuesto:** 402 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (20.60, 10.10)–(22.60, 17.60)
- **Área:** 15.00 m² (shoelace) · **Dimensiones:** 2.00 × 7.50 m
- **Fachadas (contacto con el perímetro o el patio):** norte (2.0 m), sur (2.0 m)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Dirección de Estudios (N4-7); muro compartido de 7.5 m, centro en (20.60, 13.85); abre hacia el recinto de uso (Supuesto) · nota: sin acceso directo a circulación (solo por N4-7, funciona como antesala); ver P-24 en [08](08_supuestos_contradicciones_pendientes.md)
- **Ventanas:** fachada norte (2.0 m): 2 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1); fachada sur (2.0 m): 2 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso cerámica o alfombra (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 1 · método: 9.5 m²/persona (A.040 Cuadro 3, copia secundaria), redondeo a la baja
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escritorio 1.40 × 0.70 m: 1; mesa de reunión pequeña 1.20 × 0.80 m con 2 sillas: 1 (Supuesto); archivador 0.90 × 0.45 × 1.30 m: 1 (Supuesto)
- **Adyacencias:** N4-7
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N4-C · Coordinación de Investigación
- **Texto oficial (02):** Coordinación de Investigación · **Código propuesto:** 404 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)]
- **Área:** 37.10 m² (shoelace) · **Dimensiones:** polígono de 6 vértices
- **Fachadas (contacto con el perímetro o el patio):** este (4.4 m)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N4 (N4-4); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** fachada este (4.4 m): 4 ventana(s) de módulo 1.10 m, antepecho 0.90 m y alto 2.10 m (Supuesto; módulo de doc. 10 §6.1)
- **Acabados (Supuesto salvo indicado):** piso cerámica o alfombra en oficinas (Supuesto); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 3 · método: 9.5 m²/persona (A.040 Cuadro 3, copia secundaria), redondeo a la baja
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** escritorio 1.40 × 0.70 m: 6; archivador 0.90 × 0.45 × 1.30 m: 2 (Supuesto); mesa de atención o mostrador: 1 (Supuesto)
- **Adyacencias:** N4-9, N4-4
- **Evidencia y confianza:** Oficial (existencia según 02) · Supuesto (planta, tamaño, aforo, equipo)

### N4-9 · Depósito
- **Texto oficial (02):** depósito · **Código propuesto:** 407 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (4.00, 18.20)–(11.00, 20.40)
- **Área:** 15.40 m² (shoelace) · **Dimensiones:** 7.00 × 2.20 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.90 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N4 (N4-4); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cemento pulido (Supuesto); muro pintura o bloque visto (Supuesto); cielorraso losa vista con tubos (Supuesto); luz tubo LED (Supuesto)
- **Aforo:** no aplica · método: no aplica
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** estantería metálica 1.00 × 0.40 m: 4 (Supuesto); extintor 1 (Supuesto)
- **Adyacencias:** N4-A, N4-C, N4-4
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### N4-5 · Terraza (abierta)
- **Texto oficial (02):** terraza · **Código propuesto:** T-401 (Supuesto)
- **NPT:** +14.00 m (N4) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (4.20, 0.30)–(8.00, 6.00)
- **Área:** 21.66 m² (shoelace) · **Dimensiones:** 3.80 × 5.70 m
- **Fachadas (contacto con el perímetro o el patio):** sur (3.8 m), oeste (5.7 m)
- **Puertas:** puerta 1.20 m hacia Pasillo principal N4 (N4-4); muro compartido de 3.8 m, centro en (6.10, 6.00); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** abierto al cielo; sin ventana; baranda o vidrio fumé en el borde (Medido en foto para el fumé)
- **Acabados (Supuesto salvo indicado):** piso hormigón o cerámica exterior (Supuesto); muro baranda perimetral de 1.00 m (Supuesto; doc. 06); cielorraso al aire libre; luz exterior (Supuesto)
- **Aforo:** no aplica · método: no estimado (aforo de paso)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** baranda perimetral 1.00 m (Supuesto); bancas 2 (Supuesto)
- **Adyacencias:** N4-V, N4-4
- **Evidencia y confianza:** Oficial (existencia de terraza) · Inferido (posición sobre el vestíbulo y la oficina de Tutoría) · Supuesto (planta, baranda)

### N4-V · Cubierta libre sobre terraza N3 (sin forjado)
- **Texto oficial (02):** no listado (cubierta libre; ver 'entre otros espacios') · **Código propuesto:** V-N4 (Supuesto)
- **NPT:** +14.00 m (N4) · **sin cielorraso (abierto o vacío)**
- **Vértices (x, y, m):** (8.00, 0.30)–(12.30, 6.00)
- **Área:** 24.51 m² (shoelace) · **Dimensiones:** 4.30 × 5.70 m
- **Fachadas (contacto con el perímetro o el patio):** sur (4.3 m)
- **Puertas:** sin puerta (vacío sin piso)
- **Ventanas:** abierto al cielo; sin ventana; baranda o vidrio fumé en el borde (Medido en foto para el fumé)
- **Acabados (Supuesto salvo indicado):** piso no hay forjado en este tramo (Inferido, doc. 10); muro vidrio fumé en fachada S (Medido en foto, doc. 10); cielorraso sin cielorraso (vacío); luz luz natural por el vidrio fumé
- **Aforo:** no aplica · método: no aplica
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario
- **Adyacencias:** N4-5, N4-4
- **Evidencia y confianza:** Inferido (vacío o terraza según vidrio fumé z 3.75–10.4 y alturas del frontis) · Supuesto (planta)

### N4-SS · SS.HH. (no listado en N4)
- **Texto oficial (02):** no listado en N4 (SS.HH. Supuesto) · **Código propuesto:** SSHH-N4 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (13.00, 14.30)–(16.40, 18.40)
- **Área:** 13.94 m² (shoelace) · **Dimensiones:** 3.40 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** sin fachada (interior)
- **Puertas:** puerta 0.80 m (**no cumple** 1.00 m; C-24) hacia Pasillo principal N4 (N4-4); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** sin ventanas (no tiene fachada exterior o es sala ciega)
- **Acabados (Supuesto salvo indicado):** piso cerámica antideslizante (Supuesto; doc. 07); muro cerámica hasta 1.80 m (Supuesto; doc. 07); cielorraso placas 0.60 × 0.60 m (Supuesto); luz downlight (Supuesto)
- **Aforo:** 4 · método: no aplica (uso de servicio)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** inodoros: 2 varones + 2 mujeres (Supuesto; doc. 07); lavamanos: 4 (Supuesto); urinario: 2 en la sala de varones (Supuesto); barra de apoyo accesible 1 (Supuesto)
- **Adyacencias:** N4-C1, N4-4
- **Evidencia y confianza:** Oficial (existencia según 02; uso y dimensiones Supuesto) · Supuesto (planta)

### N4-4 · Pasillo principal N4
- **Texto oficial (02):** no listado; Supuesto · **Código propuesto:** P-N4 (Supuesto)
- **NPT:** +14.00 m (N4) · **altura libre 2.70 m**
- **Vértices (x, y, m):** (11.00, 6.00)–(13.00, 18.40); (3.00, 6.00)–(11.00, 7.80); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40)
- **Área:** 63.40 m² (shoelace) · **Dimensiones:** 2.00 × 12.40 m + 8.00 × 1.80 m + 8.00 × 2.00 m + 2.00 × 4.10 m
- **Fachadas (contacto con el perímetro o el patio):** este (2.0 m), oeste (1.8 m)
- **Puertas:** puerta 1.20 m hacia Escalera principal (2 tramos de 10 contrapasos) (N4-C1); muro compartido de 4.4 m, centro en (13.00, 12.10); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Ascensor (hueco) (N4-C2); muro compartido de 2.0 m, centro en (17.40, 14.30); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Secretaría (N4-6); muro compartido de 4.2 m, centro en (5.10, 7.80); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Cubículos docentes (N4-B); muro compartido de 5.2 m, centro en (11.00, 10.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Sala de docentes (N4-A); muro compartido de 5.0 m, centro en (11.00, 15.70); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Dirección de Estudios (N4-7); muro compartido de 3.3 m, centro en (18.40, 15.95); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Coordinación de Investigación (N4-C); muro compartido de 7.6 m, centro en (14.80, 20.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Depósito (N4-9); muro compartido de 2.0 m, centro en (11.00, 19.40); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia Terraza (abierta) (N4-5); muro compartido de 3.8 m, centro en (6.10, 6.00); abre hacia el recinto de uso (Supuesto) · puerta 1.20 m hacia SS.HH. (no listado en N4) (N4-SS); muro compartido de 4.1 m, centro en (13.00, 16.35); abre hacia el recinto de uso (Supuesto)
- **Ventanas:** ventanas altas hacia el patio / exterior del borde (Supuesto)
- **Acabados (Supuesto salvo indicado):** piso porcelanato o cerámica (Supuesto; doc. 07); muro pintura blanca (Supuesto); cielorraso placas 0.60 × 0.60 m con downlight (Supuesto); luz downlight (Supuesto)
- **Aforo:** no aplica · método: no aplica (circulación)
- **Equipamiento típico (cantidad, dimensión; Supuesto salvo indicado):** sin mobiliario (circulación)
- **Adyacencias:** N4-C1, N4-C2, N4-6, N4-B, N4-A, N4-7, N4-C, N4-9, N4-5, N4-V, N4-SS
- **Evidencia y confianza:** Supuesto (pasillos no listados en 02; P-04) · Inferido (ejes del satélite)

## 7. Puertas, ventanas y acabados: reglas comunes

- **Puertas:** de 0.80 m (SS.HH., cubículos; no cumplen el mínimo de 1.00 m, ver [12](12_normativa_aplicable.md) §2.6 y C-24), 0.90 m (oficinas, depósitos, data center), 1.00 m (salas), 1.20 m (aulas, laboratorios, pasillos a núcleo, Aula Magna), 1.80 m (acceso principal), 2.60 m (ingreso de garaje). Todas Supuesto salvo las del vestíbulo (Medido en foto).
- **Ventanas:** módulo 1.10 m horizontal y antepecho 0.90 m (módulo del muro cortina de [10](10_frontis_detallado.md) §6.1; Supuesto para interiores).
- **Ductos de instalaciones** (SS-3, N1-C3, N2-C3, N3-C3, N4-C3): sin puerta de uso; registro de mantenimiento, acceso no documentado (Supuesto).
- **Acabados** según tipo de recinto (cuadro en la tarjeta de cada recinto). Solo el vestíbulo tiene acabados medidos en foto ([07](07_interiores_acabados_senaletica.md) actualizado).

## 8. Vínculos entre niveles y comprobación de apilamiento

- Escalera, ascensor y ducto: mismos vértices en SS–N4 (R2).
- Caja de SS.HH.: mismos vértices en N1–N3 y en N4 con uso Supuesto (R3).
- Pasillos: mismos vértices en N1–N4 con una variación: el pasillo SO (x 3–11, y 6–7.8) existe desde N2, porque en N1 ese lugar ocupa el Aula Magna.

## 9. Áreas frente al programa de 02 y motivo del cambio

| ID nuevo | Recinto (02) | Área 02 (m²) | Área ajustada (m²) | Motivo |
|---|---|---|---|---|
| SS: SS-1 | Escalera principal | 24.0 | 12.76 | ajuste a la huella |
| SS: SS-2 | Ascensor | 6.0 | 3.60 | ajuste a la huella |
| SS: SS-3 | Ducto | 6.0 | 5.06 | ajuste a la huella |
| SS: SS-4 | Playa de estacionamiento | 432.0 | 181.53 | ajuste a la huella |
| SS: SS-6 | Depósito | 33.0 | 15.40 | ajuste a la huella |
| N1: N1-7 | Hall de ingreso | 90.0 | 46.17 | vestíbulo de 46 m²; el muro de letras mide 3.8 m en planta |
| N1: N1-9 | Aula Magna / sala de conferencias | 187.5 | 97.60 | la huella en la zona O no admite 187.5 m²; 97.6 m² (≈85 butacas) |
| N1: N1-B | Cabina de sonido/video + depósito | 45.0 | 15.40 | cabina con vista al Aula Magna |
| N1: N1-8 | SS.HH. | 18.0 | 13.94 | ajuste a la huella |
| N1: N1-6 | Aula 101 | 72.0 | 37.10 | la forma N del contorno limita el ala norte |
| N1: N1-A | Aula 102 | 67.5 | 31.50 | la forma NE limita el bloque |
| N1: N1-4 | Pasillo | 60.0 | 49.00 | ajuste a la huella |
| N2: N2-6 | Oficina de Acreditación | 25.0 | 21.66 | fachada S opaca; sin ventana |
| N2: N2-5 | Sala de trabajo de estudiantes | 72.0 | 45.89 | bloque O dividido con laboratorio |
| N2: N2-A | Laboratorio de Inteligencia Artificial | 150.0 | 48.50 | bloque O compartido con sala de trabajo |
| N2: N2-B | Laboratorio de Sistemas Informáticos | 100.0 | 31.50 | bloque NE de 31.5 m² |
| N2: N2-C | Data center | 50.0 | 37.10 | ala norte, sin ventanas |
| N2: N2-7 | Depósito | 20.0 | 15.40 | interior |
| N2: N2-9 | SS.HH. | 18.0 | 13.94 | ajuste a la huella |
| N2: N2-4 | Pasillo | 60.0 | 63.40 | ajuste a la huella |
| N3: N3-6 | Oficina de Tutoría | 36.0 | 21.66 | muro cortina en fachada S |
| N3: N3-T | Terraza | 72.0 | 24.51 | terraza sobre el vestíbulo |
| N3: N3-5 | Sala de estudiantes | 54.0 | 96.46 | bloque O completo |
| N3: N3-9 | Laboratorio de Automatización y Control | 150.0 | 37.10 | ala norte con ventanas al E |
| N3: N3-A | Laboratorio de Telecomunicaciones y Seguridad de Datos | 150.0 | 31.50 | bloque NE |
| N3: N3-8 | SS.HH. | 18.0 | 13.94 | ajuste a la huella |
| N4: N4-6 | Secretaría | 45.0 | 26.13 | ajuste a la huella |
| N4: N4-B | Cubículos docentes | 112.5 | 18.72 | subdividido en cubículos; cuenta de 3 m² por cubículo |
| N4: N4-A | Sala de docentes | 112.5 | 48.50 | bloque O alto |
| N4: N4-7 | Dirección de Estudios | 22.5 | 16.50 | bloque NE dividido con Dir. Departamento |
| N4: N4-8 | Dirección de Departamento | 22.5 | 15.00 | sin fachada: acceso por Dir. Estudios |
| N4: N4-C | Coordinación de Investigación | 39.0 | 37.10 | ala norte |
| N4: N4-9 | Depósito | 18.0 | 15.40 | interior |
| N4: N4-5 | Terraza | 72.0 | 21.66 | terraza sobre oficina N3 |

**Análisis normativo de las aulas de N1** (ver [12](12_normativa_aplicable.md), §2.1 y §2.2)

| Opción | Aula 101 | Aula 102 | Aula Magna | Alumnos en aulas (1.5 m²) | Butacas AM | Comentario |
|---|---|---|---|---|---|---|
| 1. Propuesta actual | 37.10 m² → 24 | 31.50 m² → 21 | 97.60 m² | 45 | 85 | Aulas al 66 y 77 % de la referencia de 48 m² (MINEDU CBC IV, 32 alumnos) |
| 2. AM ≈70 m²; ≈27.6 m² pasan a la aula 101 | ≈64.7 m² → 43 | 31.50 m² → 21 | ≈70 m² | 64 | ≈58 | Requiere mover la cabina N1-B. La aula 101 y el AM no son contiguos: la cabina queda entre ambos |
| 3. Una aula trasladada a N2 o N3 | 37.10 m² → 24 | Fuera de N1 | 97.60 m² | 24 en N1 | 85 | Cambia la lista oficial de [02](02_programa_arquitectonico.md) §1 y ocupa un recinto de N2 o N3 |

**Lectura normativa.** La referencia de 48 m² para 32 alumnos (MINEDU, guía CBC IV) viene de una guía para IES y EEST, no de educación básica ni universitaria; es referencia y no norma. Ninguna opción la cumple en N1 para ambas aulas sin ceder casi todo el Aula Magna. Con la analogía IES (no universitaria, I.O. 1.57 a 1.75), la aula de 37.10 m² daría 21 a 23 alumnos y la de 31.50 m², 18 a 20.

**Vínculo con la segunda escalera (P-17).** La caja que menos afecta (x 21.2–24.1, y 12.4–16.8; [12](12_normativa_aplicable.md), §2.5, opción C) reduce la Aula 102 a ≈25.3 m² (≈16 alumnos). Esta decisión y la de la escalera deben tomarse juntas.

**Recomendación técnica (no vinculante):** opción 2. El Aula Magna se usa en eventos y, con 58 butacas, sigue siendo una sala de conferencias; las aulas se usan a diario y su capacidad importa más. No reducir la Aula 102 para la escalera sin decidir antes esta sección.

**Decisión del usuario pendiente.** Este documento no elige. Los datos para decidir están en la tabla anterior y en [12](12_normativa_aplicable.md), sección 2.

## 10. Verificación

Resultado de `checks.py` (en `/tmp/distint_6yzC`):

```
== SS: rooms=8 sum(all)=288.43 floor=288.43 overlaps=[] outside_samples=0 min_dist_to_facade=0.26
   SS-1      12.76 m2  parts=[12.76] dist=1.05 :: Escalera principal
   SS-2       3.60 m2  parts=[3.6] dist=3.28 :: Ascensor (hueco y cabina)
   SS-3       5.06 m2  parts=[5.06] dist=1.03 :: Ducto de instalaciones
   SS-4     181.53 m2  parts=[39.01, 73.92, 31.5, 37.1] dist=0.26 :: Playa de estacionamiento
   SS-5       7.14 m2  parts=[7.14] dist=0.37 :: Ingreso vehicular y maniobra interior
   SS-6      15.40 m2  parts=[15.4] dist=0.35 :: Depósito
   SS-7      49.00 m2  parts=[24.8, 16.0, 8.2] dist=0.36 :: Pasillo de acceso a núcleo (SS)
   SS-8      13.94 m2  parts=[13.94] dist=3.18 :: Cuarto de instalaciones (bombeo, tablero)
== N1: rooms=10 sum(all)=312.13 floor=312.13 overlaps=[] outside_samples=0 min_dist_to_facade=0.27
   N1-C1     12.76 m2  parts=[12.76] dist=1.05 :: Escalera principal (2 tramos de 10 contrapasos)
   N1-C2      3.60 m2  parts=[3.6] dist=3.28 :: Ascensor (hueco)
   N1-C3      5.06 m2  parts=[5.06] dist=1.03 :: Ducto de instalaciones
   N1-7      46.17 m2  parts=[46.17] dist=0.27 :: Hall de ingreso (vestíbulo)
   N1-9      97.60 m2  parts=[97.6] dist=0.29 :: Sala de conferencias - Aula Magna
   N1-B      15.40 m2  parts=[15.4] dist=0.35 :: Cabina de sonido y video
   N1-8      13.94 m2  parts=[13.94] dist=3.18 :: SS.HH. (varones / mujeres)
   N1-6      37.10 m2  parts=[37.1] dist=0.34 :: Aula 101 (nombre de propuesta)
   N1-A      31.50 m2  parts=[31.5] dist=0.33 :: Aula 102 (nombre de propuesta)
   N1-4      49.00 m2  parts=[24.8, 16.0, 8.2] dist=0.36 :: Pasillo principal N1
== N2: rooms=12 sum(all)=323.32 floor=298.81 overlaps=[] outside_samples=0 min_dist_to_facade=0.23
   N2-C1     12.76 m2  parts=[12.76] dist=1.05 :: Escalera principal (2 tramos de 10 contrapasos)
   N2-C2      3.60 m2  parts=[3.6] dist=3.28 :: Ascensor (hueco)
   N2-C3      5.06 m2  parts=[5.06] dist=1.03 :: Ducto de instalaciones
   N2-6      21.66 m2  parts=[21.66] dist=0.33 :: Oficina de Acreditación
   N2-V      24.51 m2  parts=[24.51] dist=0.27 :: Vacío sobre vestíbulo (doble altura)
   N2-5      45.89 m2  parts=[45.89] dist=0.23 :: Sala de trabajo de estudiantes
   N2-A      48.50 m2  parts=[48.5] dist=0.28 :: Laboratorio de Inteligencia Artificial
   N2-B      31.50 m2  parts=[31.5] dist=0.33 :: Laboratorio de Sistemas Informáticos
   N2-C      37.10 m2  parts=[37.1] dist=0.34 :: Data center (laboratorio de sistemas informáticos)
   N2-7      15.40 m2  parts=[15.4] dist=0.35 :: Depósito
   N2-9      13.94 m2  parts=[13.94] dist=3.18 :: SS.HH. (varones / mujeres)
   N2-4      63.40 m2  parts=[24.8, 14.4, 16.0, 8.2] dist=0.29 :: Pasillo principal N2
== N3: rooms=11 sum(all)=325.39 floor=325.39 overlaps=[] outside_samples=0 min_dist_to_facade=0.23
   N3-C1     12.76 m2  parts=[12.76] dist=1.05 :: Escalera principal (2 tramos de 10 contrapasos)
   N3-C2      3.60 m2  parts=[3.6] dist=3.28 :: Ascensor (hueco)
   N3-C3      5.06 m2  parts=[5.06] dist=1.03 :: Ducto de instalaciones
   N3-6      21.66 m2  parts=[21.66] dist=0.33 :: Oficina de Tutoría
   N3-T      24.51 m2  parts=[24.51] dist=0.27 :: Terraza (abierta)
   N3-5      96.46 m2  parts=[96.46] dist=0.23 :: Sala de estudiantes
   N3-9      37.10 m2  parts=[37.1] dist=0.34 :: Laboratorio de Automatización y Control
   N3-A      31.50 m2  parts=[31.5] dist=0.33 :: Laboratorio de Telecomunicaciones y Seguridad de Datos
   N3-8      13.94 m2  parts=[13.94] dist=3.18 :: SS.HH. (varones / mujeres)
   N3-7      15.40 m2  parts=[15.4] dist=0.35 :: Cuarto técnico (no listado)
   N3-4      63.40 m2  parts=[24.8, 14.4, 16.0, 8.2] dist=0.29 :: Pasillo principal N3
== N4: rooms=14 sum(all)=322.28 floor=297.77 overlaps=[] outside_samples=0 min_dist_to_facade=0.23
   N4-C1     12.76 m2  parts=[12.76] dist=1.05 :: Escalera principal (2 tramos de 10 contrapasos)
   N4-C2      3.60 m2  parts=[3.6] dist=3.28 :: Ascensor (hueco)
   N4-C3      5.06 m2  parts=[5.06] dist=1.03 :: Ducto de instalaciones
   N4-6      26.13 m2  parts=[26.13] dist=0.23 :: Secretaría
   N4-B      18.72 m2  parts=[18.72] dist=3.05 :: Cubículos docentes
   N4-A      48.50 m2  parts=[48.5] dist=0.28 :: Sala de docentes
   N4-7      16.50 m2  parts=[16.5] dist=0.52 :: Dirección de Estudios
   N4-8      15.00 m2  parts=[15.0] dist=0.33 :: Dirección de Departamento
   N4-C      37.10 m2  parts=[37.1] dist=0.34 :: Coordinación de Investigación
   N4-9      15.40 m2  parts=[15.4] dist=0.35 :: Depósito
   N4-5      21.66 m2  parts=[21.66] dist=0.33 :: Terraza (abierta)
   N4-V      24.51 m2  parts=[24.51] dist=0.27 :: Cubierta libre sobre terraza N3 (sin forjado)
   N4-SS     13.94 m2  parts=[13.94] dist=3.18 :: SS.HH. (no listado en N4)
   N4-4      63.40 m2  parts=[24.8, 14.4, 16.0, 8.2] dist=0.29 :: Pasillo principal N4
FOOTPRINT area 419.63
ALL_OK
```

## 11. Nombres oficiales (texto de [02](02_programa_arquitectonico.md), §1) y ubicación

| Texto oficial (verbatim) | Dónde aparece en esta propuesta |
|---|---|
| playa de estacionamiento | SS-4 (Playa de estacionamiento) |
| depósito | SS-6; N2-7; N4-9 (y N3/N4 cuartos no listados como depósito) |
| ducto de ascensor | SS-2 (Ascensor), SS-3 (Ducto); N1–N4 C2 y C3 |
| escaleras | SS-1; N1–N4 C1 (Escalera principal) |
| 2 aulas | N1-6 (Aula 101) y N1-A (Aula 102) |
| SS.HH. | N1-8, N2-9, N3-8 (y N4-SS no listado) |
| sala de conferencias con control de sonido y video | N1-9 (Aula Magna) con N1-B (cabina) |
| sala de trabajo de estudiantes | N2-5 |
| laboratorio de inteligencia artificial | N2-A (L-201) |
| laboratorio de sistemas informáticos (data center) | N2-B (L-202) y N2-C (DC-201) |
| oficina de Acreditación | N2-6 (202) |
| sala de estudiantes | N3-5 (301) |
| laboratorio de automatización y control | N3-9 (L-301) |
| laboratorio de telecomunicaciones y seguridad de datos | N3-A (L-302) |
| oficina de Tutoría | N3-6 (302) |
| terraza | N3-T (T-301) y N4-5 (T-401) |
| Dirección de Estudios | N4-7 (401) |
| Dirección de Departamento | N4-8 (402) |
| Secretaría | N4-6 (403) |
| Coordinación de Investigación | N4-C (404) |
| sala de docentes | N4-A (405) |
| cubículos | N4-B (406) |
| entre otros espacios | No tiene recinto propio: se tratará como pendiente P-06 (área libre N4 y cubierta N4-V) |

## 12. Pendientes que este diseño no resuelve

- **Medidas reales** de la huella y del contorno (P-02) y **posición real del núcleo** (P-05): el núcleo está en el lugar que dicta el satélite y el frontis, con error ±1.5 m.
- **Aulas de N1** por debajo del programa: decisión humana (sección 9).
- **Muro de letras** del vestíbulo: 3.8 m en planta, 4.3–4.8 m en la foto; medir (P-05).
- **Doble altura** del vestíbulo: confirmar si el vacío N1–N2 existe (C-17 en [08](08_supuestos_contradicciones_pendientes.md)).
- **Laboratorio de Cloud Computing y Big Data** (inaugurado 10/01/2026, según EPIS): no figura en la lista oficial; se propone ubicarlo como laboratorio de N2 (L-202), Inferido.
- **Escalera lateral del talud** (P-12): fuera de esta planta.
- **Nota:** el documento [03](03_geometria_general.md), §3.3 y §4 (grilla estructural de 24 m) no se modificó en esta tarea (fuera de las superficies permitidas); su grilla queda superada por esta distribución y debe actualizarse en una tarea posterior.

- **Segunda escalera (P-17, alta):** A.040 art. 18 pide dos escaleras para edificios de más de un piso, con excepción si se cumplen a la vez a)–d) (una sola escalera); el diseño tiene una interior. No hay hueco libre sin ceder recintos. Opciones en [12](12_normativa_aplicable.md), §2.5.
- **Paso de escalera 0.28 m (C-22):** el mínimo para educación es 0.30 m (A.010 art. 23.2). Con 0.30 m, la proyección de la escalera exterior pasa de 6.8 a 7.2 m (A-26).
- **Cabina y puerta de ascensor (C-23):** cabina 1.10 × 1.40 m frente a 1.20 × 1.40 m mínimo; puerta de 0.80 o 0.90 m según capacidad (A.120, art. 8 e); el art. 4 b exige vano de 1.00 m, duda abierta en C-23.
- **Puertas de 0.80 y 0.90 m (C-24):** SS.HH., cabina de sonido, cuartos, oficinas, depósitos y data center.
- **Aseo accesible y ruta accesible desde la calle (P-18):** no están en la propuesta.
- **Núcleo y cuarto de máquinas (C-20):** prueba por imagen en la sección 2.2.1. El núcleo no se desplaza; decisión en P-05.

## Siguiente paso

Confirmar la decisión de aulas de N1 y la posición del núcleo con medición en sitio ([09](09_checklist_levantamiento.md)); después modelar en Blender a partir de [05](05_plantas_por_nivel.md) y de los vértices de este documento.
