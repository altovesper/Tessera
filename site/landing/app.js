import { scores, threshold as saved, floor as savedFloor } from './scores.js';

const $ = (id) => document.getElementById(id);
const comma = (n) => n.toFixed(2).replace('.', ',');
const still = matchMedia('(prefers-reduced-motion: reduce)');

// Readings and headlines match what the demo prints for the same scenarios.
const place = ['9 m', 'Asli', 'Di dalam'];
const cases = {
  own: { read: [...place, 'Utuh', '2 dari 2', '0,96', '0,64'], title: 'Diterima', why: 'Masuk 07.56, empat menit sebelum sif.' },
  replay: { read: [...place, 'Utuh', '2 dari 2', '0,21', ''], fail: 5, title: 'Ditolak', why: 'Kamera melihat foto atau layar, bukan wajah langsung.' },
  stranger: { read: [...place, 'Utuh', '2 dari 2', '0,96', '0,14'], fail: 6, title: 'Ditolak', why: 'Wajah tidak cocok dengan pemilik akun.' },
  outside: { read: ['9 m', 'Asli', '140 m', '', '', '', ''], fail: 2, title: 'Ditolak', why: 'Dewi 140 m di luar batas Gudang Cikarang.' },
};

const tiles = [...$('tiles').children];
let run = 0;

function lay(name) {
  const c = cases[name], mine = ++run, step = still.matches ? 0 : 95;
  const last = c.fail ?? 6;
  tiles.forEach((li, i) => {
    li.className = 'wait';
    li.lastElementChild.textContent = c.read[i] || 'Dilewati';
  });
  $('token').classList.toggle('no', c.fail !== undefined);
  $('verdict').innerHTML = '';
  tiles.forEach((li, i) => setTimeout(() => {
    if (mine !== run) return;
    li.className = `lay${i === c.fail ? ' fail' : i > last ? ' off' : ''}`;
  }, step * (i + 1)));
  setTimeout(() => {
    if (mine !== run) return;
    const title = document.createElement('b'), why = document.createElement('span');
    title.textContent = c.title;
    why.textContent = c.why;
    $('verdict').replaceChildren(title, why);
  }, step * 8);
}
$('who').addEventListener('change', (e) => lay(e.target.value));
lay(document.querySelector('[name=who]:checked').value);

// Threshold preview: the same rule as packages/core/lib/src/impact.dart.
const band = saved - savedFloor, max = 0.8, bins = 80;
const grade = (s, t, f) => (s >= t ? 'pass' : s >= f ? 'review' : 'fail');
const colour = { pass: '#2449C4', review: '#C98A1B', fail: '#BD3127' };
const names = { pass: 'menjadi diterima', review: 'perlu tinjau', fail: 'ditolak' };
const canvas = $('scores');

function plot() {
  const raw = +$('range').value;
  const t = Math.abs(raw - saved) < 0.003 ? saved : raw, f = t - band;
  const count = { pass: 0, review: 0, fail: 0 }, changed = { pass: 0, review: 0, fail: 0 };
  const piles = Array.from({ length: bins }, () => []);
  for (const s of scores) {
    const now = grade(s, t, f);
    count[now]++;
    if (now !== grade(s, saved, savedFloor)) changed[now]++;
    piles[Math.min(bins - 1, Math.floor((s / max) * bins))].push(now);
  }
  const total = changed.pass + changed.review + changed.fail;
  $('value').textContent = comma(t);
  for (const k in count) $(`n-${k}`).textContent = count[k];
  $('impact').textContent = total
    ? `Dengan ambang ${comma(t)}, ${total} keputusan berubah: ${Object.keys(names).filter((k) => changed[k]).map((k) => `${changed[k]} ${names[k]}`).join(', ')}.`
    : t === saved ? 'Ini ambang yang sedang berlaku. Geser untuk melihat akibatnya.' : `Dengan ambang ${comma(t)}, tidak ada keputusan yang berubah.`;
  $('range').setAttribute('aria-valuetext', comma(t));

  const dpr = devicePixelRatio || 1, w = canvas.clientWidth, h = canvas.clientHeight, base = h - 28;
  canvas.width = w * dpr;
  canvas.height = h * dpr;
  const g = canvas.getContext('2d');
  g.scale(dpr, dpr);
  const x = (s) => (s / max) * w, cw = w / bins;
  const ch = Math.min(cw * 1.6, (base - 30) / Math.max(...piles.map((p) => p.length)));
  g.fillStyle = '#C98A1B24';
  g.fillRect(x(f), 0, x(t) - x(f), base);
  piles.forEach((p, i) => p.sort().reverse().forEach((k, j) => {
    g.fillStyle = colour[k];
    g.beginPath();
    g.roundRect(i * cw + 0.75, base - (j + 1) * ch + 0.75, cw - 1.5, Math.max(1.5, ch - 1.5), 1.5);
    g.fill();
  }));
  g.fillStyle = '#DDE1E8';
  g.fillRect(0, base, w, 1);
  g.fillStyle = '#0F1B2D';
  g.fillRect(x(t) - 1, 0, 2, base);
  g.font = '15px "Hanken Grotesk", sans-serif';
  g.fillStyle = '#2449C4';
  g.fillText('Diterima', x(t) + 10, 15);
  g.fillStyle = '#94600F';
  g.textAlign = 'right';
  g.fillText('Tinjau', x(t) - 8, 15);
  g.fillStyle = '#566073';
  g.textAlign = 'left';
  for (const v of [0, 0.2, 0.4, 0.6]) g.fillText(comma(v), x(v), h - 6);
  g.textAlign = 'right';
  if (w > 560) g.fillText('Lebih mirip', w, h - 6);
}
$('total').textContent = scores.length;
$('range').addEventListener('input', plot);
new ResizeObserver(plot).observe(canvas);
document.fonts.ready.then(plot);
