# Contrato de Instatypst v2

Restaurado el 9 dic 2026 del §1 de `DEUDA.md` anterior a `3355efb` (`git show 3355efb^:DEUDA.md`), donde vivía
hasta que DEUDA se redujo a lo pendiente; `DEUDA.md` lo citaba como `spec/contrato.md` sin que el archivo
existiera. Se actualizaron los nombres renombrados después (`years`, `occupation`, `quotation`, `sheet`,
`portrait`, el paginador) y nada más: lo normativo es lo de entonces.

**Una consecuencia de §1.4 («el único error posible es el de sintaxis»)**: un preset no falla porque falte
contenido o porque no quepa. `quotation` dibuja su composición sin cita y, si la cita no cabe ni a la mitad de
su mínimo legible, la dibuja recortada y deja una marca `metadata(…) <instatypst-issue>` (`instatypst:
"overflow"`) que el servidor MCP convierte en el error `overflow` (`spec/mcp.md` §7). Los errores que siguen
existiendo son de nombre o de valor: una variante, una opción o un elemento desconocidos, o un valor mal
tipado.

El contrato describe **una capa semántica**: nombres, contrato de `frame` y
elementos, encima de un motor. Del motor importa solo lo que aporta semántica
(los roles de color y de texto sí; la geometría —arcos, huecos, colocación— no).

## §1.1 Ontología

| Categoría | Definición | Ejemplos |
|---|---|---|
| **Contenido** | Lo que el usuario escribe. Dentro de un papel se escribe con el nombre del papel (`#brand[Brand]`, no `#text(rol: brand)[Brand]`). El contenido libre (cualquier cosa suelta) no es un elemento y no necesita nombre. | el texto de `main`, `tag`, `prose`, `brand` |
| **Elemento** | Un papel con nombre dentro de un preset. Requiere un cuerpo: el contenido que se le da. Puede ser dinámico y relacional al lienzo. Sus propiedades (`size`, `font`, `fill`, `tracking`, `y`…) se configuran con argumentos. | `brand`, `main`, `tag`, `prose`, `conclusion`, `footer`, `glyph` |
| **Recurso** | Algo configurable que el preset o el elemento **consume**. No lleva cuerpo propio ni contenido del usuario, aunque se escriba como llamada. | ornamento, flecha, la grilla del suizo, `dropcap`, paleta, fuente, `dot` |
| **Preset** | Un **superelemento**: una configuración de elementos y recursos con contenido variable, con definiciones relativas a sí mismo y a algunos de sus elementos. Puede ir dentro del cuerpo de otro preset. | `swiss`, `plain`, `poster` |
| **Frame** | El lienzo: recibe el contenido, define el borde al que se anclan y recortan los elementos, e instancia el preset. Es la única puerta de entrada pública. No es un contenedor neutro. | `#frame[...]` |

Un frame vacío es una página en blanco del tamaño del artboard. La frontera entre
elemento y recurso es semántica (¿lleva cuerpo y participa en la composición, o lo
consume el preset sin llevar nada del usuario?), no sintáctica.

**Un nombre describe un papel en un preset.** No hay una semántica universal:
`conclusion` es, en `swiss`, una palabra que llena el ancho; en otro preset no lo
es. Que dos presets compartan un nombre es una convención, no un contrato de
apariencia.

## §1.2 Criterios para escoger un nombre

1. **Nombra la función**, no la forma ni el tamaño.
2. **Se entiende sin traducir.** El diseño se piensa en español: si el nombre en
   inglés no evoca nada claro en español, no sirve.
3. **Un nombre, una cosa.** No puede significar dos papeles distintos.
4. **Neutro respecto de la voz.** El texto principal vale para una frase propia, un
   párrafo o una cita.
5. **No choca con nada que ya existe**, empezando por la librería estándar de Typst;
   lo comprueba el compilador.
6. **No se crea un nombre si uno existente ya dice lo mismo.**

## §1.3 Vocabulario

`spec/vocabulario.md` es la fuente única: los elementos definidos (más `quote` y
`list`, de Typst), los 13 nombres descartados y las razones. `quote` y `list` son los de la librería
estándar (`std`): no se definen, el preset los reconoce en el cuerpo y los estiliza
con `show`; `itemize` es alias de `list`. La atribución se aplana en cuatro
elementos sueltos (`author`, `years`, `occupation`, `work`; hasta el 9 dic 2026, `dates` y `title-role`). `colophon` es el nombre
de un rol tipográfico, no un elemento: el elemento es `footer`. Todos se definen en
`src/elements.typ`, aunque hoy los use un solo preset.

## §1.4 Reglas

- **Nada es obligatorio.** Un preset se dibuja con el cuerpo vacío.
- **El único error posible es el de sintaxis.** No hay validación de presencia ni de
  nombres de elementos: lo que un preset no reconoce se trata como contenido suelto.
- **Si un elemento se repite, gana el último.**
- **Un elemento también se pasa como argumento.** `#frame(preset: "swiss", author:
  [X])[…]` es azúcar de `#author[X]` en el cuerpo, para cualquier elemento que el
  preset reconozca. Si está en los dos lados, gana el del cuerpo. Un argumento que
  no es un elemento del preset ni una de sus opciones es un error («`autor` no es un
  elemento ni una opción de este preset»): así una errata no pasa en silencio.
- **El contenido suelto** se dibuja como contenido libre; a qué ranura va dentro de
  un preset es decisión del preset.
- **`read-parts` no entra en `list`, `enum` ni `terms`:** un preset recibe cada lista
  entera.

## §1.5 Casos de la sintaxis

1. **Forma explícita.** `#frame(preset: mosaic, variant: "u", artboard: "story")[
   #main[…] ]`. `frame` resuelve `preset`, `variant`, `artboard`, `theme`, `accent`,
   `brand` y `..options`. La firma es **una sola**: los presets no declaran otra.
2. **Azúcar definicional.** `#let mosaic = frame.with(preset: mosaic-fn)`. Es
   exactamente la forma anterior; las dos dan la misma página, píxel a píxel. El
   azúcar siempre se reduce a la forma explícita: ningún preset tiene un dialecto
   propio. **Un preset no se llama como un elemento** (si compartieran nombre, el
   azúcar taparía al elemento): por eso el preset de citas se llama
   `quotation` (antes `inscription`) y `quote` y `epigraph` son elementos.
3. **`variant: auto`** equivale a no pasar `variant`. Solo los presets que declaran
   variantes aceptan un valor concreto; `frame` rechaza el resto con un mensaje
   claro.
4. **`auto` y el cuerpo vacío.** `preset: auto` es `plain`; `artboard: auto` resuelve
   al formato que declara el preset (`bands`, `proof` y las orlas son cuadrados,
   `stairs` es story, `hinge` es twitter) o, si no declara ninguno, a `portrait`. Una variante puede declarar
   el suyo (`artboards:` del descriptor): las de WallTypst son `desktop` (1920 × 1080).
   Cuando no hay `conclusion`, el bloque grande se omite y el texto baja hasta la
   base. `plain` es un lienzo y su color: sin tema es blanco y negro, sin acento ni
   fuente propia, y en él un elemento no reconocido se dibuja como su cuerpo
   (`#main[Hola]` ≡ `#text[Hola]`). Sirve para dos cosas: es el **scaffold** de los
   demás presets y es **lo simple**, donde quien escribe compone a mano.
5. **Contenido, elementos y recursos.** `#tag(fill: "ink", tracking: 0em)[…]`,
   `#prose(step: 1.7)[…]`, `#dot(size: 56)`. Lo que distingue a un elemento es que
   lleva el cuerpo del usuario.
6. **Elemento dinámico relacional.** `#hero-glyph("S", size: 126%, from: right +
   bottom, crop: (x: 0.39, y: 0.13))`: la letra se recorta donde termina el papel.
   *Pendiente* (DEUDA.md).
7. **Preset por `show` y colocación.** `#show: poster.with(artboard: …, theme: …,
   fonts: …)` más `#put(line: 2.8)[…]` sobre la grilla del preset. *Pendiente*
   (DEUDA.md).
8. **Elementos de la librería estándar.** `#quote[…]` y `- item` estilizados por el
   preset con `show`. *Pendiente* de cobertura (DEUDA.md).

Los casos 1 a 4 están implementados y probados. El 5 está implementado salvo los
recursos.

## §1.6 Tamaño y propiedades de los elementos

El tamaño no forma parte del nombre de un elemento: es un valor.

```typ
#conclusion(size: 66)[PUREZA.]     // 66 u
#conclusion(size: 40pt)[PUREZA.]   // 40 pt, absoluto
#conclusion(size: auto)[PUREZA.]   // lo que el preset define
#conclusion[PUREZA.]               // igual que el anterior
```

- **`auto` significa lo que el preset define.** Puede ser un número o una regla (en
  `swiss`, el remate se ajusta al ancho útil y su mayúscula no pasa del 55 % del
  hueco entre el techo y la base).
- **Los nombres de escalón** (`tiny`, `small`, `large`, `huge`, `giga`…) son azúcar:
  cada preset, o quien escribe, los define. *Pendiente* (DEUDA.md).
- **Las propiedades pertenecen al elemento, no al preset.** Lo que en v1 eran
  `cuerpo-X`, `fuente-X` y `X-y` pasa a `size:`, `font:` e `y:` del elemento `X`.
- **La unidad `u`** es el lado corto del artboard entre 1080. Typst no permite
  unidades propias: **un número es una cantidad en u** (`margin: 96`, `size: 66`) y
  **una longitud es absoluta** (`96pt`).

## §1.7 Tema y color

- **`theme` es solo colores**, con cinco roles: `paper`, `ink`, `quiet`, `accent`,
  `guide` (en v1: `fondo`, `tinta`, `suave`, `acento`, `linea`).
- Un color acepta un valor de Typst, un nombre de rol o una referencia al catálogo
  de paletas con la forma `prefijo-familia-paso[-variante]`: `tw4-amber-400`,
  `rx-tomato-9-dark`, `oc-grape-5` (`tw4` Tailwind v4, `rx` Radix, `oc` Open Color).
- Un tema parcial se completa con el tema del preset. `quiet` y `guide` se derivan
  de `paper` e `ink` solo si nadie los da, ni el usuario ni el preset.
- **Un tema entero sale de una semilla** con el constructor de rampas
  (`ramp-theme(seed)`): papel = paso 50, tinta = 950, apagado = 600, guía = 200,
  acento = la semilla. El reparto de pasos es una convención. *Pendiente* (DEUDA.md).
- **Roles extra.** Un preset puede declarar roles propios además de los cinco
  (`extra-roles: ("yellow", "blue")` en el scaffold, con su valor en el tema por
  defecto). Pasan por `modules/color` como los cinco: `theme:` los cambia y aceptan
  colores, claves del registro y referencias al catálogo. No se derivan de nada, y
  otro preset los rechaza. Primer uso: `bauhaus`.

## §1.8 Presets y sus nombres

La firma de v1 de cada preset se traduce a la sintaxis nueva: cada opción tiene un
destino (un elemento del cuerpo, una propiedad de un elemento, un color del tema, un
argumento del preset o de `frame`, un recurso, o el contenido libre). Los
posicionales desaparecen y pasan a ser elementos.

| v1 | Nuevo | v1 | Nuevo |
|---|---|---|---|
| `suizo` | `swiss` | `esquela` | `obituary` |
| `liso` | `plain`, `variant: "post"` | `folio` | `folio` |
| `mosaico` | `mosaic` | `plano` | `blueprint` |
| `bauhaus` | `bauhaus` | `cita-orlada` | `bordered-quote` |
| `teselas` | `tiles` | `capitulo-orlado` | `bordered-chapter` |
| `hojas` | `leaves` | `pregunta-orlada` | `bordered-question` |
| `franjas` | `bands` | `contraste` | `contrast` |
| `epigrafe` | `quotation` (antes `inscription`) | `evento` | `event` |
| `cita-social` | `social-quote` | `consejo` | `tip` |
| `escalera` | `stairs` | `demostracion` | `proof` |
| `gozne` | `hinge` | `lamina` | el paginador de `frame` (`pager:`) |
| `linea-tiempo` | `timeline` | | |

`plain`, `variant: "post"` es el `liso` de v1: el post rápido para redes, con
valores por defecto neutros. Sus opciones de v1 pasan a: `texto` → contenido suelto
o `#main`; `cuerpo`, `peso`, `cuerpo-max`, `alinear` → `size`, `weight`, `max-size`,
`align` de `main` (`size: auto` es el ajuste); `autor` → `#author`; `marca` →
`#brand` o `brand:`; `epigrafe*` → `#epigraph(source:, size:)`; `fondo`, `tinta` →
`paper`, `ink`; `fuente` → `fonts:`; `margen` → `margin:`; `desgaste` → un recurso
(`wear`), sin reconstruir. El bloque (texto y autor) va en el centro óptico del
hueco que dejan márgenes, epígrafe y marca: el aire de arriba es 2/3 del de abajo.

## §1.9 Decisiones de proceso que siguen vigentes

- **Todo preset es `plain` más reglas.** Para quien escribe, los presets son planos
  que se eligen por nombre en `frame`; por debajo, `plain` es la base y un preset o
  variante añade un conjunto de reglas y consume recursos. Un preset importa `plain`,
  el núcleo y los recursos, **nunca otro preset**. Los elementos no tienen dueño:
  viven en `src/elements.typ`. `frame` (`src/frame.typ`) es genérico y no conoce
  ningún preset; cada preset exporta su frame en una línea. Solo `lib` conoce todos
  los presets (ahí está la tabla de nombres) y nadie importa `lib`.
- **El scaffold** (`src/plain/scaffold.typ`) es `plain` más la configuración
  resuelta: mide el artboard, resuelve el tema (`modules/color`) y las fuentes
  (`modules/typography`), lee los elementos que el preset reconoce y la marca, y lo
  entrega todo en un contexto a las reglas del preset (`rules: ctx => …`). Trae el
  autoajuste común (`fit-down`; `fit-width` viene de `modules/helpers`).
- **La estructura de `src/`.** `modules/` guarda subsistemas autónomos que no
  importan nada fuera de su carpeta salvo otro módulo declarado; `core/` es `parts`,
  `artboard` y `sheet` (v1 `pliego`); `resources/` es lo que consumen los presets; `plain/` es la
  base con `variants/`; `presets/<nombre>/` es cada preset con sus `variants/`.
- **Escala: `k` durante el rework.** Los presets traducidos de v1 conservan su escala
  interna, `k = mín(ancho/1080, alto/1350)`, para lograr la paridad. Pasarlas a `u`
  es ajuste fino posterior: en retrato `k = u`; en cuadrado y apaisado cambia el
  dibujo. Los números de la API son `u` desde ya.
- **`artboard: auto`** es el formato de la variante, o el del preset, o `portrait`.
- **Método.** Todo cambio se compara con una línea base, página a página y píxel a
  píxel (primero se comprueba que el render es determinista); lo no decidido se
  marca, no se inventa.
- **El contraste de luminosidad (`lc`)** está dentro (`src/modules/color/palettes/color-math.typ`,
  licencia en `LICENSE-apca`). Decisión del autor (30 nov 2026): se usa el modelo matemático
  **sin el nombre APCA** (la API dice `lc`) y se conservan la atribución y la licencia (DEUDA.md, Tipografía y licencias).

---
