// ─────────────────────────────────────────────────────────────
//  modules/topography — (v1 `curvas.typ`, copia exacta de la 0.1.0) fondos de curvas CONTINUOS entre diapositivas
//
//  Un carrusel (o un deck) se lee como una sola tira: la curva que sale
//  por el borde derecho de una diapositiva tiene que entrar por el
//  izquierdo de la siguiente. Para eso cada fondo es un CAMPO que vive
//  en un espacio de N diapositivas de ancho (el panorama) y cada
//  diapositiva dibuja solo su ventana de ese espacio:
//
//    #let c = topography.field("topo", slides: 5, artboard: (1080, 1080))
//    #topography.window(c, 2)    // fondo de la 3.ª, continuo con la 2.ª y la 4.ª
//    #topography.panorama(c)      // el campo entero, de una (banner, verificación)
//
//  Cada curva es una función determinista de las coordenadas globales
//  (con `seed`), y cada ventana genera los MISMOS puntos que el
//  panorama en su franja (muestreo sobre una grilla global, no relativa
//  a la ventana): por eso los bordes coinciden exactamente.
//
//  Dibujo nativo (curve/polygon), no SVG: el SVG armado con str()
//  escribe los negativos con «−» (U+2212) y el visor descarta esas
//  curvas (ver 99a0bab).
//
//  Familias (`kind`, la lista está en `kinds`):
//    "topo"       curvas de nivel de un terreno con varias cumbres
//    "waves"      ondas horizontales que recorren el panorama
//    "flow"       líneas de corriente sobre un campo suave
//    "parallels"  haz de paralelas que se deforma a lo largo del recorrido
//    "ribbon"     una sola cinta gruesa que atraviesa todo
//    "orbits"     órbitas elípticas alrededor de centros repartidos
//
//  Opciones comunes de field(): slides, artboard, seed, color, thickness,
//  opacity. Las propias de cada familia van por nombre (peaks, spacing,
//  master, lines, amplitude, length, fill, gap, steps, scale, width, loops,
//  centers, rings, stars: ver cada `_<familia>` abajo).
// ─────────────────────────────────────────────────────────────

// ── azar determinista ──
// Número en [0, 1) que solo depende de (semilla, n).
#let _r(s, n) = calc.fract(calc.abs(calc.sin(s * 127.1 + n * 311.7) * 43758.5453))

// ── trazos ──
// Una polilínea (lista de (x, y) en pt, sin unidad) corrida en -x0.
// suave: true = curva de Catmull-Rom por los mismos puntos (cada tramo
// depende solo de sus 4 puntos vecinos, así que dos cortes distintos de
// la misma lista dan tramos idénticos lejos de sus extremos). La
// tangente en cada punto es la diferencia de sus vecinos repartida por
// el largo de las dos cuerdas, y cada asa mide un tercio de su cuerda:
// con puntos equiespaciados es el Catmull-Rom de siempre, y con uno
// muy pegado al anterior (el remate en una frontera de topo) el asa se
// acorta en vez de pasarse de largo y dejar un bigote.
#let _polyline(pts, x0, pen, closed: false, fill: none, quiet: false) = {
  let n = pts.len()
  if n < 2 { return none }
  let P(p) = ((p.at(0) - x0) * 1pt, p.at(1) * 1pt)
  let segs = (curve.move(P(pts.at(0))),)
  if quiet and n > 2 {
    let q(i) = if closed { pts.at(calc.rem-euclid(i, n)) } else { pts.at(calc.clamp(i, 0, n - 1)) }
    let extent(u, v) = calc.sqrt(calc.pow(v.at(0) - u.at(0), 2) + calc.pow(v.at(1) - u.at(1), 2))
    let last = if closed { n } else { n - 1 }
    for i in range(last) {
      let (a, b, c, d) = (q(i - 1), q(i), q(i + 1), q(i + 2))
      let (lab, lbc, lcd) = (extent(a, b), extent(b, c), extent(c, d))
      let kb = if lab + lbc > 0 { lbc / (lab + lbc) / 3 } else { 0 }
      let kc = if lbc + lcd > 0 { lbc / (lbc + lcd) / 3 } else { 0 }
      segs.push(curve.cubic(
        P((b.at(0) + (c.at(0) - a.at(0)) * kb, b.at(1) + (c.at(1) - a.at(1)) * kb)),
        P((c.at(0) - (d.at(0) - b.at(0)) * kc, c.at(1) - (d.at(1) - b.at(1)) * kc)),
        P(c),
      ))
    }
  } else {
    segs += pts.slice(1).map(p => curve.line(P(p)))
  }
  if closed { segs.push(curve.close(mode: "straight")) }
  place(top + left, curve(stroke: pen, fill: fill, ..segs))
}

// Corta una lista de puntos en tramos donde `vale(p)` es verdadero.
#let _spans(pts, vale) = {
  let out = ()
  let actual = ()
  for p in pts {
    if vale(p) { actual.push(p) } else {
      if actual.len() > 1 { out.push(actual) }
      actual = ()
    }
  }
  if actual.len() > 1 { out.push(actual) }
  out
}

// Tramos de un anillo de curvas de nivel (topo). `muestras` son
// diccionarios (a: ángulo, p: punto, clase: "mia" | "ajena" | "fuera");
// `frontera(a-mia, a-ajena)` devuelve el punto exacto donde el anillo
// cruza a territorio ajeno entre esos dos ángulos, y `da` es el paso
// angular (el ángulo vecino se calcula sumando o restando `da`, no
// leyendo el de la muestra: al dar la vuelta, tras el último índice
// viene el 0). Si `completo` y todo es «mío», es un lazo cerrado (sin
// repetir el primer punto al final); si no, se empieza a cortar desde
// una muestra que no vale, así ningún tramo se parte en el índice 0 sin
// motivo.
#let _topo-spans(samples, boundary, da, complete) = {
  if complete and samples.all(s => s.class == "mine") { return ((samples.map(s => s.p),), true) }
  let ms = if complete {
    let i0 = samples.position(s => s.class != "mine")
    samples.slice(i0) + samples.slice(0, i0)
  } else { samples }
  let out = ()
  let actual = ()
  let prev = none
  for s in ms {
    if s.class == "mine" {
      // vuelve de territorio ajeno: la curva arranca en la frontera
      if actual.len() == 0 and prev != none and prev.class == "other" { actual.push(boundary(s.a, s.a - da)) }
      actual.push(s.p)
    } else {
      // se va a territorio ajeno: la curva llega hasta la frontera
      if s.class == "other" and actual.len() > 0 { actual.push(boundary(prev.a, prev.a + da)) }
      if actual.len() > 1 { out.push(actual) }
      actual = ()
    }
    prev = s
  }
  // al dar la vuelta, tras la última muestra viene la primera (que en
  // un lazo es la «no mía» por la que se empezó a cortar)
  if complete and actual.len() > 0 and ms.at(0).class == "other" { actual.push(boundary(prev.a, prev.a + da)) }
  if actual.len() > 1 { out.push(actual) }
  (out, false)
}

// Muestras de una grilla GLOBAL de paso `h` que cubren [a, b]: la misma
// x cae en la misma muestra en cualquier ventana.
#let _grid(a, b, h) = range(int(calc.floor(a / h)), int(calc.ceil(b / h)) + 1).map(k => k * h)

#let _tau = 2 * calc.pi

// ═════════════════════════════════════════════════════════════
//  1. TOPO — curvas de nivel de un terreno de varias cumbres
// ═════════════════════════════════════════════════════════════
// El terreno es el máximo de unos conos ondulados, uno por cumbre
// (la forma de src/escalera.typ: elipse alargada 1,18 en vertical, con
// una ondulación que crece hacia afuera). La curva de nivel L de una
// cumbre es su anillo de radio (altura − L), y se dibuja solo donde esa
// cumbre manda; en la frontera, el anillo del mismo nivel de la vecina
// tiene el mismo alto, así que las dos se juntan en una sola curva, como
// en un mapa de verdad (sin anillos montados).
//   peaks     auto = una por diapositiva, más una
//   spacing   distancia entre curvas (pt)
//   master    cada cuántas curvas una más gruesa
#let _topo-peaks(c) = {
  let s = c.seed
  let o = c.op
  let n = o.at("peaks", default: auto)
  let n = if n == auto { c.n + 1 } else { n }
  let sep = o.at("spacing", default: 38)
  range(n).map(j => (
    x: (j + 0.5 + (_r(s, j) - 0.5) * 0.7) * c.P / n,
    y: c.H * (0.22 + 0.56 * _r(s, j + 100)),
    height: sep * (22 + 14 * _r(s, j + 200)),
    e: 1.05 + 0.25 * _r(s, j + 300),
    f: (_r(s, j + 400) * _tau, _r(s, j + 500) * _tau, _r(s, j + 600) * _tau),
  ))
}

#let _topo(c, x0, x1, m) = {
  let o = c.op
  let sep = o.at("spacing", default: 38)
  let master = o.at("master", default: 5)
  let cs = _topo-peaks(c)
  // ondulación (factor de radio) de la cumbre q a ángulo a y radio r
  let ond(q, a, r) = {
    let k = r / sep
    let amp = calc.min(0.24, 0.10 + k * 0.006)
    1 + amp * (0.5 * calc.sin(2 * a + q.f.at(0) + k * 0.06) + 0.32 * calc.sin(3 * a + q.f.at(1) - k * 0.05) + 0.18 * calc.sin(5 * a + q.f.at(2) + k * 0.09))
  }
  // altura del terreno de la cumbre q en (x, y)
  let elevation(q, x, y) = {
    let dx = x - q.x
    let dy = (y - q.y) / q.e
    let r0 = calc.sqrt(dx * dx + dy * dy)
    let a = calc.atan2(dx, dy) / 1rad
    let d = r0 / ond(q, a, r0)
    let d = r0 / ond(q, a, d) // un paso de punto fijo
    q.height - d
  }
  let peak = calc.max(..cs.map(q => q.height))
  // niveles hasta bien por debajo de 0: lejos de toda cumbre el terreno
  // sigue bajando y también lleva curvas (si no, quedan franjas vacías)
  let n-levels = int(calc.ceil((peak + 1.2 * calc.max(c.W, c.H)) / sep))

  // ── Quién puede mandar dónde: se acota UNA vez por diapositiva ──
  // Tabla de celdas de G pt sobre la ventana y su margen. La ondulación
  // está entre 0,76 y 1,24, así que en una celda la cumbre n vale como
  // mucho alto − (distancia mínima)/1,24 y como poco alto − (distancia
  // máxima)/0,76. Candidatas de la celda: las que pueden alcanzar el
  // mejor «como poco». Un punto de anillo solo se compara contra las
  // candidatas de su celda; si su cumbre es la única, vale sin cuentas.
  let G = 40
  let (xa, ya) = (x0 - m, -m)
  let (gx, gy) = (int(calc.ceil((x1 - x0 + 2 * m) / G)), int(calc.ceil((c.H + 2 * m) / G)))
  let cells = range(gy).map(cj => range(gx).map(ci => {
    let (cx0, cy0) = (xa + ci * G, ya + cj * G)
    let (cx1, cy1) = (cx0 + G, cy0 + G)
    let ceilings = ()
    let ground = none
    for q in cs {
      let dxmin = calc.max(0, cx0 - q.x, q.x - cx1)
      let dymin = calc.max(0, cy0 - q.y, q.y - cy1) / q.e
      let dxmax = calc.max(calc.abs(cx0 - q.x), calc.abs(cx1 - q.x))
      let dymax = calc.max(calc.abs(cy0 - q.y), calc.abs(cy1 - q.y)) / q.e
      ceilings.push(q.height - calc.sqrt(dxmin * dxmin + dymin * dymin) / 1.24)
      let worst = q.height - calc.sqrt(dxmax * dxmax + dymax * dymax) / 0.76
      if ground == none or worst > ground { ground = worst }
    }
    range(cs.len()).filter(n => ceilings.at(n) > ground - 0.5)
  }))

  // ── Qué arco de cada anillo puede caer en la ventana ──
  // La ondulación solo estira el radio: el punto de parámetro a cae en
  // la dirección a desde la cumbre (con y dividido por e). Así que la
  // ventana, vista desde la cumbre, ocupa un arco fijo —el de sus cuatro
  // esquinas— y una banda de distancias; se calcula una vez por cumbre y
  // cada anillo genera solo los puntos de ese arco (los mismos ángulos
  // de siempre: el resultado no cambia).
  let (rxa, rxb, rya, ryb) = (x0 - m, x1 + m, -m, c.H + m)
  let views = cs.map(q => {
    let corner = ((rxa, rya), (rxb, rya), (rxb, ryb), (rxa, ryb)).map(((x, y)) => (x - q.x, (y - q.y) / q.e))
    let dmax = calc.max(..corner.map(((u, v)) => calc.sqrt(u * u + v * v)))
    let du = calc.max(0, rxa - q.x, q.x - rxb)
    let dv = calc.max(0, rya - q.y, q.y - ryb) / q.e
    let within = du == 0 and dv == 0
    // arco mínimo que cubre las cuatro esquinas: el complemento del
    // mayor hueco entre sus ángulos
    let arc = if within { none } else {
      let ang = corner.map(((u, v)) => calc.rem-euclid(calc.atan2(u, v) / 1rad, _tau)).sorted()
      let gaps = range(4).map(n => calc.rem-euclid(ang.at(calc.rem(n + 1, 4)) - ang.at(n), _tau))
      let g = gaps.position(h => h == calc.max(..gaps))
      (ang.at(calc.rem(g + 1, 4)), _tau - gaps.at(g)) // (inicio, largo)
    }
    (dmin: calc.sqrt(du * du + dv * dv), dmax: dmax, arc: arc)
  })

  // ¿Está (x, y) dentro de la franja de la ventana (con su margen)?
  let inside(p) = p.at(0) >= x0 - m and p.at(0) <= x1 + m and p.at(1) >= -m and p.at(1) <= c.H + m
  // ¿Manda la cumbre j en el punto p? (p ya está dentro de la franja)
  let dominant(j, p) = {
    let q = cs.at(j)
    let ci = calc.clamp(int((p.at(0) - xa) / G), 0, gx - 1)
    let cj = calc.clamp(int((p.at(1) - ya) / G), 0, gy - 1)
    let cand = cells.at(cj).at(ci)
    if cand == (j,) { return true } // solo ella puede mandar acá
    if j not in cand { return false } // otra la tapa en toda la celda
    let mine = elevation(q, p.at(0), p.at(1))
    cand.all(i => {
      if i == j { return true }
      let other = cs.at(i)
      // cota sin senos antes de la cuenta completa
      let dx = p.at(0) - other.x
      let dy = (p.at(1) - other.y) / other.e
      if other.height - calc.sqrt(dx * dx + dy * dy) / 1.24 <= mine + 0.5 { return true }
      elevation(other, p.at(0), p.at(1)) <= mine + 0.5
    })
  }

  let out = ()
  for (j, q) in cs.enumerate() {
    let view = views.at(j)
    for k in range(1, n-levels + 1) {
      let L = peak - k * sep
      let r = q.height - L
      if r <= sep * 0.5 { continue }
      // el anillo (entre 0,76 r y 1,24 r) pasa entero por fuera o por
      // dentro de la ventana: ni se recorre
      if r * 1.24 < view.dmin or r * 0.76 > view.dmax { continue }
      let steps = calc.min(360, calc.max(28, int(r / 6)))
      let da = _tau / steps
      // índices del arco visible (con uno de holgura a cada lado)
      let indices = if view.arc == none { range(steps) } else {
        let (a0, extent) = view.arc
        let i0 = int(calc.floor(a0 / _tau * steps)) - 1
        let i1 = int(calc.ceil((a0 + extent) / _tau * steps)) + 1
        if i1 - i0 + 1 >= steps { range(steps) } else { range(i0, i1 + 1).map(i => calc.rem-euclid(i, steps)) }
      }
      let complete = indices.len() == steps
      // el punto del anillo a ángulo a
      let point(a) = {
        let f = ond(q, a, r)
        (q.x + r * f * calc.cos(a), q.y + r * f * q.e * calc.sin(a))
      }
      // Cada muestra queda clasificada: "fuera" (de la franja: corta el
      // tramo y listo), "mia" (dentro y manda q) o "ajena" (dentro, pero
      // manda otra cumbre). El descarte barato: si ni el radio mínimo ni
      // el máximo caen en la franja, el punto tampoco.
      let samples = indices.map(i => {
        let a = da * i
        let (ca, sa) = (calc.cos(a), calc.sin(a))
        let xs = (q.x + r * 0.76 * ca, q.x + r * 1.24 * ca)
        let ys = (q.y + r * 0.76 * q.e * sa, q.y + r * 1.24 * q.e * sa)
        if calc.max(..xs) < x0 - m or calc.min(..xs) > x1 + m or calc.max(..ys) < -m or calc.min(..ys) > c.H + m {
          return (a: a, p: none, class: "out")
        }
        let p = point(a)
        if not inside(p) { (a: a, p: p, class: "out") } else if dominant(j, p) { (a: a, p: p, class: "mine") } else { (a: a, p: p, class: "other") }
      })
      // Donde el anillo pasa de «mía» a «ajena» (o al revés) entre dos
      // muestras, la curva no termina en la última muestra sino en la
      // frontera misma: se bisecta el ángulo hasta clavar el punto donde
      // deja de mandar q. La vecina hace lo propio con su anillo del
      // mismo nivel y las dos puntas se tocan, como en un mapa (sin este
      // remate quedaban huecos de hasta una muestra por lado en cada
      // frontera). La frontera no depende de la ventana: sale igual en
      // el panorama y en cada diapositiva.
      let boundary(a-mine, a-other) = {
        let (lo, hi) = (a-mine, a-other)
        for _ in range(14) {
          let mid = (lo + hi) / 2
          if dominant(j, point(mid)) { lo = mid } else { hi = mid }
        }
        point((lo + hi) / 2)
      }
      let thick = calc.rem(k, master) == 0
      let pen = (
        paint: c.color.transparentize(100% - c.opacity * (if thick { 1.6 } else { 1 })),
        thickness: c.thickness * (if thick { 2 } else { 1 }),
        cap: "round",
        join: "round",
      )
      let (ts, is-closed) = _topo-spans(samples, boundary, da, complete)
      for t in ts { out.push(_polyline(t, x0, pen, closed: is-closed, quiet: true)) }
    }
  }
  out.join()
}


// ═════════════════════════════════════════════════════════════
//  2. WAVES — ondas horizontales a lo largo del panorama
// ═════════════════════════════════════════════════════════════
//   lines      cuántas ondas en el alto
//   amplitude  fracción del alto
//   length     largo de onda, en diapositivas
//   fill       true = bandas rellenas alternadas entre ondas
#let _waves(c, x0, x1, m) = {
  let o = c.op
  let s = c.seed
  let n = o.at("lines", default: 13)
  let A = c.H * o.at("amplitude", default: 0.11)
  let lam = c.W * o.at("length", default: 1.5)
  let rell = o.at("fill", default: false)
  let f1 = _r(s, 1) * _tau
  let f2 = _r(s, 2) * _tau
  let xs = _grid(x0 - m, x1 + m, 8)
  let wave(k) = {
    let base = c.H * (k + 0.5) / n
    xs.map(x => (x, base
      + A * 0.8 * calc.sin(_tau * x / lam + f1 + k * 0.3)
      + A * 0.3 * calc.sin(_tau * x / (lam * 0.37) + f2 - k * 0.45)
      + A * 0.6 * calc.sin(_tau * x / (lam * 3.1) + k * 0.2)))
  }
  let waves = range(-1, n + 1).map(wave)
  let pen = (paint: c.color.transparentize(100% - c.opacity), thickness: c.thickness, join: "round")
  let out = ()
  if rell {
    for k in range(0, waves.len() - 1, step: 2) {
      let band = waves.at(k) + waves.at(k + 1).rev()
      out.push(_polyline(band, x0, none, closed: true, fill: c.color.transparentize(100% - c.opacity * 0.35)))
    }
  }
  for w in waves { out.push(_polyline(w, x0, pen)) }
  out.join()
}

// ═════════════════════════════════════════════════════════════
//  3. FLOW — líneas de corriente sobre un campo suave
// ═════════════════════════════════════════════════════════════
// La dirección en cada punto sale de una suma de senos (con semilla),
// alrededor de una deriva horizontal: el flujo corre a lo largo del
// carrusel. Cada línea nace en una semilla de una grilla global con
// jitter y se integra hacia adelante y hacia atrás.
//   gap          distancia entre semillas (pt)
//   steps        pasos de integración por lado
//   scale        tamaño de los remolinos (pt)
#let _flow(c, x0, x1, m) = {
  let o = c.op
  let s = c.seed
  let sepa = o.at("gap", default: 92)
  let steps = o.at("steps", default: 34)
  let esc = o.at("scale", default: 520)
  let h = 7
  let L = steps * h
  let fr = range(4).map(i => (
    fx: (0.6 + _r(s, 10 + i)) / esc * _tau / 2,
    fy: (0.6 + _r(s, 20 + i)) / esc * _tau / 2 * (if calc.rem(i, 2) == 0 { 1 } else { -1 }),
    phase: _r(s, 30 + i) * _tau,
    weight: 1 / (i + 1),
  ))
  let theta(x, y) = 0.95 * fr.map(q => q.weight * calc.sin(x * q.fx + y * q.fy + q.phase)).sum()
  let integrate(x, y, dir) = {
    let pts = ()
    let (px, py) = (x, y)
    for _ in range(steps) {
      let a = theta(px, py)
      px += dir * h * calc.cos(a)
      py += dir * h * calc.sin(a)
      pts.push((px, py))
    }
    pts
  }
  let out = ()
  let ix0 = int(calc.floor((x0 - m - L) / sepa))
  let ix1 = int(calc.ceil((x1 + m + L) / sepa))
  let iy1 = int(calc.ceil(c.H / sepa))
  for ix in range(ix0, ix1 + 1) {
    for iy in range(-1, iy1 + 1) {
      let id = ix * 1009 + iy
      let x = (ix + _r(s, id) * 0.9) * sepa
      let y = (iy + _r(s, id + 7) * 0.9) * sepa
      let pts = integrate(x, y, -1).rev() + ((x, y),) + integrate(x, y, 1)
      let xs = pts.map(p => p.at(0))
      if calc.max(..xs) < x0 - m or calc.min(..xs) > x1 + m { continue }
      let op = c.opacity * (0.45 + 0.55 * _r(s, id + 13))
      let pen = (paint: c.color.transparentize(100% - op), thickness: c.thickness, cap: "round", join: "round")
      out.push(_polyline(pts, x0, pen))
    }
  }
  out.join()
}

// ═════════════════════════════════════════════════════════════
//  4. PARALLELS — un haz que se deforma a lo largo del recorrido
// ═════════════════════════════════════════════════════════════
// Las líneas no se cruzan: el desplazamiento de cada una es el de su
// vecina más una fracción, así el haz se abre y se cierra como una tela.
//   lines      cuántas
//   amplitude  fracción del alto
//   length     largo de onda, en diapositivas
#let _parallels(c, x0, x1, m) = {
  let o = c.op
  let s = c.seed
  let n = o.at("lines", default: 24)
  let A = c.H * o.at("amplitude", default: 0.2)
  let lam = c.W * o.at("length", default: 1.8)
  let (f1, f2, f3) = (_r(s, 1) * _tau, _r(s, 2) * _tau, _r(s, 3) * _tau)
  let xs = _grid(x0 - m, x1 + m, 8)
  let pen = (paint: c.color.transparentize(100% - c.opacity), thickness: c.thickness, join: "round")
  let out = ()
  for k in range(n) {
    let t = k / (n - 1) // 0 arriba, 1 abajo
    let base = c.H * (-0.15 + 1.3 * t)
    let pts = xs.map(x => {
      // la deformación cambia de forma de arriba a abajo (abre y cierra)
      let d = A * (calc.sin(_tau * x / lam + f1) * (0.35 + 0.9 * calc.cos(_tau * t * 0.9 + f2 + 0.6 * calc.sin(_tau * x / (lam * 1.7))))
        + 0.45 * calc.sin(_tau * x / (lam * 0.53) + f3 + 2.2 * t)
        + 0.6 * calc.sin(_tau * x / (lam * 2.9) + t))
      (x, base + d)
    })
    out.push(_polyline(pts, x0, pen))
  }
  out.join()
}

// ═════════════════════════════════════════════════════════════
//  5. RIBBON — una sola cinta que atraviesa todas las diapositivas
// ═════════════════════════════════════════════════════════════
// Curva paramétrica: avanza en x y ondula en y; con `bucles` traza
// rizos (x retrocede un rato). El trazo es OPACO a propósito: un mismo
// recorrido cortado en tramos por la ventana, con transparencia, se
// sumaría dos veces donde se cruza consigo mismo.
//   width     grosor de la cinta (fracción del alto)
//   loops     true = con rizos
//   gap       un color = la cinta queda hueca (dos bordes) con ese
//             color adentro (el del fondo)
//   length    largo de onda, en diapositivas
#let _ribbon(c, x0, x1, m) = {
  let o = c.op
  let s = c.seed
  let width = c.H * o.at("width", default: 0.035)
  let loops = o.at("loops", default: false)
  let gap = o.at("gap", default: none)
  let lam = c.W * o.at("length", default: 1.6)
  let (f1, f2) = (_r(s, 1) * _tau, _r(s, 2) * _tau)
  let curl = if loops { lam / _tau * 1.7 } else { 0 }
  let ts = _grid(-c.W * 0.5, c.P + c.W * 0.5, 5)
  let pts = ts.map(t => (
    t + curl * calc.sin(_tau * t / lam * 1.5 + f2),
    c.H * (0.5 + 0.27 * calc.sin(_tau * t / lam + f1) + 0.09 * calc.sin(_tau * t / (lam * 0.41) + f2)),
  ))
  let mm = m + width
  let vale(p) = p.at(0) >= x0 - mm and p.at(0) <= x1 + mm
  // Primero todos los bordes y después todos los huecos: así un rizo
  // partido en dos tramos por la ventana se cruza igual que el recorrido
  // entero del panorama (el hueco tapa los dos bordes en el cruce).
  let spans = _spans(pts, vale)
  let out = spans.map(t => _polyline(t, x0, (paint: c.color, thickness: width * 1pt, cap: "round", join: "round")))
  if gap != none {
    out += spans.map(t => _polyline(t, x0, (paint: gap, thickness: width * 1pt - 2 * c.thickness, cap: "round", join: "round")))
  }
  out.join()
}

// ═════════════════════════════════════════════════════════════
//  6. ORBITS — elipses alrededor de centros repartidos
// ═════════════════════════════════════════════════════════════
//   centers   auto = uno por diapositiva
//   rings     órbitas por centro
//   stars     true = un disco sobre algunas órbitas
#let _orbits(c, x0, x1, m) = {
  let o = c.op
  let s = c.seed
  let nc = o.at("centers", default: auto)
  let nc = if nc == auto { c.n } else { nc }
  let na = o.at("rings", default: 11)
  let stars = o.at("stars", default: true)
  let pen = (paint: c.color.transparentize(100% - c.opacity), thickness: c.thickness, join: "round")
  let out = ()
  for j in range(nc) {
    let cx = (j + 0.5 + (_r(s, j) - 0.5) * 0.6) * c.P / nc
    let cy = c.H * (0.35 + 0.3 * _r(s, j + 50))
    let rotation = (_r(s, j + 60) - 0.5) * 0.9
    let ex = 0.42 + 0.25 * _r(s, j + 70)
    for k in range(na) {
      let r = c.H * 0.05 * calc.pow(1.32, k)
      if cx + r < x0 - m or cx - r > x1 + m { continue }
      let steps = calc.min(160, calc.max(32, int(r / 10)))
      let P(a) = {
        let (u, v) = (r * calc.cos(a), r * ex * calc.sin(a))
        (cx + u * calc.cos(rotation) - v * calc.sin(rotation), cy + u * calc.sin(rotation) + v * calc.cos(rotation))
      }
      let pts = range(steps).map(i => P(_tau * i / steps))
      out.push(_polyline(pts, x0, pen, closed: true, quiet: true))
      if stars and _r(s, j * 31 + k) > 0.55 {
        let p = P(_r(s, j * 37 + k) * _tau)
        let rad = c.thickness * (3 + 4 * _r(s, j * 41 + k))
        out.push(place(top + left, dx: (p.at(0) - x0) * 1pt - rad, dy: p.at(1) * 1pt - rad,
          circle(radius: rad, fill: c.color.transparentize(100% - calc.min(100%, c.opacity * 2.2)))))
      }
    }
  }
  out.join()
}

#let _families = (
  topo: (draw: _topo, thickness: 1.1, opacity: 32%),
  waves: (draw: _waves, thickness: 1.3, opacity: 34%),
  flow: (draw: _flow, thickness: 1, opacity: 34%),
  parallels: (draw: _parallels, thickness: 1.1, opacity: 34%),
  ribbon: (draw: _ribbon, thickness: 2, opacity: 100%),
  orbits: (draw: _orbits, thickness: 1.2, opacity: 34%),
)

// ── API ─────────────────────────────────────────────────────

// Especificación de un campo (no dibuja nada). `artboard` es el de UNA
// diapositiva, en px como `sizes`. Las opciones propias de cada familia
// van por nombre (peaks:, spacing:, lines:, loops:…).
#let field(
  kind,
  slides: 5,
  artboard: (1080, 1080),
  seed: 1,
  color: rgb("#3d4b57"),
  thickness: auto,
  opacity: auto,
  ..options,
) = {
  assert(kind in _families, message: "topography.field: unknown kind " + repr(kind) + "; available: " + _families.keys().join(", "))
  let fam = _families.at(kind)
  let (W, H) = (artboard.at(0), artboard.at(1))
  (
    kind: kind,
    n: slides,
    W: W,
    H: H,
    P: W * slides,
    seed: seed,
    color: color,
    thickness: if thickness == auto { fam.thickness * 1pt } else { thickness },
    opacity: if opacity == auto { fam.opacity } else { opacity },
    op: options.named(),
  )
}

// Margen extra alrededor de la franja: lo bastante para que los tramos
// cortados terminen fuera de lo visible (sus remates quedan recortados).
#let _margin = 120

// Fondo de la diapositiva `i` (desde 0), a lienzo completo y recortado.
#let window(c, i) = {
  let x0 = i * c.W
  let draw = _families.at(c.kind).draw
  place(top + left, box(width: c.W * 1pt, height: c.H * 1pt, clip: true,
    draw(c, x0, x0 + c.W, _margin)))
}

// El campo entero, de una: N diapositivas de ancho.
#let panorama(c) = {
  let draw = _families.at(c.kind).draw
  box(width: c.P * 1pt, height: c.H * 1pt, clip: true, draw(c, 0, c.P, _margin))
}

#let kinds = _families.keys()
