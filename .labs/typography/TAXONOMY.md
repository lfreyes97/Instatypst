# Taxonomía de efectos tipográficos · informe

Material leído: `src/modules/typography/effects.typ` (40 funciones + el diccionario `phosphors`), `glitcher.typ`,
`.labs/typography/rounds/round-1.typ … round-7.typ`, `gallery/effects.typ`, `familias.typ`, `inventario.html`, `tests/modules/efectos.typ`.
Lo marcado **(verificado)** se compiló con typst 0.15.1 en un directorio temporal; no se tocó nada del repo salvo este archivo.

---

## 1. Taxonomía propuesta

### 1.1 Ejes

| Eje | Pregunta | Valores | Para qué sirve |
|---|---|---|---|
| **A · Contrato** (manda) | ¿qué recibe y qué devuelve? | **R** relleno (devuelve `gradient`/`tiling`, sin cuerpo) · **C** cuerpo → contenido (el cuerpo es opaco; se puede anidar) · **L** texto → contenido (consume el texto plano y lo reparte por letra o palabra) · **D** disposición (varios cuerpos o la hoja) | Decide el orden de composición: `C(C(L(texto)))`, y R va en `text(fill:)`. D sale del módulo. |
| **B · Mecanismo** (= familia) | ¿qué operación de Typst usa? | copias desplazadas · trazos · recorte (`clip`) · marcas encima · transformación del bloque · reparto por glifo | Predice los parámetros: cada mecanismo tiene su vocabulario (n/dx/dy; from/to; seed…). |
| **C · Estética** (etiqueta, no familia) | ¿a qué suena? | glitch · pantalla · impreso · luz · volumen · movimiento · editorial | Sirve para la galería y para elegir; no para la API. |

### 1.2 Familias definitivas

| # | Familia | Contrato | Subfamilias | Qué la define |
|---|---|---|---|---|
| 1 | **Rellenos** | R | 1a Gradientes · 1b Tramas · 1c Imagen (nueva) | Devuelve un relleno para `text(fill:)`/`stroke`. |
| 2 | **Copias** | C | 2a Registro (canales desplazados) · 2b Volumen (sombras, extrusión, relieve) · 2c Luz (halo, desenfoque) · 2d Movimiento (estelas, ráfagas) | N copias del cuerpo con desplazamiento, escala u opacidad. |
| 3 | **Contornos** | C | — | Letra hueca o trazos (`stroke`) como protagonistas. |
| 4 | **Recortes** | C | 4a Franjas · 4b Estiramientos · 4c Celdas | `box(clip: true)` + mover/escalar trozos. |
| 5 | **Superposiciones** | C | — | Marcas no tipográficas sobre la caja (puntos, bloques, líneas). |
| 6 | **Geometría** | C | — | Transforma el bloque entero (reflejo, inclinación, giros, abanicos). |
| 7 | **Letras** | L | 7a Trayectoria (posición) · 7b Rampas (tamaño, peso, tracking) · 7c Cajas y sustitución · 7d Por palabra | Una decisión por glifo o palabra. |
| 8 | **Recetas** | C | — | Combinaciones con nombre de varias familias (crt, dissolve…). |
| — | **Disposición** (fuera de `effects`) | D | — | Varios cuerpos o la página: va a presets/layout (o a `glitcher`, que ya tiene `stacked`, `bands`, `at`). |

### 1.3 Crítica de las 6 familias de `familias.typ`

- **Mezclan ejes.** «Capas» y «Rebanadas» son mecanismo; «Rellenos», tipo de retorno; «Ruido y pantalla», estética; «Composición», alcance (la hoja). Por eso hay efectos que no caben limpios: `crt` es halo + scanlines (`effects.typ:458-467`); `dissolve` es una trama más una copia con degradado (`:244-247`); `vhs` con `chroma` es rebanada más capa (`:167-179`).
- **«Capas» es demasiado grande** (18 celdas) y reúne cuatro firmas distintas: registro (`d`, `colors`), volumen (`steps`, `fade`), luz (`radius`, `layers`) y movimiento (`n`, `dx`, `curve`). Las subfamilias 2a–2d separan esos vocabularios.
- **Faltan «Contornos».** `ghost`, `neon-cross`, `concentric` y el `contorno` del lab trabajan con `stroke` y relleno transparente, no con copias de relleno. Juntos piden una primitiva común.
- **«Composición» mezcla dos cosas.** Unas son transformaciones de un solo cuerpo (reflejo, suelo, cursiva, caleidoscopio, abanico, rueda), que pasan a **Geometría**. Otras son maquetación de varios cuerpos (cascada, sobreposición, doble exposición, letra gigante, cinta), que pasan a **Disposición**, fuera del módulo: no cumplen el contrato de `effects.typ:5-6` («devuelve contenido de tamaño natural»).
- **«Rebanadas» se queda corta.** `smear`, `drip` y `macroblocks` no son franjas: son columnas o celdas recortadas y escaladas. «Recortes», con tres subfamilias, las cubre.
- **«Letra a letra» mezcla posición, métrica y cajas.** `jitter`/`wave`/`on-circle` mueven; `tracking-ramp`/`lupa`/`pesos` varían un parámetro tipográfico; `ransom`/`fichas`/`marcado`/`corrupto` cambian la caja o el glifo. Además, `redact` es por palabra.
- **Lo que conservo:** «Rellenos» y «Rebanadas» (como 4a) estaban bien delimitados, y la idea de etiquetar módulo/lab es útil.

---

## 2. Tabla completa

Estado: **módulo** = en `effects.typ`; **lab** = solo en `.labs`; **dup X** = ya cubierto por X.

### 2.1 Módulo (`src/modules/typography/effects.typ`)

| Efecto | Familia | Estado | Observaciones |
|---|---|---|---|
| `rgb-split` | 2a | módulo | Exige **exactamente 3** colores (`:89`); con 2 da «not enough elements to destructure» **(verificado)**. Opacidades fijas 25/25/60 % (`:91-93`). |
| `aberration` | 2a | módulo | Solo usa `colors.first()`/`last()` (`:99-100`); opacidad fija 30 %. |
| `long-shadow` | 2b | módulo | Cubre la extrusión de `round-1.typ:63` y `larga` (`round-2.typ:34`). Falta un `to:` para degradar el color del lateral. |
| `halo` | 2c | módulo | Mismo algoritmo que `blur` (capas de trazo crecientes): `:111-118` frente a `:305-315`. |
| `concentric` | 3 | módulo | Oculta el cuerpo (`hide`, `:126`): el relleno final es el último color. Con un solo color equivale a `pegatina`. |
| `echo` | 2d | módulo | `dx`+`dy`; opacidad 70 %/k; el cuerpo conserva su relleno. Solapa con `trail`. |
| `ghost` | 3 | módulo | Llama `color`/`ghost-color` a lo que `neon-cross` llama `a`/`b`. |
| `zoom-burst` | 2d | módulo | Su `step` es un porcentaje; en `staircase`, `step` es una longitud. |
| `neon-cross` | 3 | módulo | ≈ `ghost` con núcleo relleno. |
| `blur` | 2c | módulo | `color: auto` lee `text.fill` (`:306`) y falla con relleno de gradiente o trama: «type gradient has no method transparentize» **(verificado)**. Casi duplica `halo`. |
| `trail` | 2d | módulo | Repinta la cabeza con `color` (`:322`), al contrario que `echo`. Solo `dx`. |
| `streak` | 2d | módulo | Opacidad fija 86 % (`:329`); usa `steps` donde otros usan `n`. |
| `slices` | 4a | módulo | La primitiva de franjas; `cuts` es el único parámetro posicional del módulo. Solo corta en horizontal. |
| `staircase` | 4a | módulo | Preset de `slices`. |
| `vhs` | 4a | módulo | El parámetro se llama `focus`, pero la galería `gallery/effects.typ:36` dice `center:` (desfasada). `chroma` invade 2a. |
| `cut` | 4a | módulo | Su `y` es la fracción del corte; reimplementa `_band` en línea (`:181-186`). |
| `stretch` | 4b | módulo | `from`/`to`; reimplementa el recorte en línea. |
| `mirror-band` | 4a | módulo | `fill` pinta toda la caja de la franja: exige conocer el fondo. |
| `invert-band` | 4a | módulo | La misma limitación (`fill` = fondo, `ink` = tinta). |
| `stutter` | 4a (+2d) | módulo | `from`/`to`, `color`, `n`, `dx`. |
| `smear` | 4b | módulo | `at`/`width`/`length` son fracciones del **ancho**; `width` significa otra cosa en `vhs` (fracción del alto) y en `concentric` (longitud). |
| `macroblocks` | 4c | módulo | Sin problemas. |
| `drip` | 4b | módulo | La gota usa el `text.fill` del contexto (`:372`), no el del cuerpo: con `drip(text(fill: red)[…])` las columnas salen rojas y las gotas negras **(verificado)**. Su `y` no significa lo mismo que el de `cut`. |
| `noise` | 5 | módulo | `band: (a, b)` en lugar de `from`/`to`. |
| `blocks` | 5 | módulo | `size` es un multiplicador. |
| `scanlines` | 5 | módulo | Pinta toda la caja, también entre letras: `color` tiene que ser el fondo. Sobre fondo liso, `text(fill: stripes(…))` da lo mismo enmascarado a los glifos; conviene documentarlo. |
| `dissolve` | 8 | módulo | Una trama más una copia con degradado; `from` es un porcentaje. |
| `jitter` | 7a | módulo | Su parámetro de color se llama `ghost`, igual que la función `fx.ghost`. |
| `tracking-ramp` | 7b | módulo | Generalizable a una rampa de cualquier parámetro (§3a). |
| `redact` | 7d | módulo | `split(" ")` (`:271`) pierde formato y espacios múltiples. |
| `dance` | 7b (+7a) | módulo | `seed` también decide la fase del acento (`:401`): no se puede mover el acento sin cambiar la danza. |
| `wave` | 7a | módulo | `amp` es un número en em (`:408`); en `jitter` y `vhs` es una longitud. |
| `on-circle` | 7a | módulo | Devuelve una caja fija de 2r + 1em (`:390`), no de tamaño natural. |
| `hard-split` | 1a | módulo | Relativo al **contenedor**: dentro de un `block` ancho toda la palabra sale de un color **(verificado)**. Typst no admite `relative: "self"` en texto («gradients and tilings on text must be relative to the parent», verificado). |
| `hard-stops` | 1a | módulo | Cubre `barras` (`round-5.typ:77`). Misma limitación que `hard-split`. |
| `conic-ring` | 1a | módulo | Cubre los cónicos de la ronda 6; faltan sus presets como datos (§3a). |
| `dots` | 1b | módulo | — |
| `stripes` | 1b | módulo | — |
| `checks` | 1b | módulo | — |
| `crt` | 8 | módulo | Halo más `scanlines`. Con `lines: false` ya es un «neón». |
| `phosphors` | 8 (datos) | módulo | Buen modelo para presets de rellenos (cromo, fuego, hielo). |

**Fallo común de la familia 7 (Letras), verificado.** `_plain` (`:63-71`) devuelve `""` para contenido con estilo: `_plain(text(fill: red)[ab]) == ""`, y `fx.wave(text(fill: red)[odio])` **no dibuja nada**, sin error. También pierden negrita y saltos de línea (`_plain([*odio* hum]) == "odio hum"`). `_plain` duplica `glitcher.plain` (`glitcher.typ:37`).

**Composición verificada.** C sobre L funciona (`halo(jitter(…))`, `slices(…, wave[…])`, `stretch(dance[…])`), y C sobre C también (`vhs(halo[…])`). L sobre C o sobre texto con estilo falla en silencio. R funciona dentro de C salvo con `blur(color: auto)`.

### 2.2 Lab: candidatos de `familias.typ`

| Efecto (línea) | Familia | Estado | Observaciones |
|---|---|---|---|
| `vibra` (60) | 2d | lab · dup `trail`/`echo` | Copias simétricas: mejor como `trail(side: "both")`. |
| `abanico` (67) | 6 | lab | Caja fija de 6em × 3.2em. |
| `pegatina` (74) | 2b/3 | lab · ≈ dup `concentric(colors: (borde,))` | 16 copias donde basta un trazo grueso por detrás. |
| `relieve` (81) | 2b | lab | Letterpress: dos copias en ±d. Sería `rgb-split` de 2 colores si este aceptara n. |
| `caleidoscopio` (87) | 6 | lab | Caja fija. |
| `contorno` (93) | 3 | lab | Variantes en `round-7.typ:65,72,78` (capas, órbita, eco hacia dentro). |
| `rollo` (101) | 4a | lab | Caja fija de 6em; copias verticales recortadas (pérdida de sincronía vertical). |
| `corrupto` (107) | 7c | lab | Hash propio y fase fija (`:110`) en vez de `helpers.random` con `seed`; fuente fija DejaVu Sans Mono. |
| `foco` (116) | 1a | lab | Gradiente radial. |
| `por-letra` (118) | 7c | lab | Relleno distinto por letra. |
| `disco` (120) | D | lab | Es un fondo, no un efecto de texto. |
| `pesos` (126) | 7b | lab | Fuente fija «Bricolage Grotesque 96pt»: no se puede portar tal cual. |
| `espiral` (128) | 7a | lab | — |
| `lupa` (138) | 7b | lab | Rampa de tamaño. |
| `ransom` (143) | 7c | lab | Fuentes fijas (`:144`). |
| `fichas` (155) | 7c | lab | Una letra por caja de color. |
| `marcado` (159) | 7c | lab | Como `fichas`, con caja solo en algunas letras al azar. |
| `cascada` (164) | D | lab | Varios cuerpos. |
| `suelo` (167) | 6 | lab | Inclinación más reflejo. |
| `reflejo` (171) | 6 | lab | Desvanece hacia `papel` (`:173`): debería desvanecer a transparente, como `suelo` (`:169`). |
| `cinta` (175) | D | lab | Ancho fijo de 40em, 14 repeticiones. |
| `rueda` (177) | 6/D | lab | — |
| degradado lineal (249) | 1a | lab · nativo | `gradient.linear`: no portar. |
| cónico doble (251) | 1a + 3 | lab · nativo | Relleno y trazo: es un patrón de uso, no una función. |
| cónico negativo (252) | D | lab · nativo | `box(fill: …)`. |
| doble exposición (279) | D | lab | — |
| letra gigante (283) | D | lab | — |
| cursiva inclinada (287) | 6 | lab · nativo | `skew`. |
| sobreposición (288) | D | lab | `stack` con espaciado negativo. |

### 2.3 Lab que no aparece en `familias.typ`

| Efecto | Familia | Estado | Observaciones |
|---|---|---|---|
| anaglifo `round-1.typ:23` | 2a | dup `rgb-split` | Con 2 canales: confirma que `rgb-split` debe aceptar n colores. |
| halo en anillos `round-1.typ:33` | 2c | superado por `halo` | — |
| desenfoque en disco `round-1.typ:45` | 2c | superado por `blur` | 36 copias, más caro. |
| estela `round-1.typ:55` | 2d | dup `trail` | — |
| extrusión `round-1.typ:63` | 2b | dup `long-shadow` | — |
| **banda inclinada** `round-3.typ:41` | 4a | lab, **sin catalogar** | Franja recortada en ángulo (brillo o reflejo), ancho fijo de 560pt. Merece portarse (§3a). |
| goteo por columnas `round-4.typ:124` | 4b | superado por `drip` | — |
| **estela cónica** `round-6.typ:56` | 8 | lab, **sin catalogar** | Copias con cónicos de ángulo creciente. |
| presets cónicos `round-6.typ:28-33` | 1a | lab (datos) | Marca, arcoíris oklch, reloj, cromo, fuego, hielo. |
| **contorno órbita / eco** `round-7.typ:72,78` | 3 | lab, **sin catalogar** | Variantes de `contorno`. |
| estela cromática `round-7.typ:41` | 2d + 2a | composición | Dos `trail`; documentar como receta. |
| rebanadas con rendijas `round-7.typ:92` | 4a + 5 | composición | `scanlines(slices(…))`. |
| tachado de censura `round-2.typ:124` | 7d | dup `redact` | — |

---

## 3. Efectos faltantes

Prioridad: **A** alta · **M** media · **B** baja. «Cómo» = la técnica en Typst puro.

### (a) Experimentos del lab que conviene portar

| Prio | Familia | Qué | Por qué y cómo |
|---|---|---|---|
| A | 7b | **`ramp(prop, from, to, curve)`**, que unifica `tracking-ramp`, `lupa` y `pesos` | Un solo mecanismo: interpolar `size`, `weight` o `tracking` por letra. `weight` debe usar la fuente del contexto y comprobarla con `style-support`. Viable. |
| A | 7c | **`tiles(fills, inks, odds, seed)`**, que unifica `fichas`, `marcado` y `ransom` (con `fonts:`) | Caja por letra; `ransom` añade fuente y giro. Viable; tomar las fuentes de `pairings`. |
| A | 2b | **`relieve`/`emboss(light, shadow, d)`** | Letterpress, muy usado en editorial. Dos copias. Viable. |
| A | 3 | **`outlines(colors, turn, shrink)`**, que unifica `contorno`, órbita y eco | Familia Contornos hoy coja. Copias con `stroke` giradas o escaladas. Viable. |
| M | 1a | **`spot`** (`foco`) y **presets de cónicos como datos** (`conics.chrome`, `fire`, `ice`, `clock`), al estilo de `phosphors` | Sin funciones nuevas: solo datos. |
| M | 4a | **banda en ángulo** (`round-3.typ:41`), mejor como `angle:` en `cut`/`invert-band` | Caja rotada con `clip` y contenido contrarrotado. Viable; quitar el ancho fijo con `measure`. |
| M | 4a | **`rollo`** (pérdida de sincronía vertical) | Hacerlo de tamaño natural con `_sized`. Viable. |
| M | 7c | **`corrupto`** → `scramble(odds, glyphs, seed)` | Glitch textual. Usar `helpers.random` y `seed`; fuente de sustitución como parámetro. |
| M | 6 | **`reflejo`** con desvanecido a transparente; `suelo` como opción `skew:` | Muy de retro u 80s. Viable sin conocer el fondo (degradado a transparente). |
| B | 7c | `por-letra` → opción `fills:` de `tiles` o de `ramp` | Evita una función más. |
| B | 6 | `caleidoscopio`, `abanico`, `rueda` | Decorativos; antes, quitar las cajas fijas. |
| B | 7a | `espiral` | Variante de `on-circle` (`radius` que decrece). |

### (b) Efectos nuevos (no existen en ningún sitio)

| Prio | Familia | Efecto | Por qué · cómo · viabilidad |
|---|---|---|---|
| A | 2b | **`shadow(dx, dy, color, soft:)`**, sombra paralela simple | El efecto más común en redes y no existe: `long-shadow(steps: 1)` es un rodeo. Una copia; `soft` = `blur` debajo. Viable. |
| A | 1c | **`image-fill(img)`**, texto que deja ver una foto | Muy usado. `tiling(size: medida, image(…))` como `fill`. Viable (relativo al padre: envolver en `box`). |
| A | 1b | **`halftone(r-from, r-to, angle)`**, trama de puntos degradada | Pop-art y editorial. Un único `tiling` del tamaño medido del cuerpo con círculos de radio variable (no hace falta máscara). Viable, con coste según la densidad. |
| A | 7d | **`highlight(words, color, skew)`**, rotulador detrás de palabras | Editorial básico. Como `redact`, pero la caja va **detrás** (`box(fill:)` con `outset`, `radius`, quizá `skew`). Viable. |
| A | 4a | **cortes verticales** (`slices(axis: "x")`) | Hoy todo corta en horizontal; el glitch de columnas o triturado falta. Generalizar `_band` a columnas. Viable. |
| M | 1b | **`grain(density, seed)`**, grano como relleno | Textura impresa o película. Un `tiling` de unos 40pt con puntos al azar (la repetición se nota poco). Viable. |
| M | 7c | **`alternate(fills\|case)`**, color o caja alternos por letra (aLtErNo) | Común en posts informales. Trivial. |
| M | 7a | **`vertical`**, una letra por línea | Muy de cartel; Typst no tiene escritura vertical: `stack(dir: ttb)` de clústeres. Viable. |
| M | 5 | **`underline-wavy`/`scribble`**, subrayado o tachado a mano | Editorial. `curve` o `path` bajo la línea base con `measure`. Viable. |
| M | 6 | **`perspective`/`bulge`**, perspectiva o barril falsos | Franjas finas, cada una con su `scale(x:)` (trapecio o barril). Aproximado pero viable; la perspectiva 3D real, no. |
| M | 8 | **`neon(color)`**, alias receta de `crt(lines: false)` más núcleo blanco | Nombre que la gente busca; sin código nuevo. |
| M | 8 | **`riso`**, risografía (2 tintas desregistradas + grano) | `rgb-split` de 2 colores con `grain`. Viable cuando existan esas dos piezas. |
| M | 8 | **`stamp`**, sello de goma (giro + recuadro + desgaste) | El desgaste exige una trama del color del fondo (parámetro `bg`). Viable con esa limitación. |
| B | 2b | `long-shadow(to: color)`, extrusión con degradado de color | `color.mix` por paso. Trivial. |
| B | 7a | **`typewriter(shown, cursor)`**, máquina de escribir estática | Últimas letras atenuadas y un bloque de cursor. Viable. |
| B | 1b | `crosshatch` | Dos `stripes` diagonales en un `tiling`. Trivial. |
| B | 4a | `interlace(n, dx)` | Preset de `slices` (±dx alternos); ya se hace en `round-7.typ:92`. |

### (c) Lo que NO conviene hacer

| Qué | Motivo |
|---|---|
| Desenfoque gaussiano real, modos de mezcla (multiply, screen, difference), XOR o inversión donde se cruzan glifos | Typst no los tiene; `invert-band` solo funciona porque la región es un rectángulo con fondo conocido. |
| Pixelado o mosaico real, mapas de desplazamiento, ondular el contorno del glifo | Sin acceso a la rasterización ni a los contornos: solo se gira o mueve el glifo entero. |
| Máscara de opacidad sobre un grupo (desvanecer un efecto compuesto) | El alfa solo existe por relleno; el degradado no se aplica a un `box` entero. |
| Perspectiva 3D real | No hay matriz proyectiva; solo aproximación por franjas (§3b). |
| Más funciones para variantes de copia desplazada: `vibra`, anaglifo, `estela`, extrusión, esqueleto | Duplicados: mejor parámetros en `trail`/`rgb-split`/`ghost`, o una primitiva de pasadas (§4). |
| Funciones para degradado lineal, cursiva, cónico negativo, cónico doble | Son nativas, de una línea: documentar como uso. |
| Un cónico por preset como función | Datos (`conics.*`), no funciones. |
| Meter la Disposición (cascada, cinta, doble exposición, letra gigante, sobreposición, disco) en `effects` | Rompe el contrato de tamaño natural; es maquetación: presets, layout o `glitcher`. |
| `blur` de disco con 36 copias (`round-1.typ:45`) | El de capas de trazo da lo mismo con 12 capas; cuidado con `n` alto en general (`long-shadow` 40, `noise` 220 elementos) por el peso del PDF y el tiempo de compilación. |

---

## 4. Recomendaciones de API (solo incoherencias reales)

1. **Vocabulario de color.** `color` (uno) y `colors` (lista) siempre; `fill` = fondo de una caja; `ink` = tinta. Renombrar `neon-cross(a:, b:)` y `hard-split(a:, b:)` (`:149`, `:284`), `ghost(ghost-color:)` (`:137`) y `jitter(ghost:)` (`:251`; choca con `fx.ghost`).
2. **Cantidad.** `n` para cualquier número de copias o elementos; hoy conviven `n`, `steps` (`long-shadow`, `streak`) y `layers` (`halo`, `blur`).
3. **Unidades.** `amp`, `d`, `dx` y `dy` siempre como longitud: `wave(amp:)` es un número en em (`:408`) y `jitter`/`vhs` usan longitud. `step` no debería ser ratio en `zoom-burst` y longitud en `staircase`.
4. **Regiones.** Franjas con `from`/`to` (fracción del alto) en todas: `noise(band:)`, `cut(y:)`, `drip(y:)` y `vhs(focus:, width:)` no lo siguen. Columnas con el mismo par y un `axis: "x"`; hoy `smear(at:, width:)`. `width` no debería significar tres cosas.
5. **Cabeza de las copias.** Unificar qué pasa con el cuerpo: `echo`/`long-shadow` lo dejan con su relleno; `trail`/`streak` lo repintan con `color` (`:322`, `:331`); `concentric` lo oculta. Proponer `head: auto | color | none`.
6. **Opacidades fijas.** Exponer `opacity:` en `rgb-split` (`:91-93`), `aberration` (`:99`), `streak` (`:329`) y `crt`.
7. **`rgb-split` con n colores**, repartidos en abanico de desplazamientos; cubre anaglifo y relieve.
8. **Familia Letras.** Aceptar `str | content` y hacer `panic` con un mensaje claro si `_plain(body) == ""` y el cuerpo no está vacío (hoy desaparece en silencio). Documentar que van **dentro** de la cadena (`C(L(texto))`). Reutilizar `glitcher.plain` en vez de `_plain`.
9. **`blur(color: auto)` y `drip`.** Si `text.fill` no es un `color`, pedir `color:` explícito (`:306`). En `drip`, añadir `color: auto` y no leer el `text.fill` del contexto (`:372`).
10. **Rellenos.** Documentar que son relativos al contenedor (limitación de Typst) y ofrecer `paint(fill, body) = box(text(fill: fill, body))`.
11. **Dos primitivas que reducirían el módulo.**
    - `layers(passes, body)`, con el diccionario de pasadas de `glitcher` (`glitcher.typ:10-15`: `color`, `stroke`, `width`, `fill`, `dx`, `dy`, `opacity`) en em. `rgb-split`, `ghost`, `neon-cross`, `relieve`, `pegatina` y `shadow` serían presets de una línea.
    - `band(from, to, f, body)`, que aplica cualquier efecto C a una franja. `invert-band`, `mirror-band`, `stretch` y `stutter` serían presets; también permite «`rgb-split` solo en la franja».
12. **Galería desfasada.** `gallery/effects.typ:36` anuncia `center:` en `vhs` (el parámetro es `focus`), y `gallery/effects.typ` no incluye la «segunda vuelta» (solo la cubre `familias.typ`).
13. Baja: envolver las copias decorativas en `pdf.artifact` (existe en 0.15.1) para que el texto copiable no salga repetido en PDF.
