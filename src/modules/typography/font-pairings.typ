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
  "swiss": (display: "bebas-neue", body: "hanken-grotesk", mono: "dm-mono", annotation: "inter", greek: "inter", hebrew: "noto-sans-hebrew"),
  "editorial-classic": (display: "cormorant", body: "eb-garamond", mono: "dm-mono", hebrew: "noto-serif-hebrew"),
  "editorial-expressive": (display: "fraunces", body: "bricolage-grotesque", mono: "adwaitamono-nerd", greek: "inter", hebrew: "noto-sans-hebrew"),
  "modern-geometric": (display: "outfit", body: "inter", mono: "googlesanscode-nf", hebrew: "noto-sans-hebrew"),
  "brutalist": (display: "bebas-neue", body: "hanken-grotesk", mono: "adwaitamono-nerd", greek: "inter", hebrew: "noto-sans-hebrew"),
  "warm-script": (display: "dm-serif-display", body: "libre-baskerville", hand: "caveat", greek: "noto-serif", hebrew: "noto-serif-hebrew"),
  "revival-vintage": (display: "im-fell-english", body: "cormorant-garamond", mono: "adwaitamono-nerd", greek: "cardo", hebrew: "cardo"),
  "versatile-sans": (display: "syne", body: "urbanist", mono: "dm-mono", greek: "inter", hebrew: "noto-sans-hebrew"),
  "editorial-reading": (display: "bodoni-moda", body: "literata", mono: "googlesanscode-nf", hebrew: "noto-serif-hebrew"),
  // Los roles `greek` y `hebrew` de las demás parejas dan, al texto que lleva esas escrituras dentro de un cuerpo en otra,
// una fuente con la misma intención (sans con sans, serif con serif); el `display` no los usa (lo fija cada estilo).
// Para texto con griego politónico y hebreo con cantilación: display, body y annotation cubren el griego; Gentium no
  // tiene hebreo y lo pone `hebrew` (Noto Serif Hebrew).
  // La versión sans: Arimo cubre las tres escrituras (griego politónico y hebreo con cantilación) y Noto Sans Hebrew
  // dibuja el hebreo.
  "scholarly-sans": (display: "arimo", body: "arimo", mono: "adwaitamono-nerd", annotation: "inter", greek: "arimo", hebrew: "noto-sans-hebrew"),
  "scholarly": (display: "noto-serif-display", body: "gentium-book-plus", mono: "adwaitamono-nerd", annotation: "inter", hebrew: "noto-serif-hebrew"),
)
