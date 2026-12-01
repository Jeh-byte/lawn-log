# Lawn Log

A phone app for keeping track of what's been put on your lawns and what they need next.

- Add several lawns (name, grass type, area in m²)
- Log each application: date, product, amount used, watered in, notes
- Products remember their label rate, NPK and re-apply interval, so the app suggests how much to spread for each lawn
- Optional stock count: the amount left goes down every time you log, with a "running low" warning
- "What it needs" list for each lawn: fertiliser, wetting agent, pre-emergent, grub & armyworm control and iron, timed for warm-season grass in Queensland, plus any weed sprays, tonics or gypsum you use
- Nitrogen applied per m² this year (granular products with NPK)
- Works offline. Backup and restore to a file.

## Install on Android (APK)

On the phone, open **https://github.com/Jeh-byte/lawn-log/releases/latest/download/lawn-log.apk**, tap the download, allow "Install unknown apps" for Chrome if asked, then Install. Install newer APKs over the top to keep the log. Uninstalling deletes the log, so save a backup first.

## How the APK is built

Same pipeline as Car Service Log: every push to `main` runs `.github/workflows/android.yml` (Capacitor wrap via `scripts/android-prepare.sh`, Gradle build, signing, emulator smoke test via `scripts/android-smoke.sh`, then a GitHub release). Signing uses the key in `C:\Users\jacqu\peptide-log-signing\` through the repo secrets `ANDROID_KEYSTORE_B64` and `ANDROID_KEYSTORE_PASSWORD`.

Bump `CACHE` in `sw.js` on every change.
