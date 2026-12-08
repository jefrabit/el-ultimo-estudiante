---
title: "EL ÚLTIMO ESTUDIANTE"
subtitle: "Documento de Diseño del Videojuego (GDD)"
author: "Propuesta original del usuario — desarrollo del documento asistido"
date: "18 de octubre de 2026"
---

# EL ÚLTIMO ESTUDIANTE

**Documento de Diseño del Videojuego (GDD)**

| Campo | Valor |
|---|---|
| Versión | 0.19 |
| Fecha original | 18 de octubre de 2026 |
| Estado | **Borrador de diseño — con decisiones abiertas (sección 20)** |
| Fuente | `Propuesta_El_Ultimo_Estudiante.docx` (original protegido, no modificado), respuestas del usuario en las revisiones 0.2 y 0.3, y datos de [`docs/edificio/`](../edificio/README.md) |

## Control del documento

| Versión | Fecha | Cambios | Estado |
|---|---|---|---|
| 0.1 | 18/10/2026 | Primera versión a partir de la propuesta inicial | Superada |
| 0.2 | Revisión 0.2 | Muerte con reaparición, misiones en orden libre, leyenda universitaria, inicio en piso 4, salida en la puerta principal del piso 1, esconderse, solo PC, reloj análogo diegético | Superada |
| 0.3 | Revisión 0.3 | Escenarios por salones, laboratorios y oficinas; sótano jugable con ping pong y ajedrez; llaves y accesos por misiones en forma de red; mecánica de dificultad integrada al sistema de accesos; leyenda nueva; recursos de assets con fuentes encontradas | Superada |
| 0.4 | Revisión 0.4 | Sótano también como almacén de objetos; red de accesos no lineal con subidas y bajadas repetidas entre pisos; dificultad combina tiempo y vida del estudiante (nuevo 6.13) | Superada |
| 0.5 | Revisión 0.5 | Batería y vida combinadas en una propuesta (opción A, con la alternativa B de dos medidores); referencias de Phasmophobia, Amnesia, Alien: Isolation y Lethal Company; salida = obtener la llave de la puerta principal y luego salir | Superada |
| 0.6 | Revisión 0.6 | Opción A elegida (un solo medidor, la batería); oscuridad drena lento; llave final varía por partida; el edificio cambia tras la muerte | Superada |
| 0.7 | Revisión 0.7 | Escalera principal como única ruta vertical; ascensor no jugable; fantasma solo usa la escalera | Superada |
| 0.8 | Revisión 0.8 | Recordatorio de las herramientas de la propuesta original; valores de drenaje de batería; tres presets de dificultad con referencias; estructura de visitas inspirada en la dinámica de *Cuento de Navidad* (pasado, presente, futuro) | Superada |
| 0.9 | Revisión 0.9 | Herramientas = llaves de piso; al reunir las cuatro se obtiene la llave de la puerta principal; visitas: Futuro obligatoria, Pasado y Presente opcionales; el fantasma no interrumpe visitas | Superada |
| 0.10 | Revisión 0.10 | Se elimina el sistema de visitas; las herramientas incluyen una en el sótano; leyenda reescrita con el tablero de ajedrez inconcluso como núcleo | Superada |
| 0.11 | Revisión 0.11 | Herramienta también en el piso 1; leyenda sin ajedrez: "la lista de asistencia"; ruta fija de demo (sección 8.2) | Superada |
| 0.12 | Revisión 0.12 | Confirmadas 5 herramientas (una por piso, incluido el piso 4 y el sótano); nueva leyenda "Falta un dato" centrada en la sala de investigación del piso 3; ruta de demo que empieza en esa sala | Superada |
| 0.13 | Revisión 0.13 | Dato faltante: código de 4 dígitos visible en la pantalla del data center, pensado para que un jugador lo deduzca solo; demo para un solo jugador, todos los pasos obligatorios | Superada |
| 0.14 | Revisión 0.14 | Leyenda reescrita para un solo estudiante (sin grupo); demo: todos los pasos de la ruta obligatorios | Superada |
| 0.15 | Revisión 0.15 | Dinámica de persecución con referencias: director y vigilancia (Alien: Isolation), quedarse quieto mientras se lo mira (Lethal Company), escondites que el fantasma aprende (Alien: Isolation) y detección binaria de sigilo reactivo (Amnesia, Outlast) | Superada |
| 0.16 | Revisión 0.16 | La mirada deja de ser regla central: el fantasma se mueve siempre y solo da un aviso visual (latido); la persecución depende de la cercanía detectada | Superada |
| 0.17 | Revisión 0.17 | Zonas seguras definidas (una por piso, con puerta cerrable y cargador); dificultad con valores concretos para Novato, Normal y Pesadilla | Superada |
| 0.18 | Revisión 0.18 | Usuario confirma la tabla de dificultad y el tiempo perdido tras morir (15/30/45 min) | Superada |
| 0.19 | Revisión 0.19 | **Motor cambiado a Godot 4** (antes Unity); misiones obligatorias y opcionales definidas; tipos de acceso mixtos; leyenda adoptada para la demo; esconderse en 5 s; relojes en cada piso con tramos estrictos; recursos de assets reducidos a los datos del edificio ya recolectados | Borrador |

> **Nota de estado:** lo que viene de la propuesta original y lo que el usuario confirmó está como **Confirmado**. Las propuestas nuevas de esta versión están como **Propuesta** y necesitan aprobación. Los assets listados en la sección 14 se encontraron en búsqueda web; su licencia exacta debe verificarse antes de usarlos.

## Índice

1. Resumen ejecutivo
2. Visión y objetivos
3. Pilares de diseño
4. Género, referencias y diferenciación
5. Bucle principal y ritmo
6. Mecánicas y sistemas
7. Historia, mundo y narrativa
8. Niveles, mapas y progresión
9. Personajes, enemigos y entidades
10. Dirección artística
11. Interfaz y experiencia de usuario (UI/UX)
12. Audio
13. Alcance (MVP y fuera de alcance)
14. Contenido y lista de recursos
15. Requisitos de calidad
16. Riesgos y mitigaciones
17. Plan de producción
18. Criterios de aceptación
19. Glosario
20. Decisiones pendientes

---

## 1. Resumen ejecutivo

**El Último Estudiante** es un videojuego 3D de terror y suspenso en primera persona, desarrollado en Godot 4, ambientado en la Facultad de Ingeniería de Sistemas. El jugador es un estudiante que se queda trabajando hasta tarde y descubre que el edificio no lo deja salir. Recorre salones, laboratorios y oficinas; para avanzar necesita llaves y accesos que obtiene cumpliendo misiones de su carrera y sus cursos, algunas en pisos distintos a donde están las puertas que quiere abrir. Para salir necesita obtener la llave de la **puerta principal del piso 1** y salir por ella antes de las 3:00 a. m., mientras evita a un fantasma que se vuelve más peligroso con la noche.

- **Una frase:** *un edificio universitario conocido se convierte, de noche, en una red de puertas cerradas y misiones pendientes, con una presencia que avanza mientras el jugador estudia para salir vivo.*
- **Duración estimada:** 20–40 minutos por partida.
- **Motor:** Godot 4. **Perspectiva:** primera persona. **Plataforma:** PC (teclado y ratón).

## 2. Visión y objetivos

| Elemento | Definición | Estado |
|---|---|---|
| Experiencia deseada | Tensión, miedo e incertidumbre; sensación de vulnerabilidad sin combate | Confirmado |
| Fantasía del jugador | "Sobrevivir solo una noche dentro de mi propia facultad" | Confirmado |
| Público objetivo | Jóvenes (16+) que disfruten del terror sin combate; comunidad universitaria | Propuesta |
| Plataforma | Solo PC (teclado y ratón) | Confirmado |
| Duración | 20–40 min por partida, con rejugabilidad por rutas y ritmo | Confirmado |

Objetivos de diseño:

1. Convertir un lugar cotidiano y conocido en un escenario amenazante.
2. Generar tensión con recursos limitados en lugar de combate.
3. Mantener una duración corta y concentrada, sin relleno.
4. Que cada zona tenga una función distinta, para que el jugador no repita el mismo patrón.

## 3. Pilares de diseño

1. **Lo cotidiano como terror.** Salones, laboratorios, oficinas y pasillos reales de la facultad son el escenario. Toda decisión visual, sonora y de niveles debe volver inquietante lo conocido.
2. **Vulnerabilidad, no combate.** El jugador nunca enfrenta al fantasma: huye, se esconde o lo disuade.
3. **Presión por recursos.** La batería del teléfono convierte cada decisión en un intercambio: avanzar o sobrevivir.
4. **La noche empeora todo.** El tiempo es el enemigo invisible: cuantas más horas pasan, menos seguro es el edificio.
5. **Densidad sobre tamaño.** El edificio es pequeño y conocido; el valor está en cómo se conectan sus espacios, no en cuánto se explora.
6. **Estudiar también es sobrevivir.** Las misiones salen de la vida académica (carrera y cursos), para que el edificio tenga sentido como lugar de estudio.
7. **Una red, no una línea.** Las llaves y accesos forman una red de dependencias entre pisos. El jugador puede resolverla de más de una forma.

## 4. Género, referencias y diferenciación

- **Género:** terror y suspenso.
- **Estilo:** terror psicológico y supervivencia.
- **Perspectiva:** primera persona. **Motor:** Godot 4.

**Referencias:** la propuesta original no incluye juegos de referencia. *Sugerencias (no confirmadas):* juegos de terror sin combate centrados en escapar y administrar recursos. El usuario decide si nombra referencias concretas.

**Diferenciación:**

| Rasgo | Aporta |
|---|---|
| Escenario real (una facultad concreta, con salones y laboratorios reconocibles) | Identificación y terror "en casa" |
| Teléfono con batería y música disuasoria | Recurso moderno, reconocible y tenso |
| Límite de hora real (10:00 p. m. → 3:00 a. m.) | Progresión de amenaza legible |
| Red de llaves y accesos entre pisos | Decisiones de ruta que no son lineales |
| Misiones académicas y juegos del edificio (ping pong, ajedrez) | Vínculo con la vida del jugador y variedad de actividades |
| Sin combate | Vulnerabilidad pura |

## 5. Bucle principal y ritmo

**Bucle de juego (*core loop*):**

```
Explorar → elegir una misión disponible → resolver el reto (estudio, juego o sigilo)
→ conseguir una llave o acceso → abrir una nueva zona (puede estar en otro piso)
→ gestionar batería y escondites mientras el fantasma avanza
→ repetir hasta obtener la llave de la puerta principal → bajar al piso 1 y salir
→ escapar antes de las 3:00 a. m.
```

**Ritmo de la noche (tramo confirmado en la propuesta):**

| Horario | Estado del edificio | Comportamiento del fantasma |
|---|---|---|
| 10:00 – 11:00 p. m. | Parece abandonado; primeros sucesos extraños | Ausente o casi ausente |
| 11:00 p. m. – 1:00 a. m. | El jugador aprende a detectarlo | Apariciones iniciales |
| 1:00 – 2:00 a. m. | Desplazarse se vuelve peligroso | Apariciones frecuentes |
| 2:00 – 3:00 a. m. | Último tramo, máxima presión | Máxima agresividad y velocidad |
| 3:00 a. m. | **Derrota:** el jugador sigue dentro | — |

*Pendiente de decisión:* si los tramos horarios son estrictos o escalonados según el progreso del jugador.

## 6. Mecánicas y sistemas

### 6.1 Movimiento y cámara (primera persona)

- **Objetivo de diseño:** presión física constante: el jugador se mueve bien, pero nunca es más rápido que la amenaza máxima.
- **Reglas:** caminar y correr; correr consume resistencia (*Propuesta*); sin combate ni salto relevante.
- **Entrada:** WASD y ratón (*Propuesta*, controles definitivos pendientes).
- **Casos límite:** bloquear cámara en interacciones; evitar mareo (FOV fijo, sin head-bob intenso — *Propuesta*).
- **Estado:** Propuesta (el género y la perspectiva están confirmados; los valores no).

### 6.2 Interacción y exploración

- **Objetivo de diseño:** el jugador debe leer el entorno: puertas, pizarras, objetos, notas.
- **Reglas:** abrir puertas (algunas requieren llave o acceso), recoger objetos clave, leer pistas breves en pizarras y carteles.
- **Resultado visible:** puerta abre o cierra, llave pasa al inventario mínimo, texto de pista en pantalla.
- **Estado:** Confirmado en lo esencial; detalle de controles: Propuesta.

### 6.3 Teléfono y batería (recurso de supervivencia)

| Campo | Contenido |
|---|---|
| Objetivo de diseño | Recurso limitado que fuerza decisiones bajo presión |
| Descripción | El jugador tiene un teléfono con batería limitada. La batería alimenta la música disuasoria y, según se decida, la linterna |
| Activación | Botón de música / botón de linterna (*Propuesta* de controles) |
| Reglas | La batería se consume al usar funciones; se recarga en cargadores de zonas seguras; no hay carga fuera de zonas seguras |
| Resultado visible | Medidor de batería siempre visible; el teléfono se apaga visualmente con batería en 0 |
| Casos límite | Batería en 0: el jugador queda sin disuasión, pero sigue pudiendo explorar, esconderse y cumplir misiones |
| Relación con otros sistemas | Alimenta la música disuasoria, las zonas seguras y las decisiones del bucle principal |
| Criterios de aceptación | Una partida completa permite al menos dos usos decisivos de la música sin recargar si el jugador gestiona bien |
| Estado | **Confirmado** (batería limitada y cargadores en zonas seguras); consumo exacto: Pendiente |

### 6.4 Música del teléfono (disuasión)

- **Objetivo de diseño:** única defensa activa del jugador, con coste.
- **Descripción:** al reproducir una música, el fantasma no puede acercarse durante un tiempo limitado.
- **Reglas:** duración y enfriamiento (*cooldown*) limitados (*Propuesta*); no mata ni hace desaparecer al fantasma, solo lo retrasa.
- **Decisiones que provoca:** usarla ahora o esconderse y conservar batería.
- **Estado:** Confirmado en lo esencial; duración exacta: Pendiente.

### 6.5 Zonas seguras y cargadores (propuesta v0.17)

- **Objetivo de diseño:** refugios que crean un mapa mental de "peligro / calma" y hacen viable la gestión de la batería (6.13).
- **Reglas:**
  - El fantasma no entra. Puede esperar afuera, en el pasillo.
  - Hay **una zona segura por piso** (pisos 1 a 4). El sótano no tiene zona segura: es el lugar más tenso.
  - La zona segura es un salón o laboratorio con puerta que se cierra por dentro.
  - Dentro, el cargador recupera +20 % de batería por minuto (6.13). La batería no se drena dentro.
  - El reloj sigue corriendo dentro. Estar a salvo no detiene la noche.
  - Una zona segura visitada queda registrada en el teléfono. Es el punto de reaparición después de morir (6.10).
- **Ubicación propuesta (para la demo):**
  - Piso 1: Aula 01 (puerta con pestillo).
  - Piso 2: oficina del decano.
  - Piso 3: sala de investigación (inicio de la demo).
  - Piso 4: sala de reuniones docentes.
- **Visibilidad:** no se ven en el mapa hasta que el jugador entra por primera vez. Esto premia la exploración y evita que el mapa sea una lista de refugios.
- **Referencias:**
  - *Amnesia: The Bunker:* la sala segura "puede no ser segura" en el modo Shell Shock, lo que refuerza la tensión sin quitar el refugio en el modo normal.
  - *Alien: Isolation:* los puntos de guardado son escasos y se encuentran en lugares planeados.
  - *Resident Evil:* las salas de máquina de escribir son un refugio con un costo de tiempo, no un refugio gratis.
- **Estado:** propuesta. Cantidad y ubicación se confirman en el prototipo.

### 6.6 Esconderse (*stealth* pasivo)

- **Objetivo de diseño:** alternativa silenciosa a gastar batería.
- **Reglas (confirmadas):** esconderse es mecánica del juego. El jugador se oculta en rincones, aulas a oscuras o detrás de mobiliario; si el fantasma no lo ve y el jugador evita el ruido, lo pierde.
- **Costo (confirmado por el usuario):** con la batería en 0 no se puede esconder, ni usar la música ni la linterna. Esconderse usa el modo silencioso del teléfono, que consume batería.
- **Propuesta de lugares:** detrás de pizarras, bajo mesas de laboratorio, dentro de los cubículos de docentes, en el depósito de limpieza.
- **Decidido:** el fantasma pierde al jugador tras 5 s sin verlo, si el jugador está escondido y en silencio. El ruido no es un medidor visible.

### 6.7 Entidad fantasma (IA)

Ver ficha completa en la sección 9.

### 6.8 Misiones

- **Objetivo de diseño:** dar al jugador objetivos que se sientan parte de la vida universitaria y que lo obliguen a moverse por el edificio.
- **Tipo de misiones (confirmado):** variadas, relacionadas con la carrera y los cursos que se llevan. Tienen cierta relación con el terror, sin ser el eje del juego.
- **Tipos de reto (Propuesta, para evitar monotonía):**

| Tipo de reto | Qué hace el jugador | Dónde ocurre | Ejemplo |
|---|---|---|---|
| Académico | Resuelve un problema de algoritmos, una consulta de bases de datos o un circuito en una pizarra o ficha | Salones y laboratorios | Completar un algoritmo de búsqueda escrito en una pizarra |
| Juego | Gana una partida a alguien o a una máquina | Sótano (ping pong, ajedrez) | Ganar un partido de ping pong de la EPIS |
| Sigilo | Cruza una zona sin ser detectado durante un tiempo | Oficinas, pasillos | Llegar a la secretaría sin hacer ruido |
| Ruta | Debe recorrer un tramo en un tiempo límite antes de que cambie el tramo horario | Cualquier piso | Llegar al piso 3 antes de la medianoche |
| Búsqueda | Encuentra un objeto escondido en el entorno | Cualquier zona | Un papel de examen perdido en una oficina |

- **Estructura:** cada piso ofrece varias misiones. Un jugador puede cumplirlas en el orden que elija, pero algunas dependen de llaves o accesos (6.11).
- **Salida (confirmado por el usuario):** para escapar, el jugador debe reunir las **4 herramientas** (una llave en cada uno de estos lugares: piso 2, piso 3, piso 4 y sótano) y con ellas obtener la **llave de la puerta principal**, que es el último eslabón de la red de accesos (6.11). Después sale por esa puerta en el piso 1.
- **Decidido:** las 5 herramientas y la llave final son obligatorias. Cada piso tiene 2 misiones opcionales que dan pistas y no afectan la salida. Los tipos de acceso son mixtos (6.11).
- **Estado:** Confirmado el principio; los tipos de reto y ejemplos: Propuesta.

### 6.9 Reloj y condición de derrota

- **Reglas (confirmadas):** la partida comienza a las 10:00 p. m.; a las 3:00 a. m., si el jugador sigue dentro, pierde.
- **Forma del reloj (confirmado):** reloj análogo diegético, es decir, un reloj que existe dentro del mundo del juego (por ejemplo, en un aula o en la pared de la secretaría), no un HUD digital.
- **Decidido:** un reloj por piso, junto a la escalera. Los tramos son estrictos y cada cambio suena en todos los relojes.

### 6.10 Encuentro con el fantasma, reaparición y guardado

- **Decisión confirmada:** si el estudiante queda sin batería y el fantasma lo alcanza (6.13), el jugador muere y reaparece en la última zona segura visitada, pero **pierde tiempo de reloj**.
- **Reglas derivadas:**
  - El tiempo perdido se define como un valor fijo o variable (*Pendiente*).
  - Las misiones ya cumplidas se conservan tras la reaparición (*Supuesto de trabajo*, a confirmar).
  - **Confirmado:** el edificio cambia tras la muerte: se abren o cierran rutas y accesos, como en Amnesia y Alien: Isolation, para no repetir la misma partida.
  - No hay guardado manual: la experiencia dura 20–40 minutos y la muerte solo reinicia desde la zona segura.
- **Estado:** Confirmado el principio; valores y reglas de misiones tras la muerte: Pendiente.

### 6.11 Red de llaves y accesos (propuesta nueva)

Este sistema decide cómo se recorre el edificio. Cada zona cerrada necesita una llave o un acceso; las llaves se obtienen cumpliendo misiones que pueden estar en otro piso.

- **Principio:** el jugador puede estar en el piso 4 y necesitar bajar al piso 1 para conseguir una llave o un acceso, cumplir un reto allí y volver a subir. Esto convierte el edificio en una red de dependencias, no en una escalera lineal.
- **No lineal (confirmado por el usuario):** el jugador debe bajar a un piso por una misión y subir de nuevo, varias veces en una misma partida. Son válidas todas las combinaciones de subidas y bajadas que cumplan la red.
- **Ejemplos de recorrido (ilustrativos):**
  - Piso 4 → piso 1 (llave en el aula 01) → piso 4 (abre la oficina del decano) → piso 2 (laboratorio) → sótano (partido de ping pong) → piso 1 (salida).
  - Piso 4 → sótano (objeto en el almacén) → piso 3 (acceso por tiempo) → piso 1 (reto académico) → piso 3 (llave de la sala de trabajo) → piso 1 (salida).
- **Regla de diseño:** cada piso debe permitir volver a los pisos ya visitados sin que el fantasma cierre la ruta de forma permanente.
- **Tipos de acceso (Propuesta):**
  - **Llave física:** se encuentra o se gana en un reto. Ej.: llave del aula 02.
  - **Acceso por misión:** la secretaría o la oficina del decano se abren al completar una misión académica.
  - **Acceso por tiempo:** algunos accesos solo funcionan en ciertos tramos horarios (por ejemplo, el laboratorio se abre solo hasta las 12:00 a. m.).
- **Regla de diseño:** toda salida debe tener al menos **dos caminos** para llegar a la puerta principal del piso 1, para que el jugador pueda cambiar de ruta si el fantasma bloquea una.
- **Escalera y ascensor (confirmado):** la escalera principal es la única ruta vertical jugable. El ascensor no es jugable (queda como decorado o cerrado).
- **Llave final variable (confirmado):** la llave de la puerta principal cambia de lugar en cada partida. Solo se puede buscar después de reunir las 4 herramientas. La red de accesos se genera con varias opciones posibles, para subir la rejugabilidad.
- **Regla de diseño:** ningún acceso es imposible de completar. Si una llave se pierde o queda fuera de alcance, debe existir una alternativa o una forma de recuperarla.
- **Ejemplo de red (ilustrativo):** la llave del laboratorio del piso 2 está en el sótano, detrás del partido de ping pong; la oficina del decano en el piso 4 necesita un reto de algoritmos en el aula 01 del piso 1.
- **Estado:** Propuesta; requiere confirmación de la regla de dos caminos y de los tipos de acceso.

### 6.12 Dificultad (propuesta v0.17)

La dificultad combina tres ejes: el tiempo (reloj y tramos), la batería del estudiante (6.13) y la red de accesos (6.11). No depende solo de enemigos más rápidos.

| Parámetro | Novato | Normal | Pesadilla |
|---|---|---|---|
| Drenaje de batería (multiplicador) | ×0.75 | ×1.0 | ×1.5 |
| Velocidad del fantasma | ×0.8 | ×1.0 | ×1.25 |
| Distancia de detección | 6 m | 8 m | 10 m |
| Intervalo del director (6.13, 9.3) | 120 s | 90 s | 60 s |
| Llave final | Cambia de lugar, con pista visible en el teléfono | Cambia de lugar, con pista en la pantalla del data center | Cambia de lugar, con pista solo en la sala de investigación |
| Tiempo perdido tras morir (reloj del juego) | 15 min | 30 min | 45 min |
| Zonas seguras | Todas visibles desde el inicio | Se descubren al entrar | Se descubren al entrar |

- **Referencias:**
  - *Phasmophobia:* cinco presets que cambian evidencia, velocidad de la cordura y recompensa. Adoptamos el mismo principio: cada preset cambia varios ejes a la vez.
  - *Alien: Isolation:* Novato reduce la presión y Pesadilla la aumenta, sin cambiar las reglas.
  - *Amnesia: The Bunker:* Shell Shock aleatoriza objetos y no garantiza el guardado. Lo tomamos solo como referencia para el modo Pesadilla.
- **Decisión propuesta:** tres presets. El modo personalizado queda para una fase posterior.
- **Demo:** los 8 pasos de la ruta (8.2) son obligatorios en los tres presets. El preset cambia valores, no la ruta.
- **Estado:** valores confirmados por el usuario; se ajustan con jugadores de prueba.

### 6.13 Batería y vida del estudiante: sistema combinado (decidido en v0.6)

El usuario pidió combinar la batería del teléfono con la vida del estudiante. **Decisión: opción A**, un solo medidor.

**Opción A (elegida): un solo medidor, la batería del teléfono.**

- **Idea central:** la batería del teléfono es la vida del estudiante. El jugador la ve en la pantalla del teléfono, que puede revisar con un botón; no hay barra aparte.
- **Qué la baja:** el uso de música y linterna; esconderse (modo silencioso); la oscuridad (confirmado: drena lento en todo el juego); la cercanía del fantasma (baja a golpes, como un susto).
- **Qué la recarga:** cargadores en zonas seguras (6.5). No se recarga en otro lugar.
- **Valores propuestos (a ajustar en el prototipo):**
  - Oscuridad: −1 % por minuto.
  - Linterna encendida: −1 % por minuto.
  - Esconderse (modo silencioso): −2 % por minuto.
  - Música: −5 % por cada 30 s de uso; enfriamiento de 60 s.
  - Susto (fantasma a menos de 3 m, según el diseño): −15 % por evento, con al menos 2 s entre eventos.
  - Cargador en zona segura: +20 % por minuto.
- **Umbrales (propuesta):**
  - **Alta (más de 50 %):** el estudiante está estable; todas las acciones disponibles.
  - **Baja (10 a 50 %):** la pantalla tiembla y el sonido se distorsiona; el fantasma se vuelve más difícil de evitar.
  - **Sin batería (0 %):** el teléfono se apaga. El estudiante no puede esconderse, poner música ni usar linterna. Si el fantasma lo alcanza en este estado, el jugador muere y reaparece según 6.10.
- **Por qué es mejor que dos medidores:** el jugador tiene una sola decisión que vigilar, y cada acción tiene un costo visible. Reduce el HUD y refuerza la idea de la noche.
- **Riesgo que hay que evitar:** en varios juegos, las baterías se vuelven una búsqueda de objetos repetitiva. Lethal Company y su linterna son un ejemplo de lo que se critica en foros. *Mitigación:* las cargas se ubican en las zonas seguras y en la ruta de la red de accesos (6.11), no como objetos sueltos que haya que buscar.

**Referencias usadas para decidir:**

| Juego | Qué aporta | Qué tomamos |
|---|---|---|
| Phasmophobia | La cordura baja en la oscuridad y determina cuándo el fantasma puede cazar. Hay un monitor visible en la camioneta | Un medidor que condiciona la amenaza y se muestra en el mundo del juego |
| Amnesia: The Dark Descent | La oscuridad afecta la mente, no la salud física; el mapa cambia tras la muerte | El desgaste mental por oscuridad; reaparición con cambios en la ruta (6.10) |
| Alien: Isolation (Frictional) | El jugador solo puede correr, esconderse o morir; el mapa cambia tras cada muerte para no repetir | La regla de no pelear y la variación de rutas |
| Amnesia: The Bunker / Lethal Company | La linterna necesita energía; los jugadores critican cuando la batería se vuelve una búsqueda aburrida | Recargas en lugares planeados, no aleatorias |

*Fuentes:* wiki de Phasmophobia (Fandom y Fextralife), Game Developer (Thomas Grip, *Amnesia's Sanity Meter*, 2014), Frictional Games (*Alien: Isolation and The Two Hardest Problems in Horror*, 2014), Reddit r/HorrorGaming (2024).

**Opción B (dos medidores, de la v0.4):**

- **Objetivo de diseño:** un segundo recurso, distinto de la batería, que mide cuánto aguanta el estudiante antes de caer. Permite que el encuentro con el fantasma sea una amenaza gradual y no un fin inmediato.
- **Reglas (propuesta):**
  - La vida baja cuando el fantasma está cerca o alcanza al jugador.
  - La vida se recupera dentro de zonas seguras.
  - Si la vida llega a 0, el jugador muere y reaparece según 6.10.
  - Las misiones cumplidas no restauran vida (*Supuesto de trabajo*).
- **Resultado visible:** barra de vida en el teléfono o indicador de respiración y pulso, sin HUD intrusivo (*Propuesta*).
- **Pendiente:** si la vida también baja por oscuridad o por ruidos fuertes; cuánto dura una aparición del fantasma sobre la vida; si la barra es visible siempre.
- **Estado:** Propuesta; interpretación de "la vida del alumno" a confirmar.

## 7. Historia, mundo y narrativa

- **Premisa (confirmada):** un estudiante que trabaja hasta tarde queda atrapado en la Facultad de Ingeniería de Sistemas; una presencia sobrenatural recorre los pisos y el jugador debe cumplir sus misiones para salir por la puerta principal.
- **Tono:** terror cotidiano, soledad, incertidumbre, con humor universitario leve al inicio que se va apagando.
- **Reglas del mundo:** el edificio es real y reconocible de día; de noche, las luces fallan, las puertas se cierran solas y aparecen sonidos y apariciones.

**Leyenda: "Falta un dato" (propuesta v0.14):**

> Hace dos semestres, un estudiante se quedó solo hasta tarde en la sala de investigación del piso 3 para terminar un proyecto que debía entregar a las 8:00 a. m. Trabajaba con datos del data center del piso 2.
>
> Escribió en la pizarra: "Falta un dato. Vuelvo en 5 minutos." Bajó a buscarlo y no volvió. Al amanecer, la sala estaba cerrada desde dentro, y las piezas de su proyecto estaban repartidas en cada piso, como si las hubiera ido dejando al bajar.
>
> Desde entonces, cada madrugada, el estudiante vuelve a la sala a buscar el dato que falta. Su voz suena en los pasillos repitiendo "vuelvo en 5 minutos". Quien se acerca demasiado a la sala queda atrapado con él.
>
> El fantasma no pide ayuda a nadie: busca al jugador para que termine el trabajo que él dejó. Escribir el código correcto en la pizarra de la sala abre la puerta principal. Si el jugador no lo consigue antes de las 3:00 a. m., se queda en la sala con el fantasma.

- **Por qué es llamativa:** la amenaza es un estudiante con un problema real de la carrera (la entrega, el dato que falta, la soledad de la noche). El jugador entiende el motivo sin explicación.
- **Conexión con el juego:** la sala de investigación del piso 3 es el inicio de la demo. Las cinco piezas del proyecto son las herramientas (una por piso). El código aparece en la pantalla del data center (piso 2).
- **Pendiente:** cuánto se revela del estudiante (solo lo que el jugador encuentra en la sala, las notas y la pantalla del data center).

- **Estructura narrativa:** lineal y ambiental. La historia se cuenta con el entorno; cantidad de notas, objetos o diarios: Pendiente.
- **Finales:** un final: escapar por la puerta principal antes de las 3:00 a. m. Un final alternativo (*Propuesta*) sería contenido futuro.

## 8. Niveles, mapas y progresión

**Estructura del mundo:** 4 pisos y el sótano (jugable, confirmado). La salida es la puerta principal del piso 1.

```
Piso 4  ← inicio de la partida; salones, oficinas y cubículos de docentes; herramienta de piso
Piso 3  ← laboratorios, sala de investigación (inicio de la demo), oficina sin rótulo; herramienta de piso
Piso 2  ← laboratorios, data center, oficina del decano y salas de trabajo; herramienta de piso
Piso 1  ← aulas, Aula Magna, hall y puerta principal = salida (requiere la llave final); herramienta de piso
Sótano  ← playa, mesas de ping pong de la EPIS, tableros de ajedrez, depósito, almacén de objetos; herramienta de sótano
```

**Recorrido (confirmado):** la partida empieza en el piso 4. El jugador puede subir y bajar, pero los accesos de cada zona dependen de llaves y misiones (6.11). El objetivo final siempre es llegar a la puerta principal del piso 1.

*Referencia del edificio:* según [`docs/edificio/`](../edificio/README.md), el acceso principal está en el Nivel 1 (N1), y el piso 1 del GDD se asocia a ese nivel. El sótano corresponde al semisótano (SS), donde están la playa, el depósito y la escalera.

### 8.1 Escenarios y recintos jugables

Los recintos salen de las láminas OGIU de 2024 (ver [15_distribucion_planos_2024.md](../edificio/15_distribucion_planos_2024.md)). Solo se modelan los que tienen una función de juego.

| Piso | Escenarios jugables | Función en el juego |
|---|---|---|
| Piso 1 | Aula 01 (aforo 40), Aula 02 (aforo 40), Aula Magna (aforo 72), hall, puerta principal | Retos académicos, salida |
| Piso 2 | Laboratorios (2), data center (4 racks), oficina del decano, secretaría del decano, salas de trabajo (24) | Accesos, llaves, zona segura |
| Piso 3 | Laboratorios (2), racks, salas de trabajo (24), oficina sin rótulo | Accesos, sigilo |
| Piso 4 | Cubículos de docentes (C-01 a C-11), sala de reuniones docentes (40), secretaría, Dirección de Estudios, Dirección de Departamento | Misiones de búsqueda, zona segura, inicio |
| Sótano | Playa, depósito de limpieza, almacén de objetos, mesas de ping pong de la EPIS, tableros de ajedrez | Retos de juego, llaves, objetos guardados |

*Cuidado:* los nombres S-01 a S-04 y los números de racks figuran en las láminas; su uso exacto debe confirmarse antes de usarlos en el juego.

| Elemento de diseño | Propuesta |
|---|---|
| Composición por piso | Mezcla de salones, laboratorios y oficinas, con una función distinta por piso |
| Ritmo por piso | Más espacio tranquilo al inicio (piso 4); más pasillos largos y visibilidad reducida en el piso 1 |
| Puntos de control | Zonas seguras, una o dos por piso (Pendiente) |
| Objetivo visible por piso | Las misiones, señaladas por pistas o un registro en el teléfono |
| Variedad de ritmo | Cada piso mezcla dos tipos de reto (6.8) para no repetir el mismo patrón |

### 8.2 Ruta de la demo (fija, una sola)

Para la demo hay **una sola ruta**, con retornos entre pisos para cumplir la red de accesos (6.11). Empieza en la sala de investigación del piso 3 y tiene **5 herramientas** (una por piso, más el sótano). No tiene bifurcaciones.

| Paso | Lugar | Qué hace el jugador | Resultado |
|---|---|---|---|
| 1 | Piso 3, sala de investigación (inicio) | Reto de búsqueda: encontrar la tarjeta de la sala y leer la nota "Falta un dato" | Llave del laboratorio del piso 3 |
| 2 | Piso 3, laboratorio | Usa la llave; reto académico: corregir un algoritmo en la pantalla | Herramienta del piso 3 (cable de datos) |
| 3 | Subir al piso 4, secretaría de Dirección de Estudios | Sigilo: cruzar sin ser detectado por el fantasma | Herramienta del piso 4 (disco del proyecto) y llave de la oficina del decano |
| 4 | Bajar al piso 2, oficina del decano y data center | Usa la llave; ruta de tiempo: llegar antes del cambio de tramo | Herramienta del piso 2 (memoria del proyecto) y pista del dato faltante en la pantalla del data center |
| 5 | Bajar al piso 1, Aula 01 | Reto académico: resolver un problema en la pizarra | Herramienta del piso 1 (cargador) |
| 6 | Bajar al sótano, almacén | Reto de búsqueda entre objetos guardados, con la batería en uso | Herramienta del sótano (carpeta con las notas) |
| 7 | Subir al piso 3, sala de investigación | Con las 5 piezas reunidas, escribir el dato faltante en la pizarra | Se abre la llave de la puerta principal |
| 8 | Bajar al piso 1, hall | Salida: cruzar la puerta antes de las 3:00 a. m. | Victoria |

- **Recorrido:** piso 3 → piso 4 → piso 2 → piso 1 → sótano → piso 3 → piso 1. Cuatro cambios de dirección y retornos a la sala de investigación.
- **Duración esperada:** 20 a 25 min. Ajustar con jugadores de prueba.
- **Dato faltante (decidido para la demo):** un código de 4 dígitos que aparece en la pantalla del data center (paso 4). Se escribe en la pizarra del paso 7. Está a la vista y no depende de otro jugador, para que un jugador lo resuelva solo.
- **Obligatoriedad (decidido para la demo):** las misiones de los 8 pasos son obligatorias. No hay misiones opcionales en esta ruta.

*Pendiente de decisión:* diseño concreto de cada piso (plano de juego, distribución de misiones, fidelidad al edificio real).

## 9. Personajes, enemigos y entidades

### 9.1 El jugador — "El Estudiante" (*nombre provisional*)

- **Rol:** protagonista jugable, sin nombre definido.
- **Capacidades:** moverse, correr, interactuar, usar el teléfono, esconderse, cumplir misiones.
- **Estado:** Confirmado en rol; aspecto y voz: Pendiente (en primera persona solo se ven manos y menús — *Supuesto de trabajo*).

### 9.2 El Fantasma (enemigo único)

| Campo | Contenido |
|---|---|
| Objetivo de diseño | Amenaza omnipresente e invencible que crece con el reloj |
| Comportamiento observable | Patrulla o se materializa por pisos; busca al jugador; se acerca hasta alcanzarlo si no se actúa |
| Estímulos que lo delatan | Sonidos que produce, apariciones visibles, luces que fallan cerca de él (confirmados en la propuesta) |
| Debilidad | La música del teléfono lo frena un tiempo limitado; las zonas seguras lo excluyen; puede perder al jugador si se esconde (6.6) |
| Movimiento entre pisos | Solo por la escalera principal; el ascensor le está cerrado (confirmado) |
| Escalado | Cada tramo horario: mayor frecuencia de apariciones y mayor velocidad (confirmado) |
| Interacción con el jugador | Si alcanza al jugador, este muere y reaparece en la última zona segura con pérdida de tiempo (6.10) |
| Pistas de la leyenda | Su voz suena en los pasillos repitiendo "vuelvo en 5 minutos". Su nota está en la pizarra de la sala de investigación del piso 3 (7) |
| Diseño visual | Pendiente; debe ser legible en la oscuridad (silueta, sonido distintivo) |

### 9.3 Dinámica de persecución (propuesta v0.15)

El fantasma persigue al estudiante, pero no lo hace de forma aleatoria. La diseñamos con cuatro reglas tomadas de juegos existentes, adaptadas a un solo jugador.

| Regla | Qué hace | Referencia | Por qué |
|---|---|---|---|
| **Director** | Cada 90 s sin encuentro, el director acerca al fantasma al jugador. Si la tensión fue alta, lo aleja. | *Alien: Isolation* (director que apunta al alien hacia el jugador) | Evita pausas largas y repetitivas. |
| **Aviso visual** | El fantasma se mueve siempre. Si el jugador lo mira, suena un latido que avisa de su cercanía. La mirada no inicia la persecución por sí sola. | *Lethal Company* (el latido de la Ghost Girl como aviso) | Da una señal clara sin volver la mirada una regla central. |
| **Persecución y búsqueda** | Si pierde al jugador, busca en salones y escondites de forma sistemática. | *Alien: Isolation* (búsqueda sistemática al perder al jugador) | La presencia parece inteligente sin ser injusta. |
| **Aprendizaje de escondites** | Tras 3 escapes en la misma zona, revisa ese tipo de escondite (detrás de pizarras, bajo mesas). | *Alien: Isolation* (el alien aprende lockers y ductos tras varias huidas) | Obliga a variar la estrategia. |

**Detección:** es binaria, como en el sigilo reactivo de *Amnesia* y *Outlast*: el jugador está visto o no lo está. No hay porcentajes visibles. Esto hace la regla fácil de entender en la demo.

**Estados del fantasma:**

- **Vigilia:** camina por el piso, emite sonidos (pasos, voz de "vuelvo en 5 minutos"). El jugador lo escucha, no lo ve con claridad.
- **Acecho:** el jugador lo ve de lejos. Suena el latido y el director decide si sigue o se aleja.
- **Persecución:** empieza al detectar al jugador a menos de 8 m. El fantasma se mueve sin parar hacia el jugador hasta que lo pierde de vista durante 10 s.
- **Regreso a la sala:** cada madrugada, vuelve a la sala de investigación del piso 3 (7).

**Valores propuestos (a ajustar en el prototipo):** director 90 s, persecución al detectar al jugador a menos de 8 m, pérdida de vista 10 s, aprendizaje tras 3 escapes en la misma zona.

- **Estado:** propuesta. La persecución depende de la cercanía, no de la mirada. Las reglas son las mismas en todos los tramos; lo que cambia es la velocidad y la frecuencia de Vigilia (6.9, 9.2).

*Pendiente de decisión:* ¿hay una sola entidad o varias "copias" en distintos pisos? *Supuesto de trabajo:* una única entidad cuya ubicación se gestiona entre pisos, para no poblar el edificio.

## 10. Dirección artística

- **Estilo (Propuesta):** realista sobrio; la facultad debe reconocerse. Gama fría y oscura, con la luz cálida escasa de las zonas seguras como contraste.
- **Iluminación:** motor principal del miedo: pasillos a medio alumbrar, parpadeos, luz de emergencia (*Propuesta*).
- **Siluetas y legibilidad:** el fantasma debe distinguirse de un fondo oscuro en el momento de la aparición.
- **Detalles de identidad:** mesas de ping pong de la EPIS, tableros de ajedrez, pizarras con ejercicios, carteles de cursos, cubículos con nombres de docentes.
- **Referencias visuales:** Pendiente. Como referencia principal se usa el edificio real.
- **Recursos visuales necesarios:** ver sección 14.

## 11. Interfaz y experiencia de usuario (UI/UX)

- **Filosofía (Propuesta):** HUD mínimo para no romper la inmersión.
- **Elementos del HUD:**
  - Medidor de batería del teléfono — **Confirmado**.
  - Reloj análogo diegético — **Confirmado** (forma); ubicación de los relojes: Pendiente.
  - Indicador de uso de música y enfriamiento — Propuesta.
  - Registro de misiones y llaves — Propuesta (puede ser una pantalla del teléfono).
- **Pantallas:** menú principal, pantalla de muerte (con reaparición), pantalla de derrota (3:00 a. m.), pantalla de victoria (salida por la puerta principal). *(Propuesta)*
- **Controles conceptuales:** moverse, mirar, correr, interactuar, usar música, linterna, esconderse (*Propuesta*).
- **Accesibilidad (Propuesta):** subtítulos, sensibilidad ajustable, opciones para reducir parpadeos de luz (relevante en un juego de terror).

## 12. Audio

El audio es un sistema de juego: el fantasma se delata por el sonido.

| Capa | Contenido | Prioridad |
|---|---|---|
| Ambiente | HVAC nocturno, zumbido fluorescente, viento, silencio denso | Alta |
| Sucesos | Puertas que se cierran, pasos lejanos, sonidos en aulas vacías (confirmados) | Alta |
| Entidad | Firma sonora distintiva del fantasma; intensificación con sus tramos horarios | Alta |
| Música | Tema tenue de fondo; la música del teléfono (fuente diegética) | Alta |
| Juegos | Sonido de pelota de ping pong, fichas de ajedrez, que el fantasma puede escuchar | Media |
| Interfaz | Sonidos mínimos de recogida e interacción | Media |

- **Comportamiento adaptativo (Propuesta):** la música de fondo y el ambiente reaccionan a la cercanía del fantasma y al tramo horario.
- **Diálogos:** ninguno durante la partida (*Supuesto de trabajo*).

## 13. Alcance (MVP y fuera de alcance)

### MVP / prototipo jugable (objetivo del curso)

1. Un piso jugable (piso 4 o piso 1) con salones y oficinas, iluminación de terror y colisión.
2. Movimiento en primera persona e interacción con puertas y llaves.
3. Teléfono con batería, música disuasoria, esconderse y una zona segura con cargador.
4. Fantasma con IA de persecución básica y apariciones, con reaparición tras muerte.
5. Una red mínima de accesos (dos llaves, dos caminos a la salida) y un reto de cada tipo: académico y juego (ping pong o ajedrez).
6. Un tramo de reloj comprimido (por ejemplo: una hora de juego en 8–10 min reales — *Propuesta*) con escalado de agresividad.
7. Condición de victoria (llave de la puerta principal y salida) y derrota (3:00 a. m.).

### Versión inicial completa

- Los 4 pisos y el sótano, con sus misiones, la red de accesos completa y la puerta principal del piso 1 como salida.
- Tramos horarios completos (10:00 p. m. – 3:00 a. m.) y niveles de dificultad (6.12).
- Dirección artística y audio integrados; pantallas de menú.

### Fuera de alcance (no hacer en esta versión)

- Multijugador de cualquier tipo — **no decidido ni aprobado**.
- Combate, armas o daño al fantasma.
- Sistemas de economía, experiencia o desbloqueos entre partidas.
- Doblaje completo, cinemáticas, traducciones.
- Móvil y consola (la plataforma es solo PC, confirmado).

## 14. Contenido y lista de recursos

### 14.0 Recursos que ya tenemos (datos del edificio)

Esta es la información recolectada del edificio real, que está en el mismo repositorio que este documento:

| Recurso | Ubicación | Uso en el juego |
|---|---|---|
| Planos OGIU 2024 (6 láminas: sótano, pisos 1 a 4 y leyenda) | `fotos/` y `referencias_pabellon_una/planos_2024/` | Distribución de salones, laboratorios y oficinas |
| Distribución por nivel y coordenadas de recintos | `docs/edificio/15_distribucion_planos_2024.md` y `docs/edificio/datos/recintos.json` | Base para el *grayboxing* de cada piso |
| Alturas, niveles y geometría general | `docs/edificio/03_geometria_general.md` | Altura de pisos y escalera |
| Fachadas, materiales y colores | `docs/edificio/04_fachadas_materiales_colores.md` | Diseño visual exterior y paleta |
| Fotos del edificio y de la calle | `referencias_pabellon_una/` | Referencia visual para la dirección artística |

*Advertencia:* la geometría es estimada (medida en imagen, escala no calibrada). Sirve para el *grayboxing*; no es una medida de obra.

### 14.1 Recursos a crear o por confirmar

| Recurso | Cantidad estimada | Origen |
|---|---|---|
| Pisos 1–4 y sótano (bloques arquitectónicos) | 5 zonas | Modelado propio (*Propuesta*; empezar con *grayboxing*) |
| Modelo del fantasma + animaciones | 1 entidad, 2–4 animaciones básicas | Pendiente |
| Manos del jugador (interacción) | Opcional | Pendiente |
| Modelo de teléfono + interfaz diegética | 1 | Pendiente (no se encontró un modelo libre adecuado) |
| Relojes análogos diegéticos | Al menos 1 por piso (*Propuesta*) | Modelado propio o asset (ver 14.2) |
| UI (batería, menús, registro de misiones) | Conjunto mínimo | Pendiente |

### 14.2 Assets encontrados en búsqueda web (verificar licencia y compatibilidad con Godot)

*Nota de motor:* el proyecto usa **Godot 4**. Los assets de Unity Asset Store no se importan directamente; solo sirven como referencia o hay que buscar equivalentes en formato glTF/GLB o FBX, que Godot importa bien. Los recursos en GLB y CC0 son los más aptos.

Estos resultados vienen de búsquedas en internet. Las licencias indicadas son las que aparecen en la página del recurso; antes de usarlos hay que abrir la página original y confirmar la licencia exacta.

| Necesidad | Recurso encontrado | Licencia indicada | Uso propuesto |
|---|---|---|---|
| Props de laboratorio | School Science Lab Set (shuriken.studio, GLB, 4.9k triángulos) | Sin licencia visible; "no credit needed" | Mesas, probetas, microscopio en laboratorios |
| Props de laboratorio | Free Laboratory Pack (Unity Asset Store, StormBringer Studios) | EULA estándar de Unity | Solo referencia; no compatible directo con Godot |
| Props de laboratorio | Lab Assets (jamesdev, itch.io) | Gratuito; licencia a confirmar | Pipetas, matraces, equipos |
| Props de salón | School Classrooms Asset Pack (styloo, itch.io) | Licencia a confirmar | Pupitres, sillas, pizarras, estanterías |
| Mesas de ping pong | Ping Pong Table (Grab3D, GLB/FBX) | CC0 | Mesa del sótano |
| Mesas de ping pong | Table Tennis Set (OpenGameArt, RayB2) | CC0 | Mesa y paletas del sótano |
| Tableros de ajedrez | Chess Set Free 3D Model Kit (freegameassets.com) | CC0-1.0 | Tablero y piezas del sótano |
| Tableros de ajedrez | 3D Chess Sets Pack 1 (Polyy.AI, itch.io) | Gratuito; licencia a confirmar | Alternativa de tablero |
| Sonido de tensión | Horror Game Sound Effects Pack (SFXMint) | CC0 | Drones, creaks, latidos, stingers |
| Ambiente de terror | Ambient horror (OpenGameArt, techiew) | CC0 | Ambiente base del edificio |
| Ambiente de terror | Haunted Atmosphere Lite (yetiancai, itch.io) | Gratuito; licencia a confirmar | Capas de ambiente |
| Base de terror (Unity) | FPS Horror Game Starter Pack (Unity Asset Store) | Precio y licencia a confirmar | Solo referencia de controles y sistemas; no compatible directo con Godot |

*Nota:* "Horror Game Essentials" (Unity Asset Store) apareció en la búsqueda, pero su precio no quedó claro y es de Unity; no se incluye.

*Los assets se aplican solo después de confirmar licencia y coherencia visual con la dirección artística (sección 10).*

## 15. Requisitos de calidad

- **Rendimiento (Objetivo sugerido — Propuesta):** 60 FPS en una PC modesta; todo el edificio cargado por pisos (sin *streaming*).
- **Estabilidad:** sin bloqueos en partidas completas de 40 minutos.
- **Usabilidad:** un jugador nuevo entiende el objetivo (salir por la puerta principal) y el recurso (batería) en los primeros 3 minutos — *Criterio propuesto*.
- **Accesibilidad:** opciones de subtítulos y reducción de parpadeos (sección 11) — *Propuesta*.
- **Pruebas:** al menos 3 jugadores externos por iteración del prototipo (*Propuesta*).
- **Licencias:** todo asset usado debe tener licencia registrada en el proyecto antes de entrar al build.

## 16. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|---|---|---|
| Alcance: 4 pisos, sótano y red de accesos | Alto | Empezar con un piso en *grayboxing*; ampliar la red solo después de validarla |
| La red de accesos se vuelve confusa o bloquea al jugador | Alto | Regla de dos caminos (6.11) y pruebas con jugadores |
| La IA del fantasma resulta trivial o injusta | Alto | Definir primero su comportamiento observable (sección 9); prototipar con un solo piso |
| Las misiones no se sienten conectadas con el terror | Medio | Pocas misiones, con pistas ambientales que mezclen estudio y miedo |
| Monotonía de retos | Medio | Mezclar cinco tipos de reto (6.8) y accesos por tiempo (6.11) |
| El miedo depende de assets y audio de calidad | Medio | Priorizar iluminación y sonido sobre modelado fino; usar assets con licencia verificada |
| Licencias de assets no verificadas | Medio | Confirmar licencia de cada asset de 14.2 antes de usarlo |
| Fidelidad al edificio real consume tiempo | Medio | Modelar solo lo reconocible (pasillo principal, aulas, laboratorios, sótano con ping pong) |
| Límite de tiempo frustrante | Medio | Ajustar tramos y dificultad con jugadores de prueba; la reaparición amortigua la muerte (6.10) |
| Rendimiento de iluminación en Godot | Bajo | Iluminación horneada (*lightmaps*) en zonas estáticas, tiempo real solo donde hace falta |

## 17. Plan de producción

Fases relativas (sin fechas comprometidas; el calendario real depende del curso):

| Fase | Entregable | Criterio de finalización |
|---|---|---|
| 1. Preproducción | GDD aprobado, decisiones pendientes resueltas | Usuario aprueba este documento |
| 2. Bloqueo vertical | Un piso en *grayboxing*, movimiento, interacción, un volumen que hace de fantasma | Se puede recorrer el piso, morir y reaparecer |
| 3. Mecánicas núcleo | Teléfono, batería, música, esconderse, zona segura, reloj comprimido, una llave y dos caminos | Bucle completo jugable en 8–10 min |
| 4. Contenido | 4 pisos y sótano, misiones completas, red de accesos, salida por piso 1, escalado horario | Partida completa de principio a fin |
| 5. Pulido | Iluminación final, audio, UI, dificultad, assets con licencia verificada | Cumple los criterios de aceptación |

**Dependencias clave:** decisiones de la sección 20 antes de la fase 3.

## 18. Criterios de aceptación

**Prototipo (fase 3):**

- Un jugador recorre un piso, entiende qué misión debe cumplir y encuentra la llave o acceso sin explicación previa.
- La batería genera decisiones reales: en pruebas, el jugador debe elegir entre avanzar, esconderse o recargar al menos una vez.
- Existen al menos dos caminos para llegar a la salida, y el jugador puede elegir uno.
- Si el fantasma alcanza al jugador, este reaparece en la última zona segura con tiempo perdido, y el jugador lo percibe como castigo justo.

**Versión completa (fase 5):**

- Partida completa de 20–40 minutos sin errores bloqueantes.
- La red de accesos es completable en todos los niveles de dificultad, y la salida por la puerta principal del piso 1 es alcanzable.
- La derrota a las 3:00 a. m. es clara.
- El edificio es reconocible para alguien que conoce la facultad.

## 19. Glosario

| Término | Definición |
|---|---|
| Zona segura | Espacio donde el fantasma no entra y hay cargador |
| Misión | Objetivo académico, de juego, de sigilo, de ruta o de búsqueda, ligado a la carrera y los cursos |
| Llave / acceso | Permiso para abrir una zona cerrada; puede ser física, por misión o por tiempo |
| Red de accesos | Conjunto de dependencias entre llaves, misiones y zonas, que pueden estar en pisos distintos |
| Salida | Puerta principal del piso 1; único punto de escape válido, con la llave final en mano |
| Tramo horario | Fase de la noche (10–11 p. m., 11 p. m.–1 a. m., 1–2 a. m., 2–3 a. m.) con nivel de amenaza definido |
| Disuasión | Uso de la música del teléfono para frenar al fantasma |
| Reloj diegético | Reloj que existe dentro del mundo del juego (por ejemplo, en un aula) |
| Vida del estudiante | Estado del estudiante. En la opción A se representa con la batería del teléfono (6.13) |
| Ruta no lineal | Recorrido que obliga a subir y bajar entre pisos varias veces para cumplir la red de accesos (6.11) |
| Herramienta | Objeto de la propuesta original; su papel exacto queda pendiente (sección 20) |
| *Grayboxing* | Nivel prototipado con formas simples antes del arte final |

## 20. Decisiones pendientes

**Resueltas hasta la revisión 0.19:**

- ✅ Motor: Godot 4 (1, 4, 17, 19).
- ✅ Misiones obligatorias: las 5 herramientas, más la llave final. Cada piso tiene 2 misiones opcionales que dan pistas, sin afectar la salida (6.8).
- ✅ Tipos de acceso: mixtos. Predominan llave y misión; el acceso por tiempo se usa en pocos puntos (6.11).
- ✅ Leyenda "Falta un dato": adoptada para la demo (7).
- ✅ Esconderse: el fantasma pierde al jugador tras 5 s sin verlo, si está escondido y en silencio (6.6).
- ✅ Relojes: uno por piso, junto a la escalera. Los tramos son estrictos y cada cambio suena en todos los relojes (6.9).
- ✅ Recursos de assets: solo la información del edificio ya recolectada (14.0).

**Resueltas hasta la revisión 0.18:**

- ✅ Tabla de dificultad confirmada (6.12).
- ✅ Tiempo perdido tras morir: 15, 30 y 45 min de reloj por preset (6.10, 6.12).

**Resueltas hasta la revisión 0.17:**

- ✅ Zonas seguras: una por piso (pisos 1 a 4), sin zona en el sótano, visibles al entrar por primera vez (6.5).
- ✅ Dificultad con valores concretos para Novato, Normal y Pesadilla (6.12).

**Resueltas hasta la revisión 0.16:**

- ✅ La mirada ya no es la regla central: solo da un aviso visual (9.3).

**Resueltas hasta la revisión 0.15:**

- ✅ Persecución con cuatro reglas: director, mirada, búsqueda sistemática y aprendizaje de escondites (9.3).

**Resueltas hasta la revisión 0.14:**

- ✅ La leyenda depende de un solo jugador: un estudiante, sin grupo (7).
- ✅ Todas las misiones de la ruta de demo son obligatorias (8.2).

**Resueltas hasta la revisión 0.13:**

- ✅ El dato faltante es un código de 4 dígitos visible en el data center, pensado para un solo jugador (8.2).
- ✅ En la demo, los 8 pasos son obligatorios (8.2).

**Resueltas hasta la revisión 0.12:**

- ✅ Son 5 herramientas: una por piso (1 a 4) y una en el sótano (8, 8.2).
- ✅ La leyenda ya no es de egresado ni docente; es un estudiante de la sala de investigación del piso 3 (7).
- ✅ Ruta de demo que empieza en la sala de investigación del piso 3 (8.2).

**Resueltas hasta la revisión 0.11:**

- ✅ Hay herramienta en el piso 1 y en el sótano, además de los pisos 2, 3 y 4 (8, 8.2).
- ✅ La leyenda ya no incluye ajedrez; el fantasma es el docente que pasa lista (7).
- ✅ Ruta fija de demo definida (8.2).

**Resueltas hasta la revisión 0.10:**

- ✅ Se elimina el sistema de visitas (7).
- ✅ Una de las 4 herramientas está en el sótano (8, 6.8).

**Resueltas hasta la revisión 0.9:**

- ✅ Herramientas = llaves de piso (una por piso); reunidas las cuatro, se busca la llave de la puerta principal (6.8, 6.11, 19).
- ✅ Visitas: el Futuro es obligatorio; Pasado y Presente son opcionales; el fantasma no interrumpe (7).

**Resueltas hasta la revisión 0.8:**

- ✅ Valores de drenaje de la batería propuestos (6.13).
- ✅ Dificultad: tres presets con referencias de Phasmophobia, Alien: Isolation y Amnesia: The Bunker (6.12).
- ✅ Estructura de visitas: pasado, presente y futuro, inspirada en la dinámica de *Cuento de Navidad* (7).

**Resueltas hasta la revisión 0.7:**

- ✅ Escalera principal como única ruta vertical; el ascensor no es jugable (8, 6.11).
- ✅ El fantasma usa solo la escalera para moverse entre pisos; el ascensor le está cerrado (9.2).

**Resueltas hasta la revisión 0.6:**

- ✅ Batería y vida: opción A, un solo medidor (6.13).
- ✅ La oscuridad drena la batería lentamente en todo el juego (6.13).
- ✅ La llave final cambia de lugar en cada partida (6.11).
- ✅ Después de morir, el edificio cambia las rutas (6.10).

**Resueltas hasta la revisión 0.5:**

- ✅ Salida: obtener la llave de la puerta principal y después salir (1, 5, 6.8, 19).
- ✅ Esconderse y usar música o linterna cuestan batería; con batería en 0 no se puede hacer nada de eso (6.6, 6.13).

**Resueltas hasta la revisión 0.4:**

- ✅ El sótano también funciona como almacén de objetos (8, 8.1).
- ✅ La red de accesos no es lineal: se sube y se baja entre pisos varias veces (6.11).
- ✅ La dificultad combina tiempo y vida del estudiante (6.12, 6.13).

**Resueltas hasta la revisión 0.3:**

- ✅ Muerte: reaparición en la última zona segura con pérdida de tiempo (6.10).
- ✅ Origen del fantasma: leyenda universitaria (7); texto propuesto, pendiente de aceptación.
- ✅ Inicio en el piso 4; el recorrido es libre, pero los accesos dependen de llaves y misiones (8, 6.11).
- ✅ Salida: puerta principal del piso 1 (1, 5, 8, 13, 18, 19).
- ✅ Esconderse es mecánica (6.6).
- ✅ Plataforma: solo PC (2).
- ✅ Forma del reloj: análogo diegético (6.9, 11).
- ✅ Tipo de misiones: variadas, de la carrera y los cursos (6.8).
- ✅ Escenarios: salones, laboratorios y oficinas (8.1).
- ✅ Sótano: sigue siendo jugable, con mesas de ping pong de la EPIS y tableros de ajedrez (8, 8.1).
- ✅ Llaves y accesos: se obtienen mediante misiones, pueden estar en otro piso, forman una red (6.11).

**Abiertas, por prioridad:**

1. **Versión de Godot:** confirmar Godot 4 (última estable) y GDScript como lenguaje. Propuesta: Godot 4 con GDScript.
2. **Assets externos:** buscar equivalentes en GLB o CC0 para Godot, o usar modelos propios de los planos (14.2).
3. **Cuántas misiones opcionales** por piso en la versión completa (6.8).
4. **Relojes:** confirmar la ubicación junto a la escalera (6.9).
---

*Borrador de diseño v0.3 — requiere revisión del usuario. Este documento no programa el videojuego: es preproducción.*
