import './style.css';
import { barChart, lineChart } from './charts';
import { db, loadDashboard, type Area, type Dashboard, type Flag, type Totals } from './data';
import { el, fmt, pct, rupees } from './dom';

const app = document.getElementById('app')!;
let days = 30;

// ---------------------------------------------------------------- login
async function start() {
  if (!db) return showDashboard();
  const { data } = await db.auth.getSession();
  if (!data.session) return showLogin();
  const { data: ok } = await db.rpc('am_i_admin');
  if (ok !== true) return showNotAdmin();
  showDashboard();
}

function showLogin(error = '') {
  const phone = el('input', { type: 'tel', inputmode: 'numeric', maxlength: '10', placeholder: '98xxxxxxxx', autocomplete: 'tel-national' });
  const code = el('input', { type: 'text', inputmode: 'numeric', maxlength: '6', placeholder: '6-digit code', autocomplete: 'one-time-code' });
  const codeBox = el('div', {}, el('label', {}, 'Code from SMS'), code);
  codeBox.hidden = true;
  const err = el('div', { class: 'err' }, error);
  const btn = el('button', { class: 'btn primary', style: 'margin-top:14px;width:100%;padding:10px' }, 'Send code');
  let sent = false;
  btn.addEventListener('click', async () => {
    err.textContent = '';
    const full = '+91' + phone.value.replace(/\D/g, '');
    if (!/^\+91[6-9]\d{9}$/.test(full)) return void (err.textContent = 'Enter your 10-digit mobile number.');
    btn.disabled = true;
    if (!sent) {
      const { error } = await db!.auth.signInWithOtp({ phone: full });
      btn.disabled = false;
      if (error) return void (err.textContent = error.message);
      sent = true;
      codeBox.hidden = false;
      btn.textContent = 'Log in';
      code.focus();
    } else {
      const { error } = await db!.auth.verifyOtp({ phone: full, token: code.value.trim(), type: 'sms' });
      btn.disabled = false;
      if (error) return void (err.textContent = 'Wrong or old code. ' + error.message);
      start();
    }
  });
  app.replaceChildren(el('div', { class: 'card login' },
    el('div', { class: 'brand' }, el('div', { class: 'logo' }, 'का'), el('h1', {}, 'Kaam Mitra admin')),
    el('p', { class: 'sub', style: 'margin-top:8px' }, 'Only for the Kaam Mitra team. Log in with your phone number.'),
    el('label', {}, 'Mobile number'), phone, codeBox, btn, err));
}

function showNotAdmin() {
  const out = el('button', { class: 'btn', style: 'margin-top:12px' }, 'Log out');
  out.addEventListener('click', async () => { await db!.auth.signOut(); showLogin(); });
  app.replaceChildren(el('div', { class: 'card login' },
    el('h1', {}, 'Not an admin'),
    el('p', {}, 'This phone number is not on the admin list. Ask the owner to add it (see docs/ADMIN.md).'), out));
}

// ---------------------------------------------------------------- dashboard
async function showDashboard() {
  app.replaceChildren(el('div', { class: 'wrap' }, el('p', { class: 'sub' }, 'Loading…')));
  let d: Dashboard;
  try {
    d = await loadDashboard(days);
  } catch (e) {
    app.replaceChildren(el('div', { class: 'wrap card' }, el('div', { class: 'err' }, 'Could not load the numbers: ' + String((e as Error).message))));
    return;
  }
  render(d);
}

function render(d: Dashboard) {
  const seg = el('div', { class: 'seg', role: 'group', 'aria-label': 'Period' });
  for (const n of [7, 30, 90]) {
    const b = el('button', { 'aria-pressed': String(n === days) }, `${n} days`);
    b.addEventListener('click', () => { days = n; showDashboard(); });
    seg.append(b);
  }
  const refresh = el('button', { class: 'btn' }, 'Refresh');
  refresh.addEventListener('click', showDashboard);
  const filters = el('div', { class: 'filters' }, seg, refresh);
  if (db) {
    const out = el('button', { class: 'btn' }, 'Log out');
    out.addEventListener('click', async () => { await db!.auth.signOut(); showLogin(); });
    filters.append(out);
  }

  app.replaceChildren(el('div', { class: 'wrap' },
    el('div', { class: 'top' },
      el('div', { class: 'brand' }, el('div', { class: 'logo' }, 'का'),
        el('div', {}, el('h1', {}, 'Kaam Mitra · Stats'),
          el('div', { class: 'sub', style: 'margin:0' },
            `Last ${d.days} days compared with the ${d.days} days before · updated ${new Date(d.generated_at).toLocaleString('en-IN')}`))),
      filters),
    db ? null : el('div', { class: 'note' }, 'Sample numbers for the preview. The real page shows your database after login.'),
    tiles(d),
    el('div', { class: 'grid2' }, attention(d), growing(d)),
    trend(d),
    areasTable(d),
    el('div', { class: 'grid2' }, workTypes(d), complaints(d)),
    el('div', { class: 'grid2' }, otherTitles(d), missingVillages(d)),
    el('p', { class: 'sub' }, 'Village names: Local Government Directory, Government of India. Village locations: © DataMeet contributors, ODbL.'),
  ));
}

// ---- tiles
function tiles(d: Dashboard) {
  const c = d.totals.current, p = d.totals.previous;
  const fill = (t: Totals) => pct(t.workers_found, t.workers_asked);
  const tile = (label: string, now: number, before: number, upIsGood: boolean, show = fmt, unit = '') => {
    let delta = 'no change';
    let cls = '';
    if (now !== before) {
      const up = now > before;
      const change = before > 0 ? `${up ? '▲' : '▼'} ${Math.abs(Math.round(((now - before) * 100) / before))}${unit ? ' pts' : '%'}` : `${up ? '▲' : '▼'} new`;
      delta = unit ? `${up ? '▲' : '▼'} ${Math.abs(now - before)} pts` : change;
      cls = (up ? 'up-' : 'down-') + (up === upIsGood ? 'good' : 'bad');
    }
    return el('div', { class: 'tile' },
      el('div', { class: 'label' }, label),
      el('div', { class: 'value' }, show(now) + unit),
      el('div', { class: `delta ${cls}` }, `${delta} · before ${show(before)}${unit}`));
  };
  return el('div', { class: 'tiles' },
    tile('Jobs posted', c.jobs_posted, p.jobs_posted, true),
    tile('Workers asked for', c.workers_asked, p.workers_asked, true),
    tile('Workers found', c.workers_found, p.workers_found, true),
    tile('Places filled', fill(c), fill(p), true, fmt, '%'),
    tile('Wages paid', c.wages, p.wages, true, rupees),
    tile('New workers', c.new_workers, p.new_workers, true),
    tile('New farmers', c.new_farmers, p.new_farmers, true),
    tile('No-shows', c.no_shows, p.no_shows, false),
    tile('Late cancels', c.late_cancels, p.late_cancels, false),
    tile('Complaints', c.complaints, p.complaints, false),
    tile('Wrong-receipt disputes', c.disputes, p.disputes, false),
    el('div', { class: 'tile' }, el('div', { class: 'label' }, 'People on Kaam Mitra'),
      el('div', { class: 'value' }, fmt(d.people.workers + d.people.farmers)),
      el('div', { class: 'delta' }, `${fmt(d.people.workers)} workers · ${fmt(d.people.farmers)} farmers · ${fmt(d.people.blocked)} blocked`)),
  );
}

// ---- needs attention / growing
const FLAG_TEXT: Record<Flag, string> = {
  few_workers: 'Not enough workers', no_shows: 'Many no-shows', complaints: 'Complaints', growing: 'Growing',
};
function flagChip(f: Flag) {
  return el('span', { class: `flag ${f}` }, el('span', { class: 'dot' }), FLAG_TEXT[f]);
}
function why(a: Area, f: Flag): string {
  switch (f) {
    case 'few_workers': return `found ${fmt(a.filled)} of ${fmt(a.asked)} workers asked for (${pct(a.filled, a.asked)}%): bring more workers here`;
    case 'no_shows': return `${fmt(a.no_shows)} no-shows out of ${fmt(a.filled)} workers (${pct(a.no_shows, a.filled)}%)`;
    case 'complaints': return `${fmt(a.complaints)} complaints and ${fmt(a.disputes)} receipt disputes`;
    case 'growing': return `${fmt(a.jobs)} jobs, up from ${fmt(a.jobs_before)}`;
  }
}
const where = (a: Area) => `${a.taluka}, ${a.district}`;

function attention(d: Dashboard) {
  const rows = d.areas.filter((a) => a.flags.some((f) => f !== 'growing'));
  const t = d.thresholds;
  return el('div', { class: 'card' },
    el('h2', {}, 'Needs attention'),
    el('p', { class: 'sub' }, `Areas where under ${t.fill_pct}% of workers were found (once ${t.min_workers}+ asked), over ${t.noshow_pct}% did not come, or ${t.complaints}+ complaints. Limits are in Settings.`),
    rows.length === 0 ? el('p', { class: 'empty' }, 'Nothing needs attention. 👍') :
      el('ul', { class: 'attention' }, ...rows.map((a) => el('li', {},
        el('div', {}, el('span', { class: 'where' }, where(a)), ' ', ...a.flags.filter((f) => f !== 'growing').map(flagChip)),
        el('div', { class: 'sub', style: 'margin:0' }, a.flags.filter((f) => f !== 'growing').map((f) => why(a, f)).join(' · '))))));
}

function growing(d: Dashboard) {
  const rows = d.areas.filter((a) => a.flags.includes('growing'));
  const top = [...d.areas].filter((a) => a.jobs > 0).sort((a, b) => b.jobs - a.jobs).slice(0, 5);
  return el('div', { class: 'card' },
    el('h2', {}, 'Where business is growing'),
    el('p', { class: 'sub' }, `Areas with ${d.thresholds.growth_pct}%+ more jobs than the period before, and the busiest areas.`),
    rows.length === 0 ? el('p', { class: 'empty' }, 'No area grew fast in this period.') :
      el('ul', { class: 'attention' }, ...rows.map((a) => el('li', {},
        el('span', { class: 'where' }, where(a)), ' ', flagChip('growing'),
        el('div', { class: 'sub', style: 'margin:0' }, why(a, 'growing'))))),
    el('h2', { style: 'font-size:16px;margin-top:12px' }, 'Busiest areas'),
    top.length === 0 ? el('p', { class: 'empty' }, 'No jobs yet.') :
      el('ol', { style: 'margin:4px 0 0;padding-left:20px' }, ...top.map((a) => el('li', {}, `${where(a)}: ${fmt(a.jobs)} jobs, ${fmt(a.asked)} workers asked`))));
}

// ---- weekly trend (+ table view)
function withTable(title: string, sub: string, chart: HTMLElement, table: HTMLElement) {
  const t = el('button', { class: 'toggle' }, 'Show as table');
  table.hidden = true;
  t.addEventListener('click', () => {
    table.hidden = !table.hidden;
    chart.hidden = !table.hidden;
    t.textContent = table.hidden ? 'Show as table' : 'Show as chart';
  });
  return el('div', { class: 'card' }, el('div', { class: 'head' }, el('h2', {}, title), t), el('p', { class: 'sub' }, sub), chart, table);
}

function simpleTable(head: string[], rows: (string | number)[][], numFrom = 1) {
  return el('div', { class: 'scroll' }, el('table', {},
    el('thead', {}, el('tr', {}, ...head.map((h, i) => el('th', i >= numFrom ? { class: 'num' } : {}, h)))),
    el('tbody', {}, ...rows.map((r) => el('tr', {}, ...r.map((c, i) => el('td', i >= numFrom ? { class: 'num' } : {}, typeof c === 'number' ? fmt(c) : c)))))));
}

function trend(d: Dashboard) {
  const label = (iso: string) => new Date(iso).toLocaleDateString('en-IN', { day: 'numeric', month: 'short' });
  const labels = d.weeks.map((w) => label(w.week));
  const css = getComputedStyle(app);
  const chart = lineChart(labels, [
    { name: 'Workers asked for', short: 'asked', color: css.getPropertyValue('--series-1').trim(), values: d.weeks.map((w) => w.workers_asked) },
    { name: 'Workers found', short: 'found', color: css.getPropertyValue('--series-2').trim(), values: d.weeks.map((w) => w.workers_found) },
  ], (i) => `Week of ${labels[i]}`);
  const table = simpleTable(['Week', 'Jobs', 'Workers asked', 'Workers found', 'New people', 'No-shows', 'Complaints'],
    d.weeks.map((w) => [label(w.week), w.jobs_posted, w.workers_asked, w.workers_found, w.new_people, w.no_shows, w.complaints]));
  return withTable('Last 12 weeks', 'The gap between the two lines is work that did not find workers.', chart, table);
}

// ---- areas
function areasTable(d: Dashboard) {
  type Col = { h: string; v: (a: Area) => number | string; num?: boolean };
  const cols: Col[] = [
    { h: 'District', v: (a) => a.district }, { h: 'Taluka', v: (a) => a.taluka },
    { h: 'Jobs', v: (a) => a.jobs, num: true },
    { h: 'Change', v: (a) => (a.jobs_before ? Math.round(((a.jobs - a.jobs_before) * 100) / a.jobs_before) : 0), num: true },
    { h: 'Workers asked', v: (a) => a.asked, num: true }, { h: 'Found', v: (a) => a.filled, num: true },
    { h: 'Filled %', v: (a) => pct(a.filled, a.asked), num: true },
    { h: 'Avg ₹/day', v: (a) => a.avg_rate, num: true },
    { h: 'No-shows', v: (a) => a.no_shows, num: true }, { h: 'Complaints', v: (a) => a.complaints + a.disputes, num: true },
    { h: 'Workers living here', v: (a) => a.workers, num: true }, { h: 'Farmers', v: (a) => a.farmers, num: true },
  ];
  let sortBy = 2, desc = true;
  const body = el('tbody');
  const fill = () => {
    const rows = [...d.areas].sort((a, b) => {
      const x = cols[sortBy].v(a), y = cols[sortBy].v(b);
      const c = typeof x === 'number' && typeof y === 'number' ? x - y : String(x).localeCompare(String(y));
      return desc ? -c : c;
    });
    body.replaceChildren(...rows.map((a) => el('tr', {},
      ...cols.map((c, i) => {
        const v = c.v(a);
        const text = i === 3 ? (a.jobs_before ? `${(v as number) > 0 ? '+' : ''}${v}%` : '–') : i === 6 ? `${v}%` : typeof v === 'number' ? fmt(v) : v;
        return el('td', c.num ? { class: 'num' } : {}, text);
      }),
      el('td', {}, ...a.flags.map(flagChip)))));
  };
  const head = el('tr', {}, ...cols.map((c, i) => {
    const th = el('th', { class: `sortable${c.num ? ' num' : ''}`, tabindex: '0', 'aria-sort': 'none' }, c.h);
    const go = () => { desc = sortBy === i ? !desc : true; sortBy = i; fill(); };
    th.addEventListener('click', go);
    th.addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); });
    return th;
  }), el('th', {}, 'Flags'));
  fill();
  return el('div', { class: 'card' },
    el('h2', {}, 'By area'),
    el('p', { class: 'sub' }, 'Jobs are counted where the farm is; people where they live. "?" = village not set yet. Click a heading to sort.'),
    el('div', { class: 'scroll' }, el('table', {}, el('thead', {}, head), body)));
}

// ---- work types
function workTypes(d: Dashboard) {
  const rows = d.work_types.filter((w) => w.jobs > 0).slice(0, 12);
  const css = getComputedStyle(app);
  const chart = rows.length ? barChart(rows.map((w) => ({
    label: w.name_en, value: w.jobs,
    tip: `${fmt(w.jobs)} jobs · ${pct(w.filled, w.asked)}% of workers found · avg ${rupees(w.avg_rate)}/day`,
  })), css.getPropertyValue('--series-1').trim()) : el('p', { class: 'empty' }, 'No jobs in this period.');
  const table = simpleTable(['Kind of work', 'Jobs', 'Before', 'Workers asked', 'Found', 'Filled %', 'Avg ₹/day'],
    d.work_types.map((w) => [`${w.name_en} (${w.name_mr})`, w.jobs, w.jobs_before, w.asked, w.filled, `${pct(w.filled, w.asked)}%`, w.avg_rate]));
  return withTable('Kinds of work', 'Jobs posted in this period.', chart, table);
}

// ---- complaints
const CAT: Record<string, string> = { pay: 'Pay', behave: 'Behaviour', app: 'App problem', idea: 'Idea' };
function complaints(d: Dashboard) {
  return el('div', { class: 'card' },
    el('h2', {}, 'Complaints'),
    el('p', { class: 'sub' }, 'New in this period, still open, and how long the oldest open one has waited.'),
    d.complaint_kinds.length === 0 ? el('p', { class: 'empty' }, 'No complaints yet.') :
      simpleTable(['Type', 'New', 'Open', 'Oldest open (days)'],
        d.complaint_kinds.map((c) => [CAT[c.category] ?? c.category, c.new, c.open, c.oldest_open_days])),
    el('h2', { style: 'font-size:16px;margin-top:14px' }, 'Open complaints, oldest first'),
    d.open_complaints.length === 0 ? el('p', { class: 'empty' }, 'None open. 👍') :
      simpleTable(['#', 'Type', 'Status', 'Area', 'Days waiting'],
        d.open_complaints.map((c) => [`#${c.number}`, CAT[c.category] ?? c.category, c.status,
          `${c.taluka}, ${c.district}`, Math.floor((Date.now() - new Date(c.created_at).getTime()) / 86400000)]), 4));
}

// ---- ideas for new work types and villages
function otherTitles(d: Dashboard) {
  return el('div', { class: 'card' },
    el('h2', {}, '"Other work" farmers typed'),
    el('p', { class: 'sub' }, 'If one comes up often, add it as a new kind of work.'),
    d.other_titles.length === 0 ? el('p', { class: 'empty' }, 'None in this period.') :
      simpleTable(['What they typed', 'Jobs'], d.other_titles.map((o) => [o.title, o.jobs])));
}

function missingVillages(d: Dashboard) {
  return el('div', { class: 'card' },
    el('h2', {}, 'Villages not in the list'),
    el('p', { class: 'sub' }, 'Typed by people at sign-up. Add these to the village list.'),
    d.missing_villages.length === 0 ? el('p', { class: 'empty' }, 'None.') :
      simpleTable(['Village as typed', 'People'], d.missing_villages.map((m) => [m.name, m.people])));
}

start();
