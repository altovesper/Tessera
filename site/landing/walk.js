import { person, replay, grain, noise, drawFrame, fit, pulse, clamp, still, comma } from './portrait.js';

const $ = (id) => document.getElementById(id);
const box = $('walk'), steps = [...document.querySelectorAll('#steps button')], bar = $('time');
const length = 11, marks = [0, 0.17, 0.74];
const settled = [0.08, 0.11, 0.14, 0.17, 0.62, 0.68, 0.74];
const tiles = [...box.querySelectorAll('.live-token i')];
let t = still.matches ? 0.5 : 0, playing = false, last = 0, video = false, started = false;

// The gestures of one check-in, as a function of its progress.
const blink = (p) => Math.max(pulse(p, 0.25, 0.31), pulse(p, 0.35, 0.41));
const yaw = (p) => -pulse(p, 0.45, 0.6);
const eye = (p) => 0.94 - 0.84 * blink(p) + (noise(Math.round(p * 90), 3) - 0.5) * 0.05;
const deg = (p) => 26 * yaw(p) + (noise(Math.round(p * 90), 8) - 0.5) * 3;

function trace(canvas, value, lo, hi, limit) {
  const [g, w, h] = fit(canvas), from = 0.17, to = 0.66, n = Math.floor(w / 9), c = w / n, rows = Math.floor(h / c);
  const row = (v) => Math.round((1 - (v - lo) / (hi - lo)) * (rows - 1));
  g.fillStyle = '#7D97FF22';
  for (let i = 0; i < n; i++) if (i % 2 === 0) g.fillRect(i * c, row(limit) * c + c / 2 - 0.5, c, 1.5);
  let old = null;
  for (let i = 0; i < n; i++) {
    const p = from + ((i + 0.5) / n) * (to - from), v = value(p), r = row(v), done = p <= t;
    const a = old === null ? r : Math.min(r, old + Math.sign(r - old)), b = old === null ? r : Math.max(r, old + Math.sign(r - old));
    g.fillStyle = !done ? '#22344F' : (lo < 0 ? v < limit : v < limit) ? '#F0B24A' : '#7D97FF';
    for (let j = Math.min(a, b); j <= Math.max(a, b); j++) g.fillRect(i * c + 0.75, j * c + 0.75, c - 1.5, c - 1.5);
    old = r;
  }
}

function camera() {
  const [g, w, h] = fit($('lens')), cell = w / 46, s = Math.min(w / 1.75, h / 2.5), cy = h * 0.4;
  const turn = yaw(t), shut = blink(t);
  for (let j = 0; j * cell < h; j++) for (let i = 0; i < 46; i++) {
    const x = ((i + 0.5) * cell - w / 2) / s, y = ((j + 0.5) * cell - cy) / s;
    const tile = video ? replay(x * 0.96, y * 0.96, turn, shut) : person('dewi', x, y, turn, shut);
    if (!tile) continue;
    g.fillStyle = grain(tile, i, j);
    g.fillRect(i * cell + 0.4, j * cell + 0.4, cell - 0.8, cell - 0.8);
  }
  const lock = 1 - (1 - clamp((t - 0.17) / 0.06)) ** 3, bad = video && t > settled[5];
  drawFrame(g, w / 2, cy, Math.min(w * 1.0, s * 2.05), bad ? '#FF8A7E' : '#7D97FF', 7 * (1 - lock));
}

function yard() {
  const [g, w, h] = fit($('yard')), c = 9, cols = Math.floor(w / c), rows = Math.floor(h / c);
  const p = 1 - (1 - clamp(t / 0.14)) ** 2, fx = cols * 0.34;
  for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) {
    const wall = i > fx && i < cols - 2 && j > 1 && j < rows - 2 && !(i > cols * 0.8 && j > rows * 0.62);
    const edge = wall && !(i - 1 > fx && i + 1 < cols - 2 && j - 1 > 1 && j + 1 < rows - 2 && !(i + 1 > cols * 0.8 && j + 1 > rows * 0.62));
    g.fillStyle = edge ? '#7D97FF' : wall ? '#2A3E63' : '#1B2A41';
    g.fillRect(i * c + 0.75, j * c + 0.75, c - 1.5, c - 1.5);
  }
  const x = Math.round((0.06 + p * 0.52) * cols) * c, y = Math.round(rows * (0.72 - p * 0.24)) * c;
  g.fillStyle = '#0F1B2D';
  g.fillRect(x - 3, y - 3, c * 2 + 6, c * 2 + 6);
  g.fillStyle = '#FFFFFF';
  g.fillRect(x, y, c * 2, c * 2);
  $('v-yard').textContent = p < 0.45 ? 'Menuju gerbang' : `${Math.round(109 * clamp((p - 0.45) / 0.55))} m di dalam pagar`;
}

function meter(id, value, limit, from, till) {
  const el = $(id), p = clamp((t - from) / (till - from)), v = value * (1 - (1 - p) ** 3), ok = value >= limit;
  el.style.setProperty('--v', v);
  el.dataset.state = p < 1 ? 'run' : ok ? 'ok' : 'bad';
  $(`v-${id}`).textContent = p <= 0 ? 'Menunggu' : `${comma(v)}, ${p < 1 ? 'menghitung' : `batasnya ${comma(limit)}`}`;
}

function show() {
  const step = marks.findLastIndex((m) => t >= m);
  box.dataset.step = step;
  box.classList.toggle('video', video);
  steps.forEach((b, i) => b.toggleAttribute('data-on', i === step));
  camera();
  yard();
  trace($('eye'), eye, 0, 1, 0.45);
  trace($('yaw'), deg, -30, 12, -15);
  const seen = t >= 0.17;
  $('v-eye').textContent = !seen ? 'Menunggu' : t > 0.41 ? 'Dua kedipan terbaca' : blink(t) > 0.5 ? 'Mata tertutup' : 'Mata terbuka';
  $('v-yaw').textContent = !seen ? 'Menunggu' : t > 0.6 ? 'Tengokan terbaca' : `${Math.round(Math.abs(26 * yaw(t)))}° ke kiri`;
  meter('real', video ? 0.21 : 0.96, 0.8, 0.62, 0.68);
  if (video) {
    $('match').style.setProperty('--v', 0);
    $('match').dataset.state = 'off';
    $('v-match').textContent = t < 0.68 ? 'Menunggu' : 'Dilewati, sudah ditolak';
  } else meter('match', 0.64, 0.36, 0.68, 0.74);
  $('prompt').textContent = t < 0.23 ? 'Posisikan wajah di dalam bingkai' : t < 0.43 ? 'Kedipkan mata dua kali'
    : t < 0.62 ? 'Tengok ke kiri' : video && t > 0.68 ? 'Ini layar, bukan wajah' : 'Tahan sebentar';
  tiles.forEach((el, i) => { el.className = t < settled[i] ? '' : video && i === 5 ? 'bad' : video && i === 6 ? '' : 'on'; });
  bar.value = t;
  bar.style.setProperty('--p', t);
  $('play').textContent = playing ? 'Jeda' : t >= 1 ? 'Putar ulang' : 'Putar';
}

function tick(ms) {
  if (!playing) return;
  t = Math.min(1, t + Math.min(ms - last, 60) / 1000 / length);
  last = ms;
  if (t >= 1) playing = false;
  show();
  if (playing) requestAnimationFrame(tick);
}
function play(on) {
  playing = on;
  last = performance.now();
  if (on) requestAnimationFrame(tick);
  show();
}

$('play').addEventListener('click', () => { if (!playing && t >= 1) t = 0; play(!playing); });
bar.addEventListener('input', () => { t = +bar.value; play(false); });
steps.forEach((b, i) => b.addEventListener('click', () => { t = marks[i] + (i ? 0.01 : 0); play(!still.matches); }));
$('subject').addEventListener('change', (e) => { video = e.target.value === 'video'; t = marks[1]; play(!still.matches); });
new ResizeObserver(show).observe(box);
// It plays once when it comes into view, and stops when it leaves.
new IntersectionObserver(([e]) => {
  if (e.isIntersecting && !started && !still.matches) { started = true; play(true); } else if (!e.isIntersecting && playing) play(false);
}, { threshold: 0.35 }).observe(box);
show();
