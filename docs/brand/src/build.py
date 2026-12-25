"""Writes every logo file, the construction drawing and the identity page.

    python docs/brand/src/build.py

Needs fontTools and Pillow.
"""

from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw

from marks import *
from page import page

BRAND = Path(__file__).resolve().parents[1]
ROOT = BRAND.parents[1]
FONTS = ROOT / "apps/tessera/assets/fonts"


def wordmark(size, x, baseline, tracking=-0.02):
    """'Tessera' as outlines, kerned with the font's own advance widths."""
    font = TTFont(FONTS / "InstrumentSans_600.ttf")
    glyphs, cmap, k = font.getGlyphSet(), font.getBestCmap(), size / font["head"].unitsPerEm
    out = []
    for ch in "Tessera":
        g, pen = glyphs[cmap[ord(ch)]], SVGPathPen(glyphs, lambda v: f"{v:.2f}".rstrip("0").rstrip("."))
        g.draw(TransformPen(pen, (k, 0, 0, -k, x, baseline)))
        out.append(pen.getCommands())
        x += g.width * k + tracking * size
    return "".join(out), x - tracking * size


def lockup(a, b, ink, small=False):
    d, right = wordmark(69, 118, 72)
    return svg(mark(a, b, small) + f'<path fill="{ink}" d="{d}"/>', box=f"0 0 {right + 4:.0f} 96", label="Tessera")


def icon(radius=0, scale=0.74):
    o = 48 * (1 - scale)
    return svg(f'<rect width="96" height="96" rx="{radius}" fill="{INK}"/>'
               f'<g transform="translate({o:.2f} {o:.2f}) scale({scale})">{mark(PAPER, LIGHT)}</g>')


# Redrawn on whole pixels of a 16 px grid; the frame is dropped at this size.
FAVICON = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><rect width="16" height="16" rx="2" fill="{LAPIS}"/>'
           '<path fill="#fff" d="M3 3h10v3H10v7H6V6H3z"/></svg>')


def construction():
    line, note = "#5E7BE0", "font-family=\"IBM Plex Mono\" font-size=\"3.1\" fill=\"#A9B5C9\""
    out = f'<rect x="-28" y="-8" width="166" height="112" fill="{INK}"/>'
    e = 48 - SIDE / 2
    b = seven()
    xs = [8, 21, 23.5, 36.5, 59.5, 72.5, 75, 88]
    for v in xs:
        out += f'<path d="M{v} 1V95M1 {v}H95" stroke="{line}" stroke-width=".12" opacity=".6"/>'
    out += mark(PAPER, LIGHT)
    out += f'<path d="M48 -2V98M-2 48H98" stroke="{LIGHT}" stroke-width=".18" stroke-dasharray="1 1"/>'
    for x, y, w, h in b:
        out += f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="none" stroke="#fff" stroke-width=".15"/>'

    def dim(y0, y1, text):
        m = (y0 + y1) / 2
        return (f'<path d="M100 {y0}h4M100 {y1}h4M102 {y0}V{y1}" stroke="{LIGHT}" stroke-width=".2" fill="none"/>'
                f'<text x="106" y="{m + 1.1}" {note}>{text}</text>')

    def left(y, x, text):
        return (f'<path d="M-3 {y}H{x}" stroke="{LIGHT}" stroke-width=".2"/>'
                f'<text x="-4" y="{y + 1.1}" text-anchor="end" {note}>{text}</text>')

    out += dim(8, 21, "ubin 13") + dim(e, 96 - e, "token 46") + dim(75, 88, "ubin 13")
    out += left(14.5, 8, "tepi 8") + left(b[0][1] + 4, b[0][0], "palang: 3 x 8") + left(57, 44, "batang: 4 x 4,75")
    out += left(22.2, 8, "nat 2,5")
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-28 -8 166 112" role="img" aria-label="Konstruksi tanda Tessera">{out}</svg>'


def raster(px, scale=0.74, bg=INK):
    """The app icon as pixels, drawn four times larger and reduced."""
    n, k = px * 4, px * 4 / 96
    im = Image.new("RGBA", (n, n), bg or (0, 0, 0, 0))
    d, o = ImageDraw.Draw(im), 48 * (1 - scale)

    def box(x, y, w, h, r, fill):
        x, y, w, h = (o + x * scale) * k, (o + y * scale) * k, w * scale * k, h * scale * k
        d.rounded_rectangle((x, y, x + w - 1, y + h - 1), r * scale * k, fill)

    for a in (MARGIN, MARGIN + TILE + GAP, 96 - MARGIN - 2 * TILE - GAP, 96 - MARGIN - TILE):
        for b in (MARGIN, 96 - MARGIN - TILE):
            box(a, b, TILE, TILE, TILE_R, PAPER)
            box(b, a, TILE, TILE, TILE_R, PAPER)
    box(48 - SIDE / 2, 48 - SIDE / 2, SIDE, SIDE, SIDE_R, LIGHT)
    for b in seven():
        box(*b, R, INK)
    return im.resize((px, px), Image.LANCZOS)


def icons():
    app = ROOT / "apps/tessera"
    raster(1024).save(BRAND / "tessera-app-icon.png")
    for px in (192, 512):
        raster(px).save(app / f"web/icons/Icon-{px}.png")
        raster(px, 0.62).save(app / f"web/icons/Icon-maskable-{px}.png")
    for f in (app / "android/app/src/main/res").glob("mipmap-*/ic_launcher.png"):
        raster(Image.open(f).width).save(f)
    for f in (app / "ios/Runner/Assets.xcassets/AppIcon.appiconset").glob("*.png"):
        # The store rejects icons with an alpha channel.
        raster(Image.open(f).width).convert("RGB").save(f)


def main():
    files = {
        "tessera-mark.svg": svg(mark(INK, LAPIS)),
        "tessera-mark-reverse.svg": svg(mark(PAPER, LIGHT)),
        "tessera-mark-mono.svg": svg(mark("currentColor", "currentColor")),
        "tessera-mark-small.svg": svg(mark(INK, LAPIS, small=True)),
        "tessera-mark-small-reverse.svg": svg(mark(PAPER, LIGHT, small=True)),
        "tessera-lockup.svg": lockup(INK, LAPIS, INK),
        "tessera-lockup-reverse.svg": lockup(PAPER, LIGHT, "#FFFFFF"),
        "tessera-lockup-small.svg": lockup(INK, LAPIS, INK, True),
        "tessera-lockup-small-reverse.svg": lockup(PAPER, LIGHT, "#FFFFFF", True),
        "tessera-app-icon.svg": icon(),
        "favicon.svg": FAVICON,
        "explore/construction.svg": construction(),
    }
    for name, body in files.items():
        (BRAND / name).write_text(body + "\n", encoding="utf-8", newline="\n")
    icons()
    (ROOT / "apps/tessera/web/favicon.svg").write_text(FAVICON + "\n", encoding="utf-8", newline="\n")
    (BRAND / "index.html").write_text(page(files), encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
