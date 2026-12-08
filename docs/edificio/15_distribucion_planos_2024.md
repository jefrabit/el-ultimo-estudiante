# 15 · Distribución interior desde las láminas 2024

> **Aviso.** Desde 2026-11-13 este documento es la **fuente única de la distribución interior**. La propuesta de [05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md) (noviembre de 2026, 55 recintos) queda como **propuesta histórica**: se conserva como evidencia y no se usa para modelar. Los datos viven en [datos/recintos.json](datos/recintos.json) (schema 2) y se regeneran con [datos/extraer.py](datos/extraer.py).
>
> **Confianza.** Las medidas son aproximadas, con incertidumbre declarada. **No son cotas de obra.** La escala absoluta no está calibrada en campo (ver §4).

## 1. Origen de las láminas

Fuente: láminas «Mapa de riesgos – Ing. de Sistemas», OGIU / Oficina de Estudios y Proyectos, junio de 2024, escala 1/50. Fotografías y ficha en [referencias_pabellon_una/planos_2024/README.md](../../referencias_pabellon_una/planos_2024/README.md).

| Nivel | Lámina | Foto | Título en la lámina |
|---|---|---|---|
| SS (semisótano) | 01 | `mapaSotano.jpg` | Planta de distribución – Semi-sótano |
| N1 (primer nivel) | 01 | `mapaPrimerNivel.jpg` | Planta de distribución – Primer nivel |
| N2 | 02 | `mapaSegundoNivel.jpg` | Planta de distribución segundo nivel |
| N3 | 03 | `mapaTercerNivel.jpg` | Planta de distribución tercer nivel |
| N4 | 04 | `mapaCuartoNivel.jpg` | Planta de distribución cuarto nivel |

La lámina 01 cubre SS y N1. La hoja A1 (841 × 594 mm) **no es evaluable**: las fotos cortan el cajetín y el borde derecho.

## 2. Método

1. **Rectificación.** Cada lámina se corrige por similaridad (rotación media de los cuatro muros principales, residuo de perspectiva despreciable). Detalle en [planos_2024/README.md](datos/planos_2024/README.md).
2. **Escala por lámina.** Huella de escalera supuesta de 0.29 m (rango 0.28–0.30) dividida por el intervalo medido en píxeles. Cada foto tiene magnificación distinta, por eso no hay un único m/px.
3. **Marco común.** `planos_2024` (§3).
4. **Digitalización.** Cada recinto es un polígono (`vertices`, en metros, sentido antihorario) con su rótulo, aforo de lámina, puertas (centro, ancho, destino) y confianza. Escalera y ascensor forman el núcleo.
5. **Verificación.** [datos/verificar.py](datos/verificar.py): áreas, contorno, solapes, núcleo, conteos y rótulos (§10).

Incertidumbres de partida: ±3.5 a ±4.0 % por escala; ±8 px (≈0.10 m) en muros; ±12 px en contornos; anchos de puerta ±0.2 m; textos ±1 línea.

## 3. Marco de coordenadas y relación con 03

- **Origen:** esquina SO de la caja de referencia del semisótano. **+x** Este, **+y** Norte, metros.
- **Norte:** 10.4° (media de 8° a 12°; dispersión de 4° entre láminas, compatible con ±2.5° de lectura). El edificio está girado 10.4° respecto de los ejes del marco; por eso en §5 se dan también las cajas en **ejes del edificio**.
- **Núcleo:** el ascensor fija la posición de SS, N2, N3 y N4; la separación máxima de los centros entre los cinco niveles es de 0.07 m. N1 tiene un hueco de ascensor sin aspa (1.92 × 1.50 m) y se ancla por transformación, no por el núcleo.
- **Relación con 03.** La huella satelital de [03 §2](03_geometria_general.md) (20 vértices, 419.63 m², caja 25.1 × 26.0 m) **no coincide** con este marco: tras ajuste, el residuo RMS es de 2.42 m en SS y 1.43 m en N1, ambos por encima del umbral de 0.5 m. Por eso se adopta el marco propio. Causas probables, no verificadas: el trazo satelital (±0.3 m) y la transformación (±1.5 m) de 03 §2, la orientación de 03 frente al plano y la forma del semisótano (playa y rampa), que el polígono de 03 no recoge. La huella de 03 se conserva en [datos/huella_satelite.json](datos/huella_satelite.json) como contraste.

## 4. Escala y factor de corrección

| Nivel | Escala (m/px) | Incertidumbre | Huella de escalera | Nota |
|---|---|---|---|---|
| SS | 0.013303 | ±3.9 % | 21.8 px = 0.29 m (5 intervalos) | Ascensor 2.30 × 2.16 m, mayor que en N2–N4 (+14 %). Sin explicar. |
| N1 | 0.014150 | ±4.0 % | 19.1 px (10 intervalos); da 0.270 m | Conflicto: la transformación de T2 daba 0.01518 (±3.6 %). Se adopta 0.01415 por el ancho exterior (23.0 m). |
| N2 | 0.012185 | ±3.5 % | 23.8 px (11 intervalos) | — |
| N3 | 0.012446 | ±3.5 % | 23.3 px (11 intervalos) | — |
| N4 | 0.011885 | ±3.5 % | 24.4 px (11 intervalos) | Centro del ascensor a 0.07 m del marco (autocontrol de n4.json). |

**La escala absoluta no está calibrada.** Cada lámina tiene su escala y la incertidumbre por lectura es ±3.5–4.0 %, pero el error del conjunto es mayor. Comparado con la huella satelital de 03 (419.63 m²):

- **Áreas de contorno:** SS +39.9 %, N1 −8.6 %, N2 +22.5 %, N3 +20.1 %, N4 +5.4 %.
- **Profundidad de N2–N4 en la caja del marco:** 30.1 a 30.8 m frente a 26.0 m, es decir **+15.7 % a +18.6 %** (la cifra de ~16 % del planteamiento inicial corresponde a N2; N4 llega a +18.6 %).
- **Profundidad en ejes del edificio:** 26.9 a 27.7 m, es decir **+3.3 % a +6.5 %**. El ancho en ejes del edificio queda 6 a 8 % por debajo de 25.1 m.

Con los ejes del marco la profundidad se aparta de 03 en 4 m y el ancho casi coincide; con los ejes del edificio ocurre al revés. No hay una alineación que cuadre ambas medidas, así que **no se reescala** en este paso.

**Factor de corrección.** `factor_escala_correccion` en [recintos.json](datos/recintos.json) vale **1.0**. Si una medida de campo (P-02) indica otra escala, cambiar `FACTOR_ESCALA_CORRECCION` en [extraer.py](datos/extraer.py) y regenerar: las coordenadas se multiplican por el factor y las áreas por su cuadrado. `verificar.py` lo tiene en cuenta.

## 5. Resumen por nivel

| Nivel | Recintos | Contorno (m²) | Caja en marco (m) | Caja en ejes del edificio (m) | Muro ext. / int. (m) | Pendientes |
|---|---:|---:|---|---|---|---|
| SS | 6 | 587.19 | 26.53 × 30.71 | 23.18 × 26.97 | 0.32 / 0.27 | Rampa vehicular 21 % |
| N1 | 14 | 383.48 | 24.52 × 23.77 | 22.99 × 19.95 | 0.25 / 0.14 | Rampas 10 % (2 exteriores) |
| N2 | 20 | 514.04 | 25.08 × 30.08 | 23.54 × 26.85 | 0.28 / 0.16 | — |
| N3 | 19 | 503.98 | 25.24 × 30.34 | 23.34 × 27.15 | 0.28 / 0.16 | — |
| N4 | 27 | 442.25 | 25.11 × 30.84 | 23.22 × 27.68 | 0.24 / 0.14 | — |

Notas por nivel:

- **SS.** La playa de estacionamiento (430.26 m²) y la rampa vehicular (82.96 m², pendiente rotulada 21 %) ocupan casi todo el contorno. Su nombre es inferido: la lámina no rotula la playa. El contorno excede la huella satelital en 40 %.
- **N1.** Contorno menor que N2–N4 (383.48 m²). Dos aulas (51.58 y 51.00 m², 40 pers. cada una), Aula Magna (64.46 m², 72 pers.), control de sonido, depósito, hall (84.67 m²) y tres SS.HH. (varones, damas y **personas con discapacidad**). Escalera desplazada 1.2 m al norte respecto de SS (informativo f de verificar.py). Rampas 10 % exteriores.
- **N2.** Sala de trabajo (17.90 m², 24 pers.) con S-01 a S-04; dos laboratorios sin rótulo (N2-R01 90.29 m² y N2-R02 80.93 m²; uso inferido por la trama de puestos); data center (16.36 m²) con cuatro racks; gabinete; oficina de decano (21.36 m²); secretaría de decano (18.23 m²); tres SS.HH.; descanso y escalera; ducto para instalaciones (0.92 m²).
- **N3.** Sala de trabajo (16.70 m², 24 pers.) con S-01 a S-04; dos laboratorios sin rótulo (N3-R01 90.37 m² y N3-R03 86.47 m²); cuarto de racks (N3-R02, 9.27 m²); oficina sin rótulo (13.10 m²); dos ámbitos sin uso identificado (N3-R05 34.08 m², N3-R06 14.29 m²); tres SS.HH.; descanso y escalera.
- **N4.** Cubículos C-01 a C-11 (7.16 a 18.31 m²; el JSON los clasifica como oficina), bloque «Cubículos para docentes» (6.74 m²), sala de reuniones docentes (48.17 m², 40 pers.), depósito, secretaría, Dirección de Estudios, Dirección de Departamento, tres SS.HH., hall en L (91.50 m²), pasillo N4-R02 y ducto. Dos ámbitos sin rótulo (N4-R01, N4-R02). Terraza y balcón sin confirmar (ver `exteriores` en recintos.json).

Espesores: los muros exteriores van de 0.24 a 0.32 m y los interiores de 0.14 a 0.27 m.

## 6. Diferencias con el programa oficial de 2021 (02 §1)

Lista oficial de [02 §1](02_programa_arquitectonico.md) (nota de gob.pe, 28/04/2021). Se describe el uso que muestran las láminas de 2024; no se afirma cuál es el correcto.

| Nivel | Programa 2021 (02 §1) | Láminas 2024 | Uso 2024 frente a 2021 |
|---|---|---|---|
| SS | playa de estacionamiento, depósito, ducto de ascensor, escaleras | Playa, depósito de limpieza, ascensor con aspa, escalera, rampa vehicular 21 % | Ducto de ascensor sin rótulo propio. Aparece la rampa vehicular. |
| N1 | 2 aulas, SS.HH., sala de conferencias con control de sonido y video | AULA 01 y AULA 02 (40 pers. c/u), AULA MAGNA (72 pers.), control de sonido, depósito | **SS.HH. para personas con discapacidad** (no listados en 2021). Rampas 10 %. Depósito en N1, no listado. |
| N2 | sala de trabajo, laboratorio de IA, laboratorio de sistemas informáticos (data center), oficina de Acreditación, SS.HH., depósito | Sala de trabajo (24 pers.), dos laboratorios sin rótulo, DATA CENTER separado, **Oficina de Decano y Secretaría de Decano**, tres SS.HH. (varones, damas, **docentes**) | No aparece oficina de Acreditación ni depósito. El data center va separado del laboratorio (P-07). Laboratorio de IA no rotulado. |
| N3 | sala de estudiantes, laboratorio de automatización y control, laboratorio de telecomunicaciones y seguridad de datos, oficina de Tutoría, SS.HH., terraza | Sala de trabajo (24 pers.), **dos laboratorios sin rótulo** y cuarto de racks, oficina sin rótulo, tres SS.HH. | No aparece terraza ni nombre de los laboratorios. |
| N4 | Dirección de Estudios, Dirección de Departamento, Secretaría, Coordinación de Investigación, sala de docentes, depósito, terraza, cubículos, «entre otros espacios» | **Cubículos C-01 a C-11**, cubículos docentes (bloque), sala de reuniones docentes (40 pers.), depósito, secretaría, ambas direcciones, tres SS.HH., ducto | Coordinación de Investigación no aparece. La terraza no está rotulada. Los «otros espacios» se leen como cubículos y sala de reuniones (P-06). |

Aforos de lámina: aulas 40, Aula Magna 72, sala de trabajo 24, sala de reuniones 40. El aforo del laboratorio de N2-R02 no es legible (leyenda con «??», ver §9).

## 7. Diferencias con la propuesta 05/11 (histórica)

| Concepto | 05/11 (2026-11) | Láminas 2024 |
|---|---|---|
| Recintos | 55 (SS 8, N1 10, N2 12, N3 11, N4 14) | 86 (SS 6, N1 14, N2 20, N3 19, N4 27) |
| Aula Magna | 97.6 m², aforo 85 | 64.46 m², aforo 72 |
| Aulas N1 | 37.1 y 31.5 m² (101 y 102) | 51.58 y 51.00 m², 40 pers. c/u (AULA 01 y 02) |
| Huella / contorno | 419.63 m² (satélite) | Contornos de 383 a 587 m² según nivel (§4) |
| Núcleo | Centro-este en x 13.0–18.4, y 9.9–14.3 (C-15, 2026-11-12) | Escalera centrada en x≈15.3–15.7, y≈12.0–12.6; ascensor en y≈15.85 |
| Puertas | 40 pares con ancho distinto (aviso i de verificar en la versión anterior) | 57 entradas de puerta (una por lado); 48 recintos sin puerta de uso (§9) |
| Numeración | 101, 102, 201…, L-201, DC-201, T-301, AM-101 | AULA 01, AULA 02, S-01…S-04, C-01…C-11 (P-08) |

## 8. Qué cierra de 08 (y qué no)

| ID | Estado | Lo que muestran las láminas |
|---|---|---|
| P-07 | **Resuelto** | Data center separado (N2-DATACENTER, 16.36 m²) del laboratorio. El laboratorio de N2 no tiene rótulo propio. |
| C-18 | **Resuelto** | Aulas de 51 m² y Aula Magna de 64 m² caben en N1. La lámina contradice las áreas de 05/11 (37.1, 31.5 y 97.6 m²). |
| C-14 | Parcial | La lámina dibuja **una** puerta de Aula Magna (N1-P05, 1.00 m) desde el hall. La segunda placa «AULA MAGNA» no aparece. |
| P-06 | Parcial | «Entre otros espacios» = cubículos C-01 a C-11, bloque de cubículos y sala de reuniones. Coordinación de Investigación no aparece. |
| P-08 | **Resuelto** | Aula 01 y Aula 02 (N1); S-01 a S-04 (N2 y N3); C-01 a C-11 (N4). |
| P-17 | **Abierto (no resuelto)** | Las láminas dibujan **una sola escalera interior** en cada nivel. Esto confirma el núcleo actual, pero no cubre la segunda escalera de evacuación que pide RNE A.040 (08 P-17). |
| P-18 | Parcial | SS.HH. para personas con discapacidad en N1 y rampas 10 % en N1. Sin aseo accesible en SS ni en N2–N4 (SS no tiene SS.HH.). La rampa vehicular de SS tiene pendiente 21 %. |
| A-01 / P-03 | Parcial | El norte dibujado está entre 8° y 12° (media 10.4°). Sigue sin confirmación en sitio. |
| C-24 | Abierto | Anchos de puerta de 0.55 m (N1-P08) a 2.4 m (vanos de cubículos). Varias puertas quedan bajo 1.00 m. |
| C-26, P-24 | Sin efecto en la numeración de las láminas | N1-4, N1-9, N4-8 no existen con esos códigos. Revisar en 08 con la nueva numeración. |

**Lo que abre:** escala absoluta sin calibrar (P-02, §4); 16 ámbitos sin rótulo con función inferida (`funcion_inferida` o «sin rótulo» en recintos.json); 48 recintos sin puerta de uso, de los que 49 no tienen camino de puertas a la escalera de su nivel (§10, c); contorno de N1 menor que N2–N4; el contorno de SS supera la huella satelital en 40 %; escalera de N1 desplazada 1.2 m frente a SS; ascensor de SS 14 % mayor que en N2–N4; segunda placa de Aula Magna (C-14).

## 9. Ámbitos sin rótulo y puertas

- **Sin nombre de lámina (16 ámbitos + 10 núcleos):** SS-PLAYA, SS-R01; N1-R01 a N1-R03; N2-R01, N2-R02, N2-R04; N3-R01 a N3-R03, N3-R05, N3-R06 y N3-OFICINA; N4-R01, N4-R02. Los núcleos (ESCALERA y ASCENSOR) tienen nombre por función. Los demás mantienen `(sin rótulo)` y la función inferida de la lámina. **No se les asigna un nombre de uso.**
- **Rótulos que no son ambientes:** el cajetín (9), los racks de N2 y N3 (7) y las leyendas de aforo (4). Un aforo es ilegible: «(CAPACIDAD DE AFORO ?? PERS.)» en N2, tapado por un reflejo.
- **Puertas:** 57 entradas de puerta (cada puerta entre recintos aparece en sus dos lados). Ninguna queda sin su par ni con ancho distinto (informativo a de verificar.py). Faltan puertas en 48 recintos. Por eso 49 recintos no tienen camino de puertas a la escalera de su nivel. La unidad que digitaliza las puertas (JSON de nivel) las agregará y **al regenerar se incorporan** sin tocar el script.

## 10. Cómo regenerar y verificar

Desde la raíz del proyecto:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/extraer.py     # regenera recintos.json, huella.json y las tablas de este doc
PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/verificar.py   # tabla y resumen; código 0/1
PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/verificar.py --json
```

`extraer.py` lee cada ejecución `planos_2024/{ss,n1,n2,n3,n4}.json` y `marco.json`. Sale con código 2 si falta un campo. Es idempotente. El bloque entre los marcadores de §11 se reescribe; el resto de este documento no se toca.

`verificar.py` obligatorios: códigos, polígonos (sin autointersección, antihorarios), áreas frente a las de lámina, contorno, solapes, núcleo (centro del ascensor a ≤0.15 m), conteo y rótulos. Informativos: reciprocidad de puertas, recintos sin puerta, conectividad, aforo por m², contorno frente a 03, centros de escalera y rótulos no ambientales.

## 11. Tablas de recintos (generadas)

Generadas desde [datos/recintos.json](datos/recintos.json) por `extraer.py`. No editar a mano.

<!-- TABLAS:INICIO -->

### Semisótano (SS)

- Lámina 01 · NPT 0.00 m · 6 recintos
- Contorno: 587.19 m² · caja en ejes del edificio 23.18 × 26.97 m · muro exterior 0.32 m, interior 0.27 m
- Escala 0.01330 m/px (incertidumbre ±3.9 %)

| Código | Nombre en lámina | Tipo | Área (m²) | Aforo lámina | Puertas (hacia, ancho) | Confianza (nombre / geometría) |
|---|---|---|---:|---:|---|---|
| SS-PLAYA | (sin rótulo) | estacionamiento | 430.26 | — | SS-ESCALERA (0.80 m); SS-DEPLIMPIEZA (1.05 m); EXTERIOR (1.60 m); EXTERIOR (0.80 m); SS-RAMPA21 (0.60 m) | inferido / medido_imagen |
| SS-DEPLIMPIEZA | DEP. DE LIMPIEZA | deposito | 8.07 | — | SS-PLAYA (1.05 m) | oficial / medido_imagen |
| SS-ESCALERA | (sin rótulo) | nucleo | 13.48 | — | SS-PLAYA (0.80 m) | inferido / medido_imagen |
| SS-ASCENSOR | (sin rótulo) | nucleo | 5.00 | — | — | inferido / medido_imagen |
| SS-RAMPA21 | RAMPA 21 % | circulacion | 82.96 | — | EXTERIOR (1.15 m); SS-PLAYA (0.60 m) | oficial / medido_imagen |
| SS-R01 | (sin rótulo) rampa vehicular de bajada / acceso a playa (trama diagonal) | circulacion | 9.34 | — | EXTERIOR (0.85 m) | inferido / medido_imagen |

Exteriores de la lámina (fuera de la tabla de recintos):

| Código | Rótulo | Tipo | Área (m²) | Pendiente rotulada |
|---|---|---|---:|---:|
| SS-ACCESOVEH | ACCESO VEHICULAR | exterior | 1.54 | — |

Pendientes de rampa:

- SS-RAMPA21: 21 % (recinto (rótulo))

### Primer nivel (N1)

- Lámina 01 · NPT 3.50 m · 14 recintos
- Contorno: 383.48 m² · caja en ejes del edificio 22.99 × 19.95 m · muro exterior 0.25 m, interior 0.14 m
- Escala 0.01415 m/px (incertidumbre ±4.0 %)

| Código | Nombre en lámina | Tipo | Área (m²) | Aforo lámina | Puertas (hacia, ancho) | Confianza (nombre / geometría) |
|---|---|---|---:|---:|---|---|
| N1-AULA01 | AULA 01 | aula | 51.58 | 40 | N1-HALL (1.10 m); EXTERIOR (1.30 m) | oficial / medido_imagen |
| N1-AULA02 | AULA 02 | aula | 51.00 | 40 | N1-HALL (1.10 m); EXTERIOR (0.70 m) | oficial / medido_imagen |
| N1-CONTROLSONIDO | CONTROL DE SONIDO | sala | 5.34 | — | N1-AULAMAGNA (0.60 m) | oficial / medido_imagen |
| N1-AULAMAGNA | AULA MAGNA | auditorio | 64.46 | 72 | N1-HALL (1.00 m); N1-CONTROLSONIDO (0.60 m); N1-DEPOSITO (0.75 m); N1-HALL (1.25 m); N1-HALL (1.25 m); N1-HALL (1.25 m) | oficial / medido_imagen |
| N1-DEPOSITO | DEPOSITO | deposito | 14.03 | — | N1-AULAMAGNA (0.75 m) | oficial / medido_imagen |
| N1-HALL | HALL DE CIRCULACIÓN | circulacion | 84.67 | — | N1-AULA01 (1.10 m); N1-AULA02 (1.10 m); N1-AULAMAGNA (1.00 m); N1-ESCALERA (1.00 m); EXTERIOR (1.20 m); N1-SSHH-VARONES (0.55 m); N1-SSHH-DISCAP (0.75 m); N1-SSHH-DISCAP (0.80 m); N1-AULAMAGNA (1.25 m); N1-AULAMAGNA (1.25 m); N1-AULAMAGNA (1.25 m) | oficial / medido_imagen |
| N1-ESCALERA | (sin rótulo) | nucleo | 10.99 | — | N1-HALL (1.00 m) | inferido / medido_imagen |
| N1-ASCENSOR | (sin rótulo) | nucleo | 2.89 | — | — | inferido / medido_imagen |
| N1-SSHH-DISCAP | SS.HH. PERS. DISCAP. | sshh | 5.78 | — | N1-HALL (0.75 m); N1-HALL (0.80 m) | oficial / medido_imagen |
| N1-SSHH-VARONES | SS.HH. VARONES | sshh | 7.75 | — | N1-HALL (0.55 m) | oficial / medido_imagen |
| N1-SSHH-DAMAS | SS.HH. DAMAS | sshh | 5.63 | — | — | oficial / medido_imagen |
| N1-R01 | (sin rótulo) patio/terraza descubierta junto al SS.HH. (trama punteada) | exterior | 38.65 | — | — | inferido / medido_imagen |
| N1-R02 | (sin rótulo) área con trama cruzada (cubierta o vacío) al N del muro superior | exterior | 9.87 | — | — | inferido / medido_imagen |
| N1-R03 | (sin rótulo) espacio residual junto a la escalera (sin acceso visible) | otro | 8.39 | — | — | inferido / medido_imagen |

Exteriores de la lámina (fuera de la tabla de recintos):

| Código | Rótulo | Tipo | Área (m²) | Pendiente rotulada |
|---|---|---|---:|---:|
| N1-RAMPA10-A | RAMPA 10% | exterior | 13.26 | 10 % |
| N1-RAMPA10-B | RAMPA 10% | exterior | 4.50 | 10 % |
| N1-R04 | (sin rótulo) | exterior | 6.04 | — |
| N1-ESCEXT | (sin rótulo) | exterior | 10.17 | — |
| N1-ACCESOPRINCIPAL | ACCESO PRINCIPAL | exterior | 0.64 | — |
| N1-ACCESOVEHICULAR | ACCESO VEHICULAR | exterior | 0.56 | — |

Pendientes de rampa:

- N1-RAMPA10-A: 10 % (exterior)
- N1-RAMPA10-B: 10 % (exterior)

### Segundo nivel (N2)

- Lámina 02 · NPT 7.00 m · 20 recintos
- Contorno: 514.04 m² · caja en ejes del edificio 23.54 × 26.85 m · muro exterior 0.28 m, interior 0.16 m
- Escala 0.01218 m/px (incertidumbre ±3.5 %)

| Código | Nombre en lámina | Tipo | Área (m²) | Aforo lámina | Puertas (hacia, ancho) | Confianza (nombre / geometría) |
|---|---|---|---:|---:|---|---|
| N2-R01 | (sin rótulo) laboratorio probable: puestos de cómputo en filas (sin rótulo en la lámina) | laboratorio | 90.29 | — | N2-HALL (1.15 m) | inferido / medido_imagen |
| N2-GABINETE | GABINETE | otro | 7.60 | — | — | oficial / medido_imagen |
| N2-DATACENTER | DATA CENTER | data_center | 16.36 | — | N2-R02 (0.90 m) | oficial / medido_imagen |
| N2-DUCTOPARAINSTALACIONES | DUCTO PARA INSTALACIONES | otro | 0.92 | — | — | oficial / medido_imagen |
| N2-R02 | (sin rótulo) laboratorio probable: puestos de cómputo en filas (sin rótulo en la lámina) | laboratorio | 80.93 | — | N2-HALL (0.75 m); N2-HALL (1.45 m); N2-DATACENTER (0.90 m) | inferido / medido_imagen |
| N2-HALL | HALL DE CIRCULACION | circulacion | 86.26 | — | N2-ESCALERA (0.75 m); N2-SSHH-VARONES (0.75 m); N2-R02 (0.75 m); N2-SECRETARIADECANO (0.90 m); N2-OFDECANO (1.25 m); N2-R02 (1.45 m); N2-R01 (1.15 m); N2-SSHH-DAMAS (0.85 m); N2-SSHH-DOCENTES (0.80 m); N2-SALATRABAJO (1.10 m) | oficial / medido_imagen |
| N2-SSHH-VARONES | SS.HH. VARONES | sshh | 12.34 | — | N2-HALL (0.75 m) | oficial / medido_imagen |
| N2-SSHH-DAMAS | SS.HH. DAMAS | sshh | 9.50 | — | N2-HALL (0.85 m) | oficial / medido_imagen |
| N2-SSHH-DOCENTES | SS.HH. DOCENTES | sshh | 3.53 | — | N2-HALL (0.80 m) | oficial / medido_imagen |
| N2-ASCENSOR | (sin rótulo) | nucleo | 3.75 | — | — | inferido / medido_imagen |
| N2-ESCALERA | (sin rótulo) | nucleo | 11.60 | — | N2-HALL (0.75 m); N2-DESCANSO (1.20 m) | inferido / medido_imagen |
| N2-DESCANSO | DESCANSO | circulacion | 14.24 | — | N2-ESCALERA (1.20 m) | oficial / medido_imagen |
| N2-S03 | S-03 | sala | 13.35 | — | N2-SALATRABAJO (0.85 m) | oficial / medido_imagen |
| N2-S04 | S-04 | sala | 13.32 | — | N2-SALATRABAJO (0.90 m) | oficial / medido_imagen |
| N2-S02 | S-02 | sala | 17.11 | — | N2-SALATRABAJO (0.90 m) | oficial / medido_imagen |
| N2-S01 | S-01 | sala | 5.56 | — | N2-SALATRABAJO (0.90 m) | oficial / medido_imagen |
| N2-SALATRABAJO | SALA DE TRABAJO PARA ESTUDIANTES | sala | 17.90 | 24 | N2-S04 (0.90 m); N2-S03 (0.85 m); N2-S02 (0.90 m); N2-S01 (0.90 m); N2-HALL (1.10 m) | oficial / medido_imagen |
| N2-SECRETARIADECANO | SECRETARIA DECANO | oficina | 18.23 | — | N2-HALL (0.90 m) | oficial / medido_imagen |
| N2-OFDECANO | OFICINA DE DECANO | oficina | 21.36 | — | N2-HALL (1.25 m) | oficial / medido_imagen |
| N2-R04 | (sin rótulo) | otro | 9.15 | — | — | inferido / medido_imagen |

Exteriores de la lámina (fuera de la tabla de recintos):

| Código | Rótulo | Tipo | Área (m²) | Pendiente rotulada |
|---|---|---|---:|---:|
| N2-EXT01 | (sin rótulo) | exterior | 4.59 | — |

### Tercer nivel (N3)

- Lámina 03 · NPT 10.50 m · 19 recintos
- Contorno: 503.98 m² · caja en ejes del edificio 23.34 × 27.15 m · muro exterior 0.28 m, interior 0.16 m
- Escala 0.01245 m/px (incertidumbre ±3.5 %)

| Código | Nombre en lámina | Tipo | Área (m²) | Aforo lámina | Puertas (hacia, ancho) | Confianza (nombre / geometría) |
|---|---|---|---:|---:|---|---|
| N3-R01 | (sin rótulo) laboratorio probable: puestos/mesas en filas (sin rótulo en la lámina) | laboratorio | 90.37 | — | N3-HALL (1.15 m) | inferido / medido_imagen |
| N3-GABINETE | GABINETE | otro | 4.98 | — | — | oficial / medido_imagen |
| N3-R02 | (sin rótulo) cuarto de racks (3 racks rotulados RACK) | data_center | 9.27 | — | — | inferido / medido_imagen |
| N3-R03 | (sin rótulo) laboratorio probable: puestos de cómputo en filas (sin rótulo en la lámina) | laboratorio | 86.47 | — | N3-HALL (1.50 m) | inferido / medido_imagen |
| N3-HALL | HALL DE CIRCULACION | circulacion | 79.40 | — | N3-ESCALERA (0.75 m); N3-SSHH-VARONES (0.75 m); N3-R03 (1.50 m); N3-R01 (1.15 m); N3-SSHH-DAMAS (0.90 m); N3-SSHH-DOCENTES (0.70 m) | oficial / medido_imagen |
| N3-SSHH-VARONES | SS.HH. VARONES | sshh | 9.71 | — | N3-HALL (0.75 m) | oficial / medido_imagen |
| N3-SSHH-DAMAS | SS.HH. DAMAS | sshh | 9.23 | — | N3-HALL (0.90 m) | oficial / medido_imagen |
| N3-SSHH-DOCENTES | SS.HH. DOCENTES | sshh | 5.19 | — | N3-HALL (0.70 m) | oficial / medido_imagen |
| N3-ASCENSOR | (sin rótulo) | nucleo | 3.71 | — | — | inferido / medido_imagen |
| N3-ESCALERA | (sin rótulo) | nucleo | 14.08 | — | N3-HALL (0.75 m); N3-DESCANSO (1.25 m) | inferido / medido_imagen |
| N3-DESCANSO | DESCANSO | circulacion | 12.11 | — | N3-ESCALERA (1.25 m) | oficial / medido_imagen |
| N3-S03 | S-03 | sala | 13.20 | — | N3-SALATRABAJO (0.85 m) | oficial / medido_imagen |
| N3-S04 | S-04 | sala | 12.87 | — | N3-SALATRABAJO (0.85 m) | oficial / medido_imagen |
| N3-S02 | S-02 | sala | 16.77 | — | N3-SALATRABAJO (0.95 m) | oficial / medido_imagen |
| N3-S01 | S-01 | sala | 4.68 | — | N3-SALATRABAJO (0.85 m) | oficial / medido_imagen |
| N3-SALATRABAJO | SALA DE TRABAJO PARA ESTUDIANTES | sala | 16.70 | 24 | N3-R05 (1.15 m); N3-S04 (0.85 m); N3-S03 (0.85 m); N3-S02 (0.95 m); N3-S01 (0.85 m) | oficial / medido_imagen |
| N3-OFICINA | (sin rótulo) | oficina | 13.10 | — | N3-R05 (0.90 m) | inferido / medido_imagen |
| N3-R05 | (sin rótulo) ámbito sin uso identificado (barras de mobiliario en y≈2265-2310 px) | otro | 34.08 | — | N3-SALATRABAJO (1.15 m); N3-OFICINA (0.90 m); EXTERIOR (0.75 m) | inferido / medido_imagen |
| N3-R06 | (sin rótulo) | otro | 14.29 | — | — | inferido / medido_imagen |

Exteriores de la lámina (fuera de la tabla de recintos):

| Código | Rótulo | Tipo | Área (m²) | Pendiente rotulada |
|---|---|---|---:|---:|
| N3-EXT01 | (sin rótulo) | exterior | 2.44 | — |

### Cuarto nivel (N4)

- Lámina 04 · NPT 14.00 m · 27 recintos
- Contorno: 442.25 m² · caja en ejes del edificio 23.22 × 27.68 m · muro exterior 0.24 m, interior 0.14 m
- Escala 0.01188 m/px (incertidumbre ±3.5 %)

| Código | Nombre en lámina | Tipo | Área (m²) | Aforo lámina | Puertas (hacia, ancho) | Confianza (nombre / geometría) |
|---|---|---|---:|---:|---|---|
| N4-C01 | C-01 | oficina | 8.11 | — | N4-R02 (0.80 m) | oficial / medido_imagen |
| N4-C02 | C-02 | oficina | 7.28 | — | N4-R02 (0.80 m) | oficial / medido_imagen |
| N4-C03 | C-03 | oficina | 8.53 | — | N4-R02 (0.90 m) | oficial / medido_imagen |
| N4-C04 | C-04 | oficina | 8.86 | — | N4-R02 (0.85 m) | oficial / medido_imagen |
| N4-C05 | C-05 | oficina | 7.16 | — | N4-R02 (0.70 m) | oficial / medido_imagen |
| N4-C06 | C-06 | oficina | 7.48 | — | N4-R02 (0.80 m) | oficial / medido_imagen |
| N4-C07 | C-07 | oficina | 7.47 | — | N4-R02 (0.80 m) | oficial / medido_imagen |
| N4-C08 | C-08 | oficina | 7.42 | — | N4-R02 (0.90 m) | oficial / medido_imagen |
| N4-C09 | C-09 | oficina | 18.31 | — | N4-R02 (0.90 m) | oficial / medido_imagen |
| N4-C10 | C-10 | oficina | 9.04 | — | N4-R02 (0.75 m) | oficial / medido_imagen |
| N4-C11 | C-11 | oficina | 9.41 | — | N4-R02 (0.85 m) | oficial / medido_imagen |
| N4-CUBICULOS | CUBICULOS PARA DOCENTES | oficina | 6.74 | — | N4-R02 (2.40 m); N4-HALL (2.40 m) | oficial / medido_imagen |
| N4-SALAREUNIONES | SALA DE REUNIONES - DOCENTES | sala | 48.17 | 40 | N4-HALL (0.90 m) | oficial / medido_imagen |
| N4-DEPOSITO | DEPOSITO | deposito | 5.16 | — | N4-HALL (0.80 m) | oficial / medido_imagen |
| N4-SECRETARIA | SECRETARIA | oficina | 20.17 | — | N4-DIRESTUDIOS (0.85 m); N4-DIRDEPARTAMENTO (0.85 m) | oficial / medido_imagen |
| N4-DIRESTUDIOS | DIRECCION DE ESTUDIOS | oficina | 16.93 | — | N4-SECRETARIA (0.85 m) | oficial / medido_imagen |
| N4-DIRDEPARTAMENTO | DIRECCION DE DEPARTAMENTO | oficina | 16.83 | — | N4-SECRETARIA (0.85 m) | oficial / medido_imagen |
| N4-SSHH-VARONES | SS.HH. VARONES | sshh | 9.63 | — | N4-HALL (0.80 m) | oficial / medido_imagen |
| N4-SSHH-DAMAS | SS.HH. DAMAS | sshh | 8.01 | — | N4-HALL (0.80 m) | oficial / medido_imagen |
| N4-SSHH-DOCENTES | SS.HH. DOCENTES | sshh | 5.17 | — | N4-HALL (0.80 m) | oficial / medido_imagen |
| N4-ASCENSOR | (sin rótulo) | nucleo | 3.89 | — | — | inferido / medido_imagen |
| N4-ESCALERA | (sin rótulo) | nucleo | 13.63 | — | N4-HALL (0.85 m); N4-DESCANSO (1.20 m) | inferido / medido_imagen |
| N4-DESCANSO | DESCANSO | circulacion | 10.79 | — | N4-ESCALERA (1.20 m) | oficial / medido_imagen |
| N4-DUCTO | DUCTO | otro | 1.12 | — | — | oficial / medido_imagen |
| N4-R01 | (sin rótulo) ambiente del volumen norte sin rótulo; uso no identificado | otro | 2.17 | — | — | inferido / medido_imagen |
| N4-R02 | (sin rótulo) pasillo de circulación entre las aulas-cubículos del norte y los del sur (N4-C02 a N4-C11) | circulacion | 31.10 | — | N4-C04 (0.85 m); N4-C05 (0.70 m); N4-C06 (0.80 m); N4-C07 (0.80 m); N4-C10 (0.75 m); N4-CUBICULOS (2.40 m); N4-C01 (0.80 m); N4-C02 (0.80 m); N4-C03 (0.90 m); N4-C11 (0.85 m); N4-C08 (0.90 m); N4-C09 (0.90 m) | inferido / medido_imagen |
| N4-HALL | HALL DE CIRCULACION | circulacion | 91.50 | — | N4-SALAREUNIONES (0.90 m); N4-ESCALERA (0.85 m); N4-CUBICULOS (2.40 m); N4-DEPOSITO (0.80 m); N4-SSHH-VARONES (0.80 m); N4-SSHH-DAMAS (0.80 m); N4-SSHH-DOCENTES (0.80 m) | oficial / medido_imagen |

Exteriores de la lámina (fuera de la tabla de recintos):

| Código | Rótulo | Tipo | Área (m²) | Pendiente rotulada |
|---|---|---|---:|---:|
| N4-EXT01 | (sin rótulo) | exterior | 9.14 | — |
| N4-EXT02 | (sin rótulo) | exterior | 52.83 | — |

<!-- TABLAS:FIN -->
