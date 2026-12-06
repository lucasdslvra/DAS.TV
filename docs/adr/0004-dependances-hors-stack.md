# 0004 — Dépendances ajoutées à la stack

**Statut** : accepté (30/11/2026)

**Contexte** : plusieurs US demandent des paquets absents de la stack de CLAUDE.md.

**Décision**

| Paquet | US | Raison du choix |
| --- | --- | --- |
| `material_ui` | T01 | Bibliothèque Material officielle, sortie du framework ; ajoutée par `flutter create`, nécessaire à `MaterialApp`. |
| `file_selector` | US01 | Paquet officiel de l'équipe Flutter, couvre les 4 plateformes sans permission de stockage (sélecteur système). Préféré à `file_picker`, communautaire et plus lourd. |
| `url_launcher` | US15, US17 | Paquet officiel ; ouvre la page de release et le signalement GitHub dans le navigateur. |
| `shelf` | US09 | Nommé par la spec ; paquet officiel de l'équipe Dart. |
| `network_info_plus` | US09 | Nommé par la spec ; adresse IP Wi-Fi de la TV. |
| `qr_flutter` | US09 | Nommé par la spec ; rendu du QR code sans réseau. |
| `connectivity_plus` | US04 | Validé le 06/12/2026 (ADR 0026) : type de connexion, pour ne télécharger le guide par défaut qu'en Wi-Fi sur Android et iOS. Plugin Flutter Community, sans appel réseau. |

`cupertino_icons` est retiré : les icônes viennent des SVG de `assets/icons/`.

**Conséquences** : aucun de ces paquets n'appelle de service tiers. Toute autre dépendance reste soumise à validation.
