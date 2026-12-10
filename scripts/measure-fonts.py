#!/usr/bin/env python3
"""Genera src/modules/typography/font-faces.typ: por cada token de font-tokens.typ, los cortes que Typst ve en Fonts/
(estilo y pesos) y las características OpenType (GSUB/GPOS) que traen sus archivos.

    python3 scripts/measure-fonts.py            # escribe el .typ
    python3 scripts/measure-fonts.py --ver tok  # imprime lo medido de un token (o "todos")

Los cortes salen de `typst fonts --variants --font-path Fonts --ignore-system-fonts` (lo que el compilador resuelve de
verdad: familia, estilo, peso o rango del eje wght); las características, de fontTools sobre esos mismos archivos.
No edites el .typ a mano: se regenera. Necesita typst y fontTools (pip install fonttools).
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

from fontTools.ttLib import TTFont

RAIZ = Path(__file__).resolve().parent.parent
SALIDA = RAIZ / "src" / "modules" / "typography" / "font-faces.typ"
TOKENS = RAIZ / "src" / "modules" / "typography" / "font-tokens.typ"

# Características de compostura que un diseñador pide (el resto, kern, mark, ccmp, locl…, las aplica el motor solo).
UTILES = {"liga", "clig", "dlig", "hlig", "calt", "smcp", "c2sc", "pcap", "c2pc", "onum", "lnum", "pnum", "tnum", "zero", "frac",
          "ordn", "sups", "subs", "sinf", "numr", "dnom", "salt", "swsh", "cswh", "titl", "case", "cpsp", "hist", "ital", "jp04"}
UTILES |= {f"ss{n:02d}" for n in range(1, 21)} | {f"cv{n:02d}" for n in range(1, 100)}


def familias_typst():
    """familia -> [(archivo, estilo, peso | (min, max))] según `typst fonts --variants`."""
    out = subprocess.run(["typst", "fonts", "--variants", "--font-path", str(RAIZ / "Fonts"), "--ignore-system-fonts"],
                         capture_output=True, text=True, cwd=RAIZ).stdout
    fam, cortes, actual = None, {}, None
    for linea in out.splitlines():
        if linea and not linea.startswith((" ", "\t")):
            fam = linea.strip()
            cortes[fam] = []
        elif fam and re.search(r"[├└]", linea):
            actual = re.sub(r"^[\s├└─]+", "", linea).replace(" (Variable)", "").strip()
            cortes[fam].append({"archivo": actual})
        elif fam and cortes[fam]:
            c = cortes[fam][-1]
            c.setdefault("estilo", "normal")  # un variable con eje slnt imprime «Slant:» y no «Style:»
            m = re.search(r"Style: (\w+)", linea)
            if m:
                c["estilo"] = m.group(1).lower()
            m = re.search(r"Weight: (\d+)-(\d+)", linea)
            if m:
                c["peso"] = (int(m.group(1)), int(m.group(2)))
            else:
                m = re.search(r"Weight: (\d+)", linea)
                if m:
                    c["peso"] = int(m.group(1))
    return cortes


def tokens():
    s = TOKENS.read_text(encoding="utf-8")
    return re.findall(r'^\s*"([a-z0-9-]+)": \(\s*family: "([^"]+)"', s, re.M)


def caracteristicas(ruta):
    f = TTFont(ruta, lazy=True, fontNumber=0)
    tags = set()
    for tabla in ("GSUB", "GPOS"):
        if tabla in f and f[tabla].table.FeatureList:
            tags |= {r.FeatureTag for r in f[tabla].table.FeatureList.FeatureRecord}
    return tags & UTILES


def medir():
    cortes = familias_typst()
    res = {}
    for clave, familia in tokens():
        if familia not in cortes:
            print(f"AVISO {clave}: Typst no ve la familia {familia!r}", file=sys.stderr)
            continue
        estilos, feats, leidos = {}, set(), 0
        for c in cortes[familia]:
            e = estilos.setdefault(c["estilo"], {"pesos": set(), "rango": None})
            p = c["peso"]
            if isinstance(p, tuple):
                e["rango"] = p if e["rango"] is None else (min(e["rango"][0], p[0]), max(e["rango"][1], p[1]))
            else:
                e["pesos"].add(p)
            if c["archivo"].startswith("("):  # «(Embedded)»: la fuente va dentro de Typst, no hay archivo que leer
                continue
            try:
                feats |= caracteristicas(RAIZ / c["archivo"])
                leidos += 1
            except Exception as ex:  # archivo ilegible: se anota y se sigue
                print(f"AVISO {clave}: {c['archivo']}: {ex}", file=sys.stderr)
        res[clave] = (familia, estilos, sorted(feats) if leidos else None)
    return res


def typst(res):
    filas = []
    for clave, (fam, estilos, feats) in sorted(res.items()):
        est = []
        for nombre in ("normal", "italic", "oblique"):
            if nombre not in estilos:
                continue
            e = estilos[nombre]
            pesos = ", ".join(map(str, sorted(e["pesos"]))) + ("," if len(e["pesos"]) == 1 else "")
            rango = f"({e['rango'][0]}, {e['rango'][1]})" if e["rango"] else "none"
            est.append(f"{nombre}: (weights: ({pesos}), range: {rango})")
        fs = "none" if feats is None else "(" + ", ".join(f'"{x}"' for x in feats) + ("," if len(feats) == 1 else "") + ")"
        filas.append(f'  "{clave}": (styles: ({", ".join(est)},), features: {fs}),')
    cab = ("// GENERADO por scripts/measure-fonts.py desde `typst fonts --variants` y fontTools: no editar a mano.\n"
           "// token -> (styles: estilo -> (weights: pesos de los archivos estáticos, range: (min, max) del eje wght o none),\n"
           "//           features: las características OpenType de compostura que traen los archivos; none = no medidas,\n"
           "//           la fuente va dentro de Typst y no hay archivo que leer).\n\n#let faces = (\n")
    return cab + "\n".join(filas) + "\n)\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ver")
    a = ap.parse_args()
    res = medir()
    if a.ver:
        for k, (fam, est, feats) in res.items():
            if a.ver in ("todos", k):
                print(k, fam, {n: (sorted(e["pesos"]), e["rango"]) for n, e in est.items()}, feats)
        return
    SALIDA.write_text(typst(res), encoding="utf-8")
    print(f"{len(res)} tokens -> {SALIDA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
