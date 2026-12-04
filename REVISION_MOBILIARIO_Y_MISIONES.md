# Revisión: mobiliario y misiones

Pedido del usuario: "sigue mal los mobiliarios, haz una revision y anota todo lo que esta mal, ademas de que las misiones son simplementa agarrar cosas, no es asi el juego".

Fuentes: auditoría del código (`scripts/world/furniture.gd`, `scripts/main.gd`, `scripts/world/hide_spot.gd`, `scripts/missions/*`), capturas de `capturas/` y GDD (`docs/gdd/GDD_poliupe.md`; secciones 6.8, 8, 8.1 y 8.2 de `docs/gdd/GDD.md`). Es solo un diagnóstico: todavía no se cambió nada.

## A. Mobiliario

### Lo que se ve en las capturas

| Captura | Problema |
|---|---|
| `planta_baja.png` (Aula 01 / hall) | La puerta de salida es una puerta de juguete (Kenney Platformer, arco caricaturesco) más alta que el techo de una aula, suelta en el medio de la sala y sin pared. Junto a ella hay un pupitre y una silla solos, diminutos en comparación. El bloque del ascensor con "FUERA DE SERVICIO" flota a la derecha, con el texto cortado. La sala está casi vacía. |
| `caec.png` (secretaría) | Dos estantes sueltos en el medio de la sala, separados de las paredes, y cajas de cartón tiradas en el piso. No hay escritorio, archivadores ni sillas: no parece una secretaría, parece un depósito vacío. |
| `lab_fisica_c4.png` (laboratorio piso 3) | El armario que sirve de escondite está parado en medio del pasillo, sin pared detrás; hay otro igual al fondo. No hay mesas de trabajo ni computadoras. |
| General | Los muebles no se apoyan en las paredes, quedan flotando en el espacio. Las salas tienen muy pocos muebles para su tamaño. Las texturas oscuras de mármol no parecen una facultad. |

### Lista de defectos

| # | Problema | Evidencia | GDD | Gravedad |
|---|---|---|---|---|
| F1 | Ningún mueble se apoya en la pared: el margen `WALL_RAY = 0.7` se mide desde el centro de la pieza, así que un estante queda a ~0.4 m del muro. La cabecera del script dice "ninguna pieza toca una pared". | `furniture.gd:37`, `:485`, `:1-14` | 10 | alta |
| F2 | Los estantes no se orientan con la espalda a la pared: el giro es fijo respecto de +Z o de la pizarra. | `furniture.gd:89-109` | 10 | alta |
| F3 | No se comprueban solapes entre muebles: `_piece_fits` solo mira los muros (máscara 1), y las sillas se validan antes de que exista su pupitre. | `furniture.gd:389`, `:257-283`, `:485-497` | — | alta |
| F4 | El data center usa el layout de laboratorio (4 mesas con pantalla). No hay racks de servidores. | `main.gd:61-68`, `furniture.gd:81-86` | 8.1 "data center (4 racks)" | alta |
| F5 | La secretaría usa el layout de "sigilo" (estantes y cajas). No hay escritorio, archivadores ni sala de reuniones. | `furniture.gd:101-109` | 8.1, 10 | alta |
| F6 | La sala de investigación tiene pupitres de aula en filas, sin mesas de trabajo. | `main.gd:61`, `furniture.gd` `_room_plan` | 8.1 | media |
| F7 | Aula 01 tiene 12 pupitres (4×3); el GDD da un aforo de 40. | `furniture.gd:56`, `:170-176` | 8.1 | media |
| F8 | Escondites: el armario es solo visual (se atraviesa), queda 0.4 m detrás del volumen donde uno se esconde, y se coloca en suelo abierto. | `hide_spot.gd:20-21`, `:35-36`, `main.gd:1326-1332` | 6.6 "detrás de pizarras, bajo mesas de laboratorio, dentro de los cubículos" | alta |
| F9 | El fantasma atraviesa los muebles (máscara 1) y la navmesh no los conoce. | `furniture.gd:517-518`, `ghost.gd:82` | — | media |
| F10 | La puerta de salida es un modelo de juguete, suelto, sin muro, a una escala que no corresponde. | `main.gd` (`door-rotate.glb`), `planta_baja.png` | 8.2 "puerta principal" | alta |
| F11 | El ascensor "fuera de servicio" es un bloque suelto con un texto que se corta. | `main.gd`, `planta_baja.png` | 6.11 | media |
| F12 | La coordenada de la mesa de ping-pong no es confiable (puede caer en una rampa o en otro piso), y la mesa no tiene interacción. | `main.gd:26`, `:89-90` | 6.8, 10 | alta |
| F13 | El monitor del data center se coloca después de los muebles y sin mirarlos: puede quedar sobre una mesa. | `main.gd:1097`, `:250-252` | — | media |
| F14 | Falta mobiliario que pide el GDD: cubículos de docentes (C-01 a C-11) con nombres, sala de reuniones, escritorio de secretaría, racks, pizarras de laboratorio, sillas del hall (la misión O1 las menciona). | GDD 8.1 y 10, `optional_missions.gd:23` | 8.1, 10 | alta |
| F15 | El relleno usa una rejilla de 0.4 m con 1.8 m de separación y sin alinear; la densidad es baja (`ROOM_MIN_PIECES = 6`). | `furniture.gd:63`, `:322` | — | media |
| F16 | Las escalas se mezclan: pantalla de laboratorio de 0.38 m frente a un monitor de pared de 0.6 m; la mesa de ajedrez se escala solo por su altura. | `furniture.gd:32`, `main.gd` | — | baja |

## B. Misiones: "son simplemente agarrar cosas"

Las misiones de la ruta y las opcionales usan todas la misma interfaz: apretar E sobre una marca y, como mucho, elegir entre 4 botones o escribir un número. Ninguna tiene una mecánica en el mundo como la que describe el GDD 6.8.

| # | Misión | Qué hace el jugador hoy | Qué pide el GDD | Gravedad |
|---|---|---|---|---|
| M1 | Búsqueda, sala de investigación (p3) | Aprieta E en 4 puntos y mantiene 1.5 s en cada uno hasta que aparece. Sin pista ni fallo. Tampoco entrega la llave del laboratorio. | 8.2 paso 1: encontrar la tarjeta, que es la llave del laboratorio; 6.8 búsqueda con pistas | alta |
| M2 | Académico, laboratorio (p3) | E en la pantalla, elige 1 línea de Python entre 4 botones. | 6.8: resolver un problema de algoritmos en la pizarra o en una ficha; 8.2 paso 2: usar la llave y corregir el algoritmo | alta |
| M3 | Sigilo, secretaría (p4) | E y camina hasta una marca dorada a 6-10 m. El fantasma solo hace de señuelo; no hay cobertura ni escondites. | 6.8: cruzar una zona sin ser detectado durante un tiempo; 6.6 esconderse | alta |
| M4 | Ruta de tiempo, data center (p2) | Aprieta 3 interruptores en 45 s, todos en la misma sala. Posible defecto: `var result` oculta el método `result()` en `switch_mission.gd:26/35` (verificar). | 8.2 paso 4: llegar antes del cambio de tramo (recorrido real) | alta |
| M5 | Académico, Aula 01 (p1) | Pasa 6 bits a decimal en un campo de texto. El error no cuesta nada. | 8.2 paso 5: problema en la pizarra, con riesgo | media |
| M6 | Juego, sótano | Elige el mate entre 4 jugadas listadas (un cuestionario). | 6.8: ganar una partida (ajedrez o ping-pong) contra alguien o contra una máquina; 8.2 paso 6: búsqueda entre objetos guardados con la batería en uso | alta |
| M7 | Código de la pizarra (p3) | El código de 4 dígitos aparece como texto en el HUD; se copia. | 8.2 / v0.13: deducir el código a partir de la pista de la pantalla del data center | alta |
| M8 | Salida | Dos puertas con las mismas condiciones, a pocos metros una de la otra. | 6.11: dos caminos distintos | media |
| M9 | Estructura | La ruta es estrictamente lineal y la demo tiene una sola llave real. | 5 y 6.8: elegir qué misión hacer y en qué orden; 6.11 red de llaves | alta |
| M10 | Ping-pong | No existe como reto: es solo un adorno. | 6.8 juego: ganar un partido de ping-pong | alta |
| O1-O8 | Opcionales | Repiten las mismas tres mecánicas (4 puntos, 4 botones, binario). O3 y O8 prometen un "dato" que no se entrega; O6 dice "estadística" pero abre un puzzle de Python; O2 se completa sin riesgo porque el fantasma está ausente con 0 herramientas. | 6.8: con pistas, distintas | media |

## C. Causa de fondo

1. **Mobiliario:** se coloca por reglas genéricas (rejilla, margen desde el centro, giros fijos) en lugar de seguir las paredes y la función de cada sala. Por eso los muebles quedan sueltos y las salas no se reconocen.
2. **Misiones:** todas se resolvieron con paneles de interfaz porque era lo más rápido de probar headless. El GDD pide mecánicas en el mundo: recorrer, esconderse, deducir, jugar.
