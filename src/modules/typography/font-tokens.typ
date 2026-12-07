// Copia de Instatypst-rework/src/font-tokens.typ (21 nov 2026), sin cambios en los valores.
// nix/catalog.nix lee de aquí la lista de fuentes permitidas para un writer.
// ─────────────────────────────────────────────────────────────
//  FONT-TOKENS — registro único de tipografías, verificado
//
//  Análogo a tokens.typ pero para fuentes: cada entrada es una fuente
//  individual de Fonts/, con el nombre de familia REAL que Typst resuelve
//  (no siempre coincide con el nombre de la carpeta — ver `note` cuando
//  aplica), si es variable, y sus ejes con rango verificado compilando
//  (`typst fonts --variants --font-path Fonts`), no adivinado.
//
//  Módulo hoja (sin imports) — lo importan font-pairings.typ y,
//  potencialmente, theme.typ, igual que tokens.typ (colores).
//
//  #import "font-tokens.typ": tokens, token, family
//  #family("fraunces")          // -> "Fraunces"
//  #token("fraunces").axes.wght // -> (100, 900)
//  ─────────────────────────────────────────────────────────────

#let tokens = (
  "abel": (family: "Abel", category: "display", variable: false),
  "adwaitamono-nerd": (
    family: "AdwaitaMono Nerd Font", category: "mono", variable: false,
    scripts: ("latin", "greek"),
    note: "compilación de Iosevka (Belleve Invis) con otros ajustes; es la mono del proyecto (47 MB). Sustituyó a Iosevka NF (1,2 GB) y ZedMono NF (705 MB), que eran la misma base. Griego politónico completo (cobertura y compilando)",
  ),
  "arimo": (
    family: "Arimo", category: "body", variable: true, axes: (wght: (400, 700)),
    scripts: ("latin", "greek", "hebrew"),
    note: "Google Fonts (OFL), sans con métricas de Arial. Griego politónico y hebreo completo (20 puntos y 31 taamim), verificado por cobertura y compilando; el eje es el de su METADATA, no se comprobó compilando",
  ),
  "baskervville": (family: "Baskervville", category: "body", variable: true, axes: (wght: (400, 700))),
  "bebas-neue": (family: "Bebas Neue", category: "display", variable: false),
  "bodoni-moda": (family: "Bodoni Moda", category: "display", variable: true, axes: (wght: (400, 900), opsz: (6, 96))),
  "bricolage-grotesque": (
    family: "Bricolage Grotesque 96pt", category: "body", variable: true,
    axes: (wght: (200, 800), opsz: (12, 96), wdth: (75, 100)),
    note: "el nombre \"Bricolage Grotesque\" a secas NO es variable — ver hallazgo en examples-variable-fonts.typ",
  ),
  "cardo": (
    family: "Cardo", category: "body", variable: false,
    scripts: ("latin", "greek", "hebrew"),
    note: "Google Fonts (OFL). Griego politónico completo y hebreo con los 24 puntos vocales (verificado por cobertura y compilando); el hebreo sale más oscuro que el resto del texto",
  ),
  "caveat": (family: "Caveat", category: "hand", variable: true, axes: (wght: (400, 700))),
  "cormorant": (family: "Cormorant", category: "display", variable: true, axes: (wght: (300, 700))),
  "cormorant-garamond": (family: "Cormorant Garamond", category: "body", variable: true, axes: (wght: (300, 700))),
  "dm-mono": (family: "DM Mono", category: "mono", variable: false),
  "dm-sans": (
    family: "DM Sans 9pt", category: "body", variable: true,
    axes: (wght: (100, 900), opsz: (9, 40)),
    note: "el variable real vive en \"DM Sans 9pt\", no en \"DM Sans\" (que es estático) — mismo patrón que Bricolage Grotesque",
  ),
  "dm-serif-display": (family: "DM Serif Display", category: "display", variable: false),
  "eb-garamond": (
    family: "EB Garamond 12", category: "body", variable: false,
    scripts: ("latin", "greek"),
    note: "griego politónico completo (cobertura y compilando). El bundle de Fonts/ solo trae los cortes numerados (08/12/SC); \"EB Garamond\" a secas solo resuelve si el sistema ya la tiene instalada aparte",
  ),
  "fraunces": (family: "Fraunces", category: "display", variable: true, axes: (wght: (100, 900), opsz: (9, 144), SOFT: (0, 100), WONK: (0, 1))),
  "gentium-book-plus": (
    family: "Gentium Book Plus", category: "body", variable: false,
    scripts: ("latin", "greek"),
    note: "Google Fonts (OFL), de SIL. Griego politónico completo (verificado por cobertura y compilando); NO tiene hebreo: el hebreo cae a otra fuente sin avisar",
  ),
  "gfs-didot": (
    family: "GFS Didot", category: "display", variable: false,
    scripts: ("latin", "greek"),
    note: "griego politónico auténtico (revival de un Didot griego del s. XIX) — ver src/idiomas.typ",
  ),
  "google-sans-flex": (family: "Google Sans Flex", category: "body", variable: true, axes: (wght: (100, 900), opsz: (6, 144), wdth: (50, 151), GRAD: (0, 100), ROND: (0, 100))),
  "googlesanscode-nf": (family: "GoogleSansCode NF", category: "mono", variable: false),
  "hanken-grotesk": (family: "Hanken Grotesk", category: "body", variable: true, axes: (wght: (100, 900))),
  "im-fell-double-pica": (family: "IM FELL Double Pica", category: "display", variable: false),
  "im-fell-double-pica-sc": (family: "IM FELL Double Pica SC", category: "display", variable: false),
  "im-fell-dw-pica-sc": (family: "IM FELL DW Pica SC", category: "display", variable: false),
  "im-fell-english": (family: "IM FELL English", category: "display", variable: false),
  "im-fell-english-sc": (family: "IM FELL English SC", category: "display", variable: false),
  "im-fell-french-canon-sc": (family: "IM FELL French Canon SC", category: "display", variable: false),
  "im-fell-great-primer": (family: "IM FELL Great Primer", category: "display", variable: false),
  "im-fell-great-primer-sc": (family: "IM FELL Great Primer SC", category: "display", variable: false),
  "im-fell-flowers-1": (family: "IM FELL FLOWERS 1", category: "ornament", variable: false),
  "im-fell-flowers-2": (family: "IM FELL FLOWERS 2", category: "ornament", variable: false),
  "instrument-sans": (family: "Instrument Sans", category: "body", variable: true, axes: (wght: (400, 700), wdth: (75, 100))),
  "inter": (
    family: "Inter", category: "body", variable: true, axes: (wght: (100, 900), opsz: (14, 32)),
    scripts: ("latin", "greek"),
    note: "griego politónico completo (cobertura y compilando)",
  ),
  "jost": (family: "Jost", category: "display", variable: true, axes: (wght: (100, 900))),
  "liga-sfmono-nerd": (family: "Liga SFMono Nerd Font", category: "mono", variable: false),
  "libertinus-serif": (
    family: "Libertinus Serif", category: "body", variable: false,
    scripts: ("latin", "greek", "hebrew"),
    note: "hebreo con niqqud (17 de 20 puntos) pero SIN taamim: la cantilación sale como cuadros vacíos. Para hebreo bíblico con cantilación, ver noto-serif-hebrew, cardo o tinos",
  ),
  "libre-baskerville": (family: "Libre Baskerville", category: "body", variable: true, axes: (wght: (400, 700))),
  "literata": (
    family: "Literata", category: "body", variable: true, axes: (wght: (200, 900), opsz: (7, 72)),
    scripts: ("latin", "greek"),
    note: "griego politónico completo (cobertura y compilando)",
  ),
  "marcellus": (family: "Marcellus", category: "display", variable: false),
  "noto-serif": (
    family: "Noto Serif", category: "body", variable: true, axes: (wght: (100, 900), wdth: (62.5, 100)),
    scripts: ("latin", "greek"),
    note: "griego politónico completo (cobertura y compilando); sin hebreo (para eso, noto-serif-hebrew)",
  ),
  "noto-serif-display": (
    family: "Noto Serif Display", category: "display", variable: true, axes: (wght: (100, 900), wdth: (62.5, 100)),
    scripts: ("latin", "greek"),
    note: "Google Fonts (OFL). Display con griego politónico completo (verificado por cobertura y compilando); los ejes son los de su METADATA, no se comprobaron compilando",
  ),
  "noto-sans-hebrew": (
    family: "Noto Sans Hebrew", category: "body", variable: true, axes: (wght: (100, 900), wdth: (62.5, 100)),
    scripts: ("latin", "hebrew"),
    note: "Google Fonts (OFL). Hebreo completo (20 puntos y 31 taamim), verificado por cobertura y compilando. NO tiene griego: cae a otra fuente sin avisar. Los ejes son los de su METADATA, no se comprobaron compilando",
  ),
  "noto-serif-hebrew": (
    family: "Noto Serif Hebrew", category: "body", variable: true, axes: (wght: (100, 900), wdth: (62.5, 100)),
    scripts: ("latin", "hebrew"),
    note: "Google Fonts (OFL). La mejor serif para hebreo bíblico entre las probadas: 20 puntos y 31 taamim, bien colocados (verificado por cobertura y compilando). NO tiene griego: cae a otra fuente sin avisar. Los ejes son los de su METADATA, no se comprobaron compilando",
  ),
  "orments": (
    family: "Orments", category: "ornament", variable: false,
    note: "fuente de dingbats — cada letra del alfabeto mapea a una floritura ornamental distinta, no a texto legible",
  ),
  "outfit": (family: "Outfit", category: "display", variable: true, axes: (wght: (100, 900))),
  "poppins": (family: "Poppins", category: "display", variable: false),
  "prata": (family: "Prata", category: "display", variable: false),
  "pt-sans": (family: "PT Sans", category: "body", variable: false),
  "public-sans": (family: "Public Sans", category: "body", variable: false),
  "readex-pro": (family: "Readex Pro", category: "body", variable: true, axes: (wght: (160, 700))),
  "syne": (family: "Syne", category: "display", variable: true, axes: (wght: (400, 800))),
  "tinos": (
    family: "Tinos", category: "body", variable: false,
    scripts: ("latin", "greek", "hebrew"),
    note: "Google Fonts (OFL según su METADATA; el repo no trae OFL.txt), serif con métricas de Times New Roman. Griego politónico y hebreo completo (20 puntos y 31 taamim), verificado por cobertura y compilando",
  ),
  "urbanist": (family: "Urbanist", category: "body", variable: true, axes: (wght: (100, 900))),
  "ysabeau": (family: "Ysabeau", category: "body", variable: true, axes: (wght: (100, 900))),
  "ysabeau-infant": (family: "Ysabeau Infant", category: "body", variable: true, axes: (wght: (100, 900))),
  "ysabeau-office": (family: "Ysabeau Office", category: "body", variable: true, axes: (wght: (100, 900))),
  "ysabeau-sc": (family: "Ysabeau SC", category: "display", variable: true, axes: (wght: (100, 900))),
  "zen-old-mincho": (family: "Zen Old Mincho", category: "display", variable: false),
)

#let token(key) = {
  if not (key in tokens) { panic("token de fuente desconocido: " + key + " — ver font-tokens.tokens.keys()") }
  tokens.at(key)
}

// Nombre de familia listo para pasar a text(font: ...)
#let family(key) = token(key).family

// Todas las claves de una categoría ("display" | "body" | "mono" | "hand" | "ornament")
#let by-category(cat) = tokens.keys().filter(k => tokens.at(k).category == cat)

// Todas las claves con cobertura verificada de un guion/escritura
// ("latin" | "greek" | "hebrew") — solo se declara `scripts` en los tokens
// donde de verdad se comprobó compilando; ausencia de la clave NO implica
// que la fuente carezca del guion, solo que no se verificó aquí.
#let by-script(script) = tokens.keys().filter(k => script in tokens.at(k).at("scripts", default: ("latin",)))
