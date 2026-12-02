// ─────────────────────────────────────────────────────────────
//  superbg / core.typ — NIVEL 3: motor superbg() (dispatch de capas)
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _check-size, _normalizar
#import "solid.typ": bg-solid
#import "gradient.typ": bg-gradient
#import "spots.typ": bg-blob, bg-aura
#import "pattern.typ": bg-pattern, bg-vignette
#import "image-bg.typ": bg-image
#import "compose.typ": bg-frame, bg-glass
#import "mesh.typ": bg-mesh
#import "waves.typ": bg-waves
#import "topo.typ": bg-topo
#import "tramas.typ": bg-halftone, bg-rays
#import "memphis.typ": bg-memphis
#import "papel.typ": bg-paper, bg-coffee, bg-coffee-stain

// Dibuja UNA capa dict. `size` se propaga a las capas SVG que lo
// necesitan (aura/patrón/viñeta/frame). `theme` se reenvía para
// defaults (puente Instatypst sin importarlo).
#let _capa(c, size, theme) = {
  if type(c) != dictionary or "kind" not in c {
    panic("superbg: cada capa debe ser dict con `tipo` — recibido: " + repr(c))
  }
  let t = c.kind
  if t == "solid" {
    bg-solid(c.at("color", default: if theme != none and "colors" in theme { theme.colors.light } else { rgb("#f5f5f4") }), opacity: c.at("opacity", default: 100%))
  } else if t == "gradient" {
    bg-gradient(from: c.at("from", default: c.at("c1", default: none)), to: c.at("to", default: c.at("c2", default: none)), angle: c.at("angle", default: 135deg), kind: c.at("style", default: c.at("gradient-kind", default: "linear")), stops: c.at("stops", default: none), theme: theme)
  } else if t == "blob" {
    bg-blob(c.at("x", default: -200pt), c.at("y", default: -150pt), c.at("radius", default: 400), c.at("color", default: white), opacity: c.at("opacity", default: 20%))
  } else if t == "aura" {
    bg-aura(c.at("colors", default: auto), size: size, r: c.at("r", default: auto), blur: c.at("blur", default: auto), positions: c.at("positions", default: auto), panel: c.at("panel", default: none), panel-blur: c.at("panel-blur", default: auto), tint: c.at("tint", default: white), theme: theme)
  } else if t == "pattern" {
    bg-pattern(pattern: c.at("pattern", default: "dots"), color: c.at("color", default: none), background: c.at("background", default: none), step: c.at("step", default: 48), thickness: c.at("thickness", default: 1.5), radius: c.at("radius", default: 3), opacity: c.at("opacity", default: 18%), size: size, theme: theme)
  } else if t == "vignette" {
    bg-vignette(color: c.at("color", default: black), intensity: c.at("intensity", default: 35%), size: size)
  } else if t == "noise" {
    bg-pattern(pattern: "noise", color: c.at("color", default: white), background: c.at("background", default: none), opacity: c.at("opacity", default: 12%), size: size, theme: theme)
  } else if t == "image" {
    bg-image(c.at("path", default: c.at("path", default: none)), overlay: c.at("overlay", default: black), opacity: c.at("opacity", default: 45%), tint: c.at("tint", default: none), fit: c.at("fit", default: "cover"))
  } else if t == "frame" {
    bg-frame(c.at("left", default: auto), c.at("right", default: auto), center: c.at("center", default: white), margin: c.at("margin", default: 80pt), size: size, theme: theme)
  } else if t == "glass" {
    bg-glass(c.at("x", default: 80pt), c.at("y", default: 80pt), c.at("w", default: 920pt), c.at("h", default: 920pt), r: c.at("r", default: 24pt), tint: c.at("tint", default: white), edge: c.at("edge", default: auto), size: size)
  } else if t == "mesh" {
    bg-mesh(c.at("colors", default: auto), size: size, points: c.at("dots", default: auto), radii: c.at("radii", default: auto), blur: c.at("blur", default: auto), background: c.at("background", default: none), seed: c.at("seed", default: 7), theme: theme)
  } else if t == "waves" {
    bg-waves(c.at("colors", default: auto), background: c.at("background", default: white), size: size, amplitude: c.at("amplitude", default: 90), turns: c.at("turns", default: 2), phase: c.at("phase", default: 0), base: c.at("base", default: 0.62), gap: c.at("gap", default: 0.13), offset: c.at("offset", default: 0.9), anchor: c.at("anchor", default: "abajo"), layers: c.at("layers", default: auto), theme: theme)
  } else if t == "topo" {
    bg-topo(color: c.at("color", default: none), background: c.at("background", default: rgb("#fafaf9")), size: size, center: c.at("center", default: auto), rings: c.at("rings", default: 14), gap: c.at("gap", default: 46), wobble: c.at("wobble", default: 18), thickness: c.at("thickness", default: 1.6), opacity: c.at("opacity", default: 30%), seed: c.at("seed", default: 5), theme: theme)
  } else if t == "halftone" {
    bg-halftone(color: c.at("color", default: none), background: c.at("background", default: white), size: size, step: c.at("step", default: 36), r-max: c.at("r-max", default: 11), r-min: c.at("r-min", default: 1.2), direction: c.at("direction", default: "diagonal"), opacity: c.at("opacity", default: 100%), center: c.at("center", default: auto), theme: theme)
  } else if t == "rays" {
    bg-rays(color: c.at("color", default: none), background: c.at("background", default: white), size: size, n: c.at("n", default: 24), center: c.at("center", default: auto), opacity: c.at("opacity", default: 12%), theme: theme)
  } else if t == "memphis" {
    bg-memphis(colors: c.at("colors", default: auto), background: c.at("background", default: auto), size: size, density: c.at("density", default: 26), seed: c.at("seed", default: 3), thickness: c.at("thickness", default: 5), opacity: c.at("opacity", default: 85%), theme: theme)
  } else if t == "paper" {
    bg-paper(color: c.at("color", default: rgb("#efe4c8")), stain: c.at("stain", default: rgb("#8a6a3a")), stains: c.at("stains", default: 55%), fibers: c.at("fibers", default: 30%), grain: c.at("grain", default: 35%), rust: c.at("rust", default: 9), edges: c.at("edges", default: 40%), scan: c.at("scan", default: false), spine: c.at("spine", default: "izquierda"), coffee: c.at("coffee", default: 0), coffee-color: c.at("coffee-color", default: rgb("#8a5a2b")), seed: c.at("seed", default: 11), size: size)
  } else if t == "coffee" {
    bg-coffee(cups: c.at("cups", default: 2), drops: c.at("drops", default: 3), color: c.at("color", default: rgb("#8a5a2b")), intensity: c.at("intensity", default: 1), radius: c.at("radius", default: auto), seed: c.at("seed", default: 3), size: size)
  } else if t == "coffee-stain" {
    bg-coffee-stain(which: c.at("which", default: "A"), x: c.at("x", default: 0.7), y: c.at("y", default: 0.25), width: c.at("width", default: 0.45), tint: c.at("tint", default: auto), opacity: c.at("opacity", default: 50%), rotation: c.at("rotation", default: 0deg), mirror: c.at("mirror", default: false), size: size)
  } else if t == "preset" {
    // Se resuelve en presets.typ para evitar ciclo de imports —
    // core no conoce nombres, delega por hook dinámico.
    panic("superbg: capa preset sin resolver — llama a superbg() desde lib.typ, no a _capa() directo")
  } else {
    panic("superbg: tipo de capa desconocido \"" + t + "\" — usa plano | gradiente | blob | aura | malla | patron | vignette | ruido | halftone | rayos | olas | topo | memphis | papel | cafe | mancha-cafe | imagen | frame | vidrio")
  }
}

// Motor interno (sin presets): apila capas en orden.
#let _motor(layers, size, theme) = {
  let size = _check-size(size)
  layers.map(c => _capa(c, size, theme)).join()
}
