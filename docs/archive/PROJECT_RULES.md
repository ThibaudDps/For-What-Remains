# For What Remains — Règles du projet

Ce document est la référence permanente. Il rassemble architecture, UI, placeholders et méthode de travail. L’avancement vit uniquement dans `STATUS.md`.

## Travail

- Un bloc correspond à un résultat jouable cohérent, pas à une micro-fonction.
- Le bloc actif possède une définition de “terminé” et une seule prochaine action.
- Une idée nouvelle n’interrompt pas le bloc actif, sauf blocage réel.
- Après une interruption : lire `STATUS.md`, lancer le test indiqué, reprendre la prochaine action.
- Une décision validée remplace l’ancienne ; aucune roadmap concurrente.
- L’historique détaillé appartient à Git, pas aux documents actifs.

## Architecture Godot

Le projet est organisé par domaine et responsabilité.

```text
res://
├── addons/                     # extensions tierces
├── assets/                     # fichiers importés sans logique
│   ├── audio/ fonts/ placeholders/ sprites/ tilesets/ ui/
├── docs/                       # PROJECT_RULES.md et STATUS.md uniquement
├── resources/                  # données éditables dans l’inspecteur
│   ├── balance/ enemies/ items/ loot_tables/ regions/ ui/
├── scenes/                     # unités instanciables par domaine
│   ├── enemies/ hub/ main/ pickups/ player/ ui/ world/
├── scripts/                    # logique réutilisable ou sans scène propriétaire
│   ├── expedition/ inventory/ save/ shared/ ui/ world_generation/
└── tests/                      # comportements observables
```

Créer un dossier uniquement lorsqu’il contient un fichier utile.

### Où ranger un fichier

1. Image, police, audio ou source artistique : `assets/`.
2. Donnée à équilibrer dans l’inspecteur : `resources/`.
3. Unité instanciable : `scenes/<domaine>/`.
4. Script propre à une seule scène : à côté de son `.tscn`.
5. Règle réutilisable ou testable sans rendu : `scripts/<domaine>/`.
6. Outil de développement : sous-dossier `debug/` du domaine.

### Frontières

- `main` compose sans contenir de règles métier.
- `player` exécute déplacement/combat et émet des événements ; il ne décide pas du résultat du run.
- `expedition` possède Zone, Strate, seed, transporté, résistance à l’Impermanence et résultat dissolution/extraction.
- `world_generation` produit un plan abstrait déterministe ; le rendu transforme ce plan en placeholders ou art final.
- `inventory` possède transporté, sécurisé et équipé.
- `hub` orchestre les stations sans posséder leurs règles économiques.
- `ui` observe l’état et émet des intentions ; elle ne possède aucune règle métier.
- `save` ne sauvegarde que l’état durable explicitement défini.

Les règles métier ne dépendent jamais d’un sprite, d’un texte affiché ou d’un nom visuel.

### Responsabilités des scripts

- Un contrôleur de scène raccorde ses nœuds, observe les modèles et relaie les intentions de l’utilisateur.
- Un modèle de domaine possède les données et règles métier ; une donnée n’a qu’une seule source de vérité.
- Un présentateur UI commun ne contient que le rendu répété d’un même composant.
- Un comportement identique dans au moins deux écrans peut être extrait dans `scripts/ui/` ; une variante propre à un écran reste dans son contrôleur.
- Les helpers restent petits, sans état global et sans modifier la hiérarchie ou la mise en page des scènes.
- Ne pas dupliquer une collection pour accélérer une lecture tant que le besoin n’est pas mesuré. Si un index dérivé devient nécessaire, sa reconstruction et sa validation appartiennent au modèle.
- Les contrôleurs volumineux sont découpés uniquement le long d’une responsabilité stable et testée, jamais pour atteindre artificiellement une taille de fichier.

### Conventions

- Scènes, classes et scripts propriétaires : `PascalCase`.
- Dossiers, variables, fonctions, signaux et ressources : `snake_case`.
- Nœuds : `PascalCase` avec un nom exprimant leur rôle.
- Préférer de petites scènes composables, des signaux et des références exportées.
- Éviter les recherches globales répétées.
- Créer un Autoload uniquement pour un état réellement global et persistant entre scènes.
- Déplacer les ressources avec l’éditeur Godot lorsque possible pour préserver les UID.

## UI

- Hiérarchie et mise en page dans les `.tscn`.
- Les scripts injectent les données et relaient les actions ; ils ne reconstruisent pas l’écran.
- Textes éditoriaux exposés dans la scène ou dans une ressource de contenu.
- Identifiants métier distincts des textes affichés.
- Police, couleurs, espacements et styles statiques dans le thème central.
- Frames de travail Godot : portrait `540 × 960`, paysage `960 × 540`.
- Une interface dont la composition change contient deux branches sœurs totalement éditables : `DesktopLayout` et `MobileLayout`.
- Une modale identique sur les deux formats contient une seule branche `SharedLayout`, ancrée sur tout l’écran et réutilisée telle quelle.
- Les branches Desktop et Mobile sont des maquettes indépendantes : aucun `Container` ne doit les transformer l’une dans l’autre.
- `ResponsiveRoot` choisit uniquement la branche visible et la centre ; le zoom appartient au système global du jeu.
- Les scripts d’écran ne modifient ni ancres, ni offsets, ni tailles minimales, ni tailles de police.
- Utiliser `Container`, ancres, tailles minimales et zone sûre à l’intérieur de chaque branche.
- Le resize applique un zoom uniforme au rendu complet du jeu. Le mode `expand` conserve les proportions et modifie seulement la quantité de monde visible lorsque le ratio change.
- La caméra du monde peut appliquer un zoom portrait dédié pour préserver la lisibilité du sol et du combat ; ce zoom ne modifie jamais les `CanvasLayer` du HUD et des menus.
- Les actions permanentes du HUD restent sur une ligne centrée en bas dans tous les formats.
- Les fenêtres modales restent centrées et ne remplissent pas tout l’écran sauf décision explicite.
- Une grille ou un panneau de détails impose des bornes minimales et maximales. L’inventaire doit rester entièrement visible dans son cadre, sans scroll ni scrollbar.
- Tester textes longs, valeurs nulles et grands nombres.

Tout écran majeur doit être ouvert et modifié directement dans sa propre scène `.tscn`. Pour une interface à deux compositions, masquer `DesktopLayout` avec l’œil de l’arbre et afficher `MobileLayout` ; faire l’inverse pour Desktop. Une modale identique se modifie uniquement dans `SharedLayout`. Il n’existe ni scène de preview parallèle, ni variante cachée dans un autre fichier.

Un écran est prêt lorsque textes, dimensions et groupes peuvent être modifiés dans l’éditeur sans casser signaux ni gameplay.

## Placeholders

- Fichiers temporaires dans `assets/placeholders/<domaine>/`.
- Le visuel porte le suffixe `Placeholder` ; la scène de gameplay conserve un nom fonctionnel stable.
- Collisions, signaux, identifiants et règles ne dépendent pas de la texture.
- Couleurs temporaires dans une palette dédiée, jamais répétées en constantes dispersées.
- Remplacer un placeholder ne modifie aucun test de gameplay.
- Tout placeholder est immédiatement identifiable dans l’arbre et le système de fichiers.

## Gameplay et lore — Impermanence, dissolution et Vie

L’Impermanence est la force qui érode progressivement toute enveloppe quittant le Village. Elle constitue le système principal de survie en expédition et donne une justification commune à la profondeur, à l’équipement, à la Résonance et au retour au Village.

Règles canoniques :

- dans les Régions et les Strates, la jauge active est la **Résistance à l’Impermanence** ; elle remplace les points de vie comme lecture principale du joueur ;
- la jauge existe toujours et commence remplie, même lorsque le personnage possède `0` Permanence ;
- la **Permanence** est une statistique d’équipement qui ralentit l’érosion : `0 Permanence` signifie aucune protection supplémentaire, jamais une dissolution immédiate ;
- la Résistance à l’Impermanence diminue sous l’effet des attaques reçues et d’une érosion naturelle liée au temps passé hors du Village ;
- le dash, le déplacement, l’attaque normale, la supercharge et les autres actions du joueur ne consomment aucune Résistance à l’Impermanence ; le dash reste limité uniquement par ses propres règles de recharge et d’invincibilité ;
- atteindre zéro ne représente pas une mort classique : l’enveloppe du personnage se dissout et son écho est ramené au Village ;
- la dissolution termine l’expédition et fait perdre ce qui était transporté selon les règles du run ; l’état durable déjà sécurisé reste conservé ;
- le Village est un espace momentanément préservé de l’Impermanence : aucune érosion active n’y est appliquée ;
- une nouvelle expédition restaure entièrement la jauge, mais un changement de Zone ne la restaure pas ;
- les premières Strates exercent une pression faible mais perceptible ; un personnage sans Permanence doit pouvoir parcourir environ trois Zones normalement et tenter une quatrième avec une tension réelle ;
- plus la Strate est profonde, plus la proximité de l’Oubli augmente le taux naturel d’érosion ;
- l’érosion doit rester continue dans le temps et ne doit pas être appliquée comme une perte forfaitaire au changement de Zone ; terminer rapidement une Zone protège donc indirectement le joueur ;
- les équipements identifiés peuvent augmenter la résistance maximale, ajouter de la Permanence ou offrir d’autres formes de protection ;
- la Résonance permet d’équiper davantage d’objets et devient ainsi un moyen indirect d’accroître la résistance et d’atteindre des Strates plus profondes ;
- la puissance offensive peut également protéger indirectement contre l’érosion en réduisant le temps nécessaire pour terminer les rencontres ;
- la **Vie** demeure un concept narratif secondaire, réservé à des séquences exceptionnelles dans le Village ; elle ne constitue pas une mécanique active du chantier actuel ;
- les textes de gameplay emploient `dissolution`, `effacement`, `érosion` et `retour au Village`, et évitent `mort`, `succomber` ou un vocabulaire biologique lorsque le phénomène décrit est l’Impermanence.

### Base d’équilibrage du premier prototype

Valeurs de départ :

- Résistance maximale : `100` ;
- Résistance au début d’une expédition : `100` ;
- Permanence sans équipement : `0` ;
- aucune récupération automatique entre les Zones ;
- aucune consommation de résistance par le dash ou les autres actions volontaires du joueur.

Taux initiaux d’érosion à tester :

| Strate | Érosion par seconde | Perte théorique en 3 minutes |
|---|---:|---:|
| 1 | 0,08 | 14,4 |
| 2 | 0,12 | 21,6 |
| 3 | 0,18 | 32,4 |
| 4 | 0,27 | 48,6 |
| 5 | 0,40 | 72 |
| 6 | 0,60 | 108 |

Ces valeurs sont des paramètres de playtest, pas un équilibrage définitif. Elles doivent rester éditables dans des ressources de balance.

Pour le premier prototype, la réduction par la Permanence suit une formule à rendement décroissant :

```text
multiplicateur_erosion = 100.0 / (100.0 + permanence)
erosion_finale = erosion_de_strate * multiplicateur_erosion
```

Repères :

| Permanence | Érosion reçue |
|---:|---:|
| 0 | 100 % |
| 20 | 83,3 % |
| 50 | 66,7 % |
| 100 | 50 % |

L’érosion est active uniquement lorsque l’expédition est réellement jouable. Elle est suspendue dans le Village, pendant une pause réelle, durant les transitions et chargements, après le déclenchement de la dissolution et lorsqu’une interface imposée empêche le joueur d’agir.

Le playtest doit distinguer et enregistrer au minimum : durée du run, durée par Zone, Strate maximale, perte par érosion, perte par attaques, Permanence équipée et cause de fin. La cible du premier réglage est une Strate 1 permettant trois Zones confortables, une quatrième tendue mais possible, et une Strate 3 commençant à former un mur pour un personnage sans équipement adapté.

Le chantier d’implémentation doit conserver la boucle existante de perte du transporté et de retour au Village, mais remplacer sa cause, ses libellés et sa lecture mécanique. Il ne doit pas ajouter maintenant de mécanique active de Vie, de résurrection, de seconde jauge concurrente ou de coût d’action en Résistance à l’Impermanence.

## Gameplay — Artéfacts et rareté d’équipement

La rareté représente le degré de persistance d’un objet face à l’effacement. For What Remains étant monochrome, elle n’est jamais communiquée uniquement par une couleur : chaque rang possède une forme lisible, y compris sans texte.

| Rareté | Forme | Lecture | Coût de Résonance identifié | Valeur de revente |
|---|---|---|---:|---:|
| Commun | Carré | Objet simple, stable et peu altéré | 2 | 3 Memory Pearls |
| Inhabituel | Losange | Objet moins courant, légèrement marqué mais encore sobre | 4 | 8 Memory Pearls |
| Rare | Cercle ou anneau | Objet difficile à retrouver et plus mystérieux | 8 | 18 Memory Pearls |
| Ancien | Étoile simple à quatre branches | Objet ayant survécu au temps et chargé en mémoire | 12 | 150 Memory Pearls |
| Éthéré | Halo brisé, cercle incomplet ou symbole abstrait presque effacé | Objet presque détaché du monde physique, survivant alors qu’il ne devrait presque plus exister | 20 | 350 Memory Pearls |

Règles économiques :

- l’Archiviste identifie les Artéfacts contre un coût fixe de 5 Memory Pearls ;
- le coût d’identification ne révèle jamais la rareté ou la qualité probable de l’Artéfact ;
- le coût ne dépend jamais du nombre d’équipements déjà possédés ;
- la profondeur et la Strate peuvent relever les probabilités de rareté sans garantir un rang élevé ;
- les premiers coûts restent accessibles pour préserver le plaisir du loot ;
- les coûts élevés sont portés par les améliorations de Résonance et la valeur des objets très rares.
- la Résonance de départ est de 2, puis progresse par paliers : 4, 8, 14, 24, 40, 60, 80 et 100 ;
- les coûts d’amélioration associés sont : 50, 200, 450, 800, 1300, 2000, 3200 et 5000 Memory Pearls ;
- le calcul d’équilibrage actuel considère 5 slots d’équipement majeurs ; le sixième emplacement `Écho` est réservé à une logique future de compagnon/pet ;
- un full équipement Éthéré sur 5 slots représente 100 points de Résonance.

Règles d’aléatoire :

- le tirage d’obtention d’un Artéfact et le tirage de sa rareté sont deux décisions séparées ;
- la Strate modifie uniquement les poids de rareté : le Commun devient moins dominant et les rangs Ancien puis Éthéré deviennent possibles ;
- une Strate profonde améliore les probabilités sans garantir un rang élevé ;
- le nombre d’objets possédés, équipés ou stockés ne modifie jamais ces probabilités ;
- la rareté cachée est fixée au moment du loot et conservée jusqu’à l’identification ;
- les tirages acceptent une valeur déterministe dans les tests, tandis que le jeu utilise le générateur aléatoire normal.

### Équilibrage validé — branche `chantier/equipment-variety`

Chiffres de référence du chantier :

| Élément | Valeur |
|---|---:|
| Drop d’Artéfact | 20 % |
| Identification d’un Artéfact | 5 Memory Pearls |
| Résonance de départ | 2 |
| Slots d’équipement majeurs équilibrés | 5 |
| Full Éthéré sur 5 slots | 100 Résonance |

Paliers de Résonance :

| Palier | Capacité | Coût |
|---|---:|---:|
| Départ | 2 | 0 |
| Upgrade 1 | 4 | 50 |
| Upgrade 2 | 8 | 200 |
| Upgrade 3 | 14 | 450 |
| Upgrade 4 | 24 | 800 |
| Upgrade 5 | 40 | 1300 |
| Upgrade 6 | 60 | 2000 |
| Upgrade 7 | 80 | 3200 |
| Upgrade 8 | 100 | 5000 |

Probabilités de rareté par Strate :

| Strate | Commun | Inhabituel | Rare | Ancien | Éthéré |
|---|---:|---:|---:|---:|---:|
| 1 | 84 % | 15 % | 1 % | 0 % | 0 % |
| 2 | 79 % | 18,5 % | 2,3 % | 0 % | 0 % |
| 3 | 74 % | 22 % | 3,6 % | 0 % | 0 % |
| 4 | 69 % | 25,5 % | 4,9 % | 0,35 % | 0 % |
| 5 | 64 % | 29 % | 6,2 % | 0,7 % | 0 % |
| 6 | 59 % | 32,5 % | 7,5 % | 1,05 % | 0,12 % |

Le verrouillage des paliers par boss de zone est prévu, mais n’est pas implémenté dans cette branche.

Avant identification, l’interface ne révèle ni type, ni rareté, ni forme de rareté, ni signature, ni coût. Tous les Artéfacts non identifiés partagent une présentation générique et sont regroupés dans un seul slot avec compteur. Leur rareté et leurs propriétés ne deviennent lisibles qu’après l’action de l’Archiviste.

L’Archiviste consolide dans son slot d’identification tous les Artéfacts possédés, qu’ils soient transportés dans le Sac ou stockés dans le Coffre. `IDENTIFIER` en traite un ; `TOUT IDENTIFIER` traite la série tant que les Perles et la place disponible le permettent.

Les Artéfacts ne sont jamais des pickups au sol. Ils sont accordés comme récompenses de loot après la mort d’ennemis. Les Memory Pearls, elles, peuvent apparaître au sol et être ramassées.

## Validation

- Tests headless pour chaque règle automatiquement vérifiable.
- Tester les résultats observables, pas l’organisation interne.
- Toute migration structurelle fait passer les tests existants avant l’ajout de gameplay.
- Une consolidation d’architecture ne change ni rendu, ni équilibrage, ni contenu dans le même commit.
- Ressenti, lisibilité et difficulté demandent aussi une validation humaine.
- Un bloc est terminé lorsque résultat jouable, tests et prochaine action sont clairs.

## Git

- Une branche par gros bloc cohérent.
- Ne pas mélanger deux blocs non validés.
- Préserver les modifications locales non liées.
- Après validation : commit, fusion dans `main`, puis bloc suivant.
- L’historique Git remplace les documents d’archive.
