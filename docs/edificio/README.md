# Pabellón Nuevo — EPIS, UNA Puno: recopilación de datos para modelado 3D

Esta carpeta reúne **todos los datos conocidos** del nuevo pabellón de la Escuela Profesional de Ingeniería de Sistemas (EPIS) de la Universidad Nacional del Altiplano (UNA), Ciudad Universitaria de Puno, Perú. Su objetivo es servir de base para modelar el edificio en Blender más adelante.

> **Alcance de esta carpeta:** solo compilación y documentación. No contiene archivos de Blender, scripts ni modelos.
>
> **Última reconciliación:** 2026-11-13. Distribución interior desde las láminas OGIU 2024 ([15](15_distribucion_planos_2024.md)); 05 y 11 quedan históricos. Geometría de [03](03_geometria_general.md) sobre el polígono de 20 vértices (419.63 m²); medición procesada en imagen como alternativa (≈387 m²); rectángulo superado retirado; C-20 investigado por imagen: favorece y = N + 16.1 (±0.5 m); el núcleo no se desplaza (decisión P-05). Nueva normativa en [12](12_normativa_aplicable.md), con comprobación de aforos, escaleras, puertas, ascensor y evacuación; nuevos C-21 a C-25 y P-17 a P-23 en [08](08_supuestos_contradicciones_pendientes.md). Sistema de niveles sin cambio desde 2026-11-12: 0.00 = piso del semisótano (nivel de calle), N1 +3.50, azotea +17.50; propuestas D-1 a D-13 aplicadas (ver [08](08_supuestos_contradicciones_pendientes.md), historial).

## Ruta rápida

1. Leer esta página (convenciones y leyenda de confianza).
2. Ver [15_distribucion_planos_2024.md](15_distribucion_planos_2024.md): distribución interior y coordenadas de recintos desde las láminas OGIU de junio de 2024 (datos en [datos/recintos.json](datos/recintos.json), schema 2). Es la **fuente única** de distribución interior.
3. Ver [03_geometria_general.md](03_geometria_general.md): alturas y NPT. Es la **fuente única** de alturas. Su polígono de 20 vértices queda como contraste.
4. [05_plantas_por_nivel.md](05_plantas_por_nivel.md) y [11_distribucion_interior.md](11_distribucion_interior.md) quedan **históricos**: no usarlos como fuente de distribución.
5. Revisar [08_supuestos_contradicciones_pendientes.md](08_supuestos_contradicciones_pendientes.md) antes de modelar: hay contradicciones que afectan la geometría.
6. Para resolver lo pendiente en sitio o con la universidad, usar [09_checklist_levantamiento.md](09_checklist_levantamiento.md).

## Resumen de lo que se sabe

| Tema | Estado | Dato principal | Confianza |
|---|---|---|---|
| Número de niveles | Confirmado por fuente oficial | 4 niveles + semisótano | Oficial |
| Nombre y ubicación | Confirmado (identidad del edificio: Inferido) | EPIS, Pab. Nuevo, coordenadas aproximadas -15.8233014, -70.0177974. La nota de gob.pe 490599 no nombra "Pab. Nuevo"; en Maps hay dos entradas "(Pab. Nuevo)" a ≈40 m (EPIS y FINESI, ver [01](01_identificacion_y_fuentes.md) §5) | Oficial (nombre) / Inferido (punto en Maps; vínculo con la nota) |
| Inversión | Presupuesto aprobado al 01/09/2021 | S/ 4,862,142.26 (con adicional COVID); sin liquidación de obra publicada | Oficial |
| Planos y medidas oficiales | **No públicos** | Ninguna medida de m2, altura o plano público | — |
| Geometría (huella, alturas) | Estimada desde fotos y satélite | Huella de referencia 419.6 m2 (polígono); medición procesada ≈387 m2 (alternativa); N1 +3.50, azotea +17.50 (0.00 = nivel de calle) | Medido en foto / Medido en imagen / Supuesto |
| Recintos y coordenadas | Láminas OGIU 2024: nombres y aforos Oficial; geometría Medido en imagen, escala no calibrada | 86 recintos en [15](15_distribucion_planos_2024.md) y [datos/recintos.json](datos/recintos.json) (schema 2); 05 y 11 históricos | Oficial (nombres, aforos) / Medido en imagen (geometría) |
| Fachadas y materiales | Observados en fotos | Muro cortina azul, piedra con piezas oscuras, volúmenes blancos | Medido en foto |
| Normativa peruana | Verificada en parte; faltan textos y valores | RNE A.040, A.010 y A.120; MINEDU (CBC IV, RVM 010-2022). Sin norma universitaria de m²/estudiante | Oficial / Copia secundaria / No verificado |

## Convenciones

| Concepto | Convención |
|---|---|
| Unidades | Metros (m). Áreas en m2. Volúmenes en m3. Ángulos en grados. |
| Origen (0, 0) | Esquina **suroeste** de la caja envolvente del polígono de 20 vértices ([03](03_geometria_general.md), sección 1). |
| Ejes | **x** hacia el **Este**, **y** hacia el **Norte**, **z** hacia arriba. |
| Orientación | Norte arriba en las imágenes de Google Maps. Se asume que el norte geográfico coincide con el eje +y. **Supuesto** hasta medir con brújula o sol. |
| Cota de referencia (NPT 0.00) | **Inferido:** 0.00 = piso del semisótano = nivel de calle (pavimento frente al podio). Decisión C-16; pendiente de nivel láser. |
| NPT | Nivel de piso terminado, en metros respecto a la cota de referencia. |
| Escala de Blender | 1 unidad de Blender = 1 m. |
| Nombres de niveles | Semisótano, Nivel 1, Nivel 2, Nivel 3, Nivel 4, Azotea. Igual que la fuente oficial. |
| Nombres de fachadas | Frente (S, hacia la calle), Lateral O, Posterior N, Lateral E. **Orientación inferida**; ver 04. |
| Decimales | Punto decimal. Ejemplo: 4,726,735.26 se escribe como en la fuente (separador de miles con coma, decimales con punto). |

## Leyenda de confianza

Cada valor numérico lleva una de estas etiquetas. Si un dato no tiene etiqueta, se considera **Supuesto**.

| Etiqueta | Significado | Ejemplos de uso |
|---|---|---|
| **Oficial** | Viene de una fuente institucional o documento público (gob.pe, actas, transparencia UNAP). | Número de niveles, inversión, CUI, SNIP, plazos. |
| **Medido en foto** | Se obtuvo de una imagen de esta carpeta, con método descrito. No es una medición de campo. | Altura de entrepiso de 3.3 a 3.6 m, contrapasos de la escalera exterior. |
| **Inferido** | Se deduce de fuentes o fotos sin medición directa. El razonamiento está explícito. | Frente orientado al sur; ubicación del Aula Magna en el Nivel 1. |
| **Medido en campo** | Medida tomada en sitio con instrumento, en el levantamiento de [09](09_checklist_levantamiento.md). Se usa solo en las tablas de campo y reemplaza a los valores anteriores. Esta etiqueta se añade a las cuatro de la compilación. | Valores anotados en la planilla de campo. |
| **Supuesto** | Propuesta de modelado o valor de referencia. **Debe reemplazarse por medición o planos oficiales.** | Ubicación de cada recinto, NPT del semisótano, grilla estructural. |

Confianza adicional en texto cuando el método lo requiere: *alta*, *media*, *baja-media*, *baja*.

> **Nota sobre las alturas "Medido en foto":** las alturas de entrepiso, de losas y de niveles salen de una escala de **52 px/m** calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m). Por eso equivalen a **Inferido**, aunque la etiqueta diga "Medido en foto". No son mediciones de campo.

## Cómo se relacionan los documentos

```
01 Identificación y fuentes ──► Qué se sabe y de dónde viene
          │
          ▼
02 Programa arquitectónico ──► Qué recintos hay en cada nivel (lista oficial + fichas)
          │
          ▼
03 Geometría general ◄──────── FUENTE ÚNICA de alturas y NPT
          │
          ▼
15 Distribución desde las láminas 2024 ◄── FUENTE ÚNICA de distribución y coordenadas de recintos (05 y 11: históricos)
          │
          ├──► 04 Fachadas, materiales y colores
          ├──► 06 Circulación vertical y accesos
          └──► 07 Interiores, acabados y señalética
                    │
                    ▼
08 Supuestos, contradicciones y pendientes  (leer antes de modelar)
          │
          ▼
09 Checklist de levantamiento y solicitud de planos
```

| Documento | Contenido | Fuente única de |
|---|---|---|
| [01_identificacion_y_fuentes.md](01_identificacion_y_fuentes.md) | Identidad, costos, plazos, fuentes con URL y descartadas | Datos administrativos |
| [02_programa_arquitectonico.md](02_programa_arquitectonico.md) | Lista oficial por nivel y fichas por recinto | Lista de recintos y capacidades |
| [03_geometria_general.md](03_geometria_general.md) | Caja envolvente, polígono (contraste), área, niveles, alturas | **Alturas y NPT** (la planta: [15](15_distribucion_planos_2024.md)) |
| [04_fachadas_materiales_colores.md](04_fachadas_materiales_colores.md) | Elementos de cada fachada con color aproximado | Materiales y colores exteriores |
| [05_plantas_por_nivel.md](05_plantas_por_nivel.md) | Planos ASCII y tabla de coordenadas por nivel (propuesta 2026-11) | **HISTÓRICO**: superado por [15](15_distribucion_planos_2024.md) |
| [06_circulacion_vertical_y_accesos.md](06_circulacion_vertical_y_accesos.md) | Escaleras, ascensor, ductos, accesos, accesibilidad | Circulación |
| [07_interiores_acabados_senaletica.md](07_interiores_acabados_senaletica.md) | Cielorrasos, pisos, muros, señalética, lobby, mobiliario | Acabados interiores |
| [08_supuestos_contradicciones_pendientes.md](08_supuestos_contradicciones_pendientes.md) | Supuestos, contradicciones y preguntas abiertas | Pendientes |
| [09_checklist_levantamiento.md](09_checklist_levantamiento.md) | Checklist de sitio con tablas en blanco y plantilla de solicitud | Levantamiento |
| [10_frontis_detallado.md](10_frontis_detallado.md) | Frontis detallado para modelado en Blender: inventario, escalera, muro cortina, piedra en "7", colores y medidas con incertidumbre | Frontis (fachada principal) |
| [11_distribucion_interior.md](11_distribucion_interior.md) | Distribución interior ajustada a la huella real: recintos por nivel, vértices, áreas, puertas, ventanas, acabados, mobiliario, aforo y análisis del vestíbulo a partir de fotos | **HISTÓRICO** (propuesta 2026-11; superada por [15](15_distribucion_planos_2024.md)). Interior (ambientes) |
| [12_normativa_aplicable.md](12_normativa_aplicable.md) | Normas peruanas por tema con cita, fuente y estado de verificación, y su comprobación contra el diseño (aforo, SS.HH., alturas, escaleras, puertas, ascensor, estacionamiento) | Normativa y cumplimiento |
| [13_fuentes_web_corroboradas.md](13_fuentes_web_corroboradas.md) | Fuentes web con nivel de corroboración (T1–T4), normativa verificada (§8) y búsqueda de evidencia de distribución interior (§9) | Fuentes |
| [14_guia_modelado_3d.md](14_guia_modelado_3d.md) | Guía/prompt para modelar el edificio en Blender (headless, bpy): decisiones vigentes, estándares, fases, validaciones y protocolo de bloqueo | Instrucciones de modelado |
| [15_distribucion_planos_2024.md](15_distribucion_planos_2024.md) | Distribución interior desde las láminas OGIU de junio de 2024: 86 recintos, marco `planos_2024`, escala, núcleo, puertas y uso 2024 | **Distribución interior y coordenadas de recintos** (fuente única) |
| [datos/](datos/README.md) | Contornos por nivel, niveles y 86 recintos en JSON (schema 2, derivados de las láminas 2024; [15](15_distribucion_planos_2024.md)) y `verificar.py` (áreas, contornos, solapes, núcleo, conteos; código 0 = pasa) | Datos para el modelador |

## Fuera de alcance

- No se incluyen modelos, texturas, scripts ni archivos de Blender.
- El archivo `modelo_3d/pabellon_una_puno.blend` (y su `.fbx`) es un **modelo previo** con 5 niveles + semisótano (archivo no presente en el proyecto; datos tomados de una nota de trabajo; no verificable). Conflicta con la fuente oficial. Se menciona en [08](08_supuestos_contradicciones_pendientes.md) y no se usa como fuente de datos. No se modificó.
- No se incluyen datos de otros edificios (Pab. Antiguo de Sistemas, Ing. Civil, FINESI, Sociología, etc.).

## Estado

Documentación de **compilación**. Ninguna cifra de geometría es oficial: la geometría es estimada a partir de fotos y de imágenes satelitales.

**Normativa:** verificada en [13](13_fuentes_web_corroboradas.md), sección 8 (2026-11-13). El RNE A.040 se verificó con copia secundaria, porque su PDF oficial es escaneado.

Desde 2026-11-13 la distribución interior es la de las láminas OGIU de junio de 2024 ([15](15_distribucion_planos_2024.md)); [05](05_plantas_por_nivel.md) y [11](11_distribucion_interior.md) quedan como propuestas históricas. Son oficiales los nombres y aforos de lámina; la geometría es Medido en imagen y la escala no está calibrada (factor 1.0; C-28). Antes de modelar con precisión, completar el checklist de [09](09_checklist_levantamiento.md). La revisión normativa ([12](12_normativa_aplicable.md)) deja cinco incumplimientos o dudas de diseño que requieren decisión antes de modelar: segunda escalera (P-17), paso de escalera (C-22), cabina de ascensor (C-23), puertas de 0.80 y 0.90 m (C-24) y SS.HH. de N1 en hora pico (C-25).
