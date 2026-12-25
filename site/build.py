"""Prepares the landing page assets that come from elsewhere in the repo.

    python site/build.py [folder with fresh captures]

Needs fontTools with brotli, and Pillow. The results are committed.
"""

import shutil
import sys
from pathlib import Path

from fontTools.ttLib import TTFont
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "site/landing"
sys.path.insert(0, str(ROOT / "docs/brand/src"))

FONTS = {
    "InstrumentSans_600": "instrument-600",
    "HankenGrotesk_400Regular": "hanken-400",
    "HankenGrotesk_600SemiBold": "hanken-600",
    "IBMPlexMono_500Medium": "plex-mono-500",
}


def edge(cell=28, columns=98):
    """The stepped lower edge of the app's header band, as a repeating strip."""
    drops = [2, 1, 1, 2, 0, 1, 2, 1, 0, 1, 1, 2, 2, 0]
    out = ""
    for x in range(columns):
        d = drops[(x * 5 + x // 7) % 14]
        if d > 0:
            out += f'<path fill="#0F1B2D" d="M{x * cell - .5} 0h{cell + 1}v{cell}h-{cell + 1}z"/>'
        if d > 1:
            out += f'<path fill="#22344F" d="M{x * cell + 1} {cell + 2}h{cell - 2}v{cell - 2}h-{cell - 2}z"/>'
    w = columns * cell
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{cell * 2}" viewBox="0 0 {w} {cell * 2}">{out}</svg>'


def field(cell=28, columns=48, rows=30):
    out = ""
    for x in range(columns):
        for y in range(rows):
            h = (x * 73856093 ^ y * 19349663) & 0xFF
            if h <= 46:
                out += f'<path fill="#7D97FF" fill-opacity="{.025 + h / 46 * .045:.3f}" d="M{x * cell + 1} {y * cell + 1}h{cell - 2}v{cell - 2}h-{cell - 2}z"/>'
    w, h = columns * cell, rows * cell
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}">{out}</svg>'


def main():
    for src, name in FONTS.items():
        font = TTFont(ROOT / f"apps/tessera/assets/fonts/{src}.ttf")
        font.flavor = "woff2"
        font.save(OUT / f"{name}.woff2")
    (OUT / "edge.svg").write_text(edge(), encoding="utf-8", newline="\n")
    (OUT / "field.svg").write_text(field(), encoding="utf-8", newline="\n")
    for name in ("tessera-lockup-small-reverse.svg", "favicon.svg"):
        shutil.copyfile(ROOT / "docs/brand" / name, OUT / name)
    logo = Image.open(ROOT / "apps/tessera/assets/scripta.png").convert("RGBA")
    logo.thumbnail((480, 480), Image.LANCZOS)
    logo.save(OUT / "scripta.webp", quality=90)
    if len(sys.argv) > 1:
        for f in Path(sys.argv[1]).glob("*.png"):
            if f.stem.startswith(("phone-", "replay-", "web-")):
                Image.open(f).convert("RGB").save(OUT / f"{f.stem}.webp", quality=86, method=6)


if __name__ == "__main__":
    main()
