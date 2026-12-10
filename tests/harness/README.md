# Harness de V2

```bash
just full                 # todos los casos (15 s en frío, ~2 s con la caché caliente)
just preset swiss         # solo los casos de un preset: el ciclo al traducir uno
just rapido               # sin los casos marcados `pesado = true`
just failures             # todos, pero solo imprime lo que falla
python3 tests/harness/run.py --solo liso-defecto shorthand-igual-a-explicita
python3 tests/harness/run.py --lista        # casos y cobertura de la spec, sin ejecutar
```

Los casos son datos (`manifest.toml`); `run.py` solo los ejecuta. Sale con 0 si todo está
bien, 1 si algún caso falla y 2 si el entorno no es el esperado. Lo que genera va a
`out/harness/` (git lo ignora): la caché de SVG y PNG y, cuando una paridad falla, la
imagen de diferencias en `out/harness/diff/<caso>.png`.

Cada caso puede llevar `preset = "<nombre>"` (para `--preset`) y `pesado = true` (lo
salta `--rapido`).

## Cómo compila y compara

- **A SVG, en paralelo.** Cada archivo se compila una vez por corrida, a SVG,
  `$HARNESS_JOBS` a la vez (3 por defecto).
- **Caché por contenido** (`out/harness/cache/`). La clave es el archivo y todo lo que
  importa (el grafo de `weft`), la versión de Typst, `ppi`, `$INSTATYPST_FONTS`, el sha256
  de la referencia de v1 y los assets de `src/`. Lo que no cambió no se recompila, y la
  referencia de v1, que está congelada, se compila una sola vez. Como todos los tests
  importan `lib.typ`, tocar un preset invalida los tests de todos; `just preset <nombre>`
  compila solo los del preset que se está trabajando.
- **Primero SVG, después píxeles.** Dos páginas se comparan primero byte a byte en SVG
  (Typst produce el mismo SVG para el mismo dibujo, aunque el código sea otro: `plain`
  "post" y `liso` dan SVG idénticos). Solo si los SVG difieren se rasterizan con
  `rsvg-convert` a `ppi` y se cuentan los píxeles distintos (`compare -metric AE`): un SVG
  distinto puede dibujar lo mismo, y ahí decide el píxel.
- **Por qué:** antes cada corrida compilaba todo a PNG con el rasterizador de Typst,
  v1 incluida, en serie: 440 s. Casi todo era rasterizar: `aura` tarda 0,9 s en SVG y
  15,6 s en PNG (sus halos difusos), `pizarra` y `amanecer` 5 s.

## Tipos de caso

| Tipo | Qué comprueba |
|---|---|
| `paridad` | una página de V2 y una de v1 son iguales píxel a píxel (`compare -metric AE`) |
| `igualdad` | varias páginas de un mismo archivo son iguales entre sí (p. ej. el azúcar frente a la forma explícita) |
| `tamanos` | las páginas de un archivo miden lo esperado |
| `error` | compilar una fuente debe fallar, y con un mensaje que contenga un texto dado |
| `compila` | un archivo compila sin errores ni avisos (las pruebas con `assert` de Typst) |
| `capas` | el grafo de imports de una carpeta (de `weft graph`, tras `weft index`) respeta las capas declaradas: cada archivo en una sola capa, cada import hacia una capa de su `puede`, sin ciclos. `weft` sale de `$WEFT` (el justfile lo apunta a `../Weft/target/release/weft`) o del PATH |

## Reglas

- **La referencia de v1 es fija.** Se importa como `@local/instatypst-ref:0.1.0`, una
  copia (no un enlace) de `src/` de un commit concreto. `run.py` recalcula el sha256 de esa
  copia en cada ejecución y se niega a correr si no es la que se instaló.
  Se instala o se cambia, a la vista, con `instalar-ref.py --commit <commit> [--force]`.
  Hoy: commit `09e5fff` de `Instatypst-rework` (`src/` no cambió desde entonces).
- **Versión exacta de Typst** (la del manifiesto).
- **Un aviso del compilador es un fallo.** Una fuente que no se encuentra no se acepta en silencio.
- **Nada se actualiza solo.** No hay baselines que se regeneren: lo que se compara es una
  referencia inmutable.
- **Cobertura de la spec.** `run.py` lista los casos de `Spec.MD §2` que ningún caso prueba;
  hoy son el 5, 6, 7 y 8 (elementos y recursos, elemento relacional, `show`/`put`, elementos
  estándar), que `plain` aún no tiene.

## Límites

- Las fuentes son las del sistema (o las de `$INSTATYPST_FONTS`); no están fijadas: otra
  máquina con otra versión de Hanken Grotesk o Inter podría dar diferencias.
- Cuando los SVG difieren, compara apariencia rasterizada a 144 ppi (con `rsvg-convert`,
  no con el rasterizador de Typst: los dos lados de una comparación pasan siempre por el
  mismo).
- La caché no ve las fuentes del sistema: si se actualiza una fuente instalada, `just clean`.
- Mide paridad con v1, no que el diseño sea el correcto.
- Necesita `typst`, `compare` (ImageMagick), `rsvg-convert` y `weft`.
