# For What Remains — Idées conservées

Ce document conserve les idées du projet avant leur transformation éventuelle en règle permanente ou en chantier technique.

Il est une source essentielle au même niveau que `PROJECT_RULES.md` et `STATUS.md`.

Principes :

- conserver l’idée et ses nuances sans la réduire automatiquement à une tâche ;
- ne pas considérer une idée comme implémentée parce qu’elle apparaît ici ;
- une décision permanente rejoint ensuite `PROJECT_RULES.md` ;
- un chantier actif et son avancement rejoignent `STATUS.md` ;
- ne jamais supprimer une idée lors de sa reformulation : ajouter une synthèse ou un lien vers le chantier correspondant.

## Idées issues de GitHub

### Silhouette évolutive, équipement et Écho

Source : issue GitHub #5.

Concept validé à conserver pour un futur chantier Codex.

Le personnage est un rescapé de l’Oubli : une petite silhouette noire monochrome au masque blanc permanent. Il ne possède pas de corps fixe ; l’équipement donne temporairement forme à son enveloppe.

Principes principaux :

- le masque blanc reste l’identité permanente du joueur ;
- sans équipement, le joueur est une âme nue, petite, brumeuse et capable d’une défense primitive ;
- l’armure modifie la morphologie générale de la silhouette, par familles réutilisables : aucune armure, tunique, peau/organique, armure lourde, armure cérémonielle ;
- l’arme modifie la posture et les animations, par familles : âme nue, dagues, épée/sabre/cimeterre, arme lourde, lance, catalyseur ;
- les reliques et talismans ajoutent des ornements périphériques sans remplacer le corps : masque altéré, cornes, halo, ailes, queue, membres fantomatiques, rubans ou traînées ;
- la rareté augmente le degré d’incarnation par la forme, le volume, les contours et les mouvements secondaires, jamais par la couleur ;
- le sixième emplacement est l’Écho : une créature compagnon distincte du joueur et des ornements ;
- la hitbox et les règles de gameplay ne changent pas automatiquement avec le volume visuel ;
- les morphologies sont organisées par famille d’armure et les animations par famille d’arme, pas par objet individuel ;
- la lisibilité doit rester valide en portrait, paysage et avec une caméra éloignée.

Codex mettra ce chantier en œuvre lorsqu’il deviendra actif. `STATUS.md` reste sa source de vérité technique.

### Rendu diorama lointain, trame monochrome et tilt-shift

Source : issue GitHub #6.

Concept validé à conserver pour un futur chantier Codex.

Le rendu final du monde doit quitter l’aspect noir et blanc trop net et trop plat pour aller vers une image de diorama lointain, texturée et partiellement imprimée.

Principes principaux :

- caméra nettement reculée afin que le monde, l’action et les silhouettes prennent davantage d’ampleur ;
- personnage toujours lisible par sa silhouette, son masque, sa posture et son arme plutôt que par de petits détails ;
- rendu du monde dans une résolution interne réduite puis agrandie sans filtrage ;
- réduction volontaire du nombre de niveaux de gris ;
- application d’une trame monochrome de type dithering Bayer, halftone, points ou croisillons afin de simuler des gris sans couleur ;
- tilt-shift avec une bande centrale plus nette et un flou progressif vers le haut et le bas pour renforcer l’effet de miniature ;
- ajout éventuel de grain, poussières, bavures et variations analogiques légères ;
- traitement appliqué au monde uniquement : HUD, menus et informations de gameplay restent nets ;
- paramètres distincts ou ajustables pour paysage et portrait ;
- projectiles, attaques, ennemis et dangers doivent rester lisibles malgré la distance et la trame ;
- ordre de traitement recommandé : monde basse résolution, profondeur/tilt-shift, quantification des gris, tramage, texture analogique, agrandissement final ;
- référence principale de rendu : `O EMPIRE! WARD OFF THY ROT`, sans reprendre sa boucle ou son rythme de gameplay.

Codex mettra ce chantier en œuvre lorsqu’il deviendra actif. `STATUS.md` reste sa source de vérité technique.

## Idées issues des conversations

### Combat cathartique à un doigt, réactif et façonné par l’équipement

Source : conversation du 5 août 2026.

Statut : direction de combat à conserver et à valider avant d’en faire une règle ou un chantier actif.

*For What Remains* doit proposer un combat particulièrement agréable, spectaculaire et cathartique tout en restant accessible avec un seul doigt. Le joueur dirige avant tout le déplacement et le positionnement du personnage. L’exécution des attaques normales reste automatique, mais doit devenir suffisamment réactive, fluide et visuellement réussie pour donner l’impression de guider une silhouette capable de se défendre et, à terme, de traverser un groupe d’Agents de l’Oubli en provoquant un véritable carnage lisible.

La caméra plus éloignée doit renforcer cette impression sans réduire la lisibilité. Le plaisir doit venir autant de la précision du déplacement que des animations, des impacts, des effets visuels, du rythme et des enchaînements. La référence d’intention est plus proche de la violence cathartique et de l’immédiateté de *Hotline Miami* que d’un RPG classique lent où le joueur avance, élimine un ennemi isolé puis recommence.

#### Mécaniques déjà établies

- le personnage cible automatiquement l’ennemi le plus proche ;
- lorsqu’une cible est à portée, il exécute automatiquement son attaque normale ;
- le joueur contrôle principalement le déplacement et le positionnement ;
- la super attaque est déclenchée manuellement par un appui prolongé ;
- l’équipement est choisi au Village et reste équipé entre les expéditions jusqu’à son remplacement.

#### Direction de sensation

- conserver un contrôle principal à un doigt et éviter une multiplication de boutons ;
- rendre le personnage très réactif lorsque le joueur le place correctement ;
- travailler particulièrement les transitions entre déplacement et attaque, les changements de cible, les animations, les impacts et les effets visuels ;
- permettre des enchaînements rapides et lisibles contre plusieurs ennemis sans retirer au joueur son rôle de placement et de prise de risque ;
- faire commencer le personnage avec des moyens limités, puis rendre sa montée en puissance perceptible par de nouvelles manières de combattre ;
- faire dépendre cette évolution du build plutôt que d’un ensemble fixe de capacités universelles ;
- chaque famille d’arme doit modifier la portée, le rythme, les animations et la manière d’aborder les ennemis, pas seulement les statistiques.

#### Répartition envisagée des capacités par équipement

| Équipement | Fonction principale |
|---|---|
| **Arme** | Définit l’attaque normale et peut fournir une super attaque spécifique, déclenchée par appui prolongé. |
| **Armure** | Peut fournir le dash, une esquive, une parade, une super défense ou une autre particularité de mobilité et de protection. |
| **Reliques** | Fournissent principalement des bonus passifs, des modificateurs et des synergies de build. |

Exemples non définitifs :

- une hallebarde peut proposer une charge ou une attaque de zone ;
- une dague peut proposer une rafale rapide ;
- une épée peut proposer un coup lourd ou un enchaînement ;
- un catalyseur peut proposer une capacité magique ;
- une armure peut accorder un dash ou une défense spéciale ;
- une relique peut modifier la Résistance à l’Impermanence, les attaques, la défense, la mobilité ou les interactions entre équipements.

Le dash, la super attaque et les capacités défensives ne sont donc pas nécessairement disponibles dès le début ni possédés universellement par le personnage. Sa manière d’attaquer, de se déplacer et de résister dépend directement de l’équipement porté. Les détails exacts sur les affinités d’armes, les enchaînements, les animations et l’équilibrage seront définis dans un chantier ultérieur sans remettre en cause le ciblage automatique de l’ennemi le plus proche, l’attaque normale automatique et l’appui prolongé pour la super attaque.

Cette direction doit rester compatible avec la lisibilité mobile, la caméra éloignée, le rendu monochrome et la distinction claire entre l’intention du joueur et l’exécution automatique du personnage.

### Progression et extraction diégétiques entre les Zones

Source : conversation du 7 août 2026.

Statut : principe d’expérience validé pour le choix de fin de Zone ; forme exacte du compagnon d’extraction et cadence d’apparition encore à prototyper.

Le choix entre continuer l’expédition et revenir au Village ne doit plus être présenté par une modale ni par des boutons permanents du HUD. Cette décision doit exister physiquement dans le monde afin de préserver le rythme, le mystère et l’immersion.

#### Continuer vers les Strates profondes

- à la fin d’une Zone terminée, une **faille noire étoilée** apparaît ou devient accessible ;
- cette faille constitue le chemin naturel vers une Zone ou une Strate plus profonde ;
- le joueur choisit de continuer simplement en dirigeant son personnage vers elle et en la franchissant ;
- aucune fenêtre de confirmation ne doit interrompre ce geste ;
- la faille doit devenir un signe visuel récurrent et immédiatement reconnaissable de la descente vers l’Oubli ;
- sa mise en scène peut gagner en intensité à mesure que les Strates deviennent plus profondes.

L’objectif est que « continuer » ne ressemble pas à une commande d’interface mais à un acte du personnage : s’enfoncer volontairement plus loin dans un espace de plus en plus instable.

#### Revenir au Village

L’extraction doit également être incarnée par un élément diégétique plutôt que par un bouton.

Une piste privilégiée est l’apparition périodique d’un **petit compagnon de transport lié au Village**, envoyé par Sabine si ce personnage est retenu, ou par une autre figure du Refuge. Sa forme définitive reste ouverte : créature, animal fantastique ou autre présence familière capable de transporter le protagoniste et son butin.

Ce compagnon pourrait :

- apparaître seulement à certains paliers de l’expédition plutôt qu’après chaque Zone ;
- permettre au joueur de lui confier les objets transportés et de revenir avec lui au Village ;
- constituer visuellement un point de sécurité dans les Fragments ;
- appeler ou attirer discrètement l’attention du joueur sans ouvrir de modale ;
- repartir avec le joueur lorsqu’il choisit l’extraction ;
- rester présent lorsque le joueur décide au contraire de franchir la faille et de continuer.

La cadence envisagée est actuellement **une opportunité d’extraction toutes les trois ou quatre Zones**. Le nombre définitif doit être déterminé par playtest afin de trouver le bon équilibre entre sessions mobiles courtes, tension de perte du butin et ambition narrative du jeu.

#### Dimension émotionnelle

Le compagnon ne doit pas être conçu comme un simple téléporteur fonctionnel.

Il représente temporairement le Village au cœur d’un endroit hostile : quelqu’un est venu chercher le protagoniste et lui offre encore une possibilité de rentrer.

Lorsque le joueur choisit malgré tout de continuer, le compagnon peut rester en retrait et le regarder partir vers la faille. Cette scène peut être exprimée par une animation, une posture ou un son discret plutôt que par un dialogue obligatoire.

À mesure que le joueur descend plus profondément, cette présence peut renforcer la sensation que le choix de continuer n’est pas neutre. Le Village représente ce qui demeure, tandis que la faille matérialise l’appel des profondeurs, du risque et de l’Oubli.

Principe de mise en scène à préserver :

> **L’extraction n’est pas un bouton : c’est quelqu’un qui est venu te chercher.**

#### Boucle visée

```text
Zone terminée
      ↓
Faille noire étoilée disponible
      ↓
Continuer vers la profondeur

À certains paliers :
      ↓
Faille → continuer
Compagnon du Village → sécuriser le butin et rentrer
```

Cette direction doit rester compatible avec la logique mobile : le joueur comprend les choix par la scène, les silhouettes et le mouvement, sans avoir besoin d’une interface supplémentaire.

## Idées importées du backlog Notion

Les formulations ci-dessous reprennent les titres et descriptions du backlog Notion. Leur ancien statut est indiqué pour conserver le contexte, sans en faire automatiquement des chantiers Godot.

### Gameplay

- **Archétype psychologique initial** — Remplacer le choix traditionnel de classe par une analyse de la personnalité du joueur durant l’onboarding. _(Idea)_
- **Cycle jour nuit / périodique** — Cycle temporel accéléré dans l’Oubli. Mettre en place un cycle jour/nuit et un calendrier propre à l’univers parallèle. Le temps y passe plus vite que dans le monde réel afin de permettre des événements périodiques sans bloquer le joueur derrière une attente réelle. À cadrer plus tard selon son impact sur les PNJ, l’exploration, les ressources et les événements spéciaux. _(Idea)_
- **Exploration auto** — Assistance d’exploration optionnelle, non centrale, permettant d’automatiser certaines actions répétitives sans remplacer le cœur du gameplay. _(Idea)_
- **Onboarding gameplay + mécaniques joueurs** — Consolidée dans le Backlog : Narrative Onboarding System. Décision : utiliser la voix narrative pour un onboarding narratif contextuel, non bloquant et localisable. _(Idea)_
- **Regional Influence & Boss Unlock System** — Each Region has a unique major boss, but the boss does not appear automatically after a fixed number of Zones. _(Idea)_
- **Créer un système de transition entre zones** — Mettre en place un système de changement de zone directionnel : aller vers la droite, la gauche, le haut ou le bas déclenche l’arrivée dans une nouvelle zone. Ce système doit servir de base à l’exploration procédurale, tout en gardant une sensation proche de Zelda ou Mystic Quest. _(Idea)_
- **Différencier les comportements par arme** — Portée et comportement propres aux dagues, épées, lances, arcs et magie. _(Idea)_
- **Envoyer l’excédent identifié au coffre** — Quand le joueur identifie plusieurs équipements et que son inventaire est plein, envoyer automatiquement l’excédent vers le coffre. Prévoir un tri clair entre les nouveaux objets, les objets déjà vus et ceux envoyés au stockage. _(Idea)_
- **Mettre en scène la catastrophe initiale** — Mettre en scène l’événement surnaturel qui fracture le sol, assombrit le ciel et fait disparaître les habitants. La menace doit rester implicite avant de s’abattre brutalement sur le village. _(Idea)_
- **Statistiques** — Stats Foundation V1 embarquée dans Progression Vertical Slice V1 : Puissance, Vitalité et Célérité deviennent des statistiques d’équipement mesurables. Maîtrise, Résilience, affixes avancés, archétypes et balancing définitif restent hors scope. L’itemisation V1 doit rendre les choix d’équipement immédiatement perceptibles. _(Idea)_
- **Village Progression Foundation** — Préparer déblocages de services, bâtiments, améliorations d’expédition et progression persistante. _(Idea)_
- **Infusion permanente d’avantages** — Permettre à un service du village d’infuser durablement un avantage sur un équipement identifié contre une ressource dédiée. _(Idea)_
- **Échos asynchrones multijoueur** — Explorer plus tard des messages, traces et présences asynchrones inspirés des Souls-like. _(Idea)_
- **Coffre de récupération du loot perdu** — Envoyer certains artefacts ou loots refusés par un Bag plein vers un coffre de récupération au village. _(Idea)_
- **Compagnons et Échos équipables** — Utiliser le slot Echo pour des compagnons ou présences offrant des bonus passifs et renforçant l’attachement. _(Idea)_
- **Définir les synergies de build** — Étudier les synergies entre les deux mains, les reliques et l’influence de l’Off-Hand sur les attaques. _(Idea)_

### Lore et worldbuilding

- **Titre provisoire “For What Remains”**. _(Idea)_
- **Prototyper l’introduction** — Créer une séquence d’introduction dans un village vivant, verdoyant et familier. Le joueur y découvre les bases du gameplay à travers quelques interactions simples avant l’arrivée de l’élément perturbateur. _(Idea)_
- **Créer le village désolé après le réveil** — Après la catastrophe, faire revenir le joueur dans une version vide, sombre et désolée du village. Cette version doit poser les questions centrales : où sommes-nous, que s’est-il passé, où sont les habitants, comment s’échapper ? _(Idea)_
- **Développer Sabine** — Évaluer Sabine comme présence maternelle liée à Oblivion et à la survie du monde du protagoniste. _(Idea)_
- **Fragments hors du temps** — Évaluer l’apparition de zones et d’objets provenant d’autres époques pour montrer que les Fragments échappent au temps. _(Idea)_
- **Narration systémique avancée** — Explorer plus tard les changements de monde, répétitions, Échos et événements narratifs systémiques. _(Idea)_

### UX et accessibilité

- **Options accessibilité — enfant**. _(Idea)_
- **Fondation de localisation FR / EN** — Introduce a localization foundation for existing UI and future narrative content, starting with French and English. _(Idea)_
- **Mode de déplacement inversé** — Option explicite où le doigt déplace la carte tandis que le personnage reste centré. _(Idea)_
- **File de notifications contextuelles** — Prioriser, limiter et regrouper les notifications de loot, découverte, extraction et saturation. _(Idea)_
- **Remapping et options d’accessibilité** — Ajouter le remapping des touches et les options d’accessibilité après validation du mapping initial. _(Idea)_
- **HUD Clarity Pass** — Rendre les indicateurs de vie, stamina et supercharge plus explicites suite aux premiers retours playtest. _(Approved dans Notion)_
- **Tutorial Instruction Persistence Pass** — Ajouter des indications gameplay persistantes pendant le Dream Tutorial afin que l’objectif ne disparaisse pas avant d’être compris. _(Approved dans Notion)_
- **French Playtest Text Pass** — Passer les textes essentiels du prototype en français pour les playtests francophones afin de réduire les incompréhensions liées à la langue. _(Approved dans Notion)_
- **Post-Playtest UX Fix Pass** — Corriger uniquement les problèmes de compréhension, lisibilité, feedback ou bugs bloquants réellement observés après les premiers playtests. _(Approved dans Notion)_
- **Terrain Readability Pass** — Uniformiser les nuances de vert du sol pour éviter qu’elles soient perçues comme des éléments interactifs ou importants. _(Approved dans Notion)_

### Technique, art et plateformes

- **Étudier une version iOS** — Évaluer iOS seulement après stabilisation Android, PC et Mac. _(Idea)_
- **Unity Project Structure & Maintainability Pass** — Structurer Unity, scènes, prefabs, scripts, assets et documentation technique pour rendre le Prototype A maintenable. Cette entrée provient du prototype Unity et doit être réinterprétée avant toute application à Godot. _(Approved dans Notion)_
- **Direction artistique monochrome + glitch multicolore**. _(Postponed dans Notion)_
- **UI Stabilization Pass** — Chantier sécurisé de stabilisation UI Unity : préparer la structure projet, créer une scène UI_Preview, auditer les menus/scripts fragiles et poser les règles View/Presenter sans altérer le prototype jouable. Cette entrée provient du prototype Unity. _(Postponed dans Notion)_
- **Intégration tilesets et direction artistique finale** — Intégrer les tilesets, sprites, level dressing, HUD final et VFX une fois les fondations correspondantes stabilisées. _(Postponed dans Notion)_

## Règle d’utilisation

Lorsqu’une nouvelle idée est donnée :

1. l’ajouter ici avec sa formulation la plus fidèle possible ;
2. préciser sa source et son statut sans la transformer automatiquement en chantier ;
3. conserver l’entrée même si une synthèse est ensuite ajoutée ailleurs ;
4. ne déplacer vers `PROJECT_RULES.md` que les décisions durables validées ;
5. ne déplacer vers `STATUS.md` que le travail réellement actif ou l’avancement constaté.