# Deuda

Rama `feat-v2`. Solo lo que falta; lo resuelto va a `RESUELTO.md` y el contrato está en `spec/contrato.md`.

## Para llegar a `main`
- README y CHANGELOG mínimos, versión `0.2.0`, subir los commits.
- Manual de v2 (`docs/manual.typ`): hecho a mano. La referencia de presets (elementos, opciones, formato por defecto) está copiada de las cabeceras: si un preset cambia, hay que tocarla. La idea era generarla con Weft, que hoy indexa código Typst pero no extrae la API; una extracción con expresiones regulares no sirvió (las cabeceras y `known:` no siguen una forma única). El demo (`demo.typ` + `demo/muestras.json`) está hecho.
- `lc` (¿basta el renombrado antes de redistribuir?) y la nota de crédito de IM Fell (`fleurones.credito`).

## Por traducir de v1
- `articulo` y `mesa`: ya movidos a `showcase/` (ejemplos de lo que se hace fuera de `#frame[]`). Falta reescribir sus `#import` contra la API pública (`make-theme` y `fondo-editorial` se quedan en `showcase/articulo/`; `mesa` aún importa `carteles/_temas.typ`).
- Recursos que `social.typ` y `blockquotes.typ` dejaron sin destino: `initials` (el avatar, hoy local a `blockquotes.avatar`), `rubric` (`divider` y `bq-rule`, hoy `blockquotes.rule`) y `quote-mark` (`bq-mark`, hoy `blockquotes.mark`). `gradient-bg` y `bg` no se portaron: un fondo liso o en degradado es el tema o `superbg`.
- `blockquotes`: `parallel` es de `languages` o de `blockquotes` (usa `gr` y `he`); `callout` en `variant: "warn"` trae un amarillo fijo.
- `showcase/definicion.typ` (la lámina de «definición» de `carrusel`): ver cómo se comporta; si se repite, promoverla a variante de `plain` o a preset (la pronunciación y el origen no tienen elemento con nombre).
- Solo en `09e5fff`: `lamina`, `marca`, `estilo`, `consejo`, `evento`, `contraste`, `firmas`. `marca` es un recurso (`brand`).
- Borrable (ya traducido): `carteles.typ`, `carteles/` (salvo `_temas.typ`), `escalera`, `esquela`, `folio`, `gozne`, `linea-tiempo`, `orlas`, `plano`.

## Presets
- `inscription` → `quotation`: un solo preset sobre `plain`; hoy `extended.typ` importa `inscription.typ` y los 15 estilos usan código de v1 (`_legado/`).
- `proof`: rediseño (`versus` es un préstamo; `cuerpo-lectura` y `signo` sin destino).
- `repeat` (continuidad del fondo): espera a `topography`.
- Casos de v1: `blueprint` (dos sin apagar recursos), `obituary` (`papel:`), `contrast` (ítem «neutro», medallón `→`).
- Paginador: se superpone y un preset no puede reservar su zona; `plain` solo admite un margen; `read-parts` no ve elementos dentro de `#set`.
- `mosaic`: el scaffold debería aceptar qué rol es el papel. `tiles`: marca en negro fijo.
- `social-quote`: sin `author` dibuja avatar y filete; renombrar `border`→`edge` y sus roles propios.
- `hinge`: exportar `callout(n)`. `timeline`/`contrast`/`stairs`: `#main(size:)` vacío para llevar el tamaño (usar `list-size:`, `quote-font:`).

## Arquitectura
- `core/parts`: `read-parts` descarta los espacios del contenido suelto (`loose`), así que el texto de corrido con elementos en medio se pega («malos,²sino»). `passage` lo evita leyendo `ctx.body`; arreglarlo en el núcleo cambiaría otros presets.
- `core/parts`: `_flatten` copiado en cinco presets; partir el cuerpo por líneas (`folio`, `event`); elementos múltiples (`many: ("versus",)`).
- Ayudantes de v1 fuera del scaffold: `area-trabajo`, `encajar`, `ajustar-alto`, `_texto`, `_huecos`.
- `theme-v1`: retirar cuando `dropcaps` use `color`. Dos `swiss`: elegir fuente de verdad.
- Escala `k` frente a `u` (cuadrado y apaisado). Un solo formato por nombre en `core/artboard`.
- Variantes sin convención común (`plain` reglas, `mosaic` datos, `leaves` funciones, `inscription` v1).
- Orlas: colores internos no cambiables con `theme:`.
- `frame` rechaza lo desconocido (¿descartar?); `theme`/`accent`/`brand` no llegan al preset si valen `auto`/`none`; `main` con contenido suelto dibuja en otro párrafo.
- Errores que el contrato no permite: `inscription` sin cita, «no cabe» en `leaves` e `inscription`.

## Falta lo que el contrato describe
- Recursos, sin tabla de nombres: `wear`, `texture`, `grid`, `image`, `veil`, `dimension`, `marks`, `title-block`, `border`, `symbol`, `vignette`, `parchment`, `rubric`, `dropcap`, `chain`, `curves`, `rings`, `decoration`, `diagram`, `shadow`, `medallion`, `initials`, `photo`, `quote-mark`.
- `hero-glyph`; preset por `show` y `#put`; `quote`/`list` estilizados; escalones de tamaño; `ramp-theme(seed)`.
- Catálogo evaluable (`src/catalog.typ`); roles extra de los temas en inglés; rol de fuente `smallcaps`; parejas de `fonts` en los presets.
- `verificar` y cobertura de los casos 6, 7 y 8; `scripts/capas.py` para las reglas de capas.

## Nombres
- La traducción es el español sobre un núcleo en inglés. Hechos: formatos, temas, parejas tipográficas, variantes de `inscription`, orlas y `fleurones`, `dropcap*`, `topography`, `superbg` (funciones, parámetros, tipos de capa y presets), `random`/`random-between`, `layout-grid`, y las claves de aspecto (`landscape`, `ultrawide`). Lo que falta: la tabla de alias en `i18n` que permita escribir los nombres en español (los viejos dan error), y lo que sigue interno en español a propósito: los roles de color de v1 en `carteles/_temas.typ` y en las variantes de `inscription` (`fondo`, `tinta`, `acento`, `hondo`…), los colores internos de las orlas (`malla`, `franja`, `orn`, `fil`), los modos de `fleurones.rosette` (`espejo`, `giro`) y las claves internas de `topography` (`tipo`, `semilla`, `grosor`…).
- Variantes de `inscription` y valores de `fleurones` y orlas en español; `brand` (¿elemento o recurso?); `title-role`/`role`; `date`/`dates`; «dato fuerte» sin nombre; `superbg` con «preset» en funciones.
- Se resuelve con i18n: el español como tabla encima del núcleo (`suizo`→`swiss`…), también para migrar proyectos. Falta, salvo meses y días.

## WallTypst
- `grid` con `swiss`/`put`; `aspect`/`pick`; `fit-down` con `factor:`; recurso `grain`; `measure` y `max-width`.
- Esperan a `topography`: `cartel-ondas`, `marea`, `cartografia` (y `velo`). `folio` y `bauhaus` de WallTypst: ¿variantes o se descartan? Libro: lo sustituye `book-poster` (`.labs/book-poster/`).
- Lo que `timepiece`, `anaglyph`, `tableau` y las variantes nuevas de `inscription` hacen distinto del resto: formato apaisado como tupla `(1920, 1080)` (falta un nombre en `formats`); escala `k` (lado corto / 1000) y no `u`; un tema propio por variante, con roles extra (`tint-a/b/c`, `deep`, `wine`) fuera de los cinco; fuentes como familias sueltas (`"Bodoni Moda"`, `"DM Serif Display"`…) con `default-fonts: none`, así que `fonts:` y las parejas no las ven. Nombres en español que traen sus imports: `reticula` (`grid`), el alias `curvas` (`topography`), `capitular*`, `azar`/`rango` (`glitcher`).
- `seed` también como semilla de color. Nombres provisionales de `timepiece`, `anaglyph`, `tableau`. ¿`anaglyph` con pairings? Unificar de dónde sale la cita (`#main`, `#verse`, `#epigraph`). `month` difiere 1278 px.

## Migración
- Proyectos sobre v1 (`Post`, `Kuyper`, `unotypst`, `presets`, `grammata`, `CoverBook`): migrar sintaxis; sin equivalente `rayar`, `hoja`, `lienzo-orlado`, `temas-orla`, `reticula`, `cuerpo-al-ancho`, `theme`.
- `ornamentos/` (¿`tools/`?), scripts que usan v1, `examples-v1/`, `docs/`, `mcp/server.py`, `README.md` y `SKILL.md` describen v1.
- Antes de borrar `laboratorios`: fijar `09e5fff` con una etiqueta; `Instatypst-rework` tiene `preset-swiss/` sin versionar.
