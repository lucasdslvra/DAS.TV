# 0005 — Rapports de plantage locaux

**Statut** : accepté (30/11/2026)

**Contexte** : les maquettes Réglages ont un interrupteur « Rapports de plantage », que la spec tolère (« facultatif et désactivé par défaut »). Mais tout service de collecte serait un tiers, ce que CLAUDE.md interdit (aucune télémétrie, aucun appel hors fournisseur et GitHub).

**Décision** : réglage désactivé par défaut. Activé, il écrit les erreurs non rattrapées dans un fichier local (dossier privé de l'app, 5 derniers rapports, URL et secrets masqués par le masqueur de T04). Réglages › Rapports de plantage propose « Voir », « Copier » et « Signaler sur GitHub ». Ce dernier ouvre dans le navigateur un nouveau ticket pré-rempli sur le repo, que l'utilisateur relit et envoie lui-même. L'app n'envoie rien automatiquement.

**Conséquences** : pas de SDK de crash reporting ; conformité avec « aucune télémétrie ». Les rapports sont moins complets qu'avec un service dédié.
