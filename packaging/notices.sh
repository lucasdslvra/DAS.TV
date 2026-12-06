#!/usr/bin/env bash
# Écrit THIRD_PARTY_NOTICES.txt : l'en-tête (sources exactes des binaires
# libmpv), puis tous les textes de licence de assets/licenses/ et la licence
# d'Inter (T05, ADR 0010, ADR 0022).
#
# Usage : packaging/notices.sh <fichier de sortie>
set -euo pipefail

out=${1:?usage: notices.sh <fichier de sortie>}
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

{
  cat "$root/packaging/third_party_notices_header.txt"
  for text in "$root"/assets/licenses/*.txt "$root/assets/fonts/OFL.txt"; do
    printf '\n\n========================================================================\n'
    printf '%s\n' "$(basename "$text")"
    printf '========================================================================\n\n'
    cat "$text"
  done
} >"$out"
