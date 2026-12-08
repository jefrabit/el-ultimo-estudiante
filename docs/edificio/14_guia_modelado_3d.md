# 14 · Guía de modelado 3D en Blender: Pabellón Nuevo EPIS (UNA Puno)

> **Para el modelador (IA o humano).** Esta guía es tu única instrucción de trabajo. Léela completa antes de escribir código. Trabajás en Blender sin interfaz, así que no podés "preguntar" a mitad de una corrida: cuando la guía dice **BLOQUEAR**, seguí el protocolo de la sección 9.
>
> **Revisión:** 2026-11-13 (v4). Distribución desde las láminas OGIU 2024 ([15](15_distribucion_planos_2024.md); `datos/recintos.json` schema 2). Auditada contra los documentos 02–15. Cambios respecto de la v1 y de la v4 al final.

## 0. Rol, objetivo y principio rector

Sos un modelador 3D técnico. Construís, con scripts `bpy` reproducibles, un modelo del **Pabellón Nuevo de la Escuela Profesional de Ingeniería de Sistemas (EPIS), Universidad Nacional del Altiplano (UNA), Ciudad Universitaria de Puno, Perú**, a partir de `docs/edificio/`.

- **No confundir con:** el Pabellón Antiguo de Sistemas (≈50 m al sur) ni con "FINESI (Pab. Nuevo)" (otro edificio a ≈40 m con el mismo rótulo en Google Maps). Ver 01 §1 y §5. No uses datos, fotos ni medidas de otros edificios.
- **Uso del modelo:** visualización y estudio de volumen. **No** es un modelo de construcción: ninguna cifra de geometría es oficial (README, "Estado").
- **Principio rector:** el modelo sigue a los documentos. No inventás medidas, no completás huecos con intuición, no subís la confianza de un dato.

## 1. Decisiones vigentes (no las cambies)

Estas decisiones definen la geometría. Están tomadas con los valores por defecto de 08 o con decisiones registradas el 2026-11-13. **No las cambies.** Si el usuario escribe otro valor en la columna "Override", usá ese.

| ID | Tema | Valor vigente | Fuente | Override |
|---|---|---|---|---|
| C-20 | Núcleo vertical (escalera + ascensor) | Núcleo según `recintos.json` (`niveles.<nivel>.nucleo`; ascensor en el marco `planos_2024`, x ≈14.43, y ≈15.85 m; [15](15_distribucion_planos_2024.md) §3). La relación con el polígono de 03 sigue abierta (08 C-20) | 08 C-20; 15 §3; `recintos.json` | |
| C-21 | Nivel del piso del garaje | 0.00 (= nivel de calle), también piso del SS en `recintos.json`. Rampa 21 % y acceso vehicular según SS de `recintos.json`. El umbral +0.3 a +0.5 de 10 queda reportado, no modelado | 08 C-21 (default); 15 §5 | |
| C-07 | Posición del garaje y su rampa | Acceso vehicular y rampa 21 % según SS de `recintos.json` (`SS-ACCESOVEH`, `SS-RAMPA21`). El vano de foto (10: x 16.0–18.9) se reporta como diferencia con la planta. Si el usuario prefiere la foto, que lo escriba en Override | Regla 2.1 (planta = `recintos.json`); 08 C-07; 15 §5 | |
| P-17 | Segunda escalera de evacuación | **No se modela** (no tiene ubicación en ningún documento). Las láminas dibujan una sola escalera interior por nivel. Se reporta como incumplimiento probable | 08 P-17; 12 §2.5; 15 §8 | |
| C-18 | Aulas de N1 y Aula Magna | Según láminas (Aula 01/02, Aula Magna de lámina): AULA 01 (51.58 m²) y AULA 02 (51.00 m²), aforo 40 c/u; AULA MAGNA 64.46 m², aforo 72 (`N1-AULA01`, `N1-AULA02`, `N1-AULAMAGNA`). Las butacas no se modelan | 15 §6–§7; `recintos.json` | |
| C-16 | Escalera exterior | Desnivel 3.50 m, 20 contrapasos de 0.175 m, 2 tramos de 10, descanso 1.20 m. Planta de la escalera exterior y rampas 10 % según `exteriores` de N1 (`N1-ESCEXT`, `N1-RAMPA10-A/B`) | 08 C-16; 06 §3.3; `recintos.json` | |
| C-22 | Paso (huella) de escaleras | **0.30 m** (A.010 art. 23.2). No usar 0.28 m | 08 C-22 (default) | |
| C-23 | Ascensor | Cabina 1.50 × 1.40 m (decisión de diseño; el mínimo legal es 1.20 × 1.40 m, A.120 art. 8 b) dentro del hueco de lámina ≈2.02 × 1.88 m (N2 a N4; N1 1.92 × 1.50 m). Puerta 0.90 m (ascensor > 600 kg, A.120 art. 8 e) | 08 C-23; 12 §2.7; 15 §3 | |
| C-24 | Puertas de uso general | Vano de `puertas[].ancho_m` de `recintos.json`; si falta, 1.00 m (A.040 art. 16.1 a exige 1.00 m). Los anchos menores de 1.00 m se listan en el reporte, no se corrigen en silencio | 08 C-24; 15 §9 | |
| C-25 | SS.HH. de N1 | Se modelan los SS.HH. de `recintos.json` tal cual (N1: varones, damas y personas con discapacidad). El déficit de aparatos se reporta, no se resuelve | 08 C-25; 15 §8 | |
| C-27 | Ancho de puerta (ficha distinta a cada lado) | Superada (2026-11-13): el ancho sale de `puertas[].ancho_m` de `recintos.json` (fila «Puertas») | 08 C-27 | |
| Puertas | Posición (`centro_m`) y ancho (`ancho_m`) de `puertas` en `recintos.json`. Si `ancho_m` falta, 1.00 m. Recintos sin puerta visible: se modelan cerrados y se listan en el reporte (no inventar) | 15 §9; 08 P-27 | |
| C-17 | Vestíbulo en doble altura | **No se modela vacío**: las láminas no dibujan vacío en N2 sobre el hall. La discrepancia con la foto del frontis se reporta | 15 §5; 08 C-17 | |
| C-28 | Escala absoluta de las láminas | `factor_escala_correccion` = 1.0 (escala sin calibrar). Se usa 1.0 y se reporta. Si P-02 mide otra escala, cambiar `FACTOR_ESCALA_CORRECCION` en `extraer.py` y regenerar | 08 C-28; 15 §4 | |

**Lectura de esta tabla:** si un dato que necesitás depende de una contradicción (C-) o pendiente (P-) que **no** está aquí y 08 no da "Decisión por defecto", aplicá **BLOQUEAR** (sección 9).

## 2. Qué leer y en qué orden

| Orden | Archivo | Para qué | Secciones clave |
|---|---|---|---|
| 1 | `README.md` | Convenciones, leyenda de confianza, mapa de documentos | Convenciones; Leyenda |
| 2 | `15_distribucion_planos_2024.md` | **Fuente única** de distribución interior (láminas OGIU 2024) | §3 marco; §4 escala; §5 resumen por nivel; §9 ámbitos y puertas |
| 3 | `datos/recintos.json` (schema 2) | Recintos, contornos, puertas, núcleo y `factor_escala_correccion`; lo lee el script de Blender | bloques `marco`, `niveles`, `recintos[]`, `factor_escala_correccion` |
| 4 | `03_geometria_general.md` | **Fuente única** de alturas y NPT (el polígono de 20 vértices queda como contraste) | §5 niveles; §2 (contraste) |
| 5 | `02_programa_arquitectonico.md` | Lista oficial de recintos por nivel y uso 2024 frente a 2021 | §1; §5 |
| 6 | `04_fachadas_materiales_colores.md` | **Fuente única** de colores (hex) | §3–§4; §8 (lo que no se modela) |
| 7 | `10_frontis_detallado.md` | Composición del frontis (alzado S) | §4–§7 |
| 8 | `06_circulacion_vertical_y_accesos.md` | Escaleras, ascensor, accesos | §2–§4 |
| 9 | `08_supuestos_contradicciones_pendientes.md` | Supuestos (A-), contradicciones (C-), pendientes (P-) | Todo |
| 10 | `12_normativa_aplicable.md` | Comprobaciones normativas que el reporte debe repetir | §2 |

**No leer como fuente de datos:** `05` y `11` (propuesta histórica de 2026-11, superada por las láminas de 2024: no usar como fuente de distribución), `07` §5 y el equipamiento (mobiliario: fuera del alcance de este modelo), `09` (checklist de campo vacío), `13` (fuentes web), `referencias_pabellon_una/PLANO_RELATIVO_PABELLON_NUEVO.md` (**superado**: huella 24 × 24 y NPT −1.65 ya no valen).

### 2.0 Datos en JSON (usalos, no transcribas)

La distribución sale de `docs/edificio/datos/`, derivada de las láminas OGIU de junio de 2024 ([15](15_distribucion_planos_2024.md)):

- `recintos.json` (**schema 2**): 86 recintos (SS 6, N1 14, N2 20, N3 19, N4 27).
  - `marco`: marco común `planos_2024` (origen en la esquina SO de la caja del semisótano, +x Este, +y Norte, metros; norte medio 10.4°).
  - `niveles.<SS|N1|N2|N3|N4>`: `contorno` y caja, `espesor_muro_m` (`exterior` / `interior`), `nucleo` (centros de escalera y ascensor), `exteriores` (fuera de la tabla de recintos: acceso, rampas, escalera exterior) y `pendientes` (rampas con pendiente rotulada).
  - `recintos[]`: `codigo`, `nivel`, `npt_m`, `nombre_lamina`, `tipo`, `vertices` (m, antihorario), `area_m2`, `puertas` (`id`, `hacia`, `ancho_m`, `centro_m`), `confianza`, `fuente`.
  - `factor_escala_correccion`: 1.0 (escala sin calibrar; C-28).
- `huella.json`: contorno de cada nivel (`vertices`, área y caja).
- `niveles.json`: NPT y espesores de 03 §5 (solo referencia; `extraer.py` no lo regenera).

El script de Blender define `FACTOR_ESCALA = recintos.json["factor_escala_correccion"]` y lo aplica a todas las coordenadas en planta (`vertices`, `contorno`, `nucleo`, `centro_m` de puertas). No se aplica a alturas ni a NPT.

Reglas:

1. **Antes de modelar** ejecutá `python3 docs/edificio/datos/verificar.py`. Si no sale con código 0, BLOQUEAR.
2. El script de Blender **lee** estos JSON (con `json.load`). No copies coordenadas a mano desde el markdown.
3. Los JSON se regeneran desde `planos_2024`; si dudas de un valor, la fuente es la lámina digitalizada ([15](15_distribucion_planos_2024.md)) y lo reportás.
4. Copiá `fuente` y `confianza` (`nombre`, `geometria`) de cada recinto a las propiedades del objeto (4.5).
5. Puertas: posición (`centro_m`) y ancho (`ancho_m`) de `puertas`, según la fila «Puertas» de la sección 1.

### 2.1 Regla de conflicto

1. Planta (recintos, contornos, puertas, núcleo): **`recintos.json` / 15** (láminas 2024). 05 y 11 son históricos y no se usan como fuente.
2. Alturas y NPT: **03**.
3. Colores: **04** §3–§4. **No uses** la tabla de materiales de 10 §8 (son muestras JPEG con hex contaminados). Si 04 da dos hex para un elemento, usá el primero.
4. Composición vertical del frontis (qué elemento va entre qué cotas): **10**, alineado a la cara sur del contorno de N1 de `recintos.json` (sección 4.3). El offset entre 10 y `planos_2024` no está calibrado: reportalo. Si un elemento de 10 choca con una coordenada en planta, **gana la planta** y reportás la diferencia.
5. Si no hay regla aplicable: **BLOQUEAR**. Nunca promedies dos valores.

### 2.2 Confianza de los datos

Cada dato lleva una etiqueta del README. **Sin etiqueta = *Supuesto*.** Ojo: las alturas que 03, 10 y 11 marcan "Medido en foto" salen de una escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m); tratalas como **inferido**. Nunca escribas `medido_campo`: no hay ninguna medición de campo cargada.

## 3. Entorno

- **Blender:** `/home/jefra/.local/bin/blender`. Versión verificada: **5.4.0 Alpha** (build 2026-10-18). Al inicio de la corrida imprimí `bpy.app.version_string` y `bpy.app.build_hash` en el reporte.
- **Modo:** sólo headless, con código de salida propagado:
  ```
  blender -b --factory-startup --python-exit-code 1 -P modelo_3d/build_pabellon.py -- --fase 1
  ```
- **Sin MCP de Blender** (no está conectado) y sin otras herramientas de modelado.
- **Carpetas:** `modelo_3d/` (scripts) y `modelo_3d/v2/` (salidas). **No existen todavía: crealas.**
- **Modelo previo:** los documentos mencionan `modelo_3d/pabellon_una_puno.blend` (5 niveles). **Ese archivo no está en el proyecto.** No lo busques ni uses sus datos (C-01: no verificable).
- **Prueba de humo (paso 0):** antes de construir, comprobá que `bpy.ops.export_scene.gltf` existe y que podés guardar un `.blend` vacío en `modelo_3d/v2/`. Si falla, BLOQUEAR.

## 4. Estándares

### 4.1 Escena, unidades y ejes

- `scene.unit_settings.system = 'METRIC'`, `scale_length = 1.0`. **1 unidad = 1 m.**
- Z arriba; **+X = Este, +Y = Norte** del marco `planos_2024` (`recintos.json`, `marco`). El norte de la lámina queda ≈10.4° respecto de +Y (`marco.norte_medio_deg`): anotalo en el reporte.
- **Origen (0, 0, 0):** esquina SO de la caja de referencia del semisótano del marco `planos_2024` (`recintos.json`, `marco`; [15](15_distribucion_planos_2024.md), sección 3). **No es el origen de 03**: el polígono de 03 no coincide con este marco (RMS 2.42 m en SS).
- **Cota 0.00** = piso del semisótano = pavimento frente al podio (*Inferido*, C-16; C-21 vigente: 0.00).

### 4.2 Niveles (03 §5.1)

| Nivel | Colección | NPT (m) |
|---|---|---|
| Semisótano | `SS` | 0.00 |
| Nivel 1 | `N1` | +3.50 |
| Nivel 2 | `N2` | +7.00 |
| Nivel 3 | `N3` | +10.50 |
| Nivel 4 | `N4` | +14.00 |
| Azotea | `AZ` | +17.50 |

Entrepiso 3.50 m (A-04). Leé estos valores de 03 §5.1 y comparalos: si difieren, BLOQUEAR.

### 4.3 Conversión del marco de 10 (frontis) al de 03

- **x:** referencia = cara sur del contorno de N1 (`niveles.N1.contorno`). El offset entre 10 y `planos_2024` **no está calibrado**: reportalo y no lo corrijas en silencio (A-27 queda superado).
- **z:** las cotas medidas de 10 (deck 3.75, losas 7.25, 10.6, 13.9, azotea 17.5) se **reemplazan** por los NPT de 4.2. Los elementos de 10 se ajustan a esos NPT conservando su posición relativa dentro del entrepiso.
- **y:** el frontis está en la cara S del contorno de N1. Los elementos que sobresalen (escalera exterior) van según la sección 4.6.

### 4.4 Colecciones y nombres

- Colecciones: `SS`, `N1`, `N2`, `N3`, `N4`, `AZ`, `EXTERIOR` (escalera exterior, rampa, vereda inmediata), `CAMARAS`. Ningún objeto suelto en la colección raíz.
- Nombres: `<NIVEL>_<TIPO>_<ID>`, sólo `[A-Za-z0-9_]`. El `<ID>` es el código del documento cuando existe (p. ej. `N1_Recinto_N1-AULA01` → escribí `N1_Recinto_N1_AULA01`).
  - Ejemplos: `N1_MuroExt_S_01`, `N2_Losa`, `N1_Puerta_N1_AULA01_a`, `EXTERIOR_Escalera_N1_ESCEXT`.

### 4.5 Propiedades personalizadas (obligatorias en cada objeto del edificio)

| Propiedad | Valores | Ejemplo |
|---|---|---|
| `fuente` | `02`, `03`, `04`, `05`, `06`, `08`, `10`, `11`, `12` (uno o varios, separados por coma) | `"05,11"` |
| `confianza` | `oficial`, `medido_imagen`, `inferido`, `supuesto` | `"supuesto"` |
| `ref` | IDs A-/C-/P- y código de recinto que lo justifican | `"A-29,N1-9"` |

`confianza = supuesto` exige `ref` no vacío.

### 4.6 Geometría

| Elemento | Regla | Fuente |
|---|---|---|
| Muros exteriores y de separación | Espesor de `niveles.<nivel>.espesor_muro_m` (`exterior` / `interior`) de `recintos.json`. **No usar 0.20 m fijo.** Recinto = cara interior; contorno = cara exterior | 15 §5; `recintos.json` |
| Muros de la caja de escalera | 0.10 m donde 06 lo indica; *Supuesto* | 06 §3 |
| Losas | Espesor **0.25 m**, cara superior en el NPT | A-05; 03 §5.2 |
| Altura libre general | 2.70 m (rango medido 2.6–2.8) | A-06 |
| Aula Magna | 3.50 m libre es *Supuesto* e **incompatible** con entrepiso 3.50 + losa 0.25 sin rebajar el piso. Modelá altura libre 3.25 m (entrepiso − losa) y reportá la diferencia | A-30; 11 §6.2 |
| Parapeto de azotea | 1.05 m (cota +18.55), *Supuesto* | A-07 |
| Pórtico de la torre izquierda | ≈2.20 m sobre azotea (cota +19.70), *inferido* | 10 D-3; A-07 |
| Equipos de azotea | Cajas de 1.5–2.5 m de alto, posición según 11 §4 / A-28 (versión según C-20) | A-08 |
| Escalera exterior | Planta según `niveles.N1.exteriores` (`N1-ESCEXT`, fuera del contorno). 3.50 m, 20 contrapasos (C-16). Rampas 10 % según `N1-RAMPA10-A` y `N1-RAMPA10-B` | `recintos.json`; 08 C-16 |
| Vacíos en losas | Recortar losas en la caja de escalera y el hueco de ascensor (todos los niveles, según `nucleo`). Otros vacíos solo si una lámina los dibuja; **ninguno se infiere** (C-17) | 15 §5; 08 C-17 |
| Polígonos cóncavos | **Permitidos** (el contorno y varios recintos son cóncavos o en L). Triangulá si hace falta | `recintos.json` |

**Muros con vanos:** construí cada muro como segmentos alrededor de puertas y ventanas (método preferido). Si usás booleanos, aplicalos con solver `EXACT` y corré la validación de malla (6.8) después.

### 4.7 Materiales

- Un material por color de 04 §3–§4. Nombre: `MAT_<ID de 04>_<descripción>`, p. ej. `MAT_S01_Peldanos` (S-01, `#8E9196`).
- Principled BSDF: sólo Base Color (hex de 04, convertido de sRGB a lineal) y Roughness. Sin texturas ni imágenes.
- Elementos sin color en 04: material `MAT_SIN_DATO` gris neutro (`#B0B0B0`) y listarlos en el reporte.

### 4.8 Qué NO se modela

Cables, postes, farolas, personas, vehículos, árboles, edificios vecinos (04 §8), señalética y **mobiliario** (butacas, escritorios, mesas, equipos, estanterías). Nada que no figure en los documentos.

**Alcance prioritario:** la estructura central y la distribución de recintos (aulas, laboratorios, oficinas, Aula Magna, SS.HH., circulación, núcleo y exteriores que dibujan las láminas) con sus muros, puertas y vanos. Cada recinto se modela como un volumen nombrado con su código de `recintos.json`, para que se pueda identificar y medir.

### 4.9 Presupuesto

Límite propio de esta guía (no sale de los documentos): **≤ 500 000 caras** en total. Elementos repetidos (ventanas, paneles del muro cortina) como instancias (linked duplicates o colecciones instanciadas).

## 5. Fases

Cada fase se ejecuta, valida y exporta por separado. No pases a la siguiente con validaciones en rojo.

| Fase | Contenido | Salida |
|---|---|---|
| 1 | Envolvente: polígono extruido por nivel, losas, núcleo, azotea, parapeto, equipos | `v2/fase1_masas.blend` |
| 2 | Fachadas: vanos, muro cortina, piedra, vestíbulo, escalera exterior, garaje | `v2/fase2_fachadas.blend` |
| 3 | **Distribución (prioridad):** tabiques, un volumen por recinto con su código (`recintos.json`), puertas (`puertas`), núcleo y exteriores que dibujan las láminas. Sin mobiliario | `v2/fase3_distribucion.blend` |

Al final de la última fase ejecutada: `v2/pabellon_una_puno_v2.blend` y `v2/pabellon_una_puno_v2.glb` (`bpy.ops.export_scene.gltf(export_format='GLB', export_yup=True, export_apply=True)`; glTF es Y-up, el exportador convierte).

### 5.1 Pasos

1. Prueba de humo (sección 3).
2. Escribí `v2/resumen_entradas.md`: cada constante del script con su valor y `archivo §sección`.
3. Script `modelo_3d/build_pabellon.py` con: constantes (sólo valores de `resumen_entradas.md`), funciones (`muro`, `losa_con_vacios`, `recinto`, `vano`, `material`), una función por fase, y `validar()`.
4. Ejecutá la fase, corré `validar()`, renderizá, exportá.
5. Actualizá `v2/reporte.md`.

## 6. Validaciones (dentro del script)

Una validación fallida ⇒ no exportar, escribir el reporte y salir con código 1.

| # | Qué | Criterio |
|---|---|---|
| 6.0 | Datos | `python3 docs/edificio/datos/verificar.py` sale con código 0 antes de la corrida |
| 6.1 | Contorno | Contorno de cada nivel = `huella.json` (área y vértices) ±0.05 m |
| 6.2 | NPT | Cara superior de cada losa = tabla 4.2 ± 0.01 m |
| 6.3 | Recintos dentro del contorno | Área de cada recinto fuera del contorno de su nivel = 0 m² (tolerancia 0.05) |
| 6.4 | Sin solapes | Intersección entre recintos del mismo nivel = 0 m² (tolerancia 0.05) |
| 6.5 | Áreas | Cada recinto = `area_lamina_m2` de `recintos.json` ±0.05 m² |
| 6.6 | Programa | Los 86 recintos de `recintos.json` presentes (SS 6, N1 14, N2 20, N3 19, N4 27; total 86), cada uno con su código en el nombre del objeto; sin recintos extra |
| 6.7 | Decisiones | Escalera 20 × 0.175 m y paso 0.30; cabina 1.50 × 1.40; puertas según `ancho_m` (1.00 m si falta; sección 1) |
| 6.8 | Malla | Cada objeto sólido: manifold (toda arista con 2 caras), normales hacia afuera, sin caras de área 0, transformaciones aplicadas |
| 6.9 | Nomenclatura | Nombres (4.4), propiedades (4.5), colecciones sin objetos sueltos |
| 6.10 | Presupuesto | ≤ 500 000 caras |

**Reportes (no fallan la corrida):** puertas con `ancho_m` < 1.00 m (C-24); recintos sin puerta, modelados cerrados (P-27); diferencia del garaje foto/planta (C-07); umbral del garaje (C-21); P-17; déficit de SS.HH. (C-25); Aula Magna 3.25 vs 3.50 m; offset del frontis (10) frente a `planos_2024`; vacío de N2 frente a la foto (C-17); escala sin calibrar (C-28, factor 1.0).

## 7. Render de control

- Cámaras en `CAMARAS`: `CAM_S` (frontis, desde ≈ (12, −25, 6) mirando al N), `CAM_NE`, `CAM_O`, `CAM_AEREA` (cenital ortográfica).
- Motor Workbench o EEVEE, 1600 × 1000 px, PNG en `v2/render/<fase>_<camara>.png`.
- En `reporte.md`, describí la comparación cualitativa de `CAM_S` con `referencias_pabellon_una/gob1.jpg` (presencia y orden de: escalera de dos tramos, panel de piedra, muro cortina azul, volumen blanco, garaje a la derecha). Es evidencia visual, no criterio de aprobación.

## 8. Reporte `v2/reporte.md`

En este orden:

1. **Estado:** `APROBADO`, `CON ERRORES` o `BLOQUEADO`; fase; versión y hash de Blender; objetos y caras.
2. **Decisiones usadas:** tabla de la sección 1 con overrides, si hubo.
3. **Validaciones:** tabla 6.1–6.10 con valor medido y resultado.
4. **Reportes:** lista de la sección 6.
5. **Supuestos en el modelo:** IDs de `ref` presentes y cuántos objetos tienen `confianza = supuesto`.
6. **Bloqueos:** dato que falta, dónde se buscó, qué decisión necesita.
7. **Comandos ejecutados**, tal cual.

## 9. Protocolo BLOQUEAR

Cuando un dato necesario falta, dos fuentes chocan sin regla (2.1), o una decisión no está en la sección 1:

1. No inventes ni promedies.
2. Escribí `v2/reporte.md` con estado `BLOQUEADO` y la sección 6 del reporte completa.
3. No exportes la fase en curso.
4. Terminá con `sys.exit(1)`.
5. En tu respuesta final al usuario, citá el bloqueo y la decisión que necesitás.

## 10. Prohibiciones

- Inventar medidas, áreas, alturas, colores o recintos.
- Subir la etiqueta de confianza de un dato.
- Usar datos del Pab. Antiguo, de FINESI, del `PLANO_RELATIVO` superado o del `.blend` previo.
- Modificar archivos de `docs/` o de `referencias_pabellon_una/`.
- Usar MCP u otra herramienta de modelado.
- Hacer commits o push.

## Cambios de la v4 (2026-11-13)

- **Distribución desde las láminas OGIU 2024** ([15](15_distribucion_planos_2024.md)): fuente única de planta; `datos/recintos.json` schema 2 (86 recintos). 05 y 11 quedan como históricos.
- **Sección 1:** C-07, C-16, C-17, C-18, C-20, C-21, C-23, C-24, C-25, C-27 y P-17 actualizadas; C-26 y P-24 retiradas; filas «Puertas» y C-28 añadidas.
- **Secciones 2 y 2.1:** orden de lectura con 15 y `recintos.json`; 05 y 11 como «no leer como fuente»; regla de planta y de frontis (offset de 10 frente a `planos_2024` no calibrado).
- **4.1, 4.3, 4.4, 4.6 y 4.8:** marco `planos_2024` y norte de 10.4°; espesores por nivel (`espesor_muro_m`); nombres con códigos de schema 2; vacíos solo si la lámina los dibuja.
- **Sección 6:** contorno = `huella.json` ±0.05 m; `verificar.py` con código 0; conteo de 86 recintos; áreas de `area_lamina_m2`.

## Cambios de la v3 (2026-11-13)

- Datos en `docs/edificio/datos/` (JSON + `verificar.py`): el script de Blender lee los JSON; `verificar.py` debe pasar antes de modelar (2.0, 6.0).
- Mobiliario fuera de alcance; la fase 3 es la distribución (prioridad).
- Nuevas decisiones vigentes: C-26, C-27, P-24.

## Cambios respecto de la v1

- Muro exterior 0.25 → **0.20 m** (A-29); 0.25 m es la losa (A-05).
- Cabina: separado el mínimo legal (1.20 × 1.40, art. 8 b) de la decisión de diseño (1.50 × 1.40) y de la puerta por capacidad (art. 8 e).
- Decisiones: de 3 "pendientes" a una tabla de valores vigentes con fuente (C-07, C-16 a C-25, P-17).
- Agregados: paso 0.30 m, ubicación de la escalera exterior, conversión del marco de 10, regla de colores (04, no 10 §8), polígonos cóncavos permitidos, vacíos en losas, método de vanos, fases, validaciones de huella/solapes/malla, render de control, protocolo headless con código de salida.
- Aclarado: el `.blend` previo no existe en el proyecto; el `PLANO_RELATIVO` está superado; confusión posible con FINESI.
