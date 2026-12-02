# showcase

Piezas que muestran qué se puede hacer **fuera** del ecosistema `#frame[]`: plantillas
y escenas que usan la API pública (módulos, recursos, `make-theme`) pero que no son presets
ni forman parte del núcleo.

- `articulo/`: plantilla editorial (paleta + pareja tipográfica + capitular). Aquí viven
  `make-theme` y `fondo-editorial`.
- `mesa/`: libro o lámina sobre una mesa de madera, con cámara y papel dibujado.

**Estado.** Vienen de v1 y todavía importan piezas que ya no existen (`palettes.typ`,
`font-pairings.typ`, `dropcaps.typ`, `pliego.typ`, `carteles/_temas.typ`). Hay que reescribir
los `#import` contra la API pública (ver `DEUDA.md`, «Por traducir de v1»).
