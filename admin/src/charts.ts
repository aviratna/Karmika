// Two small SVG charts drawn by hand: a line chart (weeks) and a horizontal
// bar chart (kinds of work). Text goes in with textContent only.
import { el, fmt } from './dom';

const NS = 'http://www.w3.org/2000/svg';
function s<K extends keyof SVGElementTagNameMap>(tag: K, attrs: Record<string, string | number> = {}) {
  const e = document.createElementNS(NS, tag);
  for (const [k, v] of Object.entries(attrs)) e.setAttribute(k, String(v));
  return e;
}

function niceMax(v: number): number {
  if (v <= 0) return 10;
  const p = Math.pow(10, Math.floor(Math.log10(v)));
  for (const m of [1, 2, 2.5, 5, 10]) if (m * p >= v) return m * p;
  return 10 * p;
}

export type Series = { name: string; short: string; color: string; values: number[] };

/** Draws [draw] at the box's real width (so text keeps its size) and again when it changes. */
function responsive(wrap: HTMLElement, draw: (width: number) => void) {
  let last = 0;
  const go = () => {
    const w = Math.round(wrap.clientWidth);
    if (w > 0 && w !== last) { last = w; draw(w); }
  };
  new ResizeObserver(go).observe(wrap);
  requestAnimationFrame(go);
}

/** Lines over weeks, one y-axis, crosshair + tooltip listing every series. */
export function lineChart(labels: string[], series: Series[], tipTitle: (i: number) => string): HTMLElement {
  const wrap = el('div', { class: 'chart' });
  const legend = el('div', { class: 'legend' });
  for (const se of series) {
    const item = el('span');
    const k = el('span', { class: 'key' });
    k.style.background = se.color;
    item.append(k, document.createTextNode(se.name));
    legend.append(item);
  }
  const tip = el('div', { class: 'tip' });
  tip.hidden = true;
  const holder = el('div');
  wrap.append(legend, holder, tip);
  responsive(wrap, (W) => holder.replaceChildren(drawLines(W, labels, series, tipTitle, wrap, tip)));
  return wrap;
}

function drawLines(W: number, labels: string[], series: Series[], tipTitle: (i: number) => string,
                   wrap: HTMLElement, tip: HTMLElement): SVGSVGElement {
  const H = 260, L = 44, R = 80, T = 10, B = 28;
  const pw = W - L - R, ph = H - T - B;
  const max = niceMax(Math.max(...series.flatMap((x) => x.values)));
  const x = (i: number) => L + (labels.length === 1 ? pw / 2 : (i * pw) / (labels.length - 1));
  const y = (v: number) => T + ph - (v / max) * ph;

  const svg = s('svg', { viewBox: `0 0 ${W} ${H}`, width: W, height: H, role: 'img' });
  svg.setAttribute('aria-label', series.map((x) => x.name).join(' and ') + ' by week');
  for (let k = 0; k <= 4; k++) {
    const v = (max * k) / 4;
    svg.append(s('line', { x1: L, x2: W - R, y1: y(v), y2: y(v), stroke: k === 0 ? 'var(--axis)' : 'var(--grid)', 'stroke-width': 1 }));
    const t = s('text', { x: L - 6, y: y(v) + 4, 'text-anchor': 'end', class: 'axis-label' });
    t.textContent = fmt(v);
    svg.append(t);
  }
  const every = Math.max(1, Math.ceil((labels.length * 60) / (W - L - R)));
  labels.forEach((lab, i) => {
    if ((labels.length - 1 - i) % every !== 0) return;
    const t = s('text', { x: x(i), y: H - 8, 'text-anchor': 'middle', class: 'axis-label' });
    t.textContent = lab;
    svg.append(t);
  });
  // Lines, then end labels (direct labels; values of the last week).
  const ends: { y: number; se: Series }[] = [];
  for (const se of series) {
    const d = se.values.map((v, i) => `${i ? 'L' : 'M'}${x(i).toFixed(1)},${y(v).toFixed(1)}`).join('');
    svg.append(s('path', { d, fill: 'none', stroke: se.color, 'stroke-width': 2, 'stroke-linejoin': 'round', 'stroke-linecap': 'round' }));
    ends.push({ y: y(se.values[se.values.length - 1]), se });
  }
  ends.sort((a, b) => a.y - b.y);
  for (let i = 1; i < ends.length; i++) if (ends[i].y - ends[i - 1].y < 16) ends[i].y = ends[i - 1].y + 16;
  for (const e of ends) {
    const t = s('text', { x: W - R + 6, y: e.y + 4, class: 'bar-label' });
    t.textContent = `${fmt(e.se.values[e.se.values.length - 1])} ${e.se.short}`;
    svg.append(t);
  }

  // Hover layer: hairline snaps to the nearest week.
  const hair = s('line', { y1: T, y2: T + ph, stroke: 'var(--axis)', 'stroke-width': 1, visibility: 'hidden' });
  const dots = series.map((se) => s('circle', { r: 4, fill: se.color, stroke: 'var(--surface-1)', 'stroke-width': 2, visibility: 'hidden' }));
  svg.append(hair, ...dots);
  const hit = s('rect', { x: L, y: T, width: pw, height: ph, fill: 'transparent', tabindex: 0 });
  svg.append(hit);
  const show = (i: number) => {
    hair.setAttribute('x1', String(x(i)));
    hair.setAttribute('x2', String(x(i)));
    hair.setAttribute('visibility', 'visible');
    series.forEach((se, k) => {
      dots[k].setAttribute('cx', String(x(i)));
      dots[k].setAttribute('cy', String(y(se.values[i])));
      dots[k].setAttribute('visibility', 'visible');
    });
    tip.replaceChildren(el('div', { class: 'when' }, tipTitle(i)));
    for (const se of series) {
      const k = el('span', { class: 'key' });
      k.style.background = se.color;
      tip.append(el('div', { class: 'row' }, k, el('b', {}, fmt(se.values[i])), el('span', {}, se.name)));
    }
    tip.hidden = false;
    const px = (x(i) / W) * wrap.clientWidth;
    tip.style.left = `${Math.min(px + 12, wrap.clientWidth - 170)}px`;
    tip.style.top = '30px';
  };
  const hide = () => {
    hair.setAttribute('visibility', 'hidden');
    dots.forEach((d) => d.setAttribute('visibility', 'hidden'));
    tip.hidden = true;
  };
  let focusIdx = labels.length - 1;
  hit.addEventListener('pointermove', (ev) => {
    const box = svg.getBoundingClientRect();
    const sx = ((ev.clientX - box.left) / box.width) * W;
    focusIdx = Math.max(0, Math.min(labels.length - 1, Math.round(((sx - L) / pw) * (labels.length - 1))));
    show(focusIdx);
  });
  hit.addEventListener('pointerleave', hide);
  hit.addEventListener('focus', () => show(focusIdx));
  hit.addEventListener('blur', hide);
  hit.addEventListener('keydown', (ev) => {
    if (ev.key === 'ArrowLeft') focusIdx = Math.max(0, focusIdx - 1);
    else if (ev.key === 'ArrowRight') focusIdx = Math.min(labels.length - 1, focusIdx + 1);
    else return;
    ev.preventDefault();
    show(focusIdx);
  });

  return svg;
}

/** Horizontal bars, one colour, value written at the end of each bar. */
export function barChart(rows: { label: string; value: number; tip: string }[], color: string): HTMLElement {
  const wrap = el('div', { class: 'chart' });
  const tip = el('div', { class: 'tip' });
  tip.hidden = true;
  const holder = el('div');
  wrap.append(holder, tip);
  responsive(wrap, (W) => holder.replaceChildren(drawBars(W, rows, color, wrap, tip)));
  return wrap;
}

function drawBars(W: number, rows: { label: string; value: number; tip: string }[], color: string,
                  wrap: HTMLElement, tip: HTMLElement): SVGSVGElement {
  const rowH = 28, gap = 6, L = 150, R = 50;
  const H = rows.length * (rowH + gap);
  const max = niceMax(Math.max(1, ...rows.map((r) => r.value)));
  const svg = s('svg', { viewBox: `0 0 ${W} ${H}`, width: W, height: H, role: 'img' });
  rows.forEach((r, i) => {
    const y0 = i * (rowH + gap);
    const lab = s('text', { x: L - 8, y: y0 + rowH / 2 + 4, 'text-anchor': 'end', class: 'bar-label' });
    lab.textContent = r.label;
    const w = Math.max(2, ((W - L - R) * r.value) / max);
    const bar = s('rect', { x: L, y: y0 + 3, width: w, height: rowH - 6, rx: 4, fill: color, class: 'mark', tabindex: 0 });
    const val = s('text', { x: L + w + 6, y: y0 + rowH / 2 + 4, class: 'bar-label' });
    val.textContent = fmt(r.value);
    const hit = s('rect', { x: 0, y: y0, width: W, height: rowH + gap, fill: 'transparent' });
    const show = () => {
      tip.replaceChildren(el('div', { class: 'when' }, r.label), el('div', {}, r.tip));
      tip.hidden = false;
      tip.style.left = `${Math.min(((L + w) / W) * wrap.clientWidth + 10, wrap.clientWidth - 180)}px`;
      tip.style.top = `${(y0 / H) * wrap.clientHeight}px`;
    };
    for (const t of [hit, bar]) {
      t.addEventListener('pointerenter', show);
      t.addEventListener('pointerleave', () => (tip.hidden = true));
    }
    bar.addEventListener('focus', show);
    bar.addEventListener('blur', () => (tip.hidden = true));
    svg.append(lab, hit, bar, val);
  });
  svg.setAttribute('aria-label', 'Bar chart');
  return svg;
}
