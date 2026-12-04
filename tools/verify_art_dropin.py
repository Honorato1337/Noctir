#!/usr/bin/env python3
"""Valida pastas de drop-in das artes dos artistas (cutscenes HQ + sprites 32x32).

Garante que:
  1. As pastas assets/cutscenes/cs01..cs09 existem.
  2. Qualquer arquivo .import de pixel art em assets/ mantém filter/compressão sem borramento.
  3. Lista quantas das 18 páginas de HQ (p1.png/p2.png) já foram entregues vs. pendentes.
"""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> None:
    cs_root = ROOT / "assets/cutscenes"
    present = 0
    missing = []
    for i in range(1, 10):
        folder = cs_root / f"cs0{i}"
        folder.mkdir(parents=True, exist_ok=True)
        for p in ("p1.png", "p2.png"):
            target = folder / p
            if target.is_file():
                present += 1
            else:
                missing.append(f"cs0{i}/{p}")

    bad_imports = []
    for imp in sorted((ROOT / "assets").rglob("*.png.import")):
        txt = imp.read_text(encoding="utf-8", errors="ignore")
        if "compress/mode=2" in txt or "mipmaps/generate=true" in txt:
            bad_imports.append(imp.relative_to(ROOT).as_posix())

    print(f"Cutscenes HQ entregues: {present}/18 páginas")
    if missing:
        print(f"Pendentes ({len(missing)}):", ", ".join(missing))
    if bad_imports:
        print("AVISO (.import com compressão/mipmap):", ", ".join(bad_imports))
    else:
        print("Importações pixel art: OK (sem mipmaps ou VRAM lossy).")


if __name__ == "__main__":
    main()
