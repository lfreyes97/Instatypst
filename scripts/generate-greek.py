#!/usr/bin/env python3
"""Genera src/modules/languages/greek-tables.typ: las letras griegas precompuestas (U+0386-03CE y U+1F00-1FFF)
con su letra base, su forma monotónica y sus marcas, a partir de la base de datos de Unicode (unicodedata).

    python3 scripts/generate-greek.py

Typst no trae normalización Unicode, así que `gr-plain`, `gr-monotonic` y `translit-gr` (languages.typ) leen estas
tablas. No edites el .typ a mano: se regenera.

Por cada letra, `plain` es la letra sin marcas (ᾳ → α), `mono` es su forma monotónica (sin espíritus ni iota
suscrita; acento agudo, grave y circunflejo → tonos; con diéresis si la tenía) y `rough`, `diaer` y `sub` dicen si
tenía espíritu áspero, diéresis o iota suscrita.
"""
import unicodedata as u
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
SALIDA = RAIZ / "src" / "modules" / "languages" / "greek-tables.typ"

ASPERO, SUAVE, SUSCRITA = "̔", "̓", "ͅ"
GRAVE, AGUDO, CIRCUNFLEJO, DIERESIS = "̀", "́", "͂", "̈"


def entradas():
    for cp in list(range(0x386, 0x3CF)) + list(range(0x1F00, 0x2000)):
        c = chr(cp)
        d = u.normalize("NFD", c)
        if len(d) == 1 or not u.name(d[0], "").startswith("GREEK"):
            continue
        base, marcas = d[0], d[1:]
        if base in "µ":
            continue
        mono_marcas = "".join(m for m in marcas if m not in (ASPERO, SUAVE, SUSCRITA))
        mono_marcas = mono_marcas.replace(GRAVE, AGUDO).replace(CIRCUNFLEJO, AGUDO)
        # un solo acento aunque hubiera dos marcas que lo daban
        if mono_marcas.count(AGUDO) > 1:
            mono_marcas = mono_marcas.replace(AGUDO + AGUDO, AGUDO)
        mono = u.normalize("NFC", base + mono_marcas)
        yield c, {
            "plain": base,
            "mono": mono,
            "rough": ASPERO in marcas,
            "diaer": DIERESIS in marcas,
            "sub": SUSCRITA in marcas,
        }


def typst_str(s):
    return '"' + "".join(f"\\u{{{ord(ch):x}}}" if ord(ch) > 0x7F else ch for ch in s) + '"'


def main():
    filas = []
    for c, e in entradas():
        filas.append(
            f"  {typst_str(c)}: (plain: {typst_str(e['plain'])}, mono: {typst_str(e['mono'])}, "
            f"rough: {str(e['rough']).lower()}, diaer: {str(e['diaer']).lower()}, sub: {str(e['sub']).lower()}),"
        )
    cab = (
        "// GENERADO por scripts/generate-greek.py desde unicodedata: no editar a mano.\n"
        "// Letra griega precompuesta -> (plain, mono, rough, diaer, sub). Ver el script.\n\n"
        "#let table = (\n"
    )
    SALIDA.write_text(cab + "\n".join(filas) + "\n)\n", encoding="utf-8")
    print(f"{len(filas)} letras -> {SALIDA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
