# Jugabilidad en los pisos 3 y 4 + screamers del fantasma

Make floors N3 and N4 of the real EPIS pavilion fully playable (clear goals, engaging missions) and add ghost screamers. Builds on `odd/tasks/edificio-ambientado.md`.
Repo: `juego/`, branch `feat/edificio-real`.

## Specs

- S1 (user, verbatim): "segun el plan que se estaba realizando, a partir de estos dos pisos que estan disponibles queieor que metas jugabilidad y en cuanto a el fantasma creees imagenes screamer o nose como funcionacira esta parte, ten en claro esto porque aun no hay jugabilidad como tal"
- S2 (floors, user answer verbatim): "revisa cuales estan como tal". Parent reading (L2): the floors most complete today are N3 and N4 — the route starts at N3-SALATRABAJO (p3 search: card + note), N3-R01 lab (p3 algorithm/program), N3 board code (p3_pizarra_codigo), N4-SECRETARIA (p4 sneak: copy the file from the PC); both are furnished and lit, with safe zones N3-SALATRABAJO and N4-SALAREUNIONES.
- S3 (screamer style, user answer verbatim): "Imagen a pantalla completa".
- S4 (when, user answer verbatim, multi): "Cuando el fantasma te atrapa", "Sustos programados por piso".
- S5 (what is missing, user answer verbatim, multi): "No sé qué hacer ni a dónde ir", "Las misiones son aburridas o confusas".

## Tasks

| ID | S# | Task | Route | Status | Commit |
|---|---|---|---|---|---|
| T1 | S1, S3, S4 | Screamer system: full-screen ghost image + scream when caught (before the existing catch consequence); scripted scare events on N3 and N4 (some with a short image flash) | gentle-ai-worker (W7) | pending | |
| T2 | S1, S2, S5 | Gameplay N3+N4: always-clear next goal (objective text + diegetic guidance: signs, lit doors, phone hint), redesigned N3/N4 missions so each has a clear goal, feedback and a small challenge; ghost presence early on N3/N4 | gentle-ai-worker (W8, after W6) | pending | |
| T3 | S1 | Playtest N3→N4 with OREBRON, captures, suite | parent | pending | |

## Log

- L1 (user, verbatim): see S1; answers: S2-S5.
- L2 (parent): route from main.gd ROUTE (edificio-real L10): N3-SALATRABAJO (start + board step 7), N3-R01, N4-SECRETARIA, N2-DATACENTER, N1-AULA01, SS-DEPLIMPIEZA. Current ghost model is Kenney Graveyard `character-ghost.glb` (cartoon). GDD: ghost absent 10-11 p.m. (first minutes of the compressed night), which leaves early N3/N4 without threat. No image-generation model is available to the harness (models.getAvailableOfType('image') = []).
