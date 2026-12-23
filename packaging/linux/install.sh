#!/bin/sh
# Installe DAStv pour l'utilisateur courant, sans droits administrateur, et
# crée son raccourci dans le menu des applications (ADR 0022).
#
#   ./install.sh               installe, ou met à jour une version installée
#   ./install.sh --uninstall   retire l'app et le raccourci
#
# Livré dans le tar.gz, à côté de l'app. sh POSIX : ni bash ni zsh requis.
set -eu

app_id=io.github.lucasdslvra.dastv

case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in
  fr*) french=true ;;
  *) french=false ;;
esac

# say <français> <anglais>
say() {
  if $french; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi
}

fail() {
  say "Erreur : $1" "Error: $2" >&2
  exit 1
}

refresh_menu() {
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$applications" >/dev/null 2>&1 || true
  fi
}

# Un dossier qui ne contient pas l'app n'est jamais supprimé.
is_app() {
  [ -f "$1/dastv" ] && [ -d "$1/data" ] && [ -d "$1/lib" ]
}

# Interrompu entre les deux échanges : l'ancienne version reprend sa place.
cleanup() {
  if [ -d "$staging/old" ] && [ ! -e "$target" ]; then
    mv "$staging/old" "$target" || return
  fi
  rm -rf "$staging"
}

if [ "$(id -u)" -eq 0 ]; then
  fail "lancez ce script sans sudo, avec votre compte habituel." \
    "run this script without sudo, from your own account."
fi

[ -n "${HOME:-}" ] || fail "HOME n'est pas défini." "HOME is not set."
target=$HOME/.local/opt/dastv
applications=${XDG_DATA_HOME:-$HOME/.local/share}/applications
shortcut=$applications/$app_id.desktop

case "${1:-}" in
  '') ;;
  --uninstall)
    if is_app "$target"; then rm -rf "$target"; fi
    rm -f "$shortcut"
    refresh_menu
    say "DAStv est désinstallé. Vos sources et vos réglages sont conservés." \
      "DAStv is uninstalled. Your sources and settings are kept."
    exit 0
    ;;
  *)
    say "Usage : ./install.sh [--uninstall]" "Usage: ./install.sh [--uninstall]" >&2
    exit 2
    ;;
esac

# Ces caractères ont un sens particulier dans la clé Exec d'un raccourci.
case "$target" in
  *[\"\`\$\\%]*)
    fail "le chemin $target contient un caractère non pris en charge." \
      "the path $target contains an unsupported character."
    ;;
esac

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
if ! { is_app "$here" && [ -f "$here/dastv.desktop" ] && [ -f "$here/dastv.png" ]; }; then
  fail "fichiers de l'app introuvables : extrayez toute l'archive, puis relancez install.sh depuis son dossier." \
    "app files not found: extract the whole archive, then run install.sh from its folder."
fi

# Copie complète à côté, puis échange : une copie interrompue ne casse pas la
# version déjà installée. Rien à copier si l'archive est déjà à sa place.
if [ "$here" != "$(CDPATH='' cd -- "$target" 2>/dev/null && pwd -P)" ]; then
  mkdir -p "$HOME/.local/opt"
  staging=$(mktemp -d "$HOME/.local/opt/.dastv.XXXXXX")
  trap cleanup EXIT
  trap 'exit 1' HUP INT TERM
  mkdir "$staging/new"
  for file in dastv data lib dastv.desktop dastv.png install.sh \
    README.txt LICENSE THIRD_PARTY_NOTICES.txt; do
    if [ -e "$here/$file" ]; then cp -R "$here/$file" "$staging/new/"; fi
  done
  chmod 755 "$staging/new/dastv"

  if is_app "$target"; then
    mv "$target" "$staging/old"
  elif [ -e "$target" ] || [ -L "$target" ]; then
    backup=$target.backup-$(date +%Y%m%d-%H%M%S)
    mv "$target" "$backup"
    say "Ancien dossier conservé : $backup" "Previous folder kept: $backup"
  fi
  if ! mv "$staging/new" "$target"; then
    fail "installation impossible dans $target." "cannot install into $target."
  fi
  cleanup
  trap - EXIT HUP INT TERM
fi

# Chemins absolus : le menu ne dépend ni du PATH ni du cache d'icônes.
mkdir -p "$applications"
{
  grep -v -e '^Exec=' -e '^Icon=' -e '^X-AppImage-' "$target/dastv.desktop"
  printf 'Exec="%s"\nIcon=%s\n' "$target/dastv" "$target/dastv.png"
} >"$shortcut"
refresh_menu

say "DAStv est installé dans $target." "DAStv is installed in $target."
say "Lancez-le depuis le menu des applications. S'il n'y apparaît pas, ou sans son logo, fermez votre session et rouvrez-la." \
  "Start it from the applications menu. If it is missing, or shown without its logo, log out and back in."

# Bibliothèques du système que l'archive n'embarque pas. libjvm.so est à part :
# libdartjni.so, tirée par une dépendance Android, ne sert pas sous Linux.
if command -v ldd >/dev/null 2>&1; then
  missing=$(LC_ALL=C ldd "$target/dastv" "$target"/lib/*.so 2>/dev/null |
    sed -n 's/^[[:space:]]*\([^ ]*\) => not found.*/\1/p' | sort -u |
    while read -r library; do
      [ "$library" = libjvm.so ] || [ -e "$target/lib/$library" ] || printf ' %s' "$library"
    done)
  if [ -n "$missing" ]; then
    echo
    say "Attention, il manque des bibliothèques pour lancer DAStv :$missing" \
      "Warning, DAStv cannot start without these libraries:$missing"
    if command -v dnf >/dev/null 2>&1; then
      echo "  sudo dnf install mpv-libs libsecret"
    elif command -v apt >/dev/null 2>&1; then
      echo "  sudo apt install libmpv2 libsecret-1-0"
    else
      say "Voir README.txt." "See README.txt."
    fi
  fi
fi
