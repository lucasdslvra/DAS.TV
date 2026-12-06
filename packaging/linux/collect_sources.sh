#!/usr/bin/env bash
# Rassemble les paquets sources Ubuntu des bibliothèques embarquées dans
# l'AppImage (GPL-2.0 de mpv et FFmpeg : sources jointes à chaque release,
# ADR 0010, ADR 0022). À lancer sur la machine qui a construit l'AppImage,
# pour retrouver les mêmes versions.
#
# Usage : packaging/linux/collect_sources.sh <version> <bundled-libraries.txt> <dossier de sortie>
# Produit : dastv-<version>-linux-sources.tar.gz
set -euo pipefail

version=${1:?usage: collect_sources.sh <version> <bundled-libraries.txt> <dossier de sortie>}
libraries=$(realpath "${2:?liste manquante}")
out=$(realpath -m "${3:?dossier de sortie manquant}")
name=dastv-$version-linux-sources
work=${RUNNER_TEMP:-/tmp}/$name

# Dépôts de sources : mêmes miroirs Ubuntu que les dépôts binaires. Seul
# /etc/apt/sources.list est lu : sources.list.d contient, sur les runners
# GitHub, des dépôts tiers sans paquets sources.
deb_lines=$(grep '^deb ' /etc/apt/sources.list || true)
[ -n "$deb_lines" ] || { echo "Aucun dépôt dans /etc/apt/sources.list" >&2; exit 1; }
# shellcheck disable=SC2001 # une substitution par ligne
sed 's/^deb /deb-src /' <<<"$deb_lines" |
  sudo tee /etc/apt/sources.list.d/dastv-deb-src.list >/dev/null
sudo apt-get update -qq

rm -rf "$work"
mkdir -p "$work" "$out"
cp "$libraries" "$work/bundled-libraries.txt"

# Le dépôt ne garde que la dernière version d'un paquet. Si l'image du
# runner a une version plus ancienne, la chercher sur Launchpad, qui garde
# toutes les versions publiées ; empreintes vérifiées d'après le .dsc.
from_launchpad() {
  local source=$1 version=${2#*:} base dsc
  base=https://launchpad.net/ubuntu/+archive/primary/+sourcefiles/$source/$version
  dsc=${source}_$version.dsc
  curl -sSfL -o "$dsc" "$base/$dsc"
  sed -n '/^Checksums-Sha256:/,/^[^ ]/{/^ /p}' "$dsc" | while read -r sha256 _ file; do
    curl -sSfL -o "$file" "$base/$file"
    echo "$sha256  $file" | sha256sum -c --quiet -
  done
}

grep -v '^#' "$libraries" | cut -f4,5 | sort -u | while IFS=$'\t' read -r source source_version; do
  echo "Sources : $source $source_version"
  if ! (
    cd "$work"
    apt-get source --download-only -qq "$source=$source_version" 2>/dev/null ||
      from_launchpad "$source" "$source_version"
  ); then
    # Typiquement un paquet venu d'un dépôt tiers (PPA) : l'AppImage ne doit
    # embarquer que des bibliothèques d'Ubuntu, dont les sources existent.
    echo "::error::Sources introuvables pour $source $source_version, ni dans le dépôt Ubuntu ni sur Launchpad"
    exit 1
  fi
done

cat >"$work/README.txt" <<EOF
Sources of the libraries bundled in the dastv $version AppImage
================================================================

The AppImage copies libmpv, FFmpeg and their dependencies from Ubuntu
22.04. This archive holds the Ubuntu source packages (.dsc, upstream
tarball, Debian changes) of the exact versions bundled, listed in
bundled-libraries.txt. Unpack one with: dpkg-source -x <package>.dsc

The source code of dastv itself is at
https://github.com/lucasdslvra/DAS.TV/tree/v$version
EOF

tar -C "$(dirname "$work")" -czf "$out/$name.tar.gz" "$name"
