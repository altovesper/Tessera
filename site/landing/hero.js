import { person, replay, mix, grain, noise, drawFrame, fit, pulse, clamp, still } from './portrait.js';

const $ = (id) => document.getElementById(id);
const hero = $('hero'), view = $('view'), slip = $('slip'), canvas = $('scene');
const rows = [...$('checks').children], token = [...slip.querySelectorAll('.live-token i')];

// Readings and headlines match what the demo prints for the same scenarios.
const place = ['9 m', 'Asli', 'Di dalam'];
const cases = {
  own: { read: [...place, 'Utuh', '2 dari 2', '0,96', '0,64'], title: 'Absen diterima.', why: 'Masuk 07.56, empat menit sebelum sif.' },
  replay: { read: [...place, 'Utuh', '2 dari 2', '0,21', ''], fail: 5, title: 'Absen ditolak.', why: 'Kamera melihat foto atau layar, bukan wajah langsung.' },
  stranger: { read: [...place, 'Utuh', '2 dari 2', '0,96', '0,14'], fail: 6, title: 'Absen ditolak.', why: 'Wajah tidak cocok dengan pemilik akun.' },
  outside: { read: ['9 m', 'Asli', '140 m', '', '', '', ''], fail: 2, title: 'Absen ditolak.', why: 'Dewi 140 m di luar batas Gudang Cikarang.' },
};
// Seconds at which each check is known.
const at = [0.6, 0.85, 1.1, 1.35, 2.75, 3.1, 3.45];
const spill = 84;

let now = 'own', before = null, start = 0, frame = 0, turn = 0, wish = 0, sparks = [], fired = -1, m;

function measure() {
  const h = hero.getBoundingClientRect(), v = view.getBoundingClientRect(), s = slip.getBoundingClientRect();
  const scale = clamp(Math.min(v.width / 1.62, v.height / 2.05), 120, 400);
  m = {
    // Stacked, the picture ends above the choices instead of behind them.
    h: getComputedStyle(slip).gridRowStart === '1' ? h.height : v.bottom - h.top - 76, cell: Math.max(4.5, scale / 26), scale,
    cx: v.left - h.left + v.width * 0.47, cy: v.top - h.top + scale * 1.06,
    slip: { left: s.left - h.left, right: s.right - h.left, tops: [$('slip-top'), ...rows, $('verdict')].map((el) => el.getBoundingClientRect().top - h.top), end: s.bottom - h.top },
    rows: rows.map((r) => { const b = r.getBoundingClientRect(); return [s.left - h.left + 14, b.top - h.top + b.height / 2]; }),
  };
}

function colour(name, i, j) {
  let { cx, cy, scale: s, cell, h } = m;
  const px = (i + 0.5) * cell + (cx % cell);
  if (name === 'outside') {
    // Farther from the lens, behind the warehouse fence.
    const post = ((i % 7) + 7) % 7 === 0, up = Math.floor(h / cell) - j;
    const reach = Math.abs(px - cx) < s * 1.15;
    if (reach && up < 17 && (post || up === 13 || up === 5)) return post && up === 16 ? '#7D97FF' : '#46587A';
    s *= 0.58;
    cy = h - s * 1.75;
  }
  if (name === 'replay') s *= 0.88;
  const x = (px - cx) / s, y = ((j + 0.5) * cell - cy) / s;
  const blink = blinkNow;
  if (name === 'replay') return replay(x, y, turn, blink);
  return person(name === 'stranger' ? 'stranger' : 'dewi', x, y, turn, blink);
}
let blinkNow = 0;

// The receipt is laid on the same kind of grid as the face. Each of its nine
// bands (heading, seven checks, verdict) is dark until its reading is in.
const paper = { wait: ['#22344F', '#1D2D46'], pass: ['#EDF1F8', '#DFE6F2'], off: ['#22344F', '#1D2D46'], fail: ['#FF8A7E', '#FF8A7E'], yes: ['#7D97FF', '#7D97FF'] };
const bands = Array.from({ length: 9 }, () => ({ state: 'wait', from: 'wait', since: -9 }));
function set(k, state, t) {
  const b = bands[k];
  if (b.state !== state) Object.assign(b, { from: b.state, state, since: t });
}

function receipt(g, t) {
  const { left, right, tops, end } = m.slip, c = (tops[2] - tops[1]) / 3;
  const cols = Math.round((right - left) / c), w = (right - left) / cols;
  const j0 = Math.round((tops[0] - tops[1]) / c), j1 = Math.round((end - tops[1]) / c);
  for (let j = j0 - 4; j < j1 + 5; j++) {
    const y = tops[1] + j * c;
    let k = 0;
    while (k < 8 && y + c / 2 > tops[k + 1]) k++;
    const b = bands[k], broken = b.state === 'fail';
    // A failed line tears further out of the sheet than the others.
    const reach = broken ? 8 : 4;
    for (let i = -reach; i < cols + 4; i++) {
      const dx = i < 0 ? -i : i >= cols ? i - cols + 1 : 0, dy = j < j0 ? j0 - j : j >= j1 ? j - j1 + 1 : 0;
      const out = Math.hypot(dx / (i < 0 ? reach : 4), dy / 4.5), n = noise(i + 40, j + 60);
      if (out > 0 ? n < 0.3 + out * 0.72 : (i === 0 || i === cols - 1 || j === j1 - 1) && n < 0.16) continue;
      const turned = (t - b.since) * 2.6 > (i + reach) / (cols + reach) * 0.7 + n * 0.3;
      const tone = paper[turned ? b.state : b.from][k % 2];
      // Loose tiles at the rim carry the colours of the frame and the face.
      const loose = out > 0.3 && n > 0.86 && b.state !== 'wait' && !broken;
      if (out === 0) {
        // Quiet joints under the text; the open ones stay at the torn rim.
        g.fillStyle = mix(tone, '#0F1B2D', 0.09);
        g.fillRect(left + i * w - 0.5, y - 0.5, w + 1, c + 1);
      }
      g.fillStyle = grain(loose ? '#7D97FF' : tone, i, j);
      g.fillRect(left + i * w + 0.5, y + 0.5, w - 1, c - 1);
    }
  }
}

function draw(t) {
  const [g] = fit(canvas);
  const { cell, cx, cy, scale, h } = m, c = cases[now], over = t >= (at[c.fail ?? 6] + 0.2);
  const i0 = Math.floor((cx - scale * 1.16) / cell), i1 = Math.ceil((cx + scale * 1.16) / cell);
  const j0 = Math.floor((cy - scale * 1.1) / cell), j1 = Math.ceil((h + spill) / cell);
  const swap = before ? clamp(t / 0.55) * 1.35 : 2;
  for (let j = j0; j < j1; j++) {
    // Below the band the picture falls apart into single tiles.
    const fall = ((j + 1) * cell - h + 46) / (spill + 30);
    for (let i = i0; i < i1; i++) {
      if (fall > 0 && noise(i, j) < fall * 1.15) continue;
      const wave = (i - i0) / (i1 - i0) * 0.75 + noise(j, i) * 0.25;
      const tile = colour(wave < swap ? now : before, i, j);
      if (!tile) continue;
      g.fillStyle = grain(tile, i, j);
      g.fillRect(i * cell + (cx % cell) + 0.5, j * cell + 0.5, cell - 1, cell - 1);
    }
  }
  const lock = 1 - (1 - clamp((t - 0.2) / 0.5)) ** 3;
  const far = now === 'outside';
  const tone = over ? (c.fail === undefined ? '#7D97FF' : '#FF8A7E') : mix('#E9EDF5', '#7D97FF', Math.round(lock * 10) / 10);
  const s = far ? scale * 0.58 : scale;
  drawFrame(g, cx, far ? h - s * 1.75 : cy, s * (now === 'replay' ? 1.98 : 1.95), tone, 7 * (1 - lock));

  receipt(g, t);

  // What leaves the picture is a handful of numbers, one row at a time.
  sparks = sparks.filter((p) => t < p.t + 0.5);
  for (const p of sparks) {
    const k = clamp((t - p.t) / 0.5), e = 1 - (1 - k) ** 2;
    if (k <= 0) continue;
    g.fillStyle = p.c;
    g.fillRect(p.x + (p.tx - p.x) * e, p.y + (p.ty - p.y) * e - Math.sin(k * Math.PI) * p.arc, cell * 1.05, cell * 1.05);
  }
}

function emit(i, t) {
  const { cx, cy, scale, h } = m, [tx, ty] = m.rows[i], ground = i < 4;
  for (let n = 0; n < 7; n++) {
    sparks.push({
      t: t + n * 0.03, tx, ty, arc: 20 + noise(n, i) * 60, c: cases[now].fail === i ? '#FF8A7E' : '#7D97FF',
      x: cx + (noise(i, n) - 0.5) * scale * (ground ? 1.6 : 0.8), y: ground ? h - 30 - noise(n, i) * 60 : cy + (noise(n, i + 9) - 0.4) * scale * 0.8,
    });
  }
}

function print(t) {
  const c = cases[now], last = c.fail ?? 6;
  rows.forEach((r, i) => {
    const due = i <= last ? at[i] : at[last] + 0.12 * (i - last);
    if (i > fired && t >= due && i <= last) { fired = i; if (!still.matches) emit(i, t); }
    const seen = t >= due + (still.matches ? 0 : 0.38);
    r.className = !seen ? 'wait' : i === c.fail ? 'fail' : i > last ? 'off' : 'pass';
    set(i + 1, r.className, t);
    token[i].className = r.className === 'pass' ? 'on' : r.className === 'fail' ? 'bad' : '';
    r.lastElementChild.textContent = seen ? c.read[i] || 'Dilewati' : '';
  });
  const done = t >= at[last] + 0.5;
  set(0, 'pass', t);
  set(8, !done ? 'wait' : c.fail === undefined ? 'yes' : 'fail', t);
  slip.classList.toggle('no', done && c.fail !== undefined);
  slip.classList.toggle('yes', done && c.fail === undefined);
  const text = done ? c.title : 'Memeriksa', why = done ? c.why : 'Sebentar, tujuh hal sedang dibaca.';
  if ($('verdict').firstElementChild.textContent !== text) $('verdict').replaceChildren(node('b', text), node('span', why));
}
const node = (tag, text) => Object.assign(document.createElement(tag), { textContent: text });

function tick(ms) {
  frame = 0;
  const t = (ms - start) / 1000, end = 4.4;
  const posed = now !== 'outside' && t < 2.75;
  blinkNow = posed ? Math.max(pulse(t, 1.2, 1.42), pulse(t, 1.55, 1.75)) : 0;
  const goal = posed && t > 1 ? -pulse(t, 1.9, 2.7) : wish;
  turn += (goal - turn) * (posed && t > 1 ? 1 : 0.14);
  if (t < end) print(t);
  draw(t);
  if (t < end || Math.abs(turn - wish) > 0.01) frame = requestAnimationFrame(tick);
}
const wake = () => { frame ||= requestAnimationFrame(tick); };

function run(name) {
  before = name === now ? null : now;
  now = name;
  fired = -1;
  sparks = [];
  rows.forEach((r) => { r.className = 'wait'; r.lastElementChild.textContent = ''; });
  // What the last person left on the sheet turns dark again from time zero.
  bands.forEach((b, k) => { if (k) Object.assign(b, { from: b.state, state: 'wait', since: 0 }); });
  slip.classList.remove('yes', 'no');
  start = performance.now() - (still.matches ? 60000 : 0);
  if (still.matches) print(60);
  wake();
}

document.querySelectorAll('#who canvas').forEach((c) => {
  const [g, w, h] = fit(c), name = c.dataset.who, cell = w / 22, s = w / (name === 'outside' ? 2.9 : 1.5);
  for (let j = 0; j * cell < h; j++) for (let i = 0; i < 22; i++) {
    const x = ((i + 0.5) * cell - w / 2) / s, y = ((j + 0.5) * cell - h * 0.5) / s;
    const tile = name === 'replay' ? replay(x * 1.25, y * 1.25, 0, 0) : person(name === 'stranger' ? name : 'dewi', x, y);
    const rail = name === 'outside' && (j > 13 && (i % 5 === 1 || j === 16)) ? '#7D97FF' : null;
    if (!tile && !rail) continue;
    g.fillStyle = grain(rail ?? tile, i, j);
    g.fillRect(i * cell + 0.25, j * cell + 0.25, cell - 0.5, cell - 0.5);
  }
});

$('who').addEventListener('change', (e) => run(e.target.value));
// Dewi looks where the pointer goes.
if (!still.matches && matchMedia('(hover: hover)').matches) {
  hero.addEventListener('pointermove', (e) => { wish = clamp((e.clientX - m.cx) / (innerWidth * 0.4), -1, 1); wake(); });
  hero.addEventListener('pointerleave', () => { wish = 0; wake(); });
}
new ResizeObserver(() => { measure(); wake(); }).observe(hero);
measure();
document.fonts.ready.then(() => { measure(); run(document.querySelector('[name=who]:checked').value); });
