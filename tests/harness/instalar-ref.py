#!/usr/bin/env python3
"""Instala la REFERENCIA FIJA de v1 como paquete local de Typst.

La referencia es una copia inmutable (no un enlace) de `src/` y `typst.toml` de un
commit de Instatypst v1. Así los casos de paridad no dependen de qué rama esté
abierta en ningún checkout. Se importa como `@local/<nombre>:<versión>`.

  tests/harness/instalar-ref.py --repo ../Instatypst-rework --commit 09e5fff
  tests/harness/instalar-ref.py --commit 09e5fff --force     # reemplaza la anterior

Escribe además `REF.json` en el paquete: commit, fecha, hash del árbol de `src` y un
sha256 de todos sus archivos, que `run.py` recalcula en cada ejecución para detectar
que la referencia no se ha tocado. Solo escribe en ~/.local/share/typst/packages/local/.
"""
import argparse, hashlib, io, json, os, shutil, subprocess, sys, tarfile
from datetime import datetime, timezone
from pathlib import Path

LOCAL = Path.home() / ".local/share/typst/packages/local"


def sha_arbol(carpeta: Path) -> str:
    h = hashlib.sha256()
    for p in sorted(carpeta.rglob("*")):
        if p.is_file():
            h.update(str(p.relative_to(carpeta)).encode() + b"\0" + p.read_bytes() + b"\0")
    return h.hexdigest()


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--repo", default="../Instatypst-rework", help="repositorio de v1 (por defecto ../Instatypst-rework)")
    ap.add_argument("--commit", required=True, help="commit a fijar")
    ap.add_argument("--nombre", default="instatypst-ref")
    ap.add_argument("--version", default="0.1.0")
    ap.add_argument("--force", action="store_true", help="reemplazar una referencia existente")
    a = ap.parse_args()

    repo = (Path(__file__).resolve().parents[2] / a.repo).resolve() if not Path(a.repo).is_absolute() else Path(a.repo)
    dest = LOCAL / a.nombre / a.version
    if dest.exists() and not a.force:
        sys.exit(f"ya existe {dest}; usa --force para reemplazarla")

    git = lambda *x: subprocess.run(["git", "-C", str(repo), *x], capture_output=True, check=True).stdout
    commit = git("rev-parse", "--verify", a.commit + "^{commit}").decode().strip()
    fecha = git("log", "-1", "--format=%cI", commit).decode().strip()
    arbol_src = git("rev-parse", f"{commit}:src").decode().strip()

    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    tar = git("archive", commit, "src", "typst.toml")
    with tarfile.open(fileobj=io.BytesIO(tar)) as t:
        t.extractall(dest, filter="data")

    # Typst exige que el `name` del manifiesto coincida con el del paquete: es la ÚNICA
    # modificación respecto del commit (src/ queda intacto).
    manifiesto = dest / "typst.toml"
    texto = manifiesto.read_text(encoding="utf-8")
    nuevo = "\n".join(f'name = "{a.nombre}"' if l.startswith("name =") else l for l in texto.split("\n"))
    manifiesto.write_text(nuevo, encoding="utf-8")

    ref = {
        "modificacion": "typst.toml: `name` reescrito a " + a.nombre + "; src/ intacto",
        "commit": commit, "fecha-del-commit": fecha, "arbol-src": arbol_src,
        "sha256-src": sha_arbol(dest / "src"),
        "instalado": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "origen": str(repo),
    }
    (dest / "REF.json").write_text(json.dumps(ref, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"instalado {dest}\n  commit {commit[:10]} ({fecha[:10]})  árbol src {arbol_src[:10]}  archivos: {sum(1 for _ in (dest/'src').rglob('*') if _.is_file())}")


if __name__ == "__main__":
    main()
