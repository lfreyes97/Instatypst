// Los módulos se importan solos (sin lib ni core) y su API básica responde.
#import "/src/modules/validate/validate.typ": expect
#import "/src/modules/color/color.typ": resolve-theme, color-roles
#import "/src/modules/color/palettes.typ": palettes
#import "/src/modules/typography/fonts.typ": resolve-fonts, font-roles
#import "/src/modules/typography/typography.typ": typeset, text-roles

#let tm = resolve-theme((paper: "tw4-stone-50", ink: "tw4-stone-950"), (paper: white, ink: black, accent: red))
#assert(color-roles.all(r => r in tm), message: "color: el tema resuelto trae los cinco roles")
#assert(type(palettes.tw4.get("amber", "400")) == color, message: "color: catálogo tw4")
#let fs = resolve-fonts("swiss", "swiss")
#assert(type(fs) == dictionary, message: "typography: la pareja suizo se resuelve")
#assert("display" in font-roles and "prose" in text-roles, message: "typography: roles")
ok

#import "/src/modules/topography/topography.typ" as topography
#import "/src/modules/grid/grid.typ": layout-grid
#assert("topo" in topography.kinds, message: "topography: la familia topo")
#assert(type(layout-grid) == function, message: "grid: layout-grid")
#import "/src/modules/typography/typography.typ": glitcher
#assert(type(glitcher.line) == function and type(glitcher.random) == function, message: "typography: glitcher")
#import "/src/modules/typography/typography.typ": effects
#assert(type(effects.halo) == function and type(effects.layers) == function and type(effects.band) == function and type(effects.hard-split(colors: (red, blue))) == gradient, message: "typography: effects")
#import "/src/modules/helpers/helpers.typ" as helpers
#assert(helpers.pick((landscape: 1, vertical: 2), helpers.aspect(10, 20)) == 2, message: "helpers: aspect y pick")
#assert(helpers.random("k", 1) == glitcher.random("k", 1) and helpers.random-between("k", 1, 5) in range(1, 6), message: "helpers: random")
#import "/src/modules/i18n/i18n.typ" as i18n
#assert(i18n.month-name("es", 11) == "noviembre" and i18n.day-name("es", 7) == "domingo", message: "i18n: nombres")
#assert(i18n.day-initials("es", monday-first: false).first() == "D" and helpers.days-in-month(2026, 2) == 28, message: "i18n: iniciales; helpers: days-in-month")
#assert(i18n.long-date("es", datetime(year: 2026, month: 11, day: 19)) == "jueves 19 de noviembre", message: "i18n: fecha larga")
#import "/src/modules/clock/clock.typ" as clock
#assert(clock.to-minutes("09:48") == 588 and clock.parse-date("2026-11-19").weekday() == 4, message: "clock: minutos y fechas")
#assert(clock.sky("22:00").height == 0.24 and clock.sky("12:00").sun == rgb("#f4c44e"), message: "clock: cielo")
#import "/src/modules/calendar/calendar.typ" as calendar
#assert(type(calendar.month) == function and type(clock.readout) == function, message: "calendar y clock: month y readout")

// la API pública de recursos sale de lib con los nombres de v1
#import "/src/lib.typ" as lib
#assert(type(lib.fleurones.ornament) == function and type(lib.superbg.superbg) == function, message: "lib: fleurones y superbg")
#assert(lib.topography.kinds == lib.topography.kinds and type(lib.palettes.tw4.get("blue", 500)) == color, message: "lib: topography, palettes")
#assert("swiss" in (lib.pairings.names)() and type((lib.pairings.resolve)("swiss")) == dictionary, message: "lib: pairings")
#assert(type(lib.dropcap) == function and type(lib.ornate-dropcap) == function, message: "lib: dropcap")
#import "/src/modules/fleurones/fleurones.typ": orn
#assert(type(orn[close]) == content and type(orn[flower]) == content, message: "fleurones: orn")
#import "/src/modules/languages/languages.typ" as languages
#assert(type(languages.interlinear) == function and type(languages.lat[x]) == content, message: "languages")
#import "/src/resources/shapes/shapes.typ" as shapes
#assert(type(shapes.bubble) == function and type(shapes.blob) == function, message: "shapes")
#assert(type(shapes.bubble(side: "right")) == content and type(shapes.ribbon(notch: 10pt)) == content, message: "shapes: bubble y ribbon")
#for n in ("cloud", "note", "leaf", "speech") { assert(type(shapes.blob(n)) == content, message: "shapes.blob " + n) }
#import "/src/modules/blockquotes/blockquotes.typ" as blockquotes
#assert(type(blockquotes.editorial) == function and type(blockquotes.parallel) == function, message: "blockquotes")
