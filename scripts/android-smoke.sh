#!/usr/bin/env bash
# Smoke test on a running emulator: install, launch, open the Add lawn form, check Back closes
# the form before it closes the app, and look for JavaScript errors.
# Usage: scripts/android-smoke.sh <apk> <outdir>
set -euo pipefail
APK="$1"; OUT="$2"; PKG=io.github.jehbyte.lawnlog
mkdir -p "$OUT"
fail() { echo "SMOKE FAIL: $*"; adb logcat -d > "$OUT/logcat.txt" || true; exit 1; }
shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
focused() { adb shell dumpsys window | grep -E 'mCurrentFocus|mFocusedApp' | grep -q "$PKG"; }

adb install -r "$APK"
adb shell dumpsys package "$PKG" | grep -E 'versionCode|versionName'
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null
sleep 20
shot 1-launch
adb shell pidof "$PKG" >/dev/null || fail "app is not running after launch"
focused || fail "app is not in the foreground after launch"

# WebView content isn't in the UI dump without an accessibility service, so tap "+ Add lawn" by
# position: top-right of the page header. A few heights cover status-bar insets; extra taps
# land on the header and do nothing.
adb shell uiautomator dump /sdcard/ui.xml >/dev/null
adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null
b=$(grep -oE 'class="android.webkit.WebView"[^>]*bounds="\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]"' "$OUT/ui.xml" | head -1 | grep -oE '[0-9]+' | tail -4 | tr '\n' ' ')
[ -n "$b" ] || fail "no WebView on screen"
read -r x1 y1 x2 y2 <<<"$b"
dpi=$(adb shell wm density | grep -oE '[0-9]+' | tail -1)
dp() { echo $(( $1 * dpi / 160 )); }
for y in 40 64 88; do adb shell input tap $(( x2 - $(dp 60) )) $(( y1 + $(dp $y) )); sleep 1; done
sleep 2
shot 2-add-lawn-form

# Back (twice: the first may only hide the keyboard) must close the form, not the app.
adb shell input keyevent KEYCODE_BACK; sleep 2
focused || fail "Back closed the app instead of the Add lawn form"
adb shell input keyevent KEYCODE_BACK; sleep 2
shot 3-after-back
adb shell input keyevent KEYCODE_BACK; sleep 3
adb shell input keyevent KEYCODE_BACK; sleep 3
focused && fail "Back from the main screen should leave the app"

adb logcat -d > "$OUT/logcat.txt"
# Errors from the app's own page (Capacitor's startup chatter has no file URL).
if grep -E 'E Capacitor/Console: File: https://localhost/' "$OUT/logcat.txt"; then fail "JavaScript errors in logcat"; fi
echo "SMOKE PASS"
