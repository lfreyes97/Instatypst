# Propuesta: `quotation` (en lugar de `inscription`) y replanteo de `anaglyph`

Estado: **implementada** (fase 2, 9 dic 2026; las decisiones y lo que cambió, en §6). La fase 1 fue esta propuesta. Cada nombre lleva sus alternativas
descartadas; lo que necesita el visto bueno del autor está en §4 (preguntas) y §5 (decisiones).

Lo que leí: `DEUDA.md`, `RESUELTO.md`, `spec/vocabulario.md`, `SKILL.md`, `src/presets/inscription/**`,
`src/presets/anaglyph/anaglyph.typ`, `src/presets/social-quote/**`, `src/modules/blockquotes/`,
`src/modules/typography/{effects,glitcher,fonts,font-pairings}.typ`, `src/modules/i18n/`, `src/plain/scaffold.typ`,
`src/core/{artboard,blocks}.typ`, `tests/inscription/`, `tests/i18n-es.typ`, `tests/walltypst-registry.typ`,
`examples/walltypst/`.

**`spec/contrato.md` no existe.** `DEUDA.md` (línea 3) lo cita, pero no está en el árbol ni en el historial.
El contrato vive en §1 del `DEUDA.md` anterior a `3355efb` (`git show 3355efb^:DEUDA.md`). Las reglas que uso
aquí salen de ahí:

- §1.2, criterios de nombre: nombra la función; se entiende sin traducir; un nombre, una cosa; no choca con lo
  que ya existe; no se crea un nombre si ya hay uno que dice lo mismo.
- §1.4: nada es obligatorio; **el único error es el de sintaxis**; un argumento que no es elemento ni opción
  del preset es un error.
- §1.5.2: un preset no se llama como un elemento.
- §1.7: roles extra del tema.
- §1.9: todo preset es `plain` más reglas, y un preset nunca importa otro preset.

---

## 1 · `quotation`

### 1.1 Lo que hay hoy

`lib` registra como `inscription` el descriptor de `src/presets/inscription/extended.typ`. Ese archivo dibuja
5 variantes de WallTypst sobre el scaffold y **delega** las otras 15 en `inscription.typ`. Cada una de esas
15 es una función de v1 que dibuja su propia página (`sheet`) con piezas de `_legacy/`.

Fallos y diferencias que encontré (no están todos en `DEUDA.md`):

| # | Hallazgo | Dónde |
|---|---|---|
| a | **Un tema parcial borra el de la variante.** `inscription.make` completa el tema con `_default-v2` (blanco, negro, rojo `#c8102e`) antes de pasarlo, y la variante hace `propio + dado`. Lo dado ya trae los cinco roles, así que gana entero. `tests/i18n-es.typ` (mourning con `theme: (paper:, ink:)`) sale con acento rojo, no con el oro `#bf9d5c` de la cruz. | `inscription.typ:102`, `_common-*.typ` |
| b | `accent:` y `fonts:` se aceptan (`extended.make`) pero no llegan a las 15 variantes de v1. El paginador tampoco (ya anotado en `RESUELTO.md`). | `extended.typ:243` |
| c | **Tres escalas.** La tanda A usa `k = u` (base 1080×1080). Las tandas B y C usan `k = mín(an/1080, al/1350)`, que en cuadrado y apaisado no es `u`. WallTypst usa `k = lado corto / 1000`, que es **exactamente `1,08 u`**. El «mínimo legible» de la tanda C se mide por el **ancho** (`_min-size(W)`), no por el lado corto. | `_legacy/_base.typ`, `_common-c.typ:88` |
| d | Errores que el contrato no permite: «falta la cita» (tandas A y B); «no cabe» (A, B y C); «`author` no cabe en la celda» (`mesh`, `bauhaus`). La validación de `artboard` repite lo que ya hace `frame`. | `_common-a/b/c`, `mesh.typ:59,67`, `bauhaus.typ:90` |
| e | El formato por defecto es `portrait`, aunque las 5 de WallTypst se diseñaron para 1920×1080. El descriptor solo admite un `artboard:` por preset. | `extended.typ:247` |
| f | Hay **cuatro reglas distintas** para saber cuál es la cita (tabla de §1.5). | — |
| g | Hay **seis convenciones de variante** (DEUDA cuenta cuatro). `plain` usa `(rules, known)`; `mosaic`, datos; `leaves`, `variant(c)`; `inscription` v1, una función que dibuja la página; `social-quote`, `d => contenido` más `theme`; `anaglyph`, `tableau` y `timepiece`, una cadena de `if variant == …` dentro de un solo `_rules`. | — |

### 1.2 Nombre del preset

**`quotation`**. Lo decidió el autor (DEUDA §Presets y §Nombres); aquí solo quedan las razones. Es la
pieza cuya razón de ser es una cita. De las 20 variantes de hoy, solo una (`headstone`) es una inscripción.

| Descartado | Por qué |
|---|---|
| `quote` | Es el `quote` de Typst y el elemento `quote`. §1.5.2: el azúcar `quote = frame.with(…)` taparía al elemento. |
| `citation` | En inglés es una referencia bibliográfica o judicial, no la cita como pieza. «Citación» es, además, un emplazamiento. |
| `epigraph` | Es el elemento (una cita breve de apertura), y por eso v1 acabó llamándolo `inscription`. |
| `inscription` | Describe la piedra, no la función, y es la causa de esta propuesta. |

**Alias español principal.** `cita` y `epigrafe` no pueden ser la función española del preset: ya son las
funciones de los elementos `quote` y `epigraph` (`es.typ`). Propongo **`lamina-cita`**, y conservar
`inscripcion` y `epigrafe` como alias de v1 dentro de la categoría `presets` (allí no chocan, como hoy).

| Descartado | Por qué |
|---|---|
| `cita` | Es el elemento `quote`. |
| `cita-destacada` | Es la traducción de oficio de *pull quote*, que será una variante (§1.3). |
| `citacion` | Se lee como emplazamiento judicial. |

### 1.3 Variantes: nombre viejo → nombre nuevo → alias español

Criterio. Una variante nombra lo que la distingue a la vista (todas tienen la misma función: dar una cita).
Se renombra cuando el nombre choca con otro de Instatypst, cuando es sinónimo de otra variante, o cuando en
inglés dice otra cosa. Los nombres de v1 que funcionan se quedan, porque ya tienen alias y pruebas. Las
variantes de WallTypst se pueden renombrar sin coste: sus nombres son provisionales.

**De v1 (15)**

| Hoy | Propuesto | Alias es | Por qué | Descartadas |
|---|---|---|---|---|
| `vellum` | **`illuminated`** | `pergamino` (v1), `iluminado` | `vellum` y `parchment` (WallTypst) son sinónimos en inglés: las dos son «pergamino». Esta se distingue por la capitular iluminada y los filetes del copista. | `manuscript` (`parchment` también lo es), `vellum` |
| `title-page` | `title-page` | `portada` | Se queda. | `frontispiece` (es la lámina que va frente a la portada) |
| `headstone` | **`stone`** | `lapida` (v1), `piedra` | *Headstone* es una lápida funeraria y se cruza con `mourning`. Aquí se trata de letra incisa en piedra. | `lapidary` (raro en inglés), `carved` (adjetivo sin sustantivo) |
| `epistle` | `epistle` | `epistola`, `carta` | Se queda. | `letter` (en inglés es carta y también letra, como glifo) |
| `cartouche` | **`museum-label`** | `cartela` (v1) | En inglés *cartouche* es un marco ornamental (o el cartucho egipcio). La cartela de museo se llama *museum label*. | `wall-label` (jerga de museo), `caption` (es un elemento) |
| `leaves` | **`heavy`** | `hojas` (v1), `pesada` | Llevaba el nombre del preset `leaves`, y la flor es solo una firma pequeña. Lo que manda es el bloque de sans 800 que llena la caja. | `four-leaf` (nombra el adorno), `dense` (puede leerse como interlineado) |
| `bauhaus` | `bauhaus` | `bauhaus` | Se queda. Es la construcción del preset `bauhaus` aplicada a una cita: el nombre compartido dice la verdad (pregunta 6). | `shapes` (genérico), `ground-line` (nombra un detalle) |
| `arches` | `arches` | `arcos` | Se queda. | `sunburst` (choca con `sunrise`) |
| `mesh` | **`swiss-grid`** | `malla` (v1), `reticula` | `mesh` ya es el degradado de malla de superbg (`bg-mesh`) y un color interno de las orlas. Esta variante es una retícula suiza. | `grid` (el módulo `grid` y la función de Typst), `mesh` |
| `lines` | **`bleed-rule`** | `lineas` (v1), `filete` | Tiene una sola línea. Lo que la distingue es el filete grueso que sangra. | `lines` (el plural engaña), `bodoni` (nombra una fuente que `fonts:` puede cambiar) |
| `aura` | `aura` | `aura` | Se queda (si se trae la `aura` de social-quote, esa pasa a `glass`). | — |
| `chalkboard` | `chalkboard` | `pizarra` | Se queda. La de social-quote se queda allí porque lleva avatar. | `blackboard` (la pizarra es verde) |
| `stained-glass` | `stained-glass` | `vitral` | Se queda. | — |
| `mourning` | `mourning` | `luto` | Se queda. | — |
| `sunrise` | `sunrise` | `amanecer` | Se queda (el sinónimo es `dawn`, que es el que se renombra). Choca de nombre con el fondo `sunrise` de superbg, pero es otra categoría. | — |

**De WallTypst (5)**

| Hoy | Propuesto | Alias es | Por qué | Descartadas |
|---|---|---|---|---|
| `night` | **`nocturne`** | `noche`, `verso-noche` | `night` es un tema: `quotation(variant: "night", theme: "night")` mezcla dos categorías. | `moon` (la luna solo sale sin texto), `dark` (genérico) |
| `dawn` | **`horizon`** | `alba`, `verso-alba` | Es sinónimo de `sunrise`. Lo que la define es la línea de horizonte con el sol en la retícula (`tableau` `void` dibuja algo parecido). | `dawn`, `sun` |
| `psalm` | **`marginalia`** | `salmo`, `salmo-columna`, `apostillas` | `psalm` nombra el contenido y no la forma. La forma es una columna con notas al margen (número y capítulo a un lado, referencias cruzadas al otro), y sirve para cualquier verso. | `psalm`, `column` (vago) |
| `parchment` | `parchment` | `apergaminado`, `verso-pergamino` | Se queda, porque `vellum` cambia de nombre. | `aged-paper` (largo) |
| `ruler` | `ruler` | `regla`, `escala-versiculos` | Se queda: usa el elemento `ruler`. | `scale` (función de Typst y variante de `anaglyph`) |

**De `blockquotes` (§1.7): lo que tiene sentido como lámina**

| Estilo | Propuesto | Alias es | Por qué | Descartadas |
|---|---|---|---|---|
| `editorial` | `editorial` | `editorial` | Se funde con la `editorial` de social-quote si al compararlas son lo mismo (pregunta 9). | — |
| `bar` | **`accent-bar`** | `barra` | `bar` es ya un estilo del paginador. Su `variant: "large"` pasa a `size:` y `"tinted"` a la variante `tinted-bar`. | `bar`, `side-bar` |
| `card` | `card` | `tarjeta` | — | — |
| `hero` | **`opening`** | `apertura` | *Hero* es jerga web. Su función, según su propio comentario, es abrir una serie o una sección. | `hero`, `centered` (casi todas centran) |
| `pull` | **`pull-quote`** | `cita-destacada`, `sumario` | Es el término del oficio. | `pull` (un verbo suelto) |
| `lateral` | **`side-attribution`** | `lateral`, `atribucion-lateral` | Lo que la distingue es la atribución girada al costado. | `lateral` (en inglés no dice qué va al lado) |
| `hand` | **`handwritten`** | `manuscrita` | `hand` es un rol de fuente. | `hand`, `script` |
| `poetry` | **`poem`** | `poema` | `verse` es un elemento. Esta variante es la que respeta los saltos de línea (§1.5). | `verse`, `poetry` |

Se quedan fuera de `quotation`: `avatar` (va a social-quote, porque lleva avatar), `callout` (es un aviso;
va a `tip` o a un recurso), `timeline` (al preset `timeline`), `parallel` (a `languages`, que resuelve la
duda de DEUDA §Por traducir) y `grid` (es una ayuda de maquetación).

**De `social-quote`** (pregunta 9): `editorial` y `minimal`, las dos únicas que no dibujan avatar, foto ni
`handle`. Solo enseñan el nombre y la insignia `verified`, que es lo único social que perderían. Las otras
ocho usan avatar, foto o `handle`, y se quedan allí. Si `aura` se moviera, se llamaría `glass`.

**De `anaglyph` (§2.4)** (pregunta 12): las tres variantes de comilla gigante, porque son citas.

| Hoy | Propuesto | Alias es | Por qué | Descartadas |
|---|---|---|---|---|
| `quote` | **`giant-mark`** | `cita`, `cartel-cita`, `comilla-gigante` | `quote` es el elemento; `quote-mark` es un recurso pendiente (DEUDA). | `big-quote` |
| `quote-echo` | **`paired-marks`** | `cita-eco`, `comillas` | Comilla de apertura rellena y de cierre en contorno. | `echo` (es un efecto de `typography.effects`) |
| `quote-mark` | **`opening-mark`** | `comilla` | Una comilla de apertura encima de la cita. | `quote-mark` (recurso pendiente) |

Con todo dentro serían unas 33 variantes. Pregunta 10: ¿se agrupan en familias en el manual, o se poda?

**Nombres viejos.** Como hizo `RESUELTO.md` con superbg, un nombre inglés viejo da error y el mensaje
sugiere el nuevo (`validate.suggest`). Los nombres españoles de v1 siguen siendo alias en i18n.

### 1.4 Opciones

`frame` ya da `variant`, `artboard`, `theme`, `accent`, `brand`, `pager` y `fonts` (este último lo respetan
**todas** las variantes, a diferencia de hoy: §1.6). Opciones propias:

| Opción | Valores | Qué hace | Alias es |
|---|---|---|---|
| `size` | `auto` · número (u) · longitud | El cuerpo máximo de la cita. `auto` es el que fija la variante. Como `quote` es de Typst y no admite propiedades, va como opción; `#main(size:)` también vale si la cita sale de `main`. | `tamano` (ya existe) |
| `min-size` | `auto` · número · longitud | El mínimo legible desde el que se aplica §1.6. | `tamano-minimo` (ya existe) |
| `seed` | entero, por defecto 1 | El azar determinista (tiza, grano y posiciones de WallTypst). | `semilla` (ya existe) |
| `guides` | `bool` | Dibuja las cajas del texto. Se queda con este nombre porque `leaves` usa el mismo. | `guias` (ya existe) |

Elementos reconocidos: `quote`, `main`, `verse`, `epigraph` (las fuentes de la cita, §1.5); el grupo de
atribución completo, `author`, `years`, `occupation`, `work` (hoy `years` y `occupation` desaparecen en
silencio); `tag` (la línea de contexto: «De _La obra_», como en social-quote); `ruler` (solo para `ruler`);
`brand`. La línea de autor la arma una pieza común `credit(ctx)`: «Willem Bilderdijk (1756–1831), poeta».
Así cada variante enseña los cuatro elementos de atribución donde hoy enseña solo `author`.

### 1.5 De dónde sale la cita

Hoy:

| Código | Orden |
|---|---|
| `inscription` v1 | `epigraph`, si no el contenido suelto (y los dos juntos, con un salto de párrafo) |
| `inscription` WallTypst | `verse` > `epigraph` > `main` > suelto |
| `anaglyph` | `main` > `epigraph` > `verse` > suelto (`_body` no mira lo suelto) |
| `social-quote` | `main` > suelto (`quote` de Typst, dibujado como su cuerpo) |
| `bordered-quote` | `quote` > suelto |

Propuesta: **una sola regla**, en una función del preset `quotation-source(ctx)` que devuelve
`(body, kind, props)`:

1. **`quote`** (el de Typst). Es el nombre semántico: «palabra ajena» (`vocabulario.md`). Su
   `attribution:` sirve de `author` cuando no hay `#author`.
2. **`main`**, que vale para una cita porque es neutro respecto de la voz (§1.2.4).
3. **`verse`**. Además pone `kind: "verse"`, y la variante respeta los saltos y no justifica (`poem`,
   `marginalia`, `ruler`…). Sus propiedades (`xrefs` en `marginalia`) llegan en `props`.
4. **`epigraph`**, por compatibilidad con v1. Es el único que usan hoy `tests/inscription/`.
5. El **contenido suelto**.

Si hay varios, gana el primero y el resto se dibuja como contenido suelto (§1.4: lo no reconocido es
contenido). Es más predecible que concatenar, como hace hoy v1. Las comillas tipográficas son cosa de la
variante: el preset pone `show quote: it => it.body`, como social-quote, y cada diseño dibuja las suyas.

Ninguna prueba actual cambia de hash: cada una usa una sola fuente.

### 1.6 Errores

| Error de hoy | ¿Lo permite el contrato? | Qué pasa en su lugar |
|---|---|---|
| Variante desconocida | Sí (§1.5.3) | Error con la lista y una sugerencia. |
| Opción o elemento desconocido como argumento | Sí (§1.4) | Error del scaffold, como hoy. |
| Valor mal tipado en una opción (`size: "grande"`) | Sí: es una errata, como un nombre mal escrito | Error que nombra la opción. |
| «Falta la cita» | **No** (nada es obligatorio) | Sale la composición vacía de la variante: fondo, orla, cruz, luna… Es lo que ya hace WallTypst con `sin-texto` (la luna de `nocturne`). |
| «No cabe» (cita, o autor en la celda) | **No** | El cuerpo baja de `size` a `min-size`; si no basta, sigue bajando hasta un suelo duro (la mitad de `min-size`). Si aún no cabe, se dibuja recortado por su caja y se emite `metadata((instatypst: "overflow", preset:, variant:, min-size:)) <instatypst-issue>`. Con `guides: true` la caja sale en magenta. |
| `artboard` mal formado | Ya lo rechaza `frame` | Se quita de las variantes. |

La metadata hace que el código `overflow` de `spec/mcp.md` §7 siga siendo un **error en la frontera del
servidor** (lo lee con `typst query`) sin que el paquete falle. Lo mismo vale después para `leaves` y para
el «no cabe» de `social-quote` (`main.min-size`), que DEUDA no menciona.

### 1.7 Cómo entra `blockquotes`

`blockquotes` no dibuja láminas: son bloques de ancho completo para cualquier documento (el manual los usa
así). Dos caminos:

- **(A) Recomendado: `quotation` absorbe la *lámina*, no el código.** El módulo queda como la única
  implementación de los bloques. Cada variante de §1.3 que viene de él son unas reglas que colocan su bloque,
  escalado a `u`, en una lámina `plain` con el ajuste de §1.6. No se duplica código, los documentos siguen
  teniendo sus bloques y un preset puede importar un módulo (lo contrario no). Cambios en el módulo:
  `blockquotes.frame` → **`panel`** (hoy se llama igual que `frame`, la puerta de entrada); `mark` y `rule`
  se convierten en los recursos pendientes `quote-mark` y `rubric`; `attribution` pasa a la pieza común
  `credit`; salen `callout`, `timeline`, `parallel` y `grid` (§1.3).
- **(B) Absorción completa.** El código se muda a `src/presets/quotation/` y el módulo se borra. Un documento
  tendría que usar `embed(k, quotation(…))`, que es una lámina escalada y no un bloque que fluye. Pierde un
  uso real y viola que «ningún preset exporta nombres propios».

### 1.8 Cómo se unifican las variantes (DEUDA §Arquitectura)

La convención es para todos los presets, y se estrena en `quotation`. **Una variante es un archivo que
exporta un descriptor**:

```typ
// src/presets/quotation/variants/stone.typ
#let variant = (
  theme: (paper: …, ink: …, quiet: …, accent: …, deep: …), // las claves fuera de los cinco son roles extra
  fonts: (display: "im-fell-english", body: "im-fell-english"), // pareja, diccionario de roles, o none
  artboard: auto,        // el formato que prefiere la variante (pregunta 4)
  pager: (:),            // su default-pager
  known: (),             // elementos además de los del preset
  rules: ctx => …,       // reglas sobre el scaffold
)
```

`quotation.make` se reduce a buscar el descriptor, llamar al `scaffold` con
`default-theme: v.theme`, `default-fonts: v.fonts`, `extra-roles: claves extra de v.theme` y
`known: preset ∪ v.known`, y pasarle a las reglas un `ctx` ampliado con `source` (§1.5), `credit` y las
opciones (§1.4). Los datos (`mosaic`) y las funciones (`leaves`, social-quote) caben en el mismo molde: datos
más un `rules` genérico, o `rules` sin más. Si funciona, la parte genérica pasa a `plain/` como
`variant-preset(name:, variants:, known:, options:)` y la usan los demás presets. Eso queda fuera de este
trabajo.

Hace falta un cambio pequeño en el scaffold: que `default-fonts` admita **un diccionario de roles** además
de una pareja (`_fonts` y `resolve-fonts` solo aceptan un nombre). Sin él, las variantes seguirían con
`default-fonts: none`, y `fonts:` y las parejas no las verían (DEUDA §WallTypst).

Roles extra: `yellow-role`/`blue-role` → **`yellow`/`blue`**, como en el preset `bauhaus` (mismos valores);
`deep`, `light`, `mist` y `crimson` se quedan (pregunta 7, sobre `mist` y `crimson`).

### 1.9 Cómo se va `_legacy/`

| Pieza | Destino |
|---|---|
| `dimensions(artboard)` | `ctx.width`, `ctx.height` |
| `scale-factor(artboard, base:)` | Tanda A: `ctx.u`, el mismo valor. Tandas B y C: `k = mín(an/1080, al/1350)` calculado en la variante mientras se decide la pregunta 3. |
| `fit-height` | `ctx.fit-down`: es el mismo bucle |
| `size-to-width` | `ctx.fit-width` (comprobar que la fórmula coincide) |
| `work-area`, `fit-in` | `resources/motifs/_work-area.typ` ya tiene `work-area`: se usa ese, y `fit-in` se muda con él |
| `resolve-brand` | `plain/canvas.typ` (`resolve-brand`) |
| `_themes.typ` (`bauhaus`, `leaves`, `resolve-legacy-theme`) | Al descriptor de cada variante; `modules/color` resuelve el tema |
| `sheet(…)` de cada variante | El lienzo del scaffold (el papel es `tm.paper`) |

Cuando la última variante deje de importar `_legacy/` y los hashes cuadren, `git rm -r _legacy/` (y
`_common-a/b/c.typ` se reparte entre las variantes o queda como `_common.typ`).

### 1.10 Plan de migración, paso a paso

Cada paso deja el árbol compilando. Se mide así:

```sh
# línea base (y una segunda pasada para comprobar que el render es determinista)
mkdir -p out/base out/after
for f in tests/inscription/*.typ tests/shorthand-inscription.typ tests/i18n-es.typ \
         tests/walltypst-registry.typ tests/social-quote.typ tests/shorthand-social-quote.typ \
         tests/modules/blockquotes.typ examples/walltypst/inscription-*.typ examples/walltypst/anaglyph-*.typ; do
  n=$(echo "${f%.typ}" | tr / _)
  typst compile --root . --font-path Fonts "$f" "out/base/$n-{p}.svg"
done
(cd out/base && sha256sum *.svg) > out/base.sha
# tras el paso: lo mismo en out/after y comparar las dos listas por nombre
```

Si un hash cambia, se rasteriza el par y se cuentan los píxeles distintos. Cada diferencia se explica o se
corrige; las intencionadas se anotan en el commit. `out/` está en `.gitignore`. No se usan el harness ni
`run.py`.

| Paso | Qué | Hashes esperados |
|---|---|---|
| 0 | Línea base y determinismo. | — |
| 1 | `git mv src/presets/inscription src/presets/quotation`; el descriptor se llama `quotation`; `lib` registra `quotation` y, de momento, `inscription` como alias de compatibilidad (pregunta 2); i18n apunta a `quotation`. | Idénticos |
| 2 | Arreglar §1.1 a y b: el tema parcial se completa con el de la variante, y `accent:`/`fonts:` llegan a todas. | Idénticos salvo **`tests/i18n-es.typ`**, que cambia a propósito (acento oro, `quiet` de la variante) |
| 3 | `quotation-source` (§1.5), `credit` y el reconocimiento de `years`/`occupation`/`tag`. | Idénticos |
| 4 | Errores (§1.6): composición vacía y ajuste con suelo y metadata. Pruebas nuevas: cuerpo vacío y texto larguísimo por variante. | Las viejas, idénticas |
| 5 | Convención de §1.8 y `default-fonts` como diccionario en el scaffold. Se migran primero las 5 de WallTypst, que ya usan el scaffold. | Idénticos (fuentes: los tokens dan las mismas familias) |
| 6 | Las 15 de v1, **una por commit**: de `sheet` a reglas, y de `_legacy` a `ctx` (§1.9). Orden: tanda A (`k = u`), luego B y C. | 0 px en cada una; las diferencias de estructura SVG se aceptan si el ráster da 0 px |
| 7 | `git rm -r _legacy/`. | Idénticos |
| 8 | Renombrado de variantes (§1.3), pruebas (`tests/quotation/*.typ`) e i18n. | Idénticos (cambian los nombres de archivo, no el contenido) |
| 9 | Variantes de `blockquotes` y de social-quote (§1.7) y, si se aprueba, las 3 de comilla de `anaglyph`. | Las de social-quote y anaglyph, 0 px contra su origen |
| 10 | Documentación: `docs/manual.typ`, `SKILL.md`, `README.md`, `demo/muestras.json`, `spec/vocabulario.md` (tabla «quién define cada nombre»), `spec/mcp.md`, `DEUDA.md` → `RESUELTO.md`. Se retira el alias `inscription`. | — |

### 1.11 i18n

En `src/modules/i18n/i18n.typ` (`names.es`):

- `presets`: `inscription: ("inscripcion", "epigrafe")` → `quotation: ("lamina-cita", "inscripcion", "epigrafe")`.
- `variants.quotation`: la columna «Alias es» de §1.3. Conserva todos los nombres de v1 y añade los de las
  plantillas de WallTypst (`verso-noche`, `verso-alba`, `salmo-columna`, `verso-pergamino`,
  `escala-versiculos`), que los usuarios de WallTypst reconocen.
- `roles`: `yellow: ("amarillo",)`, `blue: ("azul",)`, `mist: ("bruma",)`, `crimson: ("carmesi", "rojo")`. Solo
  están `deep` y `light`.
- `options`: no falta ninguna (`tamano`, `tamano-minimo`, `semilla`, `guias`).
- `es.typ`: añadir `lamina-cita` a la destructuración y atar `inscripcion`/`inscripción` a `quotation`.
- `tests/modules/i18n.typ`: `translate("es", "presets", "epigrafe") == "quotation"`, y los alias de variante
  nuevos.

---

## 2 · `anaglyph`

### 2.1 Qué hace

Es la familia de carteles de WallTypst en la que **la tipografía es la imagen** (`tableau` lo dice así para
distinguirse). Hay 20 variantes sobre el scaffold, una cadena de `if variant == …` de unas 400 líneas, y el
motor `typography/glitcher.typ`. Las 20 se reparten en tres familias:

| Familia | Variantes | Qué hacen |
|---|---|---|
| **A · Palabras y frase en tinta** | `triple`, `stacked`, `outline`, `stacked-key`, `swiss-bands`, `word`, `scale`, `edge`, `fade` | Sacan palabras de la frase (las más largas, la primera o la última) y las ajustan a celdas de la retícula, con 1 a 3 pasadas de tinta desplazadas. |
| **B · Glifo protagonista** | `glyph`, `initial`, `circle`, `monogram`, `roman`, `twin`, `grotesque`, `poster` | Un carácter, una inicial, un numeral o una palabra gigante, a veces en dos tipografías (relleno y contorno), y el texto en un rincón. |
| **C · Comilla gigante** | `quote`, `quote-echo`, `quote-mark` | Una o dos comillas enormes y la cita. |

Solo unas 8 usan de verdad tintas **desplazadas**, que es lo que significa *anaglifo* (`stacked`, `outline`,
`word`, `glyph`, `edge`, `monogram`, `twin`, `grotesque`). `triple` pinta cada palabra en una tinta, sin
desplazamiento, y la familia C no tiene capas.

### 2.2 Qué hace distinto del resto

| Rasgo | `anaglyph` | El resto de V2 |
|---|---|---|
| Escala | `k = lado corto / 1000` (igual a **`1,08 u`**). Los números de la API (`size: 104` en `verse-block`) son k. | `u = lado corto / 1080`; en la API un número es `u`. |
| Formato | El descriptor trae la tupla `(1920, 1080)`; no hay nombre en `formats`. | Un nombre de `formats`. |
| Tema | Uno por variante con roles extra `tint-a…d`, y en 14 de ellas `accent: none`. El usuario no sabe qué tinta es cuál; `accent:` no cambia nada en esas 14. | Los cinco roles, más extras con nombre (`yellow`, `affirm`, `deep`). |
| Fuentes | `default-fonts: none` y familias literales (`(ctx.font)("Bebas Neue")`). `fonts: "editorial-classic"` no cambia nada salvo que coincida con un rol. | Una pareja y roles (`display`, `body`…). |
| Azar | `seed` más claves que son rutas del TOML de WallTypst (`"p.layers.1.pasadas"`). Están para medir la paridad. | — |
| Atribución | `_signature` propia (autor y obra apilados, contraste automático con `legible`). | `author`/`work` de cada preset. |
| Ajuste | `verse-block` baja ×0,95 (multiplicativo). | `fit-down` resta pasos (aditivo). |
| Grano | `superbg` `noise` siempre encima (el recurso `grain` no existe). | — |
| Efectos | Las pasadas de `glitcher` (números en k, anclaje arriba a la izquierda). | `typography.effects` (longitudes en `em`, anclaje al centro). |

### 2.3 Nombre del preset

`anaglyph` describe una técnica que usa menos de la mitad de las variantes. En español, «anaglifo» es la
imagen 3D roja y cian. Propongo **`display-type`**: en el oficio, *display type* es la letra hecha para
mirarse más que para leerse, que es exactamente la función de este preset. Se entiende en español
(«tipografía display» es jerga común) y **casa con el rol de fuente `display`**: el preset dibuja
sobre todo con ese rol, así que el parecido es coherencia y no choque.

Alias es: `cartel-tipografico` (principal), `tipografia-display`, `anaglifo` (el provisional).

| Descartado | Por qué |
|---|---|
| `anaglyph` | Nombra una técnica minoritaria, no la función. |
| `type-poster` | Segunda opción válida. Todos los presets son carteles, así que `poster` no distingue; lo deja como alternativa si `display-type` se lee como un rol de fuente. |
| `lettering` | Es letra dibujada a mano: engaña. |
| `glyphs` | Casi el nombre del elemento `glyph` (§1.5.2). |
| `typogram` | Jerga rara (una palabra que dibuja su significado). |
| `layers` | Es la primitiva `effects.layers`, y es genérico. |

**Partir el preset** (pregunta 12): la familia C pasa a `quotation` (§1.3), y A y B se quedan en
`display-type` (17 variantes). Partir también B en un preset `initial`/`glyph` no compensa: comparte la
retícula, la firma y el motor.

### 2.4 Variantes

| Hoy | Propuesto | Alias es | Por qué | Descartadas |
|---|---|---|---|---|
| `triple` | **`three-words`** | `triple`, `tres-tintas` | Tres palabras, una por tinta. `triple` no dice de qué. | `tricolor` (nombra el color, que el tema cambia) |
| `stacked` | `stacked` | `apilado` | Se queda: la frase en líneas a todo el ancho. | — |
| `outline` | **`stacked-outline`** | `contorno`, `apilado-contorno` | Es `stacked` con una tinta en contorno; el prefijo hace la familia legible. | `outline` (es también la función de índice de Typst) |
| `stacked-key` | **`keyword`** | `palabra-clave`, `apilado-clave` | No es apilado (usa la forma `paragraph`): es un párrafo con su palabra más larga resaltada. | `stacked-key` |
| `swiss-bands` | **`color-bands`** | `franjas-de-color`, `franjas-suizas` | No tiene relación con `swiss`, y `bands` es un preset. | `swiss-bands`, `ribbons` (es la forma `ribbon` de `resources/shapes`) |
| `glyph` | `glyph` | `glifo` | Se queda: usa el elemento `glyph`. | `giant-glyph` (redundante) |
| `word` | `word` | `palabra` | Se queda: la palabra más larga en tres tintas. | — |
| `scale` | **`giant-word`** | `palabra-gigante`, `escala` | Una palabra enorme que sangra. `scale` es una función de Typst y no dice lo que pasa. | `scale`, `bleed` |
| `edge` | **`spine`** | `lomo`, `canto` | La palabra girada a lo largo del canto, a sangre, como el lomo de un libro. | `edge` (en i18n era «borde», que se confunde con la orla) |
| `fade` | `fade` | `fundido`, `degradado` | Se queda. | `gradient` (función de Typst) |
| `initial` | `initial` | `inicial` | Se queda. | — |
| `circle` | **`disc`** | `disco`, `circulo` | Un disco enorme al borde. `circle` es una función de Typst. | `circle`, `moon` |
| `monogram` | **`overprint`** | `sobreimpresion`, `monograma` | Un monograma son iniciales entrelazadas. Aquí hay **una palabra** impresa dos veces en dos tipografías (relleno y contorno). | `monogram` (dice otra cosa), `two-faces` |
| `roman` | **`roman-numeral`** | `numeral-romano`, `romana` | En tipografía *roman* es la letra redonda. Propongo además que lea el elemento `numeral` antes que `glyph` («número protagonista», `vocabulario.md`). | `roman` |
| `twin` | **`twin-initial`** | `inicial-gemela`, `gemelas` | La inicial en dos tipografías. | `twin` (¿gemelo de qué?) |
| `grotesque` | **`twin-initial-sans`** | `inicial-gemela-sans`, `grotesca` | Es la misma composición en sans condensada (pregunta 14: ¿una variante con fuentes por pareja?). | `grotesque` |
| `poster` | **`glyph-title`** | `glifo-titulo`, `cartel` | Un signo gigante y el bloque de título (`tag`, `main`, `subhead`). Todos son carteles. | `poster` |
| `quote` · `quote-echo` · `quote-mark` | a `quotation` (§1.3) | — | — | — |

### 2.5 Cómo encaja en `frame`, `plain`, temas y parejas

- **`frame`/`plain`**: ya es scaffold y reglas. Le falta la convención de §1.8: un archivo por variante en
  `src/presets/display-type/variants/`, en lugar de una cadena de `if`.
- **Formato**: añadir **`desktop: (1920, 1080)`** a `core/artboard` `formats` (i18n `escritorio`), y que el
  descriptor diga `artboard: "desktop"`. La retícula ya habla de `safe: "desktop"`. Los formatos nombran
  destinos (`story`, `twitter`, `linkedin`), y 1920×1080 es la pantalla de escritorio, el destino de
  WallTypst. Valdría también para `timepiece` y `tableau`. Descartadas: `landscape` (es un aspecto, y
  `twitter` también es apaisado) y `hd`/`1080p` (jerga técnica).
- **Escala**: `k = ctx.u * 1.08`. Es **el mismo valor**, así que desaparece la escala propia sin cambiar el
  dibujo (se verifica por hash: el redondeo puede tocar el último decimal). Pasar las constantes a `u` de
  verdad (×1,08) es un trabajo mecánico posterior y opcional.
- **Temas**: `tint-a…d` → **`accent`, `accent-2`, `accent-3`, `accent-4`**. Así `accent:` funciona en todas
  y los roles dicen su orden de importancia. En las variantes que ya tienen `accent` (`fade`, `initial`,
  `twin`…), su `tint-a` pasa a `accent-2`. Se cambian nombres de rol, no colores: hash idéntico. Descartadas:
  `tint-*` (las letras no dicen nada, y en teoría del color *tint* es color más blanco) y `red`/`blue`
  (nombran colores que el tema cambia). La misma decisión vale para `tableau` (`tint-a`).
- **Parejas**: la familia A usa Bebas Neue y Hanken Grotesk, que es **exactamente la pareja `swiss`**:
  `default-fonts: "swiss"` y `(ctx.font)("display")`/`("body")`, con hash idéntico. Las demás variantes
  declaran su diccionario de roles (§1.8). Cuando una variante necesita una tercera cara (`overprint`:
  Prata y Cormorant; `twin-initial`: Bodoni, EB Garamond y Cormorant), falta un rol: pregunta 13.
- **`seed`**: se queda. DEUDA propone que elija también el juego de color de WallTypst
  (`elegir[3 juegos]`); eso espera a `ramp-theme(seed)` (pregunta 15).

### 2.6 Usar `typography.effects` en vez de los efectos propios

(`effects.typ` se leyó sin editar; tiene cambios del autor sin commit.)

`glitcher` mezcla dos cosas: **maquetar** (ajustar una palabra, una pila, un párrafo o unas bandas a una
caja; elegir palabras; anclar) y **pintar** (las pasadas de tinta). `effects` solo pinta: «no fija fuente ni
tamaño». La propuesta es partir así:

- **Se queda en `glitcher`** (o pasa a `typography/fit.typ`): `line`, `stacked`, `paragraph`, `bands`, el
  tamaño de `glyph`, `at`, `key-words`, `longest-word`, `pick-word`, `initial`, `plain` y `choose`.
- **Lo sustituye `effects`**: `_paint` y las pasadas. Cada forma de `glitcher` recibe un efecto, una función
  `contenido → contenido` del contrato C de `effects`, en lugar de `passes`.

Equivalencias:

| Variante | Pasadas de hoy | Con `effects` |
|---|---|---|
| `stacked` | sombra desplazada (al azar) y frente | `effects.shadow(dx:, dy:, color: accent-2)` con el frente en `accent` |
| `stacked-outline`, `spine` | relleno desplazado y contorno | `effects.layers(((color:, dx:, dy:), (stroke:, fill: false)), head: none)` (o `ghost`) |
| `word`, `glyph` | 2 o 3 tintas desplazadas | `effects.layers(…)` con desplazamientos explícitos (`rgb-split` reparte en abanico y no da los de WallTypst) |
| `three-words`, `fade`, `initial`, `disc`, `roman-numeral`, `glyph-title` | una pasada | Ningún efecto: `text(fill:)` |
| `keyword` | sombra y una palabra en otro color (`mark`) | `shadow` más **un hueco**: `effects` no tiene «recolorear palabras» (`marker` y `redact` dibujan cajas) |
| `overprint`, `twin-initial*` | pasadas **con otra fuente** | **Hueco**: las pasadas de `layers` no aceptan `font`. Hasta que existan, el preset superpone dos `text(font:)` |

Además, una opción nueva **`effect:`**: `auto` (el de la variante), `none` (plano) o cualquier efecto de
`typography.effects`, como `effect: typography.effects.long-shadow.with(color: …)`. Así las 17 variantes son
composiciones, y el efecto se cambia sin tocar el preset.

Consecuencias que hay que aceptar o rechazar (pregunta 11):

1. `effects` coloca las copias al **centro** y dibuja el cuerpo encima (`head`); `glitcher` las coloca
   **arriba a la izquierda** y la última pasada es el cuerpo. Las desplazadas se mueven unos píxeles, así
   que **se rompe la paridad de 0 px con WallTypst** en las ~8 variantes con desplazamiento.
2. `effects` mide en `em` y `glitcher` en k. Pasar los desplazamientos a `em` hace el efecto independiente
   de la escala, que es mejor, pero cambia el dibujo cuando el ajuste cambia el cuerpo.
3. `long: false` (quitar la sombra si la frase es larga) no es un efecto: lo decide el preset al elegir
   `effect`.
4. El azar de `glitcher` (`range`, clave y semilla) pasa al `seed` de `effects` (`helpers.random`).

Para no romper nada sin querer: una variante por commit, con su diferencia en píxeles medida y anotada. Los
huecos (fuente por pasada, recolorear palabras) son del archivo del autor: se proponen, no se tocan.

### 2.7 Plan de migración

| Paso | Qué | Hashes |
|---|---|---|
| 0 | Línea base de `examples/walltypst/anaglyph-*.typ` (24) y de `tests/walltypst-registry.typ` (mismo comando que §1.10). | — |
| 1 | `desktop` en `formats`; `k = ctx.u * 1.08`. | Idénticos (verificar el redondeo) |
| 2 | Roles `tint-*` → `accent`, `accent-2…` (también en `tableau`), y fuentes por roles y `swiss` en la familia A. | Idénticos |
| 3 | Un archivo por variante (§1.8). | Idénticos |
| 4 | Renombrado del preset y de las variantes (§2.3, §2.4), con `anaglyph` como alias de compatibilidad hasta la documentación; las 3 de comilla, a `quotation`. | Idénticos |
| 5 | `glitcher` → maquetación más `effects`, y opción `effect:`. Una variante por commit. | Cambian: se mide y se anota cada una |
| 6 | Documentación e i18n. | — |

### 2.8 i18n

- `presets`: `anaglyph: ("anaglifo",)` → `display-type: ("cartel-tipografico", "tipografia-display", "anaglifo")`.
- `variants.display-type`: la columna «Alias es» de §2.4, más los nombres de las plantillas de WallTypst
  (`cartel-tres-tintas`, `cartel-capas-apilado`, `cartel-capas-contorno`, `cartel-capas-clave`, `bandas-suizas`,
  `cartel-capas`, `cartel-capas-palabra`, `cartel-capas-escala`, `cartel-capas-canto`, `cartel-degrade`,
  `cartel-inicial`, `cartel-circulo`, `cartel-monograma`, `epigrafe`, `cartel-inicial-gemela`,
  `cartel-inicial-grotesca`, `cartel`). Ojo: `epigrafe` como variante solo vale dentro de `display-type`
  (`translate` va por preset, así que no choca), pero confunde: propongo dejarlo fuera.
- `artboards`: `desktop: ("escritorio", "pantalla")`.
- `roles`: `accent-2: ("acento-2",)` y siguientes.
- `options`: `effect: ("efecto",)`.
- `es.typ`: `cartel-tipografico` en lugar de `anaglifo` (y `anaglifo` como alias mientras dure).

---

## 3 · Lo que esta propuesta toca fuera de los dos presets

- `plain/scaffold.typ`: `default-fonts` como diccionario de roles (§1.8).
- `core/artboard.typ`: formato `desktop` (§2.5).
- `modules/blockquotes`: `frame` → `panel`, salen `callout`/`timeline`/`parallel`/`grid` y las piezas se
  convierten en recursos (§1.7).
- `typography/glitcher.typ`: se queda solo con la maquetación (§2.6).
- `tableau`: los roles `tint-a` (§2.5).
- `spec/mcp.md` §7: el código `overflow` sale de la metadata (§1.6).

## 4 · Preguntas abiertas

1. **Alias español principal de `quotation`**: ¿`lamina-cita`? (`cita` y `epigrafe` ya son elementos).
2. ¿Se mantiene `inscription` como alias inglés de compatibilidad durante la migración (y se retira en el
   paso 10), o se corta de golpe?
3. **Escala de las tandas B y C**: ¿se pasan a `u` (cambia el dibujo en cuadrado y apaisado, porque hoy
   `k = mín(an/1080, al/1350)`) o se conserva su `k`? El mínimo legible por **ancho** (`_min-size(W)`), ¿se
   pasa a lado corto?
4. **Formato por variante**: las 5 de WallTypst (y las 3 de comilla) están pensadas en 1920×1080, y las de v1
   en retrato. ¿Se permite `artboard` en el descriptor de la variante (cambia `frame`, que hoy lo lee del
   preset) o el preset se queda en `portrait`?
5. **Variante por defecto**: hoy es `mourning`. ¿Una neutra que respete tema y fuentes, como `editorial` o
   `card`?
6. ¿`bauhaus` comparte nombre con el preset `bauhaus` (mismo lenguaje visual) o se renombra?
7. Los roles extra `mist` y `crimson` (aura y vitral): ¿se quedan o se reparten entre `quiet` y `accent-2`?
8. `blockquotes`: ¿camino **A** (la lámina entra en `quotation`, el módulo queda para documentos) o **B**
   (absorción completa)?
9. **social-quote**: ¿se mueven `editorial` y `minimal` (pierden `verified`)? ¿Se funde la `editorial` de
   social-quote con la de `blockquotes`? ¿Las dos `chalkboard` y las dos `aura` siguen separadas?
10. Con unas 33 variantes, ¿se agrupan en familias en el manual o se poda (`horizon` frente a `tableau`
    `void`, `parchment` frente a `illuminated`)?
11. **Paridad con WallTypst**: ¿sigue importando el 0 px? Pasar a `effects` la rompe en unas 8 variantes de
    `display-type`.
12. ¿La familia C de `anaglyph` (comillas) pasa a `quotation`?
13. **Tercera cara tipográfica** (`overprint`, `twin-initial`): ¿un rol de fuente extra por variante (como
    los roles extra de color), o se usa `annotation`/`hand`?
14. `twin-initial` y `twin-initial-sans`: ¿dos variantes, o una cuya versión sans sale de la pareja
    (`fonts:`)? Hoy difieren también en cursiva, justificación y versales.
15. `seed` como semilla de color (los «3 juegos» de WallTypst): ¿ahora, o espera a `ramp-theme(seed)`?
16. Para el autor de `effects.typ`: ¿añadir `font` a las pasadas de `layers` y un efecto de «recolorear
    palabras»? Son los dos huecos de §2.6.
17. `spec/contrato.md` no existe: ¿se recupera §1 del `DEUDA.md` viejo como ese archivo?

## 5 · Decisiones que piden visto bueno

1. Los renombrados de variantes de §1.3 (9 de las 20 actuales de `inscription`, más los nombres de lo que entra) y de §2.4 (12 en `display-type`, más las 3 que pasan a `quotation`).
2. `anaglyph` → **`display-type`** (o `type-poster`).
3. Una sola regla para la cita: `quote` > `main` > `verse` > `epigraph` > suelto.
4. Errores: composición vacía sin cita y ajuste con suelo y metadata en lugar de «no cabe».
5. La convención de variante como descriptor (§1.8) y `default-fonts` como diccionario en el scaffold.
6. Formato `desktop` (1920×1080).
7. Roles `accent-2…4` en lugar de `tint-a…d`; `yellow`/`blue` en lugar de `yellow-role`/`blue-role`.
8. Arreglar el tema parcial de `inscription`: cambia a propósito `tests/i18n-es.typ`.
9. `glitcher` partido en maquetación más `effects`, y la opción `effect:`.

---

## 6 · Decisiones tomadas (fase 2, 9 dic 2026)

El autor delegó las 17 preguntas de §4. Cada una con su decisión y su razón; lo que la implementación cambió
respecto de la propuesta va al final.

| # | Pregunta | Decisión | Razón |
|---|---|---|---|
| 1 | Alias español de `quotation` | **`lamina-cita`** (principal); `inscripcion`, `inscripción`, `epigrafe` como alias | `cita` y `epigrafe` ya son las funciones de los elementos; «lámina» es la palabra del proyecto para la pieza. |
| 2 | ¿`inscription` como alias inglés? | **No**: corte de golpe; `frame(preset: "inscription")` da un error que dice «renamed to quotation» (y lo mismo con `anaglyph` y con cada variante renombrada: `renamed` del descriptor) | Es la política de `RESUELTO.md` (un nombre viejo da error); el error con el nombre nuevo cubre la migración sin dos nombres para una cosa. El español conserva los de v1. |
| 3 | Escala de las tandas geométrica y atmosférica | **Se conserva** su `k` de retrato (`mín(an/1080, al/1350)`), ahora calculado en `_fit.typ`; el mínimo legible pasa a medirse por el **lado corto** | Sus composiciones están medidas en retrato (alturas fijas restadas a `H`): pasarlas a `u` las desbordaría en cuadrado. El mínimo por ancho pedía 60 px en apaisado. Sin cambio en las pruebas (retrato). |
| 4 | Formato por variante | **Sí**: el descriptor de un preset admite `artboards: (variante: formato)`; `frame(artboard: auto)` lo usa. Las de WallTypst son `desktop` | Una variante de 1920 × 1080 en retrato no tiene sentido; el cambio en `frame` es de cuatro líneas y opcional. |
| 5 | Variante por defecto | **`editorial`** (el bloque de `blockquotes`) | Respeta tema y fuentes (es «sheet» + «versatile-sans»), sirve a cualquier cita; `mourning` era un tono muy concreto. |
| 6 | `bauhaus` | **Se queda** | Es la construcción del preset `bauhaus` aplicada a una cita: el nombre compartido dice la verdad. `leaves` sí cambió (`heavy`): allí la flor es un detalle. |
| 7 | `mist`, `crimson` | **Se quedan** como roles extra, con alias (`bruma`, `carmesi`); `yellow-role`/`blue-role` → `yellow`/`blue` | Igual que `yellow`/`blue` de `bauhaus`; repartirlos entre `quiet`/`accent-2` cambiaría colores. |
| 8 | `blockquotes` | **Camino A**: el módulo queda para documentos y `quotation` convierte nueve bloques en láminas (`variants/blocks.typ`); `blockquotes.frame` → **`panel`** | Una sola implementación; un preset puede importar un módulo y no al revés; el manual usa los bloques en documentos. |
| 9 | `social-quote` | **No se mueve nada** | `editorial` y `minimal` dibujan la tarjeta de red social (nombre, insignia `verified`) con el armazón de `social-quote/_common.typ`: moverlas exigía copiar ese código (un preset no importa otro). `chalkboard` y `aura` siguen en los dos presets: son composiciones distintas y los nombres viven por preset. |
| 10 | ~33 variantes | **Sin poda**; agrupadas por familia en la cabecera de `quotation.typ` y en el manual | Podar quita opciones visibles; agrupar basta para elegir. Quedan 32. |
| 11 | Paridad con WallTypst | **Prima el diseño**: glitcher maqueta y `effects.layers` pinta | Es lo que pidió el autor. Coste medido: `twin-initial*` 38–57 mil px (de 3,7 M), contornos < 100 px; el resto, 0 px. |
| 12 | Comillas de `anaglyph` | **Pasan a `quotation`** (`giant-mark`, `paired-marks`, `opening-mark`) | Son citas; `signature`, `glyph-at` y `wall-layout` pasaron a `core/blocks.typ` para compartirse. |
| 13 | Tercera cara tipográfica | **Roles de fuente extra por variante**, como los de color: claves de `fonts` del descriptor fuera de los roles de typography (`echo`, `credit`); una pareja no los toca y `fonts: (echo: …)` los cambia | Coherente con `extra-roles` del tema; no usurpa `annotation`/`hand`, que significan otra cosa. |
| 14 | `twin-initial` y `-sans` | **Dos variantes** | Difieren en cursiva, justificación y versales, no solo en la pareja. |
| 15 | `seed` como semilla de color | **Espera** a `ramp-theme(seed)` | Sin el constructor de rampas, sería volver a los «3 juegos» fijos. |
| 16 | Huecos de `effects` | **Añadidos aditivos**: `font` en una pasada de `layers`, `head` como función, `recolor(words:, color:)` | Hacían falta para `overprint`, `twin-initial*` y `keyword`; nada existente cambia. |
| 17 | `spec/contrato.md` | **Restaurado** del §1 del DEUDA viejo, con los nombres al día y una nota sobre los errores | `DEUDA.md` lo citaba y no existía. |

**Diferencias con la propuesta**:

- §1.4: `size`/`min-size` **no se implementaron** (las 32 variantes tienen su propio ajuste; queda en DEUDA).
- §1.5: con varias fuentes de cita, gana la primera y las demás **no se dibujan** (no pasan a contenido suelto).
- §1.6: las variantes de WallTypst (`verse-block`) se achican pero aún **no dejan la marca** `overflow`.
- §1.7: `callout`, `timeline`, `parallel`, `grid` y las piezas `mark`/`rule`/`attribution` siguen en el módulo (DEUDA).
- §2.5: la familia de palabras en tinta usa Bebas Neue y Hanken Grotesk por diccionario, **no** la pareja `swiss`:
  la pareja trae `annotation: inter`, y la firma de WallTypst es Hanken.
- §2.5: los roles `tint-a` de `tableau` **no** se tocaron (DEUDA).
- `effect:` se implementó como un estado de glitcher (`glitcher.effect`), para no pasar la opción por las ~30
  llamadas de las reglas.

**Hashes que cambiaron** (contra la línea base; el resto de las 344 salidas, idénticas):

| Salida | Px distintos | Por qué |
|---|---|---|
| `tests/i18n-es` pp. 3 y 4 | — | Arreglo del tema parcial: el acento de `mourning` es su oro, no el rojo de `_default-v2`. |
| `tests/quotation/sunrise` | — | La cita se mide con su fuente (el scaffold la fija); antes, con la de Typst, y la banda de luz quedaba corta. |
| `display-type-twin-initial`, `-epigraph`, `-sans`, `-sans-epigraph` | 38 060 – 57 126 de 3 686 400 | `effects.layers` centra la copia en contorno (otra cara) y la caja mide la cara principal; antes la copia se apoyaba abajo y la caja medía la de contorno. |
| `display-type-stacked-outline`, `-spine`, `-spine-epigraph`, `-overprint`, `quotation-paired-marks` | 6 – 82 | El contorno de `effects.layers` lleva unión redonda. |
| `display-type-fade`, `-disc`, `-initial`, `-roman-numeral`, `-giant-word`, `-glyph`, `-glyph-title(-short)`, `-keyword`, `-three-words`, `-word`, `quotation-giant-mark`, `timepiece-lords-day`, `tests/walltypst-registry` p. 2 | 0 | Otra estructura SVG (pasadas de `effects`), el mismo dibujo. |

Pruebas nuevas: `tests/quotation-empty.typ` (las 32 variantes sin cita), `tests/quotation-overflow.typ` (con una
cita que no cabe; cuenta las marcas), `tests/display-type-effect.typ` (`effect:` auto, none y dos efectos).
