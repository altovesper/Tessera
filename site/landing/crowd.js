import { mix, noise, fit, clamp, still } from './portrait.js';

// One tile per person, on one shared scale across the three places.
const list = document.getElementById('crowd'), blocks = [...list.querySelectorAll('canvas')];
const reds = ['#D9564B', '#BD3127', '#A3261D', '#C7433A'];
let cell = 0, begun = 0;

function layout() {
  const stacked = getComputedStyle(list).flexDirection === 'column';
  const width = list.clientWidth, gap = parseFloat(getComputedStyle(list).columnGap) || 0;
  const all = blocks.map((b) => +b.dataset.n), sum = all.reduce((a, b) => a + b);
  const rows = stacked ? 0 : width > 1300 ? 38 : 44;
  cell = stacked ? width / 70 : (width - gap * 2) / all.reduce((a, n) => a + Math.ceil(n / rows), 0);
  blocks.forEach((b) => {
    const n = +b.dataset.n, cols = stacked ? 70 : Math.ceil(n / rows);
    b.style.width = `${cols * cell}px`;
    b.style.height = `${(stacked ? Math.ceil(n / cols) : rows) * cell}px`;
    b.dataset.cols = cols;
  });
  return sum;
}

function draw(t) {
  blocks.forEach((b) => {
    const [g] = fit(b), n = +b.dataset.n, cols = +b.dataset.cols, rows = Math.ceil(n / cols);
    // Columns fill from the bottom, so the ragged end sits at the top right.
    for (let k = 0; k < n; k++) {
      const i = Math.floor(k / rows), j = rows - 1 - (k % rows), h = noise(i + n, j);
      const p = clamp((t * 1.5 - i / cols - h * 0.35) * 5);
      if (p <= 0) continue;
      g.fillStyle = mix('#F1F3F6', reds[Math.floor(h * 4)], Math.round(p * 6) / 6);
      g.fillRect(i * cell + 0.6, j * cell + 0.6, cell - 1.2, cell - 1.2);
    }
  });
}

function tick(ms) {
  const t = (ms - begun) / 1100;
  draw(t);
  if (t < 1.1) requestAnimationFrame(tick);
}

new ResizeObserver(() => { layout(); if (begun || still.matches) draw(9); }).observe(list);
layout();
new IntersectionObserver((entries, o) => {
  if (!entries.some((e) => e.isIntersecting)) return;
  o.disconnect();
  begun = performance.now();
  if (still.matches) draw(9); else requestAnimationFrame(tick);
}, { threshold: 0.25 }).observe(list);
