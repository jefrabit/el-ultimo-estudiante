# Informe final: demo jugable de "El Último Estudiante"

## 1. Resumen

- Jugable de principio a fin: menú, partida con 4 pisos y subsuelo, 4 tipos de misión, fantasma con persecución, música, escondites, relojes, pausa y opciones.
- Las 9 suites de prueba dan `RESULTADO: OK` con exit 0 y 0 `SCRIPT ERROR`; `main.tscn` carga sin líneas `ERROR`.
- Rendimiento: 191 FPS con render real en `capture_views` (una muestra, `--print-fps`), no medido sala por sala. Duración de 20–25 min en Normal (criterio 15): sin verificar.
- Pendiente de personas: D6 (ajuste de dificultad con 2–3 jugadores), T5.
- `test_bloque_c` es intermitente: falló 1 de 17 corridas sin poder aislar qué comprobación (ver §6).

## 2. Tabla de tareas

Evidencia: `RESULTADO` = línea final de la prueba; "captura" = archivo en `juego/capturas/`.

| ID | Estado | Evidencia | Archivos tocados |
|---|---|---|---|
| A1 partida completa | hecha | `test_full_run`: RESULTADO: OK | `scripts/tests/test_full_run.gd`, `scenes/tests/test_full_run.tscn` |
| A2 alcanzabilidad | hecha | `test_smoke`: 18/18 destinos alcanzables, RESULTADO: OK | `scripts/main.gd`, `scripts/tests/test_smoke.gd` |
| A3 muebles no bloquean | hecha | `test_furniture`: RESULTADO: OK; 0 solapes en 975 muestras | `scripts/world/furniture.gd`, `scripts/tests/test_furniture.gd` |
| A4 ruta cambia de nivel | hecha | `test_full_run`: 6 cambios de nivel (criterio pide ≥4) | `juego/README.md` (tabla de ruta) |
| B1 música frena al fantasma | hecha | `test_bloque_b`: RESULTADO: OK | `scripts/ghost/ghost.gd` |
| B2 escondites | hecha | `test_bloque_b`: 12 escondites (2 por sala) | `scripts/world/hide_spot.gd`, `scripts/player/student.gd` |
| B3 pérdida a los 5 s | hecha | `test_bloque_b` | `scripts/ghost/ghost.gd` |
| B4 aprendizaje de escondites | hecha | `test_bloque_b` | `scripts/ghost/ghost.gd` |
| B5 relojes con campanada | hecha | `test_bloque_b`: 5 relojes, uno por nivel | `scripts/main.gd` (relojes colgados de la pared más cercana a su punto) |
| B6 muerte con coste de tiempo | hecha | `test_bloque_b`; fundido en `main.gd` | `scripts/main.gd`, `scripts/game/game.gd` |
| C1 sonidos | hecha | `test_bloque_c`: RESULTADO: OK; 7 disparadores, 8 archivos | `assets_externos/sonido/*.ogg` |
| C2 fantasma legible | hecha | `test_bloque_c` (silueta y flotar: sin RED previo, ver L13) | `scripts/ghost/ghost.gd` |
| C3 iluminación | hecha | `test_bloque_c`: 4 luces de pasillo + 3 rojas, 0 con sombra | `scripts/main.gd` |
| C4 feedback | hecha | `test_bloque_c` | `scripts/hud/hud.gd` |
| D1 pausa | hecha | `test_pause`: RESULTADO: OK | `scripts/ui/pause_menu.gd` (nuevo), `scripts/main.gd` |
| D2 pizarras y muebles | hecha | `test_furniture`: ≥4 muebles por sala de la ruta; pizarras en sala de estudio y aula de planta baja | `scripts/world/furniture.gd`, `scripts/tests/test_furniture.gd` |
| D3 opciones | hecha | `test_opciones`: RESULTADO: OK | `scripts/ui/options_store.gd` (nuevo), `scripts/ui/menu.gd`, `scripts/game/game.gd` |
| D4 limpieza PoliMap | hecha (con límites) | Editor `--headless --editor --quit`: 0 ERROR; las 9 pruebas OK tras el cambio | Borrados 3 `.tmp`; movidos a `../_respaldo_polimap/`: `scenes/Character`, `scenes/NavigationTest`, `scenes/world.tscn`, `scripts/player/rogue.gd`, `scenes/Menus/MobileGameMenu`, `scenes/Menus/TestScene` |
| D5 capturas | hecha | 10 capturas en `juego/capturas/` (`capture_views`, DISPLAY=:1) | `scripts/tests/capture_views.gd` |
| D6 dificultad con personas | no hecha | Requiere 2–3 jugadores | — |
| T6 verificación e informe | hecha con pendientes | Este archivo | `juego/INFORME_DEMO.md` |

Pruebas de regresión: `test_rules`, `test_smoke`, `test_phone_view` también dan RESULTADO: OK.

## 3. Ruta final

Ver la tabla completa en `juego/README.md`, sección "Ruta final de la demo (A4)". Resumen:

Orden de salas (log L4): PPGEC → Lab. Física C4 → CAEC → Lab. Sistemas → planta baja → depósito (subsuelo) → PPGEC → puerta principal.

Niveles medidos en la malla: 0.03 m (piso 1), 2.94 m (piso 2), 6.74 m (piso 3), 21.90 m (piso 4) y −1.89 m (subsuelo). No son las etiquetas de PoliMap.

Misión por `step_id` (`scripts/main.gd:408-437`; sala y posición de cada `step_id` en la tabla de `juego/README.md`):

| `step_id` | Misión |
|---|---|
| `p3_sala_estudio_llave` | Búsqueda (`SearchMission`) |
| `p3_laboratorio_herramienta` | Puzzle (`PuzzleMission`) |
| `p4_secretaria_herramienta` | Sigilo (`SneakMission`) |
| `p2_coordinacion_herramienta` | Interruptores (`SwitchMission`, ancla en Lab. C4) |
| `p1_aula_herramienta` | Pizarra (`WhiteboardMission`) |
| `subsuelo_almacen_herramienta` | Búsqueda (`SearchMission`) |

## 4. Valores cambiados

Todas las constantes son nuevas; no había valor anterior.

| Constante | Anterior | Nuevo | Motivo |
|---|---|---|---|
| `MUSIC_REPEL_M` | — | 6.0 m | GDD 6.4 (propuesta) |
| `HIDDEN_LOST_S` | — | 5.0 s | GDD 6.6 (decidido) |
| `HIDDEN_SEARCH_FACTOR` | — | 0.5 | El GDD no fija la velocidad de búsqueda |
| `SPOT_REACH_M` | — | 1.5 m | GDD 9.3 |
| `FADE_S` | — | 1.0 s | GDD 6.10 y B6 |
| Escondites | 0 | 12 (2 por sala) | B2 |
| Relojes | 0 | 5 (uno por nivel) | B5 |
| Muebles en la ruta | 7 de 40 quedaban tras limpieza (L5) | ≥4 por sala de la ruta | D2 (corrige la limpieza excesiva) |
| `ghost_tier_multiplier()` | `game_minutes` | `game_minutes + lost_minutes` | Sincroniza tramos del fantasma con los relojes tras una muerte |

## 5. Decisiones donde el GDD no decía nada

- **Reubicación tras morir (L8):** el fantasma reaparece en el punto más lejano de la zona de reaparición, aunque sea otro piso. Se trata como reaparición, no como desplazamiento, para no romper la regla "solo por la escalera".
- **Voz del fantasma (C1):** no existe en CC0 un susurro "vuelvo en 5 minutos". Se usa una respiración genérica como sustituto.
- **Velocidad de búsqueda** tras perder al estudiante: 0.5 del normal.
- **Misiones de la ruta:** los pasos 2 y 4 intercambiaron sala para seguir el orden del GDD 8.2.

## 6. Riesgos y pendientes

**Verificado con pruebas (headless):**
- Las 9 suites con RESULTADO: OK, exit 0, 0 `SCRIPT ERROR`.
- `main.tscn` sin líneas `ERROR`.
- Alcanzabilidad, ruta por niveles, solapes de muebles, mínimo de muebles por sala.
- Disparadores de sonido (`sfx_plays`, no `playing`, que no es fiable en headless).

**Verificado con capturas (`juego/capturas/`, con ventana):**
- `sala_estudio`, `lab_fisica_c4`, `caec`, `lab_sistemas`, `planta_baja`, `deposito`, `pasillo`, `fantasma_8m_oscuridad`, `deposito_con_linterna`, `telefono_subido`.
- Pendiente: revisar a ojo que el fantasma se distingue en la oscuridad (criterio 12). Las capturas existen pero no las evalué visualmente.

**Verificado jugando:** nada. No hay sesión de juego con personas.

**No verificado:**
- **60 FPS** en la sala más cargada (criterio 14): solo hay una muestra global de 191 FPS en `capture_views`. Falta medir en la sala más cargada con el monitor de Godot.
- **`test_bloque_c` intermitente:** 1 fallo en 17 corridas (`RESULTADO: FALLO (1)`), no reproducido después; la línea `FAIL -` no quedó capturada. Probable dependencia de tiempo (ventanas de 2 s del HUD). Correrla varias veces antes de confiar en un solo resultado.
- **20–25 min en Normal** (criterio 15, D6): requiere 2–3 jugadores.
- **Sonido real:** headless no reproduce audio. Los disparos se comprueban por metadato, no por escucha.
- **Lab. C4:** el punto queda a 3.4 m de la etiqueta de PoliMap y el jugador podría no leerlo como laboratorio (L6). Revisar jugando.

**Pendientes:**
- **D4, lo que quedó a propósito:** el mapa del juego (`scenes/mapa/poli_bloco_c.tscn`) usa `scripts/actionables/`, que dependen por tipo de `scripts/Controllers/` y de `GameUI` (`scenes/Menus/game_ui.gd`); el `PauseMenu` viejo usa `PlayerController` (`scripts/player/player_3d.gd`). Por eso `Controllers`, el resto de `scenes/Menus`, `player_3d.gd`, `scenes/Scenary` y `data/maps` no se tocaron. `scenes/Menus/MainMenu/main_menu.gd` aún nombra `res://scenes/world.tscn` como texto; solo fallaría si alguien abriera ese menú viejo, que el juego no usa. Para revertir: mover de vuelta desde `../_respaldo_polimap/`.
- **`sonido/ambient_horror.ogg`:** tiene licencia anotada pero no aparece en la tabla de C1. Revisar si se usa.
- **Criterio 16 (licencias):** cubierto por `assets_externos/FUENTES_Y_LICENCIAS.md`, con 12 filas de sonido y modelos. Revisar que `chess/` y `ping-pong-table.glb` se usen; si no, sobran.

## 7. Assets nuevos

Todos CC0. Detalle y URL en `juego/assets_externos/FUENTES_Y_LICENCIAS.md`:

- **Sonido:** `ambient_horror.ogg` (OpenGameArt, techiew); `pasos_concreto.ogg`, `acierto.ogg`, `error.ogg` (Kenney, Impact Sounds e Interface Sounds); `susurro_sustituto.ogg` (OpenGameArt, 80 CC0 creature SFX, sustituto); `grito_fantasma.ogg` (OpenGameArt, female scream 1); `latido.ogg` (OpenGameArt, heartbeat sounds); `musica_telefono.ogg` (OpenGameArt, horror loop); `campanada.ogg` (OpenGameArt, bell ding).
- **Modelos:** `furniture/*.glb` (Kenney Furniture Kit, CC0); `chess/` (Free Game Assets, CC0-1.0); `ping-pong-table.glb` (Grab3D, CC0).

## 8. Cómo correr

Ver `juego/README.md`, sección "Cómo correr". Resumen:

```bash
cd juego
godot --path . res://scenes/main.tscn                       # juego
godot --headless --path . res://scenes/tests/test_full_run.tscn   # partida completa
# Resto de pruebas: scenes/tests/test_*.tscn, todas con --headless
godot --path . res://scenes/tests/capture_views.tscn        # capturas (requiere pantalla)
```

Controles: WASD o flechas, Shift correr, E interactuar, Q música del teléfono, F linterna, C esconderse, Esc pausa y libera el ratón.

Las capturas de `capture_views` se escriben en `user://capturas/`; se copiaron a `juego/capturas/`.

## Anexo: escala coherente y assets reales (odd/tasks/escala-y-assets-reales.md)

- **Escala:** los muebles Kenney se usaban sin escalar, a ~×0.5 de su tamaño real. Ahora cada modelo tiene un tamaño objetivo: pupitre y mesa de 0.75 m de alto, silla con asiento a 0.45 y respaldo a 0.88, estante de 1.9 m y ping-pong de 2.74×1.525×0.76. El ajedrez está sobre una mesa y el fantasma mide 1.80 m. La colisión se calcula después de escalar.
- **Assets CC0 descargados:** texturas ambientCG (paredes, pisos, techos); fuente Kenney Future Narrow y tema propio en `assets_externos/ui/tema.tres`; modelos Kenney del fantasma (Graveyard), la puerta y la llave (Platformer), la silla, la lámpara, el armario-escondite y las carpetas (Furniture) y el martillo (Survival). Todos tienen su fila en `assets_externos/FUENTES_Y_LICENCIAS.md`.
- **Pruebas:** 12 suites con `RESULTADO: OK` y 0 `SCRIPT ERROR`; las nuevas son `test_texturas`, `test_interfaz` y `test_modelos`. `main.tscn` y el editor, con 0 ERROR. 153 FPS en `capture_views`.
- **Sin modelo real todavía:** reloj de pared y cuerpo del teléfono (no hay versión CC0 de Kenney); Quaternius quedó excluido porque su licencia actual no es CC0. Riesgos visuales: la lámpara del pasillo flota sin cable; el piso se ve como mármol oscuro; las texturas son fotográficas, no estilizadas.

## Anexo: GDD completo y escaleras (odd/tasks/gdd-completo.md, odd/tasks/escaleras-rampa.md)

- **Escaleras:** rampas de colisión invisibles sobre los 7 tramos (`scripts/world/stair_ramps.gd`); el estudiante sube y baja caminando (`test_escaleras`). Las barricadas quedan a 3 m o más de cualquier tramo.
- **Narrativa (GDD 7):** intro, leyenda "Falta un dato" en 5 notas legibles, pantallas narrativas de victoria, derrota y muerte; salas con los nombres del GDD (Aula 01, Sala de investigación, Data center, Secretaría, Sótano).
- **Fantasma (GDD 5, 9):** tramos escalonados por herramientas (decisión del usuario), casa en la sala de investigación, susto a menos de 3 m, latido al mirarlo, búsqueda por escondites, voz que crece por tramo y campanada en cada cambio.
- **Retos y accesos (GDD 6.8, 6.11):** ajedrez de mate en una en el sótano, 5 herramientas con nombre, llave del decano que abre el data center, llave final en un sitio al azar por partida, dos salidas.
- **Mundo (GDD 6.5, 6.9, 6.10):** una zona segura por piso 1-4 (ninguna en el sótano), con puerta y oculta hasta descubrirla; relojes junto a la escalera; barricadas que cambian al morir; ascensor fuera de servicio.
- **Teléfono (GDD 6.1, 6.12, 6.13, 11):** temblor y distorsión con batería baja, registro de misiones (Tab), resistencia al correr; pistas según la dificultad: Novato en el teléfono, Normal en el monitor del data center, Pesadilla solo en una nota.
- **Opcionales (GDD 6.8):** 8 misiones, 2 por piso 1-4, con recompensas (batería, diario, pista).
- **Audio (GDD 12):** capas de ambiente, puertas y pasos lejanos según el tramo, ajedrez y ping-pong, capa de tensión que sigue al fantasma. HVAC, zumbido, viento y tensión son sustitutos CC0 de Kenney (OpenGameArt está bloqueado por un proxy de esta red).
- **Física:** el estudiante ahora choca con los muebles (antes los atravesaba).
- **Verificación:** 20 suites `RESULTADO: OK`, 0 `SCRIPT ERROR`; editor y `main.tscn` con 0 ERROR; 202 FPS en `capture_views`.
- **Desvíos y pendientes:** no hay una sala separada para la oficina del decano; el sótano no tiene misiones opcionales (tiene el ajedrez); no hay accesos por tiempo; la duración sigue en 45 min (decisión del usuario); hubo intermitencias aisladas en test_bloque_c (barra de 45 s) y test_smoke (azar del fantasma); falta el playtest con personas (D6).
