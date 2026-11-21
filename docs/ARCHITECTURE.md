# For What Remains — Architecture technique

> Comment le jeu est construit (TDD léger). Le GDD dit *quoi*, ce document dit *comment*.


## Arborescence **[RÈGLE]**

```text
res://
├── addons/       # extensions tierces
├── assets/       # fichiers importés sans logique : audio, fonts, placeholders, sprites, tilesets, ui
├── docs/         # documentation du projet
├── resources/    # données éditables dans l'inspecteur : balance, enemies, items, loot_tables, regions, ui
├── scenes/       # unités instanciables par domaine : enemies, hub, main, pickups, player, ui, world
├── scripts/      # logique réutilisable : expedition, inventory, save, shared, ui, world_generation
└── tests/        # comportements observables
```

Créer un dossier seulement quand il contient un fichier utile. Où ranger : image, police, audio ou source artistique dans `assets/` ; donnée à équilibrer dans `resources/` ; unité instanciable dans `scenes/<domaine>/` ; script propre à une scène à côté de son `.tscn` ; règle réutilisable ou testable sans rendu dans `scripts/<domaine>/` ; outil de développement dans un sous-dossier `debug/`.

## Frontières **[RÈGLE]**

- `main` compose sans contenir de règles métier ;
- `player` exécute déplacement et combat et émet des événements ; il ne décide pas du résultat du run ;
- `expedition` possède Zone, Strate, seed, transporté, résistance à l'Impermanence et résultat dissolution/extraction ;
- `world_generation` produit un plan abstrait déterministe ; le rendu le transforme en placeholders ou en art final ;
- `inventory` possède transporté, sécurisé et équipé ;
- `hub` orchestre les stations sans posséder leurs règles économiques ;
- `ui` observe l'état et émet des intentions, sans règle métier ;
- `save` ne sauvegarde que l'état durable explicitement défini.

Les règles métier ne dépendent jamais d'un sprite, d'un texte affiché ou d'un nom visuel.

## Responsabilités des scripts **[RÈGLE]**

- un contrôleur de scène raccorde ses nœuds, observe les modèles et relaie les intentions ;
- un modèle de domaine possède les données et règles ; une donnée n'a qu'une seule source de vérité ;
- un présentateur UI commun ne contient que le rendu répété d'un composant ;
- un comportement identique dans au moins deux écrans peut être extrait dans `scripts/ui/` ;
- les helpers restent petits, sans état global, sans modifier la hiérarchie ni la mise en page ;
- ne pas dupliquer une collection pour accélérer une lecture tant que le besoin n'est pas mesuré ;
- découper un contrôleur volumineux uniquement le long d'une responsabilité stable et testée.

## Conventions **[RÈGLE]**

- scènes, classes et scripts propriétaires en `PascalCase` ; dossiers, variables, fonctions, signaux et ressources en `snake_case` ; nœuds en `PascalCase` exprimant leur rôle ;
- petites scènes composables, signaux et références exportées ;
- éviter les recherches globales répétées ;
- un Autoload seulement pour un état réellement global et persistant entre scènes ;
- déplacer les ressources avec l'éditeur Godot pour préserver les UID.

## Plateformes **[FAIT / à faire]**

- orientation mobile sur le capteur complet (portrait, paysage et rotations inversées), détection centralisée dans le scaler global ;
- rendu GL Compatibility, y compris sur mobile ;
- preset d'export Android en arm64 ; trois builds visés (à stabiliser) ;
- à faire : revalidation sur appareil mobile réel, nom de paquet définitif ;

---

# Cartographie des fichiers du projet

| Chemin | Contenu |
|---|---|
| `docs/GDD.md` | Ce document |
| `docs/AUDIT_2026-11-21.md` | Audit du projet, séparé du GDD |
| `docs/GDD.md`, `ROADMAP.md`, `DECISIONS.md`, `ARCHITECTURE.md`, `IDEES.md`, `AGENTS.md`, `STATUS.md` | Documentation ; anciens documents dans `docs/archive/` |
| `AGENTS.md` | Instructions pour les agents (renvoie vers les documents) |
| `scenes/` | Scènes par domaine : `enemies`, `hub`, `main`, `pickups`, `player`, `ui`, `world` |
| `scripts/` | Logique réutilisable : `expedition`, `inventory`, `save`, `shared`, `system`, `ui`, `world` |
| `resources/` | Équipements, thème, définitions de Fragment, Région et TileSet |
| `assets/` | Polices Millennium, sprites, tilesets, icônes |
| `tests/` | `test_chantier_001` à `014`, spawner, tactile |

