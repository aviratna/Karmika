# App signing key (so new versions install as updates)

Android installs a new version over the old one only if both carry the same
signing key. GitHub's build machines are new every time, so without a fixed key
each test app had a different one, and phones said "App not installed".

The fixed key is kept only in two GitHub secrets (never in this public repository):

| Secret | What it is |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | the key file, written as text |
| `ANDROID_KEYSTORE_PASSWORD` | its password |

Add them at Repository → Settings → Secrets and variables → Actions → New repository secret.
The App build (`.github/workflows/app.yml`) uses them when they are present, and
falls back to a throw-away key when they are not.

**Keep a private copy of the key file you were given.** GitHub never shows a secret
again. If the key is lost, every phone must uninstall the app once more.

For the Play Store (Phase 1 step 11) this key can be the "upload key"; with Play App
Signing, Google keeps the final signing key, and a lost upload key can be reset.
