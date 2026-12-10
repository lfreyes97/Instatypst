// ─────────────────────────────────────────────────────────────
//  modules/i18n — el español (y cualquier otro idioma) como capa sobre el núcleo inglés
//
//  No importa nada (lo importan calendar, clock y el paginador). Dos partes:
//
//  1 · Fechas. Un idioma es una entrada de `languages`; hoy solo `es`.
//    month-name(lang, month)            "enero" … "diciembre" (month: 1–12)
//    day-name(lang, weekday)            "lunes" … "domingo" (weekday: 1 = lunes … 7 = domingo, como `datetime.weekday()`)
//    day-initials(lang, monday-first:)  las siete iniciales; con `monday-first: false` empiezan en domingo
//    of-word(lang)                      «de» (como en «3 de 8»)
//    long-date(lang, d)                 «jueves 19 de noviembre»  (d: datetime)
//
//  2 · Nombres. `names.<lang>` dice, para cada nombre público inglés, sus alias en
//  ese idioma (el primero es el principal). Categorías:
//    presets      "suizo" → "swiss"            variants   por preset: quotation "luto" → "mourning"
//    elements     "etiqueta" → "tag"            artboards  "cuadrado" → "square"
//    themes       "noche" → "night"             pairings   "editorial-clasico" → "editorial-classic"
//    options      "formato" → "artboard", "tamano" → "size" (opciones de frame y de los presets
//                 y propiedades de los elementos)
//    values       por opción: border "completa" → "full", chain "ojivas" → "ogees", style "punto" → "dot"
//    roles        los de un tema en diccionario: (fondo: …) → (paper: …)
//    backgrounds  el catálogo de superbg: "papel-crema" → "cream-paper"
//  Los alias se comparan sin tildes ni mayúsculas («tamaño» = «tamano», «Título» = «titulo»).
//
//    translate(lang, category, name, preset:)   el nombre inglés; un nombre inglés válido pasa tal
//                                               cual; uno desconocido es un error que lista los alias
//    lookup(lang, category, name, preset:)      igual, pero `none` si no lo conoce
//    translate-args(lang, args)                 una llamada (`arguments` o diccionario de opciones)
//                                               con claves y valores en inglés: `arguments`
//    surface(lang, frame:, elements:, presets:) las funciones en ese idioma (`marco`, `suizo`,
//                                               `etiqueta`…) sobre el `frame` y los elementos dados
//    check(lang)                                los choques de la tabla (se comprueba al cargar)
//
//  El frame en español está en `es.typ` (encima de lib: `#import "/src/modules/i18n/es.typ": *`)
//  y `lib` exporta `es`, el mismo diccionario de funciones, para quien importe el paquete.
// ─────────────────────────────────────────────────────────────

#let languages = (
  es: (
    months: ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"),
    days: ("lunes", "martes", "miércoles", "jueves", "viernes", "sábado", "domingo"),
    // «3 de 8»
    of: "de",
    // «X» es la inicial convencional del miércoles
    initials: ("L", "M", "X", "J", "V", "S", "D"),
    long-date: (day, month, d) => day + " " + str(d.day()) + " de " + month,
  ),
)

#let _lang(lang) = {
  assert(lang in languages, message: "i18n: unknown language " + repr(lang) + " (available: " + languages.keys().join(", ") + ")")
  languages.at(lang)
}

#let month-name(lang, month) = _lang(lang).months.at(month - 1)
#let day-name(lang, weekday) = _lang(lang).days.at(weekday - 1)

#let day-initials(lang, monday-first: true) = {
  let i = _lang(lang).initials
  if monday-first { i } else { (i.last(),) + i.slice(0, 6) }
}

#let of-word(lang) = _lang(lang).of
#let long-date(lang, d) = (_lang(lang).long-date)(day-name(lang, d.weekday()), month-name(lang, d.month()), d)

// ── Nombres ─────────────────────────────────────────────────
// Fuente: spec/vocabulario.md (columna Español), spec/decisiones-traduccion.md y los nombres
// de v1 (commit 023694d, «names: the core and modules are named in English»). Cada entrada:
// nombre inglés: (alias principal, otros alias…). Sin tildes: se comparan normalizados.

#let names = (
  es: (
    frame: "marco",
    presets: (
      plain: ("lienzo",),
      swiss: ("suizo",),
      quotation: ("lamina-cita", "inscripcion", "epigrafe"),
      bauhaus: ("bauhaus",),
      blueprint: ("plano",),
      bands: ("franjas",),
      proof: ("demostracion",),
      mosaic: ("mosaico",),
      tiles: ("teselas",),
      leaves: ("hojas",),
      obituary: ("esquela",),
      folio: ("folio",),
      timeline: ("linea-tiempo", "linea-de-tiempo"),
      bordered-quote: ("cita-orlada",),
      bordered-chapter: ("capitulo-orlado",),
      bordered-question: ("pregunta-orlada",),
      event: ("evento",),
      contrast: ("contraste",),
      tip: ("consejo",),
      hinge: ("gozne",),
      stairs: ("escalera",),
      social-quote: ("cita-social",),
      // nombres provisionales en inglés (DEUDA.md): sus alias también lo son
      timepiece: ("almanaque",),
      display-type: ("cartel-tipografico", "tipografia-display", "anaglifo"),
      tableau: ("cuadro",),
      passage: ("pasaje",),
      tableboard: ("mesa",),
    ),
    // atajos de v1 que fijan algo más que el preset (v1 `liso` era plain, variante post)
    shortcuts: (
      liso: (preset: "plain", variant: "post"),
    ),
    variants: (
      plain: (post: ("liso", "publicacion")),
      quotation: (
        // de v1 (los nombres españoles de v1 siguen valiendo)
        illuminated: ("iluminado", "pergamino"), title-page: ("portada",), stone: ("piedra", "lapida"),
        epistle: ("epistola", "carta"), museum-label: ("cartela",), heavy: ("pesada", "hojas"), bauhaus: ("bauhaus",),
        arches: ("arcos",), swiss-grid: ("reticula", "malla"), bleed-rule: ("filete", "lineas"), aura: ("aura",),
        chalkboard: ("pizarra",), stained-glass: ("vitral",), mourning: ("luto",), sunrise: ("amanecer",),
        // de WallTypst (con el nombre de su plantilla)
        nocturne: ("noche", "verso-noche"), horizon: ("alba", "verso-alba"), marginalia: ("salmo", "salmo-columna", "apostillas"),
        parchment: ("apergaminado", "verso-pergamino"), ruler: ("regla", "escala-versiculos"),
        giant-mark: ("comilla-gigante", "cartel-cita"), paired-marks: ("comillas", "cita-eco", "cartel-cita-eco"),
        opening-mark: ("comilla",),
        // de blockquotes
        editorial: ("editorial",), accent-bar: ("barra",), tinted-bar: ("barra-tenida",), card: ("tarjeta",),
        opening: ("apertura",), pull-quote: ("cita-destacada", "sumario"), side-attribution: ("atribucion-lateral", "lateral"),
        handwritten: ("manuscrita",), poem: ("poema",),
      ),
      social-quote: (
        classic: ("clasico",), post: ("publicacion",), chat: ("mensaje",), editorial: ("editorial",),
        paper: ("papel",), chalkboard: ("pizarra",), clipping: ("recorte",), aura: ("aura",),
        minimal: ("minimal", "minimo"), underline: ("subrayado",),
      ),
      leaves: (flower: ("flor",), diagonal: ("diagonal",), pattern: ("patron",)),
      mosaic: (c: ("c",), u: ("u",), u-inverted: ("u-invertida",)),
      tableboard: (page: ("pagina",), cover: ("portada",), fluid: ("fluida", "fluido")),
      timepiece: (
        month: ("mes",), month-verse: ("mes-versiculo",), digital: ("digital",), analog: ("analogico",),
        daylight: ("luz-del-dia",), lords-day: ("dia-del-senor",), hour: ("hora",),
      ),
      tableau: (cross: ("cruz",), eclipse: ("eclipse",), void: ("vacio",), riso: ("riso",), arch: ("arco",)),
      display-type: (
        three-words: ("tres-palabras", "triple", "cartel-tres-tintas"), stacked: ("apilado", "cartel-capas-apilado"),
        stacked-outline: ("apilado-contorno", "contorno", "cartel-capas-contorno"), keyword: ("palabra-clave", "apilado-clave", "cartel-capas-clave"),
        color-bands: ("franjas-de-color", "franjas-suizas", "bandas-suizas"), glyph: ("glifo", "cartel-capas"), word: ("palabra", "cartel-capas-palabra"),
        giant-word: ("palabra-gigante", "escala", "cartel-capas-escala"), spine: ("lomo", "canto", "borde", "cartel-capas-canto"),
        fade: ("fundido", "degradado", "cartel-degrade"), initial: ("inicial", "cartel-inicial"), disc: ("disco", "circulo", "cartel-circulo"),
        overprint: ("sobreimpresion", "monograma", "cartel-monograma"), roman-numeral: ("numeral-romano", "romana"),
        twin-initial: ("inicial-gemela", "gemelas", "cartel-inicial-gemela"), twin-initial-sans: ("inicial-gemela-sans", "grotesca", "cartel-inicial-grotesca"),
        glyph-title: ("glifo-titulo", "cartel"),
      ),
    ),
    elements: (
      tag: ("etiqueta",),
      subhead: ("subtitulo",),
      headline: ("titular",),
      main: ("principal",),
      prose: ("prosa",),
      conclusion: ("conclusion", "remate"),
      quote: ("cita",),
      epigraph: ("epigrafe",),
      verse: ("verso",),
      footer: ("pie",),
      brand: ("marca",),
      numeral: ("cifra",),
      versus: ("versus", "contraste", "enfrentados"),
      list: ("lista",),
      date: ("fecha",),
      author: ("autor",),
      years: ("fechas", "anos"),
      occupation: ("cargo", "oficio"),
      work: ("obra",),
      call: ("llamada",),
      next: ("siguiente",),
      hint: ("pista",),
      handle: ("usuario",),
      coda: ("coda",),
      gloss: ("glosa",),
      note: ("nota",),
      caption: ("rotulo",),
      pivot: ("perno", "centro"),
      calendar: ("calendario",),
      clock: ("reloj",),
      glyph: ("glifo",),
      ruler: ("regla",),
      pager: ("paginador",),
    ),
    artboards: (
      portrait: ("retrato", "vertical"),
      square: ("cuadrado",),
      instagram: ("instagram",),
      story: ("historia",),
      twitter: ("twitter",),
      linkedin: ("linkedin",),
      desktop: ("escritorio", "pantalla"),
    ),
    themes: (
      swiss: ("suizo",),
      sheet: ("lamina", "hoja"),
      night: ("noche",),
      // los dos temas de las orlas (bordered-quote, -chapter, -question)
      wine: ("vino",),
      paper: ("papel",),
    ),
    pairings: (
      swiss: ("suizo",),
      editorial-classic: ("editorial-clasico",),
      editorial-expressive: ("editorial-expresivo",),
      modern-geometric: ("geometrico-moderno",),
      brutalist: ("brutalista",),
      warm-script: ("manuscrito-calido",),
      revival-vintage: ("revival-antiguo",),
      versatile-sans: ("sans-versatil",),
      editorial-reading: ("lectura-editorial",),
      scholarly: ("academico", "erudito"),
      scholarly-sans: ("academico-sans", "erudito-sans"),
    ),
    // Las opciones de frame y de los presets, y las propiedades de los elementos.
    options: (
      preset: ("preset", "plantilla"),
      variant: ("variante",),
      artboard: ("formato",),
      theme: ("tema",),
      accent: ("acento",),
      fonts: ("fuentes", "tipografia"),
      pager: ("paginador",),
      guides: ("guias",),
      margin: ("margen",),
      border: ("orla",),
      chain: ("cadena",),
      seed: ("semilla",),
      area: ("area",),
      anchor: ("ancla",),
      header: ("cabecera",),
      step: ("paso",),
      dir: ("direccion",),
      lang: ("idioma", "lengua"),
      orientation: ("orientacion",),
      layout: ("disposicion",),
      style: ("estilo",),
      initials: ("iniciales",),
      photo: ("foto",),
      quote-mark: ("comilla",),
      note-left: ("nota-izquierda",),
      note-right: ("nota-derecha",),
      verified: ("verificado",),
      metrics: ("metricas",),
      reply: ("respuesta",),
      angles: ("angulos",),
      positions: ("posiciones",),
      origin: ("origen",),
      start: ("inicio",),
      end: ("fin", "final"),
      fill: ("relleno",),
      highlight: ("resaltado",),
      major-every: ("maestra", "maestra-cada"),
      scale: ("escala",),
      sheet: ("pliego",),
      tile: ("tesela",),
      rule: ("filete",),
      rule-gap: ("separacion-filete",),
      lowercase: ("minusculas",),
      inner: ("interior",),
      symbol: ("simbolo",),
      vignette: ("vineta",),
      footer-vignette: ("vineta-pie",),
      texture: ("textura",),
      summit: ("cumbre",),
      side: ("lado",),
      ring-radius: ("radio-anillo",),
      hole-radius: ("radio-hueco",),
      thickness: ("grosor",),
      art-scale: ("escala-arte",),
      image: ("imagen",),
      veil: ("velo",),
      text-to: ("texto-hasta",),
      stretch: ("estirar",),
      text-margin: ("margen-texto",),
      // propiedades de los elementos y del paginador
      size: ("tamano", "cuerpo"),
      max-size: ("tamano-maximo",),
      min-size: ("tamano-minimo",),
      font: ("fuente",),
      weight: ("peso",),
      align: ("alineacion",),
      tracking: ("espaciado",),
      position: ("posicion",),
      time: ("hora",),
      current: ("actual",),
      index: ("indice",),
      reset: ("reiniciar",),
      today: ("hoy",),
      marks: ("marcas",),
      year: ("ano",),
      month: ("mes",),
      show-time: ("mostrar-hora",),
    ),
    values: (
      border: (
        full: ("completa",), top: ("arriba",), bottom: ("abajo",), top-bottom: ("arriba-abajo",),
        left: ("izquierda",), right: ("derecha",), sides: ("lateral", "laterales"), column: ("columna",),
        "none": ("ninguna",),
      ),
      chain: (
        ogees: ("ojivas",), cartouches: ("cartuchos",), foliage: ("follaje",), flowers: ("flores",),
        links: ("eslabones",), lattice: ("celosia",), braid: ("trenza",), damask: ("damasco",),
        embroidery: ("bordado",), rings: ("anillas",), fleurs-de-lis: ("lises",), tendrils: ("zarcillos",),
        lace: ("encaje",), hearts: ("corazones",), waves: ("ondas",), spirals: ("espirales",),
        chain-stitch: ("cadeneta",), crosslets: ("crucetas",), daisies: ("margaritas",), rosettes: ("rosetones",),
      ),
      // `style` del paginador y del reloj
      style: (
        fraction: ("fraccion",), padded: ("con-ceros",), of: ("de",), quiet: ("discreto",),
        dot: ("punto",), line: ("linea",), bar: ("barra",), digital: ("digital",), analog: ("analogico",),
      ),
    ),
    // los roles de un tema dado como diccionario: `tema: (fondo: …, tinta: …)`
    roles: (
      paper: ("fondo",), ink: ("tinta",), quiet: ("suave",), accent: ("acento",), guide: ("guia", "linea"),
      deep: ("hondo",), light: ("claro",),
      yellow: ("amarillo",), blue: ("azul",), mist: ("bruma",), crimson: ("carmesi",),
      accent-2: ("acento-2",), accent-3: ("acento-3",), accent-4: ("acento-4",),
    ),
    backgrounds: (
      plain-light: ("plano-claro",), sunrise: ("amanecer",), night: ("noche",), cream-paper: ("papel-crema",),
      neon-aura: ("neon-aura",), soft-editorial: ("editorial-suave",), subtle-grid: ("rejilla-sutil",),
      dots: ("puntos",), dark-photo: ("foto-oscura",), side-frame: ("marco-lateral",), glass-aura: ("vidrio-aura",),
      dusk-mesh: ("atardecer-malla",), night-wave: ("ola-nocturna",), light-wave: ("ola-clara",),
      topo-paper: ("topo-papel",), halftone-pop: ("halftone-pop",), memphis-party: ("memphis-fiesta",),
      dawn-rays: ("rayos-alba",), aurora: ("aurora",), old-paper: ("papel-viejo",),
      scanned-paper: ("papel-escaneado",), coffee-paper: ("papel-cafe",),
    ),
  ),
)

// Las categorías de primer nivel (las que `translate` acepta sin `preset:` ni `option:`).
#let categories = ("presets", "variants", "elements", "artboards", "themes", "pairings", "options", "values", "roles", "backgrounds")

// sin tildes ni mayúsculas; espacios y guiones bajos como guiones
#let _plain-letters = (
  "á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u", "ü": "u", "ñ": "n",
  "à": "a", "è": "e", "ì": "i", "ò": "o", "ù": "u",
)
#let _norm(s) = lower(s).clusters().map(c => _plain-letters.at(c, default: c)).join().replace(" ", "-").replace("_", "-")

// (alias: nombre inglés) de una tabla (inglés: (alias…)), y los choques
#let _reverse(table) = {
  let out = (:)
  let clashes = ()
  for (en, aliases) in table {
    for a in aliases {
      let k = _norm(a)
      if k in out and out.at(k) != en {
        clashes.push(k + " → " + out.at(k) + " / " + en)
      } else if k in table and k != en {
        // un alias que es otro nombre inglés de la misma categoría
        clashes.push(k + " → " + en + " (pero " + k + " ya es un nombre inglés)")
      } else {
        out.insert(k, en)
      }
    }
  }
  (index: out, clashes: clashes)
}

#let _names(lang) = {
  assert(lang in names, message: "i18n: no name table for language " + repr(lang) + " (available: " + names.keys().join(", ") + ")")
  names.at(lang)
}

// La tabla (inglés: (alias…)) de una categoría; `group` es el preset (variants) o la opción (values).
#let _table(lang, category, group: none) = {
  let t = _names(lang)
  assert(category in categories, message: "i18n: unknown category " + repr(category) + " (available: " + categories.join(", ") + ")")
  let t = t.at(category)
  if category in ("variants", "values") {
    if group == none { (:) } else { t.at(group, default: (:)) }
  } else { t }
}

// Los choques de un idioma: dentro de cada categoría, y entre opciones y elementos (las dos son
// claves de una llamada: `marco(autor: […], formato: "cuadrado")`).
#let check(lang) = {
  let t = _names(lang)
  let out = ()
  for c in ("presets", "elements", "artboards", "themes", "pairings", "options", "roles", "backgrounds") {
    out += _reverse(t.at(c)).clashes.map(x => c + ": " + x)
  }
  for (g, table) in t.variants { out += _reverse(table).clashes.map(x => "variants." + g + ": " + x) }
  for (g, table) in t.values { out += _reverse(table).clashes.map(x => "values." + g + ": " + x) }
  let keys = _reverse(t.options).index
  for (k, en) in _reverse(t.elements).index {
    if k in keys and keys.at(k) != en { out.push("options/elements: " + k + " → " + keys.at(k) + " / " + en) }
    if k in t.options and k != en { out.push("options/elements: " + k + " es una opción inglesa y alias de " + en) }
  }
  for (k, en) in keys {
    if k in t.elements and k != en { out.push("options/elements: " + k + " es un elemento inglés y alias de " + en) }
  }
  // los nombres de las funciones de `surface`: el frame, un atajo por preset, los atajos y los elementos
  let fns = (
    ((t.frame, "frame"),)
      + t.presets.pairs().map(((en, a)) => (_norm(a.first()), "preset " + en))
      + t.shortcuts.keys().map(k => (k, "shortcut " + k))
      + t.elements.pairs().map(((en, a)) => (_norm(a.first()), "element " + en))
  )
  let seen = (:)
  for (f, what) in fns {
    if f in seen { out.push("surface: " + f + " → " + seen.at(f) + " / " + what) } else { seen.insert(f, what) }
  }
  out
}

#for lang in names.keys() {
  let problems = check(lang)
  assert(problems == (), message: "i18n (" + lang + "): alias clashes: " + problems.join("; "))
}

// El nombre inglés, o `none` si `name` no es ni un alias ni un nombre inglés de la categoría.
#let lookup(lang, category, name, preset: none, option: none) = {
  let table = _table(lang, category, group: if category == "variants" { preset } else { option })
  let k = _norm(name)
  let idx = _reverse(table).index
  if k in idx { idx.at(k) } else if name in table { name } else { none }
}

#let _unknown(lang, category, name, group) = {
  let table = _table(lang, category, group: group)
  let where = if group == none { category } else { category + " of " + group }
  let aliases = table.values().flatten()
  let listing = if table.len() == 0 { " (no names in this group)" } else {
    " (" + lang + ": " + aliases.join(", ") + "; en: " + table.keys().join(", ") + ")"
  }
  "i18n (" + lang + "): unknown name " + repr(name) + " in " + where + listing
}

// El nombre inglés; un nombre desconocido es un error que dice cuáles hay.
#let translate(lang, category, name, preset: none, option: none) = {
  let r = lookup(lang, category, name, preset: preset, option: option)
  if r == none { panic(_unknown(lang, category, name, if category == "variants" { preset } else { option })) }
  r
}

// Un valor: traducido si es un alias, tal cual si no (para los que admiten más que nombres:
// un tema es también un diccionario, un formato un par, una pareja una familia suelta).
#let _soft(lang, category, value, preset: none, option: none) = {
  if type(value) != str { return value }
  let r = lookup(lang, category, value, preset: preset, option: option)
  if r == none { value } else { r }
}

// Una clave de una llamada: opción o elemento; si no es un alias se deja (el preset la rechaza
// con su propio mensaje si tampoco es inglesa).
#let _key(lang, k) = {
  let r = lookup(lang, "options", k)
  if r == none { r = lookup(lang, "elements", k) }
  if r == none { k } else { r }
}

// Una llamada con claves y valores en inglés. `args`: `arguments` o diccionario de opciones.
// `preset`: el preset ya conocido (el de un atajo), si la llamada no lo trae.
#let translate-args(lang, args, preset: none) = {
  let (pos, named) = if type(args) == dictionary { ((), args) } else { (args.pos(), args.named()) }
  let out = (:)
  for (k, v) in named { out.insert(_key(lang, k), v) }
  if "preset" in out and type(out.preset) == str { out.preset = translate(lang, "presets", out.preset) }
  let p = out.at("preset", default: preset)
  if "variant" in out and type(out.variant) == str and type(p) == str {
    let vt = _table(lang, "variants", group: p)
    out.variant = if vt.len() == 0 { out.variant } else { translate(lang, "variants", out.variant, preset: p) }
  }
  if "artboard" in out { out.artboard = _soft(lang, "artboards", out.artboard) }
  if "theme" in out {
    out.theme = if type(out.theme) == dictionary {
      let th = (:)
      for (k, v) in out.theme { th.insert(_soft(lang, "roles", k), v) }
      th
    } else { _soft(lang, "themes", out.theme) }
  }
  if "fonts" in out { out.fonts = _soft(lang, "pairings", out.fonts) }
  if "border" in out { out.border = _soft(lang, "values", out.border, option: "border") }
  if "chain" in out { out.chain = _soft(lang, "values", out.chain, option: "chain") }
  if "pager" in out and type(out.pager) == dictionary {
    let pg = (:)
    for (k, v) in out.pager { pg.insert(_key(lang, k), v) }
    if "style" in pg { pg.style = _soft(lang, "values", pg.style, option: "style") }
    out.pager = pg
  }
  if "style" in out and p == none { out.style = _soft(lang, "values", out.style, option: "style") }
  arguments(..pos, ..out)
}

// Las funciones de un idioma, sobre las inglesas: el frame, un atajo por preset (y los de
// `shortcuts`) y una función por elemento. `elements`: (tag: tag, …) inglés.
#let surface(lang, frame: none, elements: (:), presets: none) = {
  let t = _names(lang)
  let tr = args => translate-args(lang, args)
  let out = (:)
  out.insert(t.frame, (..args) => frame(..tr(args)))
  let known = if presets == none { t.presets.keys() } else { presets }
  for (en, aliases) in t.presets {
    if en in known {
      out.insert(_norm(aliases.first()), (..args) => frame(preset: en, ..translate-args(lang, args, preset: en)))
    }
  }
  for (name, fixed) in t.shortcuts {
    out.insert(name, (..args) => frame(..fixed, ..translate-args(lang, args, preset: fixed.preset)))
  }
  for (en, aliases) in t.elements {
    if en in elements {
      let f = elements.at(en)
      out.insert(_norm(aliases.first()), (..args) => f(..tr(args)))
    }
  }
  out
}
