# Resuelto

Lo que fue deuda y ya se cerró, con el porqué. Hermano de `DEUDA.md`, que solo guarda lo que falta.
Cuando algo de `DEUDA.md` se resuelve, se pasa aquí; la historia fina está en git.

## `inscription` → `quotation` y `anaglyph` → `display-type` (9 dic 2026)

La propuesta, las alternativas descartadas y las 17 decisiones están en `spec/propuesta-quotation-anaglyph.md`
(«Decisiones tomadas»). En resumen:

- **`quotation`** sustituye a `inscription` (un nombre viejo da un error que dice el nuevo; en español,
  `lamina-cita`, y `inscripcion`/`epigrafe` siguen valiendo). Un solo preset sobre el scaffold: `extended.typ`,
  `inscription.typ` y `_legacy/` se borraron. Las 15 variantes de v1 son reglas (de `sheet` propio a la lámina del
  scaffold), con sus temas y fuentes en un descriptor por variante; `_legacy/_base.typ` pasó a
  `quotation/_fit.typ` (sin errores) y los temas de v1 (`legacy-themes`) a cada variante. Renombradas: `vellum` →
  `illuminated`, `headstone` → `stone`, `cartouche` → `museum-label`, `leaves` → `heavy`, `mesh` → `swiss-grid`,
  `lines` → `bleed-rule`, `night` → `nocturne`, `dawn` → `horizon`, `psalm` → `marginalia`. Entran las tres de
  comilla de `anaglyph` (`giant-mark`, `paired-marks`, `opening-mark`) y nueve bloques de `blockquotes` hechos
  lámina (`editorial`, la variante por defecto, `accent-bar`, `tinted-bar`, `card`, `opening`, `pull-quote`,
  `side-attribution`, `handwritten`, `poem`). La cita sale de una sola regla: `quote` (std) > `main` > `verse` >
  `epigraph` > suelto; la línea de autor junta `author`, `years` y `occupation`. Sin cita se dibuja la composición;
  si no cabe, baja hasta la mitad del mínimo y deja la marca `overflow` (`<instatypst-issue>`), que
  `mcp/server.py` convierte en error. Arreglos: un tema parcial ya no borra el de la variante (cambia
  `tests/i18n-es.typ`, pp. 3–4: el acento es el oro de `mourning`), `accent:` y `fonts:` llegan a todas, el
  paginador también, y `sunrise` mide la cita con su fuente (antes con la de Typst: la banda de luz se ajusta).
- **`display-type`** sustituye a `anaglyph`. Variantes: `three-words`, `stacked`, `stacked-outline`, `keyword`,
  `color-bands`, `glyph`, `word`, `giant-word`, `spine`, `fade`, `initial`, `disc`, `overprint`,
  `roman-numeral` (lee también `#numeral`), `twin-initial`, `twin-initial-sans`, `glyph-title`. Roles de tinta
  `accent`, `accent-2`…; fuentes por rol (`display`, `body`, `annotation`, `echo`); formato `desktop`; `k` =
  1,08 u sobre `ctx.u`; opción `effect:` (auto · none · un efecto de `typography.effects`). `glitcher` maqueta y
  `effects.layers` pinta (añadidos aditivos a `effects.typ`: `font` en una pasada, `head` como función,
  `recolor`). `signature`, `glyph-at` y `wall-layout` pasaron a `core/blocks.typ`.
- Núcleo: `core/artboard` tiene `desktop` (1920 × 1080); el descriptor de un preset admite `artboards`
  (formato por variante) y `renamed`; el scaffold acepta `default-fonts` como diccionario de roles, con roles de
  fuente extra; `blockquotes.frame` es `panel`. `spec/contrato.md` se restauró.
- Medido por hashes SVG (412 salidas de `tests/`, `tests/modules/`, `tests/quotation/` y `examples/walltypst/`):
  idénticas salvo las de arriba y, por `effects`, `twin-initial*` (38–57 mil px de 3,7 M) y los contornos de
  `stacked-outline`, `spine`, `overprint` y `paired-marks` (< 100 px, unión redonda). Las demás láminas de
  `display-type` cambian de hash con 0 px.

## El código en inglés y la capa española (9 dic 2026)

El código de `src/` está en inglés: lo interno (variables, parámetros, claves, funciones privadas,
archivos) y los mensajes de error, que describen la API actual. Los comentarios pueden seguir en
español. Se hizo con un renombrado por diccionario sobre el código (no sobre comentarios ni
cadenas), con guardas contra choques con Typst y con nombres ya ligados, y se midió por hashes:
las 333 salidas SVG de `tests/`, `tests/modules/`, `tests/inscription/` y `examples/walltypst/`
son idénticas antes y después (y las de `showcase/`).

- **`inscription`**: `_legado/` → `_legacy/` (`_temas.typ` → `_themes.typ`), `variants/_comun-a/b/c.typ`
  → `_common-a/b/c.typ`. Los roles de color de v1 son los de V2 (`fondo`, `tinta`, `suave`, `acento`,
  `linea` → `paper`, `ink`, `quiet`, `accent`, `guide`; `hondo`, `claro`, `bruma`, `rojo`, `amarillo`,
  `azul` → `deep`, `light`, `mist`, `crimson`, `yellow-role`, `blue-role`), así que `inscription.make`
  ya no los traduce. Funciones: `ajustar-alto` → `fit-height`, `cuerpo-al-ancho` → `size-to-width`,
  `escala` → `scale-factor`, `medida` → `dimensions`, `area-trabajo` → `work-area`, `encajar` → `fit-in`,
  `temas-lamina` → `legacy-themes`, `resolver-tema` → `resolve-legacy-theme`, `_mezcla` → `_mix`. Del
  registro de temas de v1 se quitaron los temas de otros presets (`suizo`, `vino`, `cita-*`…) y
  `derivados-lamina`: ningún estilo los alcanzaba.
- **Motivos** (`resources/motifs/`): `_arcos` → `_arcs`, `_curvas-de-nivel` → `_contours`
  (`curvas-de-nivel` → `contour-lines`), `_hojas-piezas` → `_leaf-pieces` (`hoja`, `flor`, `pareja` →
  `leaf`, `flower`, `pair`; esquinas `no`/`so` → `nw`/`sw`; diagonal `bajada`/`subida` → `falling`/`rising`),
  `_texto` → `_text-flow` (`capa-texto` → `text-layer`, `resolver-bloque` → `resolve-block`), `_huecos` →
  `_obstacles` (`ob-caja`… → `ob-box`, `ob-circle`, `ob-rhombus`, `ob-polygon`), `_lamina` → `_work-area`.
- **`dropcaps`**: `_filtro-desgaste` → `_wear-filter`, `_resolver-alto` → `_resolve-height`, `_a-texto` →
  `_to-text`, `_con-etiqueta` → `_with-label`, `_en-linea` → `_inline`, `_tinta` → `_ink`. Ya no importa
  `theme-v1`: el estilo `"theme"` lee `accent` e `ink` de un tema de V2 (`theme: auto` da los dos colores
  de v1), y `modules/theme-v1/` se borró. Los ids SVG `desgaste` y `calado` no se renombran (DEUDA.md).
- **`superbg`**: `papel.typ` → `paper.typ`, `tramas.typ` → `halftone.typ`, `catalogo.typ` → `catalog.typ`,
  `azar.typ` → `prng.typ` (`_secuencia` → `_sequence`), `_motor` → `_engine`, `_capa` → `_layer`. La
  cabecera de `lib.typ` describía la API vieja (`bg-plano`, `angulo:`, `papel-crema`) y el error de la capa
  pedía `nombre`/`tipo`: ahora es la API actual. Valores públicos que seguían en español: `bg-waves(anchor:)`
  `"abajo"`/`"arriba"` → `"bottom"`/`"top"`; `bg-paper(spine:)` → `"left"`, `"right"`, `"top"`, `"bottom"`.
- **`topography`**: las claves ya eran inglesas; quedaban las variables y la cabecera (`semilla`, `grosor`,
  las familias en español), que describen ahora la API.
- **`core/pliego.typ`** → `core/sheet.typ`.
- **Scripts**: `auditar-fuentes` → `audit-fonts`, `catalogo` → `catalog`, `convertir-cafe` → `convert-coffee`,
  `exhaustivo(-v1)` → `exhaustive(-v1)`, `foto-de-lamina` → `sheet-photo`, `generar-griego` → `generate-greek`,
  `generar-G-T` → `generate-G-T`, `instalar-hooks` → `install-hooks`, `medir-fleurones` → `measure-fleurones`,
  `medir-fuentes` → `measure-fonts`, `nueva-plantilla` → `new-template`, `sincronizar-rama` → `sync-branch`.
- **Pruebas**: `azucar-*` → `shorthand-*` (`azucar-folio-glosa` → `shorthand-folio-gloss`), `leaves-sin-titulo` →
  `leaves-untitled`, `elementos-como-argumentos` → `elements-as-arguments`, `vacio` → `empty`, `tema-catalogo` →
  `theme-catalog`, `anidado` → `nested`, `externo` → `external`, `swiss-sin-remate` → `swiss-no-conclusion`,
  `vocabulario` → `vocabulary`, `walltypst-registro` → `walltypst-registry`; `modules/derivadores` → `derivers`,
  `modules/verificadores` → `verifiers`.
- **Orlas y `fleurones`**: los colores internos (`mesh`, `stripe`, `ornament`, `rule`) y los modos de
  `rosette` (`mirror`, `rotate`) ya estaban en inglés; solo quedaban comentarios.

**Nombres públicos dudosos, decididos** (criterio: inglés semántico que diga la función; un nombre, una cosa):

| Antes | Ahora | Por qué |
|---|---|---|
| `dates` | `years` | Se confundía con `date` (la fecha de un evento) por una letra; son años de vida o de la obra. |
| `title-role` | `occupation` | Nadie lo usaba y no decía qué es; es lo que el autor es («pastor», «teólogo»). `role` choca con los roles de color y de fuente. |
| `superbg-preset`, `preset-layers`, `preset-list`, capa `(kind: "preset")` | `bg-catalog`, `catalog-layers`, `catalog-names`, `(kind: "catalog")` | En Instatypst «preset» es un diseño de `frame`; en superbg es un fondo del catálogo con nombre. |
| `pliego`, `en-caja` (de `build`) | `sheet`, `embed` | Código en inglés; `embed` dice lo que hace: meter una pieza, escalada, en otro documento. |
| `fit-down(…, paso:)` | `fit-down(…, step:)` | El único parámetro con nombre en español de `build`. |
| `brand` | `brand` | Se queda: es elemento (`#brand[…]`) y argumento de `frame`, que lo pasa al preset como elemento; no hace falta un recurso. |
| `date` | `date` | Se queda: la fecha de un evento. |

Los alias españoles de todos ellos están en `i18n` (`fechas`/`años`, `cargo`, `marca`, `fecha`…).

**`i18n`**: además de meses y días (misma API: `month-name`, `day-name`, `day-initials`, `of-word`,
`long-date`), `names.es` es la tabla de alias por categoría (presets, variantes por preset, elementos,
formatos, temas, parejas, opciones y propiedades, valores de `border`/`chain`/`style`, roles de un tema en
diccionario y el catálogo de superbg), con los nombres de v1 como alias. Se comparan sin tildes ni
mayúsculas. `translate` da el nombre inglés (un nombre inglés pasa; uno desconocido es un error que
lista los alias), `lookup` devuelve `none`, `translate-args` traduce una llamada entera, `check` busca
choques (también entre opciones y elementos, que son claves de una misma llamada, y entre los nombres
de las funciones) y se ejecuta al cargar. `surface` arma las funciones en español; `lib` exporta `i18n` y
`es` (el diccionario de funciones) y `src/modules/i18n/es.typ` las da con `*` (es la única pieza que importa
lib: va encima). `tests/modules/i18n.typ` prueba las tablas y `tests/i18n-es.typ` pone cada lámina en
español junto a su par inglés: dan la misma página.

## Lo de v1 que faltaba para `main` (7 dic 2026)

`scripture`/`pasaje` es el preset `passage` (`vs`, `ch`); `consejo`, `evento` y `contraste` son `tip`, `event` y
`contrast`; `marca` es el elemento `brand`. `estilo` (ayudas para un estilo propio) y `firmas` (tabla de firmas de v1)
se descartan: `frame` y los presets los reemplazan. `articulo` está en `showcase/`, recableado a la API pública (`resolve-theme`, `resolve-fonts`, `dropcap`) y con su
`ejemplo-articulo.typ`; toma `theme:`, `accent:` y `fonts:` en vez de `paleta:` y `tipografia:`. `mesa` es ahora el preset
`tableboard` (variantes `page`, `cover` y `fluid`, esta última con el texto fluyendo por varias láminas): la cámara y el papel
son el recurso `resources/tabletop`, y `canvas`/`scaffold` ganaron `flow:` y `page-background:` para los presets que no abren
una sola página. El artboard manda y la hoja entera cabe siempre. Las 319 salidas SVG de `tests/` son idénticas antes y después. `src/carteles/_temas.typ`, lo último de
`carteles/`, se borró. El CHANGELOG no hace falta: el repo tiene un solo usuario y el historial cuenta lo que cambió.

## Traducción de los nombres al inglés (2 dic 2026)

El núcleo es inglés; el español será una tabla de alias encima (`i18n`, pendiente). Traducido, con las 269 láminas de
la suite y las 41 de `examples/walltypst` idénticas antes y después:

- **Formatos** `portrait`, `square`; **temas** `swiss`, `sheet`, `night`; **parejas** (`editorial-classic`, `modern-geometric`,
  `versatile-sans`…); **variantes de `inscription`** (`vellum`, `title-page`, `headstone`, `epistle`, `cartouche`, `leaves`,
  `arches`, `mesh`, `lines`, `chalkboard`, `stained-glass`, `mourning`, `sunrise`).
- **Orlas**: `border: "full" | "top" | "bottom" | "top-bottom" | "left" | "right" | "sides" | "column" | "none"`, las 20 cadenas
  (`chain: "ogees"`, `"fleurs-de-lis"`…), temas `wine` y `paper`; **`fleurones`**: `border`, `band`, `ornament`, `rosette`,
  `separator`, `headpiece`, `tailpiece`, `strip`, `divider`, `frieze`…, con `width`, `height`, `thickness`, `gap`.
- **`dropcap`**, `ornate-dropcap`, `ornate-initial` (`letter`, `height`, `justify`, `gap`, `indent`, `depth`, `style: "one-ink" | "inverted"
  | "rubricated" | "theme"`); **`topography`** (`field`, `window`, `kinds`; sin el alias `curvas`); **`superbg`** (`bg-solid`, `bg-gradient`,
  `bg-pattern`…, `layers`, `kind`, `colors`, `opacity`…, presets como `sunrise`, `night`, `cream-paper`); `random`, `random-between`,
  `layout-grid`; aspecto `landscape`/`ultrawide`.
- El alias `fondo` de `superbg` se quitó (el español irá en `i18n`). Un nombre viejo da error.
- No se renombra dentro de textos SVG: el id del filtro de `dropcap` sigue siendo `desgaste`.

## `social.typ` y `blockquotes.typ` (2 dic 2026)

Se fundieron donde corresponde y se borraron. `canvas` es `frame`; `quote-post`, `cita-canvas` y
`testimonial-post` son variantes de `social-quote`; `tip-card` es `tip`, `event-post` es `event`,
`versus-post` y `vs-badge` son `contrast`; el carrusel es `frame(pager:)`; `badge`, `headline`, `subhead` y
`footer` son los elementos `tag`, `headline`, `subhead` y `brand`; `blob` y `aura-bg` son de `superbg` y
`blob` de `resources/shapes`. Las citas en bloque (editorial, bar, card, hero, pull, lateral, avatar, hand,
poetry, callout, timeline, parallel y las piezas `mark`, `rule`, `attribution`, `frame`) son el módulo
`modules/blockquotes`, con `author`/`work`/`accent` y los roles del tema; `blockquote-definition` es
`showcase/definicion.typ`. Deprecados sin sustituto: `announce-post`, `stat-card` (con `stat` y `progress`) y
`poll-story` (una encuesta de story que, como imagen, no se puede votar).
El contenedor `hard` de `blockquotes.frame` se arregló: v1 lo colapsaba con `height: 100%`.

## `carrusel` (2 dic 2026)

Lo absorbió `frame`: el topbar y el contador son `pager:`, «Desliza →» es `next`, el numeral de fondo es el
elemento `numeral` y la marca del pie es `brand`. La lámina de «definición» es contenido libre sobre `plain`:
`showcase/definicion.typ`. El fondo continuo entre láminas es `repeat`, que espera a `topography`.
`src/carrusel.typ` se borró.

## `lamina` y el paginador (30 nov 2026)

No es un preset ni lleva nombre propio: `frame` ya
es la lámina (`#frame[…] #frame[…]` son dos). Lo que v1 hacía en `lamina` (`03 / 08`,
el `next` que no sale en la última y una barra segmentada) es el **paginador** de `frame`,
que por defecto es solo el contador `3 / 8` arriba a la derecha y el `next`. `style:` elige
cómo se ve (`fraction`, `padded`, `of`, `quiet`, `dot`, `line`, `bar`; catálogo en
`.labs/contadores/`) y un preset o una variante puede fijar el suyo con `default-pager:` del
scaffold, que el usuario sobrescribe. La barra segmentada ya no es lo normal porque decidía
el diseño de la pieza: `pager: false` por defecto, `pager: true` cuenta las láminas con paginador del
documento, `pager: (reset: true)` abre una serie nueva (la cuenta vuelve a 1 y el total es
el de esa serie) y `pager: (index:, total:)` es la cuenta manual. Global:
`frame.with(pager: true)`; local: `pager: false`. (No se llama `counter` porque choca
con la librería estándar.) Viaja como el elemento `pager`, que lee el scaffold, así que
ningún preset cambió; lo dibuja `core/pager.typ` sobre la página entera (`foreground`),
fuera de los márgenes. Una portada o una página sin `pager` no cuenta, y una lámina con índice
y total a mano tampoco entra en la serie. Límites: el paginador se **superpone**, y falta que un preset
pueda reservar su zona; los 15 estilos de v1 de `inscription`, que no pasan por el
scaffold, lo ignoran en silencio. `tests/pager.typ` y `tests/pager-reset.typ` lo cubren.

## Salvado de v1 (30 nov 2026)

`idiomas` → módulo `languages` (`lat`, `gr`, `he`, `translit`, `interlinear`; `orn`, los ornamentos de un carácter, pasó a `fleurones`); `formas` → `resources/shapes` (`bubble`, `ribbon`, `blob`); `curvas` se borró: era idéntica a `modules/topography` salvo el comentario de cabecera.

## 2.3 La API pública de recursos

`lib` exporta (30 nov 2026), con los nombres de v1: `fleurones`, `superbg` y `palettes`
(módulos, con su espacio de nombres), `curvas` (alias de `topography`; v1 la llamaba
así), `pairings` (con `names`, `get` y `resolve`, ahora en `modules/typography`),
`capitular`, `capitular-ornamentada` e `inicial-ornamentada`. `tests/modules/importa.typ`
lo comprueba. **Lo que sigue bloqueando §5.2** no es esto: un grep de los proyectos
(`Post`, `Kuyper`, `unotypst`, `grammata`, `CoverBook`) da `carteles.*` como lo más usado
(`suizo` 34, `liso` 25, `epigrafe` 13, `demostracion` 12, `rayar` 9, `hoja` 6…), es
decir, los presets de v1 con su firma de v1, y `theme` (`theme.define`, `theme(paleta:…)`,
de `modules/theme-v1`, que `lib` no exporta). Migrarlos **no es un cambio de nombre**: la sintaxis cambia (§1.8). Los
posicionales de v1 pasan a elementos en el cuerpo, `cuerpo-X`/`fuente-X`/`X-y` pasan
a propiedades del elemento, `fondo`/`tinta` a `paper`/`ink` del tema, y los nombres de
temas, formatos y variantes cambian de lengua. Cada llamada hay que reescribirla
con criterio, preset por preset; `rayar`, `hoja`, `lienzo-orlado`, `temas-orla`, `reticula` y
`cuerpo-al-ancho` no tienen equivalente todavía.

## La migración aditiva (5.1)

La migración fue aditiva, en la rama `feat-v2` (hoy `main`), sobre la etiqueta `v1-final`:

1. **Módulos** `validate`, `color` y `typography`, con sus pruebas.
2. **`superbg` y `fleurones`.** De 17 archivos de `superbg`, 14 eran idénticos; las
   diferencias de V2 son intencionadas: `presets.typ` se renombra `catalogo.typ`,
   `color.typ` delega el contraste en el módulo `color` (una sola implementación) y
   `pattern.typ` admite tamaños no enteros (arreglo de un fallo). `fleurones` lee sus
   familias de `typography`.
3. **`theme` y `tokens`** pasan a `modules/theme-v1/` con `git mv`; los diez archivos
   de v1 que los importaban se reapuntaron. 147 páginas de 15 ejemplos, idénticas
   antes y después.
4. **`core`, `plain`, `frame`, `elements`, `resources`.**
5. **Los 21 presets** de `src/presets/`.
6. **`lib.typ`** de V2 sustituye al de v1.
7. **Se borraron los duplicados de v1** que V2 cubre (`superbg`, `pliego`, `fleurones`
   y su json, `contrast`, `font-tokens`, `font-pairings`, `palettes`, `dropcaps` y los
   59 assets de `eb-initials`).
8. **`spec/` y este documento.** `Spec.MD` no se trae: lo normativo está en §1.

Quedan fuera, a propósito: `Spec.MD`, `spec/traduccion-walltypst.*` (el port está
hecho; es archivo), el harness de paridad contra v1 y `tests/harness/ref/` (copias de
v1 para medir píxeles).

## Prueba en `.labs/post/` (30 nov 2026)

**Prueba en `.labs/post/`** (local: `.labs/post/` es contenido del autor y no se versiona, ver `.labs/.gitignore`; el catálogo de contadores de `.labs/contadores/` sí) (`comun.typ` y `epistemica/carrusel.typ`, la parte 3 de «¿Tenemos
derecho a ser cristianos?»): `marco` pasa a `frame(preset: "plain", pager:, brand:)` y el
«Desliza →» a `#next`; sale `01/11 … 11/11` con `reset` en la portada. Lo que enseñó:
- el `next` y el `pager` del cuerpo se dibujaban dos veces (en el flujo y en la capa), y el
  desborde creaba páginas de más: el scaffold ahora oculta lo que el paginador tomó
  (`canvas(hide:)`), arreglado;
- `read-parts` **no ve** un elemento dentro de contenido con `#set` (hay que escribirlo antes);
- el paginador se superpone y no reserva su hueco: el port deja `v(116pt)` a mano (§2.1);
- `plain` solo acepta un margen único; la marca cae a `24u` bajo la caja del margen, así que
  con `margin: 0` queda fuera de la página;
- la primera versión del port usó la barra segmentada y rompía el diseño de la serie (que
  solo tenía un «n / total» discreto): la barra pasó a ser opcional. Queda una diferencia de
  unos píxeles: el contador va al margen del paginador (70u), no al de la página. Importan el

## La fase WallTypst: lo hecho (§6)

El port está hecho y V2 la absorbe. Vive en `src/presets/`, con sus ejemplos en `examples/walltypst/` (la paridad medida, variante por
variante, está en el historial de git: `.labs/Walltypst-Framed/README.md`). Es una fase previa a la
fusión: lo vendorizado y lo provisional está aislado y se funde después en módulos.
Hay **37 de los 47 presets** de WallTypst portados, con paridad medida en tres formatos
(apaisado, vertical y ultra ancho): `timepiece` (7 variantes), `anaglyph` (20),
`inscription` (5 nuevas, sobre las 15) y `tableau` (5). **36 de las 37 dan 0 píxeles**;
la excepción es `month` (1278 px, el 0,06 %: WallTypst pinta los números en `#000000`,
el rol `dark`, y V2 usa la `ink` del tema). Están registrados en `src/lib.typ` y viven en `src/presets/{timepiece,anaglyph,tableau}`; las 5 variantes nuevas de `inscription` en `src/presets/inscription/extended.typ`, que `lib` registra como `inscription` (20 variantes). Los nombres siguen siendo provisionales.

**Elementos nuevos ya decididos:** `calendar`, `clock`, `glyph` y `ruler`
(`spec/vocabulario.md`; con ellos son 30).

**Módulos que esta fase pide:**

| Pieza | Destino |
|---|---|
| curvas de nivel (`curvas.campo`/`ventana`) | módulo `topography` (curvas, ondas, flujo, órbitas): **hecho**, `src/modules/topography` |
| retícula (columnas × filas, zona segura, sangrado) | módulo `grid` (**hecho**, `src/modules/grid`); falta unirlo con `swiss` / `put` (§1.5, caso 7) |
| reloj (`_dial`, `_clock`, `_sky`) y calendario | módulos `clock` (esfera, cielo, fechas y `readout`) y `calendar` (`month`), **hechos**: reciben colores y fuentes como argumentos; el tema por día de la semana sigue en `timepiece` |
| pasadas de tinta, ajuste de texto, `azar`/`rango`/`choose` | `glitcher`, dentro del módulo `typography` (**hecho**: `typography/glitcher.typ`) |
| nombres de meses y días | módulo i18n (§5.3): **hecho** para meses y días (`src/modules/i18n`); falta el resto de nombres |
| `aspect` / `pick` (`{ apaisado, ultra, vertical }`) | el «lenguaje de valores» |
| ajuste multiplicativo ×0,95 | `fit-down` con `factor:`; toca `scaffold.typ` |
| grano de papel (capa `ruido`) | recurso `grain` |

## Destinos con `?` de la traducción

**Destinos con `?`** de la traducción original (16: `cadena`, `cumbre`, `tira`,
  `maestra`, `afirma`, `niega`, `centro`, `luto`…): ya están decididos en
  `spec/decisiones-traduccion.md`; queda como historia.
