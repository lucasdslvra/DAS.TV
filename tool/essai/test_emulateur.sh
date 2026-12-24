#!/usr/bin/env bash
# Lance l'essai TV sur l'émulateur ouvert et photographie l'écran à chaque
# « CAPTURE » du test (T12). La vidéo d'ExoPlayer est hors de Flutter : seul
# `adb screencap` la voit.
#
# Usage : tool/essai/test_emulateur.sh <dossier des captures>
set -euo pipefail

shots=${1:?usage: test_emulateur.sh <dossier>}
mkdir -p "$shots" build/essai-flux
tool/essai/flux_de_test.sh build/essai-flux
python3 -m http.server 8000 --directory build/essai-flux >/dev/null 2>&1 &
server=$!
adb logcat -c
adb logcat -s flutter MediaCodec ExoPlayerImplInternal AndroidRuntime >"$shots/logcat.txt" &
logcat=$!
trap 'kill $server $logcat 2>/dev/null || true' EXIT

(
  adb logcat -s flutter | while read -r line; do
    case $line in
      *'CAPTURE '*)
        name=${line##*CAPTURE }
        sleep 2
        adb exec-out screencap -p >"$shots/${name//[^a-z]/}.png"
        ;;
    esac
  done
) &
export DASTV_ESSAI=true
flutter test integration_test/tv_trial_test.dart -d emulator-5554 \
  --dart-define=DASTV_ESSAI=true
