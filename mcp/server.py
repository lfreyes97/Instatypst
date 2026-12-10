#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["mcp>=1.2,<2"]
# ///
"""Servidor MCP de Instatypst.

Envoltorio delgado sobre el repo: no copia nada del paquete, lo consulta.
Paletas, plantillas y fuentes se leen en vivo; compilar usa el `typst` del sistema.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import time
from pathlib import Path

from mcp.server.fastmcp import FastMCP

REPO = Path(__file__).resolve().parent.parent
FUENTES = REPO / "Fonts"
SALIDA = REPO / "salida" / "mcp"

# Atajos de formato de Instagram → artboard de v2 (los nombres reales salen de
# src/core/artboard.typ: `formats`, ver `listar_plantillas`).
FORMATOS = {
    "feed-4x5": "portrait",
    "feed-1x1": "square",
    "story": "story",
}
IMPORT = '#import "/src/lib.typ": *\n'  # con --root = REPO

mcp = FastMCP("instatypst")


def _typst(*args: str, timeout: int = 600) -> subprocess.CompletedProcess:
    env = {**os.environ, "TYPST_FONT_PATHS": str(FUENTES)}
    return subprocess.run(
        ["typst", *args], capture_output=True, text=True, env=env, timeout=timeout
    )


def _slug(nombre: str) -> str:
    s = re.sub(r"[^a-zA-Z0-9_-]+", "-", nombre).strip("-")
    return s or "pieza"


def _desbordes(typ: Path) -> list[dict]:
    """Las marcas `overflow` que dejan los presets que no fallan al no caber (`quotation`): un `metadata`
    con la etiqueta <instatypst-issue> (spec/mcp.md §7)."""
    r = _typst("eval", "--root", str(REPO), "--in", str(typ),
               "query(<instatypst-issue>).map(m => m.value).filter(v => v.at(\"instatypst\", default: none) == \"overflow\")")
    if r.returncode != 0:
        return []
    try:
        return json.loads(r.stdout) or []
    except Exception:
        return []


def _compilar(typ: Path, salida: Path, ppi: float) -> str:
    """Compila y devuelve un informe de texto. Detecta el desborde de página."""
    salida.parent.mkdir(parents=True, exist_ok=True)
    antes = salida.stat().st_mtime if salida.exists() else 0
    t0 = time.time()
    r = _typst("compile", "--root", str(REPO), str(typ), str(salida), "--ppi", str(ppi))
    err = "\n".join(l for l in r.stderr.splitlines() if not l.startswith("instatypst:"))
    if r.returncode != 0:
        if "multiple images" in err:
            return (
                "ERROR: la pieza ocupa más de una página (el texto se desbordó). "
                "Baja el tamaño de letra o los márgenes. El PNG anterior no se actualizó."
            )
        return f"ERROR de Typst:\n{err}"
    if not salida.exists() or salida.stat().st_mtime < max(antes, t0 - 1):
        return "ERROR: Typst no devolvió error pero el PNG no se actualizó."
    try:
        from struct import unpack

        with salida.open("rb") as f:
            f.seek(16)
            w, h = unpack(">II", f.read(8))
        dim = f"{w}×{h}px"
    except Exception:
        dim = "?"
    aviso = f"\nAvisos:\n{err}" if err.strip() else ""
    desbordes = _desbordes(typ)
    if desbordes:
        return (
            "ERROR (overflow): la cita no cabe ni a su cuerpo mínimo; se dibujó achicada hasta el suelo y "
            "recortada. Acórtala o usa un formato más alto.\n"
            + "\n".join(f"  {d.get('preset')} · {d.get('variant')} (mínimo {d.get('min-size')})" for d in desbordes)
            + f"\nPNG (para revisar): {salida}"
        )
    return f"OK: {salida} ({dim}, {salida.stat().st_size // 1024} KB){aviso}"


# ── descubrimiento (en vivo) ─────────────────────────────────


@mcp.tool()
def ayuda() -> str:
    """Guía de uso de Instatypst (SKILL.md del repo). Léela antes de diseñar."""
    return (REPO / "SKILL.md").read_text(encoding="utf-8")


def _eval_json(codigo: str, expr: str):
    """Evalúa `expr` (una expresión Typst que devuelve datos) tras `codigo` y la lee como JSON."""
    import json
    SALIDA.mkdir(parents=True, exist_ok=True)  # dentro del repo: Typst exige el archivo bajo --root
    f = SALIDA / "_consulta.typ"
    f.write_text(codigo + f"\n#metadata({expr}) <q>\n", encoding="utf-8")
    r = _typst("query", "--root", str(REPO), str(f), "<q>", "--field", "value", "--one", "--format", "json")
    if r.returncode != 0:
        raise RuntimeError("\n".join(l for l in r.stderr.splitlines() if l.strip()))
    return json.loads(r.stdout)


@mcp.tool()
def listar_paletas() -> str:
    """Temas de color (roles paper/ink/quiet/accent/guide) y catálogo de paletas (tw4, rx, oc).

    Un color se pide por texto en cualquier campo: "tw4-blue-600", "rx-tomato-9-dark", "oc-teal-6".
    """
    try:
        d = _eval_json(
            '#import "/src/modules/color/color.typ": themes\n'
            '#import "/src/modules/color/palettes.typ": palettes\n',
            "(themes: themes.pairs().map(((k, t)) => (k, t.pairs().map(((r, c)) => (r, c.to-hex())).to-dict())).to-dict(),"
            " catalog: palettes.providers().map(p => (p, (families: palettes.families(p), steps: palettes.steps(p)))).to-dict())",
        )
    except RuntimeError as e:
        return f"ERROR de Typst:\n{e}"
    out = ["Temas:"]
    for n, roles in d["themes"].items():
        out.append(f"  {n}: " + ", ".join(f"{r} {c}" for r, c in roles.items()))
    out.append("Catálogo (prefijo-familia-paso[-variante]):")
    for p, c in d["catalog"].items():
        out.append(f"  {p}: {len(c['families'])} familias ({', '.join(c['families'])}); pasos {', '.join(c['steps'])}")
    return "\n".join(out)


@mcp.tool()
def listar_plantillas() -> str:
    """Presets de v2 (src/presets/), formatos de lámina y ejemplos mínimos (tests/*.typ)."""
    pres = sorted(p.name for p in (REPO / "src" / "presets").iterdir() if p.is_dir())
    try:
        fm = _eval_json(
            '#import "/src/core/artboard.typ": formats\n', "formats"
        )
        formatos = ", ".join(f"{k} {v[0]}×{v[1]}" for k, v in fm.items())
    except RuntimeError as e:
        formatos = f"(no pude leerlos: {e})"
    ej = sorted(p.stem for p in (REPO / "tests").glob("*.typ"))
    return (
        f"Presets (frame(preset: \"…\")): plain, {', '.join(pres)}\n"
        f"Formatos (artboard:): {formatos}\n"
        f"Ejemplos en tests/: {', '.join(ej)}"
    )


@mcp.tool()
def ver_plantilla(nombre: str) -> str:
    """Código de un ejemplo mínimo (tests/<nombre>.typ, ej. 'swiss') o, si no hay, la cabecera
    documentada del preset (src/presets/<nombre>/<nombre>.typ) con sus elementos y opciones."""
    n = _slug(nombre)
    p = REPO / "tests" / f"{n}.typ"
    if p.exists():
        return p.read_text(encoding="utf-8")
    for q in (REPO / "src" / "presets" / n / f"{n}.typ", REPO / "src" / n / f"{n}.typ"):
        if q.exists():
            cab = []
            for l in q.read_text(encoding="utf-8").splitlines():
                if l.startswith("//"):
                    cab.append(l)
                elif cab:
                    break
            return "\n".join(cab)
    return f"No existe '{nombre}'. Usa listar_plantillas."


@mcp.tool()
def listar_fuentes(filtro: str = "") -> str:
    """Familias tipográficas que Typst ve con las fuentes de Instatypst. Filtro opcional."""
    r = _typst("fonts")
    fams = sorted({l.strip() for l in r.stdout.splitlines() if l.strip()})
    if filtro:
        fams = [f for f in fams if filtro.lower() in f.lower()]
    return "\n".join(fams) or "Sin coincidencias."


# ── contraste ────────────────────────────────────────────────


def _lum(hexcol: str) -> float:
    h = hexcol.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    if not re.fullmatch(r"[0-9a-fA-F]{6}", h):
        raise ValueError(f"color inválido: {hexcol!r} (usa #RRGGBB)")
    c = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


@mcp.tool()
def contraste(color_a: str, color_b: str) -> str:
    """Proporción de contraste WCAG entre dos colores #RRGGBB, con veredicto AA/AAA."""
    try:
        la, lb = _lum(color_a), _lum(color_b)
    except ValueError as e:
        return f"ERROR: {e}"
    r = (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    nivel = "AAA" if r >= 7 else "AA" if r >= 4.5 else "AA solo texto grande" if r >= 3 else "NO cumple"
    return f"{r:.1f}:1 → {nivel}"


# ── compilar ─────────────────────────────────────────────────


@mcp.tool()
def compilar(archivo: str, salida: str = "", ppi: float = 72) -> str:
    """Compila un .typ existente a PNG (una sola página).

    Para Instagram usa ppi=72 (1080pt → 1080px). Si no das `salida`, usa
    <archivo>.png junto al original. Detecta desbordes de página.
    """
    typ = Path(archivo).expanduser().resolve()
    if not typ.exists():
        return f"No existe {typ}"
    out = Path(salida).expanduser().resolve() if salida else typ.with_suffix(".png")
    return _compilar(typ, out, ppi)


@mcp.tool()
def renderizar(codigo: str, nombre: str = "pieza", ppi: float = 72) -> str:
    """Compila código Typst (con `#import "/src/lib.typ": *`, el paquete del repo) a PNG.

    Escribe en salida/mcp/<nombre>.typ y .png dentro del repo (ignorado por git).
    """
    SALIDA.mkdir(parents=True, exist_ok=True)
    typ = SALIDA / f"{_slug(nombre)}.typ"
    typ.write_text(codigo, encoding="utf-8")
    return _compilar(typ, typ.with_suffix(".png"), ppi)


@mcp.tool()
def tarjeta_texto(
    texto: str,
    fondo: str = "#691322",
    formato: str = "feed-4x5",
    fuente: str = "EB Garamond",
    peso: int = 500,
    autor: str = "",
    nombre: str = "tarjeta",
) -> str:
    """Tarjeta de texto sobre fondo liso: `frame(preset: "plain", variant: "post")`, texto ajustado.

    `formato`: feed-4x5 (portrait 1080×1350, por defecto), feed-1x1 (square), story, o cualquier
    nombre de `formats` (twitter, linkedin…). `fondo`: #RRGGBB; la tinta (blanco o negro) se elige
    sola para que sea legible. `fuente`: una familia o una pareja tipográfica.
    """
    from json import dumps

    artboard = FORMATOS.get(formato, formato)
    if not re.fullmatch(r"#[0-9a-fA-F]{6}", fondo):
        return "ERROR: fondo debe ser #RRGGBB"
    tinta = "#ffffff" if _lum(fondo) < 0.18 else "#000000"
    q = lambda v: dumps(v, ensure_ascii=False)  # cadena Typst válida
    cuerpo = (
        f'#frame(preset: "plain", variant: "post", artboard: {q(artboard)},\n'
        f'  theme: (paper: rgb({q(fondo)}), ink: rgb({q(tinta)})), fonts: {q(fuente)})[\n'
        f'  #main(size: auto, weight: {peso})[#eval({q(texto)}, mode: "markup")]\n'
    )
    if autor:
        cuerpo += f"  #author[#eval({q(autor)}, mode: \"markup\")]\n"
    cuerpo += "]\n"
    return renderizar(IMPORT + cuerpo, nombre)


# ── desarrollo del paquete (solo lectura / compilación) ──────


def _compilar_pdf(typ: Path, tmp: Path) -> tuple[Path, bool, str]:
    out = tmp / (typ.relative_to(REPO).as_posix().replace("/", "__") + ".pdf")
    try:
        r = _typst("compile", "--root", str(REPO), str(typ), str(out), timeout=300)
    except subprocess.TimeoutExpired:
        return typ, False, "timeout (300 s)"
    if r.returncode == 0:
        return typ, True, ""
    lineas = [l for l in r.stderr.splitlines() if l.startswith("error")]
    return typ, False, lineas[0] if lineas else r.stderr.strip()[:200]


@mcp.tool()
def verificar(carpeta: str = "tests", filtro: str = "") -> str:
    """Prueba de regresión: compila los .typ de una carpeta del repo y reporta cuáles fallan.

    `carpeta`: relativa al repo (por defecto `tests`, los casos de v2; también `showcase`, `demo`, `docs`).
    `filtro`: texto que debe contener el nombre del archivo. Los PDF van a un
    directorio temporal, no al repo. Las láminas pesadas pueden tardar minutos.
    """
    import tempfile
    from concurrent.futures import ThreadPoolExecutor

    base = (REPO / carpeta).resolve()
    if REPO not in base.parents and base != REPO:
        return "ERROR: la carpeta debe estar dentro del repo."
    archivos = sorted(
        p for p in base.rglob("*.typ") if not p.name.startswith("_") and filtro in p.name
    )
    if not archivos:
        return "No encontré archivos .typ."
    with tempfile.TemporaryDirectory() as t:
        with ThreadPoolExecutor(max_workers=4) as ex:
            res = list(ex.map(lambda p: _compilar_pdf(p, Path(t)), archivos))
    fallos = [(p, m) for p, ok, m in res if not ok]
    lineas = [f"{len(res) - len(fallos)}/{len(res)} compilan."]
    for p, m in fallos:
        lineas.append(f"FALLA {p.relative_to(REPO)}: {m}")
    return "\n".join(lineas)


@mcp.tool()
def auditar_paletas(medio: str = "screen") -> str:
    """Audita el contraste de cada tema (`themes`) con los verificadores de `palettes.verify`.

    Revisa ink/paper, quiet/paper, accent/paper y guide/paper con el umbral de su nivel
    (body, large, line) para el `medio`: screen, wallpaper o print. Informa solo lo que no pasa.
    Resuelve con Typst, así que refleja el estado real de src/.
    """
    try:
        d = _eval_json(
            '#import "/src/modules/color/color.typ": themes\n'
            '#import "/src/modules/color/palettes.typ": palettes\n',
            f'themes.pairs().map(((k, t)) => (k, palettes.verify.theme(t, medium: "{medio}"))).to-dict()',
        )
    except RuntimeError as e:
        return f"ERROR de Typst:\n{e}"
    avisos = []
    for nombre, filas in d.items():
        for r in filas:
            if r["pass"] is False:
                avisos.append(f"{nombre}: {r['pair']} ({r['level']}) {r['name']} {r['value']:.2f} {r['unit']} (mín. {r['min']})")
    cab = f"{len(d)} temas auditados para {medio}; {len(avisos)} avisos."
    return "\n".join([cab, *avisos])


def _publicas(src: Path) -> list[dict]:
    """Funciones públicas (`#let nombre(...)`, sin `_`) de un .typ: firma y comentario previo."""
    txt = src.read_text(encoding="utf-8")
    lineas = txt.splitlines()
    out = []
    for m in re.finditer(r"^#let ([a-zA-Z][\w-]*)\(", txt, re.M):
        i, prof = m.end(), 1
        while i < len(txt) and prof:
            prof += {"(": 1, ")": -1}.get(txt[i], 0)
            i += 1
        nro = txt.count("\n", 0, m.start())
        com = []
        j = nro - 1
        while j >= 0 and lineas[j].lstrip().startswith("//"):
            com.insert(0, lineas[j].lstrip().lstrip("/").strip())
            j -= 1
        firma = " ".join(txt[m.end() : i - 1].split())
        out.append({"nombre": m.group(1), "firma": firma, "linea": nro + 1, "doc": " ".join(c for c in com if c)})
    return out


def _fuentes_src() -> list[Path]:
    """Los .typ de src/ (sin el enlace simbólico `src/src`, que es un bucle)."""
    base = REPO / "src"
    out = []
    for p in sorted(base.rglob("*.typ")):
        rel = p.relative_to(base)
        if rel.parts[0] == "src" or "vendors" in rel.parts:
            continue
        out.append(p)
    return out


def _mod(p: Path) -> str:
    return p.relative_to(REPO / "src").with_suffix("").as_posix()


@mcp.tool()
def api(modulo: str = "") -> str:
    """Funciones públicas de src/ con su firma real, línea y comentario previo.

    `modulo`: ruta sin extensión relativa a src/ (ej. `modules/fleurones/fleurones`, `frame`) o
    solo el nombre del archivo (`fleurones`). Vacío = resumen de todos.
    Úsala para escribir o revisar documentación sin inventar parámetros.
    """
    archivos = _fuentes_src()
    if modulo:
        archivos = [p for p in archivos if _mod(p) == modulo or p.stem == modulo]
        if not archivos:
            return f"No existe src/{modulo}.typ"
    out = []
    for p in archivos:
        fs = _publicas(p)
        if not fs:
            continue
        if modulo:
            out.append(f"## {_mod(p)}")
            for f in fs:
                out.append(f"- {f['nombre']}({f['firma']})  [src/{_mod(p)}.typ:{f['linea']}]")
                if f["doc"]:
                    out.append(f"    {f['doc'][:240]}")
        else:
            out.append(f"{_mod(p)}: {', '.join(f['nombre'] for f in fs)}")
    return "\n".join(out)


@mcp.tool()
def cobertura_manual() -> str:
    """Compara docs/manual.typ con src/: qué funciones públicas no se mencionan en el manual.

    Una función cuenta como documentada si su nombre aparece en el manual. Agrupa por archivo.
    Las funciones con nombre de una sola letra o interno (`_`) no cuentan.
    """
    manual = (REPO / "docs" / "manual.typ").read_text(encoding="utf-8")
    falta, total, hechas = [], 0, 0
    for p in _fuentes_src():
        fs = [f for f in _publicas(p) if len(f["nombre"]) > 1]
        if not fs:
            continue
        sin = [f["nombre"] for f in fs if not re.search(r"(?<![\w-])" + re.escape(f["nombre"]) + r"(?![\w-])", manual)]
        total += len(fs)
        hechas += len(fs) - len(sin)
        if sin:
            falta.append(f"{_mod(p)}: {', '.join(sin)}")
    cab = f"{hechas}/{total} funciones públicas aparecen en el manual."
    return "\n".join([cab, *falta])


if __name__ == "__main__":
    mcp.run()
