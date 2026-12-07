#!/usr/bin/env python3
"""Audita el registro de fuentes (src/modules/typography/font-tokens.typ) contra lo que hay en Fonts/.

    python3 scripts/auditar-fuentes.py            # problemas; sale con 1 si hay errores
    python3 scripts/auditar-fuentes.py --tabla    # además, las tablas de soporte de griego y hebreo (fuentes y parejas)
    python3 scripts/auditar-fuentes.py --fonts RUTA   # otra carpeta de fuentes (por defecto Fonts/)

Comprueba:
  ERROR  una familia de un token que Typst no ve (nombre mal escrito o fuente sin instalar)
  ERROR  un token declara `scripts` con una escritura que la fuente no cubre (cobertura de glifos, fc-scan)
  AVISO  una fuente cubre una escritura completa y el token no la declara
  ERROR  un rol `greek` o `hebrew` de una pareja que apunta a una fuente que no declara o no cubre esa escritura
  AVISO  una carpeta de Fonts/ sin archivo de licencia

Cobertura: monotónico = 47 letras y tonos griegos; politónico = bloque U+1F00-1FFF; hebreo = 27 letras,
20 puntos (niqqud, dagesh, shin/sin, rafe) y 31 taamim. Mide glifos, no el dibujo ni el posicionamiento
de las marcas: eso se mira renderizando un versículo.
Necesita typst y fc-scan (fontconfig).
"""
import argparse
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent

GRIEGO_MONO = (set(range(0x391, 0x3A2)) | set(range(0x3A3, 0x3AA)) | set(range(0x3B1, 0x3CA))
               | {0x386, 0x388, 0x389, 0x38A, 0x38C, 0x38E, 0x38F, 0x3AC, 0x3AD, 0x3AE, 0x3AF, 0x3CC, 0x3CD, 0x3CE, 0x390, 0x3B0, 0x3C2})
GRIEGO_POLI = (set(range(0x1F00, 0x1F16)) | set(range(0x1F18, 0x1F1E)) | set(range(0x1F20, 0x1F46)) | set(range(0x1F48, 0x1F4E))
               | set(range(0x1F50, 0x1F58)) | {0x1F59, 0x1F5B, 0x1F5D} | set(range(0x1F5F, 0x1F7E)) | set(range(0x1F80, 0x1FB5))
               | set(range(0x1FB6, 0x1FC5)) | set(range(0x1FC6, 0x1FD4)) | set(range(0x1FD6, 0x1FDC)) | set(range(0x1FDD, 0x1FF0))
               | set(range(0x1FF2, 0x1FF5)) | set(range(0x1FF6, 0x1FFF)))
HEB_LETRAS = set(range(0x5D0, 0x5EB))
HEB_PUNTOS = set(range(0x5B0, 0x5BE)) | {0x5BF, 0x5C1, 0x5C2, 0x5C4, 0x5C5, 0x5C7}
HEB_TAAMIM = set(range(0x591, 0x5B0))
LICENCIAS = ("OFL", "LICENSE", "LICENCE", "COPYING")


def run(*cmd):
    return subprocess.run(cmd, capture_output=True, text=True, cwd=RAIZ)


def registro():
    """tokens y parejas, leídos de Typst (sin analizar el .typ a mano)."""
    fuente = ('#import "/src/modules/typography/font-tokens.typ": tokens\n'
              '#import "/src/modules/typography/font-pairings.typ": library\n'
              '#metadata((tokens: tokens, pairings: library)) <q>\n')
    with tempfile.NamedTemporaryFile("w", suffix=".typ", dir=RAIZ, prefix=".auditoria-", delete=False) as f:
        f.write(fuente)
        ruta = f.name
    try:
        r = run("typst", "eval", "--root", str(RAIZ), "query(<q>).first().value", "--in", ruta)
    finally:
        os.unlink(ruta)
    if r.returncode != 0:
        sys.exit("No pude leer el registro con typst:\n" + r.stderr)
    return json.loads(r.stdout)


def rangos(charset):
    s = set()
    for parte in charset.split():
        a, _, b = parte.partition("-")
        s.update(range(int(a, 16), int(b or a, 16) + 1))
    return s


def cobertura(carpeta):
    """familia (cualquiera de sus nombres) -> glifos cubiertos, uniendo todos sus archivos."""
    archivos = [str(p) for p in Path(carpeta).rglob("*") if p.suffix.lower() in (".ttf", ".otf", ".ttc")]
    out = {}
    for i in range(0, len(archivos), 60):
        r = run("fc-scan", "--format", "%{family}\t%{charset}\n", *archivos[i:i + 60])
        for linea in r.stdout.strip().split("\n"):
            familias, _, cs = linea.partition("\t")
            if not cs:
                continue
            glifos = rangos(cs)
            for nombre in familias.split(","):
                out.setdefault(nombre.strip(), set()).update(glifos)
    return out


def nivel(g):
    """(griego, hebreo): 'poli' | 'mono' | 'no' ; 'cantilación' | 'niqqud' | 'letras' | 'no'."""
    griego = "poli" if len(g & GRIEGO_POLI) >= 0.9 * len(GRIEGO_POLI) and len(g & GRIEGO_MONO) >= 0.95 * len(GRIEGO_MONO) \
        else "mono" if len(g & GRIEGO_MONO) >= 0.95 * len(GRIEGO_MONO) else "no"
    if len(g & HEB_LETRAS) < len(HEB_LETRAS):
        hebreo = "no"
    elif len(g & HEB_TAAMIM) == len(HEB_TAAMIM) and len(g & HEB_PUNTOS) == len(HEB_PUNTOS):
        hebreo = "cantilación"
    elif len(g & HEB_PUNTOS) >= 0.8 * len(HEB_PUNTOS):
        hebreo = "niqqud"
    else:
        hebreo = "letras"
    return griego, hebreo


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tabla", action="store_true", help="imprime la tabla de soporte de griego y hebreo")
    ap.add_argument("--fonts", default=str(RAIZ / "Fonts"), help="carpeta de fuentes")
    a = ap.parse_args()

    reg = registro()
    tokens, parejas = reg["tokens"], reg["pairings"]
    visibles = {l.strip() for l in run("typst", "fonts", "--font-path", a.fonts).stdout.splitlines()}
    cob = cobertura(a.fonts)
    errores, avisos = [], []
    niveles = {}

    for clave, t in tokens.items():
        fam = t["family"]
        if fam not in visibles:
            errores.append(f"{clave}: Typst no ve la familia {fam!r}")
            continue
        g = cob.get(fam)
        if g is None:
            avisos.append(f"{clave}: Typst ve {fam!r} pero fc-scan no la encuentra por ese nombre; sin medir")
            continue
        gr, he = nivel(g)
        niveles[clave] = (gr, he)
        decl = set(t.get("scripts", ["latin"]))
        if "greek" in decl and gr == "no":
            errores.append(f"{clave}: declara griego pero no lo cubre")
        if "hebrew" in decl and he in ("no", "letras"):
            errores.append(f"{clave}: declara hebreo pero no lo cubre ({he})")
        if gr in ("poli", "mono") and "greek" not in decl and gr == "poli":
            avisos.append(f"{clave}: cubre griego politónico y no lo declara")
        if he in ("niqqud", "cantilación") and "hebrew" not in decl:
            avisos.append(f"{clave}: cubre hebreo ({he}) y no lo declara")

    for carpeta in sorted(p for p in Path(a.fonts).iterdir() if p.is_dir()):
        if not any(f.name.upper().startswith(LICENCIAS) for f in carpeta.iterdir()):
            avisos.append(f"Fonts/{carpeta.name}: sin archivo de licencia")

    # un rol `greek` o `hebrew` de una pareja debe apuntar a una fuente que cubra esa escritura
    for nombre, p in parejas.items():
        for rol, escritura in (("greek", "greek"), ("hebrew", "hebrew")):
            clave = p.get(rol)
            if clave is None:
                continue
            if clave not in tokens:
                errores.append(f"pareja {nombre}: el rol {rol} apunta a {clave!r}, que no es un token")
            elif escritura not in tokens[clave].get("scripts", ["latin"]):
                errores.append(f"pareja {nombre}: el rol {rol} apunta a {clave}, que no declara {escritura}")
            elif clave in niveles and niveles[clave][0 if rol == "greek" else 1] in ("no", "letras"):
                errores.append(f"pareja {nombre}: el rol {rol} apunta a {clave}, que no lo cubre")

    if a.tabla:
        print("| Token | Familia | Griego | Hebreo |\n|---|---|---|---|")
        gr_t = {"poli": "politónico", "mono": "monotónico", "no": "—"}
        for clave in sorted(niveles):
            gr, he = niveles[clave]
            if gr != "no" or he != "no":
                print(f"| `{clave}` | {tokens[clave]['family']} | {gr_t[gr]} | {he if he != 'no' else '—'} |")
        print()

    if a.tabla:
        marca = {"poli": "politónico", "mono": "monotónico", "no": "—", "cantilación": "cantilación", "niqqud": "niqqud", "letras": "letras"}
        orden = {"no": 0, "letras": 1, "mono": 1, "niqqud": 2, "poli": 3, "cantilación": 3}
        mejor = lambda claves, i: max((niveles[c][i] for c in claves if c in niveles), key=lambda x: orden[x], default="no")
        print("| Pareja | display: griego / hebreo | texto (body + greek + hebrew): griego / hebreo |\n|---|---|---|")
        for nombre, p in parejas.items():
            d = niveles.get(p.get("display"))
            dcel = " / ".join(marca[x] for x in d) if d else "sin medir"
            texto = [p[r] for r in ("body", "greek", "hebrew") if r in p]
            if any(c not in niveles for c in texto):
                tcel = "sin medir"
            else:
                tcel = f"{marca[mejor(texto, 0)]} / {marca[mejor(texto, 1)]}"
            print(f"| `{nombre}` | {dcel} | {tcel} |")
        print()

    for e in errores:
        print("ERROR", e)
    for v in avisos:
        print("AVISO", v)
    print(f"\n{len(tokens)} tokens · {len(errores)} errores · {len(avisos)} avisos")
    sys.exit(1 if errores else 0)


if __name__ == "__main__":
    main()
