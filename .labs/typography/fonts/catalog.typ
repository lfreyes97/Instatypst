// Catálogo de tipografías del repo: sale del registro (font-tokens.typ) y de las parejas (font-pairings.typ).
// Compilar: typst compile --root . --font-path Fonts .labs/typography/fonts/catalog.typ salida/typography/catalog.pdf
//           (o …/{p}.png --ppi 72 para imágenes; la página es de alto automático)
#import "/src/modules/typography/font-tokens.typ": tokens, by-category
#import "/src/modules/typography/font-pairings.typ": library as parejas

#let papel = rgb("#f3ecdf")
#let tinta = rgb("#201a16")
#let suave = rgb("#7a6e60")
#let acento = rgb("#8f2a22")
#let ui = "Bricolage Grotesque"

#set page(width: 1500pt, height: auto, margin: 64pt, fill: papel)
#set text(font: ui, size: 18pt, fill: tinta, lang: "es")
#set par(leading: 0.5em)

#let titular = "Para acabar con el rumor"
#let frase = "«Una multitud ingente fue convicta, no tanto del crimen del incendio como de odio al género humano.» 0123456789"

#let nombres = (display: "Titulares", body: "Texto", mono: "Monoespaciadas", hand: "Manuscritas", ornament: "Ornamentos")

#let meta(t) = {
  let partes = ()
  if t.variable { partes.push("variable · " + t.at("axes", default: (:)).pairs().map(((k, v)) => k + " " + str(v.at(0)) + "–" + str(v.at(1))).join(", ")) } else { partes.push("estática") }
  if "scripts" in t { partes.push(t.scripts.join(" · ")) }
  text(size: 14pt, fill: suave, partes.join("  /  "))
}

#let muestra(k, t) = {
  let f = t.family
  grid(columns: (330pt, 1fr), column-gutter: 32pt,
    [
      #text(weight: 700, size: 22pt)[#t.family] \
      #text(size: 14pt, fill: acento, raw(k)) \
      #v(2pt)
      #meta(t)
    ],
    {
      if t.category == "ornament" {
        text(font: f, size: 54pt)[ABCDEFGHIJKLM \ NOPQRSTUVWXYZ]
      } else if t.category == "mono" {
        text(font: f, size: 30pt)[#titular]; linebreak(); text(font: f, size: 18pt)[#frase]
      } else {
        text(font: f, size: 54pt, weight: if t.variable { 500 } else { "regular" })[#titular]; linebreak()
        text(font: f, size: 21pt)[#frase]
        if t.variable and "wght" in t.at("axes", default: (:)) {
          let (lo, hi) = t.axes.wght
          let pesos = (lo, int(calc.round((lo + hi) / 2 / 100)) * 100, hi).dedup()
          linebreak()
          text(size: 14pt, fill: suave)[pesos: ]
          pesos.map(w => text(font: f, size: 24pt, weight: int(w))[#int(w) Aa]).join(h(18pt))
        }
      }
    })
  v(4pt)
  line(length: 100%, stroke: 0.5pt + tinta.transparentize(75%))
  v(10pt)
}

#text(size: 54pt, weight: 700)[Tipografías de Instatypst] \
#text(fill: suave)[#tokens.len() fuentes del registro (src/modules/typography/font-tokens.typ), agrupadas por categoría, y las #parejas.len() parejas de font-pairings.typ.]
#v(30pt)

#for cat in ("display", "body", "mono", "hand", "ornament") {
  let ks = by-category(cat)
  text(size: 34pt, weight: 700, fill: acento)[#nombres.at(cat)] + text(fill: suave)[  #ks.len()]
  v(10pt)
  for k in ks { muestra(k, tokens.at(k)) }
  v(24pt)
}

#pagebreak(weak: true)
#text(size: 34pt, weight: 700, fill: acento)[Parejas] \
#v(10pt)
#for (nombre, p) in parejas {
  let fam(r) = tokens.at(p.at(r)).family
  grid(columns: (330pt, 1fr), column-gutter: 32pt,
    [
      #text(weight: 700, size: 22pt)[#nombre] \
      #text(size: 14pt, fill: suave)[#p.pairs().map(((r, k)) => r + ": " + tokens.at(k).family).join(" \ ")]
    ],
    {
      text(font: fam("display"), size: 48pt)[#titular]; linebreak()
      text(font: fam("body"), size: 21pt)[#frase]
      if "mono" in p { linebreak(); text(font: fam("mono"), size: 16pt)[mono · 15.44 odio humani generis] }
      if "hand" in p { linebreak(); text(font: fam("hand"), size: 30pt)[a mano · odio humani generis] }
    })
  v(4pt)
  line(length: 100%, stroke: 0.5pt + tinta.transparentize(75%))
  v(10pt)
}
