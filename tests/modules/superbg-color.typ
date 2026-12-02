#import "/src/modules/superbg/lib.typ": contrast, is-aa, text-on
#assert(calc.abs(contrast(black, white) - 21) < 1e-9)
#assert(is-aa(black, white) and text-on(black) == white)
ok
