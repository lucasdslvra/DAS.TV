# 0026 — Guide par défaut (repli, sur accord)

**Statut** : accepté (06/12/2026)

**Contexte** : beaucoup de playlists M3U n'ont pas de guide (`url-tvg` absent, pas de champ « Guide des programmes »). L'EPG public prévu par la spec attend T08, mis de côté. L'utilisateur a demandé un guide proposé par défaut : le XMLTV public d'epgshare01 (`epg_ripper_ALL_SOURCES1.xml.gz`, environ 200 Mo compressés, 1,8 Go décompressés, mis à jour chaque jour, plusieurs pays), mis à jour une fois par jour en arrière-plan, sans remplir le stockage de l'appareil.

**Décision**

- **Exception aux règles** de CLAUDE.md, validée le 06/12/2026 : le guide par défaut est le seul appel réseau hors fournisseur et GitHub. L'URL epgshare01 figure dans le code comme valeur proposée (`defaultGuideUrl`). Les tests et fixtures gardent des noms fictifs.
- **Accord** : rien n'est téléchargé sans « Activer ». La question est posée une seule fois, après l'ajout d'une source (« Ajouter le guide par défaut ? »). L'écran Guide vide propose aussi « Activer le guide par défaut ». Réglages › Contenu › « Guide des programmes » ouvre l'interrupteur, l'adresse (modifiable, vide = adresse proposée), « Autoriser les données mobiles » (téléphone) et « Mettre à jour maintenant » avec l'état de la dernière mise à jour.
- **Rangement** : un seul guide par défaut, `source_id` NULL dans `epg_channels` (prévu par le schéma v4, sans migration). L'état (accord, adresse, données mobiles, proposition faite, ETag, date, nombre de programmes, échec, chaînes nouvelles) est une valeur JSON `default_guide` de la table `settings`. Le pays de l'appareil est rangé sous `epg_country`.
- **Rapprochement (RG3 étendu)** : `matchChannelsToGuideSql` cherche d'abord dans le guide de la source (tvg-id, puis nom), puis dans le guide par défaut (tvg-id, puis nom). Entre chaînes de même nom, celle dont le tvg-id finit par le pays de l'appareil (`.fr`) passe en premier, puis la première du guide. Cette préférence vaut aussi pour le guide d'une source.
- **Import** (`runDefaultGuideImport`) : seules comptent les chaînes sans correspondance dans le guide de leur source. Le fichier est lu en flux (gzip, isolate, fenêtre RG5) dans des tables temporaires au nom propre à chaque import (la connexion est partagée), sans verrouiller la base pendant les minutes de lecture. Une courte transaction remplace ensuite l'ancien guide par défaut, rapproche toutes les chaînes et retire les chaînes du guide qu'aucune chaîne n'a retenues (homonymes d'autres pays) avec leurs programmes.
- **Isolate** : la lecture part dans l'isolate de la base par une méthode à part (`_readDefaultGuide`) qui ne reçoit que des valeurs transférables (chemin, `SendPort`). Une fonction envoyée à un isolate emporte tout son contexte : si elle voit l'écouteur de progression de l'interface (contrôleur Riverpod), l'envoi échoue, ce qui donnait « Échec : enregistrement impossible » à 50 %.
- **Mise à jour quotidienne, app ouverte** (`DefaultGuideController`) : au démarrage, après les rafraîchissements de sources, puis toutes les heures, si la dernière mise à jour réussie a 24 h ou plus. Une seule à la fois : la place est prise dès la demande, avant toute attente, et les demandes simultanées (démarrage, « Activer », nouvelle source) attendent la même mise à jour. Le téléchargement envoie l'ETag précédent (`If-None-Match`) : un 304 évite de retélécharger. Une nouvelle source ou une nouvelle adresse force la relecture sans ETag. La requête part sans le User-Agent ni le Referer des réglages, avec le User-Agent générique `dastv/<version>`.
- **Wi-Fi** : sur Android et iOS, la mise à jour automatique attend le Wi-Fi ou un réseau filaire (`connectivity_plus`), sauf si les données mobiles sont autorisées. « Mettre à jour maintenant » passe outre. Sur PC, aucune restriction.
- **Stockage** : rien ne s'empile. Le fichier téléchargé est supprimé après lecture, en cas de succès, d'échec ou d'annulation. Au démarrage, les fichiers `dastv-guide-*` restés après un arrêt brutal sont supprimés. Après chaque import de guide (source ou défaut) et après un retrait, un `VACUUM` rend la place à l'appareil quand plus d'un quart de la base est libre (au moins 8 Mo). Éteindre le guide par défaut efface aussitôt ses chaînes et ses programmes.
- **Sources** : « Guide : par défaut » (PC) pour une source sans guide propre dont des chaînes suivent le guide par défaut.

**Conséquences**

- Chaque mise à jour envoie l'adresse IP de l'appareil à epgshare01. C'est dit dans la question et dans Réglages.
- La mise à jour n'a lieu que l'app ouverte : pas de tâche système quand l'app est fermée.
- Mesure sur PC (06/12/2026) : 1 min 33 s pour lire le fichier de 1,8 Go sur 2 000 chaînes ; base finale de 500 Ko. Le téléphone reste à mesurer.
- Une source rafraîchie qui apporte de nouvelles chaînes attend la mise à jour quotidienne suivante pour leurs programmes par défaut. Seul l'ajout d'une source force une relecture.
- Si T08 reprend, son EPG public prendra la place du guide par défaut (même `source_id` NULL, même repli).
