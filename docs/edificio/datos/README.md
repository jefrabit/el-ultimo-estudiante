# Datos estructurados de la distribución del edificio (derivados)

Desde 2026-11-13 la **fuente única de la distribución interior** son las láminas OGIU de junio de 2024, rectificadas en el marco `planos_2024` (carpeta [planos_2024/](planos_2024/README.md)). Los datos de esta carpeta se derivan de ellas y se explican en [15 · Distribución interior desde las láminas 2024](../15_distribucion_planos_2024.md). **Si un JSON contradice un `.md`, manda el `.md` y se regenera.** Los `.md` no se modifican desde aquí.

## Archivos

| Archivo | Qué es | Estado |
|---|---|---|
| `recintos.json` | **Schema 2.** 86 recintos (SS 6, N1 14, N2 20, N3 19, N4 27) con polígono, área, rótulo, aforo, puertas, confianza y fuente. Incluye bloques `marco`, `niveles` (contorno, espesores, escala, transform, exteriores, pendientes) y `factor_escala_correccion`. | Vigente. Lo genera `extraer.py`. |
| `huella.json` | Contorno de cada nivel (`vertices`, área, caja en el marco y en ejes del edificio) y referencia a la huella satelital. | Vigente. Lo genera `extraer.py`. |
| `extraer.py` | Lee `planos_2024/{ss,n1,n2,n3,n4}.json` y `marco.json` en cada ejecución; escribe `recintos.json`, `huella.json` y el bloque de tablas del doc 15. | Vigente. |
| `verificar.py` | Comprueba los datos (solo biblioteca estándar; no escribe nada). | Vigente. |
| `puertas_propuesta.json` | **Supuesto A-31.** 18 vanos derivados para que todo recinto tenga acceso a la escalera o al ascensor, con reglas, motivo y muro compartido de cada uno. No modifica `recintos.json`; el visor los dibuja en magenta. | Vigente. Lo genera `proponer_puertas.py`. |
| `proponer_puertas.py` | Lee `recintos.json` y propone puertas para los recintos sin acceso (no escribe en la fuente única). | Vigente. |
| `planos_2024/` | Fuente: JSON de nivel (con `puertas`), `marco.json`, scripts de rectificación y digitalización. | Fuente; no la regenera `extraer.py`. |
| `huella_satelite.json` | Huella de 03 §2 (20 vértices, 419.63 m², caja 25.1 × 26.0). Copia de la `huella.json` anterior, sin cambios. | **Histórico.** Se usa como contraste en `verificar.py`. |
| `recintos_propuesta_2026-11.json` | Propuesta 05/11 (55 recintos, schema v1: `partes`, `vertices`, `puertas` por ancho y destino). Copia sin cambios. | **Histórico.** No se regenera. |
| `niveles.json` | NPT y espesores de 03 §5. | Sin regenerar: `extraer.py` v2 no lo escribe (fuera de alcance de esta tarea). Solo referencia. |
| `__pycache__/` | Restos de ejecuciones anteriores. | No es fuente. Ejecutar con `PYTHONDONTWRITEBYTECODE=1` para no crear más. |

## Schema 2 (`recintos.json`)

- `marco`: origen, ejes, norte medio 10.4° (dispersión 8–12°), residuos del núcleo, contraste con 03 (RMS 2.42 m en SS y 1.43 m en N1, umbral 0.5 m).
- `factor_escala_correccion`: **1.0**. Escala absoluta sin calibrar (P-02). Si una medida la corrige, cambiar `FACTOR_ESCALA_CORRECCION` en `extraer.py` y regenerar.
- `niveles.<SS|N1|N2|N3|N4>`: lámina, foto, NPT, escala y su incertidumbre, transform (y su origen), contorno y caja, espesores de muro, núcleo (centros de ascensor y escalera), `exteriores`, `pendientes` (rampas y pendiente rotulada), `rotulos_leidos`, `dudas_lamina` y `reorientados_antihorario`.
- `recintos[]`: `codigo`, `nivel`, `npt_m`, `nombre_lamina`, `tipo`, `vertices` (metros, antihorario), `area_m2` (recalculada), `area_lamina_m2` (declarada en la lámina), `aforo_lamina`, `puertas` (`id`, `hacia`, `ancho_m`, `tipo`, `hojas`, `centro_m`), `confianza` (`nombre`, `geometria`), `notas`, `funcion_inferida` (si existe) y `fuente` (lámina, foto, OGIU jun-2024).
- `puertas[].hacia`: código de recinto del mismo nivel o `EXTERIOR`.

Los códigos siguen el formato del JSON de nivel (`N1-AULA01`, `N2-SSHH-DAMAS`, `N4-C01`, etc.). Los códigos de la propuesta 05/11 (`N1-9`, `N2-A`…) no se usan en schema 2.

## Cómo ejecutar

Desde la raíz del proyecto:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/extraer.py          # regenera recintos.json, huella.json y las tablas del doc 15
PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/verificar.py        # tabla y resumen; código 0/1
PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/verificar.py --json # salida para máquina
PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/proponer_puertas.py  # regenera puertas_propuesta.json (Supuesto A-31)
python3 docs/edificio/visor/generar.py                                    # regenera el visor 3D (visor_pabellon.html)
```

`extraer.py` sale con código 2 si falta un archivo o un campo obligatorio. Es idempotente: regenerar sin cambios da bytes idénticos. No corrige nada en silencio: los polígonos en sentido horario se invierten y se anotan en `reorientados_antihorario`.

## Qué comprueba `verificar.py`

Obligatorios (fallan el código de salida):

| # | Qué |
|---|---|
| 1 | Códigos únicos y válidos; prefijo igual al nivel |
| 2 | Polígonos (recintos y contornos): ≥3 vértices, sin vértices repetidos, sin autointersección, antihorarios |
| 3 | Área calculada = área de lámina (±0.05 m², por factor²); área guardada = calculada (±0.01 m²) |
| 4 | Cada recinto dentro del contorno de su nivel (≤0.05 m² fuera) |
| 5 | Sin solapes entre recintos del mismo nivel (≤0.05 m²) |
| 6 | Núcleo: centro del ascensor de SS a N4 a ≤0.15 m entre niveles |
| 7 | Conteo por nivel = JSON de nivel (y total) |
| 8 | Todo rótulo ambiental de `rotulos_leidos` tiene recinto o exterior del mismo nivel; todo aforo numérico tiene recinto con ese aforo |

Informativos (no fallan): **a** reciprocidad de puertas (id, destino y ancho); **b** recintos sin puerta de uso; **c** conectividad por puertas a la escalera del mismo nivel; **d** aforo de lámina frente al área (m²/persona); **e** contorno frente a `huella_satelite.json` (área y dimensiones en ejes del edificio; los marcos difieren); **f** centro de la escalera por nivel; **g** rótulos no ambientales (cajetín, racks, leyendas de aforo; aforo ilegible).

Mutaciones comprobadas (en memoria, sin escribir): un vértice desplazado que crea solape activa 3 y 5; invertir el sentido de un recinto activa 2; renombrar un rótulo activa 8.

## Último resultado

**Fecha:** 2026-11-13. **Comando:** `PYTHONDONTWRITEBYTECODE=1 python3 docs/edificio/datos/verificar.py` (raíz del proyecto). **Código de salida: 0** (PASA: obligatorios 1–8).

- 1) 86 códigos únicos y válidos [OK]
- 2) Polígonos válidos (recintos y contornos) [OK]; 0 reorientados
- 3) Áreas: máx |Δ| 0.0050 m² frente a la lámina [OK]
- 4) Fuera del contorno: máx 0.010 m² [OK]
- 5) Solapes: máx 0.024 m² [OK]
- 6) Núcleo: separación máx. de centros de ascensor 0.070 m (N4 a 0.069 m de SS) [OK]
- 7) Conteo: SS 6, N1 14, N2 20, N3 19, N4 27; total 86 [OK]
- 8) Rótulos: 64 ambientales con recinto; 9 cajetín, 7 racks, 4 leyendas de aforo [OK]

Informativos:

- **a)** 0 avisos de reciprocidad de puertas.
- **b)** 48 recintos sin puerta de uso.
- **c)** Sin camino de puertas a la escalera: SS 1, N1 5, N2 14, N3 14, N4 15 (49 en total). Es el hueco de datos que la unidad de puertas cerrará al regenerar.
- **d)** Aforo: aulas 1.27–1.29 m²/pers.; Aula Magna 0.90; sala de trabajo 0.70–0.75; sala de reuniones 1.20.
- **e)** Contorno frente a huella satelital (419.63 m²): SS +39.9 %; N1 −8.6 %; N2 +22.5 %; N3 +20.1 %; N4 +5.4 %. Profundidad en ejes del edificio +3.3 a +6.5 % (N2–N4); en la caja del marco +15.7 a +18.6 %. Ver doc 15 §4.
- **f)** Centro de escalera a SS: N1 1.21 m, N2 0.38 m, N3 0.60 m, N4 0.65 m.
- **g)** Aforo ilegible: «(CAPACIDAD DE AFORO ?? PERS.)» en N2.

## Datos ambiguos o pendientes

| Asunto | Motivo |
|---|---|
| Escala absoluta | Sin calibrar en campo (P-02). Factor 1.0. |
| SS | Contorno 40 % mayor que la huella satelital; ascensor 14 % mayor que en N2–N4. |
| N1 | Escala 0.01415 m/px (4.0 %) frente a 0.01518 de T2; escalera 1.2 m al norte de SS; hueco de ascensor sin aspa. |
| N2–N4 | Profundidad de la caja en el marco frente a 03: ver «Escala» en doc 15. |
| Ámbitos sin rótulo | 16 recintos (ver doc 15 §9). Sin nombre de uso. |
| Puertas | Faltan en 48 recintos. Las agrega la unidad paralela en los JSON de nivel. |
| Aforo N2-R02 | Ilegible («??»). |
