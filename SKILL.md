---
name: instatypst
description: Crear láminas para Instagram y pantallas (posts, carruseles, citas, carteles, portadas de capítulo, pasajes, anuncios) con el paquete Typst Instatypst v2. Usar siempre que el usuario pida una imagen o pieza para Instagram, una cita sobre fondo de color, un cartel tipográfico, un carrusel, una capitular, un bloque de citas o trabaje con archivos .typ de este repo, aunque no nombre el paquete.
---

# Instatypst v2: hacer piezas con el paquete

Esta skill es para **usar** el paquete, no para desarrollar `src/`. El contenido es en español; no lo cambies salvo que se pida.

La v2 rompió la API de v1. No escribas `carteles.liso`, `quote-post`, `announce-post`, `pasaje(...)` ni `lamina()`: usa `frame` o su atajo (`swiss`, `plain`, …) con `artboard:`. Lo que hay en `examples-v1/` es referencia histórica y no compila. El núcleo está en inglés; el español es una capa de alias (§2).

## 1 · Formato (decidir esto primero)

`artboard:` admite un nombre de `formats`, un par `(ancho, alto)` en px o `auto` (= `portrait`).

| Destino | `artboard:` | px |
|---|---|---|
| Post de feed (el habitual) | `portrait` (por defecto) | 1080×1350 (4:5) |
| Post cuadrado | `square` / `instagram` | 1080×1080 |
| Stories / Reels | `story` | 1080×1920 (9:16). No se puede subir al feed |
| Banner / X | `twitter` | 1600×900 |
| LinkedIn | `linkedin` | 1200×1200 |
| Pantalla de escritorio (fondos de WallTypst) | `desktop` | 1920×1080 |

Si el usuario no dice el destino, asume `portrait`.

La unidad `u` es el lado corto dividido entre 1080. En la API, un **número** son unidades `u` (`margin: 96` escala con la lámina); una **longitud** de Typst es absoluta (`margin: 96pt`). En `square` y `story`, `u` vale 1pt.

## 2 · La pieza mínima

```typst
#import "/src/lib.typ": *

#swiss(artboard: "portrait")[
  #tag[DEL ENSAYO]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]
```

`frame(preset:, variant:, artboard:, theme:, accent:, brand:, pager:, ..opciones)[…]` es la entrada. Cada preset se exporta también como función con el preset ya fijo: `#swiss(...)` equivale a `#frame(preset: "swiss", ...)`. Hay 27 presets. Cada `frame` produce una página: cuatro llamadas dan un PDF de cuatro páginas.

`variant:` elige una opción dentro del preset (`plain` → `post`, `quotation` → `mourning`, `social-quote` → `classic`…). Si el preset no la tiene, falla con la lista. Un nombre de elemento mal escrito (`autor:` por `author:`) falla con una sugerencia.

**En español.** El núcleo está en inglés; `src/modules/i18n/es.typ` da los mismos presets, elementos y opciones con sus nombres en español (y los de v1), y acepta también los ingleses:

```typst
#import "/src/modules/i18n/es.typ": *

#suizo(formato: "cuadrado", tema: "noche", autor: [B. B. Warfield])[
  #etiqueta[DEL ENSAYO]
  #principal[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]
```

`marco` es `frame`; `variante:`, `tema: (fondo:, tinta:)`, `orla:`, `cadena:` y `paginador: (estilo:, indice:, total:)` se traducen. Un nombre español desconocido falla con la lista de alias. Desde el paquete (`@local/instatypst`), lo mismo está en `es` (`es.suizo`, `es.etiqueta`…). La tabla completa: `src/modules/i18n/i18n.typ` (`names.es`).

## Crear un preset propio (fuera del repo)

`frame(preset:)` acepta un descriptor `(name:, make:, variants:)` o una función `make(body, artboard:, theme:, ..opciones)`. `build` (exportado por el paquete) trae `scaffold`, `canvas`, `read-parts`, `fit-down`, `fit-width`, `resolve-artboard`, `pager-layer`, `sheet`, `embed`, `blocks`, `dropcap`: lo mismo con lo que están hechos los presets internos. Ejemplo mínimo: `tests/external.typ`; `presets` (descriptores por nombre) y `build.extend(presets.swiss, name:, variants:)` añaden variantes propias a un preset del paquete sin tocarlo. Guía: `docs/manual.typ`, «Crear tu propio preset».

## 3 · Qué quiero hacer → qué preset

| Quiero… | Usa |
|---|---|
| Lámina base sobre color liso | `plain` (variante `post`) |
| Frase jerárquica: etiqueta, texto y cierre | `swiss`, `bauhaus`, `tiles`, `mosaic` |
| Cita o epígrafe (la cita es la lámina) | `quotation` (`#quote[…]`, `#main`, `#verse` o `#epigraph`; 32 variantes), `bordered-quote`, `social-quote` |
| Cita sobre imagen | `bands` |
| Anuncio con fecha y llamada a la acción | `event`, `tip`, `obituary` |
| Pasaje bíblico | `passage` (referencia en `headline`, versión en `tag`, `vs` y `ch`; `dir: rtl` para hebreo, con `lang: "he"`) |
| Demostración o contraste de dos textos | `proof`, `contrast` |
| Página de libro, plano, glosa | `folio`, `blueprint` |
| Línea de tiempo | `timeline` |
| Pregunta con pista, portada de capítulo | `bordered-question`, `bordered-chapter` |
| Cuerpo con notas, pivote o peldaños | `hinge`, `stairs`, `leaves` |
| Calendario o reloj | `timepiece` |
| La tipografía es la imagen / composición protagonista | `display-type` (`effect:` admite un efecto de `typography.effects`), `tableau` |
| Hoja de papel fotografiada sobre una mesa de madera (`page`, `cover`, o `fluid` si el texto fluye por varias láminas) | `tableboard` |

Antes de escribir una lámina a mano, **copia un ejemplo de `demo/muestras.json`**: hay una muestra mínima por preset y variante con su código y su tamaño. La referencia completa (elementos, opciones, formato por defecto y variantes) está en `docs/manual.typ`, capítulo «Presets».

## 4 · Elementos

El contenido se escribe en elementos con nombre; el preset decide cómo se ven. Los comunes:

| Elemento | Para qué |
|---|---|
| `tag` | Línea breve de apertura: de qué trata la pieza |
| `headline`, `subhead` | Encabezado y bajada |
| `main`, `prose` | El texto principal; el desarrollo corrido |
| `conclusion`, `coda` | Lo que cierra o remata |
| `quote`, `epigraph`, `verse` | Cita (la de Typst), cita de apertura, verso |
| `author`, `work`, `years`, `occupation` | Atribución, procedencia, años y qué es el autor |
| `numeral`, `date`, `call` | Número destacado, fecha y llamada a la acción |
| `brand`, `footer` | Quién emite y qué va al pie |

Un elemento también puede pasarse como argumento: `#swiss(author: [B. B. Warfield])[#main[…]]`. Si aparece en las dos formas, gana el del cuerpo. Cada preset reconoce solo un subconjunto; lo que no reconoce se dibuja con el cuerpo del elemento, sin estilos. Hay elementos propios de un preset (`hint`, `gloss`, `pivot`, `handle`, `calendar`, `clock`, `glyph`, `ruler`, `vs`, `ch`): el vocabulario completo está en `spec/vocabulario.md`.

## 5 · Compilar

Fuera del repo, con un `env.sh` que fije fuentes y raíz:

```sh
source env.sh        # TYPST_ROOT y TYPST_FONT_PATHS=…/Instatypst/Fonts
typst compile pieza.typ pieza.png --ppi 72
```

Dentro del repo: `#import "../src/lib.typ": *` y `typst compile --root . --font-path Fonts pieza.typ`. Con Nix (`nix develop` o `direnv allow`) no hace falta ningún flag.

- **Para Instagram, `--ppi 72`**: un lienzo de 1080pt sale a 1080px. No uses 144 salvo que se pida el doble de resolución.
- **Varias páginas**: usa `"salida/nombre-{p}.png"`. Con una sola ruta, Typst falla con `cannot export multiple images without a page number template`.
- **Ese mismo error en una pieza de una sola página significa desbordamiento**: el contenido pasó a una 2.ª página. Baja el tamaño o los márgenes. Tras el error, el PNG anterior sigue en disco sin cambios.
- Las láminas pesadas (SVG por capas) tardan minutos: lánzalas en segundo plano.
- Para mostrar una pieza **dentro de otro documento**, no la renderices aparte: `#embed(k, swiss(...))` (`src/core/sheet.typ`) la escala y la recorta como bloque.
- No commitees renders: `*.pdf`, `out/` y `salida/` están en `.gitignore`; los `.png` sueltos **no**, así que limpia los temporales.

Para ver el resultado, **abre la imagen**; compilar sin errores no garantiza que se vea bien.

## 6 · Color y contraste

Un *tema* tiene cinco roles: `paper` (fondo), `ink` (texto), `quiet` (secundario), `accent` (destacado) y `guide` (guías). Si faltan `quiet` o `guide`, se derivan de `paper` e `ink` (62 % y 12 %). `theme:` acepta un nombre (`swiss`, `sheet`, `night`) o un diccionario parcial; los roles no dados conservan los del preset. `accent:` cambia solo ese rol.

```typst
#swiss(theme: "night", accent: "tw4-blue-500")[...]
#swiss(theme: (paper: rgb("#f3ece2"), accent: rgb("#c8102e")))[...]
```

Los colores aceptan un valor de Typst, una clave del registro (`mandarina`) o una referencia al catálogo: `tw4-blue-500`, `rx-tomato-9-dark`, `oc-grape-5` (prefijo-familia-paso[-variante]). El separador `/` de v1 ya no vale. `theme:` reasignado después de importar se ignoraba en v1; aquí pásalo siempre en la llamada.

Contraste: `contrast(a, b)`, `is-aa` (≥ 4.5:1), `is-aaa` (≥ 7:1), `readable-on(fondo, white, black)` y `auto-pair(fondo)` viven en `src/modules/color/palettes/contrast.typ`; `wcag` y `lc` en `color-math.typ` (`lc` es luminosidad perceptual, solo pantallas). Importa desde el módulo, no desde `lib.typ`. Con fuentes finas sobre fondo oscuro, sube `weight` a 500.

## 7 · Fuentes

`fonts:` acepta el nombre de una pareja o un diccionario de roles (`display`, `body`, `mono`, `hand`, `annotation`):

```typst
#swiss(fonts: "editorial-classic")[...]
#swiss(fonts: (display: "Bebas Neue", body: "Inter"))[...]
```

Parejas: `swiss`, `editorial-classic`, `editorial-expressive`, `modern-geometric`, `brutalist`, `warm-script`, `revival-vintage`, `versatile-sans`, `editorial-reading`, `scholarly`. Un nombre que no figure se toma como familia de Typst.

**Cortes y características:** un estilo admite `style`, `numbers` (`oldstyle`), `figures` (`tabular`), `ligatures`, `caps` (`small`) y `features` (etiquetas OpenType). Typst no avisa si la fuente no tiene el peso, la cursiva o la característica: `typography.style-support(estilo, fonts)` y `typography.support(token, …)` lo dicen, con datos de `font-faces.typ` (`scripts/measure-fonts.py`).

**Griego y hebreo:** las parejas dan los roles `greek` y `hebrew` (si faltan, valen `body`); el scaffold fija la lista `body, greek, hebrew` y Typst usa, glifo a glifo, la primera fuente que lo tiene, así que el texto con griego o hebreo sale con la fuente correcta sin `gr()` ni `he()` (que siguen haciendo falta para `lang` y `dir: rtl`). Todas las parejas cubren griego politónico y hebreo con cantilación en el texto; el `display` solo en `scholarly` y `scholarly-sans`. En `languages`: `he-strip`, `gr-plain`, `gr-monotonic`, `gr-upper`, `gr-sigma`, `translit-gr` y `he-block`; el griego usa `lang: "el"`, que sí separa el politónico por sílabas. `scripts/audit-fonts.py --tabla --render` imprime el soporte medido.

- El paquete no trae fuentes: están en `Fonts/` y las apunta `TYPST_FONT_PATHS`. Comprueba los nombres con `typst fonts`: los visibles difieren de los de archivo (`"EB Garamond 12"`, `"IM FELL English"`).
- La mono de todas las parejas es AdwaitaMono Nerd Font (en `Fonts/`); una pareja cuyo rol no esté instalado cae a otra fuente sin avisar, así que revisa el render.

## 8 · Series y paginador

Varias láminas seguidas forman una serie. `pager:` dibuja `3 / 8` y, salvo en la última, el `next` («Desliza →»):

```typst
#swiss(artboard: "square", pager: (index: 3, total: 8))[
  #main[Tercera de ocho]
  #next[Desliza →]
]
```

`pager: true` cuenta solo las láminas del documento que declaran `pager`. `style:` elige el formato: `fraction`, `padded`, `of`, `quiet`, `dot`, `line`, `bar`. `reset: true` abre una serie nueva. Para aplicarlo a todo: `#let lamina = frame.with(pager: true)`.

## 9 · Reglas del oficio

- **Una idea visual por lámina.** En carruseles, firma solo en portada y cierre; contador en las interiores.
- Texto largo: mejor un párrafo más pequeño que partirlo. Si no cabe, baja el tamaño en pasos de 2pt.
- Márgenes de ~84 a 96pt en feed; las Stories reservan ~220pt arriba y abajo para la interfaz de Instagram.
- Revisa siempre el render: una fuente mal resuelta o un `theme:` ignorado no dan error.

## 10 · Fuera de `frame`

Módulos independientes, con su propia API:

- `blockquotes` — doce estilos de cita de ancho completo (`editorial`, `bar`, `card`, `hero`, `pull`, `lateral`, `avatar`, `hand`, `poetry`, `callout`, `timeline`, `parallel`; `grid` para varias tarjetas; el contenedor es `panel`). Para que la cita sea la lámina, `quotation` (variantes `editorial`, `card`, `pull-quote`…).
- `languages` — `lat`, `gr`, `he`, `translit`, `interlinear`.
- `dropcap` (y `ornate-dropcap`, `ornate-initial`) y `fleurones` (`border`, `band`, `ornament`, `rosette`; conserva `fleurones.credit` al publicar).
- `superbg` — fondos por nombre, constructores `bg-*` y capas; `topography` — `field`, `window`, `panorama`; `calendar.month`, `clock.dial`, `clock.sky`, `clock.readout`.
- `color` (temas, paletas, `anchored-ramp`) y `typography` (parejas, `glitcher`, ajuste de texto; `typography.effects`, efectos de texto en ocho familias: rellenos, copias, contornos, recortes, superposiciones, letras, recetas). `i18n`: meses y días, y la tabla de nombres en español (`i18n.translate("es", "presets", "suizo")`).

## 11 · Si vienes de v1

| Antes | Ahora |
|---|---|
| `carteles.liso(...)` | `plain` o `swiss` + `theme:` |
| `quote-post`, `quote-social` | `social-quote`, `quotation`, `bordered-quote` |
| `announce-post` | `event` |
| `pasaje("Salmo 23", version: …)[…]` | `passage` con `headline`, `tag`, `vs`, `ch` |
| `formato: (1080, 1350)` | `artboard: "portrait"` |
| `lamina(...)` + su contador | `frame(...)` + `pager:` |
| `theme.define(...)`, `palette:` | `theme:` con roles `paper`/`ink`/`quiet`/`accent`/`guide` |
| `capitular(...)` | `dropcap` |
| `scripts/new-template.py` | Sigue generando v1: no lo uses todavía |

## 12 · Referencias (leer antes de trabajos grandes)

- `docs/manual.typ` / `docs/manual.pdf`: manual de la v2, ejemplos evaluados al compilar.
- `demo.typ` + `demo/muestras.json`: catálogo visual y muestras mínimas por preset y variante.
- `src/lib.typ`: tabla autoritativa de presets y exports públicos.
- `spec/vocabulario.md`: todos los elementos y su historial.
- `README.md`: instalación como paquete local y fuentes.
- `DEUDA.md`: lo que aún no está (`repeat`, recursos `initials`/`rubric`/`quote-mark`/`grain`/`medallion`, …).
