// Kaam Mitra · sends phone alerts (push notifications) with Firebase.
//
// The database puts alerts in an outbox (table notifications) and wakes
// this function. It takes what is due (public.push_take: quiet hours are
// handled there), writes each alert in the person's language with the
// texts in texts.json (copied from the app's translation files by
// supabase/tools/make_push_texts.py) and sends it with Firebase Cloud
// Messaging. Tokens Firebase no longer knows are removed.
//
// Needs the secret FIREBASE_SERVICE_ACCOUNT (Supabase → Edge Functions →
// Secrets): the whole JSON file of a Firebase service account. Calling
// this function only sends alerts that are already due, so it needs no
// login; nothing is returned but counts.
import { createClient } from 'npm:@supabase/supabase-js@2';
import { type Alert, render } from './render.ts';

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

// ---- Firebase -------------------------------------------------------

type ServiceAccount = { project_id: string; client_email: string; private_key: string };
let cached: { token: string; until: number } | null = null;

const b64url = (data: Uint8Array | string) =>
  btoa(typeof data === 'string' ? data : String.fromCharCode(...data))
    .replace(/=+$/, '').replace(/\+/g, '-').replace(/\//g, '_');

async function accessToken(sa: ServiceAccount): Promise<string> {
  if (cached && cached.until > Date.now() + 60_000) return cached.token;
  const now = Math.floor(Date.now() / 1000);
  const head = b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = b64url(JSON.stringify({
    iss: sa.client_email,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    iat: now,
    exp: now + 3600,
  }));
  const pem = sa.private_key.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '');
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey('pkcs8', der, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign']);
  const sig = new Uint8Array(await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(`${head}.${claims}`)));
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: `${head}.${claims}.${b64url(sig)}`,
    }),
  });
  if (!res.ok) throw new Error(`google token ${res.status}`);
  const got = await res.json();
  cached = { token: got.access_token, until: Date.now() + got.expires_in * 1000 };
  return cached.token;
}

/** Sends one message to one phone: 'ok', 'gone' (token no longer valid) or 'retry'. */
async function send(sa: ServiceAccount, token: string, a: Alert, text: { title: string; body: string }) {
  const res = await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${await accessToken(sa)}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      message: {
        token,
        notification: text,
        data: { route: a.route, kind: a.kind },
        android: { priority: 'high', notification: { sound: 'default' } },
      },
    }),
  });
  if (res.ok) return 'ok';
  const body = await res.text();
  if (res.status === 404 || body.includes('UNREGISTERED') || (res.status === 400 && body.includes('registration token'))) {
    return 'gone';
  }
  return 'retry';
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method' }, 405);
  const raw = Deno.env.get('FIREBASE_SERVICE_ACCOUNT');
  if (!raw) return json({ error: 'not_configured' }, 503);
  let sa: ServiceAccount;
  try {
    sa = JSON.parse(raw);
  } catch {
    return json({ error: 'bad_service_account' }, 503);
  }

  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
  let sent = 0;
  // A few rounds, so a big batch (new work for many workers) goes at once.
  for (let round = 0; round < 5; round++) {
    const { data, error } = await db.rpc('push_take', { p_limit: 100 });
    if (error) return json({ error: 'take_failed' }, 500);
    const alerts = (data ?? []) as Alert[];
    if (alerts.length === 0) break;
    const failed: number[] = [];
    const gone: string[] = [];
    await Promise.all(alerts.map(async (a) => {
      const text = render(a);
      if (!text || !a.tokens?.length) return;
      let retry = false;
      for (const token of a.tokens) {
        try {
          const r = await send(sa, token, a, text);
          if (r === 'gone') gone.push(token);
          else if (r === 'retry') retry = true;
          else sent++;
        } catch {
          retry = true;
        }
      }
      if (retry) failed.push(a.id);
    }));
    if (gone.length) await db.rpc('push_drop_tokens', { p_tokens: gone });
    if (failed.length) await db.rpc('push_failed', { p_ids: failed, p_error: 'firebase' });
    if (alerts.length < 100) break;
  }
  return json({ sent });
});
