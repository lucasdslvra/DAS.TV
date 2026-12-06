#!/usr/bin/env bash
# Relevé de licence de l'ADR 0010, sur les binaires libmpv et FFmpeg d'une
# release : mpv et FFmpeg inscrivent en clair leurs options de compilation
# et leur licence.
#
# Usage : packaging/check_native_licenses.sh <lgpl|gpl> <nom> <binaire>...
#   lgpl : Android, iOS, Windows. Échoue sans « -Dgpl=false » ni licence
#          LGPL, ou à la moindre trace de GPL ou de nonfree.
#   gpl  : AppImage (libmpv d'Ubuntu, GPL attendue). Échoue seulement à la
#          moindre trace de nonfree, qui interdirait toute redistribution.
#
# Écrit le relevé dans le résumé du job GitHub quand il y en a un.
set -euo pipefail

mode=${1:?usage: check_native_licenses.sh <lgpl|gpl> <nom> <binaire>...}
name=${2:?nom manquant}
shift 2
[ $# -gt 0 ] || { echo "::error::$name : aucun binaire à relever"; exit 1; }

found=$(strings -n 8 "$@" |
  grep -E -o 'license: [A-Za-z0-9 .-]+|-Dgpl=(true|false)|--(enable|disable)-(gpl|nonfree|version3)' |
  sort | uniq -c || true)

fail() {
  echo "::error::$name : $1"
  exit 1
}

case $mode in
  lgpl)
    grep -q -- '-Dgpl=false' <<<"$found" || fail 'mpv sans -Dgpl=false'
    grep -q 'license: LGPL' <<<"$found" || fail 'aucune licence LGPL relevée dans FFmpeg'
    if grep -E -q -- '-Dgpl=true|--enable-gpl|--enable-nonfree|license: (GPL|nonfree)' <<<"$found"; then
      fail 'option ou licence GPL ou nonfree relevée'
    fi
    ;;
  gpl)
    grep -q 'license: ' <<<"$found" || fail 'aucune licence FFmpeg relevée'
    if grep -E -q -- '--enable-nonfree|license: nonfree' <<<"$found"; then
      fail 'FFmpeg nonfree : non redistribuable'
    fi
    ;;
  *) fail "mode inconnu : $mode" ;;
esac

report="### Licences natives : $name ($mode)

\`\`\`
$found
\`\`\`
"
echo "$report"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  echo "$report" >>"$GITHUB_STEP_SUMMARY"
fi
