# 08 · Supuestos, contradicciones y pendientes

> **Leer antes de modelar.** Este documento reúne todo lo que no está confirmado. Las contradicciones (C-) tienen prioridad: cada una cambia una dimensión, una altura o una posición. Los pendientes (P-) están ordenados por prioridad. Los supuestos (A-) son valores que se usaron para completar la compilación.

## 1. Resumen de prioridades

| Prioridad | Qué bloquea | Ítems |
|---|---|---|
| **Alta** | Geometría exterior, alturas, posición de accesos, número de niveles | C-01, C-03, C-05, C-07, C-08, C-10, C-20, C-28, C-29, P-01, P-02, P-03, P-05, P-09, P-10 |
| **Media** | Distribución interior y circulación | C-04, C-06, C-09, C-14, C-15, C-30, P-04, P-07, P-08, P-11, P-12, P-14, P-27 |
| **Baja** | Detalles, cronología, entorno | C-11, C-12, C-13, P-06, P-13, P-15, P-16 |

> **Resueltas por la reconciliación (2026-11-12):** C-07, C-08 y C-16; **C-10 reabierta** el 2026-11-13, ver su sección. Ver decisión de niveles en [03](03_geometria_general.md), sección 5.1, e [Historial de cambios](#historial-de-cambios) al final. Siguen **pendientes de confirmación en campo**.

## 2. Contradicciones

Cada contradicción indica las fuentes en conflicto, el efecto en el modelo y la acción sugerida.

### C-01 · Número de niveles y altura del modelo previo

| Campo | Contenido |
|---|---|
| Fuente A | Oficial: "un edificio de 4 niveles y un semisótano" (gob.pe, F1 en [01](01_identificacion_y_fuentes.md)) |
| Fuente B | **NO VERIFICABLE.** `modelo_3d/pabellon_una_puno.blend` (y `.fbx`; archivo no presente en el proyecto; datos tomados de una nota de trabajo): 5 pisos + semisótano, ~28 × 31 m, 17.3 m a la azotea (**no abierto ni modificado**) |
| Efecto | El modelo previo tiene un nivel más y una planta distinta. Su altura de 17.3 m no tiene punto de referencia documentado. Con el sistema de niveles reconciliado, la azotea queda a 17.50 m del piso del semisótano (coincidencia de 0.2 m con 17.3; no prueba la referencia del modelo previo) y a 14.00 m de N1 (ver [03](03_geometria_general.md), sección 5.3) |
| Decisión por defecto | **Usar 4 niveles + semisótano** (oficial). Tomar el modelo previo solo como referencia visual |
| Acción | Confirmar en sitio si la torre de la derecha tiene un nivel extra o es solo el cuarto de máquinas (ver [09](09_checklist_levantamiento.md), sección 6) |

### C-02 · Ancho del edificio: 24 m frente a 25.1 m (resuelta en [03](03_geometria_general.md), sección 8: el rectángulo superado se retira)

| Campo | Contenido |
|---|---|
| Fuente A | Plano simplificado: 24 × 24 m (+ franja de 2 m al sur) |
| Fuente B | Contorno medido sobre satélite: x máximo = 25.1 m (vértice V10) |
| Diferencia | 1.1 m (4.6 %) |
| Decisión por defecto | Usar el contorno de [03](03_geometria_general.md), sección 2, para el exterior. El rectángulo superado queda retirado ([03](03_geometria_general.md), sección 8). **Resuelta en 03 (2026-11-13).** |
| Acción | Medir el ancho del frente y el ancho máximo (P-02) |

### C-03 · Área de huella: 350 m² frente a 419.63 m²

| Campo | Contenido |
|---|---|
| Fuente A | `PLANO_RELATIVO`, sección 7: "unos 350 m2 (±80)" |
| Fuente B | Cálculo shoelace sobre el contorno de 20 vértices: 419.63 m² |
| Diferencia | +69.63 m² (+19.9 % sobre 350) |
| Nota | 419.63 está dentro del rango ±80 que declara la fuente previa (350 + 80 = 430), pero es muy superior a su valor central |
| Decisión por defecto | **419.63 m²** (cálculo sobre el contorno). Documentar que el valor de 350 m² queda descartado. Contraste: medición procesada en imagen ≈387 m² ([03](03_geometria_general.md), sección 2.2; alternativa, no sustituye al polígono) |
| Acción | Calcular el área con medición de perímetro (P-02) |

### C-04 · Redondeos en las áreas de recintos (resuelta: se usan valores calculados en [05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md))

> **Estado:** resuelta. La tabla siguiente es histórica (valores antes de la reconciliación del 2026-11-13).


| Recinto | Dimensiones | Área calculada | Área en la propuesta | Diferencia |
|---|---|---|---|---|
| Sala de conferencias / Aula Magna (N1-9) | 15 × 12.5 | 187.50 | 188 | +0.50 |
| Aula 102 (N1-A) | 9 × 7.5 | 67.50 | 68 | +0.50 |
| Dirección de Estudios (N4-7) | 5 × 4.5 | 22.50 | 22 | -0.50 |
| Dirección de Departamento (N4-8) | 5 × 4.5 | 22.50 | 22 | -0.50 |
| Sala de docentes (N4-A) | 9 × 12.5 | 112.50 | 112 | -0.50 |
| Cubículos docentes (N4-B) | 9 × 12.5 | 112.50 | 112 | -0.50 |

**Efecto:** pequeño (±0.5 m²). **Decisión:** usar el producto de los lados (valor calculado) en el modelo; citar la cifra redondeada solo si se cita la propuesta original.

### C-05 · El rectángulo simplificado no coincide con el contorno (resuelta: recintos como polígonos dentro del contorno, ver [05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md))

| Campo | Contenido |
|---|---|
| Estado | **Actualizada** (2026-11-13): posición y tamaño de los recintos desde las láminas ([15](15_distribucion_planos_2024.md)), Medido en imagen. La comparación con el cuadrado 24 × 24 deja de aplicar. Contorno por nivel: ver C-29 |
| Hecho | El cuadrado 0–24 × 0–24 tiene 174.2 m² fuera del contorno (30.2 %). El polígono tiene 3.5 m² con x > 24 |
| Recintos más afectados (muestreo, paso 0.02 m; datos retirados con el rectángulo superado, ver [03](03_geometria_general.md), sección 8) | Dirección de Estudios N4-7: 16 m² fuera (71 %). Cubículos / otros N4-D: 30 m² fuera (82 %). Cabina N1-B: 25 m² fuera (56 %). Sala de docentes N4-A: 47 m² fuera (42 %). Lab. IA N2-A: 52 m² fuera (35 %). Estacionamiento SS-4: 104 m² fuera (24 %). Rampa SS-5: 39 m² fuera (51 %). Aula Magna N1-9: 53 m² fuera (28 %). Aula 101 N1-6: 24 m² fuera (33 %). Escalera exterior N1-5: 0.5 m² fuera (3 %, prácticamente dentro) |
| Efecto | Las plantas de [05](05_plantas_por_nivel.md) no coinciden con la huella real. Los interiores extienden el área del plano por encima de la envolvente |
| Decisión por defecto | Usar el contorno para la envolvente exterior. Las coordenadas de recintos se mantienen como **propuesta** y deben recortarse al contorno antes de modelar interiores |
| Acción | Obtener planos (P-01) o levantar el contorno de planta (P-05) |

### C-06 · Terrazas superpuestas en el ala SO (N3 y N4)

> **Estado:** tabla histórica. [05](05_plantas_por_nivel.md) (sección 7) y [11](11_distribucion_interior.md) (sección 5) ubican terrazas distintas; la superposición N3/N4 ya no aplica como está descrita. Confirmar en sitio (P-05).

| Campo | Contenido |
|---|---|
| Hecho | Terraza N3-5 (0–8 × 2–11) y terraza N4-5 (0–8 × 2–11) están en la misma posición |
| Problema | Si la terraza del N3 es abierta, no puede tener una losa encima en el N4. Si el N4 tiene una terraza, la del N3 queda cubierta |
| Decisión por defecto | Modelar la terraza N4 como cubierta de la terraza N3 **solo** si se confirma; por ahora, dejar ambas como abiertas (Supuesto) |
| Acción | Confirmar en sitio la cubierta de la terraza N3 (P-05) |

### C-07 · Portón de garaje y rampa: foto frente a plano

| Campo | Contenido |
|---|---|
| Estado | **Resuelta por foto** (D-12): el portón está a la derecha del frente, a nivel de calle. Confirmar en sitio (P-05) |
| Fotos | Portón de garaje en el **frente S**, extremo derecho de la escalera, con rampa de acceso (`gob1.jpg`, `fb1_bottom.jpg`, `fb5_stair.jpg`) |
| Plano | Rampa SS-5 en x 12.5–17.6, y 0.6–2.0 ([05](05_plantas_por_nivel.md), SS-5; [06](06_circulacion_vertical_y_accesos.md), sección 2). Supuesto. Es la posición del plano, no la de la foto (ver fila siguiente) |
| Efecto | La rampa y el portón no están en la misma fachada. Afecta la posición de la rampa, el estacionamiento y el acceso vehicular |
| Decisión por defecto | **Usar la posición de la foto** (portón en frente S, derecha) como hipótesis preferida, porque es observación directa. Marcar la rampa del plano como Supuesto |
| Acción | Confirmar en sitio la posición del portón y de la rampa (P-05) |

### C-08 · Altura entre semisótano y Nivel 1 (resuelta: 3.50 m)

| Campo | Contenido |
|---|---|
| Estado | **Resuelta** por la reconciliación: entrepiso SS–N1 = **3.50 m** (ver C-16 e historial) |
| Estado histórico | Histórica: ver [03](03_geometria_general.md), sección 5.1 |
| Hecho | El entrepiso SS–N1 previo (3.30 m) era distinto del de los demás niveles (3.50 m) |
| Problema adicional | (Resuelto) Con 3.50 m y contrapaso de 0.175 m se obtienen 20 contrapasos exactos |
| Decisión | Entrepiso SS–N1 = 3.50 m; NPT SS 0.00 y N1 +3.50 (C-16) |
| Acción | Confirmar con nivel láser en la caja de escalera (P-09) |

### C-09 · Orientación de fachadas y ubicación del bloque blanco (E-03)

| Campo | Contenido |
|---|---|
| Hecho | Frente S inferido. El bloque blanco con cuatro ventanas apiladas (E-03 en [04](04_fachadas_materiales_colores.md)) aparece en la vista `fb_3.jpg` (corregido desde `fb_2`; D-10). La fuente lo asigna a la posterior |
| Problema | No hay brújula ni plano. La orientación del costado derecho depende del frente |
| Decisión por defecto | Frente = S; Costado E/NE para E-03; posterior sin fotos completas |
| Acción | Confirmar orientación con brújula o sol en la hora del día (P-03) |

### C-10 · Semisótano "a nivel de calle" frente a NPT negativo "medio enterrado" (abierta; ver C-21)

| Campo | Contenido |
|---|---|
| Estado | **Abierta: contradice el umbral del portón +0.3 a +0.5 m de [10](10_frontis_detallado.md) §2.4 (ver C-21). Valor de modelo vigente 0.00 hasta medir** |
| Fuente A | `PLANO_RELATIVO`, sección 3: "El semisótano queda a nivel de calle, con puerta enrollable" |
| Fuente B | Sección 4 de la fuente previa: NPT del semisótano bajo el nivel de calle, "medio enterrado" (valor retirado; ver historial) |
| Problema | (Resuelto) El garaje está a nivel de calle en el frente; el piso del semisótano queda en 0.00 |
| Decisión | **Provisional**: piso del semisótano = 0.00 = nivel de calle (Inferido), pendiente de medir el umbral. En el fondo puede quedar enterrado por la pendiente (Inferido) |
| Evidencia | `gob1.jpg`: garaje a la derecha del frente a nivel de calle (umbral +0.3 a +0.5; [10](10_frontis_detallado.md), 2.4 y 4.19). Azotea a 17.5 m del pavimento, igual al NPT de azotea nuevo (+17.50) |
| Acción | Medir el nivel del piso del garaje respecto a la vereda (P-02; SS-8 en [09](09_checklist_levantamiento.md)) |

### C-11 · Inauguración en 2021 frente a "EN EJECUCION" en 2021

| Campo | Contenido |
|---|---|
| Fuente A | gob.pe, nota publicada el 28/04/2021 que reporta la inauguración presidida por el Rector (fecha de publicación, no necesariamente del acto) |
| Fuente B | Adicionales de obra 2019–2021 (F5): al 01/09/2021, estado "EN EJECUCION". Modalidad: administración directa, **probable** (nota gob.pe y tabla; tabla desordenada) |
| Efecto | Según la fuente B, la obra seguía en ejecución cuatro meses después de la inauguración. Puede ser un estado administrativo desactualizado o una inauguración parcial |
| Decisión por defecto | Tratar la inauguración como hecho (gob.pe es fuente primaria), y el estado de 2021 como dato administrativo desactualizado |
| Acción | Verificar la fecha de recepción de obra en la liquidación (F4) o en la solicitud de planos (P-01) |

### C-12 · Escalas de Maps "no coinciden entre sí en ±20 %"

| Campo | Contenido |
|---|---|
| Hecho | La fuente indica que las barras de escala de Maps dan valores distintos entre capturas, con diferencia de ±20 %. Las capturas de esta carpeta tienen barras de 5 m, 10 m, 20 m, 50 m y 100 m |
| Efecto | Las medidas sacadas de Maps tienen error de hasta ±20 % (la fuente) |
| Decisión por defecto | Usar las medidas de Maps solo como orden de magnitud. Los valores 25.1 m y 26.0 m se mantienen como **Medido en foto** con error no cuantificado, probablemente mayor que el de una medición de campo |
| Acción | Medir con cinta o láser (P-02) |

### C-13 · Etiqueta "Pab. Antiguo" en la vista de 50 m

| Campo | Contenido |
|---|---|
| Hecho | En `sat_wide.png` (escala 50 m) la etiqueta "EP Ingeniería de Sistemas UNAP (Pab. Antiguo)" aparece en un edificio distinto del marcador de Pab. Nuevo de las vistas de 10 y 20 m |
| Efecto | Riesgo de confundir los dos pabellones |
| Decisión por defecto | Usar las coordenadas de Pab. Nuevo (-15.8233014, -70.0177974) y las vistas de 10 y 20 m. Pab. Antiguo se trata como otro edificio (ver [01](01_identificacion_y_fuentes.md), sección 5) |
| Acción | Ninguna en esta fase. Confirmar en sitio cuál es cuál |

### C-14 · Placas "AULA MAGNA": una o dos puertas, y su ubicación en planta

| Campo | Contenido |
|---|---|
| Estado | **Parcial** (2026-11-13): la lámina dibuja **una** puerta principal del Aula Magna (N1-P05, 1.00 m) desde el hall; la segunda placa no aparece en las láminas ([15](15_distribucion_planos_2024.md), sección 8) |
| Hecho | En `campus_1.webp` se ven **dos** placas "AULA MAGNA" en las puertas de madera a cada lado del hall (izquierda y derecha) |
| Fuente | Propuesta: Aula Magna en N1-9 (x 0–15, y 13.5–26). La placa se asigna a esta sala (Inferido, de la fuente previa) |
| Problema | La pared de letras está en una posición desconocida del hall. Dos puertas "AULA MAGNA" pueden ser dos accesos a la misma sala, o dos salas distintas con el mismo nombre |
| Decisión por defecto | Una sala de conferencias con dos accesos desde el hall |
| Acción | Confirmar en sitio (P-05) |

### C-15 · Posición del núcleo vertical: SE en la propuesta, NE en el modelo previo

| Campo | Contenido |
|---|---|
| Fuente A | `PLANO_RELATIVO`, sección 4: "Núcleo vertical... al SE" (plano: x 18–24, y 2–8) |
| Fuente B | Modelo previo (según la nota de trabajo): "NE core stair connecting all floors" |
| Efecto | La escalera del modelo previo estaría en el lado opuesto del núcleo de la propuesta |
| Decisión por defecto | **Actualizada (2026-11-12, distribución ajustada):** núcleo centro-este en x 13.0–18.4, y 9.9–14.3, sobre el grupo de equipos de azotea del satélite. El SE de la versión anterior (x 18–22, y 2–8) queda fuera del contorno. Confirmar en sitio (P-05). Desfase vertical de 2.0 m con la transformación de [11](11_distribucion_interior.md): ver C-20 |
| Acción | Confirmar en sitio la posición de la escalera principal (P-05) |

### C-16 · Desnivel de la escalera exterior: 1.5–1.8 m frente a ≈ 3.75 m (foto)

| Campo | Contenido |
|---|---|
| Estado | **Resuelta** por la decisión de niveles (2026-11-12). Pendiente de confirmación en campo |
| Estado histórico | Histórica: ver [03](03_geometria_general.md), sección 5.1 |
| Fuente A | [06](06_circulacion_vertical_y_accesos.md), sección 2 (versión previa): desnivel vereda → N1 de 1.5–1.8 m (Medido en foto, baja-media) y 9 o 10 contrapasos |
| Fuente B | [10](10_frontis_detallado.md), sección 5: deck N1 medido en **3.75 m** (rango 3.40–3.90), 20 a 21 contrahuellas por conteo visual |
| Problema | El desnivel cambia el contrapaso, el número de tramos, la altura del deck y la del vestíbulo |
| Decisión | **0.00 = piso del semisótano = nivel de calle. N1 = +3.50 m** (entrepiso típico). Escalera exterior: 3.50 m de modelo, 20 contrapasos de 0.175 m en 2 tramos de 10, con descanso intermedio. El valor medido (3.75; rango 3.40–3.90) se conserva como Medido en foto |
| Evidencia | Escala de `gob1.jpg` de 50, 57 y 52 px/m (puerta de servicio, baranda del podio y paso de forjados; [10](10_frontis_detallado.md), 1.3). La referencia de forjados depende del entrepiso de 3.50 supuesto, así que la independencia es parcial. La azotea medida a +17.5 coincide con 4 × 3.50 + 3.50 = 17.50. Las cotas de forjado medidas (3.75, 7.25, 10.6, 13.9) quedan a ±0.4 m de los NPT del modelo |
| Efecto | Escalera exterior (3.50 m, no 1.65), altura del deck N1, altura del vestíbulo y contrapaso del tramo exterior |
| Acción | Nivel láser desde la vereda hasta el deck (P-02) y conteo de contrahuellas en sitio ([09](09_checklist_levantamiento.md), EX-1 a EX-3) |

### C-17 · Vacío de doble altura frente a altura libre de 2.7 m en el vestíbulo

| Campo | Contenido |
|---|---|
| Fuente A | [10](10_frontis_detallado.md), §4.8: vidrio fumé de z 3.75 a 10.4 (doble altura) |
| Fuente B | Foto `lobby_left.jpg` y `campus_1.webp`: altura libre de 2.6–2.7 m en el muro de letras ([11](11_distribucion_interior.md), sección 3) |
| Efecto | Define si existe vacío N1–N2 y terraza N3 sobre el vestíbulo |
| Decisión por defecto | Vestíbulo N1 con cielorraso 2.70 m; vacío N2 sobre el vestíbulo (x 8.0–12.3, y 0.3–6.0); terraza N3 encima |
| Acción | Fotografía desde N2 o medición del forjado (P-05) |

### C-18 · Aulas de N1 no caben junto al Aula Magna del programa

| Campo | Contenido |
|---|---|
| Estado | **Superada** (2026-11-13): las láminas dan AULA 01 y AULA 02 de 51.58 y 51.00 m² (aforo 40 c/u) y AULA MAGNA de 64.46 m² (aforo 72), que caben en N1 ([15](15_distribucion_planos_2024.md), sección 7) |
| Fuente A | [02](02_programa_arquitectonico.md): 2 aulas de 72 y 68 m² más sala de conferencias de 187.5 m² |
| Fuente B | Huella de 419.63 m² con contorno irregular ([11](11_distribucion_interior.md), sección 2) |
| Efecto | Aulas de 31.5 y 37.1 m²; Aula Magna de 97.6 m² (≈85 butacas) |
| Decisión por defecto | Propuesta de [11](11_distribucion_interior.md), sección 9, opción 1 |
| Acción | Decisión de la EPIS o la UNA (ver [11](11_distribucion_interior.md), sección 9) |

### C-19 · Muro de letras del vestíbulo: 3.8 m en planta frente a 4.3–4.8 m en la foto

| Campo | Contenido |
|---|---|
| Fuente A | Foto: ancho del muro entre las dos puertas AULA MAGNA, 4.3–4.8 m ([11](11_distribucion_interior.md), sección 3) |
| Fuente B | Plano adoptado: 3.8 m entre puertas de 1.20 m |
| Efecto | Posición de las puertas del Aula Magna |
| Decisión por defecto | 3.8 m (geometría de la huella) |
| Acción | Medir con cinta en sitio (P-05) |

### C-20 · Desfase vertical de 2.0 m: transformación satélite → planta frente al origen del polígono

| Campo | Contenido |
|---|---|
| Estado | **Abierta** (2026-11-13). Posición del núcleo desde las láminas (ascensor en el marco `planos_2024`; [15](15_distribucion_planos_2024.md), sección 3). Relación con el polígono satelital de 03 abierta; pendiente la medición en sitio |
| Fuente A | [11](11_distribucion_interior.md), sección 2.2 (A-28): `y_planta = 14.1 + N`, con control en V01 y V10 (error ±1.5 m). Con esta fórmula el grupo de equipos queda en y 9.2–14.6 |
| Fuente B | Polígono de 20 vértices ([03](03_geometria_general.md), sección 2): su borde sur es y = 0. En la misma imagen el borde sur del trazo está en N = −16.1 m, así que `y_planta = N + 16.1`. Con esta fórmula el grupo de equipos queda en y 11.2–16.6 |
| Problema | Las dos fórmulas dan posiciones distintas de la cubierta respecto del contorno (Δy = 2.0 m). El núcleo y los equipos están en la posición de A; el contorno, en la de B |
| Decisión por defecto | Mantener el núcleo de [11](11_distribucion_interior.md) (x 13.0–18.4, y 9.9–14.3) y el polígono de 20 vértices. El núcleo queda **pendiente de confirmación**. Si se adopta B, el núcleo se desplazaría a y 11.9–16.3 |
| Evidencia | Medición procesada de `mask_vis.png` y `grid.png` (escala 21.12 px/m; [03](03_geometria_general.md), sección 2.2). Las dos lecturas coinciden en x (E + 11.2 pone el borde O del contorno en x 0.4) y difieren en y |
| Efecto | Posición vertical del núcleo, de los equipos de azotea y de los recintos de la fachada N. El área de planta no cambia |
| Acción | Medir en sitio, con cinta o láser, la distancia entre el muro S de la fachada y la cara S de la caja de escalera, y la cara N del núcleo respecto al muro N (P-05, P-02) |

### C-21 · Nivel del piso del garaje y pendiente de la rampa

| Campo | Contenido |
|---|---|
| Estado | **Abierta** (2026-11-13). Pendiente de medición en sitio (SS-8, P-02) |
| Fuente A | [03](03_geometria_general.md), sección 5.1: piso del semisótano = 0.00 = nivel de calle |
| Fuente B | [10](10_frontis_detallado.md), sección 2.4 y D-13: umbral del portón a +0.3 a +0.5 m respecto a la vereda |
| Fuente C | [05](05_plantas_por_nivel.md): rampa SS-5 de 1.4 m en y. Con 0.40 m de desnivel la pendiente sería de ≈ 29 %, no apta. [12](12_normativa_aplicable.md), sección 2.8 la marca inconsistente |
| Efecto | Nivel del semisótano, posición del vano y de la rampa, y el frontis. La norma de pendiente de rampa de garaje no está verificada en este documento |
| Decisión por defecto | Mantener 0.00 en [03](03_geometria_general.md) y marcar el umbral de [10](10_frontis_detallado.md) como dato de foto |
| Acción | Nivel láser entre la vereda y el piso del garaje; medir largo y pendiente de la rampa (SS-8, P-02) |

### C-22 · Paso de escalera de 0.28 m frente al mínimo de 0.30 m para educación

| Campo | Contenido |
|---|---|
| Estado | **Abierta** |
| Fuente A | Diseño propuesto: paso (huella) de 0.28 m ([06](06_circulacion_vertical_y_accesos.md), A-16) |
| Fuente B | RNE A.010, art. 23.2 (verificado en web, RM 191-2021-VIVIENDA): paso de 0.30 m en salud y educación, contrapaso de 0.18 m máximo. Fuente oficial: cdn.www.gob.pe |
| Efecto | Con 0.30 m la proyección de la escalera exterior pasa de 6.8 a 7.2 m (A-26). Afecta el largo de la escalera y la posición de su descanso |
| Decisión por defecto | Ajustar a 0.30 m en el modelo; el cambio no altera la huella del núcleo |
| Acción | Confirmar el ajuste en [06](06_circulacion_vertical_y_accesos.md) y revisar el largo en planta |

### C-23 · Cabina de ascensor de 1.10 m y puerta de cabina

| Campo | Contenido |
|---|---|
| Estado | **Abierta** (la premisa de puerta de 1.00 m queda corregida) |
| Fuente A | Propuesta: cabina de referencia 1.10 × 1.40 m ([06](06_circulacion_vertical_y_accesos.md), A-18; [11](11_distribucion_interior.md), SS-2 y N1-C2) |
| Fuente B | RNE A.120, art. 8 b (verificado en web, RM 075-2023-VIVIENDA): cabina de 1.20 m de ancho y 1.40 m de fondo, o de 1.50 × 1.40 m |
| Fuente C | A.120, art. 8 e (verificado en web): puerta de 0.80 m para ascensores de hasta 600 kg; 0.90 m para más de 600 kg. **No es 1.00 m**, como decía [12](12_normativa_aplicable.md) |
| Efecto | La cabina de 1.10 m no cumple. La puerta cumple solo si el ascensor es de más de 600 kg y lleva 0.90 m; con 0.80 m, solo si es de hasta 600 kg |
| Decisión por defecto | Modelar cabina de 1.50 × 1.40 m en el hueco de 2.0 × 1.8 m. Puerta: 0.90 m si el ascensor es de más de 600 kg (art. 8 e, regla específica). **Duda sin resolver:** el art. 4 b de A.120 exige vano de 1.00 m en general; no está claro si prevalece sobre la regla específica del ascensor. Verificar con el fabricante y con la autoridad municipal |
| Acción | Confirmar capacidad nominal (kg) y dimensiones con el fabricante (P-14) |

### C-24 · Puertas de 0.80 y 0.90 m frente al vano mínimo de 1.00 m

| Campo | Contenido |
|---|---|
| Estado | **Abierta** |
| Fuente A | Propuesta: puertas de 0.80 m (SS.HH., cabina de sonido, cuartos de instalaciones) y 0.90 m (oficinas, depósitos, data center) ([12](12_normativa_aplicable.md), sección 2.6; [11](11_distribucion_interior.md), sección 7; [07](07_interiores_acabados_senaletica.md)) |
| Fuente B | RNE A.040, art. 16.1 a (verificado en copia secundaria, RM 068-2020-VIVIENDA; el PDF oficial es escaneado, ver [13](13_fuentes_web_corroboradas.md) §8): vano mínimo de 1.00 m. A.120, art. 4 b: vano mínimo de 1.00 m en rutas accesibles |
| Efecto | Todas estas puertas no cumplen. Son 0.80 o 0.90 m en varios recintos, no un caso aislado |
| Decisión por defecto | Modelar todas las puertas de uso general con vano de 1.00 m |
| Acción | Ajustar la lista de puertas en [11](11_distribucion_interior.md) y [07](07_interiores_acabados_senaletica.md) |

### C-25 · SS.HH. de N1 en hora pico (130 personas)

| Campo | Contenido |
|---|---|
| Estado | **Abierta** (2026-11-13). Recalcular con la distribución de [15](15_distribucion_planos_2024.md): SS.HH. de N1 para varones, damas y personas con discapacidad; N2 a N4 con SS.HH. docentes. Queda abierto |
| Fuente A | Propuesta: 2 aseos hombres y 2 aseos mujeres en N1 ([12](12_normativa_aplicable.md), sección 2.2) |
| Fuente B | RNE A.040, Cuadro 7 (verificado en copia secundaria; ver [13](13_fuentes_web_corroboradas.md) §8): hombres, 1 inodoro cada 60, 1 lavatorio cada 30, 1 urinario cada 60; mujeres, 1 inodoro cada 30 y 1 lavatorio cada 30 |
| Efecto | Con 130 personas en hora pico el déficit reportado en [12](12_normativa_aplicable.md) (línea 149) era de 1 lavatorio de hombres, 1 inodoro de mujeres y 1 lavatorio de mujeres con 131 personas. **Recalculado (A.040 Cuadro 7; división 65 H / 65 M): requerido H inodoro 2, lavatorio 3, urinario 2; M inodoro 3, lavatorio 3. El déficit no cambia: falta 1 lavatorio H, 1 inodoro M y 1 lavatorio M** |
| Decisión por defecto | Marcar **no cumple** hasta resolver la distribución |
| Acción | Redistribuir aforo o ampliar SS.HH. con decisión humana |

### C-26 · Puerta N1-4 → N1-9 declarada en una ficha y ausente en la otra

| Campo | Contenido |
|---|---|
| Estado | **Superada** (2026-11-13). Se refiere a la propuesta 05/11. Las láminas no tienen los códigos N1-4, N1-9 ni N4-8 ([15](15_distribucion_planos_2024.md), sección 8). Se conserva como registro |
| Fuente A | Ficha N1-4 de [11](11_distribucion_interior.md), §6.2: puerta 1.20 m hacia Sala de conferencias - Aula Magna (N1-9) |
| Fuente B | Ficha N1-9 de [11](11_distribucion_interior.md), §6.2: dos puertas de 1.20 m desde el vestíbulo (N1-7); no lista una puerta desde N1-4 |
| Efecto | Si la puerta existe, el Aula Magna tiene una tercera salida, además de las dos puertas del vestíbulo |
| Decisión por defecto | No modelar la puerta N1-4 → N1-9 hasta confirmarla |
| Acción | Confirmar con plano o en sitio (P-05) |

### C-27 · Ancho de puerta distinto según la ficha de cada lado

| Campo | Contenido |
|---|---|
| Estado | **Superada** (2026-11-13). Se refiere a la propuesta 05/11. En las láminas cada puerta aparece en sus dos lados con un solo ancho (`verificar.py`, aviso a; [15](15_distribucion_planos_2024.md), sección 9). Se conserva como registro |
| Hecho | 40 puertas de [11](11_distribucion_interior.md) tienen un ancho en la ficha del pasillo (casi siempre 1.20 m) y otro en la ficha del recinto (0.80, 0.90 o 1.00 m). Ejemplos: N1-4→N1-B 1.20 / N1-B→N1-4 0.80; SS-4↔SS-5 2.60 / 1.20; SS-6↔SS-7 0.90 / 1.20 |
| Efecto | Ancho de vano en el modelo y comprobación de C-24 |
| Decisión por defecto | Para modelar: vano de **1.00 m** en puertas de uso general (C-24); se conservan N1-7 acceso principal 1.80 m, Aula Magna 2 × 1.20 m y portón SS-4 2.60 m |
| Acción | Unificar cada par en [11](11_distribucion_interior.md) con plano o medición (P-01, P-02). Lista completa: salida de `python3 docs/edificio/datos/verificar.py`, sección i |

### C-28 · Escala absoluta de las láminas no calibrada

| Campo | Contenido |
|---|---|
| Estado | **Abierta** (2026-11-13). Factor `factor_escala_correccion` = 1.0 hasta medir. Detalle en [15](15_distribucion_planos_2024.md), sección 4 |
| Fuente A | Láminas OGIU de junio de 2024, escala 1/50 nominal. Cada lámina se calibró con una huella de escalera supuesta de 0.29 m (incertidumbre por lectura ±3.5–4.0 %) |
| Fuente B | Huella satelital de 03 (419.63 m², caja 25.1 × 26.0 m). Profundidad de N2 a N4 en la caja del marco: +15.7 a +18.6 %; en ejes del edificio: +3.3 a +6.5 % |
| Efecto | El error del conjunto supera la incertidumbre por lectura. Las áreas y las dimensiones absolutas pueden estar a escala errónea; las relativas dentro de una misma lámina son más fiables |
| Decisión por defecto | No reescalar. Se usa 1.0 y se reporta |
| Acción | Medir en sitio una dimensión larga del edificio (P-02; [09](09_checklist_levantamiento.md)). Si difiere, cambiar `FACTOR_ESCALA_CORRECCION` en `extraer.py` y regenerar |

### C-29 · Contorno del semisótano de 587 m² frente a la huella satelital de 419.63 m²

| Campo | Contenido |
|---|---|
| Estado | **Abierta** (2026-11-13) |
| Fuente A | Contorno del SS en las láminas: 587.19 m² (playa de estacionamiento 430.26 m², rampa vehicular 82.96 m²) ([15](15_distribucion_planos_2024.md), sección 5) |
| Fuente B | Huella de 20 vértices de 03, sección 2: 419.63 m² |
| Diferencia | +39.9 % |
| Efecto | La envolvente del semisótano supera la huella satelital. El polígono de 03 no coincide con el marco de las láminas (RMS 2.42 m en SS) |
| Decisión por defecto | Usar el contorno de la lámina para el SS (`recintos.json`). El polígono de 03 queda como contraste |
| Acción | Medir la huella del semisótano en sitio (P-02) y confirmar playa y rampa (P-05) |

### C-30 · Escaleras del SS y de N3 distintas de N2 en la digitalización

| Campo | Contenido |
|---|---|
| Estado | **Abierta** (2026-11-13). Cifras reportadas por la digitalización; no encontradas en `recintos.json` al redactar. Verificar al regenerar |
| Hecho | Escalera del SS con tramo de 5.06 m; escalera de N3 0.5 m más ancha que la de N2 |
| Efecto | Si se confirma, la escalera no se repite igual entre niveles. Afecta el núcleo apilado de [15](15_distribucion_planos_2024.md), sección 3 |
| Decisión por defecto | Modelar cada nivel con su polígono de `recintos.json`; no forzar una escalera repetida |
| Acción | Medir la caja de escalera en SS, N2 y N3 ([09](09_checklist_levantamiento.md), NC-1 y NC-5) |

## 3. Supuestos (A-)

Todo valor de esta lista es **Supuesto**. Se reemplaza por medición o planos.

| ID | Supuesto | Valor usado | Dónde se usa | Cómo verificar |
|---|---|---|---|---|
| A-01 | Norte geográfico = eje +y | Norte arriba en Maps; norte de las láminas ≈10.4° respecto del eje +y del marco `planos_2024` ([15](15_distribucion_planos_2024.md), sección 3) | Toda la carpeta | Brújula o sombra al mediodía |
| A-02 | Cota de referencia (NPT 0.00) = piso del semisótano = pavimento frente al podio (nivel de calle) | 0.00 m | [03](03_geometria_general.md), [06](06_circulacion_vertical_y_accesos.md), [10](10_frontis_detallado.md) | Nivel láser desde la vereda (P-02) |
| A-03 | NPT de cada nivel | 0.00, +3.50, +7.00, +10.50, +14.00, +17.50 | [03](03_geometria_general.md) | Nivel láser en cada piso |
| A-04 | Entrepiso típico | 3.50 m | [03](03_geometria_general.md) | Medir en caja de escalera |
| A-05 | Espesor de losa | 0.25 m | [03](03_geometria_general.md) | Medir en corte o en ensayo |
| A-06 | Altura libre | 2.70 m | [03](03_geometria_general.md), [07](07_interiores_acabados_senaletica.md) | Medir en cada recinto |
| A-07 | Parapeto sobre azotea | 1.05 m (cota 18.55); pórtico de la torre izquierda ≈ 2.2 m (cota 19.70) | [03](03_geometria_general.md), [10](10_frontis_detallado.md) | Medir |
| A-08 | Equipos de azotea | 1.5 a 2.5 m | [03](03_geometria_general.md) | Medir |
| A-09 | Posición de cada recinto | Según láminas OGIU 2024 (`recintos.json`, Medido en imagen; [15](15_distribucion_planos_2024.md)) | Toda la carpeta | Plano oficial o levantamiento |
| A-10 | Tamaño de recintos | Según láminas OGIU 2024 (`area_m2`, Medido en imagen; [15](15_distribucion_planos_2024.md)) | Toda la carpeta | Medición |
| A-11 | Estacionamiento: 5 a 7 plazas en SS-4 (corregido; el valor 8 a 10 de la propuesta original no cabe con plazas de 5.00 m) | 5–7 | [02](02_programa_arquitectonico.md), [12](12_normativa_aplicable.md) (2.8) | Contar plazas (P-23). Las láminas de SS no dibujan plazas ([15](15_distribucion_planos_2024.md), sección 5) |
| A-12 | Aforo en aula | 1.5 m² por alumno | [02](02_programa_arquitectonico.md) | Criterio de la propuesta; no verificado |
| A-13 | Aforo en laboratorio | 2.5–3.5 m² por puesto (referencia 3.0) | [02](02_programa_arquitectonico.md) | Criterio de la propuesta; no verificado |
| A-14 | Aula Magna | 85 butacas (cálculo de [11](11_distribucion_interior.md), sección 6.2; no está en [02](02_programa_arquitectonico.md)) | [11](11_distribucion_interior.md) | Contar butacas |
| A-15 | Contrapaso escalera principal y exterior | 0.175 m (3.50 ÷ 20; C-16) | [03](03_geometria_general.md), [06](06_circulacion_vertical_y_accesos.md) | Medir |
| A-16 | Huella de escalera | 0.28 m | [06](06_circulacion_vertical_y_accesos.md) | Medir |
| A-17 | Ancho de escaleras | 1.20 m por tramo | [06](06_circulacion_vertical_y_accesos.md) | Medir |
| A-18 | Ascensor: hueco 2.0 × 1.8 m, cabina 1.10 × 1.40 m (propuesta original; no cumple A.120 8 b; modelo usa 1.50 × 1.40, ver C-23) | Ver [06](06_circulacion_vertical_y_accesos.md) | [06](06_circulacion_vertical_y_accesos.md) | Medir |
| A-19 | Tamaño y forma de la baranda | Altura 1.0 m, tubo horizontal | [04](04_fachadas_materiales_colores.md), [06](06_circulacion_vertical_y_accesos.md) | Medir |
| A-20 | Colores de fachada | Hexadecimales de [04](04_fachadas_materiales_colores.md) | [04](04_fachadas_materiales_colores.md) | Muestras o fotos de cerca |
| A-21 | Pasillo de 2.00 m de ancho | **Superado** (2026-11-13): se refería a la propuesta 05/11 | [05](05_plantas_por_nivel.md) (histórico) | Ninguna; ver [15](15_distribucion_planos_2024.md) |
| A-22 | Cubículos docentes de 1.5 × 2.0 m | Referencia | [02](02_programa_arquitectonico.md) | No verificado |
| A-23 | Mobiliario y dimensiones | Ver [07](07_interiores_acabados_senaletica.md), sección 5 | [07](07_interiores_acabados_senaletica.md) | No es norma; verificar con proveedor |
| A-24 | Puertas y ventanas propuestas | Ver [05](05_plantas_por_nivel.md) | [05](05_plantas_por_nivel.md) | Medir |
| A-25 | Estructura: grilla de ejes | Ver [03](03_geometria_general.md), sección 4 | [03](03_geometria_general.md) | Planos estructurales (grilla de [03](03_geometria_general.md), sección 4, alineada con [11](11_distribucion_interior.md); la grilla anterior queda retirada) |
| A-26 | Escalera exterior fuera del contorno, sobre la vereda frente S; llega al deck N1 (y ≈ 0) | Proyección 5.5–7 m hacia el S | [05](05_plantas_por_nivel.md), [06](06_circulacion_vertical_y_accesos.md) | Medición en sitio |
| A-27 | Eje x de la fachada = eje x de la planta (offset 0) | Vestíbulo x 8.0–12.3; garaje SE x 12.5–17.6 | [11](11_distribucion_interior.md), sección 2.2 | Planos o medición de fachada |
| A-28 | Transformación satélite a planta: x = E + 11.2; nota: la versión B (`y = N + 16.1`, ±0.5 m) es la que adoptan 03 y 11; la decisión sobre cuál aplica queda abierta en C-20 | Equipos de azotea x 14.8–19.1; y 9.2–14.6 con la versión A, y 11.2–16.6 con la versión B (ver C-20) | [11](11_distribucion_interior.md), sección 2.2 | Levantamiento del techo |
| A-29 | Muro exterior y de separación de 0.20 m | Distancia mínima recinto–contorno 0.22–0.32 m (verificación 2026-11-13) | [11](11_distribucion_interior.md), sección 2.3 | Planos |
| A-30 | Altura libre 2.70 m; Aula Magna 3.50 m (ref.); data center 3.00 m con piso técnico | Ver fichas de [11](11_distribucion_interior.md) | [11](11_distribucion_interior.md) | Medición en cada recinto |
| A-31 | Puertas propuestas del visor: 18 vanos derivados de `recintos.json` para dar acceso a los recintos sin puerta de lámina o sin camino a la escalera. Se generan con `datos/proponer_puertas.py` y **no** modifican la fuente única; el visor las dibuja en magenta | Anchos: 1.20 aulas/laboratorios/auditorio, 1.00 circulación/oficina, 0.90 ascensor, 0.80 técnicos y SS.HH.; muro compartido ≥1.10 m; puerta a la escalera sólo en el descanso de piso (nunca a media altura del tramo); el ascensor abre al hall y, si no lo hay, a la escalera | `datos/puertas_propuesta.json`, visor 3D | Verificar en plano o en sitio; se reemplazan por las puertas reales (P-27) |

## 4. Pendientes (P-)

Cada pendiente indica qué se necesita, por qué importa y cómo se obtiene.

| ID | Prioridad | Pendiente | Por qué importa | Cómo se resuelve |
|---|---|---|---|---|
| P-01 | Alta | Planos oficiales (plantas, cortes, elevaciones) | Reemplaza casi todos los supuestos de geometría | Solicitud de acceso a la información pública (plantilla en [09](09_checklist_levantamiento.md), sección 8) |
| P-02 | Alta | Medidas exteriores: frente, fondo, altura de piso a piso, nivel de la vereda | Verifica el contorno y las alturas | Medición de campo ([09](09_checklist_levantamiento.md), sección 2) |
| P-03 | Alta | Orientación real del edificio | Define qué fachada es cuál | Brújula o sombra. Estado 2026-11-13: las láminas dibujan el norte ≈10.4° en el marco (parcial; [15](15_distribucion_planos_2024.md), sección 3) |
| P-04 | Media | Circulaciones interiores (pasillo de 2.5 m, hall) | No aparecen en la lista oficial | Plano o medición. Estado 2026-11-13: hall y circulaciones dibujados en las láminas ([15](15_distribucion_planos_2024.md), secciones 5 y 9); anchos sin medir |
| P-05 | Alta | Posición real de cada recinto en planta (lado y contacto con fachada) | Coordenadas de `recintos.json` (láminas 2024, Medido en imagen; [15](15_distribucion_planos_2024.md)) | Plano o levantamiento de planta. Estado 2026-11-13: posición desde las láminas; confirmar en sitio |
| P-06 | Baja | Contenido de "entre otros espacios" en el Nivel 4 | La lista oficial puede estar incompleta | Consultar con la oficina de ejecución o con la EPIS. Estado 2026-11-13: **parcial**; cubículos C-01 a C-11, bloque de cubículos y sala de reuniones; Coordinación de Investigación no aparece en las láminas ([15](15_distribucion_planos_2024.md), sección 8) |
| P-07 | Media | Separación del laboratorio de sistemas informáticos y el data center (en la lista oficial son una sola entrada) | Afecta el número de recintos | **Resuelto** (2026-11-13) por lámina: data center separado (N2-DATACENTER, 16.36 m²); el laboratorio de N2 no tiene rótulo propio ([15](15_distribucion_planos_2024.md), sección 8) |
| P-08 | Media | Número y nombre de aulas y ambientes | No hay numeración pública | **Resuelto** (2026-11-13): AULA 01 y AULA 02 (N1); S-01 a S-04 (N2 y N3); C-01 a C-11 (N4) ([15](15_distribucion_planos_2024.md), sección 8) |
| P-09 | Alta | Entrepiso SS a N1 (3.50 adoptado; C-08 y C-16) | Afecta la escalera y el NPT | Confirmar con nivel láser en la caja de escalera |
| P-10 | Alta | Número y ubicación de salidas de emergencia por nivel | Seguridad y circulación | Plano de evacuación de Defensa Civil o levantamiento |
| P-11 | Media | Acceso peatonal sin escalones | Accesibilidad | Revisar la vereda y las entradas |
| P-12 | Media | Función de la escalera lateral del talud (S-EXT-2) | Puede ser un acceso adicional | Observación en sitio |
| P-13 | Baja | Fecha de inicio de obra y fecha de recepción | Cronología del documento | Liquidación (F4) o solicitud de planos (P-01) |
| P-14 | Media | Paradas del ascensor | Modelo de circulación | Observación en sitio |
| P-15 | Baja | Equipos de azotea (altura, forma, cuartos) | Silueta de la azotea | Medición o foto cercana |
| P-16 | Baja | Ventilación del hall, luminarias exteriores, señal de salida exterior, detector de humo | Detalles de acabado | Fotos o inspección |
| P-17 | Alta | Segunda escalera de evacuación (RNE A.040, art. 18: mínimo dos escaleras en edificio de más de un piso) | El edificio tiene 4 niveles, así que la excepción de hasta 3 pisos no aplica. Cambia el núcleo en todos los niveles | Revisar planta de evacuación; decisión humana ([12](12_normativa_aplicable.md), sección 2.5). Estado 2026-11-13: **abierto**. Las láminas dibujan una sola escalera interior en cada nivel: confirma el núcleo, pero no cubre la segunda escalera ([15](15_distribucion_planos_2024.md), sección 8). Incumplimiento probable |
| P-18 | Alta | Ruta accesible desde la calle y aseo accesible por nivel (A.120, art. 13.1; A.040, art. 20.2) | Hoy solo hay escalera exterior sin rampa; no se identifica aseo accesible | Entrada peatonal a nivel de calle con ascensor; revisar aseos ([06](06_circulacion_vertical_y_accesos.md)). Estado 2026-11-13: **parcial**. SS.HH. para personas con discapacidad y rampas 10 % en N1; falta aseo accesible en N2 a N4 ([15](15_distribucion_planos_2024.md), sección 8) |
| P-20 | Media | Ventilación permanente y cruzada de aulas, Aula Magna y SS.HH. (A.040, art. 8.2) | No evaluable sin porcentaje de vano | Medir vanos en sitio; decisión sobre ventilación mecánica ([12](12_normativa_aplicable.md), sección 2.9) |
| P-21 | Alta | Evacuación: recorrido máximo de 45 m sin rociadores o 60 m con rociadores (A.010, art. 20 c, verificado en web) | La estimación de 44 a 49 m está en el límite o por encima | Medición del recorrido real y plano de evacuación |
| P-22 | Media | Nivel de ingreso del ascensor (A.010, art. 34.1 a: obligatorio desde 12.00 m sobre el nivel de ingreso) | Define si el ascensor es obligatorio solo por A.120 | Confirmar el nivel de ingreso (P-11) |
| P-23 | Media | Número de plazas de estacionamiento en SS-4 | La geometría da 5 a 7 plazas frente a 8 a 10 de A-11. Plazas de 3.00 × 5.00 m (público) o 2.70 × 5.00 m (privado), según A.010 Cuadros 03 y 04 (verificado en web) | Contar en plano o en sitio. Estado 2026-11-13: las láminas de SS no dibujan plazas; abierto ([15](15_distribucion_planos_2024.md), sección 5) |
| P-24 | Media | N4-8 sin acceso directo a circulación (solo por N4-7, funciona como antesala) | Define cómo se llega a N4-8 y si su acceso depende de la Dirección de Estudios | Plano o visita en sitio ([11](11_distribucion_interior.md), N4-8). **Superado** (2026-11-13): se refería a la propuesta 05/11; ver [15](15_distribucion_planos_2024.md), sección 8 |
| P-25 | Media | Losa de la terraza N3-T sobre el vacío N2-V: apoyo estructural no documentado (vigas o voladizo) | Terraza de 24.51 m² sin apoyo documentado en N2; define la estructura del vacío y de la terraza | Planos estructurales (P-01) o medición en sitio ([11](11_distribucion_interior.md), N3-T). **Superado** (2026-11-13): se refería a la propuesta 05/11; ver [15](15_distribucion_planos_2024.md), sección 8 |

| P-26 | Baja | Ambientes que nombra la nota de la EPIS de 2026 sin código en 02 ni 11: "auditorios" (en plural), "Laboratorios de Redes y Ciberseguridad", "espacios colaborativos" tipo coworking, y el Laboratorio de Cloud Computing y Big Data (inaugurado el 10/01/2026). La nota no nombra el pabellón ni el piso | Pueden ser recintos ya existentes renombrados (p. ej. N3-A, N3-5, N2-5) o ambientes de otro edificio | Consulta a la EPIS o levantamiento; ver [13](13_fuentes_web_corroboradas.md), sección 9 |
| P-27 | Media | Puertas no visibles en las láminas para algunos recintos (lista en `recintos.json`: recintos sin puerta de uso; [15](15_distribucion_planos_2024.md), sección 9) | Sin puerta no hay camino de acceso ni de evacuación modelable; se modelan cerrados y se listan en el reporte. Mientras se confirman, **A-31** propone 18 vanos (Supuesto, magenta en el visor) para poder recorrer el edificio | Confirmar en plano o en sitio; la unidad de puertas las agrega al regenerar y se retira la propuesta |

## 5. Preguntas abiertas (para el responsable de la obra)

Estas preguntas se pueden enviar junto con la solicitud de planos:

1. ¿Existen planos "tal como construido" (as-built) del pabellón con las plantas de cada nivel?
2. ¿El semisótano tiene piso a nivel de la vereda o está enterrado en el fondo? En el frente la foto lo muestra a nivel de calle; confirmar el NPT en sitio.
3. ¿El ingreso vehicular está en el frente sur o en el lado este?
4. ¿La terraza del Nivel 3 está cubierta por la del Nivel 4?
5. ¿Cuántas aulas tiene el Nivel 1 y cuál es su número?
6. ¿Qué ambientes se incluyen en "entre otros espacios" del Nivel 4?
7. ¿El laboratorio de sistemas informáticos y el data center son recintos separados?
8. ¿Cuál es la altura real de entrepiso?
9. ¿Cuántas paradas tiene el ascensor?
10. ¿Qué es la escalera metálica del lado derecho del garaje?

## 6. Qué se puede modelar ya, y qué no

| Parte | ¿Se puede modelar ya? | Condición |
|---|---|---|
| Caja envolvente exterior (contorno de 20 vértices) | Sí | Usar [03](03_geometria_general.md), sección 2 |
| Niveles y alturas (NPT) | Sí, con el sistema de niveles de [03](03_geometria_general.md), sección 5.1 | Cero Inferido; niveles medidos en foto (±0.3 m) |
| Escalera exterior | Sí, en forma general | Dimensiones de referencia |
| Fachada con muro cortina y piedra | Sí, en forma general | Colores de [04](04_fachadas_materiales_colores.md) como aproximados |
| Plantas interiores | Sí, desde las láminas OGIU 2024 ([15](15_distribucion_planos_2024.md), `datos/recintos.json`): nombres oficiales, geometría Medido en imagen | Escala absoluta sin calibrar (C-28); puertas no visibles en 10 recintos (P-27) |
| Puertas y ventanas | Solo como propuesta | A-24 |
| Garaje y rampa | Sí, en forma general (C-07 resuelta por foto) | Posición según foto; pendiente y ancho de la rampa Supuesto |
| Acabados interiores | Solo en lobby | Resto: Supuesto |
| Mobiliario | Sí, como referencia | A-23 |

## Checklist

- [ ] Las 30 contradicciones (C-01 a C-30) tienen decisión y acción; C-02, C-05, C-07, C-08 y C-16 están resueltas, C-10 reabierta (C-02 y C-05 en [03](03_geometria_general.md), sección 8); C-15 está actualizada; C-17 a C-19 son nuevas; C-20 está abierta; C-28 a C-30 son nuevas (2026-11-13, láminas OGIU; [15](15_distribucion_planos_2024.md)).
- [ ] Los supuestos A-01 a A-31 tienen un método de verificación.
- [ ] Los pendientes P-01 a P-27 tienen prioridad.
- [ ] Las preguntas abiertas están listas para enviar.

## Siguiente paso

Llenar el levantamiento de [09](09_checklist_levantamiento.md). Al volver con medidas, actualizar [03](03_geometria_general.md) y [05](05_plantas_por_nivel.md) primero, porque son las fuentes únicas.

## Historial de cambios

### 2026-11-13 · Láminas OGIU 2024 digitalizadas (doc 15)

- **Distribución desde las láminas:** SS, N1 a N4 digitalizados desde las láminas OGIU de junio de 2024 ([15](15_distribucion_planos_2024.md)); 86 recintos en `datos/recintos.json` (schema 2). Marco propio `planos_2024`; el polígono de 03 no coincide (RMS 2.42 m en SS).
- **Resueltas o actualizadas:** P-07 y P-08 (resueltas); C-18 (superada); C-14, C-20, P-03, P-04, P-05, P-06, P-17, P-18, P-23, C-25, C-05, A-01, A-09, A-10 y A-11 (actualizadas con estado).
- **Superadas (propuesta 05/11):** C-26, C-27, P-24, P-25 y A-21. Se conservan como registro.
- **Nuevas:** C-28 (escala absoluta no calibrada), C-29 (contorno del SS de 587 m² frente a 419.63 m²), C-30 (escaleras del SS y N3 distintas de N2) y P-27 (puertas no visibles).
- **Documentos:** 05 y 11 con aviso de histórico; 02 con uso 2024 frente a 2021; 14 en v4; README y 09 actualizados.

### 2026-11-13 · Auditoría con fuentes primarias (correcciones de texto)

- **C-10 reabierta:** el umbral del portón (+0.3 a +0.5 m, [10](10_frontis_detallado.md) §2.4) contradice el 0.00 de modelo. Se conserva 0.00 hasta medir (ver C-21).
- **Fuentes de normativa:** A.040 se cita como verificado en copia secundaria (el PDF oficial es escaneado; [13](13_fuentes_web_corroboradas.md) §8).
- **C-25 recalculada** con A.040 Cuadro 7 y división 65 H / 65 M: el déficit no cambia.
- **C-01 y A-18, A-21:** modelo previo marcado como no verificable; hueco de ascensor 2.0 × 1.8 m; pasillo 2.00 m.

### 2026-11-13 · Geometría (03) sobre el polígono de 20 vértices y medición procesada en imagen

- **03 reescrito:** el polígono de 20 vértices es la referencia (419.63 m²). Se retiran el rectángulo de 24 m y su grilla (historial en [03](03_geometria_general.md), sección 8). Nueva grilla estructural en [03](03_geometria_general.md), sección 4, alineada con el núcleo de [11](11_distribucion_interior.md).
- **Medición procesada** ([03](03_geometria_general.md), sección 2.2): escala de 21.12 px/m (rejilla de `grid.png`); contorno de ≈387 m², un 8 % menos que el polígono. Alternativa documentada; no sustituye al polígono. La barra de escala de Google da 22.6 px/m (+7 % respecto a la rejilla; C-12).
- **Elementos de cubierta en metros** ([03](03_geometria_general.md), sección 2.3): grupo de equipos x 14.3–19.0, y 11.2–16.6 en el marco del polígono.
- **Nuevo C-20:** desfase vertical de 2.0 m entre A-28 y el origen del polígono. Abierto.
- **Resueltas en 03:** C-02 (ancho de la planta 25.1 m, por contorno) y C-05 (tabla por recinto retirada con el rectángulo).
- **Sin cambio:** NPT y sistema de niveles, coordenadas de recintos de [05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md).

### 2026-11-12 · Reconciliación con el análisis de frontis

- **Sistema de niveles reemplazado.** Antes: cota de referencia en la vereda; semisótano −1.65; N1 +1.65 (entrepiso SS–N1 de 3.30); N2 +5.15; N3 +8.65; N4 +12.15; azotea +15.65; parapeto +16.70. Ahora: 0.00 = piso del semisótano = nivel de calle; N1 +3.50; N2 +7.00; N3 +10.50; N4 +14.00; azotea +17.50; parapeto +18.55 (Supuesto); pórtico de la torre izquierda +19.70.
- **Por qué:** (a) el garaje y el pavimento frente al podio están a nivel de calle, al mismo nivel que el piso del semisótano; (b) tres referencias de escala de `gob1.jpg` (puerta de servicio, baranda del podio y paso de forjados) dan 50–57 px/m, con forjados medidos en +3.75, +7.25, +10.6, +13.9 y azotea en +17.5; (c) la azotea medida coincide con 4 × 3.50 + 3.50 del sistema nuevo. La independencia de las tres referencias es parcial, porque la de forjados depende del entrepiso de 3.50 supuesto.
- **Efectos:** escalera exterior de 3.50 m con 20 contrapasos de 0.175 m (antes 1.5 a 1.8 m y 9 o 10 contrapasos); C-08 y C-10 resueltas; C-07 resuelta por foto (portón a la derecha del frente, a nivel de calle); C-16 añadida y resuelta.
- **Sin cambio:** coordenadas de recintos ([05](05_plantas_por_nivel.md)), contorno y área de huella ([03](03_geometria_general.md), sección 2), coordenadas del frontis ([10](10_frontis_detallado.md), secciones 3 y 4).
- **Pendiente:** confirmar con nivel láser el NPT del semisótano, el deck N1 y la azotea; contar contrahuellas en sitio ([09](09_checklist_levantamiento.md)).

### Distribución interior ajustada a la huella (2026-11-12)

- **Nuevo documento:** [11](11_distribucion_interior.md), con recintos como polígonos dentro del contorno de 20 vértices.
- **Reemplazado:** plano 24 × 24 de [05](05_plantas_por_nivel.md). Motivo: 37 % sobre la huella; núcleo SE fuera del contorno; recintos fuera del polígono (C-05).
- **Cambiado:** posición del núcleo (C-15 actualizada), altura de la caja de escalera 2.9 × 4.4 m, ascensor 2.0 × 1.8 m, ducto 2.2 × 2.3 m ([06](06_circulacion_vertical_y_accesos.md)).
- **Nuevas:** C-17, C-18, C-19 y supuestos A-26 a A-30.
- **Pendiente fuera de esta tarea:** [03](03_geometria_general.md) (secciones 3.3 y 4) sigue describiendo el rectángulo 24 × 24 y la grilla; se actualizará en una tarea posterior.

### 2026-11-13 · Verificación geométrica de la distribución

- **Verificación:** 55 recintos verificados con script de áreas exactas (SS 8, N1 10, N2 12, N3 11, N4 14): áreas calculadas = declaradas (±0.005 m²), 0 m² fuera de la huella de 419.63 m², 0 solapes, 05 = 11 (coinciden), núcleo continuo SS–N4.
- **Defectos D1–D10:** corregidos en [05](05_plantas_por_nivel.md), [06](06_circulacion_vertical_y_accesos.md) y [11](11_distribucion_interior.md), o registrados como C-26, P-24 y P-25 en este documento.
