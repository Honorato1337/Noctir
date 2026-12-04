#!/usr/bin/env python3
"""Exportação multi-plataforma unificada (Windows, macOS, Linux, Android e Web) com Godot 4.7.2.

Exemplos de uso:
  python3 tools/export_all.py --targets web linux windows
  python3 tools/export_all.py --targets all
"""
from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

PRESETS = {
    "windows": ("Windows Desktop", ROOT / "builds/windows/OneMoreOrbit.exe"),
    "linux": ("Linux", ROOT / "builds/linux/OneMoreOrbit.x86_64"),
    "macos": ("macOS", ROOT / "builds/macos/OneMoreOrbit.zip"),
    "android": ("Android", ROOT / "builds/android/OneMoreOrbit.apk"),
    "web": ("Web", ROOT / "builds/web/index.html"),
}


def find_godot(explicit: str | None) -> str:
    candidates = [
        explicit,
        os.environ.get("GODOT_BIN"),
        shutil.which("godot"),
        shutil.which("godot4"),
        str(Path.home() / ".local/bin/godot"),
    ]
    for item in candidates:
        if item and Path(item).is_file():
            return item
    raise FileNotFoundError("Executável do Godot 4.7.2 não encontrado. Defina GODOT_BIN ou passe --godot.")


def main() -> int:
    parser = argparse.ArgumentParser(description="Exporta One More Orbit para múltiplas plataformas.")
    parser.add_argument(
        "--targets",
        nargs="+",
        default=["web", "linux", "windows"],
        help="Lista de alvos: windows linux macos android web (ou 'all').",
    )
    parser.add_argument("--godot", default=None, help="Caminho para o executável do Godot 4.7.2.")
    args = parser.parse_args()

    selected = list(PRESETS.keys()) if "all" in args.targets else args.targets
    invalid = [t for t in selected if t not in PRESETS]
    if invalid:
        print(f"Alvos inválidos: {invalid}. Opções: {list(PRESETS.keys())}", file=sys.stderr)
        return 1

    godot = find_godot(args.godot)
    templates_dir = Path.home() / ".local/share/godot/export_templates"
    if sys.platform.startswith("win"):
        templates_dir = Path(os.environ.get("APPDATA", "")) / "Godot/export_templates"
    elif sys.platform == "darwin":
        templates_dir = Path.home() / "Library/Application Support/Godot/export_templates"
    if not templates_dir.exists() or not any(templates_dir.iterdir()):
        print(
            f"AVISO: Templates de exportação do Godot 4.7.2 não detectados em {templates_dir}.\n"
            "No Editor do Godot: Projeto -> Gerenciar Modelos de Exportação -> Baixar e Instalar.",
            file=sys.stderr,
        )

    failures = 0
    for key in selected:
        preset_name, output = PRESETS[key]
        output.parent.mkdir(parents=True, exist_ok=True)
        print(f"Exportando [{preset_name}] -> {output.relative_to(ROOT)} ...", flush=True)
        cmd = [godot, "--headless", "--path", str(ROOT), "--export-release", preset_name, str(output)]
        res = subprocess.run(cmd, cwd=ROOT)
        if res.returncode != 0 or not output.exists():
            print(f"FALHA ao exportar {preset_name} (código {res.returncode}).", file=sys.stderr)
            failures += 1
        else:
            print(f"OK [{preset_name}]: {output.stat().st_size:,} bytes", flush=True)

    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
