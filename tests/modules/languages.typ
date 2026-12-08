// languages: texto en otros guiones. Compila sin error si todo se cumple.
#import "/src/modules/languages/languages.typ": lat, gr, he, he-block, he-strip, gr-plain, gr-monotonic, gr-upper, gr-sigma, translit-gr, translit, interlinear
#lat[creatio ex nihilo] \
#gr[λόγος] \
#gr(authentic: true)[λόγος] \
#he[בְּרֵאשִׁית] \
#translit(color: red)[bereshit]
#interlinear(language: "hebrew", color: blue, (
  (original: [בְּרֵאשִׁית], translit: "bereshit", gloss: "en el principio"),
  (original: [בָּרָא], translit: "bara", gloss: "creó"),
))
#interlinear((
  (original: [Ἐν], translit: "en", gloss: "en"),
  (original: [ἀρχῇ], translit: "arche", gloss: "principio"),
))

// ── hebreo en bloque, y quitar marcas ──
#he-block(cantillation: true)[בְּרֵאשִׁ֖ית בָּרָ֣א אֱלֹהִ֑ים]
#let gen = "בְּרֵאשִׁ֖ית בָּרָ֣א אֱלֹהִ֑ים אֵ֥ת הַשָּׁמַ֖יִם"
#assert(he-strip(gen) == "בְּרֵאשִׁית בָּרָא אֱלֹהִים אֵת הַשָּׁמַיִם", message: "he-strip: quita la cantilación y deja los puntos")
#assert(he-strip(gen, points: true) == "בראשית ברא אלהים את השמים", message: "he-strip: con points quita también los puntos vocales")
#assert(he-strip(gen, cantillation: false) == gen, message: "he-strip: sin nada que quitar devuelve el texto")
#assert(he-strip("בָּרָ֣א־אֱלֹהִ֑ים") == "בָּרָא־אֱלֹהִים", message: "he-strip: el maqaf se conserva")

// ── griego: normalizar ──
#assert(gr-plain("ὑποτάσσω Χριστῷ") == "υποτασσω Χριστω", message: "gr-plain")
#assert(gr-monotonic("ὑποτάσσω ἐν Χριστῷ Ἰησοῦ") == "υποτάσσω εν Χριστώ Ιησού", message: "gr-monotonic")
#assert(gr-upper("ὑποτάσσω Χριστῷ") == "ΥΠΟΤΑΣΣΩ ΧΡΙΣΤΩΙ", message: "gr-upper: sin acentos y con la iota suscrita como letra")
#assert(gr-sigma("λογοσ και σοφιασ") == "λογος και σοφιας", message: "gr-sigma: la sigma final")
#assert(gr-sigma("σοφια") == "σοφια", message: "gr-sigma: una sigma inicial no cambia")
// un texto descompuesto (letra + marca combinante) da lo mismo que el precompuesto
#assert(gr-plain("υ\u{0314}ποτα\u{0301}σσω") == "υποτασσω", message: "gr-plain: marcas combinantes")
#assert(gr-monotonic("υ\u{0314}ποτα\u{0301}σσω").contains("\u{0301}") and not gr-monotonic("υ\u{0314}").contains("\u{0314}"), message: "gr-monotonic: marcas combinantes")

// ── griego: transliteración (SBL) ──
#for (g, latin) in (
  ("λόγος", "logos"), ("Ἰησοῦς", "Iēsous"), ("ἀγάπη", "agapē"), ("ἅγιος", "hagios"), ("Χριστός", "Christos"),
  ("πνεῦμα", "pneuma"), ("ῥῆμα", "rhēma"), ("ἄγγελος", "angelos"), ("ὑποτάσσω", "hypotassō"), ("Ἰησοῦ", "Iēsou"),
  ("υἱός", "huios"), ("εὑρίσκω", "heuriskō"), ("Θεός", "Theos"), ("ψυχή", "psychē"), ("ᾄδω", "aidō"),
  ("φῶς", "phōs"), ("σοφία", "sophia"), ("Ἁβραάμ", "Habraam"), ("ἐν ἀρχῇ ἦν ὁ λόγος", "en archēi ēn ho logos"),
  ("ἄγκυρα", "ankyra"), ("ἐπιστολή", "epistolē"), ("κόσμος.", "kosmos."),
) {
  assert(translit-gr(g) == latin, message: "translit-gr: " + g + " dio " + translit-gr(g) + " y se esperaba " + latin)
}
// descompuesto = precompuesto
#assert(translit-gr("υ\u{0314}ποτα\u{0301}σσω") == translit-gr("ὑποτάσσω"), message: "translit-gr: marcas combinantes")
