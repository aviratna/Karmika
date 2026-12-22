// Kaam Mitra · speak-to-type with Sarvam AI.
//
// The app sends a short recording (form field "file") with the person's
// language ("lang": mr / hi / en) and what is being typed ("kind": work /
// village / text). This function checks the person is signed in and within
// today's limit, asks Sarvam AI for the words, and returns { text }.
//
// The Sarvam key lives only here, as the secret SARVAM_API_KEY (Supabase →
// Edge Functions → Secrets). Recordings and words are never stored or logged.
import { createClient } from 'npm:@supabase/supabase-js@2';

// SARVAM_URL is only set by the local test (to a stand-in server).
const SARVAM_URL = Deno.env.get('SARVAM_URL') ?? 'https://api.sarvam.ai/speech-to-text';
const LANGS: Record<string, string> = { mr: 'mr-IN', hi: 'hi-IN', en: 'en-IN' };
const MAX_BYTES = 1_000_000; // about a minute of compressed speech; the app sends ≤ 29 s
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return json({ error: 'method' }, 405);

  const sarvamKey = Deno.env.get('SARVAM_API_KEY');
  if (!sarvamKey) return json({ error: 'not_configured' }, 503);

  // Acts as the signed-in person: the database checks the login token.
  const db = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY') ?? Deno.env.get('SUPABASE_PUBLISHABLE_KEY')!,
    { global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } } },
  );
  const { data: allowed, error: turnError } = await db.rpc('speech_take_turn');
  if (turnError) return json({ error: turnError.code === 'KM002' ? 'blocked' : 'not_signed_in' }, 401);
  if (allowed !== true) return json({ error: 'limit' }, 429);

  let form: FormData;
  try {
    form = await req.formData();
  } catch {
    return json({ error: 'bad_request' }, 400);
  }
  const file = form.get('file');
  if (!(file instanceof File) || file.size === 0) return json({ error: 'no_audio' }, 400);
  if (file.size > MAX_BYTES) return json({ error: 'too_long' }, 413);
  const lang = String(form.get('lang') ?? 'mr');
  const kind = String(form.get('kind') ?? 'text');

  // Key terms help Sarvam hear local words right (at most 50, 64 letters each).
  const keyterms: string[] = [];
  if (kind === 'work') {
    const { data } = await db.from('work_types')
      .select('name_mr, name_hi, name_en, short_mr, short_hi, short_en').eq('active', true).order('sort');
    for (const w of data ?? []) {
      const r = w as Record<string, string>;
      for (const t of [r[`short_${lang}`], r[`name_${lang}`]]) {
        if (t && t.length <= 64 && !keyterms.includes(t)) keyterms.push(t);
      }
    }
  }

  const body = new FormData();
  body.append('file', file, file.name || 'speech.m4a');
  body.append('model', 'saaras:v4');
  body.append('mode', 'transcribe');
  body.append('language_code', LANGS[lang] ?? 'mr-IN');
  if (keyterms.length) body.append('keyterms', JSON.stringify(keyterms.slice(0, 50)));

  let res: Response;
  try {
    res = await fetch(SARVAM_URL, {
      method: 'POST',
      headers: { 'api-subscription-key': sarvamKey },
      body,
      signal: AbortSignal.timeout(20_000),
    });
  } catch {
    return json({ error: 'sarvam_unreachable' }, 502);
  }
  if (!res.ok) {
    // Status only: never the audio or the words.
    console.error('sarvam status', res.status);
    return json({ error: res.status === 429 ? 'busy' : 'failed' }, 502);
  }
  const out = await res.json() as { transcript?: string };
  return json({ text: (out.transcript ?? '').trim() });
});
