# Resuelto

Lo que fue deuda y ya se cerró, con el porqué. Hermano de `DEUDA.md`, que solo guarda lo que falta.
Cuando algo de `DEUDA.md` se resuelve, se pasa aquí; la historia fina está en git.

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

La migración es aditiva, en la rama `feat-v2`, sobre la etiqueta `v1-final`:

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
