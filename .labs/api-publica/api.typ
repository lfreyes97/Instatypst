// Propuesta: la API pública de recursos que `lib` exportaría (DEUDA.md §2.3).
// Los nombres son los de v1, para que `#import "@local/instatypst:0.1.0": fleurones` siga igual.
#import "/src/modules/fleurones/fleurones.typ" as fleurones
#import "/src/modules/superbg/lib.typ" as superbg
#import "/src/modules/topography/topography.typ" as topography
#import "/src/modules/color/palettes.typ": palettes
#import "/src/modules/typography/fonts.typ": resolve-fonts
#import "/src/modules/typography/font-pairings.typ": library as _pairings
#import "/src/resources/dropcaps/dropcaps.typ": capitular, capitular-ornamentada, inicial-ornamentada

// v1 llamaba `curvas` a lo que ahora es `topography`: el alias evita romper `curvas.campo`.
#let curvas = topography

// `pairings`: la biblioteca de parejas con la forma de v1 (`names`, `get`, `resolve`).
#let pairings = (
  library: _pairings,
  names: () => _pairings.keys(),
  get: name => { assert(name in _pairings, message: "pareja desconocida: " + name); _pairings.at(name) },
  resolve: name => resolve-fonts(name, name),
)
