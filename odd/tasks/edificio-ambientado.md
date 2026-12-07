# Edificio real ambientado y amueblado

Make the game look like a game inside the real EPIS UNA Puno pavilion: furniture by real room type with real sizes, the pavilion's recognisable look, EPIS texts and cleanup. Supersedes the open tasks T3-T5 of `odd/tasks/edificio-real.md` (cancelled by the user, L1).
Repo: `juego/`, branch `feat/edificio-real`, base commit `e9d743d`.

## Specs

- S1 (user, verbatim): "no aprece un juego la verdad por todo eascpecto porquie no se llegan a ver bien los muebles por el tamaño y demas cosas"
- S2 (user, verbatim): "para el mapa del juego neceisto que sea con el edificio real del pabellon real de la escuela profesional de Ingeneria de SIstemas de la Una Puno". The map stays built from `data/edificio/recintos.json` at runtime; room polygons, levels and doors are not changed.
- S3 (approved plan item 1, verbatim): "Amueblar todas las salas según su tipo real, con medidas reales y modelos que no se deformen al escalar: aulas con carpetas, laboratorios con mesas y PCs, oficinas, data center con racks. Quitar la pizarra suelta del inicio y completar los escondites."
- S4 (approved plan item 2, verbatim): "Darle la ambientación del pabellón real: ventanas y fachada, techo con su propio material, luces por sala y los rasgos que lo identifican (escalera roja, lobby, letras doradas)."
- S5 (approved plan item 3, verbatim): "Pasar los textos a la EPIS UNA Puno: intro, nombres de salas y pistas."
- S6 (approved plan item 4, verbatim): "Limpiar los restos de la plantilla y de PoliMap."
- S8 (user choice, verbatim): "Realistas con texturas PBR (CC0)" — "Descargo modelos realistas gratis y de uso libre (Poly Haven y similares: sillas, mesas, estantes, PCs) y armo con texturas reales de ambientCG (madera, melamina, metal) lo que falte."
- S9 (user, verbatim): "en el mapa hay heucos donde se pueden caer y mover mal, esta mal esto, lo que necesito es que no dejes huecos en el mapa porque hace que el juego se vea mal"
- S7 (approved, verbatim): "Cada punto lo verificaría jugando con OREBRON y capturas de antes y después."

## Tasks

| ID | S# | Task | Route | Status | Commit |
|---|---|---|---|---|---|
| T1 | S1, S3 | Furniture by room type in every room, real sizes, no free-standing board at spawn, hide spots complete | gentle-ai-worker (W1) | pending | |
| T2 | S2, S4 | Windows/facade, ceiling material, per-room lights, red stair, lobby, golden letters | gentle-ai-worker (W2) | pending | |
| T3 | S5 | Intro, room names and clues for EPIS UNA Puno | inline/worker | pending | |
| T4 | S6 | Remove template and PoliMap leftovers | inline/worker | pending | |
| T6 | S3, S8 | Download realistic CC0 PBR furniture models (Poly Haven etc.), import, license record; then swap W1's factory visuals | gentle-ai-worker (W3) then parent | pending | |
| T7 | S9 | No holes in the map: every walkable point of every room has floor; stair and shaft openings closed by railings/caps; no falling or bad movement | gentle-ai-worker (W9) | pending | |
| T5 | S7 | Before/after captures with OREBRON, full suite | parent | pending | |

## Log

- L1 (user, verbatim): "revisa bien el juego ahoria no aprece un juego la verdad por todo eascpecto porquie no se llegan a ver bien los muebles por el tamaño y demas cosas, cancela todo el plan que estabas hjciuendo y necesito que hagas un revision de como bva el juego revises y eso, pero ten muy en cuenta que para el mapa del juego neceisto que sea con el edificio real del pabellon real de la escuela profesional de Ingeneria de SIstemas de la Una Puno"
- L2 (review evidence, OREBRON live run): only 40 furniture pieces in ~2200 m2 (5 levels); most rooms empty. Kit models scaled 1.5-2.35x (bookcase 0.89x1.90x0.56, table 1.93x0.75x1.03, chair 0.37 wide, box 0.38). A free_board 1.6x1.7 stands at N3-SALATRABAJO and the player spawns facing it at ~1 m. Hide spots: p3_sala_estudio_llave 1, p2_coordinacion_herramienta 0. No windows/facade; ceiling uses the floor tile texture; uniform dark-blue light; empty door openings. Intro says "POLI-UPE" (narrative_data.gd:18). player_3d.gd (type Rogue) and scenes/Menus/PauseMenu/pause_menu.gd do not compile and are unused. Route rooms: N3-SALATRABAJO 16.7 m2, N3-R01 90.4, N4-SECRETARIA 20.2, N2-DATACENTER 16.4, N1-AULA01 51.6, SS-DEPLIMPIEZA 8.1, N1-HALL 84.7.
- L3 (user, verbatim): "si esta bien el plan que estas pensando hacer, necesito que lo hagas"
- L4 (parent): baseline commits `06e1cec` (OREBRON plugin enabled) and `e9d743d` (T3 WIP of edificio-real). Branch already holds ~15.7k authored lines since main; slice boundary recorded here: this feature starts after `e9d743d`.
- L5 (parent): workers could not read the spec outside the repo; spec moved into juego/odd/tasks (commit 8421582) and W1/W2 relaunched. W1 asked to keep visuals behind one factory per type so models can be swapped.
- L6 (user choice, verbatim): "Realistas con texturas PBR (CC0)" (see S8). Current furniture is Kenney Furniture Kit (low-poly, flat colours).
- L7 (parent, T1-T6 commits): 8f010fd (T2), 986ae2a/9e1f2e8/049d85b/2b03366 (T1+T6), 3628951 (T3 + capture views), f4e108e (T4 partial: template player/pause menu, chess, ping-pong removed; PoliMap Actionables/Menus/data chain kept because tests use it). script_check: 104/104 compile.
- L8 (parent, full suite after 2b03366): 17 OK / 11 FAIL. Red: bloque_b 6 (aula 0 and study 1 hide spots, 11/12 spots, ghost chase 8 m), bloque_c 2 (heartbeat at 5 m; lights within 7 m of steps 2/4/6 — W2 lights), escaleras 23 (PoliMap EscadaSolver nodes; pre-existing), fantasma 1 (study-room safe zone), furniture 7, misiones_1_4 4 (sneak PC look, flaky), modelos 1 (hide spots behind 'armario' not accepted), muebles_reales 2 (R1 21 items, aula hide spots), narrativa 1 (defeat screen; pre-existing), opcionales 3 (bench Mueble_bench_257 blocks opc_p3_estadistica; opc_p1_examen 1.94 m from route step), opcionales_pistas 4 (flaky seed; pre-existing). mundo went green. Visual: N3-R01 lab, N3-SALATRABAJO, N4-SECRETARIA, facade, red stair OK; aula sparse, data center and lobby too dark, golden sign not visible in N1-HALL capture.
- L9 (parent): 8fe509b (W5) suite 23 OK / 5 FAIL. User found a floor note blocking the N3-SALATRABAJO door and "[E] [E] Leer nota": fixed in 65ce75e (notes on collision layer 8; HUD adds "[E]" only when missing); verified with OREBRON (player walked through the note).
- L10 (parent): W6 furniture round committed. Counts: lab 63, aula 54, office 114, study 77, storage 18, hall 17, data center 10, meeting 7. Suite 22 OK / 6 FAIL: escaleras, narrativa (pre-existing), opcionales_pistas (sneak marks flaky, 8 checks), opcionales (flaky sneak, failed 1 of 3 on HEAD), furniture 6, muebles_reales (6 items: N2/N3 study screen+chair, N4-CUBICULOS desk+chair). Open product decision: relax door clearance in CUBICULOS/study or move study mission points.
- L11 (user choice, verbatim): "1" — accept N4-CUBICULOS (open 7 m2 zone) as a passage zone without a desk, and move the N3 study-room mission points and notes against the wall (never inside a door rectangle) so the study PCs and chairs fit.
- L12 (user, verbatim): see S9. Known suspects from edificio-real L6/L8 and the viewer notes: N4 south stair lane without floor; convex-hull slab holes cut 0.42-0.73 m2 extra per level; N1-R03 landing over the SS vehicular ramp; elevator shafts; stair box edges without railings; gaps between room floors after regularisation.
