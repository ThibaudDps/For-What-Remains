# For What Remains — Conception

Statut : référence créative canonique  
Source de vérité : GitHub  
Version consolidée : 2026-08-07

## Rôle du document

Ce document rassemble en français les décisions encore valides provenant de l’ancien dépôt Unity :

- la direction générale du projet ;
- le game design document ;
- la bible de l’univers ;
- la structure narrative et les règles d’écriture.

Il définit **ce qu’est le jeu, ce qu’il cherche à faire ressentir et les règles de son univers**.

Il ne décrit pas l’état réel du prototype ni son implémentation technique :

- `PROJECT_RULES.md` contient les règles permanentes de gameplay et d’implémentation validées pour Godot ;
- `IDEES.md` conserve les idées, hypothèses et pistes qui ne sont pas encore canoniques ;
- `STATUS.md` contient l’état réellement implémenté et la prochaine action.

En cas de divergence, une idée ne remplace jamais une décision canonique. Une modification de la conception doit être validée explicitement avant de modifier ce document.

---

# 1. Direction du projet

## 1.1 Définition

*For What Remains* est un roguelite narratif d’exploration et d’action en 2D, vu du dessus, pensé autour d’une direction artistique monochrome.

Le joueur quitte un Refuge fonctionnel pour explorer des **Fragments** : des morceaux de mondes arrachés à leur dimension d’origine et progressivement effacés par **Oblivion**.

Le jeu doit pouvoir être terminé. Il possède :

- un commencement clair ;
- une progression ;
- une conclusion ;
- une rejouabilité fondée sur les équipements, les constructions de personnage, les routes, les Régions et les Strates.

## 1.2 Thème central

Le jeu parle de la résistance à l’impermanence, sans nier son caractère inévitable.

Phrase centrale :

> Nous ne nous battons pas pour tout conserver. Nous nous battons pour ce qui demeure.

Phrase de fin :

> Demeurer ne signifie pas posséder. C’est laisser un chemin à celles et ceux qui viendront après.

Le jeu ne raconte pas la victoire définitive sur la disparition. Il demande ce qui mérite d’être sauvé, transmis ou laissé derrière soi lorsque tout ne peut pas être gardé.

## 1.3 Boucle principale

1. Se préparer dans le Refuge.
2. Commencer une expédition.
3. Explorer des Zones à l’intérieur d’une Région d’un Fragment.
4. Combattre, survivre et récupérer des Perles de mémoire, des Artéfacts et des équipements.
5. Choisir entre l’extraction et la poursuite vers une profondeur supérieure.
6. Sécuriser ce qui a été rapporté.
7. Identifier, équiper, stocker, vendre ou améliorer.
8. Repartir avec une construction différente ou plus puissante.

## 1.4 Rôle du Refuge

Le Refuge est un point stable et fonctionnel. Il ne constitue pas un jeu de vie confortable ni un système de gestion de village.

Il sert à :

- récupérer après une expédition ;
- sécuriser les objets rapportés ;
- identifier les Artéfacts ;
- gérer l’équipement ;
- améliorer les systèmes de progression ;
- préparer l’expédition suivante ;
- révéler des éléments narratifs ;
- représenter émotionnellement ce qui demeure.

## 1.5 Règle produit

Une fonctionnalité appartient à *For What Remains* uniquement si elle soutient au moins un de ces objectifs :

- la boucle d’exploration roguelite ;
- la tension entre continuer et extraire ;
- la rejouabilité des constructions de personnage ;
- la résistance à Oblivion ;
- les thèmes de mémoire, de perte, d’impermanence ou de transmission ;
- la progression fonctionnelle du Refuge.

Une idée qui ne soutient aucun de ces objectifs reste dans `IDEES.md` ou appartient à un autre projet.

## 1.6 Hors périmètre

Les orientations suivantes ne font plus partie de *For What Remains* :

- simulation de vie confortable ;
- logement ou décoration de maison ;
- agriculture ;
- décoration libre du village ;
- grandes mécaniques de gestion ;
- routines inspirées d’*Animal Crossing* ou de *Stardew Valley* ;
- économie de fabrication complexe sans lien direct avec les expéditions.

Ces pistes peuvent être conservées pour un projet séparé.

---

# 2. Game design

## 2.1 Pitch

*For What Remains* est un roguelite narratif monochrome consacré à l’aventure, à la résilience et à l’impermanence.

Le joueur survit à des expéditions, extrait des objets et des ressources, développe un Refuge fonctionnel et progresse à travers des Régions et des Strates toujours plus dangereuses.

## 2.2 Genre et principes

- action-RPG 2D vu du dessus ;
- structure roguelite ;
- exploration importante ;
- tension d’extraction ;
- contrôles pensés d’abord pour le mobile ;
- progression narrative ;
- systèmes lisibles et compatibles avec de courtes sessions.

## 2.3 Fantasme joueur

Le joueur incarne un explorateur pénétrant dans des morceaux instables de mondes avant leur disparition.

Chaque expédition pose quatre questions :

- Jusqu’où puis-je aller ?
- Que puis-je rapporter ?
- Ma construction actuelle est-elle suffisante ?
- Qu’est-ce qu’Oblivion est en train d’effacer ?

## 2.4 Structure du monde jouable

Hiérarchie canonique :

```text
Fragment
└── Région
    └── Zone
```

- **Fragment** : morceau restant d’un monde séparé de sa dimension d’origine.
- **Région** : grand niveau, biome ou chapitre jouable à l’intérieur d’un Fragment.
- **Zone** : plus petite unité jouable, destinée à l’exploration, au combat, à la collecte ou à une décision de progression.
- **Strate** : niveau de profondeur, de danger ou d’intensité. Une Strate n’est pas une taille de lieu.

Une Région contient plusieurs Zones. Elle peut se terminer par un boss, une route verrouillée, un événement narratif, une bifurcation ou un jalon d’extraction.

## 2.5 Combat

Direction générale :

- attaques automatiques à courte portée ;
- dash servant à la mobilité, à l’esquive et à la création d’ouvertures ;
- limites propres au dash afin d’éviter sa répétition permanente ;
- attaque chargée ou supercharge ;
- rôles ennemis immédiatement lisibles ;
- retours visuels, sonores et haptiques compatibles avec le mobile.

Le combat doit rester simple à comprendre, précis dans ses retours et suffisamment flexible pour permettre des constructions d’équipement distinctes.

Les détails actuellement validés de la Résistance à l’Impermanence, du dash, des dégâts et des statistiques sont définis dans `PROJECT_RULES.md`.

## 2.6 Butin et constructions de personnage

L’identité d’une construction vient principalement de l’équipement, et non d’un arbre de compétences massif.

Emplacements visés :

- main principale ;
- main secondaire ;
- armure ;
- première relique ;
- seconde relique ;
- Écho.

L’équipement doit modifier de façon perceptible :

- le comportement offensif ;
- la portée ;
- le rythme d’attaque ;
- la mobilité ou la défense ;
- la résistance à l’Impermanence ;
- les synergies entre objets ;
- la silhouette et la posture du personnage lorsque cette direction visuelle est mise en œuvre.

## 2.7 Artéfacts et équipements

Flux canonique :

1. Des Artéfacts non identifiés sont récupérés pendant les expéditions.
2. Une extraction réussie les sécurise.
3. L’Archiviste les transforme en équipements utilisables.
4. Le joueur choisit de les équiper, de les stocker ou de les vendre.

Les Artéfacts constituent donc du butin potentiel. Les équipements constituent les pièces réellement utilisables dans une construction.

## 2.8 Catégories d’équipement

- armes de main principale ;
- armes secondaires ou outils de main secondaire ;
- armures ;
- reliques : talismans, anneaux, charmes, accessoires ou modificateurs passifs ;
- Échos : compagnons ou présences équipables distincts du corps du joueur.

Le terme **relique** désigne une catégorie d’équipement. Il ne signifie pas automatiquement qu’un objet est sacré ou central dans l’histoire.

## 2.9 Résonance

La Résonance représente la capacité d’équipement du joueur.

Elle sert à :

- limiter la quantité d’équipements puissants portés simultanément ;
- empêcher l’utilisation trop précoce de pièces de très haut niveau ;
- créer une progression durable ;
- donner à l’Archiviste une fonction claire d’amélioration et d’explication.

La Résonance doit toujours rester lisible comme un budget de construction. Elle ne doit pas devenir une statistique de lore vague ou impossible à anticiper.

## 2.10 Ressources

Ressources principales :

- **Perles de mémoire** : ressource dépensable principale ;
- **Artéfacts** : butin non identifié récupéré en expédition ;
- **équipements** : objets identifiés et utilisables.

Les données existantes peuvent conserver l’identifiant anglais `Memory Pearls`, mais le texte français emploie **Perles de mémoire**.

Aucune monnaie supplémentaire ne doit être ajoutée sans résoudre un problème de conception précis.

## 2.11 Services du Refuge

### Archiviste

- améliore ou explique la Résonance ;
- transforme les Artéfacts récupérés en équipements utilisables ;
- peut révéler des informations sur les objets, les mondes ou ce qui a été perdu.

### Reliquaire

- achète les objets ou équipements dont le joueur ne veut plus ;
- échange principalement contre des Perles de mémoire ;
- peut vendre des objets si une fonction claire est définie.

Le nom **Reliquaire** ne limite pas ce service aux reliques ou aux objets sacrés.

### Coffre

- stocke les Artéfacts et équipements sécurisés ;
- distingue ce qui appartient durablement au joueur de ce qui est transporté pendant une expédition.

### Lancement d’expédition

Le Refuge comporte un point ou un service permettant de commencer une nouvelle expédition.

Les futures améliorations du Refuge doivent rester liées à la puissance d’expédition, à l’accès aux Régions ou à la progression narrative.

## 2.12 Influence des Régions

Système futur, non indispensable au premier prototype.

Les Régions peuvent progressivement réagir à l’historique des expéditions par :

- la composition des ennemis ;
- les routes disponibles ;
- les tables de butin ;
- les événements ;
- l’intensité visuelle de l’effacement ;
- les conclusions propres à une Région.

Cette influence ne doit pas être présentée comme déjà implémentée tant qu’elle ne figure pas comme validée dans `STATUS.md`.

## 2.13 Introduction et apprentissage

La première expérience prend la forme du **tutoriel du Rêve**, guidé par **La Voix**.

Il enseigne :

- le déplacement ;
- le dash ;
- l’attaque automatique ;
- l’attaque chargée ou la supercharge ;
- la récupération de butin ;
- le choix entre extraire et continuer.

Il doit être perçu comme le commencement de l’histoire, et non comme une succession de fenêtres de tutoriel.

## 2.14 Cible de validation

Un prototype satisfaisant doit démontrer que :

- la boucle d’expédition est agréable ;
- l’extraction crée une tension réelle ;
- les constructions d’équipement modifient le jeu ;
- le Refuge soutient la boucle sans devenir le jeu principal ;
- les Régions et les Strates donnent une direction à long terme ;
- le ton narratif est identifiable ;
- les contrôles restent confortables sur appareil mobile.

## 2.15 Progression et extraction diégétiques

Le choix de fin de Zone doit appartenir au monde et non à une couche d’interface.

Une fois une Zone terminée, le jeu ne doit pas interrompre le rythme par une modale demandant de continuer ou de rentrer, ni maintenir en permanence des boutons de progression et d’extraction dans le HUD.

La **poursuite de l’expédition** est matérialisée par une **faille noire étoilée**. Elle apparaît ou devient accessible lorsque la Zone est terminée et mène vers une Zone ou une Strate plus profonde. Le joueur choisit de continuer en dirigeant simplement son personnage vers cette faille et en la franchissant.

La **possibilité d’extraction** est incarnée par une présence liée au Village : un petit compagnon, une créature ou une autre figure de transport envoyée depuis le Refuge. Son identité précise et sa forme restent ouvertes, mais sa fonction émotionnelle est établie : il représente le Village venu retrouver le protagoniste dans les Fragments.

Cette présence n’a pas besoin d’apparaître après chaque Zone. Des paliers d’extraction espacés doivent préserver la tension liée au butin et à la profondeur tout en restant compatibles avec des sessions mobiles. La cadence exacte — actuellement envisagée autour de trois ou quatre Zones — reste un paramètre de playtest et non une règle canonique définitive.

Lorsque l’extraction est disponible, le joueur doit pouvoir comprendre physiquement les deux choix :

- **franchir la faille** pour s’enfoncer plus profondément ;
- **rejoindre le compagnon du Village** pour sécuriser ce qui a été rapporté et rentrer.

Le compagnon ne doit pas fonctionner comme un téléporteur abstrait. S’il voit le protagoniste choisir la faille, sa présence peut traduire silencieusement l’inquiétude, l’attachement ou la distance grandissante avec le Refuge. La décision « continuer ou rentrer » devient ainsi à la fois mécanique et émotionnelle.

Principe de mise en scène :

> L’extraction n’est pas un bouton : c’est quelqu’un qui est venu te chercher.

---

# 3. Bible de l’univers

## 3.1 Prémisse

Des mondes sont arrachés à leur dimension d’origine.

Ce qui subsiste devient un **Fragment**.

Le joueur explore ces Fragments afin de récupérer ce qui peut encore être préservé avant que leur effacement ne soit complet.

**Oblivion** est lié à ce processus de disparition, d’effacement et d’impermanence.

## 3.2 Règles du monde

- Plusieurs mondes et dimensions existent.
- Un monde peut être partiellement séparé de sa dimension d’origine.
- Le morceau qui subsiste devient un Fragment.
- L’effacement est un processus cosmique, pas une simple invasion militaire.
- Oblivion est lié à ce processus.
- Les êtres humains vivent une loi cosmique comme une catastrophe personnelle.
- Tout ne peut pas être sauvé.

## 3.3 Fragments, Régions, Zones et Strates

### Fragment

Un Fragment est le morceau restant d’un monde séparé de sa dimension d’origine.

Ce n’est ni une ressource, ni une monnaie. C’est la survie brisée et partielle d’un monde plus vaste.

Un Fragment peut contenir plusieurs Régions.

### Région

Une Région est un grand niveau, biome ou chapitre jouable à l’intérieur d’un Fragment.

Une Région peut posséder :

- une identité visuelle ;
- une atmosphère ;
- des familles d’ennemis ;
- plusieurs Zones ;
- des verrous de progression ;
- un boss ou une conclusion propre.

### Zone

Une Zone est la plus petite unité jouable.

Le joueur y explore, combat, collecte, extrait ou choisit de continuer.

### Strate

Une Strate représente la profondeur, le danger ou l’intensité d’une expédition.

Elle peut modifier :

- la difficulté ;
- les récompenses ;
- la pression ennemie ;
- l’influence d’Oblivion ;
- l’effacement visuel ou narratif.

### Failles de profondeur

Les **failles noires étoilées** sont des manifestations spatiales permettant de poursuivre une expédition vers des Zones ou des Strates plus profondes.

Elles doivent être perçues comme une conséquence naturelle de l’instabilité des Fragments et de leur proximité croissante avec l’Oubli, pas comme des portails utilitaires posés uniquement pour les besoins de l’interface.

Leur nature exacte peut rester mystérieuse. Le joueur doit pouvoir apprendre leur fonction par l’expérience et leur répétition avant d’en recevoir une explication complète.

### Présence du Village en expédition

Le Village peut envoyer ponctuellement une présence capable de ramener le protagoniste et ce qu’il transporte. Cette présence matérialise le lien entre les Fragments et ce qui demeure encore au Refuge.

Elle n’est pas assimilée au slot d’Écho équipable. Son apparence, son nom et le personnage qui l’envoie ne sont pas encore définis canoniquement.

Sa fonction narrative est néanmoins claire : rappeler qu’au milieu de l’effacement, quelqu’un ou quelque chose attend encore le retour du protagoniste.

## 3.4 Entités primordiales

Les Entités primordiales sont des forces cosmiques liées à des principes fondamentaux de l’existence.

Les humains peuvent les interpréter comme des dieux, mais elles ne sont pas des divinités morales ou religieuses au sens simple.

Seul Oblivion est actuellement défini avec précision.

## 3.5 Oblivion / L’Oubli

**Oblivion** est le nom propre de l’Entité primordiale centrale.

**L’Oubli** désigne le concept français qui lui est associé.

Oblivion est :

- conscient ;
- lié à l’effacement, à la disparition, à l’oubli et à l’impermanence ;
- ancien ;
- non manichéen ;
- opposé à la préservation ;
- ni un démon ;
- ni un guide ;
- ni un mentor ;
- ni un allié.

Oblivion peut être la cause de l’effacement ou le visage conscient d’un processus plus vaste et inévitable. Cette ambiguïté doit rester ouverte.

## 3.6 Relation entre Oblivion et le protagoniste

Au début, le protagoniste ne signifie presque rien pour Oblivion.

Oblivion a déjà vu d’innombrables êtres, héros, civilisations et empires tenter de résister à l’effacement. Ils ont combattu, prié, construit, conquis ou tout sacrifié pour préserver leurs mondes. Tous ont fini par disparaître.

Le protagoniste n’est pas le premier à se dresser contre Oblivion.

Au commencement, Oblivion ne le considère pas comme un rival. Il ne le hait pas et ne le ridiculise pas. Il voit simplement cette résistance comme un nouvel échec attendu dans un cycle sans fin.

Sa position est absolue :

> Tout s’efface.

Oblivion poursuit sa fonction à travers ses Agents et ses manifestations. Ces forces détruisent, consomment ou effacent ce qui reste des Fragments. Oblivion est donc activement antagoniste dans le jeu, même s’il n’est pas moralement mauvais.

À mesure que le protagoniste survit aux expéditions, atteint des Strates plus profondes et continue de rapporter ce qui demeure, Oblivion commence à le remarquer.

Non parce qu’il pourrait vaincre Oblivion.

Non parce qu’il deviendrait l’égal d’une Entité primordiale.

Mais parce qu’une telle persistance est rare.

Le protagoniste devient une anomalie de résilience : une vie qui continue même après avoir compris que le combat ne peut pas être gagné de manière conventionnelle.

À la fin, Oblivion peut reconnaître cette volonté. Cette reconnaissance ne constitue ni une amitié, ni une grâce, ni une conversion.

Oblivion ne change pas de camp.

Oblivion ne devient pas bon.

Oblivion ne cesse pas d’être la force de l’effacement.

Seule sa perception du protagoniste évolue.

La relation finale n’est ni celle d’un héros face à un méchant, ni celle d’un élève face à un mentor. C’est une vie fragile se tenant devant une fonction cosmique et choisissant ce qu’elle laissera derrière elle malgré la certitude de la perte.

## 3.7 Agents d’Oblivion

Les Agents d’Oblivion sont les forces ennemies liées à l’effacement.

Ils peuvent prendre la forme de :

- manifestations ;
- serviteurs ;
- émissaires ;
- êtres corrompus ;
- forces d’effacement ;
- phénomènes hostiles.

Ils permettent de rendre Oblivion présent dans le gameplay sans que l’Entité elle-même soit constamment visible.

## 3.8 Humanité

L’humanité n’est pas le centre de l’univers.

Les êtres humains sont pris dans des processus cosmiques qu’ils n’ont pas créés et qu’ils ne peuvent pas entièrement comprendre.

L’humanité donne cependant à l’histoire son échelle émotionnelle : mémoire, peur, deuil, résistance et héritage.

## 3.9 Protagoniste

Le protagoniste n’est pas choisi au début de l’histoire.

Il devient important par ses actions, leur répétition et son refus d’abandonner ce qui demeure.

Sa caractéristique fondamentale est la résilience, pas la destinée.

## 3.10 Personnages humains

Les personnages humains canoniques sont actuellement limités aux figures du Refuge :

- l’Archiviste ;
- le Reliquaire.

Ils sont à la fois des personnages et des fournisseurs de services.

Aucun autre groupe humain ou personnage nommé n’est canonique tant qu’il n’est pas validé et intégré ici. Les personnages présents dans `IDEES.md`, comme Sabine, restent des pistes.

## 3.11 Objets et concepts

### Équipement

Système principal de construction du personnage.

Catégories canoniques :

- main principale ;
- main secondaire ;
- armure ;
- reliques ;
- Écho.

### Reliques

Sous-catégorie d’équipement comprenant notamment :

- talismans ;
- anneaux ;
- charmes ;
- accessoires ;
- modificateurs passifs.

### Artéfacts

Butin non identifié récupéré pendant les expéditions.

Ils ne peuvent pas être utilisés directement avant leur identification.

```text
Artéfact → Archiviste → équipement utilisable
```

### Perles de mémoire

Ressource dépensable principale.

Elles peuvent notamment être obtenues par la vente d’objets ou d’équipements au Reliquaire et dépensées dans les services définis par le gameplay.

### Résonance

Capacité d’équipement du joueur.

Elle contrôle la progression de puissance et limite le cumul d’objets très puissants.

### Résistance à l’Impermanence

Jauge principale de survie en expédition dans la version Godot actuelle.

Ses règles détaillées sont définies dans `PROJECT_RULES.md`. Elle représente la capacité de l’enveloppe du protagoniste à résister à l’érosion hors du Village.

### Permanence

Statistique d’équipement ralentissant l’érosion par l’Impermanence.

Elle ne signifie pas une immunité absolue et ne supprime pas le caractère temporaire de l’enveloppe.

## 3.12 Lexique officiel

| Terme | Catégorie | Définition |
|---|---|---|
| For What Remains | Titre | Titre du projet et formulation de son thème central. |
| Fragment | Structure du monde | Morceau restant d’un monde séparé de sa dimension d’origine. |
| Région | Structure du monde | Grand niveau, biome ou chapitre jouable à l’intérieur d’un Fragment. |
| Zone | Espace de jeu | Plus petite aire jouable à l’intérieur d’une Région. |
| Strate | Progression | Niveau de profondeur, de danger ou d’intensité. |
| Oblivion | Entité primordiale | Entité consciente liée à l’effacement, à la disparition et à l’impermanence. |
| L’Oubli | Concept | Concept français associé à Oblivion. |
| Agents d’Oblivion | Force ennemie | Forces hostiles liées à Oblivion et à l’effacement. |
| Humanité | Univers | Échelle humaine et émotionnelle de l’histoire. |
| Protagoniste | Personnage | Personnage joueur défini par sa résilience plutôt que par une destinée. |
| Refuge / Village | Hub | Point fonctionnel stable et ancrage émotionnel. |
| Archiviste | Personnage / service | Identifie les Artéfacts et intervient sur la Résonance. |
| Reliquaire | Personnage / service | Marchand échangeant principalement contre des Perles de mémoire. |
| Coffre | Service | Stocke les objets et équipements sécurisés. |
| Équipement | Gameplay | Objet utilisable dans une construction de personnage. |
| Relique | Équipement | Talisman, anneau, charme, accessoire ou modificateur passif. |
| Artéfact | Butin | Objet d’expédition non identifié transformable en équipement. |
| Perle de mémoire | Ressource | Ressource dépensable principale. |
| Résonance | Progression | Capacité d’équipement contrôlant la puissance du joueur. |
| Résistance à l’Impermanence | Survie | Jauge active représentant la résistance de l’enveloppe hors du Village. |
| Permanence | Statistique | Protection d’équipement ralentissant l’érosion. |
| Dissolution | Fin d’expédition | Effacement de l’enveloppe lorsque sa résistance atteint zéro. |
| Tutoriel du Rêve | Introduction | Première séquence jouable guidée par La Voix. |
| La Voix | Système narratif | Voix d’accompagnement du tutoriel et de certains contenus narratifs ; son identité demeure ouverte. |
| Écho | Équipement / présence | Sixième emplacement et créature ou présence distincte du corps du joueur. |
| Faille de profondeur | Progression / monde | Manifestation noire étoilée permettant de poursuivre une expédition vers une profondeur supérieure. |
| Compagnon d’extraction | Progression / narration | Présence liée au Village permettant ponctuellement de sécuriser le butin et de rentrer ; identité et apparence encore ouvertes. |

## 3.13 Questions ouvertes

Ces éléments ne sont pas encore canoniquement définis :

- nombre de Fragments dans une première version complète ;
- nombre de Régions par Fragment ;
- présence obligatoire ou non d’un boss dans chaque Région ;
- familles précises composant les Agents d’Oblivion ;
- forme de gameplay définitive de l’héritage et de la transmission ;
- identité exacte de La Voix ;
- rôle narratif précis des autres Entités primordiales ;
- identité, apparence et origine exacte du compagnon d’extraction ;
- cadence définitive des opportunités d’extraction entre les Zones.

Ils doivent rester dans `IDEES.md` ou être ajoutés comme questions à étudier tant qu’une décision n’est pas validée.

---

# 4. Histoire et narration

## 4.1 Promesse narrative

*For What Remains* raconte l’histoire d’une vie fragile résistant à la disparition dans un univers où la disparition appartient à l’ordre cosmique.

Thème principal :

> Nous ne nous battons pas pour tout conserver. Nous nous battons pour ce qui demeure.

Thème de l’héritage :

> Demeurer ne signifie pas posséder. C’est laisser un chemin à celles et ceux qui viendront après.

## 4.2 Règles d’écriture

### Absence de manichéisme

- Oblivion n’est pas mauvais au sens moral humain.
- L’humanité n’est pas entièrement bonne.
- Le protagoniste n’est pas choisi par une prophétie.
- Le conflit est tragique parce qu’il dépasse la morale humaine.

### Oblivion n’est jamais un mentor

Oblivion ne doit jamais devenir :

- le guide du protagoniste ;
- son mentor ;
- son allié ;
- une entité secrètement bienveillante ;
- l’ami du joueur.

Il peut observer, parler et reconnaître la résilience, mais il demeure Oblivion.

### Antagonisme sans haine

Oblivion s’oppose à l’objectif du joueur parce que sa fonction efface ce que le joueur cherche à préserver.

Il est antagoniste sans être haineux.

Son ton est :

- ancien ;
- calme ;
- absolu ;
- presque las ;
- jamais théâtral.

### Le protagoniste n’est pas spécial au départ

Il commence comme une vie parmi d’innombrables autres.

Il devient important parce qu’il continue.

Sa qualité fondamentale est la résilience.

### La conclusion n’est pas une victoire totale

La fin ne doit jamais affirmer que :

- la mort a été vaincue ;
- Oblivion a été détruit pour toujours ;
- l’univers entier a été sauvé ;
- le courage suffit à abolir une loi cosmique.

Elle doit exprimer que :

- tout ne peut pas être conservé ;
- tout ne doit pas être possédé ;
- quelque chose peut cependant être transmis.

### Préférer le silence à la surexplication

Certaines questions peuvent rester ouvertes.

Ne pas expliquer complètement :

- si Oblivion provoque l’effacement ou l’incarne ;
- la nature de toutes les autres Entités primordiales ;
- l’identité exacte de La Voix ;
- la structure complète des dimensions.

## 4.3 Dialogue d’Oblivion

Le dialogue d’Oblivion doit être :

- rare ;
- calme ;
- ancien ;
- absolu ;
- jamais grandiloquent ;
- jamais proche d’un méchant caricatural ;
- jamais émotionnellement réactif comme un humain.

Oblivion ne devrait pas dire :

> Je vais te tuer.

Il devrait plutôt laisser entendre :

> Tout s’efface. Ce que tu fais n’y changera rien.

## 4.4 Arc du protagoniste

Le protagoniste passe de la préservation à la transmission.

1. Il combat la disparition.
2. Il récupère ce qui peut être sauvé.
3. Il cherche à conserver toujours davantage.
4. Il comprend que tout ne peut pas demeurer.
5. Il choisit ce qui doit être transmis.

Sa progression se mesure par :

- ce qu’il comprend ;
- ce qu’il cesse d’essayer de posséder ;
- ce qu’il choisit de laisser derrière lui.

## 4.5 Évolution de la relation avec Oblivion

### Début

Le protagoniste est insignifiant pour Oblivion.

Oblivion a déjà vu le même schéma : un monde commence à disparaître, ses habitants résistent, quelques figures émergent, puis tout finit par s’effacer.

La résistance du joueur est considérée comme attendue et presque routinière.

Le ton doit évoquer l’inévitabilité, pas la cruauté.

### Milieu

Le protagoniste continue.

Il revient des expéditions, récupère des Artéfacts, survit à des Strates plus profondes et persiste malgré les pertes répétées.

Oblivion commence à remarquer cette persistance.

Ce n’est pas de l’admiration au sens humain. C’est la reconnaissance d’un phénomène rare dans un cycle infini.

Le protagoniste n’est toujours pas une menace pour Oblivion en tant que force cosmique. Il constitue une déviation.

### Fin

Le protagoniste comprend que vaincre entièrement Oblivion n’est pas la véritable réponse.

Le conflit passe de :

> Comment arrêter Oblivion ?

à :

> Que puis-je laisser derrière moi avant que tout s’efface ?

La perception d’Oblivion évolue à ce moment-là.

Non parce que le protagoniste est devenu plus fort que lui, mais parce qu’il a cessé de vouloir tout posséder et choisi la transmission.

### Dynamique finale

Oblivion n’est pas vaincu comme un boss final ordinaire.

Le protagoniste ne brise pas la loi cosmique.

Oblivion demeure Oblivion.

Mais le protagoniste accomplit quelque chose de rare : il oblige une Entité primordiale à être témoin d’une résistance qui ne repose ni sur le déni, ni sur la possession, ni sur la conquête.

Sa victoire, si ce terme convient, n’est pas la survie.

C’est l’héritage.

## 4.6 Structure narrative

### Acte 0 — Tutoriel du Rêve

Fonctions :

- enseigner le déplacement ;
- enseigner le dash ;
- enseigner le combat ;
- enseigner l’attaque chargée ou la supercharge ;
- enseigner la récupération de butin ;
- enseigner le choix entre extraction et poursuite ;
- introduire l’idée d’héritage.

Phrase clé :

> Celles et ceux qui sont venus avant toi peuvent encore guider ton chemin.

L’extraction peut accorder une récompense symbolique si cette direction est conservée.

Continuer mène à un effondrement, une fausse mort ou une dissolution suivie d’un retour.

### Acte 1 — Refuge et premières expéditions

Le joueur apprend à :

- entrer dans les Fragments ;
- explorer les Régions et les Zones ;
- combattre les forces hostiles ;
- récupérer des Artéfacts ;
- revenir au Refuge ;
- résister à Oblivion.

Oblivion reste distant, absolu et personnellement indifférent au protagoniste.

### Acte 2 — Répétition et reconnaissance

Le joueur atteint des Strates plus profondes et récupère des objets plus significatifs.

Il découvre que d’autres mondes et civilisations ont déjà résisté.

Oblivion commence à remarquer sa persistance, et non sa puissance.

### Acte 3 — Échelle cosmique

Le joueur découvre qu’Oblivion n’est pas la seule Entité primordiale.

L’humanité apparaît comme une civilisation fragile parmi beaucoup d’autres.

Le joueur doit ressentir l’échelle et le mystère sans recevoir une encyclopédie complète.

### Acte 4 — Rupture du faux objectif

Le faux objectif consistait à vaincre Oblivion et à tout sauver.

La véritable question devient :

> Que laisseras-tu derrière toi ?

### Acte 5 — Confrontation finale

La conclusion n’est pas une victoire simple sur Oblivion.

C’est une épreuve de compréhension.

Le protagoniste atteint le point où il peut choisir ce qui demeurera.

Oblivion reconnaît la rareté de cette décision sans devenir un allié ni un égal.

## 4.7 Fins possibles

### Fin A — Préserver / accepter

Le joueur accepte que tout ne puisse pas être sauvé, mais préserve quelque chose de significatif.

Tonalité : douce-amère, valide et retenue.

### Fin B — Posséder / consumer

Le joueur cherche à conserver trop de choses ou à posséder ce qui aurait dû être transmis.

Tonalité : tragique, thématiquement erronée mais compréhensible.

### Fin C — Transmettre / héritage

Fin la plus forte thématiquement.

Le joueur choisit de laisser un chemin aux autres.

Il ne vainc pas l’impermanence. Il lui répond.

Phrase canonique :

> Demeurer ne signifie pas posséder. C’est laisser un chemin à celles et ceux qui viendront après.

## 4.8 Directions interdites

Ne pas transformer l’histoire en :

- récit de village confortable ;
- opposition simple entre un héros et un méchant ;
- fantasme de puissance consistant à vaincre un dieu ;
- prophétie de l’élu ;
- tragédie purement nihiliste ;
- histoire où Oblivion devient l’ami du joueur ;
- histoire où tout est sauvé.

---

# 5. Héritage technique de l’ancien prototype

L’ancien document de direction technique n’est pas conservé comme document canonique séparé, car il décrit principalement Unity, l’IMGUI, les prefabs Unity et les cibles de build de l’ancien prototype.

Les principes encore valides sont déjà repris par `PROJECT_RULES.md` :

- préserver la boucle jouable ;
- éviter les réécritures massives non justifiées ;
- séparer gameplay, interface et données ;
- préférer des changements limités et vérifiables ;
- conserver la mémoire du projet avant de supprimer ou fusionner un document ;
- maintenir GitHub comme source de vérité des décisions validées.

Godot est désormais le moteur actif. L’état réel des fonctionnalités et des plateformes prises en charge doit être lu dans `STATUS.md`, jamais déduit de l’ancien prototype Unity.