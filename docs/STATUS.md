# For What Remains — État Unity vers Godot

Ce document est l’unique vérité d’avancement : ce que Unity avait, ce que Godot possède et ce qu’il reste à faire.

## Objectif

Retrouver puis dépasser le vertical slice Unity en conservant le meilleur ressenti de combat Godot et une architecture plus facile à modifier.

Boucle cible : Village → préparation → expédition multi-Zones → résister, continuer, extraire ou se dissoudre → services et progression durable → nouvelle expédition.

## Comparatif

| Domaine | Unity | Godot actuel | Reste à faire |
| --- | --- | --- | --- |
| Déplacement | Tactile, clavier, manette, dash | Clavier et tactile, mouvement fluide, dash/invincibilité | Manette ; le dash reste sans coût d’Impermanence |
| Combat | Auto-attaque, chargée, trois rôles ennemis | Auto-attaque, dash offensif, super, stun, recul, caméra, slow motion, normal/tank/distance | Équilibrage data-driven |
| Résistance à l’Impermanence | Absente comme système principal | Les PV servent encore de jauge active et déclenchent la séquence de défaite existante | Remplacer la Vie active par résistance, dégâts + érosion naturelle, dissolution à zéro et bonus d’équipement |
| Dissolution | Perte du transporté et retour | Disparition, perte des Artéfacts, résultat de run et retour au Village avec vocabulaire de mort | Requalifier la boucle existante selon le lore de l’Impermanence |
| Génération | Seed, plan abstrait, placements simples | Plan déterministe, TileMap et rendu séparé | Salles/chemins plus riches |
| Expédition | Zones, Strates, difficulté, checkpoints | Multi-Zones, Strates, compositions progressives et retour après défaite | Impermanence, boss, progression narrative et salles plus riches |
| Sortie | Continuer, extraction sûre/anticipée | Continuer, extraction sûre/anticipée et Hub temporaire | Résultat de dissolution cohérent |
| Perles | Transportées puis sécurisées | Ramassage et conservation | Séparer transporté et durable |
| Artéfacts | Non identifiés, raretés et perte possible | Drop, pile générique, rareté cachée, identification et perte anticipée | Davantage de tables de loot et sécurisation durable |
| Équipement | Six slots, stats, Résonance | Six slots, compatibilités, Résonance et bonus actifs | Permanence, bonus de résistance, davantage d’objets et équilibrage |
| Inventaire | Sac/Coffre 15 slots, drag-and-drop | Sac 18 slots, équipement, Coffre et drag-and-drop fonctionnels | Revalidation tactile sur appareil |
| Hub | Village et stations | Hub actuel avec trois stations spatiales | Extraire le Village de la salle de test |
| Archiviste | Identification et Résonance | Identification unitaire/groupée et augmentation de Résonance | Équilibrage économique |
| Coffre | Dépôt/retrait | Dépôt et retrait d’équipements et d’Artéfacts | Revalidation tactile sur appareil |
| Reliquaire | Vente | Panier, annulation et vente confirmée | Équilibrage des valeurs |
| Sauvegarde | Inventaire, équipement, Perles, Résonance, checkpoint | V1 versionnée, auto/manuelle, retour au Village au lancement | Trois builds |
| Accueil | Menu blanc, reprise, nouvelle partie et paramètres | Écran blanc, reprise conditionnelle, nouvelle partie confirmée et contrôles placeholder | Direction finale et portage contrôleurs |
| Tutoriel | Rêve et première extraction | Absent | Première session après les fondations |
| UI | Portrait/paysage et atelier de preview | DA, thème, HUD, inventaire et panneaux validés desktop/mobile | Contrôles manette et revalidation tactile sur appareil |
| Plateformes | Android et WebGL | Éditeur desktop | Revalidation mobile |

## Bloc validé — Projet, UI et placeholders

But : stabiliser rangement, résolution et modification avant les gros systèmes.

Fait :

- architecture par domaines ;
- polices sous `assets/fonts/` ;
- règles expédition/inventaire sorties du dossier générique `components` ;
- thème Millennium ;
- système de résolution global reprenant le comportement du `Canvas Scaler` Unity dans des frames Godot `540 × 960` mobile et `960 × 540` desktop ;
- zoom uniforme du rendu complet au resize, avec conservation des proportions et extension du cadre lorsque le ratio change ;
- validation headless des sept vues actuelles dans les deux résolutions ;
- deux maquettes indépendantes uniquement pour l’inventaire, le HUD et l’indicateur de butin ;
- une seule maquette `SharedLayout` pour Pause, Exploration, Journal et Extraction, identiques sur desktop et mobile ;
- inventaire centré et sans scroll : cadre desktop `620 × 340`, cadre mobile `500 × 700`, avec ses 18 slots déjà présents dans la scène ;
- scripts d’écran débarrassés des redimensionnements, offsets et changements de police au runtime ;
- HUD avec actions constamment horizontales et centrées en bas ; caméra monde agrandie uniquement en portrait sans redimensionner l’interface ;
- combat, loot, extraction et Hub temporaire préservés ;
- tests historiques 001 à 007 et test de fondation 008.

Les interfaces principales sont désormais modifiables dans leurs scènes et lisibles en mobile comme en desktop sans modifier le gameplay.

## Bloc validé — Tactile et services responsive

Fait :

- joystick tactile masqué au repos, dash au swipe et super-attaque au maintien ;
- HUD tactile et menu Pause accessibles sans bloquer le monde hors de leurs contrôles ;
- bouton menu transparent, icône en contraste adaptatif ;
- fenêtres de services centrées, redimensionnées selon leur contenu et conservées sur les maquettes desktop/portrait ;
- transferts rapides par double-clic : Sac ↔ Coffre, source ↔ panier du Reliquaire ;
- équipements manipulables depuis les services : Sac ou Coffre vers un slot équipé, puis retour vers Sac ou Coffre ;
- refus d’équipement expliqué par compatibilité ou Résonance ;
- lorsque la Zone ne compte plus qu’un ennemi à vaincre, un anneau fléché autour du joueur indique sa direction ;
- tests 008, 009 et 010 validés après ces ajustements.

Suite : contrôles manette dédiés (navigation UI, déplacement, attaque, dash et super-attaque).

## Bloc validé — Fondation d’expédition

Fait :

- vocabulaire canonique repris du prototype Unity : `Fragment → Région → Zone`, avec la Strate comme niveau de profondeur et non comme conteneur ;
- ressources éditables `WorldFragmentDefinition` et `WorldRegionDefinition` ;
- contrat runtime `ZoneRequest` portant identité, index, Strate, seed et taille de génération ;
- progression automatique d’une Strate toutes les trois Zones pour la Région prototype ;
- seed stable dérivée de la Région et de l’index de Zone ;
- HUD et Journal alimentés par l’état d’expédition au lieu de textes de lieu codés en dur ;
- intitulé de Région/Zone affiché à l’arrivée puis masqué automatiquement après trois secondes en expédition ;
- plan abstrait déterministe contenant terrain, décor, spawn joueur, rencontre finie, Perles et sortie ;
- TileSet des Ruines externalisé et réutilisable : atlas `4 × 3`, tuiles sources `16 × 16`, rendu pixel-perfect ×2 ;
- plan converti en grille de `40 × 24` cellules, soit 960 placements déterministes par Zone ;
- sol généré visible dans la branche `ExpeditionZone`, toujours rendu derrière le joueur ;
- bord des Zones sombre et infranchissable, avec collisions calées automatiquement sur la grille ;
- Hub prototype compact, légèrement agrandi après validation pour conserver un peu d’espace de circulation ;
- difficulté par compositions de Strate : trois normaux dès la Strate 1, un tireur ajouté en Strate 2, puis quatre normaux renforcés, un tireur et un tank en Strate 3 ;
- tank lent à 5 PV et ennemi à distance à 2 PV tirant des projectiles interceptés par le joueur ou les murs ;
- intitulé du lieu en contraste automatique noir/blanc sans contour ;
- nombres des indicateurs de Perles et d’Artéfacts utilisant le même contraste automatique, avec leurs sprites d’origine inchangés ;
- caméra monde agrandie ×1,5 en portrait sans modifier la taille du HUD ni des menus ;
- mouvement joueur interpolé entre les ticks physiques et caméra synchronisée sur la physique pour supprimer les saccades à haut rafraîchissement ;
- Journal agrandi en hauteur et entièrement visible sans scroll ;
- rendu isolé : le `TileMapLayer` transforme la grille en tuiles et instancie les objets sans participer aux règles de génération ;
- anciens ennemis, Perles et spawn d’expédition fixes retirés de la salle ;
- après nettoyage, `EXTRAIRE` reste disponible et `CONTINUER` charge la Zone suivante avec un nouveau plan ;
- difficulté initiale progressive par Zone : nombre d’ennemis borné et santé augmentée par Strate ;
- test de fondation 009 et non-régressions UI/extraction/spawner.

Reste :

- Résistance à l’Impermanence et dissolution ; checkpoint annulé par décision gameplay.

La fondation d’expédition est validée en jeu : échelle et limites des Zones, difficulté initiale, archétypes ennemis, changement de Zone, extraction et lisibilité desktop/mobile.

## Bloc validé — Équipement et services du Village

Fait :

- modèle d’équipement éditable par ressources, avec Puissance, Vitalité, Hâte, valeur de vente et coût de Résonance ;
- six emplacements repris du prototype Unity : main principale, main secondaire, armure, deux reliques et écho ;
- compatibilités par famille, remplacement d’un objet équipé et limite de Résonance initiale à 4 ;
- bonus réellement appliqués aux dégâts, aux points de vie et à la cadence d’attaque du joueur ;
- quatre premiers objets de test éditables dans `resources/items/equipment/` ;
- objets identifiés visibles dans les 18 slots existants de l’inventaire, sélectionnables ou déplaçables par glisser-déposer vers les six emplacements équipés ;
- six emplacements graphiques existants raccordés au modèle et bonus/résonance affichés dans le panneau déjà éditable ;
- Résonance affichée directement avec l’intitulé Équipement, détails consultables depuis le Sac ou un slot équipé, visuel d’objet conservé pendant le glisser-déposer et refus explicite lorsque la capacité est insuffisante ;
- trois stations physiques monochromes dans le Hub, comme dans le prototype Unity : Archiviste, Coffre et Reliquaire ;
- interaction par proximité puis `E` ou toucher/clic sur la station, avec l’indication attachée sous le joueur ;
- une seule scène de fenêtre partagée, centrée et éditable, ouvrant directement le service de la station concernée ;
- Archiviste : identification unitaire ou groupée selon la rareté et amélioration de Résonance, dans deux services superposés et directement éditables ;
- Coffre : grilles de slots réutilisées et glisser-déposer Sac ↔ Coffre ;
- Reliquaire : choix Sac/Coffre, valeur, source et panier en deux grilles, déplacement sans duplication, annulation et confirmation selon la référence Unity ;
- stations masquées et désactivées pendant l’expédition ;
- test 010 couvrant règles, effets de combat, stations, services et raccordement à l’inventaire ;
- non-régressions 001 à 009 et boucle de spawn validées.
- validation humaine des fenêtres Archiviste, Coffre et Reliquaire, de leur mise en page et du flux complet.

## Bloc validé — Rareté, loot et identification

Fait :

- cinq raretés partagées par les Artéfacts et les équipements : Commun, Inhabituel, Rare, Ancien et Éthéré ;
- formes monochromes vectorielles : carré, losange, anneau, étoile à quatre branches et halo brisé ;
- aucun rang ne dépend uniquement d’une couleur et les interfaces concernées n’utilisent plus de noir pur ;
- coût d’identification fixe : 5 Memory Pearls par Artéfact ;
- valeurs de revente par rareté : 3, 8, 18, 150 et 350 Memory Pearls ;
- Artéfacts dotés d’une rareté interne invisible avant identification, regroupés dans un slot générique avec compteur ;
- équipement identifié héritant du rang de l’Artéfact et recevant des bonus cohérents avec ce rang ;
- deux tirages séparés pour le drop et la rareté, avec 20 % de drop d’Artéfact et des poids progressifs plus restrictifs selon la Strate ;
- coût de Résonance par rareté : 2, 4, 8, 12 et 20 ;
- Résonance de départ à 2, puis améliorations à 4, 8, 14, 24, 40, 60, 80 et 100 ;
- améliorations de Résonance plus chères : 50, 200, 450, 800, 1300, 2000, 3200 et 5000 Memory Pearls ;
- deux boutons côte à côte chez l’Archiviste : identifier un Artéfact ou tout identifier tant que les Perles et la place le permettent ;
- slot d’identification alimenté par tous les Artéfacts possédés, Sac et Coffre compris, sans révéler leur rareté avant traitement ;
- slot unique d’identification chez l’Archiviste, reprenant l’esthétique, le compteur et le hover du sac sans dupliquer sa grille ;
- fenêtre Archiviste unique sans onglets : Identification et Résonance forment deux lignes horizontales superposées, séparées par un divider ;
- Coffre acceptant équipements identifiés et pile d’Artéfacts non identifiés dans une capacité commune de 18 slots ;
- interaction avec les services sur `E`, supercharge sur `F` sans partage avec l’attaque normale ;
- inventaire ouvert avec `Tab` ; dans une fenêtre ouverte, `E` ferme le menu et rend immédiatement le contrôle au jeu ;
- Perles au sol attirées progressivement lorsque le joueur entre dans un rayon de proximité ;
- hover des slots stabilisé par une bordure monochrome sans déplacement du contenu ;
- objets réduits à 22 px dans les slots de 44 px, avec compteur noir en bas à droite et rareté noire en haut à droite ;
- langage visuel commun aux menus : textes noirs garantis, boutons gris clair à angles carrés identiques en preview et en jeu, marges et panneaux d’état homogènes ;
- Archiviste sans débordement de boutons, Coffre en deux colonnes égales et Reliquaire en deux grilles alignées de 219 px ;
- Journal compact en `340 × 340` et services ramenés à 420 px de haut pour supprimer le vide entre actions et détails ;
- slots du Sac, de l’équipement, de l’Archiviste, du Coffre et du Reliquaire uniformisés en `44 × 44` ;
- test 011 couvrant rangs, coûts, RNG, identification unitaire/groupée, consultation et interaction.

## Consolidation validée — Scripts et architecture

Fait :

- comportement de fermeture des fenêtres centralisé sans déplacer leur mise en page hors des scènes ;
- rendu commun des objets, raretés, compteurs et aperçus de drag-and-drop centralisé pour les slots ;
- anciennes branches optionnelles et fonctions inutilisées retirées des services du Village ;
- liste des Artéfacts devenue l’unique source de vérité, sans dictionnaire de compteurs à synchroniser manuellement ;
- traces de debug retirées des boucles de dégâts et de collecte ;
- règles de responsabilité ajoutées à `PROJECT_RULES.md` ;
- tests 001 à 011 et boucle du spawner conservés comme filet de non-régression.

## Bloc validé — Mort et retour au Village

Fait techniquement :

- à 0 PV, le personnage cesse toute action, se réduit puis disparaît pendant 0,85 s ;
- la fenêtre de défaite affiche actuellement : « Vous avez succombé. Les Artéfacts que vous portiez sont retournés à l’Oubli. » ;
- la fenêtre apparaît après 0,55 s de silence, puis le bouton `RETOUR AU VILLAGE` déclenche le fondu au blanc et révèle le Hub restauré ;
- une défaite enregistre une expédition non sûre dans le Journal ;
- les Artéfacts portés sont perdus, tandis que les Memory Pearls, l’équipement, le Coffre et la Résonance sont conservés ;
- la Zone, ses ennemis et ses pickups sont nettoyés avant le prochain départ ;
- test 012 couvrant disparition, texte, perte, conservation, résultat et retour.

Ce bloc fournit la séquence technique de fin de run, mais sa cause mécanique et son vocabulaire doivent être remplacés par la Résistance à l’Impermanence et la dissolution. Il n’est donc pas considéré comme la version narrative finale.

## Bloc validé — Sauvegarde durable V1

Fait :

- fichier JSON versionné sous `user://`, qui ignore un fichier invalide ou d’une version inconnue ;
- chargement au démarrage puis retour systématique au Village, sans reprise d’expédition en cours ;
- persistance des Memory Pearls, Sac, Coffre, équipement, Résonance, Artéfacts sécurisés et Artéfacts présents au Village ;
- exclusion des Artéfacts transportés pendant une expédition, afin que la dissolution et l’extraction anticipée conservent leurs conséquences ;
- sauvegarde automatique après les changements de progression durable ;
- bouton `SAUVEGARDER` dans Pause, qui écrit la même sauvegarde sans fermer le menu ;
- indicateur bref en haut à gauche pour chaque sauvegarde automatique ou manuelle ;
- test 013 couvrant écriture, rechargement, exclusion du transporté, menu Pause et indicateur.

## Bloc validé — Écran d’accueil V1

Fait :

- fond blanc plein écran et titre officiel du prototype Unity : `FOR WHAT REMAINS`, sur deux lignes ;
- actions centrales simples : `NOUVELLE PARTIE`, `CHARGER PARTIE` et `OPTIONS` ;
- `CHARGER PARTIE` indisponible tant qu’aucune sauvegarde n’existe ;
- nouvelle partie immédiate sans sauvegarde, ou confirmation explicite avant d’effacer une partie existante ;
- nouvelle partie réinitialisant Perles, Sac, Coffre, équipement, Artéfacts et Résonance à sa valeur initiale, puis revenant au Village ;
- panneau Options servant de point d’entrée, avec un bouton `CONTRÔLES` vers sa page dédiée ;
- placeholders désactivés et lisibles pour les futurs réglages Audio, Affichage et Accessibilité ;
- jeu mis en pause tant que l’accueil est affiché ;
- fermeture de l’accueil par le même fondu au blanc que le retour après la dissolution, avant de révéler le Village ;
- test 014 couvrant titre, fond, actions, confirmation, Options, contrôles, fondu et réinitialisation.
- validation humaine de la hiérarchie, des libellés, de l’espacement et du retour après nouvelle partie.

## Décision validée — Pas de checkpoint d’expédition

Le checkpoint d’expédition est annulé. Avec l’arrivée future des boss et d’une progression narrative, reprendre au dernier jalon ferait avancer trop vite la structure du jeu et affaiblirait la boucle principale.

La dissolution reste donc un retour au Village : les Artéfacts transportés sont perdus, la progression durable sécurisée est conservée, et la prochaine expédition repart comme une nouvelle tentative.

## Bloc validé — Cohérence des menus

Fait :

- Échap quitte toute interface modale : services du Village, Sac, Journal, confirmations, Pause, Options et écran de dissolution ;
- une modale ouverte bloque l’ouverture du Sac, du Journal, de Pause, de l’Exploration et de l’Extraction, afin que deux frames ne se superposent jamais ;
- Options ouvertes depuis Pause masquent le titre, restent dans leur contexte de jeu et reviennent directement à la partie ;
- le joueur conserve l’auto-attaque d’origine ; aucun réglage ou clic d’attaque manuelle n’est présent ;
- tests 006, 010 et 014 conservés pour le Sac, les services du Village et les retours de l’écran Options.

## Bloc planifié — Résistance à l’Impermanence

Statut : **à lancer**.

But : remplacer la Vie active en expédition par une jauge de Résistance à l’Impermanence cohérente avec le lore, sans créer une seconde jauge concurrente. La Permanence commence à `0` sans équipement mais la jauge de résistance commence pleine : le joueur ne se dissout jamais instantanément au début du jeu.

### Base de premier playtest

- Résistance maximale initiale : `100` ;
- résistance remise à `100` au début de chaque nouvelle expédition ;
- aucune restauration automatique entre les Zones ;
- Permanence initiale sans équipement : `0` ;
- dégâts ennemis et érosion naturelle réduisent la même jauge ;
- le dash ne consomme aucune Résistance à l’Impermanence et conserve son fonctionnement actuel ;
- aucune autre action volontaire du joueur ne consomme cette jauge ;
- érosion active uniquement pendant une expédition réellement jouable ;
- érosion suspendue dans le Village, en pause réelle, pendant les transitions et après la dissolution.

Taux d’érosion initiaux, éditables et non définitifs :

| Strate | Érosion par seconde | Perte théorique en 3 minutes |
|---|---:|---:|
| 1 | 0,08 | 14,4 |
| 2 | 0,12 | 21,6 |
| 3 | 0,18 | 32,4 |
| 4 | 0,27 | 48,6 |
| 5 | 0,40 | 72 |
| 6 | 0,60 | 108 |

Réduction initiale par la Permanence :

```text
multiplicateur_erosion = 100.0 / (100.0 + permanence)
erosion_finale = erosion_de_strate * multiplicateur_erosion
```

Repères de test : `0` Permanence reçoit 100 % de l’érosion, `20` en reçoit 83,3 %, `50` en reçoit 66,7 % et `100` en reçoit 50 %.

Cible de ressenti : sans équipement spécialisé, la Strate 1 doit permettre trois Zones confortables et une quatrième tendue mais encore possible. La Strate 3 doit commencer à former un mur de progression nécessitant de meilleurs équipements et davantage de Résonance.

### À faire

- renommer et requalifier la jauge active du joueur en Résistance à l’Impermanence dans les Strates ;
- séparer explicitement la jauge de Résistance et la statistique d’équipement `Permanence` ;
- faire diminuer cette résistance lors des dégâts reçus et par une érosion naturelle continue pendant l’expédition ;
- appliquer les taux d’érosion éditables par Strate ;
- appliquer la formule de réduction par la Permanence ;
- suspendre totalement l’érosion dans le Village, pendant les pauses et transitions ;
- restaurer la jauge au début d’une nouvelle expédition, jamais au simple changement de Zone ;
- garantir que le dash, le déplacement, les attaques et la supercharge ne dépensent pas de Résistance à l’Impermanence ;
- déclencher à zéro la séquence existante de disparition, perte du transporté et retour au Village, désormais définie comme une dissolution ;
- remplacer les textes de mort et de défaite par le vocabulaire canonique de l’Impermanence ;
- raccorder au moins un effet d’équipement éditable de Permanence ;
- préserver la Résonance comme limite d’équipement et lien indirect vers l’accès aux Strates profondes ;
- afficher au minimum la valeur actuelle/maximale et le taux d’érosion actif dans le HUD de test ;
- enregistrer pour le playtest la durée du run, la durée par Zone, la Strate maximale, la perte par érosion, la perte par attaques, la Permanence équipée et la cause de fin ;
- conserver la Vie uniquement comme concept narratif futur dans le Village, sans mécanique active dans ce chantier ;
- ajouter `tests/test_chantier_015.gd` couvrant dégâts, érosion, progression par Strate, Permanence, absence d’érosion au Village, absence de coût du dash, dissolution, pertes, conservation et bonus d’équipement.

### Terminé lorsque

- aucune interface d’expédition ne présente plus la jauge principale comme des PV ou de la Vie ;
- dégâts et temps hors du Village réduisent la même source de vérité ;
- `0` Permanence ne provoque aucune dissolution instantanée et autorise le parcours attendu des premières Zones ;
- le taux d’érosion augmente avec la Strate ;
- le dash peut être utilisé librement sans modifier la jauge ;
- zéro résistance produit une dissolution et non une mort classique ;
- les pertes et la sauvegarde durable restent conformes aux tests 012 et 013 ;
- le Village ne déclenche aucune érosion ;
- l’équipement et la Résonance participent lisiblement à la capacité d’aller plus loin ;
- les mesures de playtest permettent de distinguer les pertes par combat des pertes par érosion ;
- les tests 001 à 015 et la boucle du spawner passent en headless, puis le ressenti de l’érosion est validé en jeu.

### Hors scope

- mécanique active de Vie ;
- résurrection ;
- seconde jauge de survie ;
- coût d’Impermanence pour le dash ou une autre action du joueur ;
- checkpoint ;
- onboarding ;
- équilibrage définitif de toutes les Strates et de tous les équipements.

## Chantier clôturé — Contrôles tactiles mobiles et navigation manette

Source de référence : prototype Unity initial, notamment `MobileTouchMover2D`, `MobileFollowCamera2D`, `PrototypeHudViewport2D` et le rail d’actions du HUD.

Comportement attendu :

- le monde conserve exactement la même composition, les mêmes coordonnées et les mêmes règles qu’en desktop ;
- seul le cadre de caméra change avec le ratio : le portrait reprend le jeu desktop légèrement zoomé et recadré, avec une partie du monde qui dépasse hors écran, sans déplacer ni redimensionner le gameplay ;
- le HUD s’adapte séparément au paysage et au portrait, reste dans la zone sûre de l’appareil et ne modifie jamais la caméra ou le monde ;
- le déplacement tactile reprend le joystick flottant du prototype Unity, avec zone morte, amplitude progressive et ancre qui suit le doigt ;
- un swipe court et rapide dans la zone de déplacement déclenche le dash ;
- le HUD existant couvre Sac, Journal, exploration, extraction et changement de Zone ; la superattaque repose sur un maintien immobile et les services restent accessibles directement au tap ;
- l’attaque reste exclusivement automatique : aucun tap ou bouton d’attaque manuelle ;
- une modale ouverte bloque le déplacement, le dash, la supercharge et les interactions de monde, et consomme les touchers reçus ;
- clavier et comportement desktop validés restent inchangés.

Fait dans la branche :

- orientation mobile configurée sur le capteur complet, autorisant portrait, paysage et leurs rotations inversées ;
- détection d’orientation centralisée dans le scaler global à partir du cadre réellement affiché ;
- signal de changement différé après la rotation native pour attendre la nouvelle taille de fenêtre Android/iOS ;
- HUD responsive et caméra raccordés à la même détection, sans confondre orientation paysage et absence de tactile ;
- HUD permanent ancré sur le cadre réellement visible, sans étirer les panneaux ou le monde ;
- actions du HUD portrait portées à `122 × 60`, rapprochées et maintenues dans la zone basse utilisable ;
- bouton menu `☰` présent dans les deux orientations, relié à Pause et consommant son toucher avant les interactions du monde ;
- HUD revenu à ses boutons textuels afin de préserver la navigation tactile ;
- indicateur de sauvegarde décliné en deux layouts éditables : discret en desktop et décalé sous le menu en portrait, sans modifier le cadrage du monde ;
- action `SAUVEGARDER` de Pause déclenchant l’écriture et son retour visuel ;
- conteneurs passifs du HUD laissés en propagation : le HUD plein écran ne bloque plus les touches du monde hors de ses boutons ;
- origine du tactile inactif identifiée : aucun contrôleur tactile Godot n’était relié au joueur, tandis que les validations existantes ne couvraient que les boutons et les layouts ;
- contrôleur `TouchControls` actif uniquement sur un écran tactile, sans aucun `Control` plein écran ni rendu susceptible de masquer le HUD ;
- contrôle flottant invisible porté depuis `MobileTouchMover2D` : zone morte proportionnelle, amplitude progressive, confort après maintien et ancre suivant le doigt ;
- swipe court et rapide porté avec des seuils proportionnels au cadre pour déclencher le dash existant sans modifier son équilibrage ;
- rail de boutons d’actions tactiles retiré ; un maintien immobile de `0,5 s` prépare la Super et son relâchement la déclenche, comme dans le prototype Unity ;
- capture tactile ne consommant jamais l’événement avant le HUD, avec exclusion explicite des boutons visibles afin qu’un tap UI ne démarre jamais le déplacement ;
- calques passifs `SaveIndicator` (au-dessus du HUD) et `MemoryPearlIndicator` rendus intégralement transparents aux événements ; les marges du HUD propagent les taps hors boutons vers le monde ;
- tap court et immobile n’importe où dans la zone de jeu relayé vers le service visible le plus proche dès que le joueur est dans sa portée d’interaction ; les boutons du HUD restent prioritaires ; les voiles des fenêtres absorbent le geste complet et ne se ferment qu’au relâchement pour empêcher toute interaction avec le jeu en arrière-plan ;
- boutons du HUD et menu burger affichés uniquement lorsque les contrôles tactiles sont actifs, en portrait comme en paysage ;
- services du Village dotés d’une composition portrait dédiée et éditable dans `scenes/ui/VillageServicesMobileLayout.tscn`, avec l’Archiviste, le Coffre et le Reliquaire dupliqués ;
- au Reliquaire, le Sac reste en six colonnes et affiche les six équipements portés en deux colonnes séparées ; la vente est organisée en trois colonnes ;
- au Coffre, le Sac et les équipements portés forment la même rangée, les équipements pouvant être déplacés directement vers un Coffre étendu à 24 emplacements (8×3) ;
- caméra recalée immédiatement après chaque téléportation du joueur, afin d’éviter son décalage au premier affichage du hub ou d’une zone ;
- le composant responsive centre désormais le pivot de chaque canvas avant scale, pour éviter tout décalage des interfaces lorsqu’elles sont agrandies ;
- ouverture d’une modale annulant immédiatement mouvement et charge tactiles actifs ;
- tests 008 et 002 validant les deux références d’écran, les layouts, le zoom caméra et le gameplay desktop.
- test 007 validant le bouton Pause depuis le Hub, la reprise et la boucle Hub/expédition.
- test 013 validant la sauvegarde déclenchée depuis le menu Pause jusqu’au fichier et à l’indicateur.
- test `test_mobile_touch_controls.gd` validant événement tactile réel, absence de calque bloquant, mouvement invisible, relâchement, swipe-dash, maintien de Super et blocage modal.
- navigation manette unifiée : le premier appui directionnel révèle le premier contrôle réellement visible de la frame ; les contrôles du sac, des services et des menus suivent le même comportement ;
- bouton Sud/A ferme les modales sans déclencher de dash au retour en jeu ; les Réglages ouverts depuis Pause reviennent à la Pause ;
- focus des objets de Coffre affichant leurs détails dans le panneau de la page active ;
- sauvegardes de transactions du Hub regroupées, sans persister les gains temporaires d’une expédition ;
- validation fonctionnelle du chantier acceptée.

Terminé lorsque :

- le monde ne change pas de structure entre desktop, paysage mobile et portrait mobile ;
- la caméra reproduit le principe de cadrage Unity sans étirer le rendu ;
- le HUD respecte les zones sûres et toutes ses actions sont atteignables au pouce ;
- toucher un bouton ou une modale ne produit aucune action de gameplay parasite ;
- déplacement, dash, supercharge, interaction et navigation des menus fonctionnent sur appareil tactile ;
- les tests historiques des menus et du joueur passent, puis le ressenti est validé sur un appareil mobile.

## Prochaine action unique

Préparer le chantier « Résistance à l’Impermanence » : règles d’érosion par Strate, permanence des équipements, dissolution et textes de jeu.

## Ordre restant

### 1. Résistance à l’Impermanence

Remplacement de la Vie active, érosion progressive par Strate, Permanence d’équipement, dissolution, textes canoniques et télémétrie de playtest. Le dash reste gratuit.

### 2. Trois builds et validation mobile

Stabiliser les cibles prévues et revalider les interactions tactiles sur appareil.

### 3. Première session complète

Onboarding, première expédition, extraction, identification, équipement, deuxième départ et validation mobile.

## Validation actuelle

Avant le prochain chantier, lancer `tests/test_chantier_001.gd` à `tests/test_chantier_014.gd`, puis `tests/test_enemy_spawner_loop.gd` en mode headless. Ajouter ensuite une validation dédiée à la Résistance à l’Impermanence.
