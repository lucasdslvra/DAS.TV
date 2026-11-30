# Champ
Champ de formulaire (ajout de source, réglages) : libellé, saisie, aide ou erreur.

- `.v-field` > `<label class="v-field__label" for>` + `<input class="v-field__input" id>` + `.v-field__hint`.
- Saisie active : liseré `accent`. Erreur : `.v-field--error`, message en `danger` qui dit quoi faire.
- Mots de passe Xtream : `type="password"`, jamais affichés en clair dans les journaux (RG6).
