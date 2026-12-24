"""Copies the alert texts (keys starting with "push", and the day and time
words) from the app's translation files into the send-push function.
Run after changing those texts:  python3 supabase/tools/make_push_texts.py
An app check fails if the copy is out of date."""
import json, pathlib
root = pathlib.Path(__file__).resolve().parents[2]
keep = ('localDigits', 'dayToday', 'dayTomorrow', 'dayAfter', 'timeMorning', 'timeAfternoon', 'timeEvening', 'whenAt')
out = {}
for lang in ('mr', 'hi', 'en'):
    arb = json.loads((root / f'app/lib/l10n/app_{lang}.arb').read_text())
    out[lang] = {k: v for k, v in arb.items() if not k.startswith('@') and (k.startswith('push') or k in keep)}
path = root / 'supabase/functions/send-push/texts.json'
path.write_text(json.dumps(out, ensure_ascii=False, indent=2, sort_keys=True) + '\n')
print('wrote', path.relative_to(root), len(out['en']), 'texts')
