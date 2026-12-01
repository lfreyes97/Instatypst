// ─────────────────────────────────────────────────────────────
//  modules/i18n — nombres de meses y días por idioma
//
//  Hoy solo `es`. Un idioma es un diccionario en `languages`; agregar otro es
//  agregar una entrada (DEUDA.md §5.3: el español es una capa, no un segundo conjunto
//  de nombres). No importa nada.
//
//    month-name(lang, month)            "enero" … "diciembre" (month: 1–12)
//    day-name(lang, weekday)            "lunes" … "domingo" (weekday: 1 = lunes … 7 = domingo, como `datetime.weekday()`)
//    day-initials(lang, monday-first:)  las siete iniciales; con `monday-first: false` empiezan en domingo
//    of-word(lang)                      «de» (como en «3 de 8»)
//    long-date(lang, d)                 «jueves 19 de noviembre»  (d: datetime)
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
  assert(lang in languages, message: "i18n: idioma desconocido " + repr(lang) + " (hay: " + languages.keys().join(", ") + ")")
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
