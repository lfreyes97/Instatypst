// ─────────────────────────────────────────────────────────────
//  lib/font-pairings.typ — parejas tipográficas (rol de fuente → clave de font-tokens)
//
//  Origen: Instatypst-rework/src/font-pairings.typ (21 nov 2026), solo la
//  biblioteca: sin el import de theme.typ ni los componentes de catálogo.
//  Añadido: la pareja `suizo` (la del preset swiss de core/v2) y el rol
//  `annotation` (etiquetas, índices, pies), que en swiss es Inter y no mono.
//  Una pareja sin `annotation` usa su `mono` (o su `body` si no tiene mono).
//
//  nix/catalog.nix lee de aquí la lista de parejas permitidas para un writer:
//  mantener una pareja por línea.
// ─────────────────────────────────────────────────────────────

#let library = (
  "swiss": (display: "bebas-neue", body: "hanken-grotesk", mono: "dm-mono", annotation: "inter"),
  "editorial-classic": (display: "cormorant", body: "eb-garamond", mono: "dm-mono"),
  "editorial-expressive": (display: "fraunces", body: "bricolage-grotesque", mono: "adwaitamono-nerd"),
  "modern-geometric": (display: "outfit", body: "inter", mono: "googlesanscode-nf"),
  "brutalist": (display: "bebas-neue", body: "hanken-grotesk", mono: "adwaitamono-nerd"),
  "warm-script": (display: "dm-serif-display", body: "libre-baskerville", hand: "caveat"),
  "revival-vintage": (display: "im-fell-english", body: "cormorant-garamond", mono: "adwaitamono-nerd"),
  "versatile-sans": (display: "syne", body: "urbanist", mono: "dm-mono"),
  "editorial-reading": (display: "bodoni-moda", body: "literata", mono: "googlesanscode-nf"),
  // Para texto con griego politónico y hebreo con cantilación: display, body y annotation cubren el griego; Gentium no
  // tiene hebreo y lo pone `hebrew` (Noto Serif Hebrew).
  "scholarly": (display: "noto-serif-display", body: "gentium-book-plus", mono: "adwaitamono-nerd", annotation: "inter", hebrew: "noto-serif-hebrew"),
)
