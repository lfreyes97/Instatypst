# Galería de `fleurones`

La referencia visual del módulo `src/modules/fleurones`: lo que `border`, `band`, `ornament`, `rosette` y las
composiciones pueden dibujar, con sus nombres.

```
galeria.typ        la galería (fuente), 18 páginas
clasificacion.json datos de la clasificación de los 80 glifos de IM Fell Flowers (generados)
clasificar.py      el clasificador: mide cada glifo (necesita numpy, PIL y fontTools)
```

Contenido: los 80 glifos de IM Fell Flowers 1 y 2 en su caja de tinta, con sus simetrías y su giro; los marcos
(`border`), las guardas (`band`), las viñetas (`ornament`) y las rosetas (`rosette`) con todos sus nombres; las
composiciones (`headpiece`, `separator`, `asterism`, `tailpiece`); la hoja de pruebas de cada glifo; y, al final,
**Orments**: una letra, una floritura (`orn[e]`).

Compilar, desde la raíz del repo:

```bash
typst compile --root . --font-path Fonts docs/fleurones/galeria.typ docs/fleurones/galeria.pdf
```

El PDF no se versiona (`*.pdf` está en `.gitignore`). La clasificación se regenera con
`python3 docs/fleurones/clasificar.py` solo si cambian las fuentes de flores.

`clasificacion.json` no es el `assets/fleurones.json` del módulo: ese guarda las medidas de los glifos
(las genera `scripts/medir-fleurones.py`) y este guarda la clasificación para la galería.

El catálogo de ornamentos de toda `Fonts/` que vivía antes en `ornamentos/` se quitó: nada lo leía, su JSON estaba
desactualizado y su método (cruzar `fc-scan` con `typst fonts`) lo hace ahora `scripts/auditar-fuentes.py`.
Sigue en el historial de git.
