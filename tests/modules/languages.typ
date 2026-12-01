// languages: texto en otros guiones. Compila sin error si todo se cumple.
#import "/src/modules/languages/languages.typ": lat, gr, he, translit, interlinear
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
