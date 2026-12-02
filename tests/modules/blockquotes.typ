// blockquotes: los estilos de cita compilan, con el tema por defecto y con otro.
#import "/src/modules/blockquotes/blockquotes.typ" as bq
#set page(width: 900pt, height: auto, margin: 40pt, fill: rgb("#f7f7f3"))
#let q = [El hombre es un enigma que solo halla su solución en Dios.]
#bq.editorial(author: [Bavinck], work: [Magnalia Dei], q)
#bq.bar(author: [Bavinck], work: [Magnalia Dei], variant: "tinted", q)
#bq.card(author: [Bavinck], work: [Magnalia Dei], q)
#bq.hero(author: [Bavinck], work: [Magnalia Dei], q)
#bq.pull(author: [Bavinck], work: [Magnalia Dei], q)
#bq.lateral(author: [Bavinck], work: [Magnalia Dei], n: 3, q)
#bq.avatar(author: [Herman Bavinck], work: [Teólogo], initials: "HB", q)
#bq.grid((bq.avatar(initials: "HB", author: [Bavinck], q), bq.avatar(initials: "AK", author: [Kuyper], q)), columns: 2)
#bq.hand(author: [Bavinck], q)
#bq.poetry(author: [Salmo 23])[Jehová es mi pastor; \ nada me faltará.]
#bq.callout(title: [Ojo], variant: "warn")[Una advertencia.]
#bq.timeline([1854], [Nace Herman Bavinck.])
#bq.parallel(language: "greek", reference: [Juan 1:1], [Ἐν ἀρχῇ ἦν ὁ λόγος], [En el principio era el Verbo])
#bq.parallel(language: "hebrew", reference: [Gn 1:1], [בְּרֵאשִׁית בָּרָא], [En el principio creó])
#bq.editorial(theme: "night", accent: rgb("#ff5a1f"), size: 40pt, author: [Otro tema], q)
#bq.frame(kind: "hard", q)
#bq.frame(kind: "glass", q)
#bq.attribution(author: [A], work: [B], mode: "mono")
