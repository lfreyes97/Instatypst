// REFERENCIA — los quince estilos con el mismo epígrafe (examples/presets/epigrafe.typ).
// Se importa la copia FIJA `@local/instatypst-ref` (ver harness/instalar-ref.py).
// Sus 15 páginas son el par de las 15 páginas de tests/epigrafe.typ.
#import "@local/instatypst-ref:0.1.0": carteles

#let cita = [«Cuando un pueblo ha de perecer en sus pecados, \ en la Iglesia comienza la lepra del alma.»]
#for e in carteles.estilos-epigrafe.keys() {
  carteles.epigrafe(cita, autor: [Willem Bilderdijk], obra: [_Oprakeling_], estilo: e)
}
