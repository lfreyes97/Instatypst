// ─────────────────────────────────────────────────────────────
//  superbg / prng.typ — PRNG determinista (LCG) para layouts (v1 azar.typ)
//  reproducibles: memphis, topo, malla. Sin estado, sin sorpresas.
// ─────────────────────────────────────────────────────────────

// Un paso del generador (módulo primo 2^31-1, constantes clásicas).
#let _lcg(seed) = calc.rem(1103515245 * seed + 12345, 2147483647)

// N floats en [0, 1) a partir de `seed`. Misma semilla = mismo layout.
#let _sequence(n, seed) = {
  let s = seed
  let out = ()
  for _ in range(n) {
    s = _lcg(s)
    out.push(s / 2147483647)
  }
  out
}
