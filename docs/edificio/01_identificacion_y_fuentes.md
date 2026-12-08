# 01 · Identificación, costos, plazos y fuentes

> **Resumen:** edificio nuevo de la EPIS (Pab. Nuevo) de la UNA Puno, de **4 niveles + semisótano**, ejecutado como "Mejoramiento y Ampliación de los Servicios Educativos e Investigación de la E.P. de Ingeniería de Sistemas de la UNA". Presupuesto aprobado al 01/09/2021 (**S/ 4,862,142.26**); sin liquidación de obra publicada. Inauguración reportada en abril de 2021 (nota de gob.pe del 28/04/2021; el acto en sí no está fechado). Que la nota corresponda a este edificio es **Inferido**: la nota no nombra "Pab. Nuevo".

## 1. Identidad del edificio

| Campo | Valor | Confianza | Fuente |
|---|---|---|---|
| Nombre en Google Maps | "E.P. Ingeniería de Sistemas UNAP (Pab. Nuevo)" | Oficial (nombre en Maps) | Google Maps (captura en `maps_pab_nuevo.png`) |
| Institución | Universidad Nacional del Altiplano (UNA), Puno | Oficial | gob.pe |
| Unidad académica | Escuela Profesional de Ingeniería de Sistemas (EPIS) | Oficial | gob.pe; actas |
| Ubicación | Ciudad Universitaria, Puno, Perú | Oficial | Google Maps |
| Coordenadas (punto de Maps) | -15.8233014, -70.0177974 | Inferido (marcador de Maps, no un levantamiento) | Google Maps |
| Edificio vecino y confusión posible | Pab. Antiguo de Sistemas: -15.8237493, -70.0176857 (≈50 m al sur, ladrillo rojo con balcones) | Inferido (coordenadas de Maps) | Google Maps |
| Vecino E/NE | Ciencias Contables (techos de teja naranja) | Medido en foto (vista satelital) | `sat_nuevo_z20.png`, `sat_z21.png` |
| Tipo de uso | Aulas, laboratorios, oficinas académicas, sala de conferencias (Aula Magna), depósitos, estacionamiento | Oficial | gob.pe |

### 1.1 Códigos de proyecto

| Código | Valor | Uso | Fuente | Confianza |
|---|---|---|---|---|
| CUI | **2342950** | Identificador de inversión pública | Actas CU 21/03/2025; adicionales de obra | Oficial |
| SNIP | **381650** | Código del proyecto (sistema anterior) | Acta CU 05/10/2018 | Oficial |
| Nombre de la obra | "Mejoramiento y Ampliación de los Servicios Educativos e Investigación de la E.P. de Ingeniería de Sistemas de la UNA" | Denominación oficial de la inversión | Placa de obra visible en el lobby (`campus_1.webp`, legible en parte) y `PLANO_RELATIVO_PABELLON_NUEVO.md` | Oficial (nombre) / Medido en foto (lectura de placa) |
| Componente | Componente N°01 (construcción); componente de capacitación (liquidado en 2025) | Estructura de la inversión | Actas CU 15/11/2019 y 21/03/2025 | Oficial |

### 1.2 Responsables que aparecen en la fuente

| Cargo | Nombre | Confianza | Fuente |
|---|---|---|---|
| Rector | Dr. Héctor Edy Calumani Blanco (acta CU 05/10/2018) | Oficial | gob.pe (inauguración presidida por el Rector) |
| Responsable de la inauguración | Rector Dr. Héctor Edy Calumani Blanco | Oficial | gob.pe |
| Oficina ejecutora | Oficina de Ejecución de Inversiones (UNA) | Oficial | gob.pe |

> Los nombres de otros funcionarios que aparecen en la placa de la foto no se transcriben porque la lectura es parcial y no es necesaria para el modelado.

## 2. Costos

| Concepto | Monto (S/) | Confianza | Fuente |
|---|---|---|---|
| Expediente Técnico Modificado (componente construcción), según acta | 4,726,735.26 | Oficial | Acta CU Extraordinario 05/10/2018 |
| Adicional por COVID (listado de adicionales) | 135,407.00 | Oficial | Adicionales de obra 2019–2021 |
| **Total de la obra con adicional COVID** (cálculo) | **4,862,142.26** | Oficial (suma verificada) | 4,726,735.26 + 135,407.00 |
| Porcentaje del adicional sobre el expediente (cálculo) | 2.86 % | Oficial (cálculo) | 135,407.00 / 4,726,735.26 × 100 |
| Inversión citada por gob.pe | "supera los 4 millones 862 mil soles" | Oficial | gob.pe, 28/04/2021 |

**Verificación de la suma:**

```
4,726,735.26 + 135,407.00 = 4,862,142.26
135,407.00 / 4,726,735.26 = 0.028645 ≈ 2.86 %
```

La cifra de gob.pe es consistente con el total calculado.

## 3. Plazos y cronología

| Fecha | Hecho | Detalle | Confianza | Fuente |
|---|---|---|---|---|
| 05/10/2018 | Sesión extraordinaria del Consejo Universitario | Aprobación del Expediente Técnico Modificado, S/ 4'726,735.26, **390 días calendario** de ejecución | Oficial | Acta CU 05/10/2018 |
| 01/09/2019 – 23/09/2019 | Paralización | **23 días** de paralización (01 al 23 de setiembre de 2019) | Oficial | Acta CU 15/11/2019 |
| 15/11/2019 | Sesión extraordinaria del Consejo Universitario | **Ampliación de Plazo N°01** del Componente N°01 "SUFICIENTE NÚMERO DE AMBIENTES FÍSICOS PARA DESARROLLO DE ASIGNATURAS TEÓRICO – PRÁCTICAS": **190 días** | Oficial | Acta CU 15/11/2019 |
| 2019 – 2021 | Adicionales de obra | Fila de CUI 2342950: 4,726,735.26 + adicional COVID S/ 135,407.00 = 4,862,142.26 | Oficial | Adicionales de obra 2019–2021 (PDF de transparencia) |
| 28/04/2021 | Nota de gob.pe sobre la infraestructura | "Ingeniería de Sistemas ya cuenta con moderna infraestructura"; inauguración presidida por el Rector. **La fecha es la de publicación de la nota, no necesariamente la del acto.** La nota no nombra "Pab. Nuevo": vincularla con este edificio es Inferido | Oficial (nota); Inferido (vínculo con el edificio) | gob.pe |
| 01/09/2021 | Estado registrado en el listado de adicionales | "EN EJECUCION" (modalidad: administración directa, **probable**: la nota gob.pe dice "ejecutada por la oficina Ejecución de Inversiones" y la tabla dice "ADMINISTRACION DIRECTA"; tabla desordenada) | Oficial (estado del listado) | Adicionales de obra 2019–2021. **Conflicto con la inauguración de abril de 2021; ver 08** |
| 21/03/2025 | Acta de liquidación técnico-financiera de oficio | Componente de capacitación, CUI N°2342950 | Oficial | Acta CU 21/03/2025 |

**Plazo total documentado (cálculo):**

```
Plazo base            390 días calendario
Ampliación N°01       190 días calendario
Total aprobado        580 días calendario (cálculo)
Paralización          23 días (dato del acta; no se sabe si ya está incluido en la ampliación)
```

> No se conoce la fecha de inicio de obra. Por eso no se puede verificar la fecha exacta de término a partir de los días. Ver [08](08_supuestos_contradicciones_pendientes.md).

## 4. Fuentes

Todas las fuentes se consultaron como referencia documental de la carpeta. Las citas textuales son las que se registraron en la nota de trabajo; cuando una cita no fue verificada palabra por palabra en esta sesión, se indica.

| # | Fuente | URL | Tipo | Cita breve | Confianza | Qué aporta |
|---|---|---|---|---|---|---|
| F1 | Nota de gob.pe, 28/04/2021 | https://www.gob.pe/institucion/unap/noticias/490599-ingenieria-de-sistemas-ya-cuenta-con-moderna-infraestructura | Oficial (institucional) | "un edificio de 4 niveles y un semisótano"; "supera los 4 millones 862 mil soles" | Oficial | Niveles, inversión, inauguración, lista de ambientes por piso |
| F2 | Acta CU Extraordinario 05/10/2018 | https://transparencia.unap.edu.pe/documentos/CU_EXTRAORDINARIO_05_10_2018.pdf | Oficial (acta) | Expediente Técnico Modificado (Componente Construcción), SNIP N°381650, S/.4'726,735.26, 390 días calendarios | Oficial | Costo base, SNIP, plazo base |
| F3 | Acta CU Extraordinario 15/11/2019 | https://transparencia.unap.edu.pe/documentos/EXTRAORDINARIO%2015-11-2019.pdf | Oficial (acta) | Paralización 23 días (01–23 set 2019); Ampliación de Plazo N°01 del Componente N°01 "SUFICIENTE NÚMERO DE AMBIENTES FÍSICOS PARA DESARROLLO DE ASIGNATURAS TEÓRICO – PRACTICAS", 190 días | Oficial | Paralización y ampliación |
| F4 | Acta C.U.O. 21/03/2025 | https://transparencia.unap.edu.pe/web/wp-content/uploads/2025/11/ACTA-C.U.O.-21-03-2025.pdf | Oficial (acta) | Liquidación técnica-financiera de oficio; componente de capacitación; CUI N°2342950 | Oficial | Cierre administrativo, CUI |
| F5 | Adicionales de obra 2019–2021 | https://transparencia.unap.edu.pe/documentos/ADICIONALES%20DE%20OBRAS%202019%20-2021.pdf | Oficial (listado) | Fila CUI 2342950: 4,726,735.26; adicional COVID S/ 135,407.00 (2.86 %); total 4,862,142.26; "EN EJECUCION" al 01/09/2021 (modalidad no confirmada) | Oficial (montos y estado) | Suma total, estado al 2021 |
| F6 | Google Maps | (captura local) `maps_pab_nuevo.png`, `sat_*.png` | Mapa | Nombre "E.P. Ingeniería de Sistemas UNAP (Pab. Nuevo)" en -15.8233014, -70.0177974 | Inferido | Ubicación, vecinos, forma aproximada |
| F7 | Fotografías de obra e inauguración (locales) | `referencias_pabellon_una/fb_*.jpg`, `gob1.jpg`, `lobby_left.jpg`, `campus_1.webp` | Fotografía | Ver 04 y 07 | Medido en foto | Fachadas, materiales, lobby |
| F8 | Modelo previo de bloqueo 3D (local) | `modelo_3d/pabellon_una_puno.blend` / `.fbx` (archivo no presente en el proyecto; datos tomados de una nota de trabajo; no verificable) | Modelo previo | Descrito en la nota de trabajo: 5 pisos + semisótano, ~28 x 31 m, 17.3 m a la azotea, contrapaso 0.175 m | Sin verificar: la carpeta fue eliminada por el usuario | Solo como conflicto; no se puede abrir ni comprobar |

**Notas sobre las fuentes:**

- F1 a F5 se revisaron en la sesión de reconciliación (búsqueda y lectura de fuentes). Las citas y niveles de corroboración están en [13](13_fuentes_web_corroboradas.md).
- La modalidad "administración directa" es **probable** (nota gob.pe: "ejecutada por la oficina Ejecución de Inversiones"; tabla de adicionales: "ADMINISTRACION DIRECTA"), no confirmada: la tabla está desordenada.
- Antes de citar cualquier fuente en un documento formal, verificar el texto en la URL original.
- F6 da coordenadas, no medidas. No sirve para dimensionar el edificio con precisión.

## 5. Fuentes descartadas

| Fuente | Motivo de descarte |
|---|---|
| Polígono de OpenStreetMap (curvo, ~50 x 48 m) | No coincide con la imagen satelital del edificio (ver `map_vector.png`, `context_osm.png`). Se usa solo como referencia visual, no como geometría. |
| Tabla de m2 de `sistemas.unap.edu.pe/infraestructura` | Página no disponible (HTTP 404); contenido no atribuible al pabellón. El fragmento indexado lista gabinetes de maquinaria minera, topografía y preparación de muestras: no corresponde al programa de este pabellón. Ver [13](13_fuentes_web_corroboradas.md), sección 6. |
| Ficha "FINESI (Pab. Nuevo)" | Corresponde a la Facultad de Ingeniería Estadística e Informática; es otro edificio. **Advertencia:** en Google Maps hay dos entradas "(Pab. Nuevo)": EPIS (−15.823301, −70.017797) y FINESI (−15.823626, −70.017381), a ≈40 m. "Pab. Nuevo" no identifica el edificio por sí solo. Las coordenadas de EPIS son de fuente secundaria (índice derivado de Maps). |
| Boletín de enero de 2021 | Corresponde al pabellón de Sociología. |
| Edificio "Pab. Antiguo de Sistemas" (ladrillo rojo con balcones) | Es otro pabellón, ~50 m al sur. Ningún dato de este edificio se usa aquí. |
| Pabellones de Ingeniería Civil, Ingeniería Electrónica, Ingeniería Geológica y Metalurgia, Biblioteca Central, Oficina de Tecnología Informática | Otros edificios del campus; no se usan. |

## 6. Búsquedas sin resultado

Según la nota de trabajo, no hay en fuentes públicas (actas, transparencia, repositorio de tesis, Invierte.pe, Infobras, SEACE, videos):

- planos, plantas ni cortes del pabellón;
- números de aula ni nombres de ambientes con código;
- áreas en m2 oficiales;
- aforos oficiales;
- alturas oficiales.

Por eso, toda medida geométrica del resto de la carpeta es **Medido en foto** o **Supuesto**.

## Checklist

- [ ] Las cifras de costo y plazo se cotejaron con las actas.
- [ ] Se sabe que el polígono de OSM y la tabla de m2 **no** se usan.
- [ ] La fecha de inicio de obra está pendiente (ver 08).
- [ ] El estado "en ejecución" de 2021 está marcado como contradicción (ver 08).

## Siguiente paso

Revisar la geometría en [03_geometria_general.md](03_geometria_general.md) y las contradicciones en [08_supuestos_contradicciones_pendientes.md](08_supuestos_contradicciones_pendientes.md).
