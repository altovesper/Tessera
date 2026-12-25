"""Geometry of every Tessera mark that was drawn, on a 96 unit canvas."""

INK, LAPIS, LIGHT, PAPER = "#0F1B2D", "#2449C4", "#7D97FF", "#E9EDF5"


def rect(x, y, w, h, r, fill):
    return f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" rx="{r}" fill="{fill}"/>'


def grid(cells, fill, n=7, m=8.0, gap=2.0, r=1.4):
    """Tiles on a uniform n x n grid; cells are (column, row)."""
    p = (96 - 2 * m + gap) / n
    return "".join(rect(m + c * p, m + y * p, p - gap, p - gap, r, fill) for c, y in cells)


def corners(n=7):
    e = n - 1
    return [(0, 0), (1, 0), (0, 1), (e, 0), (e - 1, 0), (e, 1),
            (0, e), (1, e), (0, e - 1), (e, e), (e - 1, e), (e, e - 1)]


T7 = [(2, 1), (3, 1), (4, 1), (3, 2), (3, 3), (3, 4), (3, 5)]
T7_WIDE = [(1, 2), (2, 2), (3, 2), (4, 2), (5, 2), (3, 3), (3, 4)]


def draft(a, b):
    """The first draft: frame and a plain token."""
    out, t, s = "", 13, 15.5
    for sx in (0, 1):
        for sy in (0, 1):
            x, y = (75 if sx else 8), (75 if sy else 8)
            dx, dy = (-s if sx else s), (-s if sy else s)
            for ox, oy in ((0, 0), (dx, 0), (0, dy)):
                out += rect(x + ox, y + oy, t, t, 1.6, a)
    return out + rect(30, 30, 36, 36, 2.4, b)


def tall(a, b):
    return grid(corners(), a) + grid(T7, b)


def wide(a, b):
    return grid(corners(), a) + grid(T7_WIDE, b)


def solid(a, b):
    """Frame with the T fused into one letter."""
    p = 82 / 7
    return (grid(corners(), a) + rect(8 + 2 * p, 8 + p, 3 * p - 2, p - 2, 1.4, b)
            + rect(8 + 3 * p, 8 + 2 * p - 2, p - 2, 4 * p, 1.4, b))


def laid(a, b):
    """No frame: a T of nine tiles on a 5 x 5 field."""
    return grid([(c, 0) for c in range(5)], a, 5) + grid([(2, r) for r in range(1, 5)], b, 5)


# The mark. Everything else in this folder is derived from these numbers.
TILE, GAP, MARGIN, TILE_R = 13.0, 2.5, 8.0, 1.6
SIDE, SIDE_R = 46.0, 2.8
U, G, H, R = 8.0, 1.0, 31.0, 0.6


def frame(fill):
    s, far, out = TILE + GAP, 96 - MARGIN - TILE, ""
    for sx in (0, 1):
        for sy in (0, 1):
            x, y = (far if sx else MARGIN), (far if sy else MARGIN)
            dx, dy = (-s if sx else s), (-s if sy else s)
            for ox, oy in ((0, 0), (dx, 0), (0, dy)):
                out += rect(x + ox, y + oy, TILE, TILE, TILE_R, fill)
    return out


def seven():
    """Boxes of the seven checks: three across the bar, four down the stem."""
    w, slim = 3 * U + 2 * G, (H - U - 4 * G) / 4
    x0, y0 = 48 - w / 2, 48 - H / 2
    return ([(x0 + i * (U + G), y0, U, U) for i in range(3)]
            + [(48 - U / 2, y0 + U + G + i * (slim + G), U, slim) for i in range(4)])


def _round(x, y, w, h, r):
    return (f"M{x + r:.2f} {y:.2f}h{w - 2 * r:.2f}a{r} {r} 0 0 1 {r} {r}v{h - 2 * r:.2f}"
            f"a{r} {r} 0 0 1 -{r} {r}h-{w - 2 * r:.2f}a{r} {r} 0 0 1 -{r} -{r}"
            f"v-{h - 2 * r:.2f}a{r} {r} 0 0 1 {r} -{r}z")


def _solid_t(w=26, h=31, b=8):
    x, y, k = 48 - w / 2, 48 - h / 2, (w - b) / 2
    return f"M{x} {y}h{w}v{b}h-{k}v{h - b}h-{b}v-{h - b}h-{k}z"


def token(fill, small=False):
    """The T is a hole, so the ground shows through it on any colour."""
    o = 48 - SIDE / 2
    d = _round(o, o, SIDE, SIDE, SIDE_R)
    d += _solid_t() if small else "".join(_round(*b, R) for b in seven())
    return f'<path fill="{fill}" fill-rule="evenodd" d="{d}"/>'


def mark(a, b, small=False):
    return frame(a) + token(b, small)


def seal(results, accepted, dark=False):
    """The token of one attempt. results: seven of pass, fail, review, skip."""
    o = 48 - SIDE / 2
    if accepted:
        base, tones = (LIGHT if dark else LAPIS), {"pass": INK if dark else "#FFFFFF"}
    else:
        base = "#1B2A41" if dark else INK
        tones = {"pass": PAPER, "fail": "#FF8A7E", "review": "#F0B24A", "skip": "#33445F"}
    return rect(o, o, SIDE, SIDE, SIDE_R, base) + "".join(
        rect(*b, R, tones[r]) for b, r in zip(seven(), results))


def svg(body, size=None, bg=None, box="0 0 96 96", label=None):
    s = f' width="{size}" height="{size}"' if size else ""
    a = f' role="img" aria-label="{label}"' if label else ' aria-hidden="true"'
    b = f'<rect width="96" height="96" fill="{bg}"/>' if bg else ""
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{box}"{s}{a}>{b}{body}</svg>'
