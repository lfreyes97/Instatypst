// modules/i18n: los nombres en español sobre el núcleo inglés (tablas, `translate`, `translate-args`)
// y las fechas de siempre. La prueba de que una lámina en español y su par en inglés dan la misma
// página está en tests/i18n-es.typ.
#import "/src/modules/i18n/i18n.typ" as i18n
#import "/src/lib.typ" as lib

#set page(width: 300pt, height: auto, margin: 10pt)

// ── las tablas no chocan (también se comprueba al cargar el módulo) ──
#assert.eq(i18n.check("es"), ())

// ── un nombre por categoría ──
#assert.eq(i18n.translate("es", "presets", "suizo"), "swiss")
#assert.eq(i18n.translate("es", "presets", "Cita-Orlada"), "bordered-quote")
#assert.eq(i18n.translate("es", "presets", "epigrafe"), "quotation")
#assert.eq(i18n.translate("es", "presets", "lámina-cita"), "quotation")
#assert.eq(i18n.translate("es", "variants", "luto", preset: "quotation"), "mourning")
#assert.eq(i18n.translate("es", "variants", "pizarra", preset: "social-quote"), "chalkboard")
#assert.eq(i18n.translate("es", "variants", "portada", preset: "tableboard"), "cover")
#assert.eq(i18n.translate("es", "variants", "portada", preset: "quotation"), "title-page")
#assert.eq(i18n.translate("es", "variants", "pergamino", preset: "quotation"), "illuminated")
#assert.eq(i18n.translate("es", "variants", "verso-noche", preset: "quotation"), "nocturne")
#assert.eq(i18n.translate("es", "artboards", "escritorio"), "desktop")
#assert.eq(i18n.translate("es", "roles", "amarillo"), "yellow")
#assert.eq(i18n.translate("es", "presets", "anaglifo"), "display-type")
#assert.eq(i18n.translate("es", "presets", "cartel-tipográfico"), "display-type")
#assert.eq(i18n.translate("es", "variants", "triple", preset: "display-type"), "three-words")
#assert.eq(i18n.translate("es", "variants", "cartel-cita", preset: "quotation"), "giant-mark")
#assert.eq(i18n.translate("es", "variants", "cita-destacada", preset: "quotation"), "pull-quote")
#assert.eq(i18n.translate("es", "roles", "acento-2"), "accent-2")
#assert.eq(i18n.translate("es", "elements", "etiqueta"), "tag")
#assert.eq(i18n.translate("es", "elements", "subtítulo"), "subhead")
#assert.eq(i18n.translate("es", "elements", "años"), "years")
#assert.eq(i18n.translate("es", "artboards", "cuadrado"), "square")
#assert.eq(i18n.translate("es", "themes", "noche"), "night")
#assert.eq(i18n.translate("es", "pairings", "editorial-clásico"), "editorial-classic")
#assert.eq(i18n.translate("es", "options", "tamaño"), "size")
#assert.eq(i18n.translate("es", "values", "ojivas", option: "chain"), "ogees")
#assert.eq(i18n.translate("es", "values", "arriba-abajo", option: "border"), "top-bottom")
#assert.eq(i18n.translate("es", "roles", "tinta"), "ink")
#assert.eq(i18n.translate("es", "backgrounds", "papel-crema"), "cream-paper")

// ── un nombre inglés pasa tal cual; uno desconocido no se adivina ──
#assert.eq(i18n.translate("es", "presets", "swiss"), "swiss")
#assert.eq(i18n.lookup("es", "presets", "suiso"), none)
#assert.eq(i18n.lookup("es", "variants", "luto", preset: "swiss"), none)
#assert.eq(i18n.lookup("es", "elements", "statement"), none)
// el error de `translate` (el panic no se puede capturar en Typst: se prueba su mensaje)
#let msg = i18n._unknown("es", "variants", "lapida", "social-quote")
#assert(msg.starts-with("i18n (es): unknown name \"lapida\" in variants of social-quote"), message: msg)
#assert("recorte" in msg and "clipping" in msg, message: msg)

// ── todas las tablas apuntan a nombres que existen ──
#let t = i18n.names.es
#for p in t.presets.keys() { assert(p in lib.presets, message: "i18n: preset " + p) }
#for (p, vs) in t.variants {
  for v in vs.keys() { assert(v in lib.presets.at(p).variants, message: "i18n: variant " + p + "." + v) }
}
#for e in t.elements.keys() {
  assert(e in ("quote", "list") or e in dictionary(lib), message: "i18n: element " + e)
}
#for a in t.artboards.keys() { assert(a in lib.formats, message: "i18n: artboard " + a) }
#for th in t.themes.keys() {
  assert(th in lib.colors.themes or th in ("wine", "paper"), message: "i18n: theme " + th)
}
#for p in t.pairings.keys() { assert(p in (lib.pairings.names)(), message: "i18n: pairing " + p) }
#for c in t.values.chain.keys() { assert(c in lib.fleurones.chains, message: "i18n: chain " + c) }
#for b in t.backgrounds.keys() { assert(b in (lib.superbg.catalog-names)(), message: "i18n: background " + b) }
#for (s, _) in t.values.style { assert(s in lib.build.pager-styles or s in ("digital", "analog"), message: "i18n: style " + s) }

// ── una llamada entera: claves y valores ──
#let a = i18n.translate-args("es", arguments(
  [cuerpo], preset: "suizo", formato: "cuadrado", tema: (fondo: white, tinta: black), fuentes: "brutalista",
  autor: [B. B. Warfield], paginador: (estilo: "punto", reiniciar: true),
))
#assert.eq(a.pos(), ([cuerpo],))
#assert.eq(a.named(), (
  preset: "swiss", artboard: "square", theme: (paper: white, ink: black), fonts: "brutalist",
  author: [B. B. Warfield], pager: (style: "dot", reset: true),
))
// las variantes se traducen con el preset de la llamada (o el del atajo)
#assert.eq(i18n.translate-args("es", (preset: "cita-social", variante: "recorte")).named().variant, "clipping")
#assert.eq(i18n.translate-args("es", (variante: "luto"), preset: "quotation").named().variant, "mourning")
// lo que no es un nombre (un par, un color, una familia suelta) pasa tal cual
#assert.eq(i18n.translate-args("es", (formato: (1200, 800), fuentes: "Inter")).named(), (artboard: (1200, 800), fonts: "Inter"))

// ── las funciones en español: una por preset, los atajos de v1 y una por elemento ──
#assert("marco" in lib.es and "suizo" in lib.es and "liso" in lib.es and "etiqueta" in lib.es)
#for (en, aliases) in t.presets { assert(aliases.first() in lib.es, message: "i18n: lib.es." + aliases.first()) }
#for (en, aliases) in t.elements { assert(aliases.first() in lib.es, message: "i18n: lib.es." + aliases.first()) }

// ── las fechas, como antes ──
#assert.eq(i18n.month-name("es", 11), "noviembre")
#assert.eq(i18n.day-name("es", 4), "jueves")
#assert.eq(i18n.day-initials("es", monday-first: false).first(), "D")
#assert.eq(i18n.of-word("es"), "de")
#assert.eq(i18n.long-date("es", datetime(year: 2026, month: 11, day: 19)), "jueves 19 de noviembre")

i18n: #i18n.names.es.presets.len() presets, #i18n.names.es.elements.len() elementos, sin choques.
