// ─────────────────────────────────────────────────────────────
//  timepiece.typ — el preset `timepiece`: calendarios y relojes de WallTypst
//
//  timepiece = plain (scaffold) + estas reglas. Una variante por preset de WallTypst:
//
//    variant           WallTypst           qué es
//    "month" (auto)    calendario          calendario a la derecha, papel claro
//    "month-verse"     verso-calendario    calendario arriba y verso abajo, verde noche con curvas
//    "digital"         reloj               hora tipográfica enorme y fecha, negro grafito
//    "analog"          reloj-analogico     esfera de filetes, índices de imprenta
//    "daylight"        hora-del-dia        cielo por franjas según la hora, astro, verso y hora al centro
//    "lords-day"       dia-del-senor       el nombre del día cruza lo alto; el domingo, «Día del Señor» sobre vino
//    "hour"            cartel-hora         la hora en condensada gigante, tono sobre tono; fecha y verso arriba
//                                          (se ignora el prefijo `cartel`)
//
//  Elementos que reconoce (elements.typ): calendar (year, month, today, marks, week, cell),
//  clock (time, date, style, show-time), verse + work (la referencia), brand. Opciones: margin.
//
//    #timepiece(artboard: (1920, 1080))[
//      #calendar(year: 2026, month: 12, today: 3,
//        marks: ((day: 6, label: "Santa Cena"), (day: 13, label: "Reunión de oración"), 24, 25))
//    ]
//    #timepiece(variant: "month-verse", artboard: (1920, 1080))[
//      #calendar(year: 2026, month: 11, today: 19, marks: ((day: 29, label: "Santa Cena"),))
//      #verse[Es por la misericordia de Jehová que no somos consumidos…]
//      #work[Lamentaciones 3:22–23  ·  RV1909]
//    ]
//    #timepiece(variant: "digital", artboard: (1920, 1080))[#clock(time: "21:07", date: "2026-11-22")]
//    #timepiece(variant: "analog",  artboard: (1920, 1080))[#clock(time: "21:07", date: "2026-11-22")]
//    #timepiece(variant: "daylight", artboard: (1920, 1080))[
//      #clock(time: "09:48", date: "2026-11-19")
//      #verse[…]  #work[Lamentaciones 3:22–23  ·  RV1909]
//    ]
//
//  La franja (daylight) y el día de la semana (lords-day) se derivan de `clock(time:, date:)`:
//  el preset los calcula, no hay entradas ocultas. La retícula (columnas × filas, zona segura,
//  sangrado) es `modules/grid`, extraída de WallTypst.
//
//  WallTypst → V2 (una línea por clave de los TOML):
//    [[layers]] plano color=paper|bg  → el papel del tema (`paper`)
//    [[layers]] ruido                 → recurso `grain`: aún no existe; se dibuja siempre
//    [[layers]] gradiente (digital)   → motor: superbg `gradiente`
//    [[layers]] curvas topo (month-verse) → modules/topography, copia de v1 (antes candidato a un
//                                       módulo `topography`); cumbres = rango [2,4] se
//                                       resolvió con semilla 1 → 3
//    [[layers]] vignette (month-verse)→ motor: superbg `vignette`
//    [colors] paper/ink/accent/muted  → tema: paper, ink, accent; `muted` es `quiet`
//    [fonts]                          → display, body (cada variante, las suyas)
//    [[blocks]] kind=calendar         → `#calendar(...)`
//    [[blocks]] kind=clock            → `#clock(time:, date:, style:)`; `time = false` → show-time: false
//    [[blocks]] kind=verse            → `#verse[…]` y `#work[…]` (la referencia con la versión;
//                                       WallTypst la armaba «ref  ·  versión»)
//    position / at / dy / margin      → la colocación es del variant
//    cell, month-size, size, gap…     → valores de la variante (en k de WallTypst)
//    *-color (sunday, head, tick, hand…) → el tema, no opciones
//    rule=below | rule=between        → el filete bajo el mes / entre verso y referencia
//    muestras                         → harness: las llamadas de arriba
//
//  Sin `time` el reloj no dibuja la hora (como WallTypst sin `now`); `date` sin dar es hoy.
//  `year`/`month` por defecto son los de hoy; `today` solo se marca si el mes es el actual.
//  V2 no tiene capa de datos: nada se lee de un JSON.
//
//  Escala: k = lado corto / 1000, la de WallTypst (no la u de V2, que es /1080), para
//  poder medir la paridad.
// ─────────────────────────────────────────────────────────────

#import "/src/plain/scaffold.typ": scaffold
#import "/src/frame.typ": frame
#import "/src/core/parts.typ": read-parts
#import "/src/modules/color/palettes/contrast.typ": contrast
#import "/src/modules/superbg/lib.typ": superbg
#import "/src/modules/topography/topography.typ" as topography
#import "/src/modules/grid/grid.typ": layout-grid
#import "/src/modules/typography/typography.typ": glitcher
#import "/src/modules/i18n/i18n.typ" as i18n
#import "/src/modules/clock/clock.typ" as clock-lib
#import "/src/modules/calendar/calendar.typ" as calendar-lib
#import "/src/core/blocks.typ": verse-block, in-cell
#import "/src/modules/helpers/helpers.typ": legible, aspect, pick

#let _themes = (
  default: (
    paper: rgb("#f3efe7"),
    ink: rgb("#24211d"),
    quiet: rgb("#857c70"),
    accent: rgb("#9c3a24"),
  ),
  month-verse: (
    paper: rgb("#15201c"),
    ink: rgb("#e7e2d4"),
    quiet: rgb("#8f9a8a"),
    accent: rgb("#d2a85a"),
  ),
  digital: (
    paper: rgb("#121417"),
    ink: rgb("#c9c4ba"),
    quiet: rgb("#c9c4ba"),
    accent: rgb("#d98b5f"),
  ),
  hour: (
    paper: rgb("#10201f"),
    ink: rgb("#ece5d6"),
    accent: rgb("#e2a65b"),
    tone: rgb("#183130"),
  ),
  analog: (
    paper: rgb("#e7e4dd"),
    ink: rgb("#1d1c1a"),
    quiet: rgb("#77736b"),
    accent: rgb("#d04a2a"),
  ),
)

// el calendario y el reloj son módulos; aquí solo se les pasan el tema y las fuentes del contexto
#let _calendar(ctx, props, k, ..opts) = calendar-lib.month(props, k, paper: ctx.tm.paper, ink: ctx.tm.ink,
  accent: ctx.tm.accent, muted: ctx.tm.quiet, font: ctx.font, ..opts)
#let _clock(ctx, props, k, style, ..opts) = clock-lib.readout(props, k, style, paper: ctx.tm.paper, ink: ctx.tm.ink,
  accent: ctx.tm.accent, muted: ctx.tm.quiet, font-of: ctx.font, ..opts)

// la fecha de `clock`: un datetime, "AAAA-MM-DD" o (sin dar) hoy
#let _date(props) = clock-lib.parse-date(props.at("date", default: none))

// el cielo de `daylight`: la franja de `clock-lib.sky` según la hora de `clock`
#let _sky(props) = clock-lib.sky(props.at("time", default: "12:00"))

// dia-del-senor: el domingo, vino; los demás días, papel. Colores de `vars.tema`.
#let _is-sunday(props) = _date(props).weekday() == 7
#let _lords-theme(props) = if _is-sunday(props) {
  (paper: rgb("#5b1726"), ink: rgb("#f6ede0"), accent: rgb("#e2b45c"), tone: rgb("#7a2435"))
} else {
  (paper: rgb("#f1ede5"), ink: rgb("#22201d"), accent: rgb("#6f6a62"), tone: rgb("#d9d1c2"))
}

#let _rules(ctx, margin, variant) = {
  let part(k) = ctx.parts.at(k, default: none)
  let (width, height) = (ctx.width, ctx.height)
  let k = calc.min(width, height) / 1000
  let L(v) = v * k
  let props-of(name) = { let p = part(name); if p == none { (:) } else { p.props } }
  let landscape = width > height
  let is-ultrawide = width / height > 2
  let size = (width / 1pt, height / 1pt)

  if variant == "month" {
    // el grano de papel: recurso que aún no existe, se dibuja siempre
    place(top + left, superbg(((kind: "noise", color: rgb("#5a4a30"), opacity: 5%),), size: size))
    let block = _calendar(ctx, props-of("calendar"), k, year-scale: 0.4)
    place(if landscape { right + horizon } else { center + horizon }, dx: if landscape { -L(margin) } else { 0pt }, block)
  } else if variant == "month-verse" {
    // curvas de nivel y viñeta; semilla de WallTypst: seed·7 + índice de capa (1) = 8
    let field = (topography.field)("topo", slides: 1, artboard: size, seed: 8, color: rgb("#a7b89c"),
      thickness: L(1), opacity: 12%, spacing: 26 * k / 1pt, peaks: 3)
    place(top + left, (topography.window)(field, 0))
    place(top + left, superbg(((kind: "vignette", color: black, intensity: 45%),), size: size))

    let col = if is-ultrawide { 0.74 } else if landscape { 0.69 } else { 0.14 }
    let dy = if landscape { 100 } else { 160 }
    let cal = _calendar(ctx, props-of("calendar"), k, cell: if landscape { 48 } else { 66 }, month-size: if landscape { 50 } else { 70 },
      gap: 16, rule: false, legend: false, today-fill: ctx.tm.accent)
    place(top + left, dx: col * width, dy: L(dy), cal)

    let v = part("verse")
    if v != none {
      let work = part("work")
      let ref = if work == none { none } else { work.body }
      let verse = verse-block(ctx, v.body, ref, k, width: if landscape { 520 } else { 760 }, height: if landscape { 300 } else { 560 },
        size: 40, min-size: 24, ratio: 1.5, leading: 0.36, ref-weight: 500, ref-tracking: 0.16, ref-step: 3, ref-min: 18,
        ref-color: ctx.tm.accent, gap: 20, rule: true)
      context {
        let hh = measure(verse).height
        place(top + left, dx: col * width, dy: height - hh - L(dy), verse)
      }
    }
  } else if variant == "digital" {
    place(top + left, superbg((
      (kind: "gradient", style: "linear", from: rgb("#1a1d22"), to: rgb("#0d0e10"), angle: 90deg),
      (kind: "noise", color: white, opacity: 5%),
    ), size: size))
    let block = _clock(ctx, props-of("clock"), k, "digital")
    place(bottom + right, dx: -L(100), dy: -L(110), block)
  } else if variant == "analog" {
    place(top + left, superbg(((kind: "noise", color: black, opacity: 4%),), size: size))
    let block = _clock(ctx, props-of("clock"), k, "analog", size: 540, date-step: 5, date-min: 20, date-weight: 500,
      date-tracking: 0.2, date-color: ctx.tm.quiet, gap: 40, font: "Instrument Sans", date-font: "Instrument Sans", align-to: center)
    let fx = if is-ultrawide { 0.76 } else if landscape { 0.72 } else { 0.5 }
    let fy = if landscape { 0.48 } else { 0.42 }
    context {
      let m = measure(block)
      place(top + left, dx: fx * width - m.width / 2, dy: fy * height - m.height / 2, block)
    }
  } else if variant == "daylight" {
    let ku = k / 1pt
    let asp = aspect(width, height)
    let sky = _sky(props-of("clock"))
    let cell = layout-grid(width / 1pt, height / 1pt, ku, (
      columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 10, vertical: 14), asp),
      gutter: 24, margin: pick((landscape: 90, vertical: 60), asp), safe: "desktop"))
    // cielo: gradiente alto → bajo, astro, el suelo (velo del 35 %) y el horizonte (filete al 40 %)
    place(top + left, superbg(((kind: "gradient", from: ctx.tm.paper, to: ctx.tm.low, angle: 90deg),), size: size))
    let r = L(70)
    place(top + left, dx: pick((landscape: 0.9, ultrawide: 0.88, vertical: 0.8), asp) * width - r, dy: sky.height * height - r,
      circle(radius: r, fill: ctx.tm.sun))
    place(top + left, dy: 0.78 * height, rect(width: L(9999), height: L(9999), fill: ctx.tm.paper.transparentize(65%)))
    place(top + left, line(start: (0pt, 0.78 * height), end: (width, 0.78 * height),
      stroke: (paint: ctx.tm.ink.transparentize(60%), thickness: L(1.2), cap: "butt")))

    let v = part("verse")
    if v != none {
      let work = part("work")
      let c = cell(pick((landscape: (col: 3, span: 7, row: 1, rows: 5), ultrawide: (col: 5, span: 8, row: 1, rows: 5),
        vertical: (col: 1, span: 6, row: 3, rows: 6)), asp))
      in-cell(c, "center", verse-block(ctx, v.body, if work == none { none } else { work.body }, k, width: c.w / ku, height: c.h / ku,
        margin-x: 0, margin-y: 0, size: 62, min-size: 32, weight: 500, style: "italic", leading: 0.3, font: "Cormorant Garamond",
        ref-font: "Hanken Grotesk", ref-tracking: 0.16, ref-step: 3.6, ref-min: 18, ref-color: ctx.tm.ink, gap: 34, align-to: center))
    }
    let c = cell(pick((landscape: (col: 5, span: 4, row: 9, rows: 1), ultrawide: (col: 7, span: 4, row: 9, rows: 1),
      vertical: (col: 2, span: 4, row: 12, rows: 1)), asp))
    in-cell(c, "top", _clock(ctx, props-of("clock"), k, "digital", size: 40, weight: 300, tracking: 0.1, date-step: 1.6, date-min: 16,
      date-weight: 400, date-tracking: 0.2, date-color: ctx.tm.ink, gap: 8, font: "Hanken Grotesk", date-font: "Hanken Grotesk", align-to: center))
  } else if variant == "lords-day" {
    let ku = k / 1pt
    let asp = aspect(width, height)
    let cell = layout-grid(width / 1pt, height / 1pt, ku, (
      columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 10, vertical: 14), asp),
      gutter: 24, margin: pick((landscape: 80, vertical: 56), asp), safe: "desktop"))
    let props = props-of("clock")
    let sunday = _is-sunday(props)

    // el nombre del día (o «Día del Señor») a todo el ancho, sangrando a los lados
    let c = cell((row: 1, rows: 4, bleed: "x"))
    let title = upper(if sunday { "Día del Señor" } else { i18n.day-name("es", _date(props).weekday()) })
    place(top + left, dx: c.x * 1pt, dy: c.y * 1pt, box(width: c.w * 1pt, height: c.h * 1pt, context {
      let t = glitcher.line(title, c.w * 1pt, c.h * 1pt, ((color: if sunday { ctx.tm.ink } else { ctx.tm.tone }),), k, font: (ctx.font)("Bebas Neue"))
      place(top + left, dx: L(24), dy: c.h * 1pt / 2 - measure(t).height / 2, t)
    }))

    let c = cell(pick((landscape: (col: 3, span: 10, row: 5, rows: 1), ultrawide: (col: 5, span: 12, row: 5, rows: 1),
      vertical: (col: 1, span: 6, row: 5, rows: 1)), asp))
    in-cell(c, "top-left", _clock(ctx, props, k, "digital", show-time: false, size: 200, date-font: "Hanken Grotesk", date-weight: 600,
      date-step: 4.2, date-min: 20, date-tracking: 0.22, date-color: ctx.tm.accent, gap: 24, align-to: left))

    let v = part("verse")
    if v != none {
      let work = part("work")
      let c = cell(pick((landscape: (col: 3, span: 8, row: 6, rows: 5), ultrawide: (col: 5, span: 9, row: 6, rows: 5),
        vertical: (col: 1, span: 6, row: 6, rows: 8)), asp))
      in-cell(c, "top-left", verse-block(ctx, v.body, if work == none { none } else { work.body }, k, width: c.w / ku, height: c.h / ku,
        margin-x: 0, margin-y: 0, size: 58, min-size: 30, leading: 0.28, font: "DM Serif Display", ref-font: "Hanken Grotesk",
        ref-weight: 600, ref-tracking: 0.18, ref-step: 3.4, ref-min: 18, ref-color: ctx.tm.accent, gap: 32, align-to: left))
    }
  } else if variant == "hour" {
    let asp = aspect(width, height)
    let props = props-of("clock")
    let time = props.at("time", default: none)
    // la hora en condensada gigante, tono sobre tono, sangrando por abajo a todo el ancho
    if time != none {
      let g(sz) = text(font: (ctx.font)("Bebas Neue"), size: sz, weight: "regular", fill: ctx.tm.tone,
        top-edge: "bounds", bottom-edge: "bounds", time)
      context {
        let s0 = L(900)
        let target = pick((landscape: 1.0, ultrawide: 0.8, vertical: 1.04), asp) * width
        let sz = calc.min(s0 * (target / measure(g(s0)).width), L(1500))
        let b = g(sz)
        let m = measure(b)
        place(top + left, dx: 0.5 * width - m.width / 2, dy: height - m.height + L(110), b)
      }
    }
    place(top + left, superbg(((kind: "noise", color: white, opacity: 4%),), size: size))
    place(top + right, dx: -L(90), dy: L(90), _clock(ctx, props, k, "digital", show-time: false, size: 200, date-font: "Hanken Grotesk",
      date-weight: 600, date-step: 4.4, date-min: 20, date-tracking: 0.2, date-color: ctx.tm.accent, gap: 24, align-to: right))
    let v = part("verse")
    if v != none {
      let work = part("work")
      place(top + right, dx: -L(90), dy: L(150), verse-block(ctx, v.body, if work == none { none } else { work.body }, k,
        width: pick((landscape: 760, vertical: 880), asp), height: pick((landscape: 300, vertical: 560), asp), margin-x: 90, margin-y: 150,
        size: 52, min-size: 28, leading: 0.26, font: "DM Serif Display", ref-font: "Hanken Grotesk", ref-weight: 600,
        ref-tracking: 0.16, ref-step: 3, ref-min: 18, ref-color: ctx.tm.accent, gap: 18, align-to: right))
    }
  }
  if ctx.brand != none { place(bottom + left, dx: L(margin), dy: -L(margin), ctx.brand) }
}

#let variants = ("month", "month-verse", "digital", "analog", "daylight", "lords-day", "hour")

#let make(
  body,
  artboard: (1080, 1350),
  theme: auto,
  accent: auto,
  brand: none,
  fonts: auto,
  variant: "month",
  margin: 120,
  ..elements,
) = {
  let variant = if variant == auto { "month" } else { variant }
  assert(variant in variants, message: "timepiece: unknown variant " + repr(variant) + " (available: " + variants.join(", ") + ")")
  // el tema por defecto: fijo, o derivado de `clock` (la franja del día, el día de la semana)
  let clock = read-parts(body, known: ("clock",)).parts.at("clock", default: none)
  let clock = if clock == none { (:) } else { clock.props }
  let (default-theme, extra-roles) = if variant == "daylight" {
    let sky = _sky(clock)
    ((paper: sky.high, ink: sky.ink, accent: none, low: sky.low, sun: sky.sun), ("low", "sun"))
  } else if variant == "lords-day" {
    (_lords-theme(clock), ("tone",))
  } else if variant == "hour" {
    (_themes.hour, ("tone",))
  } else {
    (_themes.at(if variant == "month" { "default" } else { variant }), ())
  }
  scaffold(
    body,
    artboard: artboard,
    theme: theme,
    accent: accent,
    brand: brand,
    fonts: fonts,
    default-theme: default-theme,
    default-fonts: none,
    extra-roles: extra-roles,
    known: ("calendar", "clock", "verse", "work", "brand"),
    fn: "timepiece",
    elements: elements,
    rules: ctx => _rules(ctx, margin, variant),
  )
}

// El preset y su frame: una línea, sin firma propia.
#let preset = (name: "timepiece", make: make, variants: variants, artboard: (1920, 1080))
#let timepiece = frame.with(preset: preset)
