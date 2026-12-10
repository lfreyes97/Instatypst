# Deuda

Rama `main`. Solo lo que falta; lo resuelto va a `RESUELTO.md` y el contrato está en `spec/contrato.md` (restaurado el 9 dic 2026).

## Por cerrar
- Subir los commits.
- Manual de v2 (`docs/manual.typ`): hecho a mano. La referencia de presets (elementos, opciones, formato por defecto) está copiada de las cabeceras: si un preset cambia, hay que tocarla. La idea era generarla con Weft, que hoy indexa código Typst pero no extrae la API; una extracción con expresiones regulares no sirvió (las cabeceras y `known:` no siguen una forma única).
- `lc` (¿basta el renombrado antes de redistribuir?) y la nota de crédito de IM Fell (`fleurones.credito`): solo importan si se redistribuye.

## Por traducir de v1
- `blockquotes`: `parallel` es de `languages` o de `blockquotes` (usa `gr` y `he`); `callout` en `variant: "warn"` trae un amarillo fijo. La propuesta (`spec/propuesta-quotation-anaglyph.md` §1.7) saca del módulo `callout` (a `tip` o a un recurso), `timeline` (al preset), `parallel` (a `languages`) y `grid`, y convierte `mark`, `rule` y `attribution` en los recursos `quote-mark`, `rubric` y `credit`: sin hacer.
- `showcase/definicion.typ`: si se repite, promoverla a variante de `plain` o a preset (la pronunciación y el origen no tienen elemento con nombre).

## Presets
- `quotation`: la opción `size`/`min-size` (el cuerpo de la cita desde fuera) no está; las variantes de WallTypst (`verse-block`, también en `display-type`) se achican pero no dejan la marca `overflow`; si hay varias fuentes de cita (`quote` y `main`), gana la primera y las demás no se dibujan; `illuminated` mide mal la capitular y la cita larga pisa la firma.
- `social-quote`: `editorial` y `minimal` se quedaron (dibujan la tarjeta y `verified`); su `chalkboard` y su `aura` conviven con las de `quotation`.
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
- Ayudantes de v1 fuera del scaffold: `work-area` (`resources/motifs/_work-area.typ`), `_text-flow`, `_obstacles`.
- Dos `swiss`: elegir fuente de verdad.
- Escala `k` frente a `u`: las variantes geométricas y atmosféricas de `quotation` (v1) y `social-quote` usan la de retrato de v1, `mín(an/1080, al/1350)`, que en cuadrado y apaisado no es `u` (decidido mantenerla: sus composiciones están medidas en retrato). WallTypst (`k` = 1,08 u) ya está escrita sobre `u` en `quotation` y `display-type`; `timepiece` y `tableau` siguen con `calc.min(…) / 1000`.
- Variantes sin convención común: `quotation` y `display-type` usan el descriptor `(theme:, fonts:, artboard:, known:, rules:)`; `plain` (reglas), `mosaic` (datos), `leaves` (funciones), `social-quote` (`d => contenido`), `timepiece` y `tableau` (cadena de `if`) no. Pasar la parte genérica a `plain/` (`variant-preset`).
- Orlas: colores internos no cambiables con `theme:`.
- `frame` rechaza lo desconocido (¿descartar?); `theme`/`accent`/`brand` no llegan al preset si valen `auto`/`none`; `main` con contenido suelto dibuja en otro párrafo.
- Errores que el contrato no permite: «no cabe» en `leaves` y en `social-quote` (`main.min-size`). `quotation` ya no falla (marca `overflow`, ver `spec/contrato.md`).

## Falta lo que el contrato describe
- Recursos, sin tabla de nombres: `wear`, `texture`, `grid`, `image`, `veil`, `dimension`, `marks`, `title-block`, `border`, `symbol`, `vignette`, `parchment`, `rubric`, `dropcap`, `chain`, `curves`, `rings`, `decoration`, `diagram`, `shadow`, `medallion`, `initials`, `photo`, `quote-mark`.
- `hero-glyph`; preset por `show` y `#put`; `quote`/`list` estilizados; escalones de tamaño; `ramp-theme(seed)`.
- Catálogo evaluable (`src/catalog.typ`); roles extra de los temas en inglés; rol de fuente `smallcaps`; parejas de `fonts` en los presets.
- `verificar` y cobertura de los casos 6, 7 y 8; `scripts/capas.py` para las reglas de capas.

## Nombres
- «Dato fuerte» sin nombre.
- El registro de colores (`modules/color/color-tokens.typ`: `mandarina`, `ámbar`, `índigo`, `grafito`…) es público (`accent: "mandarina"`) y está en español. Decidir si se traduce (y el español pasa a `i18n`) o se trata como nombres propios.
- `showcase/` tiene API en español (`articulo(titulo:, categoria:, autor:, fecha:)`, `primer-parrafo(alto:)`, `definicion(termino:, pronunciacion:, origen:)`, carpetas y archivos `articulo/`, `definicion.typ`, `ejemplo-*.typ`). No es API del paquete; renombrarla toca `demo.typ`, `demo/muestras.json` (`"id": "definicion"`) y el manual. Lo interno ya está en inglés.
- Los ids SVG de `dropcaps` (`desgaste`, `calado`) siguen en español: van incrustados en la salida y renombrarlos cambia los SVG de `folio` y de `quotation` "illuminated".
- Mensajes de error en español en `modules/typography/typography.typ` y `effects.typ` (cambios del usuario sin commitear cuando se tradujo el resto). Los nombres de prueba `tests/modules/importa.typ` y `efectos.typ`, por lo mismo.
- `i18n`: los alias de `timepiece` y `tableau` (`almanaque`, `cuadro`) son tan provisionales como los nombres; las propiedades de elemento traducidas son las comunes (`tamano`, `fuente`, `peso`…), no todas; las claves de `fonts:` como diccionario (`display`, `body`…) no se traducen. Un idioma nuevo es una entrada en `names` (y su `es.typ`).

## WallTypst
- `grid` con `swiss`/`put`; `aspect`/`pick`; `fit-down` con `factor:`; recurso `grain`; `measure` y `max-width`.
- Esperan a `topography`: `cartel-ondas`, `marea`, `cartografia` (y `velo`). `folio` y `bauhaus` de WallTypst: ¿variantes o se descartan? Libro: lo sustituye `book-poster` (`.labs/book-poster/`).
- Lo que `timepiece` y `tableau` hacen distinto del resto (en `display-type` y `quotation` ya resuelto): el formato `(1920, 1080)` como tupla (ya existe `desktop`); escala `k` propia; roles extra `tint-a` (en `display-type` son `accent-2`…), `deep`, `wine`; familias sueltas con `default-fonts: none` (el scaffold ya acepta un diccionario de roles).
- `seed` también como semilla de color (los «3 juegos» de WallTypst): espera a `ramp-theme(seed)`. Nombres provisionales de `timepiece` y `tableau`. `month` difiere 1278 px.
- `display-type`: `twin-initial*` cambió al pintar las pasadas con `effects.layers` (la copia en contorno, en otra cara, se centra; antes se apoyaba abajo): 38 000–57 000 px de 3,7 M. Los ejemplos de `examples/walltypst/` ya no tienen paridad de 0 px con WallTypst en esas cuatro láminas y en los contornos (unión redonda, < 100 px).

## Migración
- `tests/harness/` (paridad con v1, no se ejecuta) y su `manifest.toml` siguen nombrando `inscription` y las variantes viejas.
- Proyectos sobre v1 (`Post`, `Kuyper`, `unotypst`, `presets`, `grammata`, `CoverBook`): migrar sintaxis; sin equivalente `rayar`, `hoja`, `lienzo-orlado`, `temas-orla`, `reticula`, `cuerpo-al-ancho`, `theme`.
- scripts que usan v1 (`new-template.py`, `catalog.py`, `exhaustive-v1.py`), `examples-v1/` y `docs/catalogo.typ`, `docs/funciones.typ` describen v1. La capa española (`src/modules/i18n/es.typ`) acepta los nombres de v1 de presets, formatos, temas, parejas, variantes, orlas y cadenas, pero no la sintaxis de v1.
- Antes de borrar `laboratorios`: fijar `09e5fff` (aquí `3b3e03c`) con una etiqueta; `Instatypst-rework` tiene `preset-swiss/` sin versionar.

## `tableboard`
- Los roles propios de la hoja (`edge`, `title`, `code`, `code-guide`, `link`) no se derivan: si el tema cambia el papel, hay que cambiarlos a mano.
- `fluid` cuenta como varias páginas para el paginador de `frame`; no se ha comprobado `pager:` con él.

## Tipografía
- Licencias: carpetas de `Fonts/` sin archivo de licencia (`scripts/audit-fonts.py` las lista). `Fonts/Orments/Orments.otf` (usada por `fleurones`) no trae ningún aviso de autoría ni de licencia dentro del archivo: averiguar de dónde viene. Los 12 archivos de Liga SFMono Nerd Font (derivados de SF Mono de Apple, no libres) se quitaron del árbol, y también se purgaron del historial (se reescribió y se publicó a la fuerza el 7 dic 2026); GitHub puede conservar los commits viejos por su hash hasta que su soporte los limpie.
- Transliteración del hebreo al latín (SBL): no está; el griego sí (`translit-gr`). La convención de la iota suscrita y los casos raros (ρρ interno, diéresis) no se probaron contra el SBL Handbook.
- `audit-fonts.py --render` no ha cazado todavía ninguna fuente que falle (todas dan la misma imagen con griego precompuesto y combinante): no se probó contra una fuente con las marcas mal colocadas.
- El `display` de las parejas, salvo `scholarly` y `scholarly-sans`, no cubre griego ni hebreo (lo fija cada estilo y no usa la lista).
- Las características OpenType y los cortes se miden y se piden por estilo (`numbers`, `figures`, `caps`, `features`, `style`; `style-support` avisa de lo que falta), pero no hay valores por defecto por rol de una pareja: una pareja no puede decir «el body lleva números de estilo antiguo». Falta decidir dónde vive (la pareja da claves de token; añadir un diccionario aparte rompe `resolve-fonts`). Los presets del paquete tampoco piden características todavía.
- `Fonts/Libertinus_Serif/` (2,9 MB) es casi redundante con la embebida en Typst (solo añade SemiBold); decisión pendiente. Sus características se midieron de la copia de `Fonts/`, no de la embebida.
- `font-faces.typ` se regenera con `scripts/measure-fonts.py` al cambiar `Fonts/` o `font-tokens.typ`; `audit-fonts.py` avisa si queda desfasado. Con un eje `slnt` (Google Sans Flex) Typst no lo cuenta como cursiva: el token solo declara `normal`.
- El código de lengua (`lang`) lo fija el usuario; los presets aún fijan `lang: "es"` cada uno por su cuenta.
