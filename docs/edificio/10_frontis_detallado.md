# 10 · Frontis detallado del pabellón EPIS (UNA Puno): documento para modelado en Blender

> **Nota de procedencia de recortes:** los recortes (crops) y scripts citados se generaron en `/tmp` y no se conservaron; derivan de `gob1.jpg` y `lobby_left.jpg` de `referencias_pabellon_una/`. Verificado con `ls` (2026-11-13): los recortes citados (p. ej. `garage.png`, `stone`, `stair_L`, `z_door`, `z_midTop`, `top_left`, `z_leftTower`, `z_rightBlue`) no existen en `referencias_pabellon_una/`.

> **Propósito:** describir el frontis (fachada principal de la calle) con el detalle suficiente para modelarlo "igualito" en Blender. Es documentación pura: no contiene archivos de Blender, scripts ni modelos.
>
> **Regla de lectura:** todo valor lleva su etiqueta de confianza ([README](README.md)): **Oficial**, **Medido en foto**, **Inferido** o **Supuesto**. Lo que no se ve en las fotos es **Supuesto** o **Inferido**; nunca se presenta como medido.
>
> **Estado:** compilación a partir de las 8 imágenes de `referencias_pabellon_una/`. No hay planos ni levantamiento. Las medidas en foto tienen error de **±10 % a ±20 %** (ver sección 9).

## Resumen ejecutivo

- El frontis tiene **cuatro piezas dominantes** de izquierda a derecha: una **torre de muro cortina azul con pórtico gris**, una **pieza de piedra en forma de "7"** con el vestíbulo de vidrio fumé debajo, una **torre de vidrio azul más angosta** con un **volumen blanco de fondo** a la derecha, y el **garaje** en el extremo derecho bajo el volumen blanco.
- El **podio** es una plataforma de hormigón (**deck N1**) a la que se llega por una **escalera exterior de dos tramos** con descanso intermedio.
- **Hallazgo principal:** con la escala de la foto, el deck de N1 queda **≈3.75 m (rango 3.4–3.9)** por encima del pavimento frente al podio. El documento 06 asumía **1.5–1.8 m**. Discrepancia **resuelta en la reconciliación**: el modelo usa **N1 = +3.50 m**, dentro del rango medido (ver [08](08_supuestos_contradicciones_pendientes.md), C-16). Falta confirmar con nivel láser en sitio (P-02).
- Las plantas de altura entre losas salen **≈3.44 m** (rango 3.3–3.6), compatibles con el documento 03.
- La **altura de azotea sobre el pavimento** sale **≈17.5 m**, igual al NPT de azotea del sistema de niveles de [03](03_geometria_general.md) (**+17.50**, con 0.00 = piso del semisótano). Esto apoya C-10 (semisótano a nivel de calle), que queda **abierta** (umbral del portón +0.3 a +0.5 m; ver [08](08_supuestos_contradicciones_pendientes.md), C-10 y C-21).

---

## 1. Resumen y fuentes de imagen

### 1.1 Inventario de imágenes

Solo estas imágenes muestran el edificio (confirmado por el encargo). Según la nota del encargo, una búsqueda web no encontró otras fotos del edificio; las imágenes de la galería de sistemasunap etiquetadas "fachada" son fotos de un estadio no relacionado. **Esta búsqueda no se repitió en esta sesión.**

| Archivo | Tamaño (px) | Vista aprox. | Qué muestra | Calidad para medir | Uso en este documento |
|---|---|---|---|---|---|
| `gob1.jpg` | 1219 × 1200 | Frontal, cámara baja (contrapicado leve) | Frente completo: torre izquierda, pieza de piedra, vestíbulo, escalera, podio, garaje a la derecha | **Alta** (mejor vista; reflejos y JPEG) | **Fuente principal** de todas las medidas en píxeles |
| `fb_1.jpg` | 590 × 443 | Oblicua ~25–35° (Inferido) | Frente con personas en la vereda; se ve el lado izquierdo de la torre | Baja-media | Verificación de número de vanos y de la pieza de piedra |
| `fb_2.jpg` | 441 × 590 | Casi frontal, leve desde la izquierda (Inferido) | Escalera, pieza de piedra, torre izquierda, auto blanco y personas | Baja-media | Verificación de escalera y de la base |
| `fb_3.jpg` | 439 × 590 | Oblicua ~30–40° (Inferido) | Estacionamiento al frente; volumen blanco de **cuatro ventanas** a la derecha; torre azul | Baja | Verificación del volumen blanco y de la torre derecha |
| `fb_4.jpg` | 439 × 590 | Costado izquierdo, ~50–60° (Inferido) | Cara lateral de la torre izquierda, cuerpo gris, podio con barandas, pieza de piedra al fondo | Baja-media | Cara lateral y podio |
| `fb_5.jpg` | 590 × 443 | Frontal oblicua ~20° desde la izquierda (Inferido) | Frente con escalera, pieza de piedra, vestíbulo y **portón de garaje a la derecha** | Baja-media | Garaje y lateral derecho |
| `fb1_bottom.jpg` | 1180 × 398 | Recorte de la base, desde la calle | Podio, puerta gris de servicio, volumen blanco, garaje, cordón amarillo, vereda | Media | Base y garaje |
| `fb5_stair.jpg` | 944 × 398 | Recorte de escalera y garaje | Tramo inferior de la escalera, garaje, gradas y talud a la derecha | Media | Escalera y garaje |

**Correcciones de atribución respecto a [04](04_fachadas_materiales_colores.md):**
- El volumen blanco de **cuatro ventanas** aparece en `fb_3.jpg` (lado derecho), no en `fb_2.jpg`.
- `fb_5.jpg` muestra el frente con garaje, no solo un costado.

### 1.2 Limitaciones de la serie de fotos

- Ninguna foto es ortogonal. Todas tienen **perspectiva**: los planos más altos aparecen más lejos, y las verticales convergen hacia arriba.
- Hay reflejos fuertes en el vidrio azul. Los colores de vidrio son el **cielo reflejado**, no el color del vidrio.
- Hay personas, un auto, sillas de madera, un perro echado y cables aéreos que tapan parte de la base. **No se modelan.**
- La foto `gob1.jpg` tiene una sombra y un contraluz en el lado izquierdo de la torre; la cara lateral izquierda queda en penumbra.

### 1.3 Escala de trabajo (método)

Escala en el plano de la fachada: **52 px/m** (rango 48–56 px/m) en `gob1.jpg`, para la banda z = 0 a 4 m. Se obtuvo de tres referencias independientes:

| Referencia | Medida en píxeles (`gob1.jpg`) | Valor real supuesto | Escala resultante | Confianza |
|---|---|---|---|---|
| Puerta de servicio (hoja gris, panel inferior) | y 970 → 1075 = 105 px | 2.10 m (hoja estándar; Supuesto) | 50 px/m | Medido en foto (media); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Baranda del podio izquierdo (rail superior → losa del deck) | y 828 → 885 = 57 px | 1.00 m (altura típica; Supuesto) | 57 px/m | Medido en foto (media); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Forjados equiespaciados (ver 2.3): paso medio de losas | 182 px de paso | 3.50 m (documento 03; Supuesto) | 52 px/m | Inferido (depende del 3.50) |

**Promedio adoptado: 52 px/m**, con rango 48–56 px/m. Aplicar 52 px/m a alturas de z de 0 a 4 m. Para alturas más altas, el error sube a **±8 %**, porque el plano se aleja.

**Cruce con personas (solo orden de magnitud):** en `fb_1.jpg` una persona de chaqueta azul tiene ≈45 px de altura en el plano de la vereda, que está más cerca de la cámara que la fachada. Con 1.70 m, da ≈26 px/m a esa profundidad. Esto es **consistente** con una vista más cercana y no sirve para calibrar la fachada.

---

## 2. Composición general del frontis

### 2.1 Volúmenes de izquierda a derecha (vista frontal)

| # | Volumen / pieza | x (m) | z (m) | Carácter |
|---|---|---|---|---|
| V1 | Escalera exterior de dos tramos y barandas (con el podio) | 0.0 → 13.4 | 0 → 4.9 (barandas) | Ligera, metálica |
| V2 | Torre izquierda: pórtico gris + muro cortina azul | 0.5 → 8.6 | 7.2 → 19.7 (+ cuerpo gris 3.75 → 7.2) | Masa principal, la más alta |
| V3 | Vestíbulo de vidrio fumé, doble altura | 8.0 → 12.7 | 3.75 → 10.4 | Vidrio oscuro |
| V4 | Pieza de piedra en "7" | 8.3 → 15.5 | 2.8 → 12.0 | Revestimiento, el elemento más identificable |
| V5 | Volumen blanco de planta baja (bajo la piedra) | 13.5 → 15.5 | 0 → 2.8 | Pilar blanco |
| V6 | Balcón N4 y franja azul con barandas | 8.6 → 16.2 | 11.6 → 14.5 | Horizontal |
| V7 | Cubierta media (cornisa crema) | 8.6 → 16.2 | 16.3 → 17.5 | Losa en voladizo |
| V8 | Torre de vidrio azul derecha | 15.5 → 17.9 | 3.75 → 16.2 | Muro cortina angosto |
| V9 | Volumen blanco derecho (NE) | 18.0 → 20.6 | 0 → 13.2 | Bloque blanco liso, sin vidrio al frente |
| V10 | Garaje (persiana, vano, umbral, rampa corta) | 16.0 → 18.9 | 0 → 3.5 | Acceso vehicular |
| V11 | Acera, cordón amarillo y garaje a nivel de calle | 0 → 21 (todo el frente) | −0.15 → 0.4 | Urbanización |

*Nota:* las coordenadas de x y z de la tabla están definidas en la sección 3.

### 2.2 Esquema de la elevación frontal (ASCII)

**Diagrama esquemático, no a escala vertical.** En horizontal, 1 carácter = 0.5 m. En vertical, cada fila es un nivel de referencia; las alturas exactas están en la tabla de la sección 2.3. Las cotas de la derecha son medidas en foto (rango ±0.4 m).

```
 z (m)                                                                     
                        x=0 ─────────────────────────────── x=21 (ancho visible)
  19.7  ┌────────────┬─────────────┐                    (pórtico gris, ancho ~1.2 m de jambas)
        │ ░░░░░░░░░░ │             │
  17.5  ├────────────┴──────────┬──┴─────────────┐          (azotea / cubierta media)
        │ ░░░░░░░░░░░░░░░░░░░░ │ cornisa crema  │ ░░░░░░  (torre azul derecha: 16.2)
  16.2  │ ░░░░░░░░░░░░░░░░░░░░ │                │ ░░░░░░
  14.5  │ ░░░░░░░░░ ┌──rail N4┘                │ ░░░░░░  (balcón N4: barandas 13.9–14.5)
        │ ░░░░░░░░░ │                          │ ░░░░░░
  12.0  │ ░░░░░░░░░ │ ████████ piedra "7" ███ ─┤ ░░░░░░  (franja azul N3: 11.6–13.5)
  10.6  │ ▓▓▓▓▓▓▓▓▓ │ ▒▒▒▒▒▒ ▓▓▓ ████▓▓▓▓▓▓▓   │ ░░░░░░
        │ ▓▓▓▓▓▓▓▓▓ │ vidrio   ▓▓▓▓▓▓▓▓▓▓▓▓    │ ░░░░░░  (torre azul y vidrio fumé: N2–N3)
   7.2  ├ ▓▓▓▓▓▓▓▓▓ ├──────────┤▓▓▓▓▓▓▓▓▓▓▓▓    │  ─ ─ ─ ─                          
        │ ▓▓▓▓▓▓▓▓▓ │ fumé     │▓▓▓▓▓▓▓▓▓▓▓▓▓▓  │ ░░░░░░  (losa voladizo N2 derecha: 6.9–7.2)
   3.75 ═══════════════════ deck N1 (losa, canto 0.3 m) ═══════════════════════════════  
        ║ barandas podio ║  ▓▓ puerta ▓ ║ blanco ║▓ vano garaje ▓▓                    
  0.00 ─┴───────────────────────────────────────────────────────────────────────────── vereda / SS
       0                4         8        12        16       20   21 (x, m)
       |<── escalera ──>|<── torre izq. ─>|<─ vestíbulo ─>|<─ piedra ─>|<─ torre der. ─>|
```

**Leyenda del esquema:** `░` vidrio azul · `▒` vidrio fumé · `▓` panel gris · `█` piedra · `═` losa · `║` barandas · `─` cota o borde.

### 2.3 Cotas de forjados (líneas de losa visibles)

Las líneas de losa se identifican por bordes visibles: cantos de losa, cornisas, barandas en el borde del piso. **Medido en foto (media)**. Usan la escala de 52 px/m y el pavimento frente al podio como cero.

| Línea | Ubicación en la foto (gob1, y en px) | z (m) sobre pavimento | Identificación | Confianza |
|---|---|---|---|---|
| Deck N1 (losa superior del podio) | y 885 | **3.75** (3.4–3.9) | Canto de la losa del podio con barandas | Medido en foto (media); **equivale a Inferido**: escala calibrada con medidas supuestas (puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Losa N2 | y 703 | **7.25** (7.0–7.5) | Voladizo crema bajo la torre izquierda (y 705–720) | Medido en foto (media); **equivale a Inferido** (escala calibrada con medidas supuestas: puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Losa N3 | y 521 | **10.6** (10.3–10.9) | Base de la piedra "7" (y 540) | Medido en foto (media); **equivale a Inferido** (escala calibrada con medidas supuestas: puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Losa N4 | y 339 | **13.9** (13.6–14.2) | Balcón N4 (losa crema y 358–378) | Medido en foto (media); **equivale a Inferido** (escala calibrada con medidas supuestas: puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |
| Azotea | y 157 | **17.5** (17.2–17.8) | Cornisa crema de cubierta media (y 170) | Medido en foto (media); **equivale a Inferido** (escala calibrada con medidas supuestas: puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) |

**Paso medio entre losas:** (17.5 − 3.75) / 4 = **3.44 m** (rango 3.3–3.6). Compatible con el documento 03 (3.50 m, Supuesto con rango medido 3.3–3.6).

**Equivalencia con el sistema de niveles de 03:** 0.00 = piso del semisótano = pavimento frente al podio; N1 **+3.50**; N2 **+7.00**; N3 **+10.50**; N4 **+14.00**; azotea **+17.50**. Las cotas medidas de esta tabla (3.75, 7.25, 10.6, 13.9 y 17.5) quedan dentro de ±0.4 m de esos NPT.

### 2.4 Cotas exteriores

| Cota | z (m) | Confianza |
|---|---|---|
| Pavimento frente al podio (cero de este documento) | 0.00 | Inferido: = piso del semisótano (C-16) |
| Piso del garaje (umbral) | +0.3 a +0.5 | Medido en foto (baja), el umbral queda algo arriba de la vereda |
| Cordón amarillo frontal | −0.15 (rango −0.10 a −0.20) | Supuesto; está más cerca de la cámara y se ve más bajo por perspectiva |
| Piso de la plataforma N1 (deck) | +3.75 medido (NPT de modelo **+3.50**) | Medido en foto (media); **equivale a Inferido** (escala calibrada con medidas supuestas) |
| Coronación de torre izquierda | +19.7 (NPT de modelo **+19.70**) | Medido en foto (media) |

---

## 3. Sistema de coordenadas del frontis

### 3.1 Definición

| Eje | Definición | Unidad | Nota |
|---|---|---|---|
| **x** | A lo largo del frente. **x = 0** en el extremo izquierdo visible de la baranda inferior de la escalera (punto de la baranda más a la izquierda). **x crece hacia la derecha de la foto** (hacia el Este en el plano de [03](03_geometria_general.md), según la convención de Maps; **Supuesto**) | m | Se reportan valores en m, con 0.1 m |
| **z** | Altura sobre el **pavimento frente al podio** (cero de la sección 2.4). Positivo hacia arriba | m | z = 0 corresponde a py = 1080 px en `gob1` (ver 3.2) |
| **y** | Profundidad relativa al **plano principal de fachada** (plano de la cara frontal del vestíbulo de vidrio y de la piedra). **y = 0** en ese plano. **y > 0** hacia la calle (fuera del edificio). **y < 0** hacia el interior del lote | m | Casi toda la profundidad es **Inferida o Supuesta**; la foto no la mide |

*Nota sobre el eje x:* el documento 03 dice que el frente es el lado Sur. El eje x del frontis apunta a la derecha de la foto, es decir **de Oeste a Este** si el frente mira al Sur, pero esto **no está confirmado** (ver P-03 en [08](08_supuestos_contradicciones_pendientes.md)).

### 3.2 Conversión de píxeles a metros (`gob1.jpg`)

| Dato | Fórmula | Aplicación |
|---|---|---|
| x (m) | x = (px_x − 100) / 52 | Ancho del frontis |
| z (m) | z = (1080 − px_y) / 52 | Altura sobre el pavimento frente al podio |

- **px 100** corresponde al extremo izquierdo de la baranda inferior (x = 0).
- **py 1080** corresponde a la línea del pavimento frente al podio, en el plano del volumen blanco de planta baja. Esta línea se obtiene de la base del volumen blanco (y 1080) y de la base de la puerta gris (y ≈1075).
- Ejemplo: la esquina superior de la piedra "7" en px (885, 455) da x = (885 − 100)/52 = **15.1 m** y z = (1080 − 455)/52 = **12.0 m**.

**Error:** ±0.4 m en x y ±0.3 m en z en la zona baja (z < 8 m); ±0.6 m en z en la zona alta (z > 12 m), por perspectiva.

### 3.3 Profundidades relativas (y)

Estos valores **no se miden en foto**; se infieren de sombras, de la cara lateral visible y del orden de cada volumen. Son **Inferido** o **Supuesto**, y deben confirmarse en sitio.

| Elemento | y (m) | Confianza | Base del valor |
|---|---|---|---|
| Plano principal de fachada (vidrio del vestíbulo) | 0.0 | Referencia | Definición |
| Piedra "7" (cara) | +0.3 a +0.5 | Supuesto | Sombra y cornisa visibles bajo la cara superior |
| Torre izquierda (cara frontal) | +1.0 a +1.5 | Inferido | Se ve la cara lateral izquierda, de unos 1.2 m visibles |
| Balcón N4 (borde) | +0.8 a +1.2 | Supuesto | Longitud de la baranda y vuelo de losa |
| Escalera exterior (tramos) | de +0.5 (arriba) a +6.5 (abajo, pie) | Inferido (baja) | Proyección con dos tramos e inclinación de 18–20° |
| Deck N1 (canto frontal) | +0.5 a +1.0 | Supuesto | Canto de losa bajo las barandas |
| Volumen blanco de planta baja | −0.3 | Supuesto | Se ve retranqueado respecto a la piedra |
| Garaje (vano) | −0.5 a −1.0 | Supuesto | El vano parece más profundo que la fachada |
| Torre de vidrio derecha | −1.5 | Supuesto | Parece más alejada por perspectiva |
| Volumen blanco derecho | −3.0 | Supuesto (baja) | Ángulo y tamaño aparente |

---

## 4. Inventario de elementos

Formato por elemento: rango de x, rango de z, saliente o profundidad, espesor, subdivisión de paneles, material, color (hex aproximado), acabado, confianza, imagen de soporte y coordenadas en píxeles de `gob1.jpg`.

**Nota sobre colores:** el hex se obtuvo con ImageMagick como **promedio de una región (ROI)**. Ese promedio mezcla vidrio, reflejos, sombras y juntas, y las fotos tienen exposición automática. Se toman como **referencia relativa**. Para modelar, usar la tabla de la sección 8 y, si se dispone de luz controlada, medir de nuevo.

### 4.1 Pavimento de la vereda (acera frontal)

| Campo | Valor |
|---|---|
| x | 0.0 → 21.0 (todo el frente) |
| z | 0.00 (superficie) |
| Ancho de la acera entre el frente y el cordón | ≈ 1.2 a 2.0 m (depende del punto de vista; Inferido) |
| Espesor | No visible (Supuesto: 0.10 a 0.15 m de losa de concreto) |
| Paños / juntas | Juntas de contracción visibles, separación de paños no medida (Supuesto: 1.5 a 2.0 m) |
| Material | Hormigón gris claro con juntas |
| Color | `#B4B4B0` (documento 04); muestra `ROI` contaminada por el cordón amarillo |
| Acabado | Mate, con grietas y manchas |
| Confianza | Medido en foto (existencia); Supuesto (dimensiones) |
| Imagen | `gob1.jpg` (px x 0–1219, y 1080–1200); `fb1_bottom.jpg` |

### 4.2 Cordón amarillo (bordillo de seguridad)

| Campo | Valor |
|---|---|
| x | ≈ 3.5 → 20.5 (sigue la curva de la acera) |
| z | 0.00 a +0.15 (altura de cara) |
| Ancho del cordón | ≈ 0.15 a 0.20 m (Supuesto) |
| Recorrido | Curvo; en gob1 va de px (300, 1150) a (990, 1040) y continúa en el lado derecho hasta px (1219, 1040) |
| Material | Concreto pintado de amarillo |
| Color | `#DEC366` (muestra en `gob1`, a plena luz) · `#E3B500` (documento 04) |
| Acabado | Mate |
| Confianza | Medido en foto (color, media); Supuesto (altura y ancho) |
| Imagen | `gob1.jpg` (px 300–1219, 1030–1160); `fb1_bottom.jpg` |

### 4.3 Podio / basamento (muro gris de paneles bajo el deck N1)

| Campo | Valor |
|---|---|
| x | 0.4 → 13.5 (el muro inicia en el borde izquierdo del deck y termina en la puerta gris y el volumen blanco) |
| z | 0.00 → 3.60 (cara inferior del deck) |
| Saliente (y) | +0.5 a +1.0 (Supuesto; ver 3.3) |
| Espesor | No medido (Supuesto: muro de concreto de 0.20–0.25 m + panel de 0.02 m) |
| Subdivisión | Juntas horizontales visibles (2 a 3 juntas en la zona izquierda; `fb_4.jpg` muestra el zócalo con 3 franjas) |
| Material | Paneles gris azulado (revestimiento liso) |
| Color | `#4F5C6E` (documento 04); muestra `ROI` px (150–270, 905–935) → `4A4E55`; muestra px (700–740, 960–990) → `6D6562` (sombreado) |
| Acabado | Mate, liso |
| Confianza | Medido en foto (forma y juntas); Supuesto (espesor y color) |
| Imagen | `gob1.jpg` (px 120–800, 895–1080); `fb_4.jpg` (zócalo) |

### 4.4 Plataforma / deck N1 (losa de borde)

| Campo | Valor |
|---|---|
| x | 0.4 → 13.5 |
| z | Cara superior **+3.75** medido (rango 3.4–3.9; NPT de modelo **+3.50**, ver 03); canto de losa de z +3.45 a +3.75 (espesor visible 0.30 m; Inferido) |
| Saliente (y) | Canto frontal en y +0.5 a +1.0 |
| Material | Losa de hormigón con revestimiento gris (zona de barandas) |
| Color | `#6D6461` (muestra canto, px 600–720, 882–894); documento 04 indica `#5B6678` / `#4F5C6E` |
| Acabado | Mate |
| Confianza | Medido en foto (altura de cara superior: media); Supuesto (espesor de canto) |
| Imagen | `gob1.jpg` (px 120–800, 880–900) |

### 4.5 Barandas de la plataforma izquierda

| Campo | Valor |
|---|---|
| x | 1.0 → 7.5 (px 150 → 490) |
| z | Base en +3.75; **pasamanos superior en +4.85** (px 828) |
| Altura de baranda | **≈ 1.0 a 1.1 m** (rango 0.95–1.10) |
| Tubos horizontales | **5** (incluido pasamanos); paso ≈ 0.20 m (rango 0.18–0.25) |
| Montantes | Verticales, separación ≈ 1.2 m (rango 1.1–1.3). Se cuentan 4 montantes en 5.6 m |
| Diámetro de tubo | No medido (Supuesto: 0.038–0.050 m) |
| Material | Tubo de acero inoxidable o galvanizado pintado de blanco; **color blanco-plata** |
| Color | `#D5D9DC` (documento 04); en la foto parece blanco-plata |
| Acabado | Satinado, con reflejos |
| Confianza | Medido en foto (altura y conteo: media); Supuesto (diámetro) |
| Imagen | `gob1.jpg` (px 150–490, 828–885); `stair_L` (recorte ampliado) |

### 4.6 Torre izquierda: pórtico gris y muro cortina azul (V2)

Se detalla en las secciones 5 y 6 (escalera y cortina). Resumen:

| Campo | Valor |
|---|---|
| x (cuerpo, incl. marco) | 0.5 → 8.6 (base) · 1.7 → 8.7 (coronación) |
| x (vidrio, frente) | 1.1 → 6.7 (base, z 7.5) · 2.9 → 7.4 (cabeza, z 17.6) |
| z (cuerpo) | 7.2 → 19.7 |
| z (vidrio) | 7.5 → 17.6 |
| Saliente (y) | +1.0 a +1.5 (Inferido) |
| Material | Muro cortina azul reflectivo con pórtico de panel gris |
| Color | Vidrio muestra `7B9BC1` (cielo reflejado) · pórtico `546173` (ROI en franja superior) · base `3C3940` |
| Confianza | Medido en foto (forma y conteo: media) |
| Imagen | `gob1.jpg` (px 128–550, 55–720); `top_left` (recorte) |

### 4.7 Cuerpo gris entre N1 y N2 bajo la torre izquierda

| Campo | Valor |
|---|---|
| x | 0.5 → 8.2 |
| z | 3.75 → 7.2 |
| Saliente (y) | +0.8 a +1.2 (Supuesto) |
| Subdivisión | Juntas horizontales cada ~0.9 m (2 a 3 franjas visibles entre N1 y N2) |
| Material | Panel gris azulado |
| Color | `4A4E55` (ROI en px 150–270, 905–935) · `3C3940` (ROI px 160–220, 730–770) |
| Acabado | Mate |
| Confianza | Medido en foto (existencia); Supuesto (juntas exactas) |
| Imagen | `gob1.jpg` (px 130–520, 720–880) |

### 4.8 Vestíbulo de vidrio fumé (V3), doble altura

| Campo | Valor |
|---|---|
| x | 8.0 → 12.7 |
| z | 3.75 → 10.4 (≈ 6.6 m, de deck a la base de la piedra) |
| Saliente (y) | 0.0 (plano principal) |
| Subdivisión | **4 columnas** de paneles (mullions medidos en `stone` a px ≈ 576, 620, 666, 712; bordes en px ≈ 530 y 770); paso medio ≈ 0.88 m (rango 0.80–0.95). **5 hileras** horizontales (paso medio ≈ 0.92 m; Supuesto) |
| Material | Vidrio fumé con marco de aluminio gris oscuro |
| Color | `3D3339` (ROI px 560–680, 580–660) · `3C3943` (ROI px 560–680, 270–300) |
| Acabado | Reflectivo bajo, con reflejos de la calle |
| Confianza | Medido en foto (forma y conteo: media); Supuesto (paso exacto) |
| Imagen | `gob1.jpg` (px 525–770, 545–850); `stone` (recorte ampliado) |

*Corrección a 04:* el vidrio fumé no se limita a N1–N2 (como dice S-05). Llega a z ≈ 10.4 (base de la piedra), es decir, cubre dos niveles y medio.

### 4.9 Pieza de piedra en forma de "7" (V4)

Se detalla en la sección 7. Resumen:

| Campo | Valor |
|---|---|
| x (banda superior) | 8.3 → 15.1 |
| z (banda superior) | 10.4 → 12.0 |
| x (pierna) | Exterior: 15.1 → 15.5 (vertical); interior: oblicua de x 11.9 (z 10.4) a x 13.5 (z 2.8) |
| z (pierna) | 2.8 → 10.4 |
| Saliente (y) | +0.3 a +0.5 (Supuesto) |
| Material | Revestimiento de piedra con mosaico de piezas |
| Color | Base `887874` (ROI banda superior) · claro `9E9090` (pieza) · muestra global `80716C` (incl. piezas oscuras) · documento 04 indica `#9A9284` |
| Acabado | Mate, texturado |
| Confianza | Medido en foto (forma: alta; medidas: media) |
| Imagen | `gob1.jpg` (px 532–905, 452–935); `stone` |

### 4.10 Volumen blanco de planta baja (V5)

| Campo | Valor |
|---|---|
| x | 13.5 → 15.5 |
| z | 0.00 → 2.80 |
| Saliente (y) | −0.3 (Supuesto) |
| Subdivisión | Dos paños verticales separados por una junta visible a x ≈ 14.6 (px 760); borde de la piedra arriba con cornisa de cubierta |
| Material | Revestimiento liso blanco |
| Color | `B3AAA9` (ROI px 840–900, 960–1050; con sombra) · `AEA5A5` (px 830–850, 1005–1025) · documento 04: `#EDEFEE` |
| Acabado | Mate |
| Confianza | Medido en foto (forma y color: media); Supuesto (espesor) |
| Imagen | `gob1.jpg` (px 800–905, 935–1080); `fb1_bottom.jpg` |

### 4.11 Puerta gris de servicio y rejilla de ventilación

| Campo | Valor |
|---|---|
| x (puerta, hoja) | 12.2 → 13.2 (px 732–787) |
| z (hoja) | 0.10 → 2.10 (px 970 → 1075) |
| x (rejilla) | 12.4 → 13.5 (px 718–790) |
| z (rejilla) | 2.2 → 2.9 (px 930–965) |
| Subdivisión | Hoja simple de 1.0 m (un solo paño con marco rebajado); rejilla de lamas en malla de rombos, dos paños de ≈0.5 m |
| Saliente (y) | −0.2 a 0.0 (Supuesto) |
| Material | Metal pintado gris |
| Color | `46423C` (ROI px 650–710, 1000–1030, en sombra) · documento 04: `#7F8790` |
| Acabado | Mate |
| Confianza | Medido en foto (medidas: media, por la escala de la puerta); Supuesto (espesor) |
| Imagen | `gob1.jpg` (px 718–790, 920–1080); `z_door` (recorte ampliado) |

*Corrección a 04 (S-17):* la puerta mide ≈1.0 × 2.1 m, no 0.9 × 2.1 m.

### 4.12 Escalera exterior (V1)

Se detalla en la sección 5. Resumen: escalera metálica/concreto de dos tramos, con descanso intermedio hacia z ≈ 2.0, y barandas de ≈1.0 m en ambos lados. Desnivel total medido de **3.75 m** (rango 3.40–3.90; modelo 3.50; ver sección 5 y 12).

### 4.13 Balcón N4 y barandas (V6, parte superior)

| Campo | Valor |
|---|---|
| x | 8.6 → 16.2 (px 548–945) |
| z (baranda) | 13.9 (base) → 14.5 (pasamanos); altura visible **0.6–0.7 m** |
| z (losa crema) | 13.5 → 13.85 |
| Saliente (y) | +0.8 a +1.2 (Supuesto) |
| Tubos horizontales | **4** (visibles en `z_midTop`), paso ≈ 0.17 m |
| Montantes | Verticales; separación no medida con certeza (Supuesto: ≈ 1.2 m, como el resto de barandas) |
| Material | Tubo metálico claro + losa de concreto pintada de crema |
| Color | Baranda `D5D9DC` (documento 04) · losa crema `B4A7A1` (ROI) |
| Acabado | Satinado (baranda); mate (losa) |
| Confianza | Medido en foto (conteo: media); Inferido (altura 0.6–0.7 m: baja, ver nota) |

*Nota:* la altura visible de 0.6–0.7 m es menor que 1.0 m típico. Puede deberse a la perspectiva (balcón más alejado) o a una baranda más baja. **No corregir sin confirmar.**

### 4.14 Franja azul con barandas N3 (V6, parte media)

| Campo | Valor |
|---|---|
| x | 8.6 → 16.2 |
| z | 11.6 → 13.5 |
| Contenido | Vidrio azul reflectivo con **3 tubos horizontales** visibles (py 393, 413, 433 → z 13.2, 12.8, 12.4; paso ≈ 0.4 m) |
| Saliente (y) | +0.5 a +1.0 (Supuesto) |
| Color | Vidrio `5D75A9` (ROI px 700–760, 380–400) · `7992B5` (ROI px 600–660, 380–420) |
| Confianza | Medido en foto (conteo: media); Supuesto (paso de tubos: baja) |
| Imagen | `gob1.jpg` (px 540–950, 380–450); `z_midTop` |

### 4.15 Cubierta media con cornisa crema (V7)

| Campo | Valor |
|---|---|
| x | 8.6 → 16.2 (la cornisa sobresale a la derecha hasta px 1025, x = 17.9) |
| z | 16.3 → 17.5 (cara de cornisa) |
| Saliente (y) | +1.5 a +2.5 (Inferido; sombra y vuelo hacia la derecha) |
| Material | Losa de concreto con revestimiento blanco-crema |
| Color | `D4CFCF` (ROI px 700–740, 209–223, soffit) · documento 04: `#F2F2F2` |
| Acabado | Mate |
| Confianza | Medido en foto (existencia y forma: media); Inferido (vuelo) |
| Imagen | `gob1.jpg` (px 555–1025, 170–240); `fb_1.jpg` |

### 4.16 Losa en voladizo crema del N2 (lado derecho)

| Campo | Valor |
|---|---|
| x | 16.3 → 17.5 (px 900–978, sobre el volumen de piedra) |
| z | 6.9 → 7.2 |
| Saliente (y) | +1.0 a +1.5 (Inferido) |
| Material | Losa crema |
| Color | `B4A7A1` (ROI px 925–975, 735–751) |
| Confianza | Medido en foto (forma: media); Supuesto (medidas) |
| Imagen | `gob1.jpg` (px 900–980, 715–790) |

### 4.17 Torre de vidrio azul derecha (V8)

| Campo | Valor |
|---|---|
| x | 15.5 → 17.9 (px 905–1030) |
| z | 3.75 → 16.2 (coronación en py 240) |
| Saliente (y) | −1.5 (Supuesto; se ve más alejada) |
| Subdivisión | **3 columnas** de paneles (paso ≈ 0.7–0.9 m, Baja); filas de paso ≈ 0.45–0.5 m (Baja, por la perspectiva; ver nota) |
| Material | Muro cortina azul reflectivo con marco gris |
| Color | `A4B3C8` (ROI px 910–950, 380–440; reflejo) · documento 04: `#5B8DB8` / `#4D7FA8` |
| Acabado | Reflectivo |
| Confianza | Medido en foto (forma: alta; medidas: baja) |
| Imagen | `gob1.jpg` (px 905–1075, 240–890); `z_rightBlue` |

*Nota:* las filas de la torre derecha son más finas que las de la torre izquierda (0.85 m). Puede ser perspectiva o un módulo distinto. **Verificar en sitio.**

### 4.18 Volumen blanco derecho (NE, V9)

| Campo | Valor |
|---|---|
| x | 18.0 → 20.6 (px 1035–1170; parte visible) |
| z | 0.00 → 13.2 (coronación en py 405) |
| Saliente (y) | −3.0 (Supuesto; el volumen está atrás) |
| Subdivisión | Sin ventanas al frente. Juntas horizontales tenues en z ≈ 10.5 y 7.2 (Inferido) |
| Ventanas | **Cuatro ventanas apiladas** visibles solo en `fb_3.jpg`, en la cara lateral, ≈ 0.6 × 1.2 m (Supuesto) |
| Material | Revestimiento liso blanco |
| Color | `D3D1DC` (ROI px 1080–1110, 560–590) · documento 04: `#EDEFEE` |
| Acabado | Mate |
| Confianza | Medido en foto (forma y altura aparente: media); Supuesto (medidas de ventanas, saliente) |
| Imagen | `gob1.jpg` (px 1035–1170, 405–1015); `fb_3.jpg` |

*Corrección a 04 (E-03 y S-07):* el volumen blanco de cuatro ventanas es parte de este volumen de la derecha (`fb_3.jpg`).

### 4.19 Garaje (V10): persiana, vano, umbral y rampa

Ver también sección 4.20.

| Campo | Valor |
|---|---|
| x (vano) | 16.0 → 18.9 (px 930–1067 → 2.6 m; con el marco hasta px 1080 → 18.9) |
| z (vano) | 0.3 → 2.5 (px 942 → 1058) → **altura del vano ≈ 2.2 m (2.0–2.4)** |
| x (persiana, cuerpo) | 15.9 → 19.0 (px 920–1080) |
| z (persiana) | 2.5 → 3.5 (px 890–942) → alto ≈ 1.0 m |
| Saliente (y) | Vano retranqueado −0.5 a −1.0 (Supuesto) |
| Interior | Oscuro, sin detalle |
| Material | Persiana metálica acanalada, con corrugado **horizontal** visible en `garage.png`; marco blanco |
| Color | Persiana `747163` (ROI px 920–1060, 900–930) · `6E6958` (en sombra) · `83857C` (fb_5) · `87837E` (fb1_bottom) · documento 04: `#9AA89E` |
| Acabado | Mate-satinado (lamas) |
| Confianza | Medido en foto (vano y persiana: media); Supuesto (retranqueo) |
| Imagen | `gob1.jpg` (px 920–1080, 890–1060); `garage.png`; `fb5_stair.jpg` |

*Corrección a 04 (S-14):* el ancho del vano es ≈ 2.6 m (2.4–2.9), mayor que el 2.2–2.6 de la fuente. La altura queda dentro de 2.1–2.4.

### 4.20 Rampa corta de acceso al garaje

| Campo | Valor |
|---|---|
| x | 14.3 → 18.5 (la rampa sube desde la calle hasta el umbral) |
| z | +0.0 → +0.4 (umbral) |
| Pendiente | Corta, no medida (Inferido: inferior al 10 %) |
| Ancho | Igual al vano, 2.6 a 2.9 m (Inferido) |
| Elementos laterales | Muro bajo con **cordón amarillo** (altura ≈ 0.2 m) y **baranda** de 1 tramo (ver 4.21) |
| Material | Concreto gris claro; franja gris-verde en el centro (canaleta/junta) |
| Color | `B4B4B0` (ROI calzada) · franja `83857C` |
| Confianza | Medido en foto (existencia); Supuesto (pendiente, ancho exacto) |
| Imagen | `garage.png` (recorte); `gob1.jpg` (px 880–1100, 1020–1080) |

### 4.21 Baranda pequeña del garaje (lado izquierdo de la rampa)

| Campo | Valor |
|---|---|
| x | 15.6 → 16.9 (px 905–970) |
| z | 0.4 → 1.1 (px 1022–1058) |
| Altura | ≈ 0.8 a 0.9 m (Inferido) |
| Tubos | 3 horizontales visibles |
| Material | Tubo metálico claro |
| Color | `D5D9DC` (documento 04) |
| Confianza | Medido en foto (existencia y conteo: media); Supuesto (altura) |
| Imagen | `garage.png` (recorte) |

### 4.22 Gradas de la vereda derecha

| Campo | Valor |
|---|---|
| x | 19.0 → 21.2 |
| z | 0.8 → 1.5 (3 peldaños visibles) |
| Paso | Contrahuella ≈ 0.17 m; huella ≈ 0.30 m (Supuesto) |
| Material | Concreto gris con cordón amarillo lateral |
| Confianza | Medido en foto (existencia y conteo: media); Inferido (dimensiones) |
| Imagen | `garage.png` (px 1090–1200, 1000–1040) |

### 4.23 Parapetos y elementos de azotea

| Elemento | Descripción | Confianza |
|---|---|---|
| Pórtico gris de la torre izquierda | Frente sólido de panel gris que sobresale sobre la azotea: **z 17.5 → 19.7 (≈ 2.2 m)** | Medido en foto (media) |
| Parapeto de la cubierta media | No se distingue; la cornisa crema hace de remate | Medido en foto (baja) |
| Equipos de azotea | No visibles en el frente. El satélite (documento 04, N-02) muestra equipos al centro-este; altura Supuesta | Supuesto |
| Pequeña caja oscura en la torre izquierda | En `fb_1.jpg` y `fb_3.jpg` aparece una caja oscura en la cara de vidrio (px ≈ 120,120 en `fb_1`). **No es visible en `gob1.jpg`** | Inferido (baja): podría ser un equipo o un reflejo. Verificar |

*Aplicada en 03:* el parapeto general queda en **+18.55** (1.05 m sobre la azotea, Supuesto) y el pórtico de la torre izquierda en **+19.70** (≈2.2 m sobre la azotea en +17.50). Ver sección 12.

### 4.24 Bajantes, drenajes y canaletas

| Elemento | Estado | Confianza |
|---|---|---|
| Bajantes de agua pluvial visibles en la fachada frontal | **No visibles** en `gob1.jpg` | Medido en foto (ausencia) |
| Canaleta en el umbral del garaje (franja gris-verde) | Visible; función de drenaje Inferida | Inferido (baja) |

### 4.25 Iluminación

| Elemento | Estado | Confianza |
|---|---|---|
| Downlights en la marquesina o en la cornisa crema | **No visibles** en `gob1.jpg` (la cara inferior de la cornisa crema está en sombra) | Medido en foto (ausencia; baja, por la sombra) |
| Luminarias de pared en el podio | No visibles | Medido en foto (ausencia) |
| Farola de la calle al NE | Fuera del lote; no modelar | Medido en foto (ver ENT-07 en [04](04_fachadas_materiales_colores.md)) |

### 4.26 Letreros, logotipos y numeración

- **No hay letreros, logotipos ni números visibles en el frente** en las 8 imágenes. Se confirma la ausencia de T-05 de [04](04_fachadas_materiales_colores.md).
- Confianza: **Medido en foto (ausencia)**. Revisar en sitio, porque el letrero podría estar en la cara del vestíbulo o en el pórtico que no se ve de frente.

### 4.27 Talud, vegetación y entorno (no modelar)

| Elemento | Descripción | Confianza |
|---|---|---|
| Talud a la derecha | Tierra y rocas con pasto; sube por detrás del garaje | Medido en foto |
| Escalera metálica lateral del talud | Escalera de pocos peldaños a la derecha del garaje (`fb1_bottom`, extremo derecho) | Medido en foto (existencia); función Inferida (ver P-12 en [08](08_supuestos_contradicciones_pendientes.md)) |
| Árboles | Pinos a la derecha y a la izquierda (fuera del lote) | Medido en foto |
| Edificio blanco a la izquierda | Otro edificio, no es el frontis; identidad no confirmada | Inferido (baja) |
| Cable aéreo | Cruza las fotos; no modelar | Medido en foto |

---

## 5. Detalle de la escalera exterior

### 5.1 Geometría general

| Parámetro | Valor | Confianza | Método |
|---|---|---|---|
| Desnivel total (pavimento → deck N1) | **3.75 m** (rango 3.4–3.9) | Medido en foto (media); **equivale a Inferido** (escala calibrada con medidas supuestas: puerta 2.10 m, baranda 1.00 m, entrepiso 3.50 m) | z del deck (sección 2.3); valor de modelo 3.50 m (03, C-16) |
| Número de tramos | **2** (lado izquierdo y derecho, paralelos en el tramo inferior) | Inferido | Dos juegos de barandas en el tramo inferior |
| Descanso intermedio | Sí, a **z ≈ 2.0** (px y ≈ 975, x ≈ 8.0–9.0 en la proyección) | Inferido (media) | Cambio de dirección de las barandas |
| Tramo inferior | Desde el pavimento hasta z ≈ 2.0 | Inferido | |
| Tramo superior | Desde z ≈ 2.0 hasta el deck (z 3.75) | Inferido | |
| Contrahuellas por tramo | **10 o 11** (conteo visual: 9 a 10 por tramo, ±2) | Inferido (baja-media) | Conteo de escalones visibles en `z_stair_flightB` |
| Total de contrahuellas | **20 a 21** | Inferido (baja-media) | Suma de los tramos |
| Contrahuella (h) | 3.75 / 21 = **0.179 m** (rango 0.17–0.19) | Inferido (baja-media) | Cociente |
| Huella (p) | **0.28 a 0.30 m** | Supuesto | No medida |
| Comprobación de confort (2h + p) | 2 × 0.179 + 0.29 = **0.65 m** (rango 0.62–0.67) | Supuesto (cálculo) | Regla de referencia, no norma |
| Ancho libre de cada tramo | **≈ 1.2 a 1.4 m** | Supuesto | Dos líneas de barandas separadas ≈ 1.7 m a centros |
| Proyección en planta (y) | **≈ 5.5 a 7.0 m** | Inferido (baja) | Dos tramos a 18–20° + descanso de 1.2 m |

**Advertencia:** la proyección vertical de la escalera en la imagen (≈230 px) es mayor que la altura real. Esto ocurre porque los tramos se alejan de la cámara. Por eso se usa el conteo de contrahuellas y no la longitud en píxeles para el desnivel.

### 5.2 Contrahuellas y huellas: conteo visual

| Tramo | Contrahuellas visibles | Posición en la foto | Confianza |
|---|---|---|---|
| Tramo B (más cercano) | 9 a 10 | Abajo a la derecha, px (285–800, 820–1110) | Inferido (baja-media) |
| Tramo A (más alejado) | 9 a 10 | Arriba a la izquierda, px (100–585, 825–1060) | Inferido (baja-media) |
| Descanso intermedio | 1 | px (540–600, 960–985) | Inferido (baja) |

### 5.3 Barandas de la escalera

| Parámetro | Valor | Confianza |
|---|---|---|
| Altura de baranda sobre la nariz del escalón | **0.95 a 1.00 m** (referencia del encargo: 0.95) | Medido en foto (media) |
| Pasamanos superior | Tubo de Ø ≈ 0.04–0.05 m (Supuesto) | Supuesto |
| Tubos horizontales por debajo del pasamanos | **4** (paso ≈ 0.20 m) | Medido en foto (media) |
| Montantes | Separación ≈ **1.2 m** (rango 1.1–1.3); en el tramo superior, ≈ 1.3 m | Medido en foto (media) |
| Remate superior | Curva de cierre ("gancho") en el extremo inferior del pasamanos, visible en `stair_L` y `z_stairs_bottom` | Medido en foto (media) |
| Material | Acero inoxidable o galvanizado pintado blanco-plata | Inferido |
| Color | `D5D9DC` (documento 04) · muestra en sombra `75767E` (ROI de la huella) | Medido en foto (baja) |

### 5.4 Losas y peldaños

| Parámetro | Valor | Confianza |
|---|---|---|
| Material de peldaños | Concreto gris | Inferido |
| Color de huella (ROI) | `75767E` (px 155–195, 1040–1054) | Medido en foto (baja: sombra) |
| Color de contrahuella (ROI) | `4C4946` (px 400–450, 1030–1055, sombra) | Medido en foto (baja) |
| Acabado | Mate, con bordes claros en las narices | Medido en foto (media) |
| Zanca (cara inferior de la escalera) | Gris oscuro `383121` (ROI, en sombra) | Medido en foto (baja: sombra profunda) |
| Descanso | Losa gris claro, al nivel del descanso intermedio | Inferido |

### 5.5 Balcón de llegada (deck)

| Parámetro | Valor | Confianza |
|---|---|---|
| Ancho del deck de llegada (x) | ≈ 9.2 → 13.4 (ancho de la proyección de la llegada) | Medido en foto (media) |
| Baranda del deck | Baranda de 1.0 m con 5 tubos y montantes ≈ 1.2 m; continúa hasta x ≈ 1.0 (ver 4.5) | Medido en foto (media) |
| Canto del deck | 0.30 m visibles | Supuesto |

---

## 6. Detalle del muro cortina

### 6.1 Torre izquierda (V2): trama de paneles

| Parámetro | Valor | Confianza |
|---|---|---|
| Columnas de vidrio | **5** (contadas en `z_leftTower` y en `top_left`) | Medido en foto (alta) |
| Módulo horizontal | **≈ 1.1 m** (rango 1.0–1.2; 59 px en la base, a 52 px/m) | Medido en foto (media) |
| Hileras de vidrio (N2 a azotea) | **≈ 12** | Medido en foto (media) |
| Módulo vertical | **≈ 0.85 m** (rango 0.75–0.95) | Medido en foto (media) |
| Marco perimetral (juntas) | Gris oscuro, espesor visible ≈ 0.05 m (Supuesto); junta horizontal reflejada en el cielo | Supuesto |
| Vanos abatibles | **No visibles** en el frente (el vidrio no tiene división de hoja) | Medido en foto (ausencia) |
| Ancho del vidrio por nivel | Base: x 1.1 → 6.7 (5.6 m). Cabeza: x 2.9 → 7.4 (4.5 m) | Medido en foto (media) |
| Espesor visible de la cara lateral izquierda | ≈ 1.2 m | Inferido (media) |

**Advertencia:** el vidrio de la torre izquierda se ve **trapezoidal**: la cabeza es más angosta que la base, con la arista izquierda inclinada unos 5° (62 px en 650 px de altura). Esto puede ser (a) perspectiva; (b) la cara lateral visible; (c) inclinación real. **No se puede confirmar con las fotos.** Modelar el vidrio **recto** y marcar la inclinación como Supuesto.

### 6.2 Torre de vidrio derecha (V8)

| Parámetro | Valor | Confianza |
|---|---|---|
| Columnas | **3** (paso ≈ 0.7–0.9 m) | Medido en foto (baja-media) |
| Hileras | Muchas, paso ≈ 0.45–0.5 m (baja) | Medido en foto (baja) |
| Marco | Gris oscuro | Medido en foto (baja) |

### 6.3 Vestíbulo de vidrio fumé (V3)

| Parámetro | Valor | Confianza |
|---|---|---|
| Columnas | **4** (mullions visibles en px 525, 570, 620, 665, 720) | Medido en foto (media) |
| Paso medio | 0.88 m (0.80–0.95) | Medido en foto (media) |
| Hileras | **5** (paso medio 0.92 m) | Medido en foto (media) |
| Marco | Aluminio gris oscuro | Medido en foto (baja) |
| Abatibles | No visibles | Medido en foto (ausencia) |

### 6.4 Balcón N4 y franja N3 (V6)

Ver 4.13 y 4.14.

---

## 7. Detalle de la pieza de piedra en "7" (V4)

### 7.1 Geometría

La pieza **no es una "L" simple**. Es un panel en forma de **"7"**: una **banda horizontal superior** y una **pierna que se estrecha hacia abajo**, con su cara interior oblicua.

| Parte | Medida | Coordenadas (gob1) | Confianza |
|---|---|---|---|
| Banda superior: largo | **6.8 m** (rango 6.5–7.0) | px 532–885 → x 8.3–15.1 | Medido en foto (media) |
| Banda superior: alto | **1.6 m** (rango 1.4–1.8) | py 455–540 → z 10.4–12.0 | Medido en foto (media) |
| Pierna: ancho en la parte alta (z 10.4) | **3.2 m** (rango 3.0–3.4) | x 11.9 → 15.1 | Medido en foto (media) |
| Pierna: ancho en z 4.6 | **2.2 m** (rango 2.0–2.4) | x 13.0 → 15.2 | Medido en foto (media) |
| Pierna: ancho en la base (z 2.8) | **2.0 m** (rango 1.8–2.2) | x 13.5 → 15.5 | Medido en foto (media) |
| Pierna: altura visible | 10.4 → 2.8 = **7.6 m** | py 540 → 935 | Medido en foto (media) |
| Cara exterior de la pierna | Vertical, a x ≈ 15.1–15.5 | px 885–905 | Medido en foto (media) |
| Cara interior de la pierna | Oblicua: pendiente ≈ 1 m por cada 6–7 m de altura (ángulo ≈ 8–9° respecto a la vertical) | px 720,540 → 776,844 → 800,935 | Medido en foto (media) |
| Saliente (y) | +0.3 a +0.5 | — | Supuesto |
| Cornisa crema inferior de la banda | ≈ 0.15 m de cara, z 10.3–10.4 | py 540–560 | Medido en foto (baja) |

*Nota sobre la pierna:* el borde interior oblicuo deja ver el vidrio fumé del vestíbulo. **Esto define el borde de la fachada de vidrio** y no una junta de construcción; se confirma en `z_midTop` y `stone`.

### 7.2 Patrón de mosaico

| Parámetro | Valor | Confianza |
|---|---|---|
| Tipo de pieza | Rectangular irregular, con caras planas, en varias orientaciones (mosaico de "aleatorio controlado") | Medido en foto (media) |
| Tamaño de pieza clara | **≈ 0.20 a 0.30 m** de lado (12–18 px a 52 px/m, en `stone` a 2.5×) | Medido en foto (baja-media) |
| Piezas oscuras | **≈ 0.08 × 0.15 m** (4–5 px × 8 px), dispersas | Medido en foto (baja) |
| Densidad de piezas oscuras | ≈ 1 de cada 6–8 piezas claras (conteo a ojo en una zona de 1.5 × 1.5 m) | Inferido (baja) |
| Junta | Clara, sin mortero visible (o mortero del mismo tono) | Medido en foto (baja) |
| Relieve | Bajo, plano; en `stone` se ve el borde de cada pieza | Medido en foto (baja) |

### 7.3 Color y acabado

| Elemento | Hex (muestra ROI) | Hex (documento 04) | Confianza |
|---|---|---|---|
| Piezas claras (promedio de ROI) | `9E9090` | `#9A9284` (base) | Medido en foto (baja) |
| Fondo / banda superior | `887874` | `#9A9284` | Medido en foto (baja) |
| Piezas oscuras | `34363A` (documento 04; no se pudo muestrear de forma limpia) | `#34363A` | Medido en foto (baja) |
| Promedio global | `80716C` | — | Medido en foto (baja) |
| Acabado | Mate, texturado | — | Medido en foto (media) |

*Corrección a 04 (S-06):* el documento describe "medidas de brazo vertical 2.4 m y brazo horizontal 1.4 m". La medición da **banda superior de 1.6 m de alto y pierna de 2.0–3.2 m** (según la altura). La pierna **no es vertical**.

### 7.4 Base de la pieza

- La base de la pierna termina en **z ≈ 2.8 m**, sobre el volumen blanco de planta baja (V5). El borde inferior tiene una cornisa oscura de ≈ 0.1 m (Supuesto).
- El borde inferior queda sobre el **deck** en la zona del descanso de la escalera.

---

## 8. Tabla de colores y materiales para Blender

**Notas:**
- **Hex (muestra)** es el promedio de ROI en `gob1.jpg` (sRGB, JPEG, exposición automática). **Relativo, no de catálogo.**
- **Roughness y metallic** son **Supuesto**. Sirven de punto de partida; ajustar con referencia visual.
- **Reflectividad:** "alta" = reflectivo visible en la foto; "baja" = mate.

| Nombre sugerido (Blender) | Hex (muestra ROI) | Hex (documento 04) | Roughness (Supuesto) | Metallic (Supuesto) | Reflectividad | Uso | Confianza |
|---|---|---|---|---|---|---|---|
| `MAT_Vidrio_Azul_Reflectivo` | `7B9BC1` (cielo reflejado) · `5D75A9` (franja N3) | `#4D7FA8` / `#5B8DB8` | 0.05 | 0.0 (transmisión 0.2–0.4) | Alta | Torres izq. y der., franja N3 | Medido en foto (baja, color) |
| `MAT_Vidrio_Fumé` | `3D3339` | `#2A2E36` | 0.10 | 0.0 (transmisión 0.1–0.2) | Media | Vestíbulo, N4 | Medido en foto (baja, color) |
| `MAT_Aluminio_Gris_Oscuro` | `546173` | `#4A5260` | 0.35 | 0.8 | Baja | Marcos de cortina y pórtico | Medido en foto (baja) |
| `MAT_Panel_Gris_Azulado` | `4A4E55` · `6D6562` (sombra) | `#4F5C6E` / `#5B6678` | 0.60 | 0.0 | Baja | Podio, cuerpo gris N1–N2 | Medido en foto (baja) |
| `MAT_Piedra_Mosaico_Clara` | `9E9090` | `#9A9284` | 0.85 | 0.0 | Nula | Pieza "7" (piezas claras) | Medido en foto (baja-media) |
| `MAT_Piedra_Mosaico_Oscura` | (no muestreable) | `#34363A` | 0.85 | 0.0 | Nula | Piezas oscuras (dispersas) | Supuesto |
| `MAT_Blanco_Liso` | `D3D1DC` · `B3AAA9` (sombra) | `#EDEFEE` | 0.50 | 0.0 | Baja | Volúmenes blancos (V5, V9) | Medido en foto (media) |
| `MAT_Losa_Crema` | `D4CFCF` (cornisa) · `B4A7A1` (voladizo N2) | `#F2F2F2` | 0.70 | 0.0 | Baja | Cornisa, losa de balcón | Medido en foto (media) |
| `MAT_Baranda_Inox` | (no muestreable: delgado) | `#D5D9DC` | 0.30 | 1.0 | Media (satinado) | Barandas escalera, podio, N4 | Supuesto (color: documento 04) |
| `MAT_Hormigon_Escalera` | `75767E` (huella) · `4C4946` (contrahuella) | `#8E9196` | 0.90 | 0.0 | Nula | Escalera, gradas | Medido en foto (baja) |
| `MAT_Garaje_Persiana` | `747163` · `6E6958` (sombra) | `#9AA89E` | 0.50 | 0.3 | Baja | Persiana acanalada | Medido en foto (baja) |
| `MAT_Interior_Oscuro` | `28240E` | — | 0.90 | 0.0 | Nula | Interior del garaje | Medido en foto (baja) |
| `MAT_Metal_Puerta_Gris` | `46423C` (sombra) · `83857C` (fb_5) | `#7F8790` | 0.60 | 0.2 | Baja | Puerta de servicio, rejilla | Medido en foto (baja) |
| `MAT_Cordon_Amarillo` | `DEC366` (sol) | `#E3B500` | 0.60 | 0.0 | Baja | Cordón amarillo | Medido en foto (media) |
| `MAT_Hormigon_Vereda` | `D3B158` (contaminado con cordón) | `#B4B4B0` | 0.90 | 0.0 | Nula | Vereda, rampa, deck | Medido en foto (baja); el hex muestreado no es válido |
| `MAT_Sombra_Canal` | `383121` (zanca en sombra) | — | 0.90 | 0.0 | Nula | Zanca de escalera | Medido en foto (baja) |

**Advertencia de color:** las muestras son de JPEG con exposición automática. Hay dominante cálido en la vereda y la piedra. Para acabar el material, comparar con una carta de referencia o con una foto de cerca.

---

## 9. Medidas con incertidumbre

| Elemento | Valor adoptado | Rango | Método | Confianza |
|---|---|---|---|---|
| Ancho visible del frontis (x 0 → 20.6) | 20.6 m | ±0.6 m | Píxeles, escala 52 px/m | Medido en foto (media) |
| Ancho de la torre izquierda (base, incl. marco) | 8.1 m | ±0.6 m | Píxeles | Medido en foto (media) |
| Ancho del vidrio de la torre izquierda (base) | 5.6 m | ±0.5 m | Píxeles | Medido en foto (media) |
| Módulo del muro cortina izquierdo (horizontal) | 1.1 m | 1.0–1.2 m | Conteo de 5 columnas | Medido en foto (media) |
| Módulo del muro cortina izquierdo (vertical) | 0.85 m | 0.75–0.95 m | Conteo de ~12 hileras | Medido en foto (media) |
| Altura de la torre izquierda (pórtico) | 19.7 m | ±0.5 m | z = (1080 − 55)/52 | Medido en foto (media) |
| Altura de la azotea (cota de losa) | 17.5 m | ±0.3 m | Línea de losa y cornisa | Medido en foto (media) |
| Paso medio de forjados | 3.44 m | 3.30–3.60 m | Cuatro intervalos | Medido en foto (media) |
| Cota del deck N1 sobre pavimento | 3.75 m | 3.40–3.90 m | Línea de losa | Medido en foto (media) |
| Desnivel de la escalera | 3.75 m | 3.40–3.90 m | Igual que el deck (modelo: 3.50, ver 03 y 06) | Medido en foto (media) |
| Contrahuellas totales | 21 | 20–22 | Conteo visual + cociente | Inferido (baja-media) |
| Contrahuella (h) | 0.18 m | 0.17–0.19 m | Cociente | Inferido (baja-media) |
| Huella (p) | 0.29 m | 0.28–0.30 m | Supuesto | Supuesto |
| Ancho de cada tramo de escalera | 1.3 m | 1.2–1.4 m | Separación de barandas | Supuesto |
| Altura de baranda (escalera y podio) | 1.00 m | 0.95–1.10 m | Escala + referencia | Medido en foto (media) |
| Montantes de baranda | 1.2 m | 1.1–1.3 m | Conteo | Medido en foto (media) |
| Piedra "7": banda superior (ancho) | 6.8 m | 6.5–7.0 m | Píxeles | Medido en foto (media) |
| Piedra "7": banda superior (alto) | 1.6 m | 1.4–1.8 m | Píxeles | Medido en foto (media) |
| Piedra "7": pierna (ancho alto) | 3.2 m | 3.0–3.4 m | Píxeles | Medido en foto (media) |
| Piedra "7": pierna (ancho base) | 2.0 m | 1.8–2.2 m | Píxeles | Medido en foto (media) |
| Puerta de servicio (ancho × alto) | 1.0 × 2.1 m | 0.9–1.1 × 2.0–2.2 m | Píxeles y referencia | Medido en foto (media) |
| Vano del garaje (ancho) | 2.6 m | 2.4–2.9 m | Píxeles | Medido en foto (media) |
| Vano del garaje (alto) | 2.2 m | 2.0–2.4 m | Píxeles | Medido en foto (media) |
| Persiana del garaje (alto) | 1.0 m | 0.8–1.2 m | Píxeles | Medido en foto (baja-media) |
| Vestíbulo de vidrio (alto) | 6.6 m | 6.2–7.0 m | Píxeles | Medido en foto (media) |
| Volumen blanco de planta baja (alto) | 2.8 m | 2.5–3.0 m | Píxeles | Medido en foto (media) |
| Saliente de la torre izquierda | 1.25 m | 1.0–1.5 m | Cara lateral visible | Inferido (baja) |
| Saliente de la piedra | 0.4 m | 0.3–0.5 m | Sombras | Supuesto |
| Vuelo de la cornisa crema | 1.5 m | 1.0–2.5 m | Sombra y perspectiva | Inferido (baja) |
| Profundidad de la escalera en planta | 6.0 m | 5.5–7.0 m | Modelo geométrico | Inferido (baja) |
| Pendiente de la rampa del garaje | < 10 % | 5–12 % | No medida | Supuesto |

---

## 10. Lo que NO se puede ver ni confirmar en las fotos, y cómo resolverlo

| # | Qué falta | Por qué no se ve | Cómo resolverlo |
|---|---|---|---|
| 1 | Profundidad real (y) de cada volumen | Foto única, perspectiva | Planta de la fachada (P-01) o medición con cinta en sitio desde la acera |
| 2 | Espesores de losa, muros y paneles | Solo se ve el canto y la sombra | Corte o detalle constructivo; en sitio, medir cantos accesibles |
| 3 | Nivel exacto del pavimento frente al podio | Perspectiva y pendiente del terreno | Nivel láser desde la acera hasta la losa N1; ver P-02 |
| 4 | Número exacto de contrahuellas por tramo | Tramos superpuestos, sombra | Contar en sitio; medir con cinta contrahuella y huella |
| 5 | Ancho y separación de los tramos de escalera | Tramos paralelos y ocultos | Medir en sitio |
| 6 | Altura real de la baranda de N4 (0.6–0.7 m visible) | Perspectiva o balcón más alejado | Medir en sitio desde el piso del balcón |
| 7 | Módulos exactos del muro cortina (horizontal y vertical) | Reflejos y perspectiva | Plano de fachada o conteo a plomo en sitio |
| 8 | Inclinación o no de la torre izquierda | Perspectiva y cara lateral | Plomada o nivel láser en la esquina |
| 9 | Vanos abatibles | Vidrio sin división visible | Inspección cercana |
| 10 | Patrón exacto de la piedra y proporción de piezas oscuras | Resolución de la foto | Foto cercana con escala (regla de 1 m) |
| 11 | Color real de vidrio, piedra y metales | Reflejos, exposición JPEG | Muestras físicas o foto con carta de color |
| 12 | Garaje: pendiente, ancho exacto y nivel del umbral | Vista oblicua, perspectiva | Nivel láser y cinta |
| 13 | Caja oscura en la torre izquierda (fb_1, fb_3) | No aparece en gob1 | Foto cercana |
| 14 | Equipos de azotea y pórtico (forma final) | Fuera del ángulo | Fotografía desde la calle opuesta o desde un edificio cercano |
| 15 | Ventanas de la cara lateral del volumen blanco derecho | Solo en fb_3, a escala incierta | Foto del lateral NE |
| 16 | Iluminación de la marquesina o de la cornisa | Sombra en la cara inferior | Foto nocturna o inspección |
| 17 | Lado de la fachada (orientación real) | Sin brújula | Brújula o sombra al mediodía (P-03) |
| 18 | Función de la escalera lateral del talud | Fuera del frontis | Observación en sitio (P-12) |

---

## 11. Lista de verificación para modelar el frontis

Orden sugerido para construir el modelo de **afuera hacia adentro y de abajo hacia arriba**. Cada punto indica la sección que lo describe.

1. **Acera y cordón amarillo** (4.1, 4.2). Plano de z = 0, cordón de 0.15 m, curva de x 3.5 a 20.5.
2. **Garaje a nivel de calle:** vano (4.19), rampa (4.20), persiana (4.19), baranda pequeña (4.21), gradas (4.22).
3. **Podio y muro gris de N1** (4.3): z 0 a 3.6, x 0.4 a 13.5, retranqueado en x 12.2–13.5 para la puerta gris.
4. **Puerta gris de servicio y rejilla** (4.11): x 12.2–13.2, z 0.1–2.1; rejilla x 12.4–13.5, z 2.2–2.9.
5. **Volumen blanco de planta baja** (4.10): x 13.5–15.5, z 0–2.8.
6. **Deck N1** (4.4): losa de z 3.45 a 3.75, x 0.4 a 13.5, con canto frontal.
7. **Escalera exterior** (sección 5): tramo inferior (dos juegos de barandas), descanso a z ≈ 2.0, tramo superior hasta el deck. 20 a 21 contrahuellas de h ≈ 0.18 m; huella 0.29 m.
8. **Barandas del podio y de la escalera** (4.5, 5.3): altura 1.0 m, 5 tubos, montantes cada 1.2 m.
9. **Vestíbulo de vidrio fumé** (4.8): x 8.0–12.7, z 3.75–10.4; 4 columnas y 5 hileras.
10. **Cuerpo gris entre N1 y N2** (4.7): x 0.5–8.2, z 3.75–7.2.
11. **Torre izquierda** (4.6, sección 6): cuerpo x 0.5–8.6, z 7.2–19.7; vidrio 5 × 12 módulos de 1.1 × 0.85 m; pórtico gris de 2.2 m sobre la azotea.
12. **Losa en voladizo crema N2** (4.16): x 16.3–17.5, z 6.9–7.2.
13. **Pieza de piedra en "7"** (sección 7): banda x 8.3–15.1, z 10.4–12.0; pierna de 3.2 m (arriba) a 2.0 m (abajo), z 2.8–10.4; mosaico de piezas de 0.2–0.3 m.
14. **Franja azul N3 con 3 tubos** (4.14): x 8.6–16.2, z 11.6–13.5.
15. **Balcón N4** (4.13): baranda de 4 tubos, z 13.9–14.5; losa crema z 13.5–13.85.
16. **Cubierta media con cornisa crema** (4.15): x 8.6–16.2, z 16.3–17.5.
17. **Torre de vidrio derecha** (4.17): x 15.5–17.9, z 3.75–16.2; 3 columnas.
18. **Volumen blanco derecho** (4.18): x 18.0–20.6, z 0–13.2; ventanas laterales (solo si se confirman).
19. **Pórtico gris superior** (4.23): cerrar la torre izquierda con el marco.
20. **Materiales y color** (sección 8): asignar los materiales a cada grupo, con roughness Supuesto.
21. **Verificación final:** comparar la silueta con `gob1.jpg` superponiendo el modelo renderizado con la foto y ajustar escala (52 px/m) y origen (px 100, py 1080).

---

## 12. Discrepancias frente a los documentos previos (propuesta de cambio)

**Estado: propuestas aplicadas.** [03](03_geometria_general.md), [04](04_fachadas_materiales_colores.md), [06](06_circulacion_vertical_y_accesos.md) ni [08](08_supuestos_contradicciones_pendientes.md). Las propuestas D-1 a D-13 fueron aprobadas y aplicadas en [03](03_geometria_general.md), [04](04_fachadas_materiales_colores.md), [05](05_plantas_por_nivel.md), [06](06_circulacion_vertical_y_accesos.md), [08](08_supuestos_contradicciones_pendientes.md) y el [README](README.md) (reconciliación del 2026-11-12). La tabla se conserva como registro de los valores previos y de su evidencia.

| # | Documento y valor previo | Valor de este documento | Evidencia | Propuesta |
|---|---|---|---|---|
| D-1 | 06: desnivel vereda → N1 **1.5–1.8 m** (Medido en foto, baja-media) | **3.75 m** (3.40–3.90) | Línea del deck con la escala 52 px/m; conteo de contrahuellas (20–21) | **Nueva contradicción C-16**. Cambiar el desnivel de la escalera a 3.3–3.8 m y los tramos a ~10 contrahuellas por tramo |
| D-2 | 03: NPT vereda 0.00; SS −1.65; N1 +1.65 | Pavimento frente al podio ≈ nivel del **semisótano**; N1 ≈ +3.3 (medido +3.75) | Garaje a nivel de calle (4.19); azotea a 17.5 m sobre pavimento; 17.3 m con NPT del 03 respecto al SS | Refuerza **C-10** (semisótano a nivel de calle). Proponer 0.00 = piso del SS y N1 = +3.30 a +3.75 |
| D-3 | 03: parapeto sobre azotea **+1.05 m** | Pórtico gris de torre izquierda **≈ +2.2 m** sobre la azotea | Línea de azotea z 17.5 y coronación z 19.7 | Corregir el parapeto a **≈ 2.2 m** en la torre izquierda; otras zonas, sin medir |
| D-4 | 03: entrepiso típico 3.50 m | **3.44 m** (3.30–3.60) | Cuatro intervalos de losa | Mantener 3.50 (compatible) |
| D-5 | 04 (S-06): "L" con brazo vertical 2.4 m y brazo horizontal 1.4 m | "**7**": banda 6.8 × 1.6 m; pierna 3.2 → 2.0 m, oblicua | `stone` (2.5×), `gob1` | Corregir la forma y las medidas (sección 7) |
| D-6 | 04 (S-05): vidrio fumé N1–N2 | Vestíbulo de vidrio fumé z **3.75 → 10.4** (doble altura y medio) | `gob1` (px 525–770, 545–850) | Corregir la altura del vidrio |
| D-7 | 04 (S-12): torre izquierda, 6 columnas de 0.8 m | **5 columnas de ≈ 1.1 m** | Conteo en `z_leftTower` y `top_left` | Corregir el módulo |
| D-8 | 04 (S-14): vano del garaje 2.2–2.6 m ancho | **≈ 2.6 m** ancho (2.4–2.9), alto 2.2 m | `garage` (px 930–1067) | Ajustar ancho |
| D-9 | 04 (S-17): puerta de servicio 0.9 × 2.1 m | **1.0 × 2.1 m** | `z_door` | Ajustar ancho |
| D-10 | 04 (E-03, S-07): volumen blanco con cuatro ventanas en `fb_2` | Atribuido a **`fb_3`** (lado derecho); volumen **V9** a x 18.0–20.6 | `fb_3` | Corregir la atribución |
| D-11 | 04 (O-, costado): `fb_5` como costado | `fb_5` es **frontal oblicua** con el garaje | `fb_5` | Corregir la atribución |
| D-12 | 08 (C-07): portón de garaje y rampa | El garaje está **a la derecha del frente**, a nivel de calle; la rampa es corta | `gob1`, `garage` | Confirma la posición de la foto (preferida en C-07) |
| D-13 | 04 (S-15): rampa de acceso al garaje "pendiente no medida" | Rampa corta (sección 4.20), umbral +0.3 a +0.5 | `garage` | Actualizar datos |

**C-16 (aplicada).** Incluida en [08](08_supuestos_contradicciones_pendientes.md) y resuelta por la decisión de niveles (N1 +3.50 m, dentro del rango medido). Texto original: *desnivel de la escalera exterior: 1.65 m (documento 06) frente a ≈3.75 m (foto, 3.40–3.90)*. Efecto: cambia la contrahuella, el número de tramos, la altura del deck y la altura del vestíbulo. Acción: nivel láser en sitio (P-02).

---

## 13. Método, archivos de trabajo y reproducibilidad

- **Herramientas:** ImageMagick (`identify`, `convert`) y una malla de coordenadas de 50 px sobre cada imagen (solo para lectura visual).
- **Archivos de trabajo:** **fuera del workspace**, en `/tmp/frontis_hCKh/` (recortes ampliados, mallas `grid_*.png` y un script `mkgrid.sh`). Se crearon con `mktemp -d`. No se guardó nada en `referencias_pabellon_una/` ni en `docs/edificio/`, salvo este documento y la línea del índice en [README](README.md).
- **Procedimiento de medida:**
  1. Lectura visual de píxeles con la malla.
  2. Conversión a metros con la escala de la sección 1.3.
  3. Confirmación por al menos dos vistas (`gob1` y `fb_1`/`fb_2`/`fb_5`) cuando el elemento aparece en ambas.
  4. Colores: promedio de una región (`convert -crop … -scale 1x1! -format %[hex:u]`).
- **Limitación:** las medidas no tienen comprobación de campo. Las cifras con `Medido en foto` son estimaciones de **media confianza**; las etiquetadas como `Inferido` o `Supuesto` son de **baja confianza**.

---

## Siguiente paso

Medir en sitio los cuatro valores que más cambian el modelo: **(1)** desnivel vereda → deck N1, **(2)** número de contrahuellas y ancho de la escalera, **(3)** módulo del muro cortina, **(4)** profundidad de la pieza de piedra. Con eso, actualizar [03](03_geometria_general.md), [06](06_circulacion_vertical_y_accesos.md) y [08](08_supuestos_contradicciones_pendientes.md), y este documento pasa a **Medido en campo**. Usar [09](09_checklist_levantamiento.md) para la planilla de campo.
