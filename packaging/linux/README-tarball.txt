DAStv @VERSION@ - Linux x86_64 (tar.gz)
=======================================

DAStv provides no content: add your own M3U playlist.

This archive uses the libmpv of your system. It needs libmpv 2
(libmpv.so.2) and libsecret:

  Ubuntu 24.04+ / Debian 13+   sudo apt install libmpv2 libsecret-1-0
  Fedora                       sudo dnf install mpv-libs libsecret

On Ubuntu 22.04, or without libmpv 2, use the AppImage instead.
On Fedora, ffmpeg-free cannot decode HEVC. For these streams, install the
full FFmpeg from RPM Fusion: sudo dnf swap ffmpeg-free ffmpeg --allowerasing

Install, with an entry in the applications menu (no sudo):

  ./install.sh               install, or update an installed version
  ./install.sh --uninstall   remove the app, keep your sources and settings

The app goes to ~/.local/opt/dastv: you can then delete this folder.
To run it without installing: ./dastv

Licence: MIT (LICENSE). Third-party notices: THIRD_PARTY_NOTICES.txt.

--------------------------------------------------------------------------

DAStv ne fournit aucun contenu : ajoutez votre propre playlist M3U.

Cette archive utilise la libmpv du système. Il faut libmpv 2
(libmpv.so.2) et libsecret (commandes ci-dessus). Sur Ubuntu 22.04, ou
sans libmpv 2, prenez l'AppImage. Sur Fedora, ffmpeg-free ne lit pas le
HEVC : remplacez-le par le FFmpeg de RPM Fusion (commande ci-dessus).

Installer, avec un raccourci dans le menu des applications (sans sudo) :

  ./install.sh               installe, ou met à jour une version installée
  ./install.sh --uninstall   retire l'app, garde vos sources et réglages

L'app va dans ~/.local/opt/dastv : vous pouvez ensuite supprimer ce
dossier. Pour la lancer sans l'installer : ./dastv
