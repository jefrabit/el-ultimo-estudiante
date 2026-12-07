# El Último Estudiante — proyecto Godot (EPIS, Universidad Nacional del Altiplano, Puno)

Diseño de referencia: [`../docs/gdd/GDD_poliupe.md`](../docs/gdd/GDD_poliupe.md).
Motor: Godot 4.7.2. Mapa: el pabellón nuevo de la EPIS (`scenes/mapa/edificio_real.tscn`). Los restos de PoliMap (MIT) se listan en «Cambios sobre PoliMap».

## Cómo correr

Desde la raíz del repositorio (`proyectoUE/`), con Godot 4.7.2. Antes de la primera prueba en una copia limpia, importa los recursos una vez: `godot --headless --path juego --import`.

```bash
# Juego (con ventana)
godot --path juego res://scenes/main.tscn

# Una prueba (sin ventana). Correcta si sale con código 0 y la última línea es "RESULTADO: OK"
godot --headless --path juego res://scenes/tests/test_rules.tscn

# Todas las pruebas, en serie, con el código de salida de cada una
for f in juego/scenes/tests/test_*.tscn; do n=$(basename "$f" .tscn); godot --headless --path juego "res://scenes/tests/$n.tscn" > "$TMPDIR/$n.log" 2>&1; echo "$n exit=$? $(grep -h RESULTADO "$TMPDIR/$n.log" | tail -1)"; done

# Arranque sin errores: la escena principal y el editor
godot --headless --path juego res://scenes/main.tscn --quit-after 300 > "$TMPDIR/main.log" 2>&1; grep -c "SCRIPT ERROR" "$TMPDIR/main.log"
godot --headless --path juego --editor --quit > "$TMPDIR/editor.log" 2>&1; grep -c "^ERROR" "$TMPDIR/editor.log"

# Capturas (con ventana; no sirve headless): escribe en user://capturas y hay que copiarlas a juego/capturas/
DISPLAY=:1 godot --path juego res://scenes/tests/capture_views.tscn
```

Las capturas salen con el código del recinto: `N3-SALATRABAJO.png`, `N3-R01.png`, `N4-SECRETARIA.png`, `N2-DATACENTER.png`, `N1-AULA01.png`, `SS-DEPLIMPIEZA.png`, `N1-HALL.png` (letrero dorado), además de `escalera_N1-N2.png`, `fachada_exterior_25m.png`, `pasillo_*.png`, y las vistas de fantasma, teléfono, objetos y puerta de servicio. La cámara queda a 1.6 m, en el punto de la sala más alejado de sus muros, mirando al centroide. Los PNG con nombres antiguos (`sala_estudio.png`, `caec.png`…) son de una ejecución anterior.

Las pruebas no esperan entrada: cada una imprime `ok`/`FAIL` por comprobación y termina con `RESULTADO: OK` o `RESULTADO: N FALLOS`. El aviso `resources still in use at exit` al cerrar es una fuga al apagar, no un fallo de la prueba.

Suites (27), agrupadas por el paso del GDD que cubren:

- **Reglas y tiempo:** `test_rules` (reglas del GDD y de misiones; duración de la noche 20–40 min en cada dificultad, GDD 18), `test_fantasma` (tramos del fantasma por reloj, GDD 5, 6.9), `test_telefono` (batería, pulso y resistencia, GDD 6.1, 6.3, 6.12, 6.13), `test_escaleras` (subir y bajar cada tramo con el movimiento real).
- **Mundo y mobiliario:** `test_smoke` (mapa, suelo, alcanzabilidad de los 8 pasos), `test_furniture` (muebles por sala, sin solapes, cifras por densidad, S10), `test_mundo` (zonas seguras, relojes, cambios del edificio tras la muerte), `test_texturas`, `test_modelos`, `test_interfaz`.
- **Ruta y misiones:** `test_full_run` (partida completa, 8 pasos en orden), `test_misiones_1_4`, `test_misiones_5_8`, `test_breakers` (panel de breakers, S9), `test_opcionales` (alcance y mobiliario de las 8 opcionales), `test_opcionales_pistas` (cada opcional por su mecánica y su pista).
- **Accesos:** `test_accesos` (llaves, código, dos salidas), `test_accesos_tiempo` (acceso por tiempo de la puerta de servicio y presets con muertes, S11).
- **Escondites y fantasma en escena:** `test_bloque_b` (música, escondites, pérdida a los 5 s, relojes, muerte), `test_bloque_c` (sonidos, silueta y sacudida, luces, HUD).
- **Audio, narrativa, menús:** `test_audio` (capas, sucesos y tensión, GDD 12), `test_narrativa` (intro, notas, finales, muerte), `test_interfaz`, `test_opciones` (D3), `test_pause` (D1), `test_phone_view` (teléfono visible).

### Cambios del 2026-12 (duración y regresión)

- `REAL_SECONDS_PER_GAME_MINUTE` pasa de 9 a 8 s: la noche completa dura 40 min reales en los tres presets (antes 45). Ver la fórmula en `INFORME_DEMO.md`, sección 3.

Controles: WASD/flechas para moverse, Shift para correr, E para interactuar, Q música del teléfono, F linterna, C esconderse (solo dentro de un escondite; dentro no te puedes mover hasta volver a pulsar C), Esc libera el ratón.

## Estructura

| Carpeta | Contenido |
|---|---|
| `scripts/game/` | `game.gd` (autoload `Game`: reloj, dificultad, ruta de la demo), `phone.gd` (batería = vida) |
| `scripts/player/` | `student.gd`: movimiento, cámara, interacción, zona segura, contacto con el fantasma |
| `scripts/ghost/` | `ghost.gd`: director, vigilia, acecho, persecución, regreso, aprendizaje de escondites |
| `scripts/world/` | `safe_zone.gd` (zonas seguras y su puerta, T4), `building_changes.gd` (barricadas tras la muerte y ascensor, T4), `interactable.gd` (pasos de la ruta), `hide_spot.gd` (escondites, B2), `wall_clock.gd` (relojes de pared, B5; `ring()` público) |
| `scripts/hud/` | `hud.gd`: batería, reloj y mensajes |
| `scripts/main.gd` | Monta mapa, estudiante, fantasma, puntos de la demo y HUD |
| `scripts/tests/` | Pruebas de reglas y de humo |
| `scripts/world/building/` | Constructor del edificio real (T1): datos, regularización, muros, losas y API por recinto |
| `data/edificio/` | Copias de `docs/edificio/datos/recintos.json` y `puertas_propuesta.json` (ver abajo) |
| `scenes/mapa/edificio_real.tscn` | Edificio real de la Facultad, construido al arrancar (no es la escena principal todavía) |
| `scenes/mapa/poli_bloco_c.tscn` | Resto de PoliMap (copia de PoliBlocoC sin puntos de interés ni portales). El juego no la carga; la usan `test_texturas`, `test_furniture` y `diag_points` |
| `assets_externos/` | Sonido y modelos CC0, con `FUENTES_Y_LICENCIAS.md` |
| `data/edificio/` | Edificio real (copias de `docs/edificio/datos/`) |
| `data/maps`, `data/pois`, `data/portals`, `data/example` | Restos de PoliMap sin uso en el juego; pendientes de retirar (T4) |
| `assets/`… | Recursos de PoliMap (MIT, ver `LICENSE`) |

## Edificio real (T1, odd/tasks/edificio-real.md, S1, S2, S4)

- **Fuente de datos.** `data/edificio/recintos.json` y `data/edificio/puertas_propuesta.json` son copias de `docs/edificio/datos/`. La fuente de verdad sigue siendo `docs/`: si cambian, se vuelven a copiar aquí (las copias son idénticas por hash).
- **Constructor.** `scenes/mapa/edificio_real.tscn` lee las copias y arma los 5 niveles (SS a N4; la azotea no está en el dato). Sus constantes documentan el mapeo: plano x (Este) → +X, plano y (Norte) → −Z, metros; NPT 0.00 / 3.50 / 7.00 / 10.50 / 14.00; losa de 0.25 m bajo el NPT; muros de 3.25 m.
- **Port del visor.** Regularización de la planta (juntar esquinas, cerrar T, reparar polígonos, vestíbulos y reproyección de puertas), los tres parches manuales (sala de trabajo N3 al hall, entrada de SS-R01, entrada de los ascensores al oeste), muros con vanos y losas con hueco de escalera. Verificado contra el visor con Node: vértices a 3·10⁻⁶ m y centros de puerta a 2·10⁻⁶ m.
- **Colisión.** Muros y losas son `StaticBody3D` en la capa 1 (`WALL_MASK`).
- **API por código de recinto** (`building_builder.gd`): `room_center(codigo)`, `room_polygon(codigo)`, `room_level(codigo)`, `rooms_on(nivel)`, `level_y(nivel)`, `doors_of(codigo)`, `wall_segments(nivel)`, `stair_polygons(nivel)` y `elevator_polygon(nivel)` (ganchos para T2). Cada recinto también es un nodo `Recintos/<codigo>` con metadatos.
- **Diferencias deliberadas con el visor:** las puertas exteriores sí abren vano (el visor las deja cerradas); los muros miden 3.25 m, no 2.70 m; un solape colineal se construye una sola vez; en un empate de vano se elige el muro que comparte el recinto de la puerta.
- **Prueba:** `godot --headless --path juego res://scenes/tests/test_edificio.tscn` (construcción en menos de 2 s, 86 recintos, losas, vanos, muros, duplicados, centros, hueco de escalera, ascensor sin hueco, escaleras, navegación y ganchos).

### Escaleras, navegación y vanos (T2)

- **Escaleras** (`building_stairs.gd`, port de la escalera de lámina del visor): cada par SS–N1, N1–N2, N2–N3 y N3–N4 tiene dos tramos de 10 contrapasos de 0.175 m, un descanso a media altura (N1-R03 para SS), una franja de piso en la cota del nivel y un muro central entre carriles. Un CharacterBody3D real sube y baja cada tramo (`test_edificio`). La colisión es una rampa invisible por tramo; los escalones son mallas sin colisión.
- **Reglas de muro de escalera:** sin muro entre la caja y su descanso; los muros del descanso bajan media planta; los lados abiertos hacia la circulación no tienen muro y llevan baranda de 0.95 m donde el lado de la escalera tiene desnivel (la baranda se apoya en el piso del nivel, para no tapar la entrada de abajo). El elevador no tiene hueco en la losa (fuera de servicio, GDD).
- **Enlaces de navegación:** cada tramo tiene dos `NavigationLink3D` bidireccionales (franja de abajo ↔ rellano y rellano ↔ franja de arriba). Cada vano del dato (84 con sala a cada lado) tiene además un enlace bidireccional de un lado al otro, a 0.5 m de la cara del vano. Todos se anclan al punto de la malla horneada más cercano después de la primera sincronización. Las rampas siguen horneadas para el movimiento local; la conexión entre salas no depende del horneado de un vano estrecho.
- **Malla de navegación:** horneada al arrancar desde los muros, losas y escaleras de capa 1, con el radio del fantasma (0.4 m, alto 1.8 m) y celda de 0.025 m (ver `navigation_ready()` y `navigation_is_ready()`). Tarda unos 1.8 s.
- **Vanos:** todo vano del juego mide al menos 1.00 m (`Data.ANCHO_MINIMO_JUEGO_M`; C-24 pone en duda los vanos de menos de 1 m). Un vano más estrecho del dato se ensancha alrededor de su centro, a lo largo de su muro; el dato de `docs/` y de `data/edificio/` no cambia. Son 61 vanos (ids únicos, con su ancho original en `stats().puertas_ensanchadas`), entre ellos N1-P08 (0.55 → 1.00), N1-P09 y SS-P07 (0.60 → 1.00) y N2-P14 (0.85 → 1.00). Un muro que cruza la línea del vano se corta también; el defecto en T de SS-P07 recibe un pasillo de 1 m (`VANOS_CON_PASILLO`).
- **Desvíos del visor:** el corte N1 del visor (muro de la caja de SS baja a 1.70 m) se abre en vez de bajarse, porque un muro a 1.70 m bloquea a 1.1 m de altura; los muros de la caja de N2–N4 no bajan (solo los del descanso), porque el muro de la caja tapaba la puerta de N1; el muro central no baja; los tramos llevan un llano de 0.35 m en cada extremo; la franja de N2 mide 0.38 m (en vez de 0.6) para que ningún tramo supere 42°; el carril sur de N4 queda vacío (la rampa a la azotea está fuera de la ruta) y una pared lo separa de la franja.
- **Pendientes y huellas:** la caja de N2 mide 2.67 m, así que sus tramos quedan a 42°; las huellas de los contrapasos miden 0.21–0.26 m, menos que los 0.30 m mínimos (C-22), porque las cajas tienen 2.7–3.2 m de ancho.
- **Excepciones de la prueba:** N1-R01 y N1-R02 no tienen puerta ni en la lámina ni en `puertas_propuesta.json`; la prueba los lista y no los exige.
- **Salas sin alcance a pie con radio 0.4 m** (pendiente de decisión del padre): N2-S03 (su acceso es una garganta de ~1 m entre dos esquinas, que el agente de 0.4 m no pasa) y N2-GABINETE (radio inscrito 0.41 m, menor que el agente con su margen). Sus enlaces de puerta están puestos.

## Mapa: edificio real en el juego (T3, odd/tasks/edificio-real.md, S3, S5-S7)

El juego corre en `scenes/mapa/edificio_real.tscn` (constructor `scripts/world/building/building_builder.gd`). Ningún punto del juego usa coordenadas de PoliMap: cada lugar se nombra por código de recinto (`docs/edificio/datos/recintos.json`) y el constructor da su posición (`room_center`, `doors_of`, `level_y`, `stair_route`, `stair_polygons`). `main.gd` resuelve los pasos en `ROUTE_PLACES`, las zonas en `SAFE_ZONES` y los pisos con `level_y`.

| Uso | Recinto (puerta) | Nota |
|---|---|---|
| Inicio y spawn (P3) | N3-SALATRABAJO | Sala de Trabajo para estudiantes; zona segura |
| Paso 2, laboratorio (P3) | N3-R01 | S5 |
| Paso 3, secretaría (P4) | N4-SECRETARIA | sigilo; sin 2 escondites (ver Estado) |
| Paso 4, data center (P2) | N2-DATACENTER | panel de breakers (S9) |
| Paso 5, circuito (P1) | N1-AULA01 | |
| Paso 6, sótano | SS-DEPLIMPIEZA | búsqueda con linterna (S6) |
| Paso 7, código (P3) | N3-SALATRABAJO | pizarra, desplazada 1.5 m |
| Salida principal | N1-HALL (N1-P07) | puerta exterior de 1.2 m |
| Salida de servicio (S11) | N1-AULA02 (N1-P04) | segunda puerta exterior de N1; vano de 0.70 m en el dato, 1.00 m en el juego |
| Zonas seguras (GDD 6.5) | N1-AULA01, N2-OFDECANO, N3-SALATRABAJO, N4-SALAREUNIONES | sin sótano; cada zona cierra todas sus puertas y su recinto |
| Relojes (GDD 6.9) | al pie de cada escalera, pisos 1 a 4 | `CLOCK_STAIRS` |
| Opcionales (2 por piso) | N1-AULA02 y N1-HALL; N2-R02; N3-HALL y N3-R03; N4-HALL | `optional_missions.gd` (`room`, `offsets`) |

Escaleras: la huella y los extremos de cada tramo salen de `stair_polygons` y `stair_route`. Mobiliario, barricadas y luces de pasillo las respetan. `scripts/world/stair_ramps.gd` lo usa `furniture.gd` para la huella de cada tramo (se conserva). `scripts/world/building_textures.gd` es del PoliMap: solo lo carga `test_texturas`. El mapa `scenes/mapa/poli_bloco_c.tscn` solo lo usan pruebas.

## Cambios sobre PoliMap

- `scenes/mapa/poli_bloco_c.tscn` quita los nodos de puntos de interés y portales, y las texturas de fotos que no están en el repositorio. Así el mapa carga sin errores. La geometría y las colisiones se conservan.
- Se quitó el complemento `virtual_joystick` y el tema personalizado, que faltaban en el repositorio.

## Estado

Jugable de principio a fin en su lógica: menú con dificultad, noche oscura, partida que empieza en la Sala de Trabajo para estudiantes, objetivo visible, marcador dorado del paso siguiente, aviso `[E]` al mirarlo, zonas seguras con luz cálida y cargador, fantasma visible (aparece a las 11:00 p. m.), pizarra que pide el código de 4 dígitos (se deduce de los dígitos que deja cada misión en el mundo; el HUD no lo muestra), y pantallas de victoria y derrota.

Duración: una noche completa (10:00 p. m. a 3:00 a. m.) dura 40 min reales sin muertes en los tres presets; cada muerte la acorta (15, 30 o 45 min de reloj según el preset). La partida completa de 20–40 min (GDD 18) no está medida con personas; ver `INFORME_DEMO.md`, sección 3.

Todos los puntos (pasos, zonas seguras, props, spawn y fantasma) se colocan sobre la malla de navegación del mapa, porque las alturas de PoliMap son de etiquetas flotantes y no del piso.

Pruebas (desde `juego/`, cada una sale con `RESULTADO: OK` y código 0):
- `godot --headless res://scenes/tests/test_rules.tscn`: reglas del GDD y de misiones.
- `godot --headless res://scenes/tests/test_edificio.tscn`: edificio real (T1): 86 recintos por nivel, losas a su altura, vanos cruzables, muros bloqueantes sin duplicar, centros dentro de su polígono y construcción en menos de 2 s.
- `godot --headless res://scenes/tests/test_smoke.tscn`: suelo, fantasma, los 8 pasos sobre zona caminable, alcanzabilidad desde el spawn (A2), pisos de la ruta, zonas seguras por piso y piezas en el piso de su paso (A4).
- `godot --headless res://scenes/tests/test_furniture.tscn`: muebles por sala y capa 2; mobiliario real de `main.gd` sin solapes con los caminos (A3).
- `godot --headless res://scenes/tests/test_phone_view.tscn`: teléfono visible y su pantalla.
- `godot --headless res://scenes/tests/test_full_run.tscn`: partida completa resuelta en orden con la API de cada misión (A1).
- `godot --headless res://scenes/tests/test_bloque_b.tscn`: bloque B en la escena principal: música que frena al fantasma y HUD (B1), escondites (B2), pérdida a los 5 s (B3), aprendizaje de escondites (B4), relojes con campanada (B5) y muerte (B6).
- `godot --headless res://scenes/tests/test_bloque_c.tscn`: bloque C en la escena principal: sonidos CC0 con su disparo (C1), fantasma con silueta que flota y sacudida/viñeta al tocar (C2), luces de pasillo sin sombra, parpadeo cerca del fantasma y opción `Game.reduce_flicker` (C3), y barras de progreso, resaltado de la pieza mirada y resultados de 2 s con sonido (C4).
- `godot --headless res://scenes/tests/test_mundo.tscn`: zonas seguras por piso 1 a 4 y ninguna en el sótano (GDD 6.5), ocultas hasta entrar y visibles en Novato, puerta que se cierra por dentro y bloquea al fantasma, relojes junto a la escalera (GDD 6.9), cambio del edificio tras la muerte con todo alcanzable y ascensor fuera de servicio (T4).
- `godot --headless res://scenes/tests/test_accesos.tscn`: búsqueda con linterna en el sótano (GDD 8.2 paso 6, S4.6): a oscuras no se revisa, una caja vacía suena el error y la carpeta completa el paso; cinco herramientas con nombre y visual propio; línea de herramientas del HUD (T3a). La llave final es obligatoria en las dos salidas (T7d, GDD 6.8).
- `godot --headless res://scenes/tests/test_accesos_tiempo.tscn`: red de accesos con tiempo y llave (T7d, GDD 6.8, 6.9, 6.11, 6.12, 18): la puerta de servicio se niega sin la llave aunque esté en su tramo y nombra la llave; con la llave abre solo entre 12:00 a. m. y 2:00 a. m. (reloj con minutos perdidos); la principal abre con la llave a cualquier hora; en Novato, Normal y Pesadilla, con muertes, la red es alcanzable y completable, y con el tramo cerrado la principal sigue; aviso del punto, hoja, HUD, objetivo y registro.
- `godot --headless res://scenes/tests/test_misiones_5_8.tscn`: misiones 5-8 (mobiliario-y-misiones T4): circuito de la pizarra del Aula 01 (entradas con E, salida confirmada, error con 10 min; S4.5), búsqueda con linterna (S4.6), código de 4 dígitos en el mundo y no en el HUD (S4.7), sin ajedrez ni ping-pong (S7) y todos los sitios de la llave final alcanzables y libres de muebles (R2).
- `godot --headless res://scenes/tests/test_misiones_1_4.tscn`: misiones 1-3 de la ruta (mobiliario-y-misiones T3, S4.1-S4.3): búsqueda con post-it y terminal que entrega la llave del laboratorio, programa del laboratorio con la llave (error = 10 min) y sigilo con fantasma guardia y copia en la PC.
- `godot --headless res://scenes/tests/test_opcionales.tscn`: opcionales (GDD 6.8): reparto 2 por piso 1 a 4, alcance desde el spawn, escaleras y ruta, sin bloqueo, mobiliario sin tapar, una pista cobrada una vez, registro y Pesadilla.
- `godot --headless res://scenes/tests/test_opcionales_pistas.tscn`: cada opcional por su mecánica (un intento malo no la completa; el bueno la completa y muestra su pista en el HUD y en el registro) y las pistas citan datos reales del juego.
- `test_breakers`, `test_audio`, `test_escaleras`, `test_fantasma`, `test_interfaz`, `test_modelos`, `test_opciones`, `test_pause`, `test_telefono` y `test_texturas`: ver la sección "Suites" de arriba (una línea por prueba).
- Arranque: `godot --headless --quit-after 300 res://scenes/main.tscn` sin líneas `SCRIPT ERROR` ni `ERROR` (2026-12: 0 y 0).
- Diagnóstico de posiciones: `scenes/tests/diag_points.tscn` (informativo).

Pendiente de revisar jugando (no se puede validar sin verlo):
- **Correspondencia sala-piso:** los pisos son alturas medidas en la malla (ver tabla abajo). Que correspondan a los pisos 1–4 del GDD es una decisión: el GDD da el orden, no las alturas.
- **Props:** la mesa de ping pong y el ajedrez salieron de la escena (S2, S7) y sus modelos se borraron del repositorio (edificio-ambientado T4). Sus modelos y sonidos (`starting-position.glb`, `pieza_ajedrez.ogg`, `pingpong_rebote.ogg`) quedan en `assets_externos/` sin uso.
- **Valores:** dificultad, susto y drenaje son propuestas del GDD; ajustarlos jugando.
- **Arte:** personaje y fantasma son formas simples; no hay modelos finales ni sonidos de pasos o latido.

## Bloque B: mecánicas del GDD

- **Música (B1, GDD 6.4):** con la música encendida, el fantasma no se acerca a menos de 6 m (`MUSIC_REPEL_M` en `ghost.gd`); al apagarla vuelve a vigilia. El HUD muestra "Música activa" o el enfriamiento en segundos.
- **Escondites (B2, GDD 6.6):** 12 escondites, dos por sala de la ruta (estudio, laboratorios, aula y secretaría, depósito). Son volúmenes oscuros de 1.3 × 1.2 × 1.0 m, sin colisión física (capa 0): no cambian la malla ni bloquean caminos. El teléfono solo se esconde dentro de uno y con batería; al esconderse la cámara baja a 0.9 m.
- **Pérdida a los 5 s (B3):** escondido y en silencio, el fantasma en persecución va a la última posición conocida durante 5 s (a media velocidad) y luego vuelve a la sala. Si llega a 1 m del escondite, encuentra al jugador.
- **Aprendizaje (B4, GDD 9.3):** cada escape exitoso suma a la zona del escondite; con 3 o más, en vigilia el fantasma visita los escondites de esa zona y encuentra al jugador dentro.
- **Relojes (B5, GDD 6.9, T4):** un reloj de pared por piso 1 a 4 (0.03, 2.94, 6.74 y 21.90 m), en el muro a 5 m o menos del pie o nosing de la escalera de su piso (`main.gd`, `_place_wall_clocks`). El sótano no tiene escalera en el mapa y no lleva reloj. La campanada se llama con `WallClock.ring()`. Siguen `Game.game_minutes + Game.lost_minutes`; la campanada suena una vez al llegar a las 11:00 p. m., la 1:00 a. m. y las 2:00 a. m. (`AudioStreamPlayer3D` sin stream todavía: el sonido llega en C1).
- **Tramos del fantasma por reloj (S8, GDD 5, 6.9):** el tramo sale de la misma hora que muestran los relojes (`Game.ghost_tier()`, `Game.TIER_STARTS_MIN`): 0 ausente de 10:00 a 11:00 p. m.; 1 apariciones iniciales de 11:00 p. m. a 1:00 a. m.; 2 frecuentes de 1:00 a 2:00 a. m.; 3 máximo de 2:00 a 3:00 a. m. Las herramientas ya no cambian el tramo, y los minutos perdidos al morir sí cuentan. Cada cruce de hora emite `Game.ghost_tier_changed` y suena una vez en cada reloj (`WallClock.ring()` no repite un tramo).
- **Zonas seguras y puerta (T4, GDD 6.5):** una por piso 1 a 4 (`main.gd`, `SAFE_ZONES`), ninguna en el sótano. Cada una tiene una puerta (E): se cierra solo desde dentro y, cerrada, el fantasma no entra (espera fuera; `SafeZone.blocks_entry` lo usa en `ghost.gd`). La luz y la marca de la zona están ocultas hasta que el estudiante entra; en Novato se ven desde el inicio (GDD 6.12). Salas: piso 1 = Aula 01 (`planta_baja`); piso 2 = sala de servidores (`laboratorio_sistemas`; la oficina de coordinación no tiene sala propia en el mapa); piso 3 = sala de investigación (`sala_estudio`); piso 4 = secretaría y sala de reuniones (`caec`).
- **Cambios del edificio (T4, GDD 6.10, 6.12):** `building_changes.gd`. Una barricada (mueble CC0 de Kenney, `bookcaseClosed.glb`, con colisión) cierra un acceso; al morir se quita y otra vía se cierra. Antes de colocarla se comprueba sobre un grafo de rutas que los 8 pasos y las dos salidas siguen alcanzables. Al cambiar, el HUD lo anuncia con un subtítulo.
- **Ascensor (T4, GDD 6.11):** no es jugable. PoliBlocoC no trae ascensor, así que `building_changes.gd` pone uno cerrado con aviso «FUERA DE SERVICIO» junto al hall; usarlo avisa y su cuerpo bloquea el paso.
- **Muerte (B6, GDD 6.10):** fundido a negro de 1 s (capa `Fundido`), mensaje con los minutos perdidos (15, 30 o 45 según dificultad), reaparición en la última zona segura con 30 % de batería y el fantasma reubicado en el punto de la ruta o escondite más lejano de esa zona, que pasa a ser su casa.

Capas de colisión: no se agregó ninguna. Escondites y relojes no tienen colisión. Las puertas de zona segura, las barricadas y el ascensor usan la capa 1 (cuerpos estáticos).

## Ruta final de la demo (A4)

_Tabla histórica: las posiciones se midieron sobre PoliMap antes del edificio real. Los nombres actuales están en la tabla de nombres más abajo y en `ROUTE_PLACES` de `main.gd`._

Piso = altura del suelo bajo el punto (medida con la malla y un rayo, igual que `main.gd`). Las etiquetas de PoliMap no son pisos: por ejemplo, la sala de estudio tiene la etiqueta a 11.0 m, pero su piso está a 6.74 m.

| # | `step_id` | Sala (PoliMap) | Posición (x, z) | Piso real (m) | Piso GDD 8.2 | Misión | Zona segura del piso |
|---|---|---|---|---|---|---|---|
| 1 | `p3_sala_estudio_llave` | Sala de estudio (PPGEC) | (15.5, 6.37) | 6.74 | 3 | Búsqueda con pista (S4.1, GDD 6.8 búsqueda): 4 puntos, 1.5 s cada uno; el post-it da una clave de 3 dígitos y la terminal de la sala la pide; da la llave del laboratorio | `sala_estudio` (6.74) |
| 2 | `p3_laboratorio_herramienta` | Laboratorio de Física (C4) | (10.33, -4.09) | 6.74 | 3 | Académico (S4.2, GDD 6.8 académico): escribir lo que imprime un programa corto; error = 10 min; exige la llave del laboratorio | `sala_estudio` (mismo piso) |
| 3 | `p4_secretaria_herramienta` | Sala del CAEC | (0.09, 10.84) | 21.90 | 4 | Sigilo de ruta (S4.3, GDD 6.8 sigilo): el fantasma patrulla a mitad de camino; hay que esconderse (C) y llegar a la PC; E copia el archivo (llave del decano y disco); error = volver a la entrada | `caec` (21.90) |
| 4 | `p2_coordinacion_herramienta` | Laboratorio de Sistemas | (4.3, 17.2) | 2.94 | 2 | Panel de breakers (S9): deducir 0110 del esquema, 45 s | `laboratorio_sistemas` (3.33) |
| 5 | `p1_aula_herramienta` | Planta baja (aula) | (0.0, 0.0) | 0.03 | 1 | Circuito de la pizarra (S4.5): entradas A, B, C con E y salida confirmada; error = 10 min | `planta_baja` (0.03) |
| 6 | `subsuelo_almacen_herramienta` | Subsuelo (depósito) | (-11.0, 5.5) | -1.89 | subsuelo | Búsqueda con linterna entre 4 cajas (S4.6); a oscuras no se revisa | sin zona segura (GDD 6.5) |
| 7 | `p3_pizarra_codigo` | Sala de estudio (PPGEC) | (17.0, 10.0) | 6.75 | 3 | Escribir el código | `sala_estudio` |
| 8 | `p1_hall_salida` | Puerta principal | (-1.95, -0.67) | 0.03 | 1 | Salida | `planta_baja` |

- Cambios de piso entre pasos consecutivos: 6 (los pasos 1 y 2 están en el mismo piso, como en el GDD: piso 3 → piso 3).
- Decisión: el GDD no da alturas; los pisos 1, 2, 3, 4 y subsuelo se asignan por el orden de altura medido (0.03, 2.94, 6.74, 21.90, -1.89).
- Medido con `test_smoke.tscn`: todos los pisos usados son alcanzables desde el spawn; los pisos 1 a 4 tienen zona segura y el sótano no (GDD 6.5).
- Dato: el punto del Laboratorio de Física (C4) queda a 3.4 m de la etiqueta de PoliMap, que está sobre la malla caminable más cercana (medido con `scenes/tests/diag_points.tscn`: distancia 4.56 m desde la etiqueta de la sala). Revisar jugando si el jugador entiende que la pieza es del laboratorio.
- Dato: al colocar las piezas, `main.gd` ignora al estudiante, al fantasma y las piezas en el rayo que busca el piso (`_snap_exclusions`).

## Nombres de sala (edificio real, EPIS UNA Puno)

Solo cambian los nombres que ve el jugador (objetivo del HUD, registro del teléfono, textos de misión, notas y pistas). Los nombres vienen de los rótulos de `data/edificio/recintos.json` (`nombre_lamina`); los recintos sin rótulo se nombran por su tipo (laboratorio). Los `step_id`, los nombres de nodo y las pruebas siguen con los nombres internos.

| `step_id` | Nombre anterior (PoliMap) | Nombre que se muestra (GDD) | Piso |
|---|---|---|---|
| `p3_sala_estudio_llave` | Sala de estudio (PPGEC) | Sala de Trabajo para estudiantes (N3-SALATRABAJO) | 3 |
| `p3_laboratorio_herramienta` | Laboratorio de Física (C4) | Laboratorio (piso 3) | 3 |
| `p4_secretaria_herramienta` | Sala del CAEC | Secretaría (N4-SECRETARIA) | 4 |
| `p2_coordinacion_herramienta` | Laboratorio de Sistemas | Data center (N2-DATACENTER) | 2 |
| `p1_aula_herramienta` | Planta baja (aula) | Aula 01 | 1 |
| `subsuelo_almacen_herramienta` | Subsuelo (depósito) | Depósito de limpieza (SS-DEPLIMPIEZA) | semisótano |
| `p3_pizarra_codigo` | Sala de estudio (PPGEC), pizarra | Sala de Trabajo para estudiantes, pizarra | 3 |
| `p1_hall_salida` | Puerta principal | Hall de circulación (N1-HALL), puerta principal | 1 |

Nombres del GDD sin paso en la ruta de la demo (8.2 no los usa): Aula 02, Aula Magna, oficina del decano, secretaría del decano, salas de trabajo, cubículos C-01 a C-11 y Dirección de Departamento. Se mencionan solo en las notas (por ejemplo, «un cubículo de docentes» en el piso 4). Se dejan sin mapear a propósito: la ruta de la demo tiene 8 pasos fijos.

## Misión de juego y herramientas (T3a, GDD 6.8, 8)

- **Búsqueda del sótano (S4.6, GDD 8.2 paso 6):** 4 cajas del almacén (`SearchMission` con `needs_light`) alrededor del punto del paso 6; la carpeta está en una al azar. Sin linterna la caja no se revisa (`Start.DARK`); con ella, hay que quedarse 1.5 s frente a la caja. Una caja vacía suena el error y no completa el paso.
- **Desvío del GDD 8.2:** el sótano ya no tiene mesa de ajedrez (S7, decisión del usuario); el reto del paso 6 es la búsqueda con linterna que pide el GDD 8.2. Los 8 pasos, su orden y sus puntos no cambian.
- **Cinco herramientas con nombre (`Game.TOOL_NAMES`, `Game.tools`):**

| Paso | Lugar | Herramienta | Visual (`scripts/missions/tool_props.gd`) |
|---|---|---|---|
| `p3_laboratorio_herramienta` | Laboratorio (piso 3) | cable | anillo CC0 (Kenney Space Kit, T3b) |
| `p4_secretaria_herramienta` | Secretaría (piso 4) | disco | moneda CC0 tumbada (Kenney Prototype Kit, T3b) |
| `p2_coordinacion_herramienta` | Data center (piso 2) | memoria | bloque CC0 (Kenney Blaster Kit, T3b) |
| `p1_aula_herramienta` | Aula 01 (piso 1) | cargador | base de carga CC0 (Kenney Space Kit, T3b) |
| `subsuelo_almacen_herramienta` | Sótano | carpeta | libros CC0 (Kenney Furniture Kit `books.glb`) |

- El HUD lista las herramientas en orden: «Herramientas: cable, disco (2/5)» (`hud.gd`, `tools_line`). Sin herramientas: «Herramientas: ninguna (0/5)».
- Las cuatro piezas que eran geométricas en T3a ya son modelos CC0 (T3b, sección siguiente).

## Narrativa (T1, GDD 7)

- **Intro** (`scripts/narrative/narrative_intro.gd`): aparece al pulsar Jugar, antes de dar control. Cinco pantallas (premisa, humor universitario y, al final, inquietud). Espacio, E o clic avanzan; Esc salta. Mientras dura, el estudiante no tiene control y Esc no abre la pausa. «Reiniciar» (pausa) y «Reintentar» (final) no la repiten; «Menú principal» sí, al volver a pulsar Jugar.
- **Notas** (`scripts/narrative/note.gd`, textos en `scripts/narrative/narrative_data.gd`): una por piso de la ruta, con E. Se abren en un panel del HUD (Cerrar, Esc o E) que bloquea el control mientras está abierto. La leyenda «Falta un dato» se cuenta completa entre las cinco notas.

| Nota | Piso | Ancla (`step_id`) |
|---|---|---|
| Nota en la mesa de la Sala de Trabajo para estudiantes | 3 | `p3_sala_estudio_llave` |
| Post-it en un cubículo de docentes | 4 | `p4_secretaria_herramienta` |
| Hoja pegada en el data center | 2 | `p2_coordinacion_herramienta` |
| Recordatorio en el Aula 01 | 1 | `p1_aula_herramienta` |
| Post-it dentro de una caja del almacén | sótano | `subsuelo_almacen_herramienta` |

- **Final de victoria** y **derrota a las 3:00 a. m.**: la pantalla de fin muestra el texto narrativo con Reintentar y Menú principal (`scripts/ui/menu.gd`).
- **Muerte** (GDD 6.10): fundido a negro de 1 s, texto corto sobre el negro (`main.gd`, `DEATH_TEXT`), reaparición en la última zona segura. El mensaje «Te alcanzó. Perdiste N minutos.» sigue en el HUD.

## Llaves, salidas y herramientas con modelos CC0 (T3b, GDD 6.2, 6.11, 6.12, 8.2)

- **Llave del decano** (GDD 8.2, paso 3): al completar la secretaría (`p4_secretaria_herramienta`) se entrega la llave del decano (`Game.keys`, `Game.DEAN_KEY`). El data center (`p2_coordinacion_herramienta`, paso 4) se niega antes de cualquier acción: el HUD muestra «Necesitás la llave del decano» y el panel de breakers no responde. La línea «Llaves: …» del HUD la muestra. La negativa sale de `Game.step_refusal` (reutilizada por `Game.complete_step`) y de `Interactable.interact`.
- **Llave final** (GDD 6.11): tras el código del paso 7 aparece en uno de cuatro sitios (`Game.FINAL_KEY_SPOTS`: Sala de Trabajo para estudiantes, laboratorio del piso 3, Aula 01, depósito de limpieza del semisótano). El sitio lo elige la semilla de la partida, `Game.final_key_seed` (se sortea en `Game.reset()`; las pruebas la fijan antes de montar la escena). Es alcanzable por la malla y se toma con E (`scripts/missions/final_key.gd`). `Game.pick_final_spot(seed, n)` es la elección pura, repetible con la misma semilla.
- **Pista por preset** (GDD 6.12), en la objetivo del HUD: Novato nombra la sala («la llave está en la Sala de Trabajo para estudiantes»), Normal solo el piso («en el piso 3»), Pesadilla no da pista. Ver `Game.final_key_hint_for`.
- **Código de 4 dígitos (se mantiene, GDD 8.2):** sigue en el paso 7; ahora resolverlo es lo que hace aparecer la llave final («Se abre la llave de la puerta principal»). La puerta principal exige las 5 herramientas, el código y la llave final (`Game.can_open_final_door`), a cualquier hora; la de servicio pide lo mismo más su tramo horario (ver la sección siguiente).
- **Código por deducción (S4.7, GDD 8.2 paso 7):** el HUD no muestra el código. Cada misión de la ruta deja un dígito en el mundo (`scripts/missions/code_clue.gd`, `CodeClue`), visible al completar su paso: el laboratorio del piso 3 (sobre su anclaje), el panel de breakers del piso 2, el circuito del Aula 01 (piso 1) y la caja de la carpeta del sótano. La nota del data center dice el orden: de arriba abajo por piso (3, 2, 1 y sótano).
- **Dos salidas al piso 1** (GDD 6.11, 13): la puerta principal del hall (`p1_hall_salida`, paso 8) y la puerta de servicio al sur de la planta baja (`p1_puerta_servicio`, punto en x 1.5, z 7.5). Ambas son las últimas piezas de la ruta (`Game.is_next_step`) y cualquiera completa la noche si se cumple su acceso: ambas exigen la llave final, y la de servicio además su tramo horario (T7d, sección siguiente). La de servicio no es un paso de los 8 (`main.gd`, `_exit_points`), así que los 8 pasos de GDD 8.2 no cambian.
- **Herramientas con modelos CC0 reales** (`scripts/missions/tool_props.gd`, `Game.TOOL_NAMES`). Sustitutos, porque no hay en los kits revisados un modelo exacto de cada objeto:

| Herramienta | Modelo | Kit | Nota |
|---|---|---|---|
| cable | `pipe_ring.glb` | Kenney Space Kit | anillo, como cable enrollado (10 cm) |
| disco | `coin.glb` | Kenney Prototype Kit | moneda tumbada, adelgazada a 1.2 cm (14 cm) |
| memoria | `clip-small.glb` | Kenney Blaster Kit | bloque rectangular, como memoria USB (8 cm) |
| cargador | `machine_wireless.glb` | Kenney Space Kit | base de carga (9 cm) |
| carpeta | `books.glb` | Kenney Furniture Kit | sin cambios (22 cm) |

- **Pruebas nuevas o extendidas:** `test_accesos` (llave del decano, llave final por semilla y alcance, pistas por preset, dos salidas, herramientas con modelos importados); `test_full_run` recoge la llave final antes de salir; `test_smoke` comprueba la alcanzabilidad de la salida de servicio y de la llave final; `test_modelos` incluye los cuatro GLB nuevos y sus licencias.
- **Pendiente de revisar jugando:** la puerta de servicio y la llave final están en su sitio según la malla, pero no se han visto con luz. Los sustitutos de herramienta son formas aproximadas.

## Red de accesos: acceso por tiempo y dos caminos (T7d, GDD 6.9, 6.11, 6.12, 13, 18)

La llave final es obligatoria en las dos salidas (GDD 6.8). Las dos son las últimas piezas de la ruta (el orden de GDD 8.2 no cambia) y exigen las 5 herramientas y el código del paso 7. Lo que las distingue es el acceso (GDD 6.11): una siempre abierta y otra por tiempo.

| Salida | Acceso | Regla (`Game.can_open_exit`) |
|---|---|---|
| Puerta principal (`p1_hall_salida`, paso 8) | Llave, a cualquier hora | `can_open_final_door()`: ruta lista y `has_key("final")` |
| Puerta de servicio (`p1_puerta_servicio`, patio) | Llave y tramo horario | `can_open_service_door()`: ruta lista, `has_key("final")` y `service_door_open()` |

- **Tramo horario (GDD 6.11, 6.9):** la puerta de servicio abre a las 12:00 a. m. y cierra a las 2:00 a. m. (`Game.SERVICE_OPEN_MIN` = 120, `SERVICE_CLOSE_MIN` = 240, minutos desde las 10:00 p. m.). Usa el reloj de la noche de los relojes de pared (`Game.clock_minutes()` = minutos de juego más los perdidos al morir, 6.10). Por eso la muerte puede cerrarla: en Pesadilla, tres muertes (135 min) la cierran a las 2:15 a. m., y la principal sigue abierta.
- **Aviso en el mundo:** la hoja de la puerta de servicio cuelga de una bisagra (`main.gd`, `_mount_door`) y gira 90° solo cuando se puede usar (llave y tramo). El punto dice «Puerta de servicio: necesitás la llave de la puerta principal (abre a las 12:00 a. m.)» sin llave; con la llave, «Puerta de servicio: abre a las 12:00 a. m.» fuera del tramo y «sal por el patio (abierta hasta las 2:00 a. m.)» dentro. Al cruzar 12:00 o 2:00 a. m., el HUD lo anuncia (`main._on_clock_changed`): dentro del tramo y sin llave, pide la llave.
- **Aviso en el HUD:** una negativa nombra primero la llave que falta («Necesitás la llave de la puerta principal»); con la llave, la negativa dice la hora («La puerta de servicio abre a las 12:00 a. m.» o «… cerró a las 2:00 a. m.», `Game.service_door_status`). El objetivo repite lo mismo, y el registro del teléfono lista la puerta con la llave y su tramo.
- **Presets (6.12):** la red se completa en Novato, Normal y Pesadilla con muertes (30, 60 y 90 min perdidos). Con la llave sale por la principal; con la llave y dentro del tramo, también por la de servicio; cuando el tramo ya cerró, la principal sigue. Cada preset monta su escena: todos los pasos y las dos salidas son alcanzables por la malla.
- **Pruebas:** `test_accesos_tiempo` (llave y tramo de la de servicio, tramo en 11:59, 12:00, 1:59 y 2:00, cada salida sola, presets con muertes, aviso, hoja, objetivo y registro). `test_accesos` (la de servicio nombra la llave sin ella y dice la hora fuera del tramo con ella).
- **Pendiente de juego:** la llave final sigue siendo la única condición de la principal; la de servicio añade el tramo. La duración (20-40 min) y el equilibrio del tramo siguen sin medir (ODD, L5).
- **Pendiente:** la red se ha probado por simulación, no jugando; la duración (20-40 min) y el equilibrio entre tramos siguen sin medir (ODD, L5). La pista de Pesadilla va en la nota de la sala de investigación (`narrative_data.gd`, §6.12).

## Misiones opcionales (GDD 6.8; mobiliario-y-misiones T5)

`scripts/missions/optional_missions.gd`: 8 misiones, 2 por piso en los pisos 1 a 4 (ninguna en el sótano, GDD 8). No son pasos de la ruta: se hacen en cualquier orden, no cambian la salida ni la llave final y no bloquean nada. Cada una usa un reto distinto del GDD 6.8 y entrega una **pista** para la ruta, en el HUD y en el registro del teléfono (`Tab`). Ya no dan batería ni páginas de diario.

| ID | Piso | Reto (GDD 6.8) | Tarea | Pista |
|---|---|---|---|---|
| O1 `opc_p1_examen_hall` | 1 | Búsqueda con linterna | Revisar 4 puntos con la linterna (F); a oscuras no se revisa | Circuito del aula: con A=0, B=0, C=1 la salida vale 1 |
| O2 `opc_p1_sigilo_planta` | 1 | Sigilo | Llegar a la marca dorada del pasillo sin que el fantasma te vea | Orden del código: piso 3, piso 2, piso 1 y sótano |
| O3 `opc_p2_binario_data_center` | 2 | Académico (pizarra) | Escribir el resultado del binario | Breakers: los primos van arriba, patrón 0110 |
| O4 `opc_p2_script_servidor` | 2 | Académico (programa) | Escribir lo que imprime el programa | `range(a, b)` no incluye b (usa `range` la ruta) |
| O5 `opc_p3_ruta_pasillo` | 3 | Ruta de tiempo | Encender 4 interruptores en 45 s; vencido, se reinician | La clave del post-it de la Sala de Trabajo tiene 3 dígitos y está en uno de 4 puntos |
| O6 `opc_p3_estadistica` | 3 | Académico (programa) | Escribir lo que imprime el programa | `x // y` descarta el resto; `a[-1]` es el último (usa la ruta) |
| O7 `opc_p4_post_it` | 4 | Búsqueda | Revisar 4 puntos (sin linterna) | Escondites: pulsa C junto a una pizarra o una mesa |
| O8 `opc_p4_sigilo_pasillo` | 4 | Sigilo | Llegar a la marca del pasillo sin ser visto | Reloj: el tramo de máxima presión empieza a las 2:00 a. m. |

- **Intento malo:** no completa ni cuesta tiempo. O1: a oscuras o en un punto vacío no; O3: una respuesta errónea no; O4 y O6: un error no cobra minutos ni acerca al fantasma; O5: la ventana vencida reinicia los interruptores; O2 y O8: si el fantasma persigue, el sigilo falla.
- **Reutiliza** `SearchMission` (`needs_light`, la linterna del teléfono), `SneakMission`, `WhiteboardMission`, `AlgorithmMission` (programa fijo de la opcional, `fixed_program`) y `SwitchMission` (ventana de tiempo). **No** usa `SearchMission.enable_terminal` ni `SneakMission.enable_route`: el primero pide una terminal con clave (ya es el paso 1 de la ruta) y el segundo repite la misión de la secretaría (paso 3); en una opcional solo duplicarían la ruta.
- **Juego (6.8) no se usa:** sin ajedrez ni ping-pong (S2, S7 del odd).
- **Pistas iguales en todas las dificultades:** no dan la ubicación de la llave final, así que Pesadilla (GDD 6.12) no cambia nada.
- **Alcance y bloqueo:** `scripts/missions/optional_part.gd` (capa 2: se miran, no bloquean). El piso 2 mantiene 1.5 m de escaleras y ruta (decisión del padre); el resto, 3 m.
- **Mobiliario:** las posiciones de las opcionales no cambiaron respecto de la versión anterior (mismos puntos por piso), así que los escondites y el mobiliario tampoco.
- **Pendiente:** `narrative_data.gd` conserva `DIARY_PAGES` sin uso desde las opcionales; se puede borrar en una limpieza aparte.

## Colocación del mobiliario y panel de breakers (S9, T7b, GDD 6.6, 8.1)

- **Panel de breakers del data center** (`scripts/missions/breaker_panel.gd`, `switch_mission.gd`): una sola pieza en el piso, medio metro frente a la pared; el cuerpo del panel va en el muro con su esquema (texto en el propio panel). E abre la entrada; el patrón correcto es `0110` (circuitos de número primo arriba, 4 breakers). La ventana es de 45 s desde que se abre; al vencer, la entrada se cierra y hay que volver a abrirla. Solo el patrón exacto completa el paso.
- **Cobertura del data center** (`furniture.gd`, `DATACENTER_COVER_OFFSETS`): la escalera, la zona segura y dos piezas de misiones opcionales ocupan el centro de la sala; la cobertura queda en la franja norte-oeste, a 3.5-4 m de la ruta.
- **Regla aprobada `PLACED_FLOOR_M = 1.0`** (`furniture.gd`): dos muebles en pisos separados más de 1 m no cuentan como solape en planta. Es coherente con `test_furniture`, que mide solapes en 3D. Sin esto, una secretaría del piso 4 ocupa la misma franja en planta que la sala del data center y no cabe la segunda cobertura.
- **Regla aprobada `HIDE_GAP_M = 1.5`** (`main.gd`, antes 2.0): distancia mínima entre dos escondites de todas las salas. Permite dos escondites en la misma pieza en el data center, que de otro modo queda con uno solo.
- **Determinismo (T6):** el mobiliario y los escondites no dependen de la semilla de la llave final. `main.gd` reserva los 24 sitios candidatos de la llave (`_final_key_candidates`: 4 sitios × 6 desplazamientos) y no solo el elegido; la semilla cambiaba el mobiliario del estudio entre 2 y 10 piezas. Comprobado con 8 semillas: mismo mobiliario y 12 escondites en todas.
- **Puntos de 0.8 m (`furniture.gd`, `SOFT_CLEAR_M = 0.6`):** las carpetas de las opcionales y los sitios de la llave quedan a 0.6 m de una pieza (antes 1.0 m, que tapaba el laboratorio). Los sitios de la llave reservan camino; las opcionales, no (ver pendientes).
- **Opcionales movidas (`optional_missions.gd`, T6 R1 y R2):** examen (ahora junto al aula, planta baja oeste; antes en el hall), sigilo de planta baja, estadística del piso 3 y binario del piso 4 (ahora en (0.0, 16.0)) se movieron a sitios libres de su mismo piso. Las dos carpetas del laboratorio pasan de (19.5, -5.5) y (19.2, -3.0) a (18.5, -5.5) y (18.0, -4.5): una rejilla de 0.5 m sobre todo el piso 3 (2701 celdas) da 101 celdas con alcance y distancias válidas; estas dos no cambian las piezas por sala ni los escondites (`test_furniture`, `test_bloque_b`).
- **Regla de escondites por piso (T6 R2, `main.gd` `_piece_tapa` y `test_bloque_b`):** una pieza tapa un escondite solo si queda a menos de 1 m en planta y a menos de 1.5 m en altura (mismo piso). Una pieza de otro piso no cuenta; la regla dentro del piso no cambia.
- **Búsqueda de la sala de estudio:** sus 4 puntos van a 4.5 m del punto de la ruta (antes 2.5 m), fuera de la franja junto a la escalera, que es la única libre para los escondites.
- **Escalera (S3, `STAIR_CLEAR_M = 3.0`):** se mantiene. `test_furniture` mide 3 m; bajarlo a 1 m habría cambiado la prueba, no el juego.
- **Pendientes del mobiliario (T6, sin resolver):**
  - S10, cifras de aula, laboratorio e investigación (`test_furniture.gd`, `DENSITY_*`, `HIDE_*`): el requisito es el área útil de la sala × `DENSITY_EDGE_FILL` (0.8) ÷ la densidad de cada pieza. Densidades (medidas en la partida con `furniture._half`): pupitre con silla y paso `DENSITY_SEAT_M2` = 3.03 m² (1.43 m × 2.12 m: silla 0.75, pupitre 0.77, paso 0.6); mesa de laboratorio con computadora `DENSITY_TABLE_M2` = 4.59 m² (1.93 × 2.38 m: mesa 1.03, silla 0.75, paso 0.6); estantería `DENSITY_SHELF_M` = 0.9 m por tramo libre de 0.9 m contra un muro. Área útil: relleno desde el punto de la ruta de cada sala, parando en muros, en el piso de otro nivel y en el límite con otra sala (la celda es de la sala más cercana); se restan la franja de escalera (3 m), el radio de 1 m de piezas de misión y notas (medido desde la huella de un pupitre), 0.6 m de puntos opcionales y 1.2 m de la pizarra. Los escondites no se miden donde están: se reservan `HIDE_PER_ROOM` (2) × `HIDE_SPOT_M2` (3.55 m²: volumen 1.3 × 1.2 m más una mesa de 1.93 × 1.03 m) por sala, así que perder un escondite no agranda el área.
  - Estado S10 (medido en la partida actual): aula 59.2 m² medidos (el relleno anterior cruzaba el -x sin muro) → 24.3 m² útiles → requisito 6 pupitres, colocados 7; laboratorio 14.1 → 7.0 m² → 1 mesa, colocadas 1; investigación 37.4 → 30.3 m² → 7 computadoras, colocadas 8; tramos libres contra muro de la investigación 0 / 0 / 0.5 / 0.75 m (±x, −x, +z, −z): ninguno llega a 0.9 m, así que la estantería requerida es 0 por la misma regla. Las filas de grupos (`_place_rows`, aula e investigación) no salen de su sala (`_nearest_room`); el laboratorio sigue con su rejilla, porque con tres mesas perdía un escondite. Las opcionales de la planta baja (`main.gd`) reservan camino desde el estudiante, como las piezas de la ruta: sin eso, un pupitre tapaba una opcional (`test_opcionales`). Las opcionales de los pisos altos no reservan camino (lo perdían el laboratorio y `test_bloque_b`). Con la mitad de piezas (mutación en copia de trabajo) `test_furniture` sale en rojo (aula 1 de 6, investigación 1 de 7); sin piezas, 29 fallos. Límite: el área también cambia un poco con la colocación (el radio de la pizarra desaparece sin ella), no con los escondites.
  - Opcionales sin camino libre: resuelto en T6 R2. `test_opcionales` (`_check_furniture_reachable`) marca 0 de 17 tapadas. Las carpetas del laboratorio y el binario del piso 4 se movieron como se indica arriba; el binario pasa de (-1.0, 15.5) a (0.0, 16.0), que la pizarra de la secretaría ya no tapa (la regla de escondites mide por piso).
  - Un sitio candidato de la llave (sótano, `Prop_mesa_ajedrez`) quedaba tapado por la mesa de ajedrez. Resuelto en T7c1: sin ajedrez, y `test_misiones_5_8` comprueba que ningún sitio candidato queda bajo un mueble y que todos son alcanzables por la malla (R2). Con la distribución actual la medida no lo encuentra bajo la mesa; el guardián queda para cualquier cambio futuro.
