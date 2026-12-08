# 05 · Plantas por nivel (distribución ajustada a la huella real)

> **HISTÓRICO (2026-11-13).** La distribución de este documento era una propuesta sin planos. Queda **superada** por las láminas oficiales OGIU de junio de 2024, digitalizadas en [15](15_distribucion_planos_2024.md). Se conserva como registro. No usar como fuente de distribución.

> **Registro de la propuesta anterior** (ya no es fuente de coordenadas). Esta versión sustituye al plano 24 × 24 m de la compilación anterior. Las coordenadas están en metros, origen en el suroeste de la caja envolvente (ver [03](03_geometria_general.md)), y cada recinto es un **polígono de vértices** dentro del contorno de 20 vértices de la sección 2 de [03](03_geometria_general.md). Las comprobaciones normativas (aforos, escaleras, puertas, evacuación) están en [12](12_normativa_aplicable.md).

## 0. Por qué se reemplazó el plano 24 × 24

- El rectángulo de 24 × 24 m (576 m²) sobrestimaba la huella en **37 %** (419.63 m²). El 30 % del cuadrado queda fuera del contorno (C-05, [08](08_supuestos_contradicciones_pendientes.md)).
- El núcleo vertical SE de la versión anterior (x 18–22, y 2–8) **cae fuera del contorno**: esa zona es el patio abierto de la entrante sur (V12 a V15 de [03](03_geometria_general.md)). Se comprobó con el polígono: (20, 5) y (22, 2.2) quedan fuera; (17, 1.2) del ingreso SE queda dentro.
- Varios recintos tenían entre 24 % y 82 % de su área fuera del contorno (Dirección de Estudios 71 %, cubículos 82 %, cabina de sonido 56 %; doc. 03 §3.3).
- Esta distribución cumple: todos los recintos dentro del contorno con ≥ 0.20 m al perímetro (espesor de muro exterior), sin solapes, y núcleo apilado idéntico en todos los niveles. El detalle de decisiones y evidencias está en [11](11_distribucion_interior.md).

## 1. Convenciones

| Concepto | Convención |
|---|---|
| Coordenadas | x Este, y Norte, m, origen SO de la caja envolvente (doc. 03 §1) |
| Plano ASCII | 1 columna = 0.5 m en x; 1 fila = 1.0 m en y. Norte arriba. `.` = dentro del contorno sin recinto (muros, pasillos residuales, huecos). Espacio = fuera del contorno. Cada letra es un recinto; la leyenda lista la correspondencia |
| Vértices | Recinto rectangular: (x mín, y mín)–(x máx, y máx). Recinto no rectangular: lista de vértices en orden |
| Área | Shoelace sobre los vértices de cada parte. Recintos con varias partes: suma de partes |
| Fachada | Lado del recinto con contacto con el perímetro o el patio (≤ 1.0 m del contorno). Orientación derivada de la normal del lado |
| Confianza | Todas las posiciones son **Supuesto** salvo que se indique otra etiqueta en [11](11_distribucion_interior.md) |

## 2. Resumen de niveles

| Nivel | NPT | Recintos | Suma de recintos (m²) | Vacíos sin forjado (m²) | Área libre, muros y huecos (m²) |
|---|---|---|---|---|---|
| Semisótano (NPT 0.00) | 0.00 | 8 | 288.43 | 0.00 | 131.20 |
| Nivel 1 (NPT +3.50) | +3.50 | 10 | 312.13 | 0.00 | 107.50 |
| Nivel 2 (NPT +7.00) | +7.00 | 12 | 323.32 | 24.51 | 96.31 |
| Nivel 3 (NPT +10.50) | +10.50 | 11 | 325.39 | 0.00 | 94.24 |
| Nivel 4 (NPT +14.00) | +14.00 | 14 | 322.28 | 24.51 | 97.35 |

Huella: **419.63 m²** (shoelace, doc. 03 §3.1). Terrazas abiertas y vacíos sin forjado cuentan como vacío.

## 3. Semisótano (NPT 0.00)

```
+---------------------------------------------------+
|                                                   |
|                         .............             |
|                       ..DDDDDDDDDDDDD.            |
|                   ......DDDDDDDDDDDDD.            |
|                ...DDDDDDDDDDDDDDDDDDD.            |
|            .......DDDDDDDDDDDDDDDDDDD..           |
| ..     ...........DDDDDDDDDDDDDDDDDDD..           |
|  .......FFFFFFFFFFFFFFGGGGGGGGGGGGGGGG.           |
|  .......FFFFFFFFFFFFFFGGGGGGGGGGGGGGGG.           |
|  ......DDDDDDDDDDD....GGGGHHHHHHHGGGGDDDDDDDD...  |
|   .....DDDDDDDDDDD....GGGGHHHHHHHGGGGDDDDDDDD.... |
|   .....DDDDDDDDDDD....GGGGHHHHHHHGGGGDDDDDDDD.....|
|   .....DDDDDDDDDDD....GGGGHHHHHHHGGGGDDDDDDDD.....|
|    ....DDDDDDDDDDD....GGGGAAAAAA.BBBBDDDDDDDD.... |
|    ....DDDDDDDDDDD....GGGGAAAAAACCCC.DDDDDDDD.... |
|    ....DDDDDDDDDDD....GGGGAAAAAACCCC.DDDDDDDD...  |
|     ...DDDDDDDDDDD....GGGGAAAAAACCCC.DDDDDDDD..   |
|     ...DDDDDDDDDDD....GGGG...............         |
|     ...DDDDDDDDDDD....GGGG.....                   |
|      ..DDDDDDDDDDD....GGGG....                    |
|      ..DDDDDDDDDDD....GGGG..                      |
|       .DDDDDDDDDDD........                        |
|       ..DDDDDDDDDDDDDDDDD.                        |
|       ..DDDDDDDDDDDDDDDDD....                     |
|        .DDDDDDDDDDDDDDDDD...........              |
|        .DDDDDDDDDDDDDDDDDEEEEEEEEEE..             |
|         DDDDDDDDDDDDDDDDD.............            |
|                                                   |
+---------------------------------------------------+
```

Leyenda: A = SS-1 Escalera principal (12.8 m²) · B = SS-2 Ascensor (hueco y cabina) (3.6 m²) · C = SS-3 Ducto de instalaciones (5.1 m²) · D = SS-4 Playa de estacionamiento (181.5 m²) · E = SS-5 Ingreso vehicular y maniobra interior (7.1 m²) · F = SS-6 Depósito (15.4 m²) · G = SS-7 Pasillo de acceso a núcleo (SS) (49.0 m²) · H = SS-8 Cuarto de instalaciones (bombeo, tablero) (13.9 m²)

| ID | Recinto | Código propuesto | x–y (bbox, m) | Vértices | Área (m²) | Dimensiones | Fachadas |
|---|---|---|---|---|---|---|---|
| SS-1 | Escalera principal | SS-E | x 13.00–15.90; y 9.90–14.30 | (13.00, 9.90)–(15.90, 14.30) | 12.76 | 2.90 × 4.40 m | sin fachada (interior) |
| SS-2 | Ascensor (hueco y cabina) | SS-A | x 16.40–18.40; y 12.50–14.30 | (16.40, 12.50)–(18.40, 14.30) | 3.60 | 2.00 × 1.80 m | sin fachada (interior) |
| SS-3 | Ducto de instalaciones | SS-D | x 16.00–18.20; y 10.20–12.50 | (16.00, 10.20)–(18.20, 12.50) | 5.06 | 2.20 × 2.30 m | sin fachada (interior) |
| SS-4 | Playa de estacionamiento | SS-4 | x 3.40–22.60; y 0.30–24.80 | (4.20, 0.30)–(12.50, 5.00); (3.40, 5.00)–(9.00, 18.20); (18.40, 10.10)–(22.60, 17.60); [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)] | 181.53 | 8.30 × 4.70 m + 5.60 × 13.20 m + 4.20 × 7.50 m + polígono de 6 vértices | este (4.4 m), norte (4.2 m), sur (12.5 m), oeste (4.7 m) |
| SS-5 | Ingreso vehicular y maniobra interior | SS-5 | x 12.50–17.60; y 0.60–2.00 | (12.50, 0.60)–(17.60, 2.00) | 7.14 | 5.10 × 1.40 m | este (1.4 m), sur (5.1 m) |
| SS-6 | Depósito | SS-6 | x 4.00–11.00; y 18.20–20.40 | (4.00, 18.20)–(11.00, 20.40) | 15.40 | 7.00 × 2.20 m | sin fachada (interior) |
| SS-7 | Pasillo de acceso a núcleo (SS) | SS-P | x 11.00–19.00; y 6.00–20.40 | (11.00, 6.00)–(13.00, 18.40); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40) | 49.00 | 2.00 × 12.40 m + 8.00 × 2.00 m + 2.00 × 4.10 m | este (2.0 m) |
| SS-8 | Cuarto de instalaciones (bombeo, tablero) | SS-I | x 13.00–16.40; y 14.30–18.40 | (13.00, 14.30)–(16.40, 18.40) | 13.94 | 3.40 × 4.10 m | sin fachada (interior) |

suma de recintos 288.43 m² (incluye vacíos 0.00 m²); área libre/muros/huecos 131.20 m².

## 4. Nivel 1 (NPT +3.50)

```
+---------------------------------------------------+
|                                                   |
|                         .............             |
|                       ..HHHHHHHHHHHHH.            |
|                   ......HHHHHHHHHHHHH.            |
|                ...HHHHHHHHHHHHHHHHHHH.            |
|            .......HHHHHHHHHHHHHHHHHHH..           |
| ..     ...........HHHHHHHHHHHHHHHHHHH..           |
|  .......FFFFFFFFFFFFFFJJJJJJJJJJJJJJJJ.           |
|  .......FFFFFFFFFFFFFFJJJJJJJJJJJJJJJJ.           |
|  .....EEEEEEEEEEEEEEEEJJJJGGGGGGGJJJJIIIIIIII...  |
|   ....EEEEEEEEEEEEEEEEJJJJGGGGGGGJJJJIIIIIIII.... |
|   ....EEEEEEEEEEEEEEEEJJJJGGGGGGGJJJJIIIIIIII.....|
|   ....EEEEEEEEEEEEEEEEJJJJGGGGGGGJJJJIIIIIIII.....|
|    ...EEEEEEEEEEEEEEEEJJJJAAAAAA.BBBBIIIIIIII.... |
|    ...EEEEEEEEEEEEEEEEJJJJAAAAAACCCC.IIIIIIII.... |
|    ...EEEEEEEEEEEEEEEEJJJJAAAAAACCCC.IIIIIIII...  |
|     ..EEEEEEEEEEEEEEEEJJJJAAAAAACCCC.IIIIIIII..   |
|     ..EEEEEEEEEEEEEEEEJJJJ...............         |
|     ..EEEEEEEEEEEEEEEEJJJJ.....                   |
|      .EEEEEEEEEEEEEEEEJJJJ....                    |
|      .EEEEEEEEEEEEEEEEJJJJ..                      |
|       ..DDDDDDDDDDDDDDDDD.                        |
|       ..DDDDDDDDDDDDDDDDD.                        |
|       ..DDDDDDDDDDDDDDDDD....                     |
|        .DDDDDDDDDDDDDDDDD...........              |
|        .DDDDDDDDDDDDDDDDD............             |
|         DDDDDDDDDDDDDDDDD.............            |
|                                                   |
+---------------------------------------------------+
```

Leyenda: A = N1-C1 Escalera principal (2 tramos de 10 contrapasos) (12.8 m²) · B = N1-C2 Ascensor (hueco) (3.6 m²) · C = N1-C3 Ducto de instalaciones (5.1 m²) · D = N1-7 Hall de ingreso (vestíbulo) (46.2 m²) · E = N1-9 Sala de conferencias - Aula Magna (97.6 m²) · F = N1-B Cabina de sonido y video (15.4 m²) · G = N1-8 SS.HH. (varones / mujeres) (13.9 m²) · H = N1-6 Aula 101 (nombre de propuesta) (37.1 m²) · I = N1-A Aula 102 (nombre de propuesta) (31.5 m²) · J = N1-4 Pasillo principal N1 (49.0 m²)

| ID | Recinto | Código propuesto | x–y (bbox, m) | Vértices | Área (m²) | Dimensiones | Fachadas |
|---|---|---|---|---|---|---|---|
| N1-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | x 13.00–15.90; y 9.90–14.30 | (13.00, 9.90)–(15.90, 14.30) | 12.76 | 2.90 × 4.40 m | sin fachada (interior) |
| N1-C2 | Ascensor (hueco) | ASC | x 16.40–18.40; y 12.50–14.30 | (16.40, 12.50)–(18.40, 14.30) | 3.60 | 2.00 × 1.80 m | sin fachada (interior) |
| N1-C3 | Ducto de instalaciones | DUC | x 16.00–18.20; y 10.20–12.50 | (16.00, 10.20)–(18.20, 12.50) | 5.06 | 2.20 × 2.30 m | sin fachada (interior) |
| N1-7 | Hall de ingreso (vestíbulo) | 101-H | x 4.20–12.30; y 0.30–6.00 | (4.20, 0.30)–(12.30, 6.00) | 46.17 | 8.10 × 5.70 m | sur (8.1 m), oeste (5.7 m) |
| N1-9 | Sala de conferencias - Aula Magna | AM-101 | x 3.00–11.00; y 6.00–18.20 | (3.00, 6.00)–(11.00, 18.20) | 97.60 | 8.00 × 12.20 m | sin fachada (interior) |
| N1-B | Cabina de sonido y video | AM-C | x 4.00–11.00; y 18.20–20.40 | (4.00, 18.20)–(11.00, 20.40) | 15.40 | 7.00 × 2.20 m | sin fachada (interior) |
| N1-8 | SS.HH. (varones / mujeres) | SSHH-N1 | x 13.00–16.40; y 14.30–18.40 | (13.00, 14.30)–(16.40, 18.40) | 13.94 | 3.40 × 4.10 m | sin fachada (interior) |
| N1-6 | Aula 101 (nombre de propuesta) | 101 | x 8.90–18.60; y 20.40–24.80 | [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)] | 37.10 | polígono de 6 vértices | este (4.4 m) |
| N1-A | Aula 102 (nombre de propuesta) | 102 | x 18.40–22.60; y 10.10–17.60 | (18.40, 10.10)–(22.60, 17.60) | 31.50 | 4.20 × 7.50 m | norte (4.2 m), sur (4.2 m) |
| N1-4 | Pasillo principal N1 | P-N1 | x 11.00–19.00; y 6.00–20.40 | (11.00, 6.00)–(13.00, 18.40); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40) | 49.00 | 2.00 × 12.40 m + 8.00 × 2.00 m + 2.00 × 4.10 m | este (2.0 m) |

suma de recintos 312.13 m² (incluye vacíos 0.00 m²); área libre/muros/huecos 107.50 m².

## 5. Nivel 2 (NPT +7.00)

```
+---------------------------------------------------+
|                                                   |
|                         .............             |
|                       ..IIIIIIIIIIIII.            |
|                   ......IIIIIIIIIIIII.            |
|                ...IIIIIIIIIIIIIIIIIII.            |
|            .......IIIIIIIIIIIIIIIIIII..           |
| ..     ...........IIIIIIIIIIIIIIIIIII..           |
|  .......JJJJJJJJJJJJJJLLLLLLLLLLLLLLLL.           |
|  .......JJJJJJJJJJJJJJLLLLLLLLLLLLLLLL.           |
|  .GGGGGGGGGGGGGGGGGGGGLLLLKKKKKKKLLLLHHHHHHHH...  |
|   GGGGGGGGGGGGGGGGGGGGLLLLKKKKKKKLLLLHHHHHHHH.... |
|   .GGGGGGGGGGGGGGGGGGGLLLLKKKKKKKLLLLHHHHHHHH.....|
|   .GGGGGGGGGGGGGGGGGGGLLLLKKKKKKKLLLLHHHHHHHH.....|
|    GGGGGGGGGGGGGGGGGGGLLLLAAAAAA.BBBBHHHHHHHH.... |
|    .FFFFFFFFFFFFFFFFFFLLLLAAAAAACCCC.HHHHHHHH.... |
|    .FFFFFFFFFFFFFFFFFFLLLLAAAAAACCCC.HHHHHHHH...  |
|     FFFFFFFFFFFFFFFFFFLLLLAAAAAACCCC.HHHHHHHH..   |
|     .FFFFFFFFFFFFFFFFFLLLL...............         |
|     .FFFFFFFFFFFFFFFFFLLLL.....                   |
|      .LLLLLLLLLLLLLLLLLLLL....                    |
|      .LLLLLLLLLLLLLLLLLLLL..                      |
|       ..DDDDDDDDEEEEEEEEE.                        |
|       ..DDDDDDDDEEEEEEEEE.                        |
|       ..DDDDDDDDEEEEEEEEE....                     |
|        .DDDDDDDDEEEEEEEEE...........              |
|        .DDDDDDDDEEEEEEEEE............             |
|         DDDDDDDDEEEEEEEEE.............            |
|                                                   |
+---------------------------------------------------+
```

Leyenda: A = N2-C1 Escalera principal (2 tramos de 10 contrapasos) (12.8 m²) · B = N2-C2 Ascensor (hueco) (3.6 m²) · C = N2-C3 Ducto de instalaciones (5.1 m²) · D = N2-6 Oficina de Acreditación (21.7 m²) · E = N2-V Vacío sobre vestíbulo (doble altura) (24.5 m²) · F = N2-5 Sala de trabajo de estudiantes (45.9 m²) · G = N2-A Laboratorio de Inteligencia Artificial (48.5 m²) · H = N2-B Laboratorio de Sistemas Informáticos (31.5 m²) · I = N2-C Data center (laboratorio de sistemas informáticos) (37.1 m²) · J = N2-7 Depósito (15.4 m²) · K = N2-9 SS.HH. (varones / mujeres) (13.9 m²) · L = N2-4 Pasillo principal N2 (63.4 m²)

| ID | Recinto | Código propuesto | x–y (bbox, m) | Vértices | Área (m²) | Dimensiones | Fachadas |
|---|---|---|---|---|---|---|---|
| N2-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | x 13.00–15.90; y 9.90–14.30 | (13.00, 9.90)–(15.90, 14.30) | 12.76 | 2.90 × 4.40 m | sin fachada (interior) |
| N2-C2 | Ascensor (hueco) | ASC | x 16.40–18.40; y 12.50–14.30 | (16.40, 12.50)–(18.40, 14.30) | 3.60 | 2.00 × 1.80 m | sin fachada (interior) |
| N2-C3 | Ducto de instalaciones | DUC | x 16.00–18.20; y 10.20–12.50 | (16.00, 10.20)–(18.20, 12.50) | 5.06 | 2.20 × 2.30 m | sin fachada (interior) |
| N2-6 | Oficina de Acreditación | 202 | x 4.20–8.00; y 0.30–6.00 | (4.20, 0.30)–(8.00, 6.00) | 21.66 | 3.80 × 5.70 m | sur (3.8 m), oeste (5.7 m) |
| N2-V | Vacío sobre vestíbulo (doble altura) | V-N2 | x 8.00–12.30; y 0.30–6.00 | (8.00, 0.30)–(12.30, 6.00) | 24.51 | 4.30 × 5.70 m | sur (4.3 m) |
| N2-5 | Sala de trabajo de estudiantes | 201 | x 1.75–11.00; y 7.80–13.00 | [(2.60, 7.80), (11.00, 7.80), (11.00, 13.00), (1.75, 13.00)] | 45.89 | polígono de 4 vértices | oeste (5.3 m) |
| N2-A | Laboratorio de Inteligencia Artificial | L-201 | x 0.80–11.00; y 13.20–18.20 | [(1.80, 13.20), (11.00, 13.20), (11.00, 18.20), (0.80, 18.20)] | 48.50 | polígono de 4 vértices | oeste (5.1 m) |
| N2-B | Laboratorio de Sistemas Informáticos | L-202 | x 18.40–22.60; y 10.10–17.60 | (18.40, 10.10)–(22.60, 17.60) | 31.50 | 4.20 × 7.50 m | norte (4.2 m), sur (4.2 m) |
| N2-C | Data center (laboratorio de sistemas informáticos) | DC-201 | x 8.90–18.60; y 20.40–24.80 | [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)] | 37.10 | polígono de 6 vértices | este (4.4 m) |
| N2-7 | Depósito | 203 | x 4.00–11.00; y 18.20–20.40 | (4.00, 18.20)–(11.00, 20.40) | 15.40 | 7.00 × 2.20 m | sin fachada (interior) |
| N2-9 | SS.HH. (varones / mujeres) | SSHH-N2 | x 13.00–16.40; y 14.30–18.40 | (13.00, 14.30)–(16.40, 18.40) | 13.94 | 3.40 × 4.10 m | sin fachada (interior) |
| N2-4 | Pasillo principal N2 | P-N2 | x 3.00–19.00; y 6.00–20.40 | (11.00, 6.00)–(13.00, 18.40); (3.00, 6.00)–(11.00, 7.80); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40) | 63.40 | 2.00 × 12.40 m + 8.00 × 1.80 m + 8.00 × 2.00 m + 2.00 × 4.10 m | este (2.0 m), oeste (1.8 m) |

suma de recintos 323.32 m² (incluye vacíos 24.51 m²); área libre/muros/huecos 96.31 m².

## 6. Nivel 3 (NPT +10.50)

```
+---------------------------------------------------+
|                                                   |
|                         .............             |
|                       ..GGGGGGGGGGGGG.            |
|                   ......GGGGGGGGGGGGG.            |
|                ...GGGGGGGGGGGGGGGGGGG.            |
|            .......GGGGGGGGGGGGGGGGGGG..           |
| ..     ...........GGGGGGGGGGGGGGGGGGG..           |
|  .......JJJJJJJJJJJJJJKKKKKKKKKKKKKKKK.           |
|  .......JJJJJJJJJJJJJJKKKKKKKKKKKKKKKK.           |
|  .FFFFFFFFFFFFFFFFFFFFKKKKIIIIIIIKKKKHHHHHHHH...  |
|   FFFFFFFFFFFFFFFFFFFFKKKKIIIIIIIKKKKHHHHHHHH.... |
|   .FFFFFFFFFFFFFFFFFFFKKKKIIIIIIIKKKKHHHHHHHH.....|
|   .FFFFFFFFFFFFFFFFFFFKKKKIIIIIIIKKKKHHHHHHHH.....|
|    FFFFFFFFFFFFFFFFFFFKKKKAAAAAA.BBBBHHHHHHHH.... |
|    .FFFFFFFFFFFFFFFFFFKKKKAAAAAACCCC.HHHHHHHH.... |
|    .FFFFFFFFFFFFFFFFFFKKKKAAAAAACCCC.HHHHHHHH...  |
|     FFFFFFFFFFFFFFFFFFKKKKAAAAAACCCC.HHHHHHHH..   |
|     .FFFFFFFFFFFFFFFFFKKKK...............         |
|     .FFFFFFFFFFFFFFFFFKKKK.....                   |
|      .KKKKKKKKKKKKKKKKKKKK....                    |
|      .KKKKKKKKKKKKKKKKKKKK..                      |
|       ..DDDDDDDDEEEEEEEEE.                        |
|       ..DDDDDDDDEEEEEEEEE.                        |
|       ..DDDDDDDDEEEEEEEEE....                     |
|        .DDDDDDDDEEEEEEEEE...........              |
|        .DDDDDDDDEEEEEEEEE............             |
|         DDDDDDDDEEEEEEEEE.............            |
|                                                   |
+---------------------------------------------------+
```

Leyenda: A = N3-C1 Escalera principal (2 tramos de 10 contrapasos) (12.8 m²) · B = N3-C2 Ascensor (hueco) (3.6 m²) · C = N3-C3 Ducto de instalaciones (5.1 m²) · D = N3-6 Oficina de Tutoría (21.7 m²) · E = N3-T Terraza (abierta) (24.5 m²) · F = N3-5 Sala de estudiantes (96.5 m²) · G = N3-9 Laboratorio de Automatización y Control (37.1 m²) · H = N3-A Laboratorio de Telecomunicaciones y Seguridad de Datos (31.5 m²) · I = N3-8 SS.HH. (varones / mujeres) (13.9 m²) · J = N3-7 Cuarto técnico (no listado) (15.4 m²) · K = N3-4 Pasillo principal N3 (63.4 m²)

| ID | Recinto | Código propuesto | x–y (bbox, m) | Vértices | Área (m²) | Dimensiones | Fachadas |
|---|---|---|---|---|---|---|---|
| N3-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | x 13.00–15.90; y 9.90–14.30 | (13.00, 9.90)–(15.90, 14.30) | 12.76 | 2.90 × 4.40 m | sin fachada (interior) |
| N3-C2 | Ascensor (hueco) | ASC | x 16.40–18.40; y 12.50–14.30 | (16.40, 12.50)–(18.40, 14.30) | 3.60 | 2.00 × 1.80 m | sin fachada (interior) |
| N3-C3 | Ducto de instalaciones | DUC | x 16.00–18.20; y 10.20–12.50 | (16.00, 10.20)–(18.20, 12.50) | 5.06 | 2.20 × 2.30 m | sin fachada (interior) |
| N3-6 | Oficina de Tutoría | 302 | x 4.20–8.00; y 0.30–6.00 | (4.20, 0.30)–(8.00, 6.00) | 21.66 | 3.80 × 5.70 m | sur (3.8 m), oeste (5.7 m) |
| N3-T | Terraza (abierta) | T-301 | x 8.00–12.30; y 0.30–6.00 | (8.00, 0.30)–(12.30, 6.00) | 24.51 | 4.30 × 5.70 m | sur (4.3 m) |
| N3-5 | Sala de estudiantes | 301 | x 0.80–11.00; y 7.80–18.20 | [(2.60, 7.80), (11.00, 7.80), (11.00, 18.20), (0.80, 18.20), (1.75, 13.00)] | 96.46 | polígono de 5 vértices | oeste (10.6 m) |
| N3-9 | Laboratorio de Automatización y Control | L-301 | x 8.90–18.60; y 20.40–24.80 | [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)] | 37.10 | polígono de 6 vértices | este (4.4 m) |
| N3-A | Laboratorio de Telecomunicaciones y Seguridad de Datos | L-302 | x 18.40–22.60; y 10.10–17.60 | (18.40, 10.10)–(22.60, 17.60) | 31.50 | 4.20 × 7.50 m | norte (4.2 m), sur (4.2 m) |
| N3-8 | SS.HH. (varones / mujeres) | SSHH-N3 | x 13.00–16.40; y 14.30–18.40 | (13.00, 14.30)–(16.40, 18.40) | 13.94 | 3.40 × 4.10 m | sin fachada (interior) |
| N3-7 | Cuarto técnico (no listado) | 303-I | x 4.00–11.00; y 18.20–20.40 | (4.00, 18.20)–(11.00, 20.40) | 15.40 | 7.00 × 2.20 m | sin fachada (interior) |
| N3-4 | Pasillo principal N3 | P-N3 | x 3.00–19.00; y 6.00–20.40 | (11.00, 6.00)–(13.00, 18.40); (3.00, 6.00)–(11.00, 7.80); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40) | 63.40 | 2.00 × 12.40 m + 8.00 × 1.80 m + 8.00 × 2.00 m + 2.00 × 4.10 m | este (2.0 m), oeste (1.8 m) |

suma de recintos 325.39 m² (incluye vacíos 0.00 m²); área libre/muros/huecos 94.24 m².

## 7. Nivel 4 (NPT +14.00)

```
+---------------------------------------------------+
|                                                   |
|                         .............             |
|                       ..IIIIIIIIIIIII.            |
|                   ......IIIIIIIIIIIII.            |
|                ...IIIIIIIIIIIIIIIIIII.            |
|            .......IIIIIIIIIIIIIIIIIII..           |
| ..     ...........IIIIIIIIIIIIIIIIIII..           |
|  .......JJJJJJJJJJJJJJNNNNNNNNNNNNNNNN.           |
|  .......JJJJJJJJJJJJJJNNNNNNNNNNNNNNNN.           |
|  .FFFFFFFFFFFFFFFFFFFFNNNNMMMMMMMNNNNGGGGHHHH...  |
|   FFFFFFFFFFFFFFFFFFFFNNNNMMMMMMMNNNNGGGGHHHH.... |
|   .FFFFFFFFFFFFFFFFFFFNNNNMMMMMMMNNNNGGGGHHHH.....|
|   .FFFFFFFFFFFFFFFFFFFNNNNMMMMMMMNNNNGGGGHHHH.....|
|    FFFFFFFFFFFFFFFFFFFNNNNAAAAAA.BBBBGGGGHHHH.... |
|    .DDDDDDDDDD.EEEEEEENNNNAAAAAACCCC.GGGGHHHH.... |
|    .DDDDDDDDDD.EEEEEEENNNNAAAAAACCCC.GGGGHHHH...  |
|     DDDDDDDDDD.EEEEEEENNNNAAAAAACCCC.GGGGHHHH..   |
|     .DDDDDDDDD.EEEEEEENNNN...............         |
|     .DDDDDDDDD.EEEEEEENNNN.....                   |
|      .NNNNNNNNNNNNNNNNNNNN....                    |
|      .NNNNNNNNNNNNNNNNNNNN..                      |
|       ..KKKKKKKKLLLLLLLLL.                        |
|       ..KKKKKKKKLLLLLLLLL.                        |
|       ..KKKKKKKKLLLLLLLLL....                     |
|        .KKKKKKKKLLLLLLLLL...........              |
|        .KKKKKKKKLLLLLLLLL............             |
|         KKKKKKKKLLLLLLLLL.............            |
|                                                   |
+---------------------------------------------------+
```

Leyenda: A = N4-C1 Escalera principal (2 tramos de 10 contrapasos) (12.8 m²) · B = N4-C2 Ascensor (hueco) (3.6 m²) · C = N4-C3 Ducto de instalaciones (5.1 m²) · D = N4-6 Secretaría (26.1 m²) · E = N4-B Cubículos docentes (18.7 m²) · F = N4-A Sala de docentes (48.5 m²) · G = N4-7 Dirección de Estudios (16.5 m²) · H = N4-8 Dirección de Departamento (15.0 m²) · I = N4-C Coordinación de Investigación (37.1 m²) · J = N4-9 Depósito (15.4 m²) · K = N4-5 Terraza (abierta) (21.7 m²) · L = N4-V Cubierta libre sobre terraza N3 (sin forjado) (24.5 m²) · M = N4-SS SS.HH. (no listado en N4) (13.9 m²) · N = N4-4 Pasillo principal N4 (63.4 m²)

| ID | Recinto | Código propuesto | x–y (bbox, m) | Vértices | Área (m²) | Dimensiones | Fachadas |
|---|---|---|---|---|---|---|---|
| N4-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | x 13.00–15.90; y 9.90–14.30 | (13.00, 9.90)–(15.90, 14.30) | 12.76 | 2.90 × 4.40 m | sin fachada (interior) |
| N4-C2 | Ascensor (hueco) | ASC | x 16.40–18.40; y 12.50–14.30 | (16.40, 12.50)–(18.40, 14.30) | 3.60 | 2.00 × 1.80 m | sin fachada (interior) |
| N4-C3 | Ducto de instalaciones | DUC | x 16.00–18.20; y 10.20–12.50 | (16.00, 10.20)–(18.20, 12.50) | 5.06 | 2.20 × 2.30 m | sin fachada (interior) |
| N4-6 | Secretaría | 403 | x 1.75–7.20; y 7.80–13.00 | [(2.60, 7.80), (7.20, 7.80), (7.20, 13.00), (1.75, 13.00)] | 26.13 | polígono de 4 vértices | oeste (5.3 m) |
| N4-B | Cubículos docentes | 406 | x 7.40–11.00; y 7.80–13.00 | (7.40, 7.80)–(11.00, 13.00) | 18.72 | 3.60 × 5.20 m | sin fachada (interior) |
| N4-A | Sala de docentes | 405 | x 0.80–11.00; y 13.20–18.20 | [(1.80, 13.20), (11.00, 13.20), (11.00, 18.20), (0.80, 18.20)] | 48.50 | polígono de 4 vértices | oeste (5.1 m) |
| N4-7 | Dirección de Estudios | 401 | x 18.40–20.60; y 10.10–17.60 | (18.40, 10.10)–(20.60, 17.60) | 16.50 | 2.20 × 7.50 m | norte (2.2 m), sur (2.2 m) |
| N4-8 | Dirección de Departamento | 402 | x 20.60–22.60; y 10.10–17.60 | (20.60, 10.10)–(22.60, 17.60) | 15.00 | 2.00 × 7.50 m | norte (2.0 m), sur (2.0 m) |
| N4-C | Coordinación de Investigación | 404 | x 8.90–18.60; y 20.40–24.80 | [(8.90, 20.40), (18.60, 20.40), (18.60, 24.80), (12.00, 24.80), (12.00, 23.00), (8.90, 23.00)] | 37.10 | polígono de 6 vértices | este (4.4 m) |
| N4-9 | Depósito | 407 | x 4.00–11.00; y 18.20–20.40 | (4.00, 18.20)–(11.00, 20.40) | 15.40 | 7.00 × 2.20 m | sin fachada (interior) |
| N4-5 | Terraza (abierta) | T-401 | x 4.20–8.00; y 0.30–6.00 | (4.20, 0.30)–(8.00, 6.00) | 21.66 | 3.80 × 5.70 m | sur (3.8 m), oeste (5.7 m) |
| N4-V | Cubierta libre sobre terraza N3 (sin forjado) | V-N4 | x 8.00–12.30; y 0.30–6.00 | (8.00, 0.30)–(12.30, 6.00) | 24.51 | 4.30 × 5.70 m | sur (4.3 m) |
| N4-SS | SS.HH. (no listado en N4) | SSHH-N4 | x 13.00–16.40; y 14.30–18.40 | (13.00, 14.30)–(16.40, 18.40) | 13.94 | 3.40 × 4.10 m | sin fachada (interior) |
| N4-4 | Pasillo principal N4 | P-N4 | x 3.00–19.00; y 6.00–20.40 | (11.00, 6.00)–(13.00, 18.40); (3.00, 6.00)–(11.00, 7.80); (11.00, 18.40)–(19.00, 20.40); (16.40, 14.30)–(18.40, 18.40) | 63.40 | 2.00 × 12.40 m + 8.00 × 1.80 m + 8.00 × 2.00 m + 2.00 × 4.10 m | este (2.0 m), oeste (1.8 m) |

suma de recintos 322.28 m² (incluye vacíos 24.51 m²); área libre/muros/huecos 97.35 m².

## 8. Chequeo de solapamientos y cobertura

| Nivel | Suma de recintos (m²) | Solapes (m²) | Muestras fuera de la huella | Distancia mínima al contorno (m) |
|---|---|---|---|---|
| SS | 288.43 | 0.000 | 0 | 0.22–0.32 m (verificación 2026-11-13; todas ≥ 0.20 m de muro) |
| N1 | 312.13 | 0.000 | 0 | 0.22–0.32 m (verificación 2026-11-13; todas ≥ 0.20 m de muro) |
| N2 | 323.32 | 0.000 | 0 | 0.22–0.32 m (verificación 2026-11-13; todas ≥ 0.20 m de muro) |
| N3 | 325.39 | 0.000 | 0 | 0.22–0.32 m (verificación 2026-11-13; todas ≥ 0.20 m de muro) |
| N4 | 322.28 | 0.000 | 0 | 0.22–0.32 m (verificación 2026-11-13; todas ≥ 0.20 m de muro) |

Verificación con `checks.py` (ver [11](11_distribucion_interior.md), sección 10). Los vacíos no son recintos: el vestíbulo doble altura del N2 y la terraza N3 bajo cubierta libre N4 se marcan como 'vacío'.

## Checklist

- [ ] Cada recinto oficial de [02](02_programa_arquitectonico.md) aparece en su nivel (ver sección 11 de [11](11_distribucion_interior.md)).
- [ ] Ningún recinto sale del contorno; el núcleo está en la misma posición en SS–N4.
- [ ] Confirmar con medición la posición del núcleo (P-05) y las dimensiones del Aula Magna (P-08).
- [ ] Segunda escalera de evacuación (P-17): no hay caja libre de 2.4 × 3.0 m en N1–N4 sin ceder recintos ([12](12_normativa_aplicable.md), §2.5). La opción de menor costo, x 21.2–24.1, y 12.4–16.8, ocupa 6.2 m² por nivel.
- [ ] Aulas de N1: decisión del usuario (sección 9 de [11](11_distribucion_interior.md)); ninguna opción alcanza 48 m² por aula (ver [12](12_normativa_aplicable.md), §2.1).

## Siguiente paso

Puertas, ventanas, acabados, aforo y mobiliario por recinto: [11](11_distribucion_interior.md). Circulación vertical: [06](06_circulacion_vertical_y_accesos.md).
