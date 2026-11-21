# For What Remains — Banque d'idées

> **Statut : rien ici ne fait foi.** Ce document réunit toutes les pistes, propositions et idées non confirmées ou confirmées « à conserver » mais pas encore des règles. Une idée n'interrompt jamais le chantier actif. Pour devenir règle, elle passe dans le GDD après validation explicite de Thibaud.

| Niveau | Sens |
|---|---|
| **Validée à conserver** | Direction acceptée, pas encore spécifiée ni implémentée |
| **Proposée** | Recommandation de l'agent, en attente de validation |
| **Piste** | Idée brute conservée dans sa formulation la plus fidèle |

**Règle de conservation :** toute idée nouvelle y est ajoutée avec sa formulation la plus fidèle, sa source et son statut. Rien n'est supprimé sans demande explicite.

---

# Idées validées à conserver

## Silhouette évolutive, équipement et Écho **[IDÉE validée à conserver]**

Le personnage est un rescapé de l'Oubli : une petite silhouette noire monochrome au masque blanc permanent. Il n'a pas de corps fixe ; l'équipement donne temporairement forme à son enveloppe.

- le masque blanc reste l'identité permanente du joueur ;
- sans équipement, c'est une âme nue, petite, brumeuse, capable d'une défense primitive ;
- l'**armure** modifie la morphologie générale, par familles réutilisables : aucune armure, tunique, peau/organique, armure lourde, armure cérémonielle ;
- l'**arme** modifie posture et animations, par familles : âme nue, dagues, épée/sabre/cimeterre, arme lourde, lance, catalyseur ;
- les **reliques et talismans** ajoutent des ornements périphériques sans remplacer le corps : masque altéré, cornes, halo, ailes, queue, membres fantomatiques, rubans ou traînées ;
- la **rareté** augmente le degré d'incarnation par la forme, le volume, les contours et les mouvements secondaires, jamais par la couleur ;
- le sixième emplacement est l'**Écho** : une créature compagnon distincte du joueur et des ornements ;
- la hitbox et les règles de gameplay ne changent pas automatiquement avec le volume visuel ;
- morphologies par famille d'armure, animations par famille d'arme, jamais par objet individuel ;
- la lisibilité reste valide en portrait, paysage et avec une caméra éloignée.

## Rendu diorama lointain, trame monochrome et tilt-shift **[IDÉE validée à conserver]**

Le rendu final du monde quitte le noir et blanc trop net et trop plat pour une image de diorama lointain, texturée et partiellement imprimée. Référence de rendu : *O EMPIRE! WARD OFF THY ROT*, sans reprendre sa boucle ni son rythme.

- caméra nettement reculée pour donner de l'ampleur au monde, à l'action et aux silhouettes ;
- personnage lisible par sa silhouette, son masque, sa posture et son arme plutôt que par de petits détails ;
- monde rendu dans une résolution interne réduite puis agrandi sans filtrage ;
- nombre de niveaux de gris volontairement réduit ;
- trame monochrome (dithering Bayer, halftone, points ou croisillons) pour simuler les gris ;
- tilt-shift : bande centrale plus nette, flou progressif vers le haut et le bas ;
- grain, poussières, bavures et variations analogiques légères, éventuellement ;
- traitement appliqué au **monde uniquement** : HUD, menus et informations de gameplay restent nets ;
- paramètres distincts ou ajustables pour paysage et portrait ;
- projectiles, attaques, ennemis et dangers restent lisibles malgré la distance et la trame ;
- ordre de traitement recommandé : monde basse résolution, profondeur/tilt-shift, quantification des gris, tramage, texture analogique, agrandissement final.


# Propositions techniques en attente

### Plan technique **[PROPOSÉ]**

- le monde est rendu dans une `SubViewport` basse résolution (cible de départ : 480 × 270 en paysage, 270 × 480 en portrait), agrandie sans lissage ; le HUD reste hors de ce viewport ;
- un shader de canvas unique : quantification à 4 ou 6 niveaux de gris, trame Bayer 4 × 4, grain léger ;
- la trame doit rester accrochée au monde quand la caméra bouge, sinon elle « grouille » : caler la caméra sur la grille basse résolution et lisser au moment de l'agrandissement ;
- le halftone est probablement à abandonner à cette résolution (les points se lisent comme du bruit) ;
- le tilt-shift passe en dernier : à valider sur appareil, il peut masquer les projectiles en haut et en bas de l'écran en portrait ;
- le passage en `SubViewport` modifie la caméra et la conversion des coordonnées du tactile : à traiter avant de concevoir les effets de combat ;
- le coût réel sur mobile se mesure sur un appareil, jamais en headless.

## Ce qui peut être généré par code **[PROPOSÉ]**

À valider par un test d'une semaine maximum dans le rendu tramé (tileset, trois silhouettes d'ennemis, particules d'impact), avant d'élargir.

| Peut être généré par code | Doit rester fait main |
|---|---|
| Tilesets et décors géométriques | Silhouette et masque du protagoniste |
| Silhouettes d'ennemis en formes simples | Animations par famille d'arme |
| Particules d'impact, éclats, anneaux, arcs d'attaque | Boss et créatures marquantes |
| Faille noire étoilée | Compagnon d'extraction |
| Brouillard d'effacement, transitions par trame | Musique |
| Formes de rareté, icônes vectorielles | Textes et dialogues |
| Bruitages (générés hors ligne puis enregistrés en fichiers) | Direction finale des Régions |

La synthèse audio en temps réel en GDScript est déconseillée sur mobile.


# Pistes par domaine

## Combat

**Direction de sensation [IDÉE — à valider avant de devenir règle] :**

Le combat doit être spectaculaire et cathartique tout en restant accessible à un doigt. Le joueur dirige le déplacement et le positionnement ; l'exécution des attaques normales reste automatique mais devient réactive, fluide et visuellement réussie, jusqu'à donner l'impression de traverser un groupe d'Agents de l'Oubli en provoquant un carnage lisible. Référence d'intention : l'immédiateté et la violence cathartique de *Hotline Miami*, pas un RPG lent où l'on élimine un ennemi isolé puis on recommence.

- la caméra éloignée renforce l'impression sans nuire à la lisibilité ;
- le plaisir vient de la précision du déplacement autant que des animations, impacts, effets, rythme et enchaînements ;
- travailler les transitions entre déplacement et attaque, les changements de cible, les animations et les impacts ;
- permettre des enchaînements rapides et lisibles contre plusieurs ennemis sans retirer au joueur le placement et la prise de risque ;
- le personnage commence avec des moyens limités, sa montée en puissance se voit par de nouvelles manières de combattre, dépendantes du build ;
- chaque famille d'arme modifie portée, rythme, animations et façon d'aborder les ennemis, pas seulement les statistiques.

**Répartition envisagée des capacités par équipement [IDÉE] :**

| Équipement | Fonction principale |
|---|---|
| Arme | Définit l'attaque normale et peut fournir une super attaque spécifique, déclenchée par appui prolongé |
| Armure | Peut fournir le dash, une esquive, une parade, une super défense ou une autre particularité de mobilité et de protection |
| Reliques | Bonus passifs, modificateurs et synergies de build |

Exemples non définitifs : une hallebarde propose une charge ou une attaque de zone ; une dague une rafale rapide ; une épée un coup lourd ou un enchaînement ; un catalyseur une capacité magique ; une armure un dash ou une défense spéciale ; une relique modifie la Résistance à l'Impermanence, les attaques, la défense, la mobilité ou les interactions entre équipements.

Conséquence : le dash, la super attaque et les capacités défensives ne seraient pas forcément disponibles dès le début ni possédés universellement. Ce qui ne change pas : ciblage automatique de l'ennemi le plus proche, attaque normale automatique, appui prolongé pour la super.

**Contrôles.**

**[IDÉE] Mode de déplacement inversé :** option explicite où le doigt déplace la carte tandis que le personnage reste centré.

## Équipement et butin

**[IDÉE]** à retenir : différencier les comportements par arme (dagues, épées, lances, arcs, magie) ; synergies entre les deux mains, les reliques et l'influence de la main secondaire ; infusion permanente d'un avantage sur un équipement identifié contre une ressource dédiée ; Écho équipable comme compagnon aux bonus passifs.

- **[IDÉE]** envoyer l'excédent identifié au Coffre quand le Sac est plein ; coffre de récupération du loot refusé par un Sac plein.

## Tutoriel, Compagnon d'extraction et Régions

- Piste **[IDÉE]** : il serait envoyé par Sabine, si ce personnage est retenu.

Pistes **[IDÉE]** liées : onboarding par la voix narrative, contextuel, non bloquant et localisable ; indications de gameplay persistantes pendant le tutoriel pour que l'objectif ne disparaisse pas avant d'être compris ; introduction dans un village vivant, verdoyant et familier avant la catastrophe ; mise en scène de la catastrophe initiale.

**[IDÉE]** *Regional Influence & Boss Unlock System* : chaque Région a un boss majeur unique, qui n'apparaît pas automatiquement après un nombre fixe de Zones.

## Village et exploration

**[IDÉE]** *Village Progression Foundation* : déblocage de services, bâtiments, améliorations d'expédition, progression persistante.

**[IDÉE]** système de transition directionnel entre zones (aller à droite, gauche, haut ou bas déclenche l'arrivée dans une nouvelle zone), à la manière de *Zelda* ou *Mystic Quest* ; exploration automatique optionnelle ; zones et objets d'autres époques.

## UX et accessibilité

**[IDÉE] UX :** file de notifications contextuelles (loot, découverte, extraction, saturation) ; remapping des touches ; options d'accessibilité dont un mode enfant ; clarté du HUD ; lisibilité du terrain.

## Personnages

**[IDÉE]** *Sabine* : à évaluer comme présence maternelle liée à Oblivion et à la survie du monde du protagoniste ; envoyeuse possible du compagnon d'extraction.

## Direction artistique

**[IDÉE postponée]** direction monochrome avec glitch multicolore ; uniformisation des nuances du sol pour qu'elles ne soient pas perçues comme interactives.

## Plateformes

- **[IDÉE]** iOS seulement après stabilisation d'Android, PC et Mac.

## Worldbuilding

- Mettre en scène la catastrophe initiale : l'événement surnaturel qui fracture le sol, assombrit le ciel et fait disparaître les habitants. La menace reste implicite avant de s'abattre brutalement sur le village.
- Introduction dans un village vivant, verdoyant et familier, puis retour dans une version vide, sombre et désolée après le réveil, qui pose les questions centrales : où sommes-nous, que s'est-il passé, où sont les habitants, comment s'échapper ?
- Fragments hors du temps : zones et objets d'autres époques.
- Narration systémique avancée : changements de monde, répétitions, Échos, événements narratifs systémiques.
- Échos asynchrones multijoueur : messages, traces et présences asynchrones inspirés des Souls-like.
- Cycle jour/nuit accéléré dans l'Oubli, avec un calendrier propre à l'univers parallèle et des événements périodiques (impact à cadrer sur les PNJ, l'exploration, les ressources et les événements).
- Archétype psychologique initial : remplacer le choix de classe par une analyse de la personnalité du joueur pendant l'onboarding.

# Backlog historique

Backlog issu de `IDEES.md` d'origine, conservé sans être transformé en chantier :

| Idée | Domaine | Note |
|---|---|---|
| Statistiques V1 | Gameplay | Puissance, Vitalité, Célérité mesurables. Maîtrise, Résilience, affixes avancés, archétypes et équilibrage définitif hors périmètre. L'itemisation doit rendre les choix perceptibles |
| Fondation de localisation FR / EN | UX | Pour l'interface existante et le contenu narratif futur |
| HUD Clarity Pass | UX | Indicateurs plus explicites (vie, stamina, supercharge) suite aux retours de playtest |
| Tutorial Instruction Persistence Pass | UX | Indications persistantes pendant le tutoriel |
| French Playtest Text Pass | UX | Textes essentiels en français pour les playtests francophones |
| Post-Playtest UX Fix Pass | UX | Corriger uniquement ce qui est réellement observé en playtest |
| Terrain Readability Pass | UX | Uniformiser les nuances du sol |
| Remapping et accessibilité | UX | Après validation du mapping initial |
| Intégration tilesets et DA finale | Art | Tilesets, sprites, level dressing, HUD final, VFX une fois les fondations stables |
| Étudier une version iOS | Plateformes | Après stabilisation Android, PC et Mac |
| Échos asynchrones multijoueur | Gameplay | Traces et présences asynchrones |
| Exploration auto | Gameplay | Assistance optionnelle, non centrale |

Les entrées issues du prototype Unity (structure de projet, atelier de preview) ne s'appliquent pas à Godot et doivent être réinterprétées avant tout usage.

**Règle de conservation :** toute idée nouvelle y est ajoutée avec sa formulation la plus fidèle, sa source et son statut ; elle n'est jamais supprimée, même résumée ailleurs.

