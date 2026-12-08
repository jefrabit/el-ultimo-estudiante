# 04 · Fachadas, materiales y colores

> **Resumen:** la fachada principal es una composición de **muro cortina de vidrio azul reflectivo** con marco gris oscuro, una **pieza de piedra en forma de "7"** con piezas oscuras (sobre el vestíbulo de vidrio fumé), **volúmenes blancos** con losas en voladizo, **barandas tubulares** claras y un **podio gris azulado** con portón de garaje a la derecha. Todos los colores son **aproximados**, estimados a ojo sobre JPEG; no son valores de pintura ni de catálogo.

## 1. Convenciones de esta sección

- **Orientación de fachadas:** la fachada de la escalera exterior se llama **Frente (S)**. Es **Inferido** (ver sección 2). Las demás se nombran por su posición relativa al frente.
- **Posición:** `x`, `y` en planta según [03](03_geometria_general.md); `z` en altura sobre la cota de referencia (NPT 0.00 = piso del semiótano = nivel de calle; Inferido, ver [08](08_supuestos_contradicciones_pendientes.md), C-16). Cuando solo hay una posición relativa en la foto, se indica como "relativa".
- **Color:** hexadecimal aproximado (`#RRGGBB`). Se estimó a ojo a partir de la foto, con la luz del momento. **Confianza baja** salvo que se indique otra cosa.
- **Imagen de soporte:** nombre del archivo en `referencias_pabellon_una/` que sustenta el dato.
- **Confianza:** [Oficial / Medido en foto / Inferido / Supuesto] según [README](README.md).

## 2. Orientación de las fachadas

| Fachada | Nombre usado | Orientación | Fundamento | Confianza |
|---|---|---|---|---|
| Frente | Frente (S) | Sur, hacia la calle | Escalera exterior y pieza de piedra en 7 al frente. La fuente lo sitúa al sur o sudoeste. Las fotos de la calle muestran el frente de cara a la vía. | Inferido |
| Lateral izquierdo | Costado O | Oeste / noroeste | Torre de vidrio azul en el extremo izquierdo de la foto de calle; la vista `fb_4` muestra el costado con el frente a la derecha. | Inferido |
| Lateral derecho | Costado E | Este / noreste | Torre de vidrio del NE y volumen blanco a la derecha del frente. | Inferido |
| Posterior | Posterior (N) | Norte / noreste | Bloque blanco con cuatro ventanas apiladas, sin foto de frente posterior completo. | Inferido (baja) |

> **Advertencia:** la orientación no está confirmada con brújula ni con levantamiento. Los nombres se mantienen para la compilación y deben verificarse en sitio ([09](09_checklist_levantamiento.md), sección 1).

## 3. Paleta de materiales y colores (aproximada)

| Material / elemento | Color aproximado (hex) | Descripción | Confianza |
|---|---|---|---|
| Vidrio azul reflectivo (muro cortina, torres) | `#4D7FA8` (reflejo) · `#2C4A66` (zonas sombreadas) | Refleja cielo y nubes. Tono azul intenso | Medido en foto (color: baja) |
| Vidrio fumé oscuro (zona central del frente y costado) | `#2A2E36` | Casi negro con reflejos marrones | Medido en foto (color: baja) |
| Marco de aluminio gris oscuro | `#4A5260` | Marcos de módulos y perímetro de las torres | Medido en foto (color: baja) |
| Revestimiento de paneles gris azulado (cuerpos laterales y podio) | `#5B6678` · `#4F5C6E` (podio) | Paneles lisos con juntas horizontales | Medido en foto (color: baja) |
| Revestimiento de piedra (pieza en 7) | `#9A9284` (base) · `#34363A` (piezas oscuras) | Piedra beige-gris con piezas rectangulares oscuras, tipo mosaico | Medido en foto (color: media) |
| Volúmenes blancos (núcleo y bloques) | `#EDEFEE` | Pintura o revestimiento liso, sin brillo fuerte | Medido en foto (color: media) |
| Losa de voladizo (cubierta y balcones) | `#F2F2F2` | Blanco brillante bajo sol | Medido en foto (color: media) |
| Barandas (acero tubular) | `#D5D9DC` (plateado) · `#F4F4F4` (blanco) | Tubos horizontales. Algunos parecen blancos pintados, otros plateados | Medido en foto (color: baja) |
| Peldaños y losa de escalera | `#8E9196` | Hormigón gris con borde claro | Inferido (baja) |
| Portón de garaje | `#9AA89E` | Verde grisáceo claro, sin cuerpo de vidrio | Medido en foto (color: baja) |
| Cordón amarillo (bordillo de seguridad) | `#E3B500` | Amarillo vivo, a lo largo de la vereda y de la rampa | Medido en foto (color: media) |
| Pavimento de hormigón (vereda, explanada, rampa) | `#B4B4B0` | Gris claro con juntas y grietas | Medido en foto (color: media) |
| Grava o tierra del talud | `#8A8A84` | Suelo sin pavimentar, al costado | Medido en foto (color: baja) |

## 4. Elementos de la fachada Frente (S)

Fotos de soporte: `gob1.jpg`, `fb_1.jpg`, `fb_3.jpg`, `fb1_bottom.jpg`, `fb5_stair.jpg`.

| ID | Elemento | Posición aprox. | Dimensiones | Material | Color (hex) | Confianza | Imagen |
|---|---|---|---|---|---|---|---|
| S-01 | Escalera exterior de acceso al Nivel 1 | PLANO_RELATIVO (superado): x 6–16, y 0–2; frontis ([10](10_frontis_detallado.md) §5): x ≈ 0 a 13.4. Altura: de la vereda (0.00) a N1 (+3.50) | Desnivel 3.50 m de modelo (medido en foto 3.75, rango 3.40–3.90); 20 contrahuellas en 2 tramos de 10 (0.175 m). Ancho del tramo 1.2–1.4 m (Supuesto) | Hormigón con peldaños gris y estructura metálica o de concreto | Peldaños `#8E9196` | Medido en foto (presencia alta); geometría media ([10](10_frontis_detallado.md) §5) | gob1, fb_1, fb1_bottom, fb5_stair |
| S-02 | Baranda de la escalera exterior | Sobre los peldaños, lado izquierdo y derecho | Altura 0.95–1.00 m (medido en foto). Pasamanos más 4 tubos horizontales bajo él; montantes ≈ 1.2 m ([10](10_frontis_detallado.md) §5.3) | Tubo metálico | `#D5D9DC` | Medido en foto (baranda blanca, presencia alta) | gob1, fb5_stair |
| S-03 | Rellano / plataforma de llegada a N1 | Plano: x 6–16, y 0–2 (sobre el podio) | Ancho ≈ 10 m, profundidad ≈ 2 m (Supuesto, derivado del plano) | Losa de hormigón gris con baranda | `#6B7480` (losa, Inferido) | Inferido | gob1, fb_3 |
| S-04 | Podio o zócalo de la base | Relativa: franja inferior, desde la vereda hasta el balcón de N1 | Frontis x 0.4 → 13.5; z 0.00 → 3.60 ([10](10_frontis_detallado.md) §4.3). Largo total del frente no confirmado | Paneles de revestimiento gris azulado | `#4F5C6E` | Medido en foto (color: baja) | fb_3, fb1_bottom, fb_4 |
| S-05 | Vestíbulo de vidrio fumé (doble altura, centro del frente) | Frontis x 8.0 → 12.7; z ≈ 3.5 (N1) → 10.4 (base de la piedra) ([10](10_frontis_detallado.md) §4.8). **D-6**: no se limita a N1–N2 | Ancho 4.7 m. 4 columnas (paso ≈ 0.88 m) y 5 hileras (≈ 0.92 m). Vidrio fumé con marco aluminio gris oscuro | `#2A2E36` · marco `#4A5260` | Medido en foto (forma y conteo: media); paso Supuesto | gob1, fb_1, fb_3 |
| S-06 | Pieza de piedra en forma de "7" (sobre el vestíbulo) | Frontis x 8.3 → 15.5; z 2.8 → 12.0 ([10](10_frontis_detallado.md) §7). Banda superior z 10.4–12.0; pierna z 2.8–10.4 | Banda superior 6.8 × 1.6 m (largo × alto). Pierna 3.2 m de ancho arriba (z 10.4) y 2.0 m abajo (z 2.8); cara interior oblicua (≈ 8–9°). Saliente 0.3–0.5 m (Supuesto). **D-5**: reemplaza la "L" de 2.4 × 1.4 m | Revestimiento de piedra con mosaico de piezas claras y oscuras | Base `#9A9284` / `887874` · piezas `#34363A` | Medido en foto (forma alta; medidas media) | gob1, fb_1, fb_3, fb1_bottom |
| S-07 | Volumen blanco de planta baja (bajo la pieza de piedra) | Frontis x 13.5 → 15.5; z 0.00 → 2.80 ([10](10_frontis_detallado.md) §4.10). Junta vertical a x ≈ 14.6 | Ancho 2.0 m; alto 2.8 m (rango 2.5–3.0). Puerta gris de servicio a su izquierda | Revestimiento liso blanco | `#EDEFEE` (sombra `B3AAA9`) | Medido en foto (forma y color: media) | gob1, fb1_bottom |
| S-08 | Cuatro ventanas apiladas del volumen blanco derecho (V9) | Cara lateral de V9, frontis x 18.0 → 20.6, z 0 → 13.2 ([10](10_frontis_detallado.md) §4.18). Solo visibles en `fb_3` (D-10) | ≈ 0.6 × 1.2 m cada una (Supuesto) | Marco de aluminio oscuro | `#3A3F47` | Medido en foto (existencia y cantidad: media); Supuesto (medidas) | fb_3 |
| S-09 | Losa en voladizo (cubierta superior del frente) | Frontis x 8.6 → 17.9 (cornisa); z 16.3 → 17.5 (azotea +17.50) ([10](10_frontis_detallado.md) §4.15) | Voladizo de 1.5 a 2.5 m (fuente, baja). Espesor visible ≈ 0.5 m (Supuesto) | Losa de hormigón con revestimiento blanco | `#F2F2F2` | Medido en foto (existencia alta); medida baja | gob1, fb_1 |
| S-10 | Balcón superior con baranda sobre vidrio oscuro | Altura: z 13.5 → 14.5 (frontis, [10](10_frontis_detallado.md) §4.13); N4 = +14.00 (Inferido) | Baranda horizontal de 4 a 5 tubos (Medido en foto). Balcón ≈ 1.2 m de vuelo (fuente, baja) | Tubo metálico, losa de hormigón | `#D5D9DC` | Medido en foto (existencia); Inferido (nivel) | fb_1, gob1 |
| S-11 | Balcón intermedio con baranda sobre franja de vidrio azul | Altura: z 11.6 → 13.5 (frontis, [10](10_frontis_detallado.md) §4.14); franja entre N3 (+10.50) y N4 (+14.00) (Inferido) | Barandas horizontales continuas sobre la franja de vidrio. Vuelo ≈ 1.2 m (fuente, baja) | Tubo metálico sobre vidrio azul | `#5B8DB8` (vidrio) · `#D5D9DC` (baranda) | Medido en foto; Inferido (nivel) | gob1, fb_1 |
| S-12 | Torre de vidrio azul izquierda (con marco gris) | Plano: extremo izquierdo (oeste) del frente (Inferido). Altura: z 7.2 → 19.7 (coronación, ≈ 2.2 m sobre azotea; [10](10_frontis_detallado.md) §6.1) | Cuerpo x 0.5 → 8.6 (8.1 m); vidrio de base 5.6 m. 5 columnas de ≈ 1.1 m (D-7, medido). Marco perimetral gris | Muro cortina de vidrio azul reflectivo con marco de aluminio | Vidrio `#4D7FA8` · marco `#4A5260` | Medido en foto (forma alta; medidas baja-media) | gob1, fb_1, fb_3 |
| S-13 | Cuerpo gris que enmarca la torre izquierda | Frontis x 0.5 → 8.2; z 3.50 (N1) → 7.00 (N2) ([10](10_frontis_detallado.md) §4.7). Juntas cada ≈ 0.9 m (Supuesto). Corrige el ancho de 1.5 m previo | Paneles gris azulado | `#56627A` | Medido en foto (color baja); Supuesto (medidas) | gob1, fb_1 |
| S-14 | Portón de garaje (ingreso vehicular al semisótano) | Frente, extremo derecho, a nivel de calle (Medido en foto). Vano z 0.3 → 2.5 ([10](10_frontis_detallado.md) §4.19) | Ancho ≈ 2.6 m (2.4–2.9); alto ≈ 2.2 m (2.0–2.4) (D-8) | Portón enrollable o seccional, metálico | `#9AA89E` | Medido en foto (ubicación y forma); medidas media | fb1_bottom, fb5_stair, gob1 |
| S-15 | Rampa de acceso al garaje | Frontis x 14.3 → 18.5; umbral z +0.0 → +0.4 ([10](10_frontis_detallado.md) §4.20), de la calle al portón | Corta; pendiente < 10 % (Inferido); ancho 2.6–2.9 m (Inferido) (D-13) | Hormigón gris | `#B4B4B0` | Medido en foto (existencia); Supuesto (medidas) | fb1_bottom, fb5_stair. **C-07 resuelta por foto; ver [08](08_supuestos_contradicciones_pendientes.md)** |
| S-16 | Rejilla de ventilación del garaje | Sobre la puerta de servicio (frontis x 12.4 → 13.5; z 2.2 → 2.9) ([10](10_frontis_detallado.md) §4.11) | ≈ 1.1 × 0.7 m (dos paños de ≈ 0.5 m) | Metal con lamas | `#7F8790` | Medido en foto (medidas: media) | fb1_bottom, gob1 |
| S-17 | Puerta de servicio gris | Frontis x 12.2 → 13.2; z 0.10 → 2.10, a la derecha del deck ([10](10_frontis_detallado.md) §4.11) | 1.0 × 2.1 m (D-9; rango 0.9–1.1 × 2.0–2.2). Hoja simple | Metal pintado | `#7F8790` (sombra `46423C`) | Medido en foto (medidas: media); Supuesto (espesor) | gob1, fb1_bottom, fb_3 |
| S-18 | Vereda y cordón de seguridad | Frente completo, a nivel de la calle | Ancho de la vereda: no medido (Supuesto ≈ 2 m). Cordón amarillo continuo | Hormigón gris y cordón pintado | `#B4B4B0` · `#E3B500` | Medido en foto (color media) | fb1_bottom, fb_3, fb5_stair |

**Mobiliario y personas en las fotos (no modelar):** bancos de madera, sillas, personas, vehículos (SUV blanco en fb_1), cuerpo de perro en la base de la escalera (fb1_bottom, fb5_stair). No son parte del edificio.

## 5. Elementos del Costado O (izquierdo)

Fotos de soporte: `fb_4.jpg`, `gob1.jpg`. `fb_5.jpg` es frontal oblicua con el garaje, no un costado (D-11, ver [10](10_frontis_detallado.md) 1.1). Orientación: Inferida (ver sección 2).

| ID | Elemento | Posición aprox. | Dimensiones | Material | Color (hex) | Confianza | Imagen |
|---|---|---|---|---|---|---|---|
| O-01 | Torre de vidrio azul (panel superior) | Relativa: parte superior del costado | Ancho ≈ 5 m (baja-media), alto hasta la azotea (+17.50; ≈ 14 m sobre N1 +3.50) | Muro cortina azul reflectivo | `#4D7FA8` | Medido en foto (media) | fb_4 |
| O-02 | Muro liso gris azulado | Mayor parte del costado, sobre el podio | Alto total ≈ 17.50 m (NPT de azotea; medido en foto ≈ 17.5) | Paneles gris azulado | `#5B6678` | Medido en foto (color baja) | fb_4, fb_5 |
| O-03 | Franjas horizontales del podio | Base del costado | ≈ 3 a 4 juntas horizontales (Medido en foto) | Paneles con juntas | `#4F5C6E` | Medido en foto (color baja) | fb_4 |
| O-04 | Banda de vidrio fumé (N1 a z ≈ 10.4; supuesto igual al frente, D-6) | Debajo de la torre de vidrio | Ancho ≈ todo el costado (Inferido) | Vidrio fumé con marco gris | `#2A2E36` | Medido en foto (forma media) | fb_4 |
| O-05 | Ventana con rejilla en la base izquierda | Base, extremo izquierdo | ≈ 1.0 × 1.0 m (Supuesto) | Aluminio con reja | `#4A5260` | Medido en foto (existencia); Supuesto (medida) | fb_4 |
| O-06 | Pieza de piedra en 7 (visible desde el costado) | Derecha de la vista | Igual que S-06 | Piedra con piezas oscuras | ver S-06 | Medido en foto | fb_4, fb_5 |
| O-07 | Balcón con baranda (costado superior derecho) | Altura: nivel intermedio | Baranda de tubo horizontal (Medido en foto) | Tubo metálico | `#D5D9DC` | Medido en foto (existencia); Inferido (nivel) | fb_5 |
| O-08 | Losa superior en voladizo | Parte alta del costado | Vuelo ≈ 1.5 a 2.5 m (fuente, baja) | Losa blanca | `#F2F2F2` | Medido en foto (existencia); baja (vuelo) | fb_5 |

## 6. Elementos del Costado E / NE (derecho)

Fotos de soporte: `gob1.jpg` (lado derecho), `fb_1.jpg` (lado derecho), `fb_3.jpg` (lado derecho), `fb_2.jpg`.

| ID | Elemento | Posición aprox. | Dimensiones | Material | Color (hex) | Confianza | Imagen |
|---|---|---|---|---|---|---|---|
| E-01 | Torre de vidrio NE (muro cortina) | Plano: ala NE (V07–V11 del contorno, Inferido). Altura: N1 a azotea | Ancho ≈ 3 columnas de paneles de ≈ 0.8 m (baja-media) | Vidrio azul reflectivo con marco | `#5B8DB8` (vidrio), `#4A5260` (marco) | Medido en foto (forma alta; medida baja-media) | gob1, fb_1, fb_3 |
| E-02 | Barandas horizontales de la torre NE | Franjas de N2 a N4 | 4 a 6 tubos por franja (Medido en foto, baja) | Tubo metálico | `#D5D9DC` | Medido en foto (existencia); baja (conteo) | gob1, fb_1 |
| E-03 | Bloque blanco con cuatro ventanas apiladas (V9) | Relativa: lado derecho de la foto `fb_3` (frontis x 18.0 → 20.6). Un vano por nivel | ≈ 4 vanos, 0.6 × 1.2 m (Supuesto; [10](10_frontis_detallado.md) §4.18) | Revestimiento blanco; marco oscuro | `#EDEFEE` (blanco) · `#3A3F47` (marco) | Medido en foto (existencia y cantidad); Supuesto (medidas) | fb_3 |
| E-04 | Bloque blanco alto del ala NE | Entre la torre NE y el garaje | Ancho ≈ 4 m (Supuesto) | Revestimiento blanco | `#EDEFEE` | Medido en foto (existencia); Supuesto (medidas) | gob1, fb_1 |
| E-05 | Volumen blanco con losa en voladizo (cubierta del ala) | Parte alta del ala NE | Vuelo: no medido (Supuesto ≈ 1.5 m) | Losa blanca | `#F2F2F2` | Medido en foto (existencia); Supuesto (vuelo) | gob1, fb_1 |
| E-06 | Garaje visto desde el lado derecho | Base del costado | ver S-14 | ver S-14 | ver S-14 | Medido en foto | fb_3 |
| E-07 | Talud con vegetación y escalera metálica de acceso lateral | Lado derecho de la vista, fuera del edificio | Escalera metálica de pocos peldaños (Medido en foto); altura: no medida | Metal y tierra | `#8A8A84` · `#D5D9DC` | Medido en foto (existencia); baja (medidas) | fb1_bottom (extremo derecho), fb5_stair |

**Nota de E-03:** la fuente de la carpeta asigna este bloque a la **posterior**. Corrección D-10: la foto `fb_3` lo muestra en la cara lateral del volumen blanco de la derecha (V9). Por eso se deja en la fachada E/NE con esta advertencia (C-09 en [08](08_supuestos_contradicciones_pendientes.md)).

## 7. Elementos de la fachada Posterior (N)

Fotos de soporte: no hay vista posterior completa. Sustentos: `fb_3.jpg` (lado derecho, D-10), `sat_nuevo_z20.png`, `sat_z21.png`.

| ID | Elemento | Posición aprox. | Dimensiones | Material | Color (hex) | Confianza | Imagen |
|---|---|---|---|---|---|---|---|
| N-01 | Bloque blanco con ventanas (visto en `fb_3`, D-10) | Posterior o lateral (ver C-09) | Ver E-03 | Ver E-03 | Ver E-03 | Inferido (baja) | fb_3 |
| N-02 | Cubierta superior y equipos de azotea | Azotea, centro-este (Medido en foto de satélite) | Altura de equipos: 1.5 a 2.5 m (Supuesto) | Equipos metálicos | `#B4B4B0` (supuesto) | Medido en foto (existencia); Supuesto (medidas, color) | sat_nuevo.png, sat_nuevo_z20.png |
| N-03 | Explanada de hormigón con marcas blancas | Patio o plaza posterior (Inferido) | Ancho no medido | Hormigón con pintura blanca | `#B4B4B0` · `#F4F4F4` | Medido en foto (color media) | fb_2 |

## 8. Entorno inmediato

| ID | Elemento | Descripción | Confianza | Imagen |
|---|---|---|---|---|
| ENT-01 | Pendiente del terreno | El terreno sube o baja hacia el costado derecho. El talud tiene vegetación y piedra. Cota: no medida | Medido en foto (existencia); baja (magnitud) | fb_2, fb1_bottom, fb5_stair |
| ENT-02 | Árboles | Árboles altos (pinos o eucaliptos) hacia el norte y el este; uno o dos árboles a la izquierda del frente | Medido en foto | fb_1, fb_3, sat_wide |
| ENT-03 | Vecino blanco con ventanas horizontales (izquierda del frente) | Edificio blanco de varios niveles, a la izquierda de la foto de calle. **Identidad no confirmada; no es el Pab. Antiguo, según la fuente** | Inferido (identidad no confirmada) | fb_1, fb_2, fb_3 |
| ENT-04 | Vecino Ciencias Contables | Techos de teja naranja al este-noreste | Medido en foto (satélite) | sat_nuevo_z20.png, sat_z21.png |
| ENT-05 | Pab. Antiguo de Sistemas | Ladrillo rojo con balcones, ~50 m al sur (coordenadas de Maps). **No se confunde con este edificio** | Inferido (coordenadas de Maps) | sat_wide.png |
| ENT-06 | Cable aéreo de energía | Cruza sobre la fachada en varias fotos | Medido en foto (existencia). **No modelar** | gob1, fb_1 |
| ENT-07 | Farola de la calle | Poste con luminaria al noreste, fuera del lote | Medido en foto. No modelar en la primera fase | sat_wide |

## 9. Elementos transversales (verificar en todas las fachadas)

| ID | Elemento | Descripción | Confianza |
|---|---|---|---|
| T-01 | Módulos de muro cortina | Torre izquierda: ≈ 1.1 m (horizontal) × ≈ 0.85 m (vertical), 5 columnas (D-7). Torre derecha: ≈ 0.7–0.9 m (baja). Marco gris oscuro de ≈ 0.05 m (Supuesto) | Medido en foto (módulo: media en la torre izquierda, baja en la derecha) |
| T-02 | Marcos de ventanas | Marco gris oscuro en los vanos blancos; marco blanco en algunos | Medido en foto (color, baja) |
| T-03 | Barandas | Tubo horizontal de acero, altura 0.95–1.00 m (medido en foto; [10](10_frontis_detallado.md) §5.3). Color claro | Medido en foto (existencia); Supuesto (altura) |
| T-04 | Juntas horizontales de paneles | Juntas en el podio y en los costados | Medido en foto |
| T-05 | Letreros en fachada | No se ve nombre ni logo en el exterior, salvo lo que aparezca en futuras fotos. **Verificar en sitio** | Medido en foto (ausencia en las fotos disponibles) |

## 10. Checklist de verificación de fachadas

- [ ] Confirmar la orientación del frente con brújula o sol (C-09).
- [ ] Medir el ancho del frente y del costado (ver [09](09_checklist_levantamiento.md)).
- [ ] Confirmar la altura de la escalera exterior y el número de contrapasos.
- [ ] Medir el portón del garaje y la rampa en sitio (C-07 resuelta por foto).
- [ ] Confirmar el color de piedra y de vidrio con muestra o foto de cerca.

## Siguiente paso

Las plantas de [05](05_plantas_por_nivel.md) indican qué recinto da a cada fachada. La circulación exterior está en [06](06_circulacion_vertical_y_accesos.md).
