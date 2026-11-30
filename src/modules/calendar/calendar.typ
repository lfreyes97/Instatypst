// ─────────────────────────────────────────────────────────────
//  modules/calendar — un mes en cuadrícula, sin tema ni fuentes propias
//
//    month(props, k, paper:, ink:, accent:, muted:, font:, lang:, cell:, month-size:, gap:, rule:, legend:, today-fill:, year-scale:)
//
//  `props`: year, month (por defecto los de hoy), today (el día marcado; por defecto hoy si es el mes
//  actual), marks (días o `(day:, label:)`), week ("domingo" | "lunes"), cell. `k` es la unidad de
//  WallTypst (lado corto / 1000): `cell`, `month-size` y `gap` van en k. Los colores y `font` (una
//  función nombre → fuente) vienen de quien lo llama; no conoce el tema de Instatypst.
//  Depende de `helpers` (`legible`, `days-in-month`) e `i18n` (nombres). Salió de `timepiece`.
// ─────────────────────────────────────────────────────────────

#import "/src/modules/helpers/helpers.typ": legible, days-in-month
#import "/src/modules/i18n/i18n.typ"

// el calendario: devuelve el bloque. `cell` y `month-size` en k; `rule` pinta el filete bajo el mes
#let month(props, k, paper: white, ink: black, accent: red, muted: gray, font: n => n, lang: "es", cell: 64, month-size: 72, gap: 26, rule: true, legend: true, today-fill: auto, year-scale: 0.42) = {
  let L(v) = v * k
  let on(c, size) = legible(c, paper, ink, size)

  let today = datetime.today()
  let year = props.at("year", default: today.year())
  let month = props.at("month", default: today.month())
  let hoy = props.at("today", default: if year == today.year() and month == today.month() { today.day() } else { none })
  let marks = props.at("marks", default: ()).map(x => if type(x) == dictionary { x } else { (day: x) })
  let monday-first = props.at("week", default: "domingo") == "lunes"

  let cell = L(props.at("cell", default: cell))
  let fs = cell * 0.4
  let initials = i18n.day-initials(lang, monday-first: monday-first)
  let first = datetime(year: year, month: month, day: 1).weekday()
  let gap-days = if monday-first { first - 1 } else { calc.rem(first, 7) }
  let is-sunday(i) = if monday-first { calc.rem(i, 7) == 6 } else { calc.rem(i, 7) == 0 }

  let family-display = font("Fraunces")
  let family-body = font("Instrument Sans")
  let size-month = L(month-size)
  let fill-today = if today-fill == auto { ink } else { today-fill }

  let head = {
    let name = i18n.month-name(lang, month)
    let m = text(font: family-display, size: size-month, weight: 400, fill: on(ink, size-month), upper(name.slice(0, 1)) + name.slice(1))
    let y = text(font: family-body, size: size-month * year-scale, fill: on(muted, size-month * year-scale), str(year))
    box(width: 7 * cell, align(left, stack(dir: ltr, spacing: cell * 0.25, m, y)))
  }

  let weekdays = range(7).map(i => box(width: cell, height: cell * 0.7, align(center + horizon,
    text(font: family-body, size: fs * 0.78, tracking: 0.08em,
      fill: on(if is-sunday(i) { accent } else { muted }, fs * 0.78), initials.at(i)))))

  let on-disc = legible(paper, fill-today, ink, 0pt)
  let cells = range(gap-days).map(_ => box(width: cell, height: cell)) + range(1, days-in-month(year, month) + 1).map(d => {
    let i = gap-days + d - 1
    let marked = marks.any(x => x.day == d)
    let is-today = d == hoy
    let dot-color = if is-today { on-disc } else { accent }
    let num = text(font: family-body, number-width: "tabular", size: fs, weight: 500,
      fill: if is-today { on-disc } else if is-sunday(i) { on(accent, fs) } else { on(ink, fs) }, str(d))
    box(width: cell, height: cell, {
      if is-today { place(center + horizon, circle(radius: cell * 0.38, fill: fill-today)) }
      place(center + horizon, num)
      if marked { place(center + horizon, dy: cell * 0.3, circle(radius: cell * 0.045, fill: dot-color)) }
    })
  })
  let grid-days = grid(columns: (cell,) * 7, ..weekdays, ..cells)

  let line-rule = if rule { line(length: 7 * cell, stroke: L(1.2) + on(muted, 0pt)) }
  let notes = marks.filter(x => "label" in x).map(x => box(width: 7 * cell, align(left,
    text(font: family-body, size: fs * 0.82, fill: on(muted, fs * 0.82),
      [#text(number-width: "tabular", str(x.day))#h(0.8em)#x.label]))))
  let notes = if notes.len() > 0 and legend { stack(dir: ttb, spacing: fs * 0.5, ..notes) }

  stack(dir: ttb, spacing: L(gap), ..(head, line-rule, grid-days, notes).filter(x => x != none).map(x => align(left, x)))
}

