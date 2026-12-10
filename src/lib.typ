// ─────────────────────────────────────────────────────────────
//  Instatypst v2 — punto de entrada público
//
//    frame(preset:, variant:, artboard:, theme:, accent:, brand:, ..options, body)
//
//  Presets, por nombre (entre paréntesis, el nombre en v1): 23, todos los de
//  carteles menos lamina, `passage` (scripture) y 3 de WallTypst (`timepiece`, `display-type`, `tableau`;
//  `timepiece` y `tableau` con nombre provisional, DEUDA.md); `tableboard` (mesa) es la hoja sobre la mesa de madera.
//    "plain" (el lienzo; su variante "post" es liso), "swiss" (suizo),
//    "quotation" (epigrafe; antes `inscription`: 15 variantes de v1, 8 de WallTypst y 9 de
//    blockquotes), "bauhaus", "blueprint" (plano),
//    "bands" (franjas), "proof" (demostracion), "mosaic" (mosaico), "tiles"
//    (teselas), "leaves" (hojas), "obituary" (esquela), "folio",
//    "bordered-quote", "bordered-chapter", "bordered-question" (las orlas),
//    "timeline" (linea-tiempo), "event" (evento), "contrast" (contraste), "tip"
//    (consejo), "hinge" (gozne), "stairs" (escalera) y "social-quote"
//    (cita-social; 10 variantes).
//  Cada preset exporta su frame con su nombre: el frame genérico con el preset
//  ya puesto.
//  Elementos: los 26 de elements.typ (`quote` y `list` son los de Typst). `vs` y `ch`
//  (versículo en superíndice, capítulo grande) son del preset `passage`.
//  Recursos públicos (nombres de v1): `fleurones`, `superbg`, `topography`, `languages` (`gr`, `he`, `lat`…),
//  `palettes`, `pairings`, `dropcap`, `ornate-dropcap`, `ornate-initial`.
//  Módulos completos: `colors` (no `color`, que es el tipo de Typst), `typography`, `blockquotes`,
//  `helpers`, `calendars`, `clocks` (con s: `calendar` y `clock` ya son elementos); p. ej. `colors.themes`, `typography.family`, `typography.resolve-fonts`.
//
//  Crear presets fuera del repo: `presets` (los descriptores) y `build` (build.typ) reexporta `scaffold`, `canvas`, `read-parts`… y `frame(preset: …)` acepta
//  un descriptor `(name:, make:, variants:)` o una función.
//
//  Nombres en español: `i18n` (las tablas) y `es` (las funciones: `es.marco`, `es.suizo`…).
//
//  lib es el único que conoce todos los presets: aquí está la tabla de nombres.
//  Ningún archivo del paquete importa lib, salvo `modules/i18n/es.typ`, la capa española, que va encima.
// ─────────────────────────────────────────────────────────────

#import "frame.typ" as _frame
#import "elements.typ": *
#import "/src/core/artboard.typ": formats
#import "build.typ" as build
// La API pública de recursos, con los nombres de v1 (DEUDA.md).
#import "/src/modules/fleurones/fleurones.typ" as fleurones
#import "/src/modules/superbg/lib.typ" as superbg
#import "/src/modules/topography/topography.typ" as topography
#import "/src/modules/languages/languages.typ" as languages
#import "/src/modules/color/palettes.typ": palettes
// Módulos completos, con prefijo: `colors.themes`, `typography.family`, `blockquotes.editorial`…
// `colors` y no `color`: `color` es el tipo de Typst (`color.mix`, `color.rgb`).
#import "/src/modules/color/color.typ" as colors
#import "/src/modules/typography/typography.typ" as typography
#import "/src/modules/blockquotes/blockquotes.typ" as blockquotes
#import "/src/modules/helpers/helpers.typ" as helpers
#import "/src/modules/calendar/calendar.typ" as calendars
#import "/src/modules/clock/clock.typ" as clocks
// El español (y cualquier otro idioma) como capa de nombres: `i18n.translate("es", "presets", "suizo")`.
#import "/src/modules/i18n/i18n.typ" as i18n
#import "/src/modules/typography/typography.typ": pairings
#import "/src/resources/dropcaps/dropcaps.typ": dropcap, ornate-dropcap, ornate-initial
#import "/src/plain/plain.typ": plain, preset as _plain
#import "/src/presets/swiss/swiss.typ": swiss, preset as _swiss
#import "/src/presets/quotation/quotation.typ": quotation, preset as _quotation
#import "/src/presets/bauhaus/bauhaus.typ": bauhaus, preset as _bauhaus
#import "/src/presets/blueprint/blueprint.typ": blueprint, preset as _blueprint
#import "/src/presets/bands/bands.typ": bands, preset as _bands
#import "/src/presets/proof/proof.typ": proof, preset as _proof
#import "/src/presets/mosaic/mosaic.typ": mosaic, preset as _mosaic
#import "/src/presets/tiles/tiles.typ": tiles, preset as _tiles
#import "/src/presets/leaves/leaves.typ": leaves, preset as _leaves
#import "/src/presets/obituary/obituary.typ": obituary, preset as _obituary
#import "/src/presets/folio/folio.typ": folio, preset as _folio
#import "/src/presets/timeline/timeline.typ": timeline, preset as _timeline
#import "/src/presets/bordered-quote/bordered-quote.typ": bordered-quote, preset as _bordered-quote
#import "/src/presets/bordered-chapter/bordered-chapter.typ": bordered-chapter, preset as _bordered-chapter
#import "/src/presets/bordered-question/bordered-question.typ": bordered-question, preset as _bordered-question
#import "/src/presets/event/event.typ": event, preset as _event
#import "/src/presets/contrast/contrast.typ": contrast, preset as _contrast
#import "/src/presets/tip/tip.typ": tip, preset as _tip
#import "/src/presets/hinge/hinge.typ": hinge, preset as _hinge
#import "/src/presets/stairs/stairs.typ": stairs, preset as _stairs
#import "/src/presets/social-quote/social-quote.typ": social-quote, preset as _social-quote
#import "/src/presets/timepiece/timepiece.typ": timepiece, preset as _timepiece
#import "/src/presets/display-type/display-type.typ": display-type, preset as _display-type
#import "/src/presets/tableau/tableau.typ": tableau, preset as _tableau
#import "/src/presets/tableboard/tableboard.typ": tableboard, preset as _tableboard
#import "/src/resources/tabletop/scene.typ" as tabletop
#import "/src/presets/passage/passage.typ": passage, vs, ch, preset as _passage

#let _presets = (
  plain: _plain,
  swiss: _swiss,
  quotation: _quotation,
  bauhaus: _bauhaus,
  blueprint: _blueprint,
  bands: _bands,
  proof: _proof,
  mosaic: _mosaic,
  tiles: _tiles,
  leaves: _leaves,
  obituary: _obituary,
  folio: _folio,
  timeline: _timeline,
  bordered-quote: _bordered-quote,
  bordered-chapter: _bordered-chapter,
  bordered-question: _bordered-question,
  event: _event,
  contrast: _contrast,
  tip: _tip,
  hinge: _hinge,
  stairs: _stairs,
  social-quote: _social-quote,
  timepiece: _timepiece,
  display-type: _display-type,
  tableau: _tableau,
  passage: _passage,
  tableboard: _tableboard,
)

// Los presets renombrados: su nombre viejo da un error que dice el nuevo.
#let _renamed = (inscription: "quotation", anaglyph: "display-type")

// Los descriptores por nombre (make:, variants:): la base de `build.extend` y de los presets propios.
#let presets = _presets

// El frame público: el genérico, con los nombres resueltos. `preset: auto` es plain.
#let frame(preset: auto, ..args) = {
  let p = if preset == auto { _presets.plain } else if type(preset) == str {
    if preset not in _presets {
      panic("frame: unknown preset " + repr(preset) + (if preset in _renamed { " (renamed to " + repr(_renamed.at(preset)) + ")" }
        else { " (available: " + _presets.keys().join(", ") + "; or pass a function)" }))
    }
    _presets.at(preset)
  } else { preset }
  _frame.frame(preset: p, ..args)
}

// Las funciones en español sobre este frame y los elementos (`es.marco`, `es.suizo`, `es.etiqueta`…).
// Con `*`, desde el repo: `#import "/src/modules/i18n/es.typ": *` (es.typ importa lib: es la capa de encima).
#let es = i18n.surface("es", frame: frame, presets: _presets.keys(), elements: (
  tag: tag, subhead: subhead, headline: headline, main: main, prose: prose, conclusion: conclusion,
  quote: quote, epigraph: epigraph, verse: verse, footer: footer, brand: brand, numeral: numeral,
  versus: versus, list: list, date: date, author: author, years: years, occupation: occupation, work: work,
  call: call, next: next, hint: hint, handle: handle, coda: coda, gloss: gloss, note: note, caption: caption,
  pivot: pivot, calendar: calendar, clock: clock, glyph: glyph, ruler: ruler, pager: pager,
))

#let version = "0.2.0"
