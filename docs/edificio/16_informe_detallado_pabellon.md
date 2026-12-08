# 16 · Informe detallado del nuevo pabellón de la EPIS (UNA Puno)

> **Resumen:** edificio de 4 niveles y un semisótano, de la Escuela Profesional de Ingeniería de Sistemas (EPIS) de la Universidad Nacional del Altiplano, Ciudad Universitaria de Puno. Inversión aprobada de S/ 4,862,142.26. Los datos oficiales son el programa por nivel, el costo, los códigos de obra y los plazos. La geometría, la distribución interior y los accesos son estimaciones a partir de fotos, imágenes satelitales y láminas de 2024. Hay contradicciones abiertas entre documentos que afectan el modelado.

Este informe consolida la documentación de [docs/edificio/](README.md). Cuando un dato cambia entre documentos, se indica la fuente que manda. Las etiquetas de confianza siguen la [leyenda de 01](README.md#leyenda-de-confianza): **Oficial**, **Medido en foto**, **Inferido**, **Supuesto**.

## 1. Identidad

| Campo | Valor | Confianza |
|---|---|---|
| Nombre | Escuela Profesional de Ingeniería de Sistemas (EPIS), Pabellón Nuevo | Oficial (nombre en Maps) |
| Institución | Universidad Nacional del Altiplano (UNA), Puno | Oficial |
| Ubicación | Ciudad Universitaria, Puno, Perú | Oficial |
| Coordenadas (punto de Maps) | -15.8233014, -70.0177974 | Inferido |
| Nombre de la obra | "Mejoramiento y Ampliación de los Servicios Educativos e Investigación de la E.P. de Ingeniería de Sistemas de la UNA" | Oficial (acta; placa legible en parte) |
| CUI / SNIP | 2342950 / 381650 | Oficial |
| Vecinos | Pab. Antiguo de Sistemas, ~50 m al sur (ladrillo rojo con balcones); Ciencias Contables al E/NE | Inferido / Medido en foto |

Fuente: [01_identificacion_y_fuentes.md](01_identificacion_y_fuentes.md), §1.

**Advertencia:** en Google Maps hay dos entradas "(Pab. Nuevo)": EPIS y FINESI, a ≈40 m. "Pab. Nuevo" no identifica el edificio por sí solo. La nota de gob.pe que menciona la infraestructura no nombra el pabellón, así que el vínculo es Inferido.

## 2. Programa oficial por nivel

Texto oficial de la nota de gob.pe del 28/04/2021 (**Oficial**), transcrito en [02_programa_arquitectonico.md](02_programa_arquitectonico.md), §1:

| Nivel | Ambientes oficiales |
|---|---|
| Semisótano | Playa de estacionamiento, depósito, ducto de ascensor, escaleras |
| Nivel 1 | 2 aulas, SS.HH., sala de conferencias con control de sonido y video |
| Nivel 2 | Sala de trabajo de estudiantes, laboratorio de inteligencia artificial, laboratorio de sistemas informáticos (data center), oficina de Acreditación, SS.HH., depósito |
| Nivel 3 | Sala de estudiantes, laboratorio de automatización y control, laboratorio de telecomunicaciones y seguridad de datos, oficina de Tutoría, SS.HH., terraza |
| Nivel 4 | Dirección de Estudios, Dirección de Departamento, Secretaría, Coordinación de Investigación, sala de docentes, depósito, terraza, cubículos, "entre otros espacios" |

La lista oficial no dice número de aula, áreas, aforos ni posiciones.

### 2.1 Distribución según las láminas OGIU de 2024

Las láminas de junio de 2024 ("Mapa de riesgos – Ing. de Sistemas", escala nominal 1/50) son la **fuente única de distribución interior** según [15_distribucion_planos_2024.md](15_distribucion_planos_2024.md). Cuentan **86 recintos**:

| Nivel | Recintos | Destacados (Oficial en nombre y aforo; geometría Medido en imagen) |
|---|---|---|
| Semisótano | 6 | Playa, depósito de limpieza, escalera, ascensor, rampa vehicular |
| Nivel 1 | 14 | AULA 01 y AULA 02 (40 personas c/u), AULA MAGNA (72 personas, 64.46 m²), control de sonido, hall, SS.HH. varones, damas y discapacidad |
| Nivel 2 | 20 | Sala de trabajo (24 personas), dos laboratorios sin rótulo, DATA CENTER (16.36 m²) separado, oficina y secretaría de decano, SS.HH. |
| Nivel 3 | 19 | Sala de trabajo (24 personas), dos laboratorios sin rótulo, cuarto de racks, oficina sin rótulo, SS.HH. |
| Nivel 4 | 27 | Cubículos docentes C-01 a C-11, sala de reuniones docentes (40 personas), secretaría, Dirección de Estudios, Dirección de Departamento, SS.HH. |

Diferencias con el programa oficial:

- No aparecen rotulados: oficina de Acreditación, oficina de Tutoría, Coordinación de Investigación, laboratorios de IA, automatización y telecomunicaciones (P-06 y P-07 en [08](08_supuestos_contradicciones_pendientes.md)).
- Aparecen en las láminas y no en el programa: SS.HH. para personas con discapacidad, depósitos extra, rampas.
- Los aforos de aulas (40 y 72) son **Oficiales** de lámina. Las áreas de aulas (51.58 y 51.00 m²) son Medido en imagen con escala sin calibrar.

## 3. Geometría y niveles

Fuente: [03_geometria_general.md](03_geometria_general.md), que es la **fuente única de alturas y NPT**.

| Concepto | Valor | Confianza |
|---|---|---|
| Niveles | 4 + semisótano | Oficial |
| Caja envolvente | 25.1 × 26.0 m | Medido en foto |
| Huella (polígono de 20 vértices) | 419.63 m² | Medido en foto |
| Huella alternativa (procesada) | ≈387 m² | Medido en imagen |
| NPT semisótano | 0.00 (nivel de calle) | Inferido |
| NPT N1 / N2 / N3 / N4 | +3.50 / +7.00 / +10.50 / +14.00 | Medido en foto |
| Azotea | +17.50 | Medido en foto |
| Parapeto | +18.55 | Supuesto |
| Pórtico | +19.70 | Medido en foto |
| Entrepiso | 3.50 m (propuesta) | Supuesto |

Orientación: el ala principal está al NE y los bordes escalonados al S/SO (**Inferido**). El frente principal es el sur, hacia la calle.

Advertencia de escala: las alturas "Medido en foto" salen de una escala de 52 px/m calibrada con medidas supuestas. Equivalen a Inferido, no son mediciones de campo.

## 4. Circulación y accesos

Fuente: [06_circulacion_vertical_y_accesos.md](06_circulacion_vertical_y_accesos.md).

| Elemento | Dato | Estado |
|---|---|---|
| Escalera exterior metálica (frente) | Desnivel modelo 3.50 m; medido 3.75 m (3.40–3.90) | Medido en foto |
| Contrapaso y huella de la escalera exterior | 0.175 m; huella 0.28 m | Supuesto; huella **no cumple** (mínimo 0.30 m, C-22) |
| Escalera principal | Existe (Oficial); posición x 13.0–15.9, y 9.9–14.3 | Existencia Oficial; posición Supuesto (C-01) |
| Ascensor | Hueco 2.0 × 1.8 m; cabina 1.10 × 1.40 m | Supuesto; cabina **no cumple** (C-23) |
| Acceso peatonal | Solo por la escalera exterior; no se observó rampa peatonal | Medido en foto (ausencia) |
| Garaje | Portón ≈2.6 m de ancho, frente S, a nivel de calle | Medido en foto (media); rampa **inconsistente** (C-21) |
| Señalética de salida | SG-01 SALIDA (azul), SG-02 SALIDA (verde), SG-03 zona segura | Medido en foto |

Obligatoriedad de ascensor desde 12.00 m de altura (A.010, art. 34.1 a): **Oficial**. Por eso el ascensor es obligatorio en este edificio.

## 5. Acabados y lobby

Fuente: [07_interiores_acabados_senaletica.md](07_interiores_acabados_senaletica.md).

- Lobby (hall de ingreso N1): 8.10 × 5.70 m (≈46.17 m²) según 07 y 12; **15 da 84.67 m²**. Contradicción abierta, ver §8.
- Altura libre de 2.6–2.7 m; cielorraso de placas 0.60 × 0.60 con downlights y detector de humo (Medido en foto, media).
- Letras doradas "Ingeniería de Sistemas" y escudo de la UNA en el frente (Medido en foto, alta).
- Acabados de aulas, laboratorios y baños: Supuesto.

## 6. Fachadas y materiales

Fuente: [04_fachadas_materiales_colores.md](04_fachadas_materiales_colores.md) y [10_frontis_detallado.md](10_frontis_detallado.md). Ambas son extensas; el resumen de materiales observados en fotos es:

- Muro cortina de vidrio azul en el frente.
- Piedra con piezas oscuras en zonas del frente.
- Volúmenes blancos en el cuerpo superior.
- Escalera metálica exterior en el frente.

Estos datos son Medido en foto. Los colores exactos y las medidas de muro cortina tienen incertidumbre (ver [10](10_frontis_detallado.md)).

## 7. Normativa y cumplimiento

Fuente: [12_normativa_aplicable.md](12_normativa_aplicable.md), §2.10.

**Cumple:**

- Altura libre de 2.70 m.
- Contrapaso de 0.175 m.
- Puertas de 1.20 m en aulas y Aula Magna.

**No cumple:**

- Paso de la escalera exterior de 0.28 m (C-22).
- Puertas de 0.80 y 0.90 m en baños y oficinas (C-24).
- Cabina del ascensor de 1.10 m (C-23).
- SS.HH. de N1 en hora pico (C-25).
- Número de escaleras: una interior y una exterior que no llega a N2–N4 (P-17, probable; fuente A.040 art. 18, verificada en copia secundaria).
- Ruta accesible y aseo accesible por nivel: sin datos (P-18).

**Dudoso:** recorrido de evacuación estimado de 44–49 m frente al límite de 45 m sin rociadores (P-21).

**No evaluable:** plazas de estacionamiento (P-23) y ventilación del Aula Magna (P-20).

## 8. Contradicciones abiertas entre documentos

Estas diferencias afectan el modelado. Deben resolverse antes de fijar la geometría final.

| # | Tema | Fuente A | Fuente B |
|---|---|---|---|
| 1 | Posición del núcleo | 06 §1: escalera x 13.0–15.9, y 9.9–14.3 | 15 §3/§7: escalera x≈15.3–15.7, y≈12.0–12.6 |
| 2 | Huella del semisótano | 03: 419.63 m² | 15: contornos SS 587 m² (C-29) |
| 3 | Rampa del garaje | 06 §6.2: corta, <10 % | 15 §5: rotulada 21 % (C-21) |
| 4 | Rampa peatonal | 06: no se observa | 15: dos "RAMPA 10%" en N1 |
| 5 | SS.HH. accesibles | 06 §8 y 12: ninguno | 15 §5: N1-SSHH-DISCAP |
| 6 | Aulas y Aula Magna | 12: 37.10 / 31.50 m², 97.6 m², 85 personas | 15: 51.58 / 51.00 m², 64.46 m², 72 personas (12 sin actualizar, C-18) |
| 7 | Hall N1 | 07 y 12: 46.17 m² | 15 §11: 84.67 m² |
| 8 | Puertas del Aula Magna | 07 y 12: dos de 1.20 m | 15 §8: una de 1.00 m; cuatro entradas desde el hall |
| 9 | Puerta de cabina | 06 §4: "no cumple" a 0.90 m | 12 y 08 C-23: depende de la capacidad (0.80/0.90 m) |
| 10 | Contrapaso | 03/06: 3.50 m con 20 contrapasos = 0.175 m | Con 3.75 m medidos: 0.1875 m, por encima de 0.18 (12 §2.4) |
| 11 | Escala de láminas | 15: escala 1/50 nominal, factor 1.0 | Sin calibrar (C-28) |
| 12 | Estado de la obra | 01: "EN EJECUCION" al 01/09/2021 | Inauguración reportada en abril de 2021 (ver [08](08_supuestos_contradicciones_pendientes.md)) |
| 13 | Modalidad de ejecución | Nota gob.pe: "ejecutada por la oficina Ejecución de Inversiones" | Tabla de adicionales: "ADMINISTRACION DIRECTA"; probable, no confirmada |

Otras pendientes de alta prioridad (en [08](08_supuestos_contradicciones_pendientes.md)): planos oficiales (P-01), medidas de campo (P-02), posición de recintos (P-05), entrepiso del semisótano (P-09), salidas de emergencia (P-10).

Advertencia del propio [08](08_supuestos_contradicciones_pendientes.md): P-19 no existe (salta de P-18 a P-20). La lista de prioridades alta incluye C-01, C-03 y C-05, que ya están resueltas.

## 9. Fuentes y cobertura de este informe

- **Leídas para este informe:** [README](README.md), [01](01_identificacion_y_fuentes.md), [02](02_programa_arquitectonico.md), y un digest de [03](03_geometria_general.md), [06](06_circulacion_vertical_y_accesos.md), [07](07_interiores_acabados_senaletica.md), [12](12_normativa_aplicable.md), [15](15_distribucion_planos_2024.md), [08](08_supuestos_contradicciones_pendientes.md) y `referencias_pabellon_una/PLANO_RELATIVO_PABELLON_NUEVO.md`.
- **No leídas en detalle:** [04](04_fachadas_materiales_colores.md), [05](05_plantas_por_nivel.md) (histórico), [09](09_checklist_levantamiento.md), [10](10_frontis_detallado.md), [11](11_distribucion_interior.md) (histórico), [13](13_fuentes_web_corroboradas.md), [14](14_guia_modelado_3d.md), y los `datos/*.json`.
- Los documentos 05, 11 y `PLANO_RELATIVO_PABELLON_NUEVO.md` están **superados**. Este informe no los usa como fuente de distribución.
- Las láminas `referencias_pabellon_una/planos_2024/` no se abrieron como imagen. Los datos de distribución vienen del texto de [15](15_distribucion_planos_2024.md).

## 10. Relación con el juego

El mapa del juego (`scenes/mapa/poli_bloco_c.tscn`, "PoliMap bloque C") es una escena separada, con su propia distribución de pisos. **No está verificado que corresponda a este pabellón.** Si querés que el juego use esta distribución, hay que hacer una comparación específica entre ambos.
