#!/usr/bin/env bash
# $ORIGIN est écrit tel quel dans les RUNPATH : pas d'expansion voulue.
# shellcheck disable=SC2016
# Construit l'AppImage de dastv à partir du build Flutter Linux (T05,
# ADR 0022). À lancer sur Ubuntu 22.04 : l'AppImage tourne sur toute
# distribution dont la glibc est au moins celle de la machine de build.
#
# Embarque libmpv, FFmpeg et leurs dépendances depuis Ubuntu (compilés en
# GPL : ADR 0010). Les bibliothèques de packaging/linux/excludelist et celles
# dont GTK 3 dépend restent celles du système, sauf celles de
# packaging/linux/includelist. Chaque bibliothèque embarquée
# trouve les autres par son RUNPATH ($ORIGIN), sans LD_LIBRARY_PATH, qui
# fuirait vers les programmes lancés par l'app (navigateur).
#
# Prérequis : flutter build linux --release, patchelf, et les dépendances de
# build (libmpv-dev, libsecret-1-dev, libgtk-3-dev).
#
# Usage : packaging/linux/build_appimage.sh <version> <notices.txt> <dossier de sortie>
# Produit : dastv-<version>-linux-x86_64.AppImage et
#           dastv-<version>-linux-bundled-libraries.txt (pour collect_sources.sh).
set -euo pipefail

version=${1:?usage: build_appimage.sh <version> <notices.txt> <dossier de sortie>}
notices=$(realpath "${2:?notices manquant}")
out=$(realpath -m "${3:?dossier de sortie manquant}")

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
root=$(cd "$here/../.." && pwd)
bundle=$root/build/linux/x64/release/bundle
work=${RUNNER_TEMP:-/tmp}/dastv-appimage
appdir=$work/AppDir
tools=$work/tools

# Outils épinglés, empreintes vérifiées (digests des GitHub Releases).
appimagetool_url=https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage
appimagetool_sha256=ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
runtime_url=https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64
runtime_sha256=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d

[ -x "$bundle/dastv" ] || { echo "Build Flutter introuvable : $bundle" >&2; exit 1; }
command -v patchelf >/dev/null || { echo "patchelf manquant" >&2; exit 1; }

rm -rf "$work"
mkdir -p "$appdir/usr/bin" "$appdir/usr/lib" "$appdir/usr/share/doc/dastv" "$tools" "$out"

# 1. L'app Flutter telle quelle : l'exécutable cherche data/ et lib/ à côté
#    de lui.
cp -a "$bundle/." "$appdir/usr/bin/"

# 2. Bibliothèques à ne pas embarquer : la liste d'exclusion, plus tout ce
#    que GTK 3 tire (il vient du système, avec ses dépendances).
declare -A skip=()
while read -r lib; do
  [ -n "$lib" ] && skip[$lib]=1
done < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' "$here/excludelist")

gtk=$(ldconfig -p | awk '$1 == "libgtk-3.so.0" { print $NF; exit }')
[ -n "$gtk" ] || { echo "libgtk-3.so.0 introuvable" >&2; exit 1; }
skip[libgtk-3.so.0]=1
while read -r lib; do
  skip[$lib]=1
done < <(ldd "$gtk" | awk '$2 == "=>" { print $1 }')
# Sauf celles dont le soname change selon la distribution (includelist).
while read -r lib; do
  [ -n "$lib" ] && unset "skip[$lib]"
done < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' "$here/includelist")

# 3. Dépendances de l'exécutable et des greffons, hors Flutter et hors
#    bibliothèques du système. ldd liste aussi les dépendances indirectes.
declare -A bundled=()
elfs=("$appdir/usr/bin/dastv")
for lib in "$appdir"/usr/bin/lib/*.so; do
  case $(basename "$lib") in
    libapp.so) ;; # instantané Dart AOT, sans dépendance
    *) elfs+=("$lib") ;;
  esac
done
for elf in "${elfs[@]}"; do
  while read -r soname arrow path _; do
    [ "$arrow" = "=>" ] || continue
    if [ "$path" = "not" ]; then
      echo "Dépendance introuvable : $soname (de $elf)" >&2
      exit 1
    fi
    [ -n "${skip[$soname]:-}" ] && continue
    [ -e "$appdir/usr/bin/lib/$soname" ] && continue
    bundled[$soname]=$path
  done < <(ldd "$elf")
done

for soname in "${!bundled[@]}"; do
  cp -L "${bundled[$soname]}" "$appdir/usr/lib/$soname"
  chmod 644 "$appdir/usr/lib/$soname"
  patchelf --set-rpath '$ORIGIN' "$appdir/usr/lib/$soname"
done

# Greffons qui dépendent d'une bibliothèque embarquée : leur RUNPATH pointe
# aussi vers usr/lib. Le moteur Flutter et libapp.so ne sont pas touchés.
for lib in "${elfs[@]:1}"; do
  case $(basename "$lib") in libflutter_linux_gtk.so) continue ;; esac
  needs_bundled=false
  while read -r soname; do
    [ -n "${bundled[$soname]:-}" ] && needs_bundled=true
  done < <(patchelf --print-needed "$lib")
  if $needs_bundled; then
    patchelf --set-rpath '$ORIGIN:$ORIGIN/../../lib' "$lib"
  fi
done
patchelf --set-rpath '$ORIGIN/lib:$ORIGIN/../lib' "$appdir/usr/bin/dastv"

libmpv=$(find "$appdir/usr/lib" -name 'libmpv.so.*' -printf '%f\n' | head -n 1)
[ -n "$libmpv" ] || { echo "libmpv n'a pas été embarquée" >&2; exit 1; }

# 4. Lanceur. media_kit charge libmpv par son nom (dlopen) : sans chemin
#    explicite, il pourrait prendre celle du système (ADR 0022).
cat >"$appdir/AppRun" <<EOF
#!/bin/sh
here="\$(dirname "\$(readlink -f "\$0")")"
export LIBMPV_LIBRARY_PATH="\$here/usr/lib/$libmpv"
exec "\$here/usr/bin/dastv" "\$@"
EOF
chmod 755 "$appdir/AppRun"

sed "s/@VERSION@/$version/" "$here/dastv.desktop" >"$appdir/dastv.desktop"
cp "$here/dastv.png" "$appdir/dastv.png"
ln -s dastv.png "$appdir/.DirIcon"

# 5. Licences et liste des bibliothèques embarquées, avec leur paquet Ubuntu
#    (sources : collect_sources.sh).
cp "$notices" "$appdir/usr/share/doc/dastv/THIRD_PARTY_NOTICES.txt"
cp "$root/LICENSE" "$appdir/usr/share/doc/dastv/LICENSE"
if ! grep -q 'Version 2, June 1991' "$notices"; then
  echo "Le texte GPL-2.0 manque dans les mentions" >&2
  exit 1
fi

libraries=$appdir/usr/share/doc/dastv/bundled-libraries.txt
{
  echo "# Bibliothèques embarquées dans l'AppImage dastv $version, copiées d'Ubuntu."
  echo "# soname<TAB>paquet binaire<TAB>version<TAB>paquet source<TAB>version source"
  for soname in $(printf '%s\n' "${!bundled[@]}" | sort); do
    real=$(readlink -f "${bundled[$soname]}")
    package=$(dpkg -S "$real" 2>/dev/null || dpkg -S "${real#/usr}" 2>/dev/null || true)
    package=${package%%:*}
    [ -n "$package" ] || { echo "Paquet introuvable pour $real" >&2; exit 1; }
    dpkg-query -W -f="$soname\t\${binary:Package}\t\${Version}\t\${source:Package}\t\${source:Version}\n" "$package"
  done
} >"$libraries"
cp "$libraries" "$out/dastv-$version-linux-bundled-libraries.txt"

# 6. Relevé de licence sur la libmpv et le FFmpeg embarqués (ADR 0010).
"$root/packaging/check_native_licenses.sh" gpl "AppImage" \
  "$appdir/usr/lib/$libmpv" "$appdir"/usr/lib/libav*.so.*

# 7. Image.
fetch() {
  curl -sSfL -o "$2" "$1"
  echo "$3  $2" | sha256sum -c -
}
fetch "$appimagetool_url" "$tools/appimagetool" "$appimagetool_sha256"
fetch "$runtime_url" "$tools/runtime" "$runtime_sha256"
chmod 755 "$tools/appimagetool"

ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$tools/appimagetool" --no-appstream \
  --runtime-file "$tools/runtime" \
  "$appdir" "$out/dastv-$version-linux-x86_64.AppImage"
