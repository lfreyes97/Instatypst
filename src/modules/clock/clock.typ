// ─────────────────────────────────────────────────────────────
//  modules/clock — la lógica y la esfera de un reloj, sin tema ni fuentes
//
//  Todo recibe sus colores (y `font-of`, una función nombre → fuente) como argumentos: el módulo no conoce el tema de Instatypst
//  (salió de `timepiece`, donde dependía de `ctx`). Depende de `helpers` (`legible`) e `i18n`.
//
//    parse-date(d)            d: datetime, "AAAA-MM-DD" o none (hoy) → datetime
//    to-minutes("HH:MM")      minutos desde las 00:00
//    dial(hour, minute, d, ink:, accent:, muted:, minutes:)
//                             la esfera: índices de imprenta y dos agujas, con filetes; `d` es el diámetro
//    readout(props, k, style, paper:, ink:, accent:, muted:, font-of:, lang:, …)
//                             el reloj: hora (cifras o esfera) y fecha debajo; `props` lleva time, date, show-time
//    sky-bands                las cuatro franjas de WallTypst: (inicio, (cielo alto, cielo bajo, tinta, astro, altura del astro))
//    sky(time, bands:)        (high:, low:, ink:, sun:, height:) de la franja que rige a esa hora
//
//  Sobre `sky`: durante la hora siguiente al inicio de una franja WallTypst «interpola», pero sobre
//  arreglos su `mezclar` no mezcla: elige la franja anterior o la nueva según pasen o no de la mitad.
//  Aquí se replica ese comportamiento (DEUDA.md §6, `hora-del-dia`).
// ─────────────────────────────────────────────────────────────

#import "/src/modules/helpers/helpers.typ": legible
#import "/src/modules/i18n/i18n.typ"

#let parse-date(d) = {
  if d == none { datetime.today() } else if type(d) == str {
    let (y, mo, dd) = d.split("-").map(int)
    datetime(year: y, month: mo, day: dd)
  } else { d }
}

#let to-minutes(t) = { let (a, b) = t.split(":").map(int); a * 60 + b }

#let dial(hour, minute, d, ink: black, accent: red, muted: gray, minutes: true) = {
  let r = d / 2
  let pt(a, rr) = (r + rr * calc.cos(a), r + rr * calc.sin(a))
  let ticks = range(60).map(i => {
    let major = calc.rem(i, 5) == 0
    if not major and not minutes { return none }
    let a = i * 6deg - 90deg
    let l = if major { d * 0.075 } else { d * 0.03 }
    let r0 = r * 0.94
    place(top + left, line(start: pt(a, r0 - l), end: pt(a, r0),
      stroke: (paint: if major { ink } else { muted }, thickness: if major { d * 0.012 } else { d * 0.004 }, cap: "butt")))
  })
  let hand(a, len, w, c) = place(top + left, line(start: pt(a + 180deg, d * 0.07), end: pt(a, len), stroke: (paint: c, thickness: w, cap: "butt")))
  let ah = (calc.rem(hour, 12) + minute / 60) * 30deg - 90deg
  let am = minute * 6deg - 90deg
  box(width: d, height: d, {
    ticks.filter(x => x != none).join()
    hand(ah, r * 0.52, d * 0.034, ink)
    hand(am, r * 0.8, d * 0.022, ink)
    place(top + left, dx: r - d * 0.025, dy: r - d * 0.025, circle(radius: d * 0.025, fill: accent))
  })
}

// Cada franja: (cielo alto, cielo bajo, tinta, astro, altura del astro). Rige la última que ya empezó.
#let sky-bands = (
  ("05:30", ("#f3d6c1", "#fbeee2", "#3a2a2a", "#e8754a", 0.66)),
  ("10:00", ("#cfe2ee", "#f4f1ea", "#1d2a33", "#f4c44e", 0.3)),
  ("17:30", ("#3a2f55", "#e48a5a", "#fbf1e6", "#ffb35c", 0.7)),
  ("20:30", ("#0d1220", "#1c2438", "#e8e2d4", "#e8e2d4", 0.24)),
)

#let sky(time, bands: sky-bands) = {
  let now = to-minutes(time)
  let i = range(bands.len()).filter(j => to-minutes(bands.at(j).first()) <= now)
  let i = if i.len() == 0 { bands.len() - 1 } else { i.last() }
  let (start, val) = (bands.at(i).first(), bands.at(i).last())
  let prev = bands.at(calc.rem(i - 1 + bands.len(), bands.len())).last()
  let elapsed = calc.rem(now - to-minutes(start) + 1440, 1440)
  let v = if elapsed < 60 and elapsed / 60 < 0.5 { prev } else { val }
  (high: rgb(v.at(0)), low: rgb(v.at(1)), ink: rgb(v.at(2)), sun: rgb(v.at(3)), height: v.at(4))
}

// el reloj: hora (cifras o esfera) + fecha debajo. `size` y `gap` en k
#let readout(props, k, style, paper: white, ink: black, accent: red, muted: gray, font-of: n => n, lang: "es", size: 300, weight: 100, tracking: -0.02, date-step: 4.6, date-min: 22,
    date-weight: 400, date-tracking: 0.24, date-color: auto, gap: 26, font: "Outfit", date-font: "Outfit", align-to: right,
    show-time: auto) = {
  let L(v) = v * k
  let on(c, s) = legible(c, paper, ink, s)
  let s = L(size)
  let ds = calc.max(L(date-min), s / calc.pow(1.618, date-step))
  let dc = if date-color == auto { accent } else { date-color }
  let show-time = if show-time == auto { props.at("show-time", default: true) } else { show-time }
  let time = props.at("time", default: none)
  let date-line = text(font: font-of(date-font), size: ds, weight: date-weight, tracking: date-tracking * 1em,
    fill: on(dc, ds), upper(i18n.long-date(lang, parse-date(props.at("date", default: none)))))
  let face = if time == none or not show-time { none } else if style == "analog" {
    let (h, mi) = time.split(":").map(int)
    dial(h, mi, s, ink: ink, accent: accent, muted: muted)
  } else {
    text(font: font-of(font), size: s, weight: weight, tracking: tracking * 1em, fill: on(ink, s),
      number-width: "tabular", top-edge: "cap-height", bottom-edge: "baseline", time)
  }
  stack(dir: ttb, spacing: L(gap), ..(face, date-line).filter(x => x != none).map(x => align(align-to, x)))
}

