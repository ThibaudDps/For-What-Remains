# For What Remains — Game Design Document

| | |
|---|---|
| **Version** | 2.0 — 2026-11-21 |
| **Genre** | Roguelite d'action et d'exploration 2D, vue du dessus, monochrome |
| **Plateformes** | Android en priorité, desktop ; contrôle à un doigt, clavier et manette |
| **Moteur** | Godot 4.7, rendu GL Compatibility |
| **Modèle** | Jeu original, à monétiser (modèle à décider) |
| **Langue** | Français d'abord ; localisation FR / EN envisagée |

**Ce document fait foi.** Il ne contient que ce qui est confirmé : décisions créatives, règles validées et état réel du prototype. Toute idée, proposition ou piste non validée est dans `IDEES.md`. Relire ce document en cas de doute sur ce que le jeu *est*.

### Légende des statuts

| Marque | Sens |
|---|---|
| **[CANON]** | Décision créative validée |
| **[RÈGLE]** | Règle de gameplay ou d'implémentation validée |
| **[FAIT]** | Implémenté dans le prototype Godot |

Toute modification d'un élément **[CANON]** exige une validation explicite.

---

## Sommaire

- [1. Vision](#1-vision)
  - [1.1 Définition [CANON]](#11-définition-canon)
  - [1.2 Thème central [CANON]](#12-thème-central-canon)
  - [1.3 Piliers [CANON]](#13-piliers-canon)
  - [1.4 Règle produit [CANON]](#14-règle-produit-canon)
  - [1.5 Hors périmètre [CANON]](#15-hors-périmètre-canon)
  - [1.6 Cible de validation du prototype [CANON]](#16-cible-de-validation-du-prototype-canon)
- [2. Boucle de jeu et structure](#2-boucle-de-jeu-et-structure)
  - [2.1 Boucle principale [CANON]](#21-boucle-principale-canon)
  - [2.2 Structure du monde [CANON]](#22-structure-du-monde-canon)
  - [2.3 Fin de Zone : continuer ou extraire [CANON]](#23-fin-de-zone--continuer-ou-extraire-canon)
  - [2.4 Le Village [CANON]](#24-le-village-canon)
  - [2.5 Tutoriel du Rêve [CANON] — non implémenté](#25-tutoriel-du-rêve-canon--non-implémenté)
  - [2.6 Influence des Régions [CANON] — futur](#26-influence-des-régions-canon--futur)
- [3. Gameplay](#3-gameplay)
  - [3.1 Contrôles](#31-contrôles)
  - [3.2 Combat](#32-combat)
  - [3.3 Résistance à l'Impermanence [RÈGLE]](#33-résistance-à-limpermanence-règle)
  - [3.4 Ennemis et difficulté](#34-ennemis-et-difficulté)
  - [3.5 Équipement](#35-équipement)
  - [3.6 Artéfacts, raretés et identification](#36-artéfacts-raretés-et-identification)
  - [3.7 Résonance [RÈGLE]](#37-résonance-règle)
  - [3.8 Ressources et économie [CANON / RÈGLE]](#38-ressources-et-économie-canon--règle)
  - [3.9 Services du Village](#39-services-du-village)
  - [3.10 Génération des Zones [FAIT]](#310-génération-des-zones-fait)
  - [3.11 Sauvegarde [FAIT]](#311-sauvegarde-fait)
  - [3.12 Écran d'accueil et menus [FAIT]](#312-écran-daccueil-et-menus-fait)
- [4. Univers et lore](#4-univers-et-lore)
  - [4.1 Prémisse [CANON]](#41-prémisse-canon)
  - [4.2 Règles du monde [CANON]](#42-règles-du-monde-canon)
  - [4.3 Oblivion / L'Oubli [CANON]](#43-oblivion--loubli-canon)
  - [4.4 Relation entre Oblivion et le protagoniste [CANON]](#44-relation-entre-oblivion-et-le-protagoniste-canon)
  - [4.5 Humanité et protagoniste [CANON]](#45-humanité-et-protagoniste-canon)
  - [4.6 Personnages [CANON]](#46-personnages-canon)
  - [4.7 Objets et concepts [CANON]](#47-objets-et-concepts-canon)
  - [4.8 Lexique officiel [CANON]](#48-lexique-officiel-canon)
- [5. Narration](#5-narration)
  - [5.1 Promesse narrative [CANON]](#51-promesse-narrative-canon)
  - [5.2 Règles d'écriture [CANON]](#52-règles-décriture-canon)
  - [5.3 Dialogue d'Oblivion [CANON]](#53-dialogue-doblivion-canon)
  - [5.4 Arc du protagoniste [CANON]](#54-arc-du-protagoniste-canon)
  - [5.5 Structure en actes [CANON]](#55-structure-en-actes-canon)
  - [5.6 Fins possibles [CANON]](#56-fins-possibles-canon)
  - [5.7 Directions interdites [CANON]](#57-directions-interdites-canon)
- [6. Direction artistique et audio](#6-direction-artistique-et-audio)
  - [6.1 Principes [CANON]](#61-principes-canon)
  - [6.2 Audio [non spécifié]](#62-audio-non-spécifié)
  - [6.3 Placeholders [RÈGLE]](#63-placeholders-règle)
- [7. Interface et responsive](#7-interface-et-responsive)
  - [7.1 Règles d'interface [RÈGLE]](#71-règles-dinterface-règle)
  - [7.2 Choix d'affichage [décision du 2026-11-21]](#72-choix-daffichage-décision-du-2026-11-21)
  - [7.3 État des interfaces [FAIT]](#73-état-des-interfaces-fait)
- [8. Confirmé, pas encore implémenté](#8-confirmé-pas-encore-implémenté)
- [9. Documents associés](#9-documents-associés)

---

# 1. Vision

## 1.1 Définition **[CANON]**

*For What Remains* est un roguelite narratif d'exploration et d'action en 2D, vu du dessus, pensé autour d'une direction artistique monochrome.

Le joueur quitte le Village pour explorer des **Fragments** : des morceaux de mondes arrachés à leur dimension d'origine et progressivement effacés par **Oblivion**.

Le jeu doit pouvoir être terminé. Il possède un commencement clair, une progression, une conclusion, et une rejouabilité fondée sur les équipements, les constructions de personnage, les routes, les Régions et les Strates.

## 1.2 Thème central **[CANON]**

Le jeu parle de la résistance à l'impermanence, sans nier son caractère inévitable.

> Nous ne nous battons pas pour tout conserver. Nous nous battons pour ce qui demeure.

Phrase de fin :

> Demeurer ne signifie pas posséder. C'est laisser un chemin à celles et ceux qui viendront après.

Le jeu ne raconte pas la victoire définitive sur la disparition. Il demande ce qui mérite d'être sauvé, transmis ou laissé derrière soi quand tout ne peut pas être gardé.

## 1.3 Piliers **[CANON]**

1. **Exploration roguelite** à travers des mondes fragmentés.
2. **Tension d'extraction** : continuer plus profond ou rentrer avec ce qu'on a sauvé.
3. **Constructions évolutives** façonnées par les armes, armures, reliques et Échos.
4. **Direction artistique monochrome** : silhouettes, contraste et texture.
5. **Narration environnementale** sur la mémoire, la disparition et la transmission.

## 1.4 Règle produit **[CANON]**

Une fonctionnalité appartient au jeu seulement si elle soutient au moins un de ces objectifs :

- la boucle d'exploration roguelite ;
- la tension entre continuer et extraire ;
- la rejouabilité des constructions de personnage ;
- la résistance à Oblivion ;
- les thèmes de mémoire, de perte, d'impermanence ou de transmission ;
- la progression fonctionnelle du Village.

Une idée qui ne soutient aucun de ces objectifs reste dans la banque d'idées (IDEES.md) ou appartient à un autre projet.

## 1.5 Hors périmètre **[CANON]**

- simulation de vie confortable ;
- logement ou décoration de maison ;
- agriculture ;
- décoration libre du village ;
- grandes mécaniques de gestion ;
- routines inspirées d'*Animal Crossing* ou de *Stardew Valley* ;
- économie de fabrication complexe sans lien direct avec les expéditions.

Ces pistes peuvent être conservées pour un projet séparé.

## 1.6 Cible de validation du prototype **[CANON]**

Un prototype satisfaisant démontre que :

- la boucle d'expédition est agréable ;
- l'extraction crée une tension réelle ;
- les constructions d'équipement modifient le jeu ;
- le Village soutient la boucle sans devenir le jeu principal ;
- les Régions et les Strates donnent une direction à long terme ;
- le ton narratif est identifiable ;
- les contrôles restent confortables sur appareil mobile.

---

# 2. Boucle de jeu et structure

## 2.1 Boucle principale **[CANON — 2026-11-24]**

1. Se préparer au Village.
2. Partir en expédition dans une **Région** : une seule plaine ouverte, sans salles ni chargements.
3. Descendre **Strate par Strate** dans cette plaine. À chaque Strate, le **front de l'Oubli** avance et ronge le terrain ; combattre les vagues le repousse.
4. Combattre, survivre, récupérer des Perles de mémoire, des Artéfacts et des équipements.
5. À la fin de chaque Strate, le **compagnon de retour** apparaît un court instant : sécuriser tout le butin et rentrer, ou le laisser repartir et descendre plus profond.
6. Au Village : identifier, équiper, stocker, vendre ou améliorer.
7. Repartir : redescendre depuis la Strate 1, avec un équipement différent ou plus puissant.

Chaque expédition pose quatre questions au joueur : *Jusqu'où puis-je descendre ? Que puis-je rapporter avant de me dissoudre ? Mon équipement suffit-il ? Qu'est-ce que l'Oubli est en train d'effacer ?*

> On ne repousse pas l'Oubli : on choisit ce qui reste. Le front gagne toujours. En le repoussant assez longtemps, on arrache un fragment qui devient permanent au Village.

## 2.2 Structure du monde **[CANON]**

```text
Fragment
└── Région (une plaine ouverte)
    └── Strates (profondeurs successives de cette plaine)
```

| Terme | Définition |
|---|---|
| **Fragment** | Morceau restant d'un monde séparé de sa dimension d'origine. Ni une ressource ni une monnaie : la survie brisée et partielle d'un monde plus vaste. Peut contenir plusieurs Régions. |
| **Région** | Le territoire d'une expédition : **une seule plaine ouverte et générée**, avec une identité visuelle, une atmosphère, des familles d'ennemis, un front de l'Oubli propre et un boss final. On ne charge jamais plus d'un terrain par expédition. |
| **Strate** | Niveau de **profondeur et de difficulté** à l'intérieur de la Région, pas un lieu distinct. Descendre d'une Strate fait monter la pression ennemie, le butin, l'avancée du front et la corruption visuelle. |
| **Zone** | *(Terme hérité du modèle salle-par-salle, abandonné le 2026-11-24. N'est plus une unité jouable. Subsiste dans le code — `ZoneGenerator`, `ZonePlan` — en attendant la refonte en plaine ouverte.)* |

**Le front de l'Oubli.** Une ligne visible avance en continu depuis les bords et efface le terrain (tuiles noires) ; l'aire jouable rétrécit. Nettoyer une vague d'ennemis repousse le front, mais **chaque vague le repousse moins que la précédente** : on gagne du sursis, jamais la partie. Toucher le front n'est pas une dissolution immédiate — l'érosion s'emballe.

**Gain de terrain entre les runs.** Le recul du front est mémorisé par Région d'une expédition à l'autre. Repousser des Strates fait reculer le front durablement ; une dissolution ne punit pas davantage (le front reste où il était) ; l'Oubli le fait avancer un peu à chaque expédition, quoi qu'il arrive. On redescend toujours depuis la Strate 1 : l'acquis est au Village, jamais sur le terrain.

**Boss.** La dernière Strate d'une Région s'atteint en repoussant le front à sa limite sur plusieurs expéditions. L'Oubli y envoie son champion. Le vaincre reprend la Région pour de bon et ouvre la suivante. Les boss sont donc rares et signifiants.

## 2.3 Fin de Strate : rentrer ou descendre **[CANON — 2026-11-24]**

Le choix appartient au monde, pas à l'interface. Pas de modale, pas de bouton CONTINUER, pas de portail.

> L'extraction n'est pas un bouton : c'est quelqu'un qui est venu te chercher, et qui ne t'attendra pas.

**Le compagnon de retour.** À la fin de chaque Strate, une monture de retour liée au Village apparaît dans la plaine — un animal iconique, monture plutôt que créature abstraite (références : la secrète de Monster Hunter Wilds, un chocobo, un âne ; **identité à définir**). Le joueur le rejoint, monte, et **sécurise tout son butin en rentrant au Village**. C'est la seule extraction du jeu.

**Sa fenêtre de départ.** Le compagnon ne reste qu'un court instant, puis **repart de lui-même**, par peur d'être pris par la corruption. Ce délai est la fenêtre de décision : il n'y a pas de compte à rebours affiché, c'est le compagnon qui s'éloigne et finit par disparaître. Une fois parti, il ne revient qu'à la fin de la Strate suivante.

**Descendre.** Laisser le compagnon repartir, c'est choisir la profondeur : la Strate suivante s'enchaîne, plus dense, plus corrompue, front plus avancé. Aucune confirmation, aucun objet à franchir — le choix se fait en ne montant pas.

**Pas de dons de fin de Strate.** La récompense d'une Strate franchie n'est pas un nouveau système de bonus : c'est le butin transporté, et le risque croissant de le perdre. Toute montée en puissance durable passe par le Village (identification, équipement, Résonance, améliorations).

```text
Strate franchie
      ↓
Le compagnon apparaît un court instant
   ├── le rejoindre → sécuriser tout le butin, retour au Village
   └── le laisser partir → descendre d'une Strate (plus dur, plus corrompu)
```

**État actuel [FAIT] :** le jeu utilise encore une fenêtre modale (EXPLORER / EXTRAIRE / CONTINUER) et une génération salle-par-salle. Le compagnon, le front de l'Oubli et la plaine ouverte ne sont pas implémentés — c'est le prochain chantier.

## 2.4 Le Village **[CANON]**

Le Village (appelé aussi Refuge dans certains textes) est un point stable et fonctionnel. Il n'est ni un jeu de vie confortable ni un système de gestion. Il sert à :

- récupérer après une expédition ;
- sécuriser les objets rapportés ;
- identifier les Artéfacts ;
- gérer l'équipement ;
- améliorer les systèmes de progression ;
- préparer l'expédition suivante ;
- révéler des éléments narratifs ;
- représenter émotionnellement ce qui demeure.

Il est momentanément préservé de l'Impermanence : aucune érosion active n'y est appliquée. Les services sont détaillés en §3.9.

## 2.5 Tutoriel du Rêve **[CANON]** — non implémenté

Première expérience, guidée par **La Voix**. Elle enseigne le déplacement, le dash, l'attaque automatique, la supercharge, la récupération de butin et le choix entre extraire et continuer. Elle doit être perçue comme le début de l'histoire, pas comme une succession de fenêtres.

Phrase clé : *« Celles et ceux qui sont venus avant toi peuvent encore guider ton chemin. »*

L'extraction peut accorder une récompense symbolique. Continuer mène à un effondrement, une fausse mort ou une dissolution suivie d'un retour.

## 2.6 Influence des Régions **[CANON]** — futur

Les Régions peuvent progressivement réagir à l'historique des expéditions : composition des ennemis, routes disponibles, tables de butin, événements, intensité visuelle de l'effacement, conclusions propres. Ce système n'est pas indispensable au premier prototype et ne doit pas être présenté comme implémenté.

---

# 3. Gameplay

## 3.1 Contrôles

**Principes [CANON] :** action-RPG 2D, contrôle pensé d'abord pour le mobile, systèmes lisibles et compatibles avec de courtes sessions. Un seul doigt suffit.

**Tactile [FAIT] :**
- joystick flottant invisible au repos : zone morte, amplitude progressive, ancre qui suit le doigt ;
- swipe court et rapide dans la zone de déplacement : dash ;
- maintien immobile de 0,5 s : prépare la super attaque, le relâchement la déclenche ;
- aucun bouton ni tap d'attaque manuelle : l'attaque est exclusivement automatique ;
- tap court sur un service à portée : l'ouvre ;
- une modale ouverte bloque déplacement, dash, supercharge et interactions du monde, et consomme les touchers ;
- le HUD (Sac, Journal, exploration, extraction, menu) est un rail de boutons en bas, séparé du monde.

**Clavier [FAIT] :** déplacement, dash (Espace), interaction avec les services (E), supercharge (F), inventaire (Tab), Échap pour quitter toute interface.

**Manette [FAIT] :** navigation des menus (le premier appui directionnel révèle le premier contrôle visible), déplacement, attaque, dash et super ; le bouton Sud/A ferme les modales.

## 3.2 Combat

**Canon [CANON] :**
- attaques automatiques à courte portée ;
- dash pour la mobilité, l'esquive et la création d'ouvertures, avec ses propres limites pour éviter la répétition permanente ;
- attaque chargée ou supercharge ;
- rôles ennemis immédiatement lisibles ;
- retours visuels, sonores et haptiques compatibles avec le mobile.

Le combat reste simple à comprendre, précis dans ses retours et assez flexible pour des constructions distinctes.

**Mécaniques en place [FAIT] :** ciblage automatique de l'ennemi le plus proche, attaque normale automatique quand une cible est à portée, dash offensif avec invincibilité, super attaque, stun, recul, tremblement de caméra, ralenti, trois rôles ennemis (normal, tank, distance). Quand la Zone ne compte plus qu'un ennemi, un anneau fléché autour du joueur indique sa direction.


## 3.3 Résistance à l'Impermanence **[RÈGLE]**

L'Impermanence est la force qui érode progressivement toute enveloppe quittant le Village. Elle est le système principal de survie en expédition et justifie la profondeur, l'équipement, la Résonance et le retour au Village.

**Règles canoniques :**
- dans les Régions et les Strates, la jauge active est la **Résistance à l'Impermanence**, qui remplace les points de vie comme lecture principale du joueur ;
- la jauge existe toujours et commence pleine, même avec `0` Permanence ;
- la **Permanence** est une statistique d'équipement qui ralentit l'érosion ; `0 Permanence` signifie aucune protection supplémentaire, jamais une dissolution immédiate ;
- la Résistance diminue sous l'effet des attaques reçues **et** d'une érosion naturelle liée au temps passé hors du Village ;
- le dash, le déplacement, l'attaque normale, la supercharge et les autres actions volontaires ne consomment aucune Résistance ; le dash reste limité uniquement par sa recharge et son invincibilité ;
- à zéro, ce n'est pas une mort classique : l'enveloppe se **dissout** et son écho est ramené au Village ;
- la dissolution termine l'expédition et fait perdre le transporté selon les règles du run ; l'état durable déjà sécurisé est conservé ;
- une nouvelle expédition restaure entièrement la jauge ; un changement de Zone ne la restaure pas ;
- l'érosion est continue dans le temps, jamais une perte forfaitaire au changement de Zone : terminer vite une Zone protège donc indirectement ;
- plus la Strate est profonde, plus la proximité de l'Oubli augmente le taux d'érosion ;
- les équipements identifiés peuvent augmenter la résistance maximale, ajouter de la Permanence ou offrir d'autres protections ;
- la Résonance permet d'équiper davantage d'objets et devient un moyen indirect d'aller plus profond ;
- la puissance offensive protège indirectement en réduisant le temps des rencontres ;
- la **Vie** reste un concept narratif secondaire, réservé à des séquences exceptionnelles au Village ; ce n'est pas une mécanique active.

**Vocabulaire de jeu :** `dissolution`, `effacement`, `érosion`, `retour au Village`. Éviter `mort`, `succomber` et tout vocabulaire biologique pour décrire l'Impermanence.

**Valeurs du premier prototype** (paramètres de playtest, éditables dans des ressources de balance) :

| Élément | Valeur |
|---|---:|
| Résistance maximale | 100 |
| Résistance au début d'une expédition | 100 |
| Permanence sans équipement | 0 |
| Récupération automatique entre les Zones | aucune |
| Coût du dash et des actions volontaires | aucun |

| Strate | Érosion par seconde | Perte théorique en 3 min |
|---|---:|---:|
| 1 | 0,08 | 14,4 |
| 2 | 0,12 | 21,6 |
| 3 | 0,18 | 32,4 |
| 4 | 0,27 | 48,6 |
| 5 | 0,40 | 72 |
| 6 | 0,60 | 108 |

```text
multiplicateur_erosion = 100.0 / (100.0 + permanence)
erosion_finale = erosion_de_strate * multiplicateur_erosion
```

| Permanence | Érosion reçue |
|---:|---:|
| 0 | 100 % |
| 20 | 83,3 % |
| 50 | 66,7 % |
| 100 | 50 % |

**Quand l'érosion est active :** uniquement quand l'expédition est réellement jouable. Elle est suspendue au Village, pendant une pause réelle, durant les transitions et chargements, après le déclenchement de la dissolution et lorsqu'une interface imposée empêche le joueur d'agir.

**Cible de ressenti :** sans équipement spécialisé, la Strate 1 permet trois Zones confortables et une quatrième tendue mais possible ; la Strate 3 commence à former un mur qui demande de meilleurs équipements et plus de Résonance.

**Mesures de playtest à enregistrer :** durée du run, durée par Zone, Strate maximale, perte par érosion, perte par attaques, Permanence équipée, cause de fin.

**Hors périmètre du chantier :** mécanique active de Vie, résurrection, seconde jauge de survie, coût d'Impermanence pour une action du joueur, checkpoint.

**État [FAIT] :** les points de vie servent encore de jauge active et déclenchent la séquence de défaite existante : le personnage cesse d'agir, se réduit et disparaît pendant 0,85 s, la fenêtre apparaît après 0,55 s, le bouton `RETOUR AU VILLAGE` déclenche un fondu au blanc. Les Artéfacts portés sont perdus ; Perles, équipement, Coffre et Résonance sont conservés. Le texte et la cause de cette séquence sont à remplacer par l'Impermanence.

**Décision [RÈGLE] — pas de checkpoint d'expédition.** Avec les boss et la progression narrative à venir, reprendre au dernier jalon ferait avancer la structure trop vite et affaiblirait la boucle. La dissolution reste un retour au Village : les Artéfacts transportés sont perdus, la progression sécurisée est conservée, la prochaine expédition est une nouvelle tentative.

## 3.4 Ennemis et difficulté

**Rôles [FAIT] :**
- **normal** : poursuit et frappe au contact ;
- **tank** : lent, 5 PV ;
- **distance** : 2 PV, tire des projectiles interceptés par le joueur ou les murs.

**Compositions par Strate [FAIT] :**

| Strate | Composition |
|---|---|
| 1 | trois normaux |
| 2 | trois normaux et un tireur |
| 3 | quatre normaux renforcés, un tireur et un tank |

Une Strate change toutes les trois Zones dans la Région prototype. Le nombre d'ennemis est borné et la santé augmente par Strate. L'équilibrage est à rendre piloté par les données.

**Agents d'Oblivion [CANON] :** manifestations, serviteurs, émissaires, êtres corrompus, forces d'effacement, phénomènes hostiles. Ils rendent Oblivion présent dans le gameplay sans que l'Entité soit constamment visible. Les familles précises restent à définir.

## 3.5 Équipement

**Principe [CANON] :** l'identité d'une construction vient de l'équipement, pas d'un arbre de compétences massif.

**Six emplacements [CANON] :** main principale, main secondaire, armure, première relique, seconde relique, Écho. Le calcul d'équilibrage considère 5 slots majeurs ; l'Écho est réservé à une logique future de compagnon.

**Catégories [CANON] :**
- armes de main principale ;
- armes secondaires ou outils de main secondaire ;
- armures ;
- reliques : talismans, anneaux, charmes, accessoires, modificateurs passifs (le mot désigne une catégorie, pas un objet sacré) ;
- Échos : compagnons ou présences équipables, distincts du corps du joueur.

**L'équipement doit modifier de façon perceptible :** le comportement offensif, la portée, le rythme d'attaque, la mobilité ou la défense, la résistance à l'Impermanence, les synergies, et à terme la silhouette et la posture.

**Implémentation [FAIT] :** statistiques Puissance, Vitalité et Hâte (appelée Célérité dans le backlog), valeur de vente, coût de Résonance, compatibilités par famille, remplacement d'un objet équipé, refus expliqué par compatibilité ou Résonance. Les bonus s'appliquent aux dégâts, aux points de vie et à la cadence. Quatre objets de test éditables sous `resources/items/equipment/`.

**À faire :** Permanence et bonus de résistance (la Vitalité devra être requalifiée avec la Résistance), davantage d'objets, équilibrage.

## 3.6 Artéfacts, raretés et identification

**Flux [CANON] :**

```text
Artéfact non identifié → extraction sûre → Archiviste → équipement utilisable → équiper, stocker ou vendre
```

Les Artéfacts sont du butin potentiel, inutilisables avant identification. Ils ne sont jamais des pickups au sol : ils sont accordés comme récompense de loot après la mort d'un ennemi. Les Perles de mémoire, elles, peuvent apparaître au sol.

**Raretés [RÈGLE].** La rareté représente le degré de persistance d'un objet face à l'effacement. Le jeu étant monochrome, elle n'est jamais communiquée uniquement par la couleur : chaque rang a une forme lisible, même sans texte.

| Rareté | Forme | Lecture | Résonance | Revente |
|---|---|---|---:|---:|
| Commun | Carré | Objet simple, stable, peu altéré | 2 | 3 Perles |
| Inhabituel | Losange | Moins courant, légèrement marqué mais sobre | 4 | 8 Perles |
| Rare | Cercle ou anneau | Difficile à retrouver, plus mystérieux | 8 | 18 Perles |
| Ancien | Étoile simple à quatre branches | A survécu au temps, chargé en mémoire | 12 | 150 Perles |
| Éthéré | Halo brisé, cercle incomplet ou symbole abstrait presque effacé | Presque détaché du monde physique | 20 | 350 Perles |

**Tirages [RÈGLE] :**
- le tirage d'obtention et le tirage de rareté sont deux décisions séparées ; drop d'Artéfact : 20 % ;
- la Strate modifie uniquement les poids de rareté : le Commun devient moins dominant, Ancien puis Éthéré deviennent possibles, sans jamais garantir un rang élevé ;
- le nombre d'objets possédés, équipés ou stockés ne modifie jamais ces probabilités ;
- la rareté cachée est fixée au moment du loot et conservée jusqu'à l'identification ;
- les tirages acceptent une valeur déterministe dans les tests.

| Strate | Commun | Inhabituel | Rare | Ancien | Éthéré |
|---|---:|---:|---:|---:|---:|
| 1 | 84 % | 15 % | 1 % | 0 % | 0 % |
| 2 | 79 % | 18,5 % | 2,3 % | 0 % | 0 % |
| 3 | 74 % | 22 % | 3,6 % | 0 % | 0 % |
| 4 | 69 % | 25,5 % | 4,9 % | 0,35 % | 0 % |
| 5 | 64 % | 29 % | 6,2 % | 0,7 % | 0 % |
| 6 | 59 % | 32,5 % | 7,5 % | 1,05 % | 0,12 % |

**Identification [RÈGLE] :**
- l'Archiviste identifie contre un coût fixe de **5 Perles** ; le coût ne révèle jamais la rareté, ne dépend jamais du nombre d'équipements possédés ;
- avant identification, l'interface ne révèle ni type, ni rareté, ni forme, ni signature, ni coût : tous les Artéfacts non identifiés partagent une présentation générique, regroupés dans un seul slot avec compteur ;
- l'Archiviste consolide tous les Artéfacts possédés, Sac et Coffre compris ;
- `IDENTIFIER` en traite un ; `TOUT IDENTIFIER` traite la série tant que Perles et place le permettent ;
- l'équipement identifié hérite du rang de l'Artéfact et reçoit des bonus cohérents ;

## 3.7 Résonance **[RÈGLE]**

La Résonance est la capacité d'équipement : un budget de construction qui limite les pièces puissantes portées en même temps, empêche l'usage trop précoce des objets de haut niveau et crée une progression durable. Elle doit rester lisible et anticipable, jamais une statistique de lore vague. La Résonance de départ est de 2.

| Palier | Capacité | Coût en Perles |
|---|---:|---:|
| Départ | 2 | 0 |
| 1 | 4 | 50 |
| 2 | 8 | 200 |
| 3 | 14 | 450 |
| 4 | 24 | 800 |
| 5 | 40 | 1 300 |
| 6 | 60 | 2 000 |
| 7 | 80 | 3 200 |
| 8 | 100 | 5 000 |

Un équipement Éthéré complet sur 5 slots représente 100 de Résonance. Les coûts élevés sont portés par les améliorations de Résonance et la valeur des objets rares. Le verrouillage des paliers par boss de zone est prévu, non implémenté.

## 3.8 Ressources et économie **[CANON / RÈGLE]**

- **Perles de mémoire** : ressource dépensable principale (`Memory Pearls` dans les données). Obtenues au sol et par la vente au Reliquaire.
- **Artéfacts** : butin non identifié.
- **Équipements** : objets identifiés et utilisables.
- Aucune monnaie supplémentaire sans problème de conception précis à résoudre.
- Les premiers coûts restent accessibles pour préserver le plaisir du loot.
- Les Perles au sol sont attirées progressivement quand le joueur entre dans un rayon de proximité.
- Les Perles sont transportées puis sécurisées ; la séparation transporté / durable reste à finaliser.

## 3.9 Services du Village

| Service | Rôle | État |
|---|---|---|
| **Archiviste** | Identifie les Artéfacts, améliore la Résonance, peut révéler des informations sur les objets, les mondes ou ce qui a été perdu | [FAIT] identification unitaire et groupée, amélioration de Résonance |
| **Reliquaire** | Achète les objets ou équipements dont le joueur ne veut plus, contre des Perles ; peut vendre si une fonction claire est définie. Le nom ne limite pas le service aux reliques | [FAIT] panier, annulation, vente confirmée |
| **Coffre** | Stocke Artéfacts et équipements sécurisés ; distingue ce qui appartient durablement au joueur de ce qui est transporté | [FAIT] dépôt et retrait, capacité commune de 18 slots (24 en portrait) |
| **Lancement d'expédition** | Point ou service pour partir | [FAIT] |

Les trois stations sont des objets du Hub, avec interaction par proximité puis `E` ou toucher ; elles sont masquées et désactivées pendant l'expédition. Une seule scène de fenêtre partagée ouvre directement le service concerné. Les améliorations futures du Village doivent rester liées à la puissance d'expédition, à l'accès aux Régions ou à la progression narrative.

## 3.10 Génération des Zones **[FAIT]**

- ressources éditables `WorldFragmentDefinition` et `WorldRegionDefinition` ;
- contrat runtime `ZoneRequest` : identité, index, Strate, seed, taille de génération ;
- seed stable dérivée de la Région et de l'index de Zone ; progression d'une Strate toutes les trois Zones pour la Région prototype ;
- plan abstrait déterministe : terrain, décor, spawn joueur, rencontre finie, Perles, sortie ;
- grille de 40 × 24 cellules (960 placements par Zone), convertie par un `TileMapLayer` qui n'intervient pas dans les règles de génération ;
- TileSet des Ruines : atlas 4 × 3, tuiles sources 16 × 16, rendu pixel-perfect ×2 ;
- bords sombres et infranchissables, collisions calées sur la grille ;
- intitulé de Région et de Zone affiché trois secondes à l'arrivée.

**À faire :** salles et chemins plus riches, boss, progression narrative.

## 3.11 Sauvegarde **[FAIT]**

- fichier JSON versionné sous `user://`, qui ignore un fichier invalide ou d'une version inconnue ;
- chargement au démarrage puis retour systématique au Village, sans reprise d'expédition en cours ;
- persistance : Perles, Sac, Coffre, équipement, Résonance, Artéfacts sécurisés et présents au Village ;
- exclusion des Artéfacts transportés, pour que dissolution et extraction anticipée gardent leurs conséquences ;
- sauvegarde automatique après chaque changement de progression durable, et bouton `SAUVEGARDER` dans Pause ;
- indicateur bref en haut à gauche à chaque sauvegarde.

## 3.12 Écran d'accueil et menus **[FAIT]**

- fond blanc, titre `FOR WHAT REMAINS` sur deux lignes ;
- actions : `NOUVELLE PARTIE`, `CHARGER PARTIE` (indisponible sans sauvegarde), `OPTIONS` ;
- nouvelle partie immédiate sans sauvegarde, confirmation explicite avant d'effacer une partie existante ;
- Options : page `CONTRÔLES` ; placeholders désactivés pour Audio, Affichage et Accessibilité ;
- jeu en pause tant que l'accueil est affiché ; fermeture par fondu au blanc, identique au retour après dissolution ;
- Échap quitte toute interface modale ; une modale ouverte empêche d'en ouvrir une autre ; les Options ouvertes depuis Pause reviennent à la partie.

---

# 4. Univers et lore

## 4.1 Prémisse **[CANON]**

Des mondes sont arrachés à leur dimension d'origine. Ce qui subsiste devient un **Fragment**. Le joueur explore ces Fragments pour récupérer ce qui peut encore être préservé avant leur effacement complet. **Oblivion** est lié à ce processus de disparition, d'effacement et d'impermanence.

## 4.2 Règles du monde **[CANON]**

- plusieurs mondes et dimensions existent ;
- un monde peut être partiellement séparé de sa dimension d'origine ;
- l'effacement est un processus cosmique, pas une simple invasion militaire ;
- Oblivion est lié à ce processus ;
- les êtres humains vivent une loi cosmique comme une catastrophe personnelle ;
- tout ne peut pas être sauvé.

## 4.3 Oblivion / L'Oubli **[CANON]**

**Oblivion** est le nom propre de l'Entité primordiale centrale. **L'Oubli** est le concept français associé.

Oblivion est conscient, lié à l'effacement, à la disparition, à l'oubli et à l'impermanence ; ancien ; non manichéen ; opposé à la préservation. Il n'est ni un démon, ni un guide, ni un mentor, ni un allié. Il peut être la cause de l'effacement ou le visage conscient d'un processus plus vaste et inévitable : cette ambiguïté reste ouverte.

**Entités primordiales :** forces cosmiques liées à des principes fondamentaux de l'existence. Les humains peuvent les prendre pour des dieux, mais elles ne sont pas des divinités morales ou religieuses au sens simple. Seul Oblivion est défini avec précision.

**Agents d'Oblivion :** voir §3.4.

## 4.4 Relation entre Oblivion et le protagoniste **[CANON]**

**Au début**, le protagoniste ne signifie presque rien pour Oblivion. Il a vu d'innombrables êtres, héros, civilisations et empires tenter de résister à l'effacement : tous ont fini par disparaître. Il ne hait pas le protagoniste et ne le ridiculise pas : il voit sa résistance comme un nouvel échec attendu dans un cycle sans fin. Sa position est absolue : *« Tout s'efface. »*

**Au milieu**, le protagoniste continue. Il revient des expéditions, récupère des Artéfacts, survit à des Strates plus profondes. Oblivion remarque cette persistance : pas de l'admiration au sens humain, la reconnaissance d'un phénomène rare. Le protagoniste n'est pas une menace pour une force cosmique, il est une **anomalie de résilience**.

**À la fin**, le protagoniste comprend que vaincre Oblivion n'est pas la vraie réponse. Le conflit passe de *« Comment arrêter Oblivion ? »* à *« Que puis-je laisser derrière moi avant que tout s'efface ? »* La perception d'Oblivion évolue, non parce que le protagoniste est devenu plus fort, mais parce qu'il a cessé de vouloir tout posséder et choisi la transmission. Oblivion ne change pas de camp, ne devient pas bon, ne cesse pas d'être la force de l'effacement.

Oblivion n'est pas vaincu comme un boss final ordinaire. Le protagoniste ne brise pas la loi cosmique ; il oblige une Entité primordiale à être témoin d'une résistance qui ne repose ni sur le déni, ni sur la possession, ni sur la conquête. Sa victoire, si le mot convient, n'est pas la survie : c'est l'héritage.

## 4.5 Humanité et protagoniste **[CANON]**

**Humanité.** Elle n'est pas le centre de l'univers. Les humains sont pris dans des processus cosmiques qu'ils n'ont pas créés et ne peuvent pas entièrement comprendre. Elle donne à l'histoire son échelle émotionnelle : mémoire, peur, deuil, résistance, héritage.

**Protagoniste.** Il n'est pas choisi au début. Il devient important par ses actions, leur répétition et son refus d'abandonner ce qui demeure. Sa qualité fondamentale est la résilience, pas la destinée. Visuellement : une petite silhouette noire au masque blanc permanent (voir IDEES.md, « Silhouette évolutive »).

## 4.6 Personnages **[CANON]**

Les personnages humains canoniques se limitent aux figures du Village, à la fois personnages et fournisseurs de services :

- **l'Archiviste** ;
- **le Reliquaire**.

Aucun autre groupe humain ou personnage nommé n'est canonique tant qu'il n'est pas validé. **La Voix** (voix d'accompagnement du tutoriel et de certains contenus narratifs) a une identité qui demeure ouverte.

## 4.7 Objets et concepts **[CANON]**

- **Équipement** : système principal de construction du personnage.
- **Reliques** : talismans, anneaux, charmes, accessoires, modificateurs passifs.
- **Artéfacts** : butin non identifié ; `Artéfact → Archiviste → équipement utilisable`.
- **Perles de mémoire** : ressource dépensable principale.
- **Résonance** : capacité d'équipement, contrôle la progression de puissance et limite le cumul d'objets très puissants.
- **Résistance à l'Impermanence** : jauge principale de survie en expédition.
- **Permanence** : statistique d'équipement ralentissant l'érosion ; ni immunité absolue, ni suppression du caractère temporaire de l'enveloppe.
- **Faille de profondeur** et **compagnon d'extraction** : voir §2.3.

## 4.8 Lexique officiel **[CANON]**

| Terme | Catégorie | Définition |
|---|---|---|
| For What Remains | Titre | Titre du projet et formulation de son thème central |
| Fragment | Structure du monde | Morceau restant d'un monde séparé de sa dimension d'origine |
| Région | Structure du monde | Grand niveau, biome ou chapitre jouable à l'intérieur d'un Fragment |
| Zone | Espace de jeu | Plus petite aire jouable à l'intérieur d'une Région |
| Strate | Progression | Niveau de profondeur, de danger ou d'intensité |
| Oblivion | Entité primordiale | Entité consciente liée à l'effacement et à l'impermanence |
| L'Oubli | Concept | Concept français associé à Oblivion |
| Agents d'Oblivion | Force ennemie | Forces hostiles liées à l'effacement |
| Humanité | Univers | Échelle humaine et émotionnelle de l'histoire |
| Protagoniste | Personnage | Défini par sa résilience plutôt que par une destinée |
| Village / Refuge | Hub | Point fonctionnel stable et ancrage émotionnel (le code et l'interface disent Village) |
| Archiviste | Personnage / service | Identifie les Artéfacts, intervient sur la Résonance |
| Reliquaire | Personnage / service | Marchand échangeant contre des Perles de mémoire |
| Coffre | Service | Stocke les objets et équipements sécurisés |
| Équipement | Gameplay | Objet utilisable dans une construction |
| Relique | Équipement | Talisman, anneau, charme, accessoire ou modificateur passif |
| Artéfact | Butin | Objet d'expédition non identifié, transformable en équipement |
| Perle de mémoire | Ressource | Ressource dépensable principale |
| Résonance | Progression | Capacité d'équipement contrôlant la puissance du joueur |
| Résistance à l'Impermanence | Survie | Jauge active de l'enveloppe hors du Village |
| Permanence | Statistique | Protection d'équipement ralentissant l'érosion |
| Dissolution | Fin d'expédition | Effacement de l'enveloppe quand sa résistance atteint zéro |
| Tutoriel du Rêve | Introduction | Première séquence jouable guidée par La Voix |
| La Voix | Système narratif | Voix d'accompagnement ; identité ouverte |
| Écho | Équipement / présence | Sixième emplacement ; créature ou présence distincte du corps du joueur |
| Faille de profondeur | Progression / monde | Manifestation noire étoilée permettant de poursuivre vers une profondeur supérieure |
| Compagnon d'extraction | Progression / narration | Présence liée au Village permettant de sécuriser le butin et de rentrer ; forme ouverte |

---

# 5. Narration

## 5.1 Promesse narrative **[CANON]**

*For What Remains* raconte l'histoire d'une vie fragile résistant à la disparition dans un univers où la disparition appartient à l'ordre cosmique. Deux thèmes : celui du jeu (*Nous ne nous battons pas pour tout conserver…*) et celui de l'héritage (*Demeurer ne signifie pas posséder…*).

## 5.2 Règles d'écriture **[CANON]**

- **Pas de manichéisme.** Oblivion n'est pas mauvais au sens moral humain ; l'humanité n'est pas entièrement bonne ; le protagoniste n'est pas choisi par une prophétie. Le conflit est tragique parce qu'il dépasse la morale humaine.
- **Oblivion n'est jamais un mentor.** Ni guide, ni allié, ni entité secrètement bienveillante, ni ami du joueur. Il peut observer, parler et reconnaître la résilience, mais il demeure Oblivion.
- **Antagonisme sans haine.** Il s'oppose au joueur parce que sa fonction efface ce que le joueur préserve. Son ton : ancien, calme, absolu, presque las, jamais théâtral.
- **Le protagoniste n'est pas spécial au départ.** Une vie parmi d'innombrables autres. Il devient important parce qu'il continue.
- **La conclusion n'est pas une victoire totale.** Elle ne dit jamais que la mort est vaincue, qu'Oblivion est détruit pour toujours, que l'univers est sauvé ou que le courage abolit une loi cosmique. Elle dit que tout ne peut pas être conservé, que tout ne doit pas être possédé, que quelque chose peut cependant être transmis.
- **Préférer le silence à la surexplication.** Rester ouvert sur : si Oblivion provoque l'effacement ou l'incarne ; la nature des autres Entités primordiales ; l'identité de La Voix ; la structure complète des dimensions.

## 5.3 Dialogue d'Oblivion **[CANON]**

Rare, calme, ancien, absolu, jamais grandiloquent, jamais proche d'un méchant caricatural, jamais émotionnellement réactif comme un humain.

Il ne dirait pas : *« Je vais te tuer. »* Il laisserait plutôt entendre : *« Tout s'efface. Ce que tu fais n'y changera rien. »*

## 5.4 Arc du protagoniste **[CANON]**

Le protagoniste passe de la préservation à la transmission :

1. il combat la disparition ;
2. il récupère ce qui peut être sauvé ;
3. il cherche à conserver toujours davantage ;
4. il comprend que tout ne peut pas demeurer ;
5. il choisit ce qui doit être transmis.

Sa progression se mesure à ce qu'il comprend, ce qu'il cesse d'essayer de posséder, ce qu'il choisit de laisser derrière lui.

## 5.5 Structure en actes **[CANON]**

| Acte | Contenu |
|---|---|
| **0 — Tutoriel du Rêve** | Enseigne déplacement, dash, combat, supercharge, récupération de butin, choix extraire / continuer ; introduit l'idée d'héritage. L'extraction peut accorder une récompense symbolique ; continuer mène à un effondrement, une fausse mort ou une dissolution suivie d'un retour |
| **1 — Village et premières expéditions** | Entrer dans les Fragments, explorer Régions et Zones, combattre, récupérer des Artéfacts, revenir, résister. Oblivion reste distant, absolu, indifférent |
| **2 — Répétition et reconnaissance** | Strates plus profondes, objets plus significatifs ; d'autres mondes et civilisations ont déjà résisté. Oblivion remarque la persistance, pas la puissance |
| **3 — Échelle cosmique** | Oblivion n'est pas la seule Entité primordiale ; l'humanité est une civilisation fragile parmi beaucoup. Sentir l'échelle et le mystère sans encyclopédie |
| **4 — Rupture du faux objectif** | Le faux objectif était de vaincre Oblivion et de tout sauver. La vraie question : *« Que laisseras-tu derrière toi ? »* |
| **5 — Confrontation finale** | Pas une victoire simple : une épreuve de compréhension. Le protagoniste choisit ce qui demeurera ; Oblivion reconnaît la rareté de cette décision sans devenir un allié ni un égal |

## 5.6 Fins possibles **[CANON]**

| Fin | Sens | Tonalité |
|---|---|---|
| **A — Préserver / accepter** | Le joueur accepte que tout ne puisse pas être sauvé mais préserve quelque chose de significatif | Douce-amère, valide, retenue |
| **B — Posséder / consumer** | Le joueur conserve trop ou possède ce qui aurait dû être transmis | Tragique, thématiquement erronée mais compréhensible |
| **C — Transmettre / héritage** | Le joueur laisse un chemin aux autres. Il ne vainc pas l'impermanence, il lui répond | La plus forte thématiquement |

Phrase canonique de la fin C : *« Demeurer ne signifie pas posséder. C'est laisser un chemin à celles et ceux qui viendront après. »*

## 5.7 Directions interdites **[CANON]**

Ne pas transformer l'histoire en : récit de village confortable ; opposition simple héros / méchant ; fantasme de puissance consistant à vaincre un dieu ; prophétie de l'élu ; tragédie purement nihiliste ; histoire où Oblivion devient l'ami du joueur ; histoire où tout est sauvé.

---

# 6. Direction artistique et audio

## 6.1 Principes **[CANON]**

Direction monochrome centrée sur les silhouettes, le contraste et la texture. La couleur n'est jamais le seul porteur d'une information (la rareté passe par la forme). Aucune interface n'utilise de noir pur là où les règles de rareté s'appliquent. Les textes d'interface sont noirs ou blancs avec un contraste garanti.

## 6.2 Audio **[non spécifié]**

Aucune décision n'est documentée. À définir : direction sonore, retours haptiques, musique, voix de La Voix. Le canon exige des retours sonores et haptiques compatibles avec le mobile (§3.2).

## 6.3 Placeholders **[RÈGLE]**

- fichiers temporaires dans `assets/placeholders/<domaine>/` ;
- le visuel porte le suffixe `Placeholder` ; la scène de gameplay conserve un nom fonctionnel stable ;
- collisions, signaux, identifiants et règles ne dépendent pas de la texture ;
- couleurs temporaires dans une palette dédiée, jamais en constantes dispersées ;
- remplacer un placeholder ne modifie aucun test de gameplay ;
- tout placeholder est immédiatement identifiable dans l'arbre et le système de fichiers.

---

# 7. Interface et responsive

## 7.1 Règles d'interface **[RÈGLE]**

- hiérarchie et mise en page dans les `.tscn` ; les scripts injectent les données et relaient les actions, ils ne reconstruisent pas l'écran ;
- textes éditoriaux dans la scène ou dans une ressource de contenu ; identifiants métier distincts des textes affichés ;
- police, couleurs, espacements et styles statiques dans le thème central (police Millennium) ;
- frames de travail Godot : portrait `540 × 960`, paysage `960 × 540` ;
- une interface dont la composition change contient deux branches sœurs entièrement éditables : `DesktopLayout` et `MobileLayout`, sans `Container` qui transforme l'une en l'autre ;
- une modale identique sur les deux formats contient une seule branche `SharedLayout`, ancrée sur tout l'écran ;
- `ResponsiveRoot` choisit uniquement la branche visible et la centre ; le zoom appartient au système global ;
- les scripts d'écran ne modifient ni ancres, ni offsets, ni tailles minimales, ni tailles de police ;
- le resize applique un zoom uniforme au rendu complet ; le mode `expand` conserve les proportions et modifie la quantité de monde visible ;
- la caméra du monde peut appliquer un zoom portrait dédié (×1,5) sans toucher aux `CanvasLayer` du HUD et des menus ;
- les actions permanentes du HUD restent sur une ligne centrée en bas dans tous les formats ;
- les modales restent centrées et ne remplissent pas l'écran sauf décision explicite ;
- grilles et panneaux de détails ont des bornes minimales et maximales ; l'inventaire reste entièrement visible dans son cadre, sans scroll ;
- tester textes longs, valeurs nulles et grands nombres.

Chaque écran majeur se modifie directement dans sa propre scène `.tscn`. Il n'existe ni scène de preview parallèle ni variante cachée dans un autre fichier.

## 7.2 Choix d'affichage **[décision du 2026-11-21]**

Le jeu garde les deux orientations : le paysage sert au desktop et aux joueurs mobiles avec manette ; le portrait sert au jeu à un doigt. Pour limiter le coût, toute nouvelle fenêtre est en `SharedLayout` sauf si sa composition change réellement.

## 7.3 État des interfaces **[FAIT]**

- Sac de 18 slots, équipement à six emplacements, Coffre, drag-and-drop, double-clic de transfert, détails consultables ;
- slots uniformes de 44 × 44 ; objets de 22 px, compteur noir en bas à droite, rareté noire en haut à droite ;
- inventaire en cadre `620 × 340` (desktop) et `500 × 700` (mobile) ;
- services en fenêtre partagée de 420 px de haut, composition portrait dédiée dans `VillageServicesMobileLayout.tscn` ;
- Journal compact `340 × 340`, entièrement visible sans scroll ;
- Pause, Exploration, Journal et Extraction en `SharedLayout` ;
- HUD et indicateur de butin en deux maquettes indépendantes ;
- indicateur de sauvegarde décliné en deux layouts (discret en desktop, décalé sous le menu en portrait) ;
- langage visuel commun : textes noirs garantis, boutons gris clair à angles carrés, marges et panneaux d'état homogènes ;
- à faire : revalidation tactile sur appareil.

---

---

# 8. Confirmé, pas encore implémenté

Ces éléments sont validés mais n'existent pas (ou pas complètement) dans le prototype. Détail et ordre : `ROADMAP.md`.

| Élément | Statut | Section |
|---|---|---|
| Résistance à l'Impermanence (remplace les points de vie) | **[RÈGLE]**, chantier actif | §3.3 |
| Faille de profondeur et compagnon d'extraction | **[CANON]** | §2.3 |
| Tutoriel du Rêve | **[CANON]**, non implémenté | §2.5 |
| Influence des Régions | **[CANON]**, futur | §2.6 |
| Fins A / B / C et actes 0 à 5 | **[CANON]** | §5.5, §5.6 |
| Audio | non spécifié | §6.2 |

---

# 9. Documents associés

| Document | Contenu | Fait foi ? |
|---|---|---|
| `GDD.md` | Ce qui est confirmé : vision, règles, canon, état du prototype | Oui |
| `ARCHITECTURE.md` | Comment le jeu est construit, conventions, cartographie des fichiers | Oui (technique) |
| `ROADMAP.md` | État d'avancement, chantier actif, ordre proposé | Partiellement : les éléments **[PROPOSÉ]** ne sont pas validés |
| `DECISIONS.md` | Journal des décisions, questions ouvertes | Oui pour le journal |
| `IDEES.md` | Pistes, propositions, idées validées à conserver | Non |
| `AGENTS.md` | Instructions de travail de l'agent | Oui (processus) |
