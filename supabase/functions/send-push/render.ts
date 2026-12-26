// Kaam Mitra · writes a phone alert in the person's language.
// The texts come from texts.json (copied from the app's translation files).
import texts from './texts.json' with { type: 'json' };

export type Lang = 'mr' | 'hi' | 'en';
export type Alert = {
  id: number;
  kind: string;
  route: string;
  lang: Lang;
  tokens: string[] | null;
  params: Record<string, unknown>;
};

// Alert kind → the start of its text keys (pushNewJobTitle / pushNewJobBody).
export const KEYS: Record<string, string> = {
  new_job: 'pushNewJob',
  pay_raised: 'pushPayRaised',
  job_cancelled: 'pushJobCancelled',
  bid_accepted: 'pushBidAccepted',
  bid_refused: 'pushBidRefused',
  worker_coming: 'pushWorkerComing',
  new_bid: 'pushNewBid',
  worker_cancelled: 'pushWorkerCancelled',
  reconfirm: 'pushReconfirm',
  ride_booked: 'pushRideBooked',
  ride_accepted: 'pushRideAccepted',
  ride_pickup: 'pushRidePickup',
  ride_declined: 'pushRideDeclined',
  ride_cancelled: 'pushRideCancelled',
};

const T = texts as Record<Lang, Record<string, string>>;

function fill(template: string, values: Record<string, string>): string {
  return template.replace(/\{(\w+)\}/g, (_, k) => values[k] ?? '');
}

function digits(lang: Lang, s: string): string {
  const d = T[lang].localDigits ?? '';
  return d.length === 10 ? s.replace(/[0-9]/g, (c) => d[Number(c)]) : s;
}

function money(n: unknown): string {
  const v = Math.round(Number(n));
  if (!Number.isFinite(v)) return '';
  const s = String(Math.abs(v));
  const last3 = s.slice(-3);
  const rest = s.slice(0, -3).replace(/\B(?=(\d{2})+(?!\d))/g, ',');
  return '₹' + (rest ? `${rest},${last3}` : last3);
}

/** "उद्या, सकाळी ८ वाजता" in India time, as the app shows it. */
function when(lang: Lang, iso: unknown): string {
  if (typeof iso !== 'string') return '';
  const ist = new Date(new Date(iso).getTime() + 330 * 60_000); // +05:30
  const now = new Date(Date.now() + 330 * 60_000);
  const day = (d: Date) => Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate());
  const offset = Math.round((day(ist) - day(now)) / 86_400_000);
  const h = ist.getUTCHours();
  const m = ist.getUTCMinutes();
  const h12 = h % 12 === 0 ? 12 : h % 12;
  const clock = digits(lang, m === 0 ? `${h12}` : `${h12}:${String(m).padStart(2, '0')}`);
  const time = fill(T[lang][h < 12 ? 'timeMorning' : h < 17 ? 'timeAfternoon' : 'timeEvening'], { time: clock });
  const dayWord = offset === 0 ? T[lang].dayToday : offset === 1 ? T[lang].dayTomorrow : offset === 2
    ? T[lang].dayAfter
    : digits(lang, `${ist.getUTCDate()}/${ist.getUTCMonth() + 1}`);
  return fill(T[lang].whenAt, { day: dayWord, time });
}

export function render(a: Alert): { title: string; body: string } | null {
  const key = KEYS[a.kind];
  const lang: Lang = a.lang in T ? a.lang : 'mr';
  if (!key) return null;
  const p = a.params;
  const str = (v: unknown) => (v == null ? '' : String(v));
  const values: Record<string, string> = {
    work: str(p.work),
    place: str(p.place),
    name: str(p.name),
    rate: money(p.rate),
    old: money(p.old_rate),
    amount: money(p.amount),
    fare: money(p.fare),
    km: digits(lang, str(p.km)),
    workers: digits(lang, str(p.workers)),
    taken: digits(lang, str(p.taken)),
    needed: digits(lang, str(p.needed)),
    when: when(lang, p.pickup_at ?? p.starts_at),
  };
  return { title: fill(T[lang][`${key}Title`], values), body: fill(T[lang][`${key}Body`], values) };
}

