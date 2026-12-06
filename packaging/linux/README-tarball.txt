dastv @VERSION@ - Linux x86_64 (tar.gz)
=======================================

dastv provides no content: add your own M3U playlist.

This archive uses the libmpv of your system. It needs libmpv 2
(libmpv.so.2) and libsecret:

  Ubuntu 24.04+ / Debian 13+   sudo apt install libmpv2 libsecret-1-0
  Fedora                       sudo dnf install mpv-libs libsecret

On Ubuntu 22.04, or without libmpv 2, use the AppImage instead.
On Fedora, ffmpeg-free cannot decode HEVC. For these streams, install the
full FFmpeg from RPM Fusion: sudo dnf swap ffmpeg-free ffmpeg --allowerasing

Run: ./dastv

Licence: MIT (LICENSE). Third-party notices: THIRD_PARTY_NOTICES.txt.

--------------------------------------------------------------------------

dastv ne fournit aucun contenu : ajoutez votre propre playlist M3U.

Cette archive utilise la libmpv du système. Il faut libmpv 2
(libmpv.so.2) et libsecret (commandes ci-dessus). Sur Ubuntu 22.04, ou
sans libmpv 2, prenez l'AppImage. Sur Fedora, ffmpeg-free ne lit pas le
HEVC : remplacez-le par le FFmpeg de RPM Fusion (commande ci-dessus).

Lancer : ./dastv
