// Tiny DOM helper: children that are strings become text (never HTML).
export function el<K extends keyof HTMLElementTagNameMap>(
  tag: K,
  attrs: Record<string, string> = {},
  ...children: (Node | string | null | undefined | false)[]
): HTMLElementTagNameMap[K] {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) e.setAttribute(k, v);
  for (const c of children) {
    if (c === null || c === undefined || c === false) continue;
    e.append(typeof c === 'string' ? document.createTextNode(c) : c);
  }
  return e;
}

const nf = new Intl.NumberFormat('en-IN', { maximumFractionDigits: 0 });
export const fmt = (n: number) => nf.format(n);
export const rupees = (n: number) => '₹' + nf.format(n);
export const pct = (a: number, b: number) => (b > 0 ? Math.round((a * 100) / b) : 0);
