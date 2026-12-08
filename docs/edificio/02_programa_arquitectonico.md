# 02 · Programa arquitectónico

> **Resumen:** la lista oficial de ambientes por nivel es corta (semisótano, Nivel 1 a Nivel 4). Todo lo demás (número y nombre de cada recinto, posición, dimensiones y aforo) es **Supuesto** o **Inferido**. Las fichas de la sección 3 indican siempre de dónde sale cada dato. Los índices de ocupación y las comprobaciones normativas están en [12](12_normativa_aplicable.md).

## 1. Lista oficial por nivel (texto de la fuente)

Fuente: nota de gob.pe publicada el 28/04/2021 (F1 en [01](01_identificacion_y_fuentes.md)). Texto transcrito tal como aparece en `PLANO_RELATIVO_PABELLON_NUEVO.md`, sección 2.

| Nivel | Ambientes (texto oficial) | Confianza |
|---|---|---|
| Semisótano | "playa de estacionamiento, depósito, ducto de ascensor, escaleras" | Oficial |
| Nivel 1 | "2 aulas, SS.HH., sala de conferencias con control de sonido y video" | Oficial |
| Nivel 2 | "sala de trabajo de estudiantes, laboratorio de inteligencia artificial, laboratorio de sistemas informáticos (data center), oficina de Acreditación, SS.HH., depósito" | Oficial |
| Nivel 3 | "sala de estudiantes, laboratorio de automatización y control, laboratorio de telecomunicaciones y seguridad de datos, oficina de Tutoría, SS.HH., terraza" | Oficial |
| Nivel 4 | "Dirección de Estudios, Dirección de Departamento, Secretaría, Coordinación de Investigación, sala de docentes, depósito, terraza, cubículos, 'entre otros espacios'" | Oficial |

**Lo que la fuente oficial NO dice:** número de aula, nombre de cada ambiente, área en m2, aforo, posición en planta, ni si hay pasillos, escaleras interiores, hall o rampas (estos aparecen solo en la propuesta de plano).

Nota de la fuente sobre "entre otros espacios" (Nivel 4): la lista puede ser incompleta. Ver pendiente P-06 en [08](08_supuestos_contradicciones_pendientes.md).

## 2. Correspondencia entre la lista oficial y los recintos de la propuesta

Actualizada con la distribución ajustada a la huella real ([05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md)). Los IDs son los de [05](05_plantas_por_nivel.md); los códigos de aula y laboratorio son Supuesto.

| Nivel | Texto oficial | Recinto(s) de la propuesta (ID · código) | Estado |
|---|---|---|---|
| SS | playa de estacionamiento | SS-4 · Playa de estacionamiento | Oficial → recinto Supuesto; capacidad reducida (ver sección 4) |
| SS | depósito | SS-6 · Depósito | Oficial → Supuesto |
| SS | ducto de ascensor | SS-2 · Ascensor; SS-3 · Ducto | Oficial → Supuesto |
| SS | escaleras | SS-1 · Escalera principal | Oficial → Supuesto |
| SS | (no listado) | SS-5 · Ingreso vehicular; SS-7 · Pasillo de acceso; SS-8 · Cuarto de instalaciones | Supuesto |
| N1 | 2 aulas | N1-6 · Aula 101 (101); N1-A · Aula 102 (102) | Oficial (cantidad) → nombres y áreas Supuesto (áreas reducidas) |
| N1 | SS.HH. | N1-8 · SS.HH. (V / M) | Oficial → Supuesto |
| N1 | sala de conferencias con control de sonido y video | N1-9 · Sala de conferencias - Aula Magna (AM-101); N1-B · Cabina de sonido y video (AM-C) | Oficial → Supuesto; placa AULA MAGNA Medido en foto; asignación Inferida |
| N1 | (no listado) | N1-7 · Hall de ingreso (101-H); N1-4 · Pasillo principal | Supuesto |
| N2 | sala de trabajo de estudiantes | N2-5 · Sala de trabajo (201) | Oficial → Supuesto |
| N2 | laboratorio de inteligencia artificial | N2-A · Laboratorio de Inteligencia Artificial (L-201) | Oficial → Supuesto |
| N2 | laboratorio de sistemas informáticos (data center) | N2-B · Laboratorio de Sistemas Informáticos (L-202); N2-C · Data center (DC-201) | Oficial en una sola entrada; separación Supuesto (P-07) |
| N2 | oficina de Acreditación | N2-6 · Oficina de Acreditación (202) | Oficial → Supuesto |
| N2 | SS.HH. | N2-9 · SS.HH. (V / M) | Oficial → Supuesto |
| N2 | depósito | N2-7 · Depósito (203) | Oficial → Supuesto |
| N2 | (no listado) | N2-V · Vacío sobre vestíbulo; N2-4 · Pasillo principal | Inferido (vacío); Supuesto (pasillo) |
| N3 | sala de estudiantes | N3-5 · Sala de estudiantes (301) | Oficial → Supuesto |
| N3 | laboratorio de automatización y control | N3-9 · Laboratorio de Automatización y Control (L-301) | Oficial → Supuesto |
| N3 | laboratorio de telecomunicaciones y seguridad de datos | N3-A · Laboratorio de Telecomunicaciones y Seguridad de Datos (L-302) | Oficial → Supuesto |
| N3 | oficina de Tutoría | N3-6 · Oficina de Tutoría (302) | Oficial → Supuesto |
| N3 | SS.HH. | N3-8 · SS.HH. (V / M) | Oficial → Supuesto |
| N3 | terraza | N3-T · Terraza (T-301) | Oficial → Supuesto; sobre el vestíbulo |
| N4 | Dirección de Estudios | N4-7 · Dirección de Estudios (401) | Oficial → Supuesto |
| N4 | Dirección de Departamento | N4-8 · Dirección de Departamento (402) | Oficial → Supuesto; sin fachada (acceso por Dir. Estudios) |
| N4 | Secretaría | N4-6 · Secretaría (403) | Oficial → Supuesto |
| N4 | Coordinación de Investigación | N4-C · Coordinación de Investigación (404) | Oficial → Supuesto |
| N4 | sala de docentes | N4-A · Sala de docentes (405) | Oficial → Supuesto |
| N4 | depósito | N4-9 · Depósito (407) | Oficial → Supuesto |
| N4 | terraza | N4-5 · Terraza (T-401) | Oficial → Supuesto |
| N4 | cubículos | N4-B · Cubículos docentes (406) | Oficial (cantidad no dada) → Supuesto |
| N4 | "entre otros espacios" | Sin recinto propio; pendiente P-06 (N4-V cubierta libre; área libre) | Oficial (texto) → sin resolver |

## 3. Fichas por recinto (resumen)

Fichas completas (vértices, puertas, ventanas, acabados, mobiliario, aforo y confianza) en [11](11_distribucion_interior.md), sección 6. Esta tabla da el área ajustada y la clave. Aforos corregidos en la revisión normativa (aula 101: 24; sala de trabajo: 30; laboratorios L-202 y L-302: 10); criterio en [12](12_normativa_aplicable.md), §2.1.

### Semisótano (NPT 0.00)

| ID | Recinto | Código | Área (m²) | Fachadas |
|---|---|---|---|---|
| SS-1 | Escalera principal | SS-E | 12.76 | sin fachada (interior) |
| SS-2 | Ascensor (hueco y cabina) | SS-A | 3.60 | sin fachada (interior) |
| SS-3 | Ducto de instalaciones | SS-D | 5.06 | sin fachada (interior) |
| SS-4 | Playa de estacionamiento | SS-4 | 181.53 | este (4.4 m), norte (4.2 m), sur (12.5 m), oeste (4.7 m) |
| SS-5 | Ingreso vehicular y maniobra interior | SS-5 | 7.14 | este (1.4 m), sur (5.1 m) |
| SS-6 | Depósito | SS-6 | 15.40 | sin fachada (interior) |
| SS-7 | Pasillo de acceso a núcleo (SS) | SS-P | 49.00 | este (2.0 m) |
| SS-8 | Cuarto de instalaciones (bombeo, tablero) | SS-I | 13.94 | sin fachada (interior) |

### Nivel 1 (NPT +3.50)

| ID | Recinto | Código | Área (m²) | Fachadas |
|---|---|---|---|---|
| N1-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | sin fachada (interior) |
| N1-C2 | Ascensor (hueco) | ASC | 3.60 | sin fachada (interior) |
| N1-C3 | Ducto de instalaciones | DUC | 5.06 | sin fachada (interior) |
| N1-7 | Hall de ingreso (vestíbulo) | 101-H | 46.17 | sur (8.1 m), oeste (5.7 m) |
| N1-9 | Sala de conferencias - Aula Magna | AM-101 | 97.60 | sin fachada (interior) |
| N1-B | Cabina de sonido y video | AM-C | 15.40 | sin fachada (interior) |
| N1-8 | SS.HH. (varones / mujeres) | SSHH-N1 | 13.94 | sin fachada (interior) |
| N1-6 | Aula 101 (nombre de propuesta) | 101 | 37.10 | este (4.4 m) |
| N1-A | Aula 102 (nombre de propuesta) | 102 | 31.50 | norte (4.2 m), sur (4.2 m) |
| N1-4 | Pasillo principal N1 | P-N1 | 49.00 | este (2.0 m) |

### Nivel 2 (NPT +7.00)

| ID | Recinto | Código | Área (m²) | Fachadas |
|---|---|---|---|---|
| N2-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | sin fachada (interior) |
| N2-C2 | Ascensor (hueco) | ASC | 3.60 | sin fachada (interior) |
| N2-C3 | Ducto de instalaciones | DUC | 5.06 | sin fachada (interior) |
| N2-6 | Oficina de Acreditación | 202 | 21.66 | sur (3.8 m), oeste (5.7 m) |
| N2-V | Vacío sobre vestíbulo (doble altura) | V-N2 | 24.51 | sur (4.3 m) |
| N2-5 | Sala de trabajo de estudiantes | 201 | 45.89 | oeste (5.3 m) |
| N2-A | Laboratorio de Inteligencia Artificial | L-201 | 48.50 | oeste (5.1 m) |
| N2-B | Laboratorio de Sistemas Informáticos | L-202 | 31.50 | norte (4.2 m), sur (4.2 m) |
| N2-C | Data center (laboratorio de sistemas informáticos) | DC-201 | 37.10 | este (4.4 m) |
| N2-7 | Depósito | 203 | 15.40 | sin fachada (interior) |
| N2-9 | SS.HH. (varones / mujeres) | SSHH-N2 | 13.94 | sin fachada (interior) |
| N2-4 | Pasillo principal N2 | P-N2 | 63.40 | este (2.0 m), oeste (1.8 m) |

### Nivel 3 (NPT +10.50)

| ID | Recinto | Código | Área (m²) | Fachadas |
|---|---|---|---|---|
| N3-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | sin fachada (interior) |
| N3-C2 | Ascensor (hueco) | ASC | 3.60 | sin fachada (interior) |
| N3-C3 | Ducto de instalaciones | DUC | 5.06 | sin fachada (interior) |
| N3-6 | Oficina de Tutoría | 302 | 21.66 | sur (3.8 m), oeste (5.7 m) |
| N3-T | Terraza (abierta) | T-301 | 24.51 | sur (4.3 m) |
| N3-5 | Sala de estudiantes | 301 | 96.46 | oeste (10.6 m) |
| N3-9 | Laboratorio de Automatización y Control | L-301 | 37.10 | este (4.4 m) |
| N3-A | Laboratorio de Telecomunicaciones y Seguridad de Datos | L-302 | 31.50 | norte (4.2 m), sur (4.2 m) |
| N3-8 | SS.HH. (varones / mujeres) | SSHH-N3 | 13.94 | sin fachada (interior) |
| N3-7 | Cuarto técnico (no listado) | 303-I | 15.40 | sin fachada (interior) |
| N3-4 | Pasillo principal N3 | P-N3 | 63.40 | este (2.0 m), oeste (1.8 m) |

### Nivel 4 (NPT +14.00)

| ID | Recinto | Código | Área (m²) | Fachadas |
|---|---|---|---|---|
| N4-C1 | Escalera principal (2 tramos de 10 contrapasos) | ESC | 12.76 | sin fachada (interior) |
| N4-C2 | Ascensor (hueco) | ASC | 3.60 | sin fachada (interior) |
| N4-C3 | Ducto de instalaciones | DUC | 5.06 | sin fachada (interior) |
| N4-6 | Secretaría | 403 | 26.13 | oeste (5.3 m) |
| N4-B | Cubículos docentes | 406 | 18.72 | sin fachada (interior) |
| N4-A | Sala de docentes | 405 | 48.50 | oeste (5.1 m) |
| N4-7 | Dirección de Estudios | 401 | 16.50 | norte (2.2 m), sur (2.2 m) |
| N4-8 | Dirección de Departamento | 402 | 15.00 | norte (2.0 m), sur (2.0 m) |
| N4-C | Coordinación de Investigación | 404 | 37.10 | este (4.4 m) |
| N4-9 | Depósito | 407 | 15.40 | sin fachada (interior) |
| N4-5 | Terraza (abierta) | T-401 | 21.66 | sur (3.8 m), oeste (5.7 m) |
| N4-V | Cubierta libre sobre terraza N3 (sin forjado) | V-N4 | 24.51 | sur (4.3 m) |
| N4-SS | SS.HH. (no listado en N4) | SSHH-N4 | 13.94 | sin fachada (interior) |
| N4-4 | Pasillo principal N4 | P-N4 | 63.40 | este (2.0 m), oeste (1.8 m) |

## 4. Totales por nivel

| Nivel | Suma de recintos (m²) | Vacíos (m²) | Área libre, muros y huecos (m²) | Comparación con 02 |
|---|---|---|---|---|
| Semisótano (NPT 0.00) | 288.43 | 0.00 | 131.20 | programa 02: 576 m² de plano (rectángulo 24 × 24), no comparable con la huella |
| Nivel 1 (NPT +3.50) | 312.13 | 0.00 | 107.50 | programa 02: 576 m² de plano (rectángulo 24 × 24), no comparable con la huella |
| Nivel 2 (NPT +7.00) | 323.32 | 24.51 | 96.31 | programa 02: 576 m² de plano (rectángulo 24 × 24), no comparable con la huella |
| Nivel 3 (NPT +10.50) | 325.39 | 0.00 | 94.24 | programa 02: 576 m² de plano (rectángulo 24 × 24), no comparable con la huella |
| Nivel 4 (NPT +14.00) | 322.28 | 24.51 | 97.35 | programa 02: 576 m² de plano (rectángulo 24 × 24), no comparable con la huella |

Huella real: 419.63 m² ([03](03_geometria_general.md) §3.1). Las áreas de 02 que sobrepasan la huella se ajustaron; el listado de desviaciones está en [11](11_distribucion_interior.md), sección 9.

## Notas de la reconciliación

- Esta versión de la sección 2 a 4 reemplaza las fichas de la compilación previa (áreas de plano 24 × 24). La sección 1 (lista oficial) no cambió.
- Ver [08](08_supuestos_contradicciones_pendientes.md) (C-05 resuelta por el ajuste; C-17 a C-19 nuevas).
- Revisión normativa (2026-11-13): ver [12](12_normativa_aplicable.md). Los incumplimientos de diseño (escalera C-22, cabina de ascensor C-23, puertas C-24, SS.HH. de N1 en hora pico C-25) están en [08](08_supuestos_contradicciones_pendientes.md).

## 5. Uso 2024 según las láminas OGIU frente al programa 2021

Fuente del uso 2024: láminas OGIU de junio de 2024 ([15](15_distribucion_planos_2024.md), secciones 1 y 6). La columna del programa 2021 es la lista oficial de la sección 1. La tabla describe **lo que muestran las láminas**; no afirma cuál de los dos usos es el correcto.

| Nivel | Programa 2021 (sección 1) | Uso 2024 (láminas) | Observación |
|---|---|---|---|
| SS | playa de estacionamiento, depósito, ducto de ascensor, escaleras | Playa (sin rótulo), depósito de limpieza, escalera, ascensor (sin rótulo), rampa vehicular 21 % | No aparece un ducto rotulado; sí el hueco de ascensor. Aparece la rampa vehicular |
| N1 | 2 aulas, SS.HH., sala de conferencias con control de sonido y video | AULA 01 y AULA 02 (40 pers. c/u), AULA MAGNA (72 pers.), control de sonido, depósito, hall, SS.HH. varones, damas y personas con discapacidad | SS.HH. para personas con discapacidad y depósito, no listados en 2021. Rampas 10 % |
| N2 | sala de trabajo de estudiantes, laboratorio de IA, laboratorio de sistemas informáticos (data center), oficina de Acreditación, SS.HH., depósito | Sala de trabajo (24 pers.), dos laboratorios sin rótulo, DATA CENTER separado, oficina y secretaría de decano, SS.HH. varones, damas y docentes | No aparecen oficina de Acreditación ni depósito. El data center figura separado del laboratorio (P-07). Ningún laboratorio está rotulado como de IA |
| N3 | sala de estudiantes, laboratorio de automatización y control, laboratorio de telecomunicaciones y seguridad de datos, oficina de Tutoría, SS.HH., terraza | Sala de trabajo (24 pers.), dos laboratorios sin rótulo, cuarto de racks, oficina sin rótulo, SS.HH. varones, damas y docentes | No aparecen los nombres de los laboratorios; la oficina de Tutoría no figura rotulada y no aparece terraza rotulada. Hay ámbitos sin uso identificado |
| N4 | Dirección de Estudios, Dirección de Departamento, Secretaría, Coordinación de Investigación, sala de docentes, depósito, terraza, cubículos, «entre otros espacios» | Cubículos C-01 a C-11, bloque de cubículos para docentes, sala de reuniones docentes (40 pers.), depósito, secretaría, Dirección de Estudios, Dirección de Departamento, SS.HH. varones, damas y docentes | No aparece Coordinación de Investigación. La terraza no está rotulada. Los «otros espacios» se leen como cubículos y sala de reuniones (P-06) |

## Checklist

- [ ] Cada texto oficial tiene su correspondencia en la tabla de la sección 2.
- [ ] Cada recinto tiene ficha con etiqueta de confianza.
- [ ] Los aforos indican método y criterio.
- [ ] Los nombres de aula con número figuran como Supuesto.
- [x] Los aforos de aulas y laboratorios tienen criterio de referencia (guía IES/EEST y coeficientes; no norma universitaria) y redondeo a la baja ([12](12_normativa_aplicable.md), §2.1).

## Siguiente paso

Posiciones y áreas: [15_distribucion_planos_2024.md](15_distribucion_planos_2024.md) (láminas OGIU 2024; [05](05_plantas_por_nivel.md) queda histórico). Calibrar la escala con el checklist [09](09_checklist_levantamiento.md).
