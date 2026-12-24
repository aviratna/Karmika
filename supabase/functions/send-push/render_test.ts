// deno test supabase/functions/send-push
import { KEYS, render } from './render.ts';
import texts from './texts.json' with { type: 'json' };

function eq(a: unknown, b: unknown) {
  if (a !== b) throw new Error(`${JSON.stringify(a)} !== ${JSON.stringify(b)}`);
}

const tomorrow8 = (() => {
  const ist = new Date(Date.now() + 330 * 60_000);
  return new Date(Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth(), ist.getUTCDate() + 1, 8, 0) - 330 * 60_000).toISOString();
})();

Deno.test('new work in Marathi: Marathi digits, India time, ₹ with commas', () => {
  const t = render({
    id: 1, kind: 'new_job', route: '/alert?job=x', lang: 'mr', tokens: ['t'],
    params: { work: 'कापूस वेचणी', place: 'हिंगणघाट', rate: 1400, km: 3.5, starts_at: tomorrow8 },
  })!;
  eq(t.title, 'नवीन काम: कापूस वेचणी');
  eq(t.body, 'रोज ₹1,400 · हिंगणघाट · ३.५ कि.मी. · उद्या, सकाळी ८ वाजता');
});

Deno.test('English driver booking', () => {
  const t = render({
    id: 2, kind: 'ride_booked', route: '/driver', lang: 'en', tokens: ['t'],
    params: { fare: 300, workers: 4, place: 'Bus stand', pickup_at: tomorrow8 },
  })!;
  eq(t.title, 'New booking · ₹300');
  eq(t.body.startsWith('4 workers · pickup Bus stand · '), true);
});

Deno.test('every alert kind has a title and body in every language', () => {
  for (const lang of ['mr', 'hi', 'en'] as const) {
    for (const key of Object.values(KEYS)) {
      const t = texts[lang] as Record<string, string>;
      eq(typeof t[`${key}Title`], 'string');
      eq(typeof t[`${key}Body`], 'string');
    }
  }
});

Deno.test('an unknown kind is not sent', () => {
  eq(render({ id: 3, kind: 'nope', route: '/', lang: 'hi', tokens: [], params: {} }), null);
});
