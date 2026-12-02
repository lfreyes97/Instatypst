// superbg: un patrón con tamaño no entero no falla (antes `range` exigía enteros).
#import "/src/modules/superbg/lib.typ": bg-pattern
#for p in ("dots", "grid") { bg-pattern(pattern: p, size: (1080.5, 1350.25)) }
ok
