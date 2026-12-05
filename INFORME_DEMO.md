# Informe final: "Versión inicial completa" de "El Último Estudiante"

Alcance: GDD `docs/gdd/GDD_poliupe.md` §13 "Versión inicial completa" y criterios de §18 (fase 5). Rama `feat/gdd-version-completa`, HEAD `7e09821` más los cambios sin commit de la tarea T8 (sección 8). Motor: Godot 4.7.2.stable.

## 1. Resumen

- **Regresión en verde:** 27 suites con `RESULTADO: OK`, código de salida 0 y 0 `SCRIPT ERROR`. `main.tscn` (300 cuadros) y el editor: 0 `SCRIPT ERROR`, 0 `ERROR`.
- **Un cambio en esta etapa:** `REAL_SECONDS_PER_GAME_MINUTE` pasa de 9 a 8 s. La noche completa (10:00 p. m. a 3:00 a. m.) dura **40 min reales** en los tres presets (antes 45, fuera del 20–40 de §18). §6.12 no fija ese valor; §13 da "8–10 min reales por hora" como propuesta, y 8 cae dentro.
- **Duración de la partida completa (20–40 min):** no medida con personas. Verificado: el tope de la noche (40 min) y que el tiempo mecánico de la ruta es corto. El resto depende del jugador (sección 3).
- **Sin verificar con personas:** duración real, "edificio reconocible", derrota clara, dificultad (D6). Ver sección 9.
- **Capturas:** 14 en `juego/capturas/` (10 actualizadas, 4 nuevas). Revisión visual parcial (sección 7).

## 2. Regresión (T8, paso 1)

Comando por suite: `godot --headless --path juego res://scenes/tests/<n>.tscn`, en serie, desde la raíz del repositorio. Última corrida (después del cambio de duración). "Fuga" = aviso `resources still in use at exit` al cerrar (no es `SCRIPT ERROR` ni fallo de la prueba).

| Suite | exit | s | RESULTADO | SCRIPT ERROR | Fuga al cerrar |
|---|---|---|---|---|---|
| test_accesos_tiempo | 0 | 22 | OK | 0 | sí |
| test_accesos | 0 | 4 | OK | 0 | sí |
| test_audio | 0 | 13 | OK | 0 | sí |
| test_bloque_b | 0 | 28 | OK | 0 | sí |
| test_bloque_c | 0 | 19 | OK | 0 | sí |
| test_breakers | 0 | 3 | OK | 0 | sí |
| test_escaleras | 0 | 90 | OK | 0 | no |
| test_fantasma | 0 | 72 | OK | 0 | sí |
| test_full_run | 0 | 9 | OK | 0 | sí |
| test_furniture | 0 | 8 | OK | 0 | no |
| test_interfaz | 0 | 0 | OK | 0 | no |
| test_misiones_1_4 | 0 | 13 | OK | 0 | sí |
| test_misiones_5_8 | 0 | 2 | OK | 0 | sí |
| test_modelos | 0 | 6 | OK | 0 | sí |
| test_mundo | 0 | 27 | OK | 0 | sí |
| test_narrativa | 0 | 15 | OK | 0 | no |
| test_opcionales_pistas | 0 | 36 | OK | 0 | no |
| test_opcionales | 0 | 9 | OK | 0 | sí |
| test_opciones | 0 | 5 | OK | 0 | no |
| test_pause | 0 | 9 | OK | 0 | sí |
| test_phone_view | 0 | 1 | OK | 0 | no |
| test_rules | 0 | 1 | OK | 0 | sí |
| test_smoke | 0 | 10 | OK | 0 | sí |
| test_telefono | 0 | 12 | OK | 0 | no |
| test_texturas | 0 | 0 | OK | 0 | no |

- Antes del cambio de duración (primera corrida de T8): las 27 también `RESULTADO: OK`, exit 0, 0 `SCRIPT ERROR`.
- `main.tscn --quit-after 300`: exit 0, 0 `SCRIPT ERROR`, 0 `ERROR`.
- `--editor --quit`: exit 0, 0 `SCRIPT ERROR`, 0 `ERROR`.
- `test_narrativa` y `test_opcionales_pistas` (paso 3) también `RESULTADO: OK` en la última corrida.

## 3. Duración (T8, paso 2)

**Qué fija el código:** `Game._process` avanza `game_minutes += delta / REAL_SECONDS_PER_GAME_MINUTE`. El reloj no depende del preset: los multiplicadores de §6.12 (drenaje, velocidad, detección, director) no cambian el tiempo de la noche.

**Fórmula:** `T_noche (min) = (NIGHT_LENGTH_MIN − L) × s / 60`, con `NIGHT_LENGTH_MIN` = 300, `s` = `REAL_SECONDS_PER_GAME_MINUTE` y `L` = muertes × minutos perdidos por preset (Novato 15, Normal 30, Pesadilla 45, §6.12).

| Muertes | Novato | Normal | Pesadilla |
|---|---|---|---|
| 0 | **40.0** | **40.0** | **40.0** |
| 1 | 38.0 | 36.0 | 34.0 |
| 2 | 36.0 | 32.0 | 28.0 |

Con `s` = 9 (antes): 45.0 sin muertes; 42.8 / 40.5 / 38.2 con una muerte. Valores comprobados por `test_rules` (`_test_night_length`).

**Cambio hecho:** `s` = 8.0. Motivo: la noche de 45 min queda fuera de 20–40 y §6.12 no fija `s`. 8 min por hora es el extremo de la propuesta de §13 (8–10), así que el cambio no contradice el GDD.

**Efectos del cambio (no hay otro ajuste):**
- Tramos del fantasma en tiempo real: 11:00 p. m. a los 8 min (antes 9); 1:00 a. m. a los 24 (antes 27); 2:00 a. m. a los 32 (antes 36).
- Batería: el drenaje se define por minuto de juego, así que no cambia por minuto de juego; en tiempo real gasta 12,5 % más (9/8). `phone.gd` usa el mismo valor.

**Ruta completa (estimación, no medida):**
- Distancia en planta entre los 8 pasos en orden (el paso 1 es el punto de inicio): 11,2 + 17,2 + 8,1 + 17,5 + 12,1 + 28,4 + 20,6 = **115,0 m** (cálculo con `awk` sobre las coordenadas de `README.md`, tabla de la ruta).
- Con un factor de 1,5–2,0 por pasillos, escaleras y rodeos (supuesto, no medido): 173–230 m. A 2,2 m/s (andar, `student.gd`): 78–105 s; a 3,6 m/s (correr): 48–64 s.
- Tiempos fijos de las misiones: búsqueda con 1,5 s por punto (paso 1: 4 puntos = 6 s; paso 6: hasta 4 cajas = 6 s); panel de breakers: ventana de 45 s por intento.
- Suma mecánica: unos 2–3 min. El resto del tiempo es humano (leer notas, deducir el código y el patrón de breakers, resolver el circuito, escribir el programa, esquivar al fantasma) y el código no lo mide.
- Con ese tiempo humano, los 20–25 min que el GDD §8.2 espera para la ruta son plausibles, pero **no comprobados**. El tope de 40 min deja margen para ese ritmo y para una muerte (36 min con una muerte en Normal).

**Conflicto a decidir:** no hay conflicto con §6.12 ni con §18. La duración final depende de playtest; si el playtest da otro ritmo, el cambio es una sola constante (`game.gd`) con su aserción en `test_rules.gd`.

## 4. Cambios de esta etapa (T8, sin commit)

- `juego/scripts/game/game.gd`: `REAL_SECONDS_PER_GAME_MINUTE` 9.0 → 8.0, con comentario sobre la noche y la batería.
- `juego/scripts/tests/test_rules.gd`: `_test_night_length()`: para cada preset, la noche sin muertes y con una muerte deben estar entre 20 y 40 min. **RED** (antes del cambio): 5 fallos (45.0, 42.8, 45.0, 40.5, 45.0). **GREEN** (después): 6 de 6.
- `juego/scripts/tests/capture_views.gd`: cuatro vistas nuevas (`tablero_breakers`, `circuito_logica`, `opcional_examen`, `puerta_servicio`) con `_object_view` y `_frame_view`. La vista de la puerta de servicio da la llave final y fija el reloj a 00:00 (las dos cosas solo en esa vista, que corre al final).
- `juego/capturas/`: 10 PNG regenerados y 4 nuevos (sección 7).
- `juego/README.md` y este informe.

**No hecho: borrar `DIARY_PAGES`** (`narrative_data.gd`). El juego no lo usa (no hay ningún `"page"` en `scripts/`), pero `juego/scripts/tests/test_opcionales.gd` tiene una función `_pages()` que lo lee (`get_script_constant_map`); nunca se llama. Borrar la constante exige quitar también `_pages()`, y ese archivo está fuera de las superficies de esta tarea. Decisión del padre.

## 5. §13 "Versión inicial completa" → evidencia

| Ítem de §13 | Evidencia | Estado |
|---|---|---|
| Los 4 pisos y el subsuelo, con sus misiones | `test_smoke` (pisos de la ruta alcanzables), `test_misiones_1_4`, `test_misiones_5_8`, `test_breakers`, `test_full_run` (8 pasos en orden) | Cubierto por simulación |
| Red de accesos completa | `test_accesos` (llaves, código, dos salidas), `test_accesos_tiempo`, `test_full_run` | Cubierto por simulación |
| Puerta principal del piso 1 como salida | `test_full_run` (victoria), `test_accesos_tiempo` (la principal abre con la llave a cualquier hora) | Cubierto por simulación |
| Tramos horarios completos 10:00 p. m. – 3:00 a. m. | `test_rules` (tramos y relojes), `test_fantasma` (tramos por reloj), `test_mundo` (relojes), `test_accesos_tiempo` (puerta de servicio 12:00–2:00 a. m.) | Cubierto |
| Niveles de dificultad (§6.12) | `test_rules` (presets, duración por preset), `test_accesos_tiempo` (red completable en los tres presets con muertes) | Cubierto; valores de §6.12 en `game.gd` |
| Dirección artística | `test_texturas`, `test_modelos`, `test_interfaz`, capturas | Parcial: sin revisión de arte por personas |
| Audio integrado | `test_audio`, `test_bloque_c` (disparadores), 8 archivos CC0 en `assets_externos/` | Disparadores comprobados; el sonido real no se escuchó (headless) |
| Pantallas de menú | `test_narrativa` (intro, finales, muerte), `test_opciones` (D3), `test_pause` (D1), `test_interfaz` | Cubierto |

## 6. §18 fase 5 → evidencia

| Criterio de §18 | Evidencia | Estado |
|---|---|---|
| Partida completa de 20–40 min sin errores bloqueantes | Tope de la noche 40 min (`test_rules`); `test_full_run` OK; 0 `SCRIPT ERROR` en 27 suites, `main` y editor. Duración humana: sección 3 | **Parcial**: la duración real no se midió con personas |
| Red de accesos completable en todos los niveles; puerta principal alcanzable | `test_accesos_tiempo` (tres presets con muertes), `test_smoke` (alcanzabilidad), `test_full_run` | **Cubierto por simulación**; no jugado. La travesía M3 (sigilo, paso 3) no se jugó a mano (L18 del odd) |
| La derrota a las 3:00 a. m. es clara | `test_narrativa` (pantalla de derrota), `test_rules` (hora del reloj) | **No verificado**: "clara" es un juicio con personas |
| El edificio es reconocible para alguien que conoce el campus | Ninguna prueba | **No verificado**. El piso de cada sala se asigna por altura medida (README); la etiqueta del Laboratorio C4 queda a 3,4 m del punto (README) |

## 7. Capturas (T8, paso 4)

Se corrió `DISPLAY=:1 godot --path juego res://scenes/tests/capture_views.tscn` (ventana real; el display `:1` respondió). Salida en `user://capturas/` y copia a `juego/capturas/`. Las 14 PNG de la carpeta: `sala_estudio`, `lab_fisica_c4`, `caec`, `lab_sistemas`, `planta_baja`, `deposito`, `pasillo`, `fantasma_8m_oscuridad`, `deposito_con_linterna`, `telefono_subido` (regeneradas) y `tablero_breakers`, `circuito_logica`, `opcional_examen`, `puerta_servicio` (nuevas). `menu.png` no la genera `capture_views` y no se tocó.

Lo que muestra cada captura nueva, según la revisión visual (parcial):
- `tablero_breakers`: el muro del data center con la pantalla de pista. **El panel de breakers casi no se distingue en la penumbra.** Riesgo visual de juego, no corregido.
- `circuito_logica`: pizarra con la fórmula del circuito en el Aula 01. La letra es pequeña a 1280×720.
- `opcional_examen`: pared y pizarra del aula. No se puede afirmar que la marca de la opcional se vea.
- `puerta_servicio`: la vista da la llave final y fija las 12:00 a. m. El HUD lo confirma. No se comprobó que el encuadre sea la puerta de servicio y no la principal, ni el giro de la hoja.

Sin medir: FPS (no se midió en T8) y el sprite `menu.png`. Los 4 PNG nuevos no tienen su `.import` hasta que el editor los importe.

## 8. Commits y cambios

| Commit | Qué | Criterio |
|---|---|---|
| `d7b96b9` | Tramos del fantasma por reloj | §6.9, S8 |
| `3cd091b` | Panel de breakers en el data center (0110, 45 s) | S9, §8.2 |
| `13ba353` | Mobiliario: escondites reservados y opcionales alcanzables | §6.6, §8.1 |
| `4152420` | Misiones 5–8: circuito lógico, búsqueda con linterna, código por deducción; sin ajedrez | S7, §8.2 |
| `a945fa4` | `test_furniture` por densidad del área libre | S10 |
| `5ec03fd` | Misiones 1–4: búsqueda con post-it, programa, sigilo | §8.2 |
| `93b75b7` | Opcionales O1–O8 con pistas de la ruta | §6.8 |
| `7e09821` | Acceso por tiempo en la puerta de servicio; llave final en las dos salidas | §6.11, S11 |
| sin commit (T8) | Sección 4 | §3 de este informe |

## 9. Lo no verificado (honesto)

- **Con personas:** duración real de una partida, dificultad (D6), claridad de la derrota, reconocimiento del edificio, si se entiende la pista de la llave.
- **Travesía M3:** el sigilo del paso 3 no se jugó a mano. "Siempre se puede cruzar" está probado solo por simulación.
- **Tiempo humano de la ruta:** no se mide en código (sección 3).
- **Sonido real:** headless no reproduce audio; los disparos se comprueban por metadato.
- **FPS:** la última medida (153–202 FPS) es de etapas anteriores; no se midió en la sala más cargada.
- **`test_bloque_c` intermitente:** la versión anterior de este informe registró un fallo de 1 en 17 corridas. En T8 dio OK en dos corridas; no hay una prueba de 17 corridas.
- **Capturas:** revisión visual parcial (sección 7).

## 10. Decisiones del usuario (S7–S11, feature `odd/tasks/gdd-version-completa.md`)

| # | Decisión del usuario | Aplicada en | Estado |
|---|---|---|---|
| S7 | "Mantener mi decisión: sin ajedrez". El subsuelo usa otro reto (búsqueda con linterna) | `4152420` (se borró `chess_mission.gd`) | Aplicada |
| S8 | "Por reloj, como el GDD": tramos del fantasma por la hora del reloj, cada cambio suena en todos los relojes | `d7b96b9` | Aplicada. Con 8 s/min, el tramo 3 empieza a los 32 min reales |
| S9 | "Rediseñar la misión (panel de breakers)": un panel en la pared, dos escondites | `3cd091b` | Aplicada |
| S10 | "Ajustar las cifras al tamaño real": densidad del área libre en `test_furniture` | `a945fa4` | Aplicada. Las cifras son requisitos derivados del área, no cifras del GDD |
| S11 | "Llave obligatoria en las dos salidas": la de servicio además abre solo de 12:00 a 2:00 a. m. | `7e09821` | Aplicada |

**Pendiente de decisión del usuario:** si `REAL_SECONDS_PER_GAME_MINUTE` = 8 se mantiene tras un playtest (cambio de una constante, con su aserción). Y si `DIARY_PAGES` se borra (requiere quitar `_pages()` de `test_opcionales.gd`).

## 11. Riesgos y archivos fuera de superficie

- `juego/scripts/tests/test_accesos_tiempo.gd.uid` y `juego/scripts/tests/test_opcionales_pistas.gd.uid`: sin versionar, generados por Godot al correr esas pruebas. No se borraron (fuera de superficie). Decidir si se versionan o se borran.
- `juego/scripts/game/phone.gd` (líneas 56–57): comentario obsoleto "1 min de juego = 9 s reales". Fuera de superficie.
- Escenas de prueba: los logs de esta sesión están en `$TMPDIR` (`reg/`, `reg2/`, `rules_*.log`, `capture*.log`). Las capturas de Godot están en `~/.local/share/godot/app_userdata/El Último Estudiante/capturas/` (fuera del repositorio). No se borró nada.
- Aviso `ERROR: NO GRAB` en la corrida con ventana (captura del ratón): no es un error de script.

## 12. Cómo correr

Ver `juego/README.md`, sección "Cómo correr": comandos, criterio de éxito (código 0 y `RESULTADO: OK`), lista de las 27 suites y las comprobaciones de arranque.
