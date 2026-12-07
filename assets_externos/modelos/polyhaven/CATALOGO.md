# Catálogo de modelos Poly Haven (CC0)

Modelos glTF 1K descargados de Poly Haven (https://polyhaven.com, licencia CC0) para amueblar el pabellón EPIS.
Cada modelo está en `modelos/polyhaven/<id>/` con su `.gltf`, el `.bin` y las texturas 1K en `textures/`
(rutas relativas tal como las espera el `.gltf`). Licencia y autores: ver `../../FUENTES_Y_LICENCIAS.md` y `LICENSE_PolyHaven_CC0.txt`.

Dimensiones: tomadas del campo `dimensions` de la API de Poly Haven (`api.polyhaven.com/info/<id>`), en mm y convertidas a m.
Orden de los valores: ancho × fondo × alto, tal como viene en el campo `dimensions` de Poly Haven (que usa Z arriba). En el `.gltf` (Y arriba) el alto es el eje Y. Comprobado con los accesores POSITION del `.gltf`: silla escolar 0.566 (X) × 0.675 (Z fondo) × 1.006 (Y alto) m, escritorio 2.0 × 0.947 × 0.788 m: coinciden con los metadatos.
Escala: el `.gltf` está en metros (1 unidad = 1 m), comprobado con POSITION. Ojo: `projector_screen` difiere de sus metadatos (alto POSITION 1.60 m frente a 1.80 m en `dimensions`); en el juego usar la medida del `.gltf` tras cargarlo, no escalar a ojo.

## Modelos

| id | Qué es | Rol / sala prevista | Dimensiones (m) | Tamaño | Ruta del `.gltf` | Autor |
|---|---|---|---|---|---|---|
| `SchoolChair_01` | Silla escolar | Aula (carpeta del alumno), laboratorio | 0.57 × 0.68 × 1.01 (ancho × fondo × alto, según metadatos) | 0.48 MB | `modelos/polyhaven/SchoolChair_01/SchoolChair_01_1k.gltf` | Ethan Place |
| `SchoolDesk_01` | Pupitre/mesa escolar de estudiante | Aula (pupitre), laboratorio | 0.71 × 0.55 × 0.88 (ancho × fondo × alto, según metadatos) | 0.42 MB | `modelos/polyhaven/SchoolDesk_01/SchoolDesk_01_1k.gltf` | Ethan Place |
| `metal_office_desk` | Escritorio de oficina metálico (2 m) | Oficina docente, secretaría, sala de coordinación | 2.0 × 0.95 × 0.79 (ancho × fondo × alto, según metadatos) | 1.61 MB | `modelos/polyhaven/metal_office_desk/metal_office_desk_1k.gltf` | Ulan Cabanilla |
| `modern_arm_chair_01` | Sillón moderno con brazos (aprox. de silla de oficina) | Oficina, sala de reuniones | 0.82 × 0.99 × 1.02 (ancho × fondo × alto, según metadatos) | 2.70 MB | `modelos/polyhaven/modern_arm_chair_01/modern_arm_chair_01_1k.gltf` | Vibrant Nordic |
| `steel_frame_shelves_01` | Estantería metálica de estructura de acero (2.14 m) | Almacén, depósito de limpieza, data center (estantes) | 1.1 × 0.5 × 2.14 (ancho × fondo × alto, según metadatos) | 1.60 MB | `modelos/polyhaven/steel_frame_shelves_01/steel_frame_shelves_01_1k.gltf` | James Ray Cock |
| `drawer_cabinet` | Cajonera/archivador de cajones | Oficina, secretaría (archivo) | 1.14 × 0.49 × 1.88 (ancho × fondo × alto, según metadatos) | 1.14 MB | `modelos/polyhaven/drawer_cabinet/drawer_cabinet_1k.gltf` | Ulan Cabanilla |
| `standing_chalkboard_01` | Pizarra de pie con caballete (superficie de pizarra) | Aula (frente), sala de reuniones | 0.92 × 0.76 × 1.51 (ancho × fondo × alto, según metadatos) | 2.62 MB | `modelos/polyhaven/standing_chalkboard_01/standing_chalkboard_01_1k.gltf` | ParzivalCG |
| `cardboard_box_01` | Caja de cartón | Almacén, depósito, data center (cajas) | 0.39 × 0.52 × 0.34 (ancho × fondo × alto, según metadatos) | 2.17 MB | `modelos/polyhaven/cardboard_box_01/cardboard_box_01_1k.gltf` | Rahul Chaudhary |
| `metal_stool_01` | Taburete metálico de altura alta | Laboratorio (asiento de PC) | 0.35 × 0.35 × 0.88 (ancho × fondo × alto, según metadatos) | 2.29 MB | `modelos/polyhaven/metal_stool_01/metal_stool_01_1k.gltf` | Ulan Cabanilla |
| `classic_laptop` | Laptop abierta | Oficina, laboratorio (sustituto de PC de escritorio) | 0.65 × 0.49 × 0.54 (ancho × fondo × alto, según metadatos) | 2.18 MB | `modelos/polyhaven/classic_laptop/classic_laptop_1k.gltf` | Arrangemonk |
| `worn_metal_rack` | Estante metálico desgastado (no es rack de 19") | Depósito, data center (sustituto de rack; no es rack 19") | 0.92 × 0.6 × 1.9 (ancho × fondo × alto, según metadatos) | 2.01 MB | `modelos/polyhaven/worn_metal_rack/worn_metal_rack_1k.gltf` | Luca B |
| `painted_wooden_bench` | Banca de madera pintada | Lobby/pasillo, sala de espera | 1.16 × 0.5 × 0.89 (ancho × fondo × alto, según metadatos) | 1.99 MB | `modelos/polyhaven/painted_wooden_bench/painted_wooden_bench_1k.gltf` | Kirill Sannikov |
| `projector_screen` | Pantalla de proyección con trípode | Aula, sala de reuniones | 1.09 × 0.92 × 1.8 (ancho × fondo × alto, según metadatos) | 3.11 MB | `modelos/polyhaven/projector_screen/projector_screen_1k.gltf` | PeterM |

Total modelos: 13 (24.3 MB).

### Tipos sin modelo en Poly Haven (cubrir con procedural + texturas de `texturas/muebles/`)

- Monitor de PC, teclado y torre de PC: no hay modelo CC0 de monitor/PC en Poly Haven (solo laptop). Se construyen con geometría simple + `Plastic006`.
- Rack de servidores de 19": no hay en Poly Haven. Se construye con geometría procedural (`Metal029` + `Plastic006`).
- Pizarra blanca de pared: no hay en Poly Haven (solo pizarra de pie). Procedural con `Plastic010` + marco `Metal009`.
- Pupitre de estudiante: encontrado (`SchoolDesk_01`).

## Materiales PBR (ambientCG, CC0, 1K JPG)

Los archivos están en `../../texturas/muebles/<id>/` con el nombre original de ambientCG (`<id>_1K-JPG_<mapa>.jpg`). Licencia: `../../texturas/LICENSE_ambientCG_CC0.txt` y `../../texturas/muebles/LICENSE_ambientCG_CC0.txt`.

| id | Qué es | Uso | Mapas | Tamaño | Ruta |
|---|---|---|---|---|---|
| `Wood050` | Madera clara lisa (melamina / laminado claro) | Mesas, escritorios, estantes de aulas y oficinas | Color, NormalGL, Roughness (1K JPG) | 3.55 MB | `texturas/muebles/Wood050/` |
| `Metal009` | Metal cepillado plateado (acero) | Patas de mesas, marcos de sillas, estructura de estantes | Color, NormalGL, Roughness, Metalness (1K JPG) | 1.92 MB | `texturas/muebles/Metal009/` |
| `Metal029` | Metal con pintura en polvo negra (powder-coated) | Racks del data center, marcos negros, estructura de pizarra | Color, NormalGL, Roughness, Metalness (1K JPG) | 2.99 MB | `texturas/muebles/Metal029/` |
| `Plastic006` | Plástico negro brillante | Carcasas de PC/monitor, teclado, asientos de plástico | Color, NormalGL, Roughness (1K JPG) | 1.71 MB | `texturas/muebles/Plastic006/` |
| `Plastic010` | Plástico blanco liso | Superficie de pizarra blanca (whiteboard), paneles | Color, NormalGL, Roughness (1K JPG) | 1.18 MB | `texturas/muebles/Plastic010/` |

Total del paquete (modelos + materiales): 35.7 MB.
