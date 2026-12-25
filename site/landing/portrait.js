// The sample faces of the demo, ported from apps/tessera/lib/phone/portrait.dart.
// A face is a function from a point to a colour, so every size and every
// change of person happens on one grid of tiles. No photograph is involved.
const inside = (x, y, cx, cy, rx, ry) => ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1;

const skins = {
  dewi: { skin: '#DDAA85', shade: '#C68F6B', light: '#E9BF9F', brow: '#7A5442', lip: '#B65C58' },
  stranger: { skin: '#A47252', shade: '#875B40', light: '#B9886A', brow: '#3B2B26', lip: '#7D4238' },
};

function face(who, x, y, fx, blink) {
  const c = skins[who];
  for (const side of [-1, 1]) {
    const ex = Math.abs(x - fx * 1.5 - side * 0.185);
    if (ex < 0.1 && Math.abs(y + 0.2 - ex * 0.1) < 0.024) return c.brow;
    if (ex < 0.085 && Math.abs(y + 0.07) < 0.05) {
      if (blink > 0.5) return y > -0.06 ? c.brow : c.skin;
      return Math.abs(x - fx * 1.75 - side * 0.185) < 0.043 ? '#2A1F1E' : '#FAF7F3';
    }
  }
  const nx = fx * 1.8;
  if (Math.abs(x - nx - 0.035) < 0.022 && y > -0.02 && y < 0.15) return c.shade;
  if (Math.abs(x - nx) < 0.065 && Math.abs(y - 0.15) < 0.022) return c.shade;
  const mx = Math.abs(x - fx * 1.4);
  if (mx < 0.125 && Math.abs(y - 0.32 + mx * mx * 2) < 0.026) return c.lip;
  if (who === 'stranger' && y > 0.4 && mx < 0.2) return '#6B4A3A';
  if (x > 0.27 + fx * 0.5 || y > 0.47) return c.shade;
  if (inside(x, y, -0.2 + fx, 0.13, 0.1, 0.07)) return c.light;
  return c.skin;
}

/** Colour at a point, with the face centred on (0, 0), or null for the background. */
export function person(who, x, y, turn = 0, blink = 0) {
  const fx = turn * 0.13;
  if (inside(x, y, fx * 0.4, 0, 0.42, 0.57)) return face(who, x, y, fx, blink);
  if (who === 'stranger') {
    if (inside(x, y, 0, -0.26, 0.48, 0.48) && y < 0.05) return x > 0.2 ? '#3B302E' : '#54453F';
    if (inside(x, y, -0.44, 0.04, 0.07, 0.13) || inside(x, y, 0.44, 0.04, 0.07, 0.13)) return '#7E533A';
    if (Math.abs(x) < 0.2 && y > 0.4 && y < 0.8) return '#7E533A';
    if (inside(x, y, 0, 1.62, 1.1, 0.95)) return Math.abs(x) < 0.03 || Math.abs(Math.abs(x) - 0.2) < 0.03 ? '#5F6F8C' : '#7D8DA9';
    return null;
  }
  const hood = inside(x, y, 0, -0.05, 0.6, 0.76);
  const drape = y > 0.3 && inside(x, y, 0.04, 0.55, 0.66, 0.6);
  if (hood || drape) {
    const fold = inside(x, y, fx * 0.4, 0.02, 0.48, 0.65)
      || (drape && Math.floor((x + y * 0.9) * 7) % 3 === 0) || (!drape && x > 0.47);
    return fold ? '#BCC8E0' : '#E6EBF5';
  }
  if (inside(x, y, 0, 1.68, 1.12, 0.98)) return x > 0.5 ? '#1D3FA8' : '#2B55D4';
  return null;
}

/** The same face on a phone held up to the lens. */
export function replay(x, y, turn, blink) {
  if (Math.abs(x) > 0.72 || Math.abs(y - 0.12) > 1.08) return null;
  if (Math.abs(x) > 0.65 || Math.abs(y - 0.12) > 1.0) return '#05080E';
  const c = person('dewi', x / 0.86, y / 0.86, turn, blink);
  const glare = Math.abs(x + y * 0.34 - 0.2) < 0.13;
  return mix(c ?? '#8E9BB0', glare ? '#FFFFFF' : '#9FB4D8', glare ? 0.4 : 0.3);
}

const seen = new Map();
/** Blends two hex colours, remembering the answer. */
export function mix(a, b, t) {
  const key = a + b + t;
  let out = seen.get(key);
  if (!out) {
    const part = (h, i) => parseInt(h.slice(i, i + 2), 16);
    out = `#${[1, 3, 5].map((i) => Math.round(part(a, i) + (part(b, i) - part(a, i)) * t).toString(16).padStart(2, '0')).join('')}`;
    seen.set(key, out);
  }
  return out;
}

/** Fixed per-tile variation, so the surface reads as laid by hand. */
export const grain = (c, i, j) => {
  const k = (((i * 31 + j * 17) % 7) + 7) % 7 - 3;
  return k === 0 ? c : mix(c, k > 0 ? '#ffffff' : '#000000', Math.abs(k) / (k > 0 ? 90 : 56));
};

export const noise = (i, j) => (((i * 73856093) ^ (j * 19349663)) >>> 0) % 997 / 997;

/** The logo's frame: three tiles in each corner, on its 96 unit canvas. */
export const corners = [0, 1].flatMap((sx) => [0, 1].flatMap((sy) => {
  const x = sx ? 75 : 8, y = sy ? 75 : 8, dx = sx ? -15.5 : 15.5, dy = sy ? -15.5 : 15.5;
  return [[x, y], [x + dx, y], [x, y + dy]].map((p) => [...p, sx ? 1 : -1, sy ? 1 : -1]);
}));

export function drawFrame(g, cx, cy, size, colour, spread = 0) {
  const u = size / 96;
  g.fillStyle = colour;
  for (const [x, y, sx, sy] of corners) {
    g.beginPath();
    g.roundRect(cx + (x - 48 + sx * spread) * u, cy + (y - 48 + sy * spread) * u, 13 * u, 13 * u, 1.6 * u);
    g.fill();
  }
}

/** A canvas sized to its box in device pixels, ready to draw in CSS pixels. */
export function fit(canvas) {
  const dpr = Math.min(devicePixelRatio || 1, 2), w = canvas.clientWidth, h = canvas.clientHeight;
  if (canvas.width !== Math.round(w * dpr) || canvas.height !== Math.round(h * dpr)) {
    canvas.width = Math.round(w * dpr);
    canvas.height = Math.round(h * dpr);
  }
  const g = canvas.getContext('2d');
  g.setTransform(dpr, 0, 0, dpr, 0, 0);
  g.clearRect(0, 0, w, h);
  return [g, w, h];
}

/** Rises, holds and falls between two moments. */
export const pulse = (t, a, b) => (t <= a || t >= b ? 0 : Math.min(1, Math.min(t - a, b - t) / (b - a) * 4));
export const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
export const still = matchMedia('(prefers-reduced-motion: reduce)');
export const comma = (n, d = 2) => n.toFixed(d).replace('.', ',');
