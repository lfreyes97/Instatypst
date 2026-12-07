# showcase

Piezas que muestran qué se puede hacer **fuera** del ecosistema `#frame[]`: plantillas
y escenas que usan la API pública (módulos, recursos, `make-theme`) pero que no son presets
ni forman parte del núcleo.

- `articulo/`: plantilla editorial (paleta + pareja tipográfica + capitular). Aquí viven
  `make-theme` y `fondo-editorial`.

**Estado.** Compilan contra la API pública (`/src/...`), con la raíz del repo como `--root`:
`typst compile --root . --font-path Fonts showcase/ejemplo-articulo.typ` (y `ejemplo-definicion.typ`). El color es el de v2 (`theme:`, `accent:`; roles `paper`, `ink`, `quiet`,
`accent`, `guide`) y la tipografía una pareja de `pairings`.
