// Los módulos se importan solos (sin lib ni core) y su API básica responde.
#import "/src/modules/validate/validate.typ": expect
#import "/src/modules/color/color.typ": resolve-theme, color-roles
#import "/src/modules/color/palettes.typ": palettes
#import "/src/modules/typography/fonts.typ": resolve-fonts, font-roles
#import "/src/modules/typography/typography.typ": typeset, text-roles

#let tm = resolve-theme((paper: "tw4-stone-50", ink: "tw4-stone-950"), (paper: white, ink: black, accent: red))
#assert(color-roles.all(r => r in tm), message: "color: el tema resuelto trae los cinco roles")
#assert(type(palettes.tw4.get("amber", "400")) == color, message: "color: catálogo tw4")
#let fs = resolve-fonts("suizo", "suizo")
#assert(type(fs) == dictionary, message: "typography: la pareja suizo se resuelve")
#assert("display" in font-roles and "prose" in text-roles, message: "typography: roles")
ok

#import "/src/modules/topography/topography.typ" as topography
#import "/src/modules/grid/grid.typ": reticula
#assert("topo" in topography.tipos, message: "topography: la familia topo")
#assert(type(reticula) == function, message: "grid: reticula")
#import "/src/modules/typography/typography.typ": glitcher
#assert(type(glitcher.line) == function and type(glitcher.azar) == function, message: "typography: glitcher")
#import "/src/modules/helpers/helpers.typ" as helpers
#assert(helpers.pick((apaisado: 1, vertical: 2), helpers.aspect(10, 20)) == 2, message: "helpers: aspect y pick")
#assert(helpers.azar("k", 1) == glitcher.azar("k", 1) and helpers.rango("k", 1, 5) in range(1, 6), message: "helpers: azar")
