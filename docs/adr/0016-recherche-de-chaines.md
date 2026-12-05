# 0016 — Recherche de chaînes : `LIKE` sur `nom_normalise`, pas FTS5

**Statut** : accepté (06/12/2026)

**Contexte** : US03 demande une recherche qui filtre dès le 2e caractère, sans tenir compte de la casse ni des accents. La base a deux outils pour cela : la colonne `channels.nom_normalise`, remplie à l'import par `normalizeName`, et la table FTS5 `channels_fts` (tokenizer `unicode61 remove_diacritics 2`, T04). La note technique de l'US laisse le choix au plan, selon une mesure sur 10 000 chaînes.

Mesure (SQLite 3.53, PC Ryzen 7 PRO 8840HS, 10 000 noms fictifs de 2 à 4 mots, environ 1 400 résultats par requête) :

| Requête | `LIKE '%q%'` sur `nom_normalise` | FTS5 `"q"*` |
| --- | --- | --- |
| ca, spo, plan, clu | 0,70 à 0,78 ms | 0,28 à 0,31 ms |

Dans l'app, avec drift et la conversion des lignes, une recherche sur 10 000 chaînes prend environ 6 ms.

**Décision**

- La recherche de chaînes passe par `nom_normalise LIKE '%q%' ESCAPE '\'`, où `q` est la saisie passée par la même `normalizeName`. `%`, `_` et `\` saisis sont échappés.
- Elle trouve aussi le texte au milieu d'un mot : « sport » trouve « Eurosport », ce que FTS5 ne fait pas (préfixes de mots seulement).
- `normalizeName` couvre plus de lettres latines (ğ ş ı ț ș đ ð þ ě ř ů ő ű…) et retire les accents combinants (noms décomposés, « İ » mis en minuscules). La migration 1 → 2 recalcule `nom_normalise` des bases existantes, par lots de 500.
- La table FTS5 et ses triggers restent en place. US16 décidera de leur usage (programmes, classement par pertinence) ou de leur retrait.

**Conséquences**

- Tout changement de résultat de `normalizeName` demande une migration qui rappelle `renormalizeChannelNames`.
- Un balayage complet de `channels` à chaque recherche : sous le budget même sur l'appareil de référence, avec une marge d'un facteur 10. À revoir si la mesure sur Galaxy S8+ dépasse 50 ms.
- Les lettres hors alphabets latins (grec, cyrillique…) gardent leurs accents : la normalisation ne fait que les mettre en minuscules.
