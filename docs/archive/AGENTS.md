# Instructions projet

Avant toute modification :

1. lire `docs/CONCEPTION.md` pour comprendre la vision, le game design, l’univers et la narration ;
2. lire `docs/PROJECT_RULES.md` pour les règles permanentes de gameplay et d’implémentation ;
3. lire `docs/IDEES.md` pour les idées conservées, leurs nuances et les pistes qui ne sont pas encore des chantiers ;
4. lire `docs/STATUS.md` pour l’état réel et la prochaine action ;
5. vérifier l’état Git avec `git status --short --branch` ;
6. préserver toute modification locale existante, même si elle semble générée par Godot ;
7. mettre à jour uniquement `docs/STATUS.md` lorsque l’avancement change.

## Hiérarchie documentaire

- `STATUS.md` est la vérité de l’état réellement implémenté et de la prochaine action.
- `PROJECT_RULES.md` contient les règles validées de gameplay, d’architecture, d’interface et de processus.
- `CONCEPTION.md` contient l’intention créative canonique, le game design général, le lore, la narration et le lexique.
- `IDEES.md` conserve les pistes non validées ; une idée ne remplace jamais une règle ou une décision canonique.

En cas de contradiction :

1. ne pas inventer d’arbitrage ;
2. signaler précisément les passages concernés ;
3. utiliser `STATUS.md` pour décrire l’existant, `PROJECT_RULES.md` pour l’implémentation validée et `CONCEPTION.md` pour l’intention créative ;
4. demander une validation explicite avant de modifier une décision canonique.

## Conservation des idées

- Une nouvelle idée importante doit être ajoutée dans `docs/IDEES.md` avec une formulation aussi fidèle que possible.
- Ne pas transformer automatiquement une idée en chantier, règle permanente ou tâche technique.
- Ne pas supprimer une idée lorsqu’elle est synthétisée ailleurs : conserver l’entrée originale et ajouter au besoin un lien ou un statut.
- Une décision créative durable validée rejoint `docs/CONCEPTION.md`.
- Une règle durable de gameplay ou d’implémentation rejoint `docs/PROJECT_RULES.md`.
- Un chantier actif ou un changement d’avancement rejoint `docs/STATUS.md`.

## Processus de chantier

Chaque chantier suit cet ordre et ne passe à l’étape suivante qu’après validation explicite de Thibaud.

### 1. Dépôt propre et cadrage

1. confirmer la branche courante et le remote avec `git status --short --branch` et `git remote -v` ;
2. si le worktree contient des modifications locales, les considérer comme voulues par Thibaud et demander avant de changer de branche, pull, stash, commit ou supprimer quoi que ce soit ;
3. si le worktree est propre et que la branche suit `origin`, récupérer l’état distant avec `git fetch --prune` puis vérifier si un fast-forward est possible ;
4. faire un point concis sur le prochain chantier indiqué dans `docs/STATUS.md` : objectif, périmètre, comportement attendu et validations prévues ;
5. vérifier `docs/CONCEPTION.md` et `docs/IDEES.md` pour préserver les intentions liées au chantier sans élargir son périmètre ;
6. attendre la confirmation de Thibaud avant de créer une branche ou de modifier du code.

### 2. Exécution

1. créer une branche dédiée, nommée `chantier/<sujet>` ;
2. annoncer le contexte de départ : branche, fichiers déjà modifiés, chantier confirmé et commande de validation prévue ;
3. implémenter uniquement le périmètre confirmé ;
4. lancer les tests indiqués dans `docs/STATUS.md` ou le plus petit sous-ensemble pertinent ;
5. effectuer un commit à chaque décision validée lorsqu’un chantier comporte plusieurs décisions distinctes.

### 3. Validation et intégration

1. présenter les changements et les résultats de test pour validation visuelle et gameplay par Thibaud ;
2. attendre cette validation avant de poursuivre, fusionner ou publier ;
3. après validation, effectuer le dernier commit nécessaire, mettre à jour `docs/STATUS.md` si l’avancement change, puis fusionner la branche dans `main` ;
4. pousser `main` vers `origin` afin que GitHub reflète la dernière version validée ;
5. confirmer l’état Git final et présenter le chantier suivant, sans le commencer avant une nouvelle confirmation.

Ne jamais lancer de `git reset`, `git checkout --`, suppression de fichiers, rebase ou merge sans demande explicite.

Ne pas créer de nouveau document de chantier, roadmap, journal ou architecture. Les documents essentiels autorisés sont `CONCEPTION.md`, `PROJECT_RULES.md`, `IDEES.md` et `STATUS.md`.
