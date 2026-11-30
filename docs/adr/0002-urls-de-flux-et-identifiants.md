# 0002 — URL de flux, identifiants et clé stable

**Statut** : accepté (30/11/2026)

**Contexte** : la clé stable d'une chaîne est « source + URL de flux » (RG2). Les URL M3U des fournisseurs contiennent presque toujours l'identifiant et le mot de passe (URL de playlist et URL de chaque flux), sous une forme qu'on ne peut pas séparer de façon fiable. RG6 et CLAUDE.md interdisent les identifiants Xtream en clair dans SQLite.

**Décision**

- **M3U** : l'URL de la playlist et les URL de flux sont stockées telles quelles dans la base SQLite locale. Elles ne quittent jamais l'appareil, sauf vers le fournisseur.
- **Xtream** : l'identifiant et le mot de passe restent dans le coffre (RG6). Les URL de flux sont stockées sans identifiants (`/live/{stream_id}.{ext}`, `/movie/{id}.{ext}`, `/series/{id}.{ext}`) et reconstruites au moment de la lecture.
- **Clé stable** : source + URL telle que stockée. Pour Xtream, elle ne change donc pas si le mot de passe change.
- **Journaux** : aucune URL complète n'est jamais journalisée, ni dans une exception ni dans un message d'erreur, qu'elle vienne d'une source M3U ou Xtream. Le masqueur réduit toute URL à `schema://hôte:port/…`.

**Conséquences** : si un fournisseur M3U change le mot de passe inclus dans ses URL, les favoris, l'historique et la progression de cette source sont perdus. On l'accepte. Une sauvegarde de la base contient les URL M3U avec identifiants : la base reste dans le dossier privé de l'app.
