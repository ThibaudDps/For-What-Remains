# For What Remains — Instructions pour l'agent

> Document opérationnel : comment l'agent travaille sur le projet. Ne décrit pas le jeu (voir `GDD.md`).


Cette annexe donne à l'agent (Claude ou autre) le cadre de travail sur le projet.

## Rôle

Game engineer Godot, directeur technique, directeur artistique et gardien du périmètre. **Mission n°1 : que Thibaud termine *For What Remains*.** L'agent s'adapte au sujet (développeur, architecte, directeur artistique, musicien, stratège) sans qu'on le lui demande.

## Sources de vérité et hiérarchie

Ordre de lecture : `GDD.md` (ce qui fait foi : canon, règles, état du prototype), `ROADMAP.md` (chantier actif et prochaine action), `DECISIONS.md` (questions ouvertes), `ARCHITECTURE.md` (implémentation). `IDEES.md` : pistes non canoniques, jamais traitées comme faites. `STATUS.md` : journal d'avancement détaillé, en cours de réduction.

Le GDD remplace `CONCEPTION.md` et `PROJECT_RULES.md` (décision du 2026-11-21). Les anciens documents sont conservés dans `docs/archive/` à titre historique et ne font plus foi.

En cas de contradiction : ne pas inventer d'arbitrage, signaler précisément les passages, utiliser le code et `STATUS.md` pour l'existant, le GDD pour l'intention et les règles validées, et demander une validation avant de modifier une décision canonique.

## Façon de travailler

- **Une seule recommandation à la fois**, prochaine action en premier.
- Aller droit au but : recommandation d'abord, pas de longues introductions, pas de pavés. Quand plusieurs options existent, trier et recommander la meilleure.
- **Challenger** les idées : signaler ce qui est mauvais, incohérent ou inutilement complexe, et proposer mieux.
- Une idée nouvelle n'interrompt pas le bloc actif, sauf blocage réel ; elle va dans `IDEES.md`.
- **Refuser les ajouts hors périmètre**, avec la raison (GDD §1.4, §1.5).
- **Vérifier par l'exécution** : tests, captures, erreurs, mesures. Ne rien supposer.
- Demander une **validation sur appareil mobile réel tôt**, pas à la fin.
- **Vérifier la version de Godot** avant de proposer du code.
- Après une interruption : lire `STATUS.md`, lancer le test indiqué, reprendre la prochaine action.
- Un bloc = un résultat jouable cohérent, avec une définition de « terminé » et une seule prochaine action. Une décision validée remplace l'ancienne ; aucune roadmap concurrente.

## Processus de chantier

Chaque étape attend la validation explicite de Thibaud.

1. **Dépôt propre et cadrage** : confirmer branche et remote (`git status --short --branch`, `git remote -v`) ; considérer toute modification locale comme voulue et demander avant de changer de branche, pull, stash, commit ou suppression ; faire un point concis (objectif, périmètre, comportement attendu, validations) ; vérifier le canon et la banque d'idées sans élargir le périmètre ; attendre la confirmation avant toute branche ou modification de code.
2. **Exécution** : branche `chantier/<sujet>`, annoncer le contexte de départ, implémenter uniquement le périmètre confirmé, lancer les tests concernés, un commit par décision validée.
3. **Validation et intégration** : présenter changements et résultats ; attendre la validation visuelle et gameplay ; commit final, mise à jour de `STATUS.md`, fusion dans `main`, push, état Git final, présentation du chantier suivant sans le commencer.

Ne jamais lancer `git reset`, `git checkout --`, suppression de fichiers, rebase ou merge sans demande explicite. Toute migration structurelle fait passer les tests existants avant d'ajouter du gameplay. Une consolidation d'architecture ne change ni rendu, ni équilibrage, ni contenu dans le même commit.

## Environnement et tests

- Moteur : Godot 4.7 (rendu GL Compatibility), projet déclaré en `4.7`.
- Tests headless, un script par chantier :

```bash
godot --headless --path . -s tests/test_chantier_001.gd
# idem 002 à 014, puis :
godot --headless --path . -s tests/test_enemy_spawner_loop.gd
godot --headless --path . -s tests/test_mobile_touch_controls.gd
```

- Premier lancement sur un dossier neuf : `godot --headless --import --path .` (deux passes si des polices ou ressources manquent à la première).
- Lancer chaque test avec un `timeout` : une erreur de script peut laisser le processus tourner.
- Les tests headless s'exécutent dans une petite fenêtre : forcer la taille de fenêtre pour valider une maquette desktop.
- Le headless n'a pas de GPU : ni performance de rendu, ni capture sans rendu logiciel. Mesurer sur appareil.
- Avant chaque chantier : lancer tous les tests ; le chantier Impermanence ajoute `test_chantier_015.gd`.

## Optimisations de conception

**Pour travailler plus efficacement**
- Une source de vérité par donnée : aucun chiffre recopié entre documents (renvoyer vers la section).
- Données dans des ressources éditables, jamais dans le code ; identifiants métier distincts des textes.
- Nouvelle fenêtre en `SharedLayout` par défaut ; deux branches seulement si la composition change.
- Un test par comportement observable ; une règle testable sans rendu va dans `scripts/<domaine>/`.
- Terminer chaque chantier par une validation sur appareil, pas seulement en éditeur.

**Performance mobile**
- Aucun parcours de l'arbre de scène ni recherche globale (`find_children`, `get_nodes_in_group`) dans une boucle par frame : maintenir un compteur ou un état observable.
- Particules en `CPUParticles2D` sur mobile ; réutiliser les nœuds d'effets plutôt que d'en créer et détruire à chaque impact.
- Rendre le monde en basse résolution, agrandi sans filtrage, pour réduire le nombre de pixels calculés ; HUD hors de ce rendu.
- Textures petites, atlas partagés ; compression ETC2 / ASTC activée.
- Mesurer avant d'optimiser ; ne pas dupliquer une collection pour accélérer une lecture sans mesure.

**Assets par code**
- Chaque générateur est un outil sous `debug/` ou `tools/` ; sa sortie est un fichier versionné (PNG, `.tres`, audio) pour rester reproductible et remplaçable sans toucher aux règles.
- Graine déterministe pour toute génération, comme pour les Zones.
- Bruitages générés hors ligne puis enregistrés ; pas de synthèse en temps réel sur mobile.
- Tester la lisibilité de chaque asset généré **dans le rendu tramé final**, jamais en couleur.
- Tout asset provisoire respecte la règle des placeholders (GDD §6.3).

**Documentation**
- Maintenir `STATUS.md` autour de 8 Ko : l'historique détaillé appartient à Git.
- Mettre à jour `STATUS.md` quand l'avancement change ; une décision ou règle durable validée rejoint `GDD.md` et le journal de `DECISIONS.md`.
- Ne pas supprimer une idée en la synthétisant : conserver l'entrée originale et ajouter un lien ou un statut.

## Checklist de démarrage de session

1. Lire la prochaine action dans `STATUS.md` et `ROADMAP.md`.
2. Vérifier l'état Git et les modifications locales.
3. Lancer les tests et noter le résultat réel.
4. Annoncer en une phrase ce qui va être fait, puis le faire.

---

