#!/usr/bin/env python3
"""Harness de pruebas de Instatypst v2.

  tests/harness/run.py                 corre todos los casos de manifest.toml
  tests/harness/run.py --solo ID ...   solo esos casos
  tests/harness/run.py --preset swiss  solo los casos de un preset (`preset = "swiss"`)
  tests/harness/run.py --rapido        sin los casos marcados `pesado = true`
  tests/harness/run.py --lista         lista los casos y los casos de la spec que cubren

Qué hace, en orden:
  1. Comprueba el entorno: herramientas, versión EXACTA de Typst, y que la referencia
     fija de v1 (`@local/instatypst-ref`) siga siendo la instalada (sha256 de su src/).
  2. Compila cada documento una sola vez, a SVG, en paralelo ($HARNESS_JOBS, 3 por
     defecto). Cualquier `warning:` de Typst cuenta como fallo. Los SVG quedan en una
     caché por contenido (out/harness/cache/): la clave es el archivo y todo lo que
     importa (grafo de weft), la versión de Typst, las fuentes, el sha256 de la
     referencia de v1 y los assets de src/. Lo que no cambió no se recompila; la
     referencia de v1, que está congelada, se compila una sola vez.
     Para comparar dos páginas, primero se comparan los SVG byte a byte; solo si
     difieren se rasterizan (rsvg-convert, a `ppi`) y se cuentan los píxeles.
  3. Ejecuta los casos del manifiesto: paridad con v1, igualdad entre páginas, tamaños
     de página, errores esperados, archivos que deben compilar (pruebas con `assert`) y
     las capas del grafo de imports (con `weft graph`).
  4. Imprime una tabla, la cobertura de la spec y sale con código 1 si algo falla.

Todo lo que genera va a out/harness/ (git lo ignora). No escribe en el resto del
repositorio. Las referencias NO se actualizan solas: la de v1 se cambia con
instalar-ref.py --force, a la vista.

Fuentes: las del sistema, o las de $INSTATYPST_FONTS si está definida.
weft: el de $WEFT, o `weft` del PATH.
"""
import argparse
import threading
import time
from concurrent.futures import Future, ThreadPoolExecutor
import fnmatch
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tomllib
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / "out" / "harness"
LOCAL = Path.home() / ".local/share/typst/packages/local"


class Falla(Exception):
    pass


# Recorte de los mensajes del compilador en la salida. --formato detalle lo quita.
LIMITE = {"on": True}


def recorta(texto: str, n: int) -> str:
    texto = texto.strip()
    return texto if not LIMITE["on"] or len(texto) <= n else texto[:n] + " […]"


def ejecutar(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, **kw)


def sha_arbol(carpeta: Path) -> str:
    h = hashlib.sha256()
    for p in sorted(carpeta.rglob("*")):
        if p.is_file():
            h.update(str(p.relative_to(carpeta)).encode() + b"\0" + p.read_bytes() + b"\0")
    return h.hexdigest()


class Harness:
    def __init__(self, manifiesto: dict):
        self.m = manifiesto
        self.ppi = int(manifiesto["ppi"])
        fuentes = os.environ.get("INSTATYPST_FONTS")
        self.fuentes = ["--font-path", fuentes] if fuentes else []
        self.jobs = max(1, int(os.environ.get("HARNESS_JOBS", "3")))
        self.pool = ThreadPoolExecutor(max_workers=self.jobs)
        self._compilados: dict[str, Future] = {}
        self._lock = threading.Lock()
        self._lock_grafo = threading.Lock()
        self._grafo: dict | None = None
        self._base: str | None = None
        self.stats = {"compilados": 0, "cache": 0}

    # ── entorno ──────────────────────────────────────────────────────────────
    def entorno(self) -> list[str]:
        faltan = [t for t in ("typst", "compare", "rsvg-convert") if not shutil.which(t)]
        if faltan:
            raise Falla("faltan herramientas: " + ", ".join(faltan))
        v = ejecutar(["typst", "--version"]).stdout.split()[1]
        if v != self.m["typst"]:
            raise Falla(f"Typst {v}, y el manifiesto exige {self.m['typst']}")
        ref = self.m["ref"]
        carpeta = LOCAL / ref["paquete"] / ref["version"]
        info = carpeta / "REF.json"
        if not info.exists():
            raise Falla(f"no está la referencia de v1: {carpeta}\n  instálala con tests/harness/instalar-ref.py --commit <commit>")
        datos = json.loads(info.read_text(encoding="utf-8"))
        actual = sha_arbol(carpeta / "src")
        if actual != datos["sha256-src"]:
            raise Falla(f"la referencia de v1 NO es la que se instaló (sha256 de src/ distinto): {carpeta}")
        # Todo lo que cambia un render y no está en los archivos .typ: versión de Typst,
        # ppi, fuentes, la referencia de v1 y los assets de src/ (json, svg, imágenes).
        assets = hashlib.sha256()
        for a in sorted((RAIZ / "src").rglob("*")):
            if a.is_file() and a.suffix != ".typ":
                assets.update(str(a.relative_to(RAIZ)).encode() + b"\0" + a.read_bytes())
        self._base = "|".join([v, str(self.ppi), os.environ.get("INSTATYPST_FONTS", ""),
                               datos["sha256-src"], assets.hexdigest()])
        return [
            f"typst {v} · ppi {self.ppi} · fuentes: {'$INSTATYPST_FONTS' if self.fuentes else 'del sistema'} · {self.jobs} en paralelo",
            f"referencia v1: {ref['paquete']} = commit {datos['commit'][:10]} ({datos['fecha-del-commit'][:10]}), src íntegro",
        ]

    # ── grafo de imports (weft): lo usan las capas y la caché ────────────────
    def grafo(self) -> dict:
        with self._lock_grafo:
            if self._grafo is None:
                weft = os.environ.get("WEFT") or shutil.which("weft")
                if not weft:
                    raise Falla("falta weft (define $WEFT o ponlo en el PATH)")
                # el grafo sale del índice de .weft/ (ignorado por git): se reconstruye
                # antes, o se leería un grafo viejo
                r = ejecutar([weft, "index"], cwd=RAIZ)
                if r.returncode != 0:
                    raise Falla("weft index falló: " + recorta(r.stderr.strip(), 140))
                r = ejecutar([weft, "graph", "--format", "json"], cwd=RAIZ)
                if r.returncode != 0:
                    raise Falla("weft graph falló: " + recorta(r.stderr.strip(), 140))
                self._grafo = json.loads(r.stdout)
            return self._grafo

    def cierre(self, archivo: str) -> list[str]:
        """El archivo y todo lo que importa, transitivamente (archivos del repo)."""
        g = self.grafo()
        if not any(n["id"] == archivo for n in g["nodes"]):
            # fuera del índice (p. ej. ignorado por git): se toma todo src/, por las dudas
            return [archivo] + sorted(str(f.relative_to(RAIZ)) for f in (RAIZ / "src").rglob("*.typ"))
        ady: dict[str, list[str]] = {}
        for e in g["edges"]:
            if e["resolved"] and not e["to"].startswith("@"):
                ady.setdefault(e["from"], []).append(e["to"])
        visto, pila = set(), [archivo]
        while pila:
            x = pila.pop()
            if x not in visto:
                visto.add(x)
                pila.extend(ady.get(x, []))
        return sorted(visto)

    def clave(self, archivo: str) -> str:
        h = hashlib.sha256(self._base.encode())
        for d in self.cierre(archivo):
            h.update(d.encode() + b"\0" + (RAIZ / d).read_bytes() + b"\0")
        return h.hexdigest()[:24]

    # ── compilar (a SVG, en paralelo y con caché por contenido) ──────────────
    def compilar(self, archivo: str) -> dict[int, Path]:
        """Compila una vez a SVG y devuelve {n.º de página: svg}. Lo que no cambió
        (el archivo, lo que importa, Typst, fuentes, v1, assets) sale de la caché."""
        with self._lock:
            fut = self._compilados.get(archivo)
            if fut is None:
                fut = self.pool.submit(self._compilar, archivo)
                self._compilados[archivo] = fut
        return fut.result()

    def _compilar(self, archivo: str) -> dict[int, Path]:
        carpeta = SALIDA / "cache" / self.clave(archivo)
        if not (carpeta / "LISTO").exists():
            tmp = carpeta.with_name(carpeta.name + ".tmp")
            shutil.rmtree(tmp, ignore_errors=True)
            tmp.mkdir(parents=True)
            r = ejecutar(["typst", "compile", "--root", str(RAIZ), *self.fuentes,
                          "--format", "svg", archivo, str(tmp / "p-{p}.svg")], cwd=RAIZ)
            if r.returncode != 0:
                raise Falla(f"{archivo} no compila:\n{recorta(r.stderr, 600)}")
            if "warning:" in r.stderr:
                avisos = sorted(set(re.findall(r"warning: .*", r.stderr)))
                raise Falla(f"{archivo} compila con avisos (cuentan como fallo): {recorta('; '.join(avisos), 300)}")
            (tmp / "LISTO").write_text(archivo + "\n", encoding="utf-8")
            shutil.rmtree(carpeta, ignore_errors=True)
            tmp.rename(carpeta)
            with self._lock:
                self.stats["compilados"] += 1
        else:
            with self._lock:
                self.stats["cache"] += 1
        return {int(re.search(r"-(\d+)\.svg$", f.name).group(1)): f for f in carpeta.glob("p-*.svg")}

    def info_paginas(self, archivo: str) -> list[tuple[float, float]]:
        """Tamaño de cada página en pt, leído del SVG (width/height en pt)."""
        svgs = self.compilar(archivo)
        out = []
        for n in sorted(svgs):
            cab = svgs[n].read_text(encoding="utf-8")[:400]
            w = float(re.search(r'width="([\d.]+)pt"', cab).group(1))
            h = float(re.search(r'height="([\d.]+)pt"', cab).group(1))
            out.append((w, h))
        return out

    def pagina(self, archivo: str, n: int) -> Path:
        svgs = self.compilar(archivo)
        if n not in svgs:
            raise Falla(f"{archivo} tiene {len(svgs)} páginas y se pidió la {n}")
        return svgs[n]

    def png(self, svg: Path) -> Path:
        """Rasteriza un SVG a self.ppi (una vez; queda junto al SVG en la caché)."""
        png = svg.with_suffix(".png")
        if not png.exists():
            tmp = png.with_name(png.stem + f".{threading.get_ident()}.tmp.png")
            r = ejecutar(["rsvg-convert", "--dpi-x", str(self.ppi), "--dpi-y", str(self.ppi),
                          str(svg), "-o", str(tmp)])
            if r.returncode != 0:
                raise Falla(f"rsvg-convert falló con {svg}: {recorta(r.stderr, 160)}")
            tmp.replace(png)
        return png

    def distintos(self, a: Path, b: Path, nombre: str) -> tuple[int, bool]:
        """(píxeles distintos, ¿SVG idéntico?). Primero compara los SVG byte a byte;
        solo si difieren rasteriza los dos y cuenta píxeles: un SVG distinto puede
        dibujar lo mismo."""
        if a.read_bytes() == b.read_bytes():
            return 0, True
        SALIDA.joinpath("diff").mkdir(parents=True, exist_ok=True)
        diff = SALIDA / "diff" / f"{nombre}.png"
        r = ejecutar(["compare", "-metric", "AE", str(self.png(a)), str(self.png(b)), str(diff)])
        if r.returncode == 2:
            raise Falla("imágenes de tamaño distinto: " + recorta(r.stderr, 160))
        n = int(float(r.stderr.strip().split()[0]))
        if n == 0:
            diff.unlink(missing_ok=True)
        return n, False

    # ── casos ────────────────────────────────────────────────────────────────
    def caso(self, c: dict) -> str:
        tipo = c["tipo"]
        if tipo == "paridad":
            a, b = c["a"], c["b"]
            pa, pb = self.pagina(a["archivo"], a["pagina"]), self.pagina(b["archivo"], b["pagina"])
            n, mismo = self.distintos(pa, pb, c["id"])
            if n > c.get("max-ae", 0):
                raise Falla(f"{n} píxeles distintos (máximo {c.get('max-ae', 0)}); diferencia en out/harness/diff/{c['id']}.png")
            if mismo:
                return "SVG idéntico"
            return "0 píxeles distintos (SVG distinto)" if n == 0 else f"{n} píxeles distintos (tolerados)"
        if tipo == "igualdad":
            ps = [self.pagina(c["archivo"], n) for n in c["paginas"]]
            todos = True
            for k, p in enumerate(ps[1:], 1):
                n, mismo = self.distintos(ps[0], p, f"{c['id']}-{c['paginas'][k]}")
                todos = todos and mismo
                if n:
                    raise Falla(f"la página {c['paginas'][k]} difiere de la {c['paginas'][0]} en {n} píxeles")
            return f"{len(ps)} páginas idénticas" + (" (SVG idéntico)" if todos else " (0 píxeles distintos)")
        if tipo == "tamanos":
            real = [(round(w), round(h)) for w, h in self.info_paginas(c["archivo"])]
            esperado = [tuple(t) for t in c["tamanos"]]
            if real != esperado:
                raise Falla(f"tamaños {real}, se esperaban {esperado}")
            return f"{len(real)} páginas con el tamaño esperado"
        if tipo == "error":
            tmp = SALIDA / "tmp"
            tmp.mkdir(parents=True, exist_ok=True)
            f = tmp / (c["id"] + ".typ")
            f.write_text(c["fuente"], encoding="utf-8")
            r = ejecutar(["typst", "compile", "--root", str(RAIZ), *self.fuentes, "--format", "svg",
                          str(f), str(tmp / (c["id"] + "-{p}.svg"))], cwd=RAIZ)
            if r.returncode == 0:
                raise Falla("debía fallar y compiló")
            if c["espera"] not in r.stderr:
                raise Falla(f"falla, pero sin «{c['espera']}»: {recorta(r.stderr.strip().splitlines()[0] if LIMITE["on"] else r.stderr, 140)}")
            return f"falla con «{c['espera']}»"
        if tipo == "compila":
            n = len(self.compilar(c["archivo"]))
            return f"compila sin errores ni avisos ({n} página{'s' if n != 1 else ''})"
        if tipo == "capas":
            return self.capas(c)
        raise Falla(f"tipo de caso desconocido: {tipo}")

    # ── capas: el grafo de imports de `raiz` respeta las capas declaradas ───
    def capas(self, c: dict) -> str:
        g = self.grafo()
        raiz = c["raiz"].rstrip("/") + "/"
        capas = c["capas"]

        def capa(ruta: str) -> str | None:
            rel = ruta[len(raiz):]
            hits = [k["nombre"] for k in capas if any(fnmatch.fnmatch(rel, pat) for pat in k["archivos"])]
            if len(hits) > 1:
                raise Falla(f"{ruta} está en varias capas: {', '.join(hits)}")
            return hits[0] if hits else None

        puede = {k["nombre"]: set(k["puede"]) for k in capas}
        # aislar = N: los archivos de la capa se agrupan por sus N primeros componentes
        # de ruta (presets/swiss, presets/inscription…) y no se importan entre grupos
        aislar = {k["nombre"]: k.get("aislar", 0) for k in capas}

        def grupo(ruta: str, n: int) -> str:
            return "/".join(ruta[len(raiz):].split("/")[:n])
        propios = [n["id"] for n in g["nodes"] if n["kind"] == "file" and n["id"].startswith(raiz)]
        problemas = [f"{f} no está en ninguna capa" for f in propios if capa(f) is None]
        aristas = [e for e in g["edges"] if e["from"].startswith(raiz)]
        for e in aristas:
            if not e["resolved"]:
                problemas.append(f"{e['from']}:{e['line']} importa {e['to']}, que no existe")
                continue
            if not e["to"].startswith(raiz):
                problemas.append(f"{e['from']}:{e['line']} importa {e['to']}, fuera de {raiz}")
                continue
            de, a = capa(e["from"]), capa(e["to"])
            if de and a and a not in puede[de]:
                problemas.append(f"{e['from']}:{e['line']} → {e['to']}: {de} no puede importar {a}")
            elif de and de == a and aislar.get(de):
                g1, g2 = grupo(e["from"], aislar[de]), grupo(e["to"], aislar[de])
                if g1 != g2:
                    problemas.append(f"{e['from']}:{e['line']} → {e['to']}: {de} es aislada, {g1} no puede importar {g2}")
        for ciclo in g["cycles"]:
            if any(str(x).startswith(raiz) for x in ciclo):
                problemas.append("ciclo: " + " → ".join(map(str, ciclo)))
        if problemas:
            todo = "; ".join(problemas)
            raise Falla(f"{len(problemas)} problema(s): " + (recorta(todo, 400) if LIMITE["on"] else todo))
        return f"{len(aristas)} imports de {len(propios)} archivos respetan {len(capas)} capas"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--solo", nargs="+", metavar="ID", help="solo estos casos")
    ap.add_argument("--lista", action="store_true", help="lista los casos y la cobertura de la spec, sin ejecutar")
    ap.add_argument("--formato", choices=["tabla", "breve", "detalle", "json"], default="tabla",
                    help="tabla: todos los casos (por defecto) · breve: solo los que fallan · "
                         "detalle: tabla con los mensajes del compilador completos · json: legible por máquinas")
    ap.add_argument("--preset", nargs="+", metavar="NOMBRE", help="solo los casos de estos presets")
    ap.add_argument("--rapido", action="store_true", help="sin los casos marcados `pesado = true`")
    ap.add_argument("--manifiesto", default=str(Path(__file__).with_name("manifest.toml")))
    a = ap.parse_args()

    m = tomllib.loads(Path(a.manifiesto).read_text(encoding="utf-8"))
    casos = m["caso"]
    ids = [c["id"] for c in casos]
    if len(set(ids)) != len(ids):
        sys.exit("manifiesto: hay ids de caso repetidos")
    if a.solo:
        desconocidos = [i for i in a.solo if i not in ids]
        if desconocidos:
            sys.exit("no existen esos casos: " + ", ".join(desconocidos))
        casos = [c for c in casos if c["id"] in a.solo]
    if a.preset:
        conocidos = {c.get("preset") for c in m["caso"]} - {None}
        desconocidos = [x for x in a.preset if x not in conocidos]
        if desconocidos:
            sys.exit("ningún caso es de esos presets: " + ", ".join(desconocidos) + " (hay: " + ", ".join(sorted(conocidos)) + ")")
        casos = [c for c in casos if c.get("preset") in a.preset]
    if a.rapido:
        casos = [c for c in casos if not c.get("pesado")]

    spec = m["spec"]["casos"]
    cubiertos = {s: [c["id"] for c in m["caso"] if s in c.get("spec", [])] for s in spec}

    if a.lista:
        for c in m["caso"]:
            extra = (f"  preset: {c['preset']}" if c.get("preset") else "") + ("  (pesado)" if c.get("pesado") else "")
            print(f"  {c['tipo']:9} {c['id']:42} spec: {', '.join(c.get('spec', [])) or '—'}{extra}")
        print(); print_cobertura(cubiertos)
        return 0

    LIMITE["on"] = a.formato != "detalle"
    h = Harness(m)
    try:
        entorno = h.entorno()
    except Falla as e:
        if a.formato == "json":
            print(json.dumps({"entorno": str(e), "ok": False}, ensure_ascii=False))
        else:
            print("ENTORNO: " + str(e))
        return 2

    def correr(c: dict) -> tuple[str, str, str, str]:
        try:
            return ("ok", c["tipo"], c["id"], h.caso(c))
        except Falla as e:
            return ("FALLA", c["tipo"], c["id"], str(e))

    inicio = time.monotonic()
    # los casos esperan a sus compilaciones, que corren en el pool de h (h.jobs a la vez)
    with ThreadPoolExecutor(max_workers=8) as casos_pool:
        filas = list(casos_pool.map(correr, casos))
    h.pool.shutdown()
    fallos = sum(1 for f in filas if f[0] != "ok")
    resumen = (f"{h.stats['compilados']} archivos compilados, {h.stats['cache']} de la caché, "
               f"{time.monotonic() - inicio:.0f} s")

    if a.formato == "json":
        print(json.dumps({
            "ok": fallos == 0, "entorno": entorno, "resumen": resumen,
            "casos": [{"estado": e, "tipo": t, "id": i, "detalle": d} for e, t, i, d in filas],
            "spec-sin-cobertura": [s for s, ids in cubiertos.items() if not ids],
        }, ensure_ascii=False, indent=2))
        return 1 if fallos else 0

    if a.formato != "breve":
        for linea in entorno:
            print(linea)
        print()
    mostrar = [f for f in filas if f[0] != "ok"] if a.formato == "breve" else filas
    if mostrar:
        ancho = max(len(f[2]) for f in mostrar)
    for estado, tipo, ident, detalle in mostrar:
        marca = "  ✓" if estado == "ok" else "  ✗"
        if "\n" in detalle:
            sangria = " " * 6
            detalle = "\n" + "\n".join(sangria + l for l in detalle.splitlines())
        print(f"{marca} {tipo:9} {ident:{ancho}}  {detalle}")
    if a.formato != "breve":
        print()
        print_cobertura(cubiertos)
    print(("\n" if a.formato != "breve" else "") + f"{len(filas) - fallos} de {len(filas)} casos bien" + (f", {fallos} FALLAN" if fallos else "") + f" · {resumen}")
    return 1 if fallos else 0


def print_cobertura(cubiertos: dict) -> None:
    con = [s for s, ids in cubiertos.items() if ids]
    sin = [s for s, ids in cubiertos.items() if not ids]
    print("casos de la spec cubiertos: " + (", ".join(con) or "ninguno"))
    if sin:
        print("SIN COBERTURA (la spec los describe y el harness no los prueba): " + ", ".join(sin))


if __name__ == "__main__":
    sys.exit(main())
