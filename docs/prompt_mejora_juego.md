# Prompt: llevar "El Último Estudiante" a una demo jugable

> **Uso:** copiá este documento entero como instrucción para un agente de programación o un desarrollador. Se puede ejecutar sin el historial de la conversación. Versión 2, basada en el código de `juego/` al cierre de la última tanda (misiones, mobiliario y teléfono).

---

## 0. Resumen en una pantalla

| Campo | Valor |
|---|---|
| Objetivo | Demo jugable de principio a fin, 20–25 min en dificultad Normal |
| Motor | Godot 4.7.2, GDScript, binario `/home/jefra/.local/bin/godot` |
| Proyecto | `proyectoUE/juego/` |
| Diseño | `proyectoUE/docs/gdd/GDD_poliupe.md` (solo esta variante) |
| Mapa | `juego/scenes/mapa/poli_bloco_c.tscn` (Bloque C de PoliMap, MIT) |
| Punto de entrada | `juego/scenes/main.tscn` → `juego/scripts/main.gd` (todo se construye por código) |
| Tareas | 21, en 4 bloques: **A** bloqueantes, **B** mecánicas del GDD que faltan, **C** sensación de juego, **D** pulido |
| Orden | A → B → C → D. No empieces un bloque con pruebas en rojo del anterior |
| Entrega | Código, pruebas nuevas en verde y el informe de la sección 9 |

---

## 1. Rol, alcance y reglas de decisión

**Rol:** desarrollador senior de videojuegos con Godot 4.

**Dentro del alcance:** las 21 tareas de la sección 6.

**Fuera del alcance:**
- Cambiar de mapa o de motor.
- Agregar mecánicas que no estén en el GDD.
- Usar el GDD de la facultad (`docs/gdd/GDD.md`), que es otra variante.
- Hacer multijugador, guardado manual, cinemáticas o doblaje.

**Reglas de decisión:**

| Situación | Qué hacer |
|---|---|
| El GDD define el valor | Usarlo tal cual |
| El GDD lo marca como "propuesta" | Usarlo como valor inicial y ajustarlo solo si una prueba de juego lo justifica |
| El GDD no dice nada | Elegir la opción más simple que cumpla el criterio de hecho, y anotarla en "Decisiones" del informe |
| Una regla confirmada del GDD impide que la demo sea jugable | No cambiarla. Anotarla en "Riesgos" del informe con la propuesta de cambio |
| Una prueba existente deja de reflejar el diseño | Actualizarla y explicar el motivo en el informe |

**Reglas confirmadas que no se tocan** (GDD 20):
- La batería del teléfono es la vida.
- Hay 5 herramientas, más el código de 4 dígitos en la pizarra.
- La salida es por la puerta principal.
- Los presets de dificultad son los del GDD 6.12.
- El fantasma se mueve entre pisos solo por la escalera.
- Las zonas seguras no admiten al fantasma.
- La demo es para un solo jugador.

---

## 2. Archivos de referencia

### 2.1 Para leer antes de empezar

| Archivo | Qué leer |
|---|---|
| `docs/gdd/GDD_poliupe.md` | Secciones 5, 6.3–6.6, 6.8–6.13, 7, 8.2, 9.2, 9.3, 11, 15 y 20 |
| `juego/README.md` | Cómo correr, estructura, estado |
| `odd/tasks/juego-demo-misiones.md` | Decisiones y hallazgos de la última tanda |
| `juego/assets_externos/FUENTES_Y_LICENCIAS.md` | Assets actuales y sus licencias |

### 2.2 Mapa del código

| Archivo | Clase | Responsabilidad | Funciones públicas relevantes |
|---|---|---|---|
| `scripts/game/game.gd` | autoload `Game` | Reloj, dificultad, ruta, código secreto, tramos | `preset()`, `complete_step(id)`, `is_next_step(id)`, `next_step_id()`, `can_open_final_door()`, `ghost_tier_multiplier()`, `add_lost_minutes(m)`, `on_player_died()`, `reset()`, `clock_text()` |
| `scripts/game/phone.gd` | `Phone` | Batería = vida | `toggle_music()`, `toggle_flashlight()`, `set_hiding(b)`, `take_scare()`, `set_value(v)`, `is_alive()` |
| `scripts/player/student.gd` | `Student` | Primera persona, interacción, contacto | `receive_contact(ghost)`, `respawn()`, `is_hidden_silently()`; propiedades `phone`, `focused`, `input_locked`, `in_safe_zone`, `camera`, `phone_view` |
| `scripts/player/phone_view.gd` | `PhoneView` | Teléfono visible en la mano | — |
| `scripts/ghost/ghost.gd` | `Ghost` | IA del fantasma | `setup(student)`, `send_to(pos)`, `pull_toward_student()`, `record_escape(zone)`; estados `VIGILIA`, `ACECHO`, `PERSECUCION`, `REGRESO` |
| `scripts/missions/mission.gd` | `Mission` | Base de las misiones | `setup(...)`, `make_point(...)`, `complete()`, `line(t)`, `say(t)` |
| `scripts/missions/search_mission.gd` | `SearchMission` | Pasos 1 y 6 | `build_spots(...)`, `start_search(i, light)`, `finish_search(i)` |
| `scripts/missions/puzzle_mission.gd` | `PuzzleMission` | Paso 2 | `open_with(round)`, `answer(i)` |
| `scripts/missions/sneak_mission.gd` | `SneakMission` | Paso 3 | `start(origin)`, `goal()`, `is_active()` |
| `scripts/missions/switch_mission.gd` + `switch_puzzle.gd` | `SwitchMission`, `SwitchPuzzle` | Paso 4 | `press(i)`, `tick(dt)`, `is_solved()`, `time_left()` |
| `scripts/missions/whiteboard_mission.gd` | `WhiteboardMission` | Paso 5 | `open_with(round)`, `answer_text(t)` |
| `scripts/missions/mission_rules.gd` | `MissionRules` | Lógica pura de misiones | Constantes de puzzles y rangos |
| `scripts/world/interactable.gd` | `Interactable` | Pieza con `[E]` | `interact(student)`, `submit_code(c)` |
| `scripts/world/safe_zone.gd` | `SafeZone` | Zona segura con cargador | — |
| `scripts/world/furniture.gd` | — | Mobiliario Kenney CC0, capa 2 | `static populate(parent, rooms, walkable) -> int` |
| `scripts/hud/hud.gd` | — | HUD y paneles | `bind(student)`, `show_message(t, s)`, `ask_code()`, `code_result(ok)` |
| `scripts/ui/menu.gd` | `Menu` | Menú principal y pantallas de fin | `show_main_menu()`, `show_end(victory)` |
| `scripts/main.gd` | — | Arma la partida | `start_game()`, `_walkable(p)`, `_snap_to_floor(p)`, `_build_missions()`, `_place_furniture()` |

### 2.3 Valores actuales

**Teléfono** (`phone.gd`, por minuto de juego; 1 min de juego = 9 s reales):

| Constante | Valor | Constante | Valor |
|---|---|---|---|
| `DRAIN_DARK_PER_MIN` | 1.0 % | `SCARE_HIT` | 15 % |
| `DRAIN_FLASHLIGHT_PER_MIN` | 1.0 % | `SCARE_MIN_GAP_S` | 2 s |
| `DRAIN_HIDE_PER_MIN` | 2.0 % | `CHARGE_PER_MIN` | 20 % |
| `DRAIN_MUSIC_PER_MIN` | 10.0 % | `MUSIC_COOLDOWN_S` | 60 s |

**Fantasma** (`ghost.gd`): `BASE_SPEED` 1.6 m/s, `LOST_SIGHT_S` 10 s, `CONTACT_DISTANCE` 1.0 m, `WANDER_INTERVAL_S` 6 s, `HIDE_LEARN_AFTER` 3.

**Tramos** (`Game.ghost_tier_multiplier()`, minutos desde las 10:00 p. m.):

| Minutos | Hora | Multiplicador |
|---|---|---|
| < 60 | antes de las 11:00 p. m. | 0, ausente |
| < 180 | hasta la 1:00 a. m. | 1.0 |
| < 240 | hasta las 2:00 a. m. | 1.15 |
| resto | hasta las 3:00 a. m. | 1.3 |

**Dificultad** (`Game.PRESETS`):

| Parámetro | Novato | Normal | Pesadilla |
|---|---|---|---|
| Drenaje de batería | ×0.75 | ×1.0 | ×1.5 |
| Velocidad del fantasma | ×0.8 | ×1.0 | ×1.25 |
| Distancia de detección | 6 m | 8 m | 10 m |
| Intervalo del director | 120 s | 90 s | 60 s |
| Minutos perdidos al morir | 15 | 30 | 45 |

**Estudiante** (`student.gd`): caminar 2.2 m/s, correr 3.6 m/s, alcance de interacción 2.5 m.

### 2.4 Ruta de la demo actual (`main.gd`, `DEMO_POINTS`)

La "altura de suelo" es aproximada: se dedujo de la malla de navegación (su punto queda unos 0.6 m sobre el piso). **Hay que verificarla en la tarea A4.**

| # | `step_id` | Sala (PoliMap) | Coordenada de referencia | Suelo aprox. | Misión |
|---|---|---|---|---|---|
| 1 | `p3_sala_estudio_llave` | Sala PPGEC | (13.99, 11.0, 6.37) | ~6.7–7.0 m | Búsqueda: 4 puntos, tarjeta al azar, 1.5 s cada uno |
| 2 | `p3_laboratorio_herramienta` | Laboratorio de Sistemas | (4.3, 4.24, 17.2) | ~3.0 m | Puzzle: corregir un algoritmo (4 opciones; error = −10 min y el fantasma se acerca) |
| 3 | `p4_secretaria_herramienta` | Sala del CAEC | (0.09, 21.09, 10.84) | ~21.8 m | Sigilo: marca a 6–10 m; falla si el fantasma persigue |
| 4 | `p2_coordinacion_herramienta` | Laboratorio de Física C4 | (10.33, 4.37, −4.09) | ~6.8 m | 3 interruptores en 45 s; revela el código |
| 5 | `p1_aula_herramienta` | Planta baja | (0.0, 0.0, 0.0) | ~0.0 m | Pizarra: binario de 6 bits a decimal |
| 6 | `subsuelo_almacen_herramienta` | Depósito (reubicado) | (−6.5, 0.0, −6.3) | ~0.0 m | Búsqueda con linterna: 5 cajas |
| 7 | `p3_pizarra_codigo` | Sala PPGEC | (13.99, 11.0, 6.37) | ~6.7–7.0 m | Escribir el código de 4 dígitos |
| 8 | `p1_hall_salida` | Puerta principal | (−1.95, 0.0, −0.67) | ~0.0 m | Salida (exige `can_open_final_door()`) |

**Zonas seguras** (`SAFE_ZONES`): planta baja (2.5, 0, 0), Laboratorio de Sistemas (5.8, 4.24, 17.2), sala de estudio (15.5, 11.0, 6.37) y CAEC (1.6, 21.09, 10.84). **Spawn:** `SPAWN_ROOM` (15.5, 11.0, 6.37). **Fantasma:** spawn + (12, 0, 12).

### 2.5 Pruebas actuales (todas en verde al empezar)

Desde `juego/`:

| Comando | Qué comprueba | Resultado esperado |
|---|---|---|
| `godot --headless res://scenes/tests/test_rules.tscn` | 72 reglas del GDD y de misiones | `RESULTADO: OK`, exit 0 |
| `godot --headless res://scenes/tests/test_smoke.tscn` | Suelo, fantasma que se mueve, pasos y piezas sobre zona caminable | `RESULTADO: OK`, exit 0 |
| `godot --headless res://scenes/tests/test_furniture.tscn` | Muebles por sala, capa 2, sin paredes | `RESULTADO: OK`, exit 0 |
| `godot --headless res://scenes/tests/test_phone_view.tscn` | Teléfono visible y su pantalla | `RESULTADO: OK`, exit 0 |
| `godot --headless --quit-after 200 res://scenes/main.tscn` | Arranque de la partida | 0 líneas con `ERROR` |
| `godot --headless res://scenes/tests/diag_points.tscn` | Diagnóstico: suelos y malla bajo cada punto | Informativo |

**Patrón de las pruebas:** escena `.tscn` con un nodo cuyo script extiende `Node`. En `_ready()` corre las comprobaciones e imprime `ok   - …` o `FAIL - …`, luego `RESULTADO: OK` o `RESULTADO: N FALLOS`, y termina con `get_tree().quit(0 o 1)`. Para el autoload se usa `get_node("/root/Game")`.

---

## 3. Lecciones aprendidas (no repetir)

| # | Hallazgo | Regla |
|---|---|---|
| L1 | Las alturas de los puntos de interés de PoliMap son de **etiquetas flotantes**, no del piso | Colocar todo con `_walkable(p)` de `main.gd` |
| L2 | Consultar la malla antes de su primera sincronización da un error y puntos falsos | Esperar `NavigationServer3D.map_get_iteration_id(map) > 0` |
| L3 | El sur del bloque (z < −7) **no tiene malla de navegación** | No poner nada jugable ahí |
| L4 | `var x := dic["k"]` y los valores de `Game.preset()` fallan con "Cannot infer the type" | Declarar el tipo explícito: `var x: float = …` |
| L5 | `Game` no se ve por nombre desde scripts `SceneTree` | Las pruebas extienden `Node` y usan `/root/Game` |
| L6 | Las pruebas headless **no renderizan** | Lo visual se verifica con capturas (tarea D5) o jugando |
| L7 | Los muebles se colocan después de las misiones, y se quitan los que quedan a menos de 1 m de una pieza | Mantener ese orden en `start_game()` |
| L8 | El fantasma tiene `collision_mask = 1` y los muebles están en la capa 2 | No poner obstáculos jugables en la capa 1 sin rehornear la malla |

---

## 4. Brechas detectadas entre el GDD y el código

Comprobadas con `grep` en el código actual. Son la base del bloque B.

| Brecha | GDD | Evidencia en el código |
|---|---|---|
| La música no frena al fantasma | 6.4: "el fantasma no puede acercarse durante un tiempo limitado" | `ghost.gd` no menciona `music` |
| Esconderse funciona en cualquier lugar y al instante | 6.6: rincones, aulas a oscuras, detrás de mobiliario; el fantasma pierde al jugador tras 5 s | No hay escondites; `stealth_timer` de `student.gd` no se usa fuera de ese archivo |
| El aprendizaje de escondites no está conectado | 9.3: tras 3 escapes en la misma zona, revisa ese escondite | Nadie llama a `record_escape`; `escapes_by_zone` solo se incrementa |
| No hay relojes en la pared | 6.9: uno por piso, junto a la escalera, con campanada | No existe ningún reloj 3D |
| No hay menú de pausa | 11 | No existe |
| Solo hay un sonido (ambiente) | 12 | 1 archivo `.ogg` en `assets_externos/` |
| La reaparición no cambia la ruta | 6.10: el edificio cambia tras la muerte | `respawn()` solo mueve al estudiante y recarga 30 % |

---

## 5. Restricciones técnicas

1. **Construir por código.** Nada de escenas armadas a mano en el editor que no se puedan revisar como texto. Los nodos nuevos se crean en `main.gd` o en el script de su sistema.
2. **Assets:** solo CC0 o licencia compatible, **verificada en la página de origen**. Modelos en GLB, audio en OGG. Cada asset va en `juego/assets_externos/{modelos,sonido}/` con una fila en `FUENTES_Y_LICENCIAS.md` (archivo, URL, licencia). Nada de Unity Asset Store.
3. **Textos al jugador en español.** Identificadores y comentarios siguen el estilo de cada archivo.
4. **Rendimiento:** 60 FPS en una PC modesta (GDD 15). Como máximo 4 luces con sombra activas a la vez.
5. **Capas de colisión:** 1 = mapa y piezas activas; 2 = mobiliario. Si agregás una capa nueva, documentala en `juego/README.md`.
6. **Test-first** para toda lógica comprobable: escribir la prueba, verla fallar (RED), implementar y verla pasar (GREEN).
7. **No romper** las pruebas de 2.5.

---

## 6. Tareas

Formato de cada tarea: **Problema** (con evidencia), **Requisito** (con referencia al GDD), **Archivos**, **Implementación**, **Prueba** y **Hecho cuando**.

### Bloque A — Bloqueantes (que la demo se pueda completar)

#### A1. Prueba de partida completa

- **Problema:** nadie completó los 8 pasos seguidos. Cada misión se probó por separado.
- **Requisito:** GDD 8.2. La ruta se completa en orden y termina en victoria.
- **Archivos:** nuevos `scripts/tests/test_full_run.gd` y `scenes/tests/test_full_run.tscn`.
- **Implementación:**
  1. Instanciar `main.tscn` con `Game.show_menu_on_load = false`, después de `Game.reset()`.
  2. Esperar a que `main.student` exista y la malla esté sincronizada (L2).
  3. Para cada paso, en orden: teletransportar al estudiante junto a cada pieza de su misión y resolverla con la API pública:
     - `start_search` / `finish_search` sobre el punto correcto (en el paso 6 con la linterna encendida);
     - `answer(índice correcto)`;
     - el sigilo, alcanzando `goal()` con el fantasma en `VIGILIA`;
     - `press(0..2)` dentro de la ventana de 45 s;
     - `answer_text(respuesta correcta)`;
     - `submit_code(Game.secret_code)`;
     - la salida.
  4. Escuchar `Game.night_ended`.
- **Prueba:** comprobar que `Game.night_ended` emite `true`, que `Game.tools_collected == 5` y que `Game.completed_steps.size() == 8`. Además, comprobar que un paso fuera de orden no se completa.
- **Hecho cuando:** `test_full_run.tscn` sale con exit 0 y `RESULTADO: OK`.

#### A2. Alcanzabilidad desde el spawn

- **Problema:** un punto sobre la malla puede estar en una isla desconectada.
- **Requisito:** GDD 6.11 ("ningún acceso es imposible de completar").
- **Archivos:** `scripts/tests/test_smoke.gd`, más arreglos en `main.gd` si algo falla.
- **Implementación:** para cada pieza de misión, cada zona segura y la puerta de salida, calcular `NavigationServer3D.map_get_path(map, spawn, destino, true)`.
- **Prueba:** el camino no está vacío y su último punto queda a 0.5 m o menos del destino.
- **Hecho cuando:** todas las piezas, zonas y la salida son alcanzables. Si una no lo es, moverla con `_walkable` hacia un punto alcanzable de la misma sala y anotarlo.

#### A3. El mobiliario no bloquea caminos

- **Problema:** los muebles (capa 2) chocan con el jugador, pero la malla se horneó sin ellos. Pueden cerrar puertas o pasillos.
- **Requisito:** spec S2 de `odd/tasks/juego-demo-misiones.md` ("no debe … bloquear el camino").
- **Archivos:** `scripts/tests/test_furniture.gd`, y `scripts/world/furniture.gd` si hay que corregir.
- **Implementación:** para cada camino de A2, recorrerlo cada 0.5 m con `PhysicsShapeQueryParameters3D` (una cápsula de radio 0.35 m y altura 1.8 m, `collision_mask = 2`).
- **Prueba:** ningún punto del camino se solapa con un mueble.
- **Hecho cuando:** 0 solapes. Si hay, quitar o mover el mueble y repetir.

#### A4. La ruta cambia de piso como pide el GDD

- **Problema:** según la tabla 2.4, los pasos 1, 4 y 7 están en el mismo nivel (~7 m), y los pasos 5, 6 y 8 en planta baja. El GDD 8.2 pide subir y bajar entre pisos.
- **Requisito:** GDD 8.2. El recorrido piso 3 → 4 → 2 → 1 → subsuelo → 3 → 1, con al menos 4 cambios de nivel.
- **Archivos:** `scripts/main.gd` (`DEMO_POINTS`, `SAFE_ZONES`, `ROUTE_ROOM_KINDS`) y `juego/README.md`.
- **Implementación:**
  1. Con `diag_points.tscn`, listar los niveles de suelo reales del bloque (hoy se ven en ~0, ~3, ~7, ~12.6, ~17, ~22 y ~27 m) y las salas caminables de cada uno (puntos de la malla agrupados por altura).
  2. Asignar a cada paso una sala de un nivel distinto, siguiendo el orden del GDD.
  3. Que cada nivel usado tenga una zona segura (GDD 6.5).
- **Prueba:** nueva comprobación en `test_smoke.gd` que calcule el nivel de suelo de cada paso y cuente los cambios de nivel entre pasos consecutivos.
- **Hecho cuando:** hay 4 cambios de nivel o más, y `README.md` incluye la tabla "paso → sala → nivel real".

### Bloque B — Mecánicas del GDD que faltan

#### B1. La música frena al fantasma

- **Problema:** la sección 4 lo documenta.
- **Requisito:** GDD 6.4.
- **Archivos:** `scripts/ghost/ghost.gd` y `scripts/tests/test_rules.gd`.
- **Implementación:** si `target.phone.music_on` es verdadero y `dist < MUSIC_REPEL_M` (propuesta: 6 m), el fantasma no avanza hacia el estudiante. Retrocede hasta quedar a esa distancia y vuelve a `VIGILIA` cuando la música se apaga. La música no lo hace desaparecer.
- **Prueba:** con el fantasma en `PERSECUCION` a 4 m y la música encendida, después de 60 cuadros de física la distancia no disminuyó. Con la música apagada, sí disminuye.
- **Hecho cuando:** la prueba pasa y el HUD muestra que la música está activa y su enfriamiento.

#### B2. Escondites reales

- **Problema:** C esconde al estudiante en cualquier lugar.
- **Requisito:** GDD 6.6: detrás de pizarras, bajo mesas de laboratorio, en cubículos o en el depósito.
- **Archivos:** nuevo `scripts/world/hide_spot.gd` (`class_name HideSpot`, extiende `Area3D`), más `main.gd`, `student.gd` y `phone.gd`.
- **Implementación:**
  1. Colocar al menos 2 escondites por sala de la ruta. Pueden usar muebles de capa 2 o puntos propios, ubicados con `_walkable`.
  2. `phone.set_hiding(true)` solo funciona dentro de un `HideSpot`. Fuera de uno, el HUD dice "No hay dónde esconderse aquí".
  3. Al esconderse, la cámara baja a 0.9 m y el movimiento se bloquea hasta salir con C.
- **Prueba:** fuera de un escondite, `set_hiding` no cambia el estado. Dentro, sí. Con la batería en 0, no funciona en ningún lado.
- **Hecho cuando:** las pruebas pasan y cada sala de la ruta tiene 2 escondites o más.

#### B3. El fantasma pierde al jugador escondido a los 5 s

- **Problema:** hoy lo pierde al instante.
- **Requisito:** GDD 6.6: el fantasma pierde al jugador tras 5 s sin verlo, si está escondido y en silencio.
- **Archivos:** `ghost.gd`, `student.gd` y `test_rules.gd`.
- **Implementación:** mientras el estudiante está escondido y en silencio, el fantasma en `PERSECUCION` sigue yendo a su última posición conocida durante 5 s. Si en ese tiempo llega a menos de 1 m del escondite, lo encuentra (contacto). Si no, pasa a `REGRESO`.
- **Prueba:** escondido a 8 m, el fantasma no lo toca en 5 s y luego pasa a `REGRESO`. Escondido a 1.5 m, lo encuentra.
- **Hecho cuando:** las pruebas pasan.

#### B4. Aprendizaje de escondites

- **Problema:** `record_escape` nunca se llama.
- **Requisito:** GDD 9.3: tras 3 escapes en la misma zona, el fantasma revisa ese tipo de escondite.
- **Archivos:** `ghost.gd`, `hide_spot.gd` y `test_rules.gd`.
- **Implementación:** cuando el fantasma pasa a `REGRESO` porque el jugador se escondió con éxito, llamar a `record_escape(hide_spot.zone_id)`. Con 3 escapes o más en esa zona, en `VIGILIA` visita los escondites de esa zona, y si el jugador está dentro, lo encuentra.
- **Prueba:** después de 3 `record_escape("lab")`, el próximo destino de patrulla en esa sala es un `HideSpot` de "lab".
- **Hecho cuando:** la prueba pasa.

#### B5. Relojes de pared con campanada

- **Requisito:** GDD 6.9: un reloj análogo por piso, junto a la escalera, y una campanada en todos los relojes al cambiar de tramo.
- **Archivos:** nuevo `scripts/world/wall_clock.gd` (`class_name WallClock`), y `main.gd`.
- **Implementación:** esfera (cilindro plano) con aguja horaria y minutera, cuya rotación sale de `Game.game_minutes + Game.lost_minutes`. Un reloj por nivel usado en la ruta, en una pared cerca de la escalera, encontrada con un rayo horizontal desde un punto caminable. Campanada (`AudioStreamPlayer3D`) a las 11:00 p. m., 1:00 a. m. y 2:00 a. m.
- **Prueba:** en el minuto 0 la aguja horaria apunta a las 10. En el minuto 300, a las 3. La campanada se dispara una sola vez por cambio de tramo.
- **Hecho cuando:** las pruebas pasan y hay un reloj por nivel de la ruta.

#### B6. La muerte cambia la ruta

- **Requisito:** GDD 6.10: el edificio cambia tras la muerte.
- **Archivos:** `main.gd`, `ghost.gd` y `student.gd`.
- **Implementación:** al morir: fundido a negro de 1 s, mensaje "Te alcanzó. Perdiste N minutos." (con N tomado de `preset()["lost_minutes_on_death"]`), reaparición con `respawn()`, y el fantasma reubicado en la zona más lejana de la zona segura de reaparición, con su `home_position` cambiada.
- **Prueba:** después de `on_player_died()`, `lost_minutes` sube según la dificultad, el estudiante queda en `last_safe_position`, y el fantasma está a 15 m o más.
- **Hecho cuando:** las pruebas pasan.

### Bloque C — Sensación de juego

#### C1. Sonido

Assets CC0 en `assets_externos/sonido/`, con su fila en `FUENTES_Y_LICENCIAS.md`. Reproducción en `main.gd` o en el script del emisor.

| Sonido | Disparador | Tipo de reproductor | Detalle |
|---|---|---|---|
| Pasos del estudiante | Moverse sobre el suelo | `AudioStreamPlayer3D` en el estudiante | Intervalo de 0.5 s caminando y 0.32 s corriendo |
| Voz del fantasma | `VIGILIA` | `AudioStreamPlayer3D` en el fantasma | Susurro "vuelvo en 5 minutos", cada 8–15 s al azar |
| Grito o drone | Entrar en `PERSECUCION` | `AudioStreamPlayer3D` | Una vez por persecución |
| Latido | Fantasma a 10 m o menos | `AudioStreamPlayer` | Volumen y ritmo crecen al acercarse |
| Música del teléfono | `phone.music_on` | `AudioStreamPlayer3D` en el teléfono | En bucle mientras está activa |
| Campanada | Cambio de tramo | `AudioStreamPlayer3D` en cada reloj | B5 |
| Acierto y error | Misión resuelta o fallo | `AudioStreamPlayer` | Cortos, de menos de 1 s |

- **Prueba:** en una prueba headless, cada disparador pone `playing = true` en el reproductor correspondiente.
- **Hecho cuando:** los 7 sonidos existen, tienen su licencia anotada y la prueba pasa.

#### C2. Fantasma legible

- **Archivos:** `ghost.gd`.
- **Implementación:**
  - Reemplazar la cápsula por una silueta humanoide: modelo CC0 en GLB, o malla compuesta de cabeza, torso con capucha y sin piernas.
  - Agregar una animación de flotar (oscilación en Y de 5 cm a 0.5 Hz).
  - Las luces a 6 m o menos parpadean (B-C3).
  - Al tocar al estudiante, sacudida de cámara de 0.3 s y viñeta roja de 0.5 s.
- **Hecho cuando:** la captura de D5 lo muestra distinguible contra la oscuridad a 8 m.

#### C3. Iluminación de terror

- **Archivos:** `main.gd` (`_build_night()` y una función nueva `_place_corridor_lights()`).
- **Implementación:**
  - Tubos fluorescentes (`OmniLight3D` sin sombra, color frío) cada 6–8 m sobre puntos caminables de los pasillos.
  - Un 30 % de ellos parpadea al azar.
  - Luces de emergencia rojas cerca de la escalera de cada nivel.
  - Las salas sin zona segura quedan sin luz propia.
  - La opción "reducir parpadeos" (D3) desactiva el parpadeo.
- **Hecho cuando:** hay un máximo de 4 luces con sombra, en la sala más cargada se mantienen 60 FPS, y la linterna es necesaria en las salas de los pasos 2, 4 y 6 (la captura de D5 lo confirma).

#### C4. Feedback de misión

- **Archivos:** `scripts/missions/*.gd` y `hud.gd`.
- **Implementación:**
  - La pieza mirada se resalta (emisión ×2).
  - Barra de progreso en el HUD para la búsqueda de 1.5 s y para la ventana de 45 s de los interruptores.
  - Sonido de acierto o error (C1).
  - Mensaje de 2 s con el resultado.
- **Hecho cuando:** cada tipo de misión muestra su progreso sin texto largo.

### Bloque D — Pulido

#### D1. Menú de pausa

- **Archivos:** `scripts/ui/menu.gd` y `main.gd`.
- **Implementación:** Esc abre la pausa (`get_tree().paused = true`, menú con `PROCESS_MODE_ALWAYS`) con estas opciones: Continuar, Reiniciar, Opciones (D3) y Menú principal. El reloj de la noche se detiene en pausa.
- **Prueba:** con pausa, `Game.game_minutes` no avanza.

#### D2. Mobiliario y pizarras

- **Archivos:** `scripts/world/furniture.gd`.
- **Implementación:** revisar con capturas (D5) que sillas y escritorios estén orientados hacia la pizarra (hoy se asume que miran hacia +Z). Agregar una pizarra por aula y en la sala de estudio, en la pared encontrada con un rayo horizontal.
- **Hecho cuando:** las capturas muestran filas orientadas y una pizarra visible.

#### D3. Opciones y accesibilidad

- **Requisito:** GDD 11.
- **Implementación:** opciones de sensibilidad del ratón (0.001–0.005), volumen general, reducir parpadeos (C3) y subtítulos para la voz del fantasma. Guardar con `ConfigFile` en `user://opciones.cfg`.
- **Prueba:** cambiar una opción, recargar `ConfigFile` y obtener el mismo valor.

#### D4. Limpieza de restos de PoliMap

- **Implementación:** antes de borrar, comprobar con `grep -rn` que nada del juego referencia el archivo. Candidatos:
  - `scenes/Menus/` (el menú móvil `MobileGameMenu/game_menu.gd` tira un error en el editor por falta de `virtual_joystick`);
  - `scenes/Character/`, `scenes/NavigationTest/`, `scenes/world.tscn*`, `scenes/Scenary/*.tmp`;
  - `scripts/player/player_3d.gd`, `scripts/player/rogue.gd`, `scripts/Controllers/`.
- **Hecho cuando:** el editor abre sin errores rojos y todas las pruebas siguen en verde.

#### D5. Capturas de verificación visual

- **Archivos:** nuevos `scripts/tests/capture_views.gd` y `scenes/tests/capture_views.tscn`. Esta escena corre **con ventana**, no en headless.
- **Implementación:** cámara en posiciones fijas (cada sala de la ruta, un pasillo y el teléfono subido). Esperar 30 cuadros y guardar `get_viewport().get_texture().get_image().save_png("user://capturas/<nombre>.png")`.
- **Hecho cuando:** las capturas existen y se revisaron para C2, C3, D2 y la legibilidad del teléfono.

#### D6. Ajuste de dificultad con jugadores

- **Implementación:** de 2 a 3 personas juegan en Normal. Anotar el tiempo total, las muertes, la batería mínima y en qué paso se trabaron. Ajustar solo valores marcados como "propuesta" en el GDD.
- **Hecho cuando:** la duración media en Normal está entre 20 y 25 minutos, y cada ajuste queda anotado con el valor anterior y el nuevo.

---

## 7. Flujo de trabajo

1. Correr todas las pruebas de 2.5 y anotar el resultado de partida.
2. Ejecutar las tareas en orden: A1–A4, B1–B6, C1–C4, D1–D6.
3. Por cada tarea: prueba en RED, implementación, prueba en GREEN, y todas las pruebas de 2.5 más las nuevas.
4. Si una prueba anterior se rompe, arreglarla antes de pasar a la siguiente tarea.
5. Al terminar un bloque, correr `main.tscn` con 0 líneas de `ERROR`.
6. Al final, capturas (D5) y prueba con jugadores (D6).

---

## 8. Criterios de aceptación de la demo

| # | Criterio | Cómo se verifica |
|---|---|---|
| 1 | Las pruebas de 2.5 y las nuevas pasan | Exit 0 y `RESULTADO: OK` en todas |
| 2 | La partida arranca sin errores | `main.tscn` con 0 líneas de `ERROR`; el editor sin errores rojos |
| 3 | Se completa de principio a fin | `test_full_run.tscn` (A1) y una partida jugada |
| 4 | Todo es alcanzable y nada bloquea caminos | A2 y A3 |
| 5 | La ruta cambia de nivel 4 veces o más | A4 |
| 6 | Cada paso es una misión con mecánica propia | Revisión de `scripts/missions/` |
| 7 | La música, los escondites y las zonas seguras permiten escapar | B1, B2, B3 |
| 8 | El fantasma aprende escondites | B4 |
| 9 | Hay un reloj por nivel con campanada | B5 |
| 10 | Morir cuesta tiempo según la dificultad y cambia la ruta | B6 |
| 11 | Están los 7 sonidos | C1 |
| 12 | El fantasma se distingue en la oscuridad y la linterna es necesaria | Capturas de D5 |
| 13 | Hay pausa, opciones y pantallas de fin | D1 y D3 |
| 14 | 60 FPS en la sala más cargada | Monitor de Godot |
| 15 | Dura entre 20 y 25 minutos en Normal | D6 |
| 16 | Todos los assets tienen licencia verificada | `FUENTES_Y_LICENCIAS.md` |

---

## 9. Informe final

Entregar en `juego/INFORME_DEMO.md`:

1. **Resumen:** qué quedó jugable y qué no, en 5 líneas como máximo.
2. **Tabla de tareas:** ID, estado (hecha, parcial o no hecha), evidencia (prueba y su línea `RESULTADO`, o captura) y archivos tocados.
3. **Ruta final:** paso, sala, nivel real, tipo de misión, posición y zona segura del nivel.
4. **Valores cambiados:** constante, valor anterior, valor nuevo y motivo.
5. **Decisiones** donde el GDD no decía nada.
6. **Riesgos y pendientes**, separando lo verificado con pruebas, lo verificado con capturas y lo verificado jugando.
7. **Assets nuevos**, con su URL y licencia.
8. **Cómo correr** el juego y las pruebas, si cambió algo.
