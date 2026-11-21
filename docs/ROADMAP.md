# For What Remains — Feuille de route et état d'avancement

> Où en est le projet et ce qui vient. Les éléments **[PROPOSÉ]** ne sont pas validés.

# État d'avancement

Le jeu est un prototype Godot qui a retrouvé le vertical slice Unity, avec un meilleur ressenti de combat et une architecture plus facile à modifier. Il existe une seule Région, en placeholders.

## Comparatif

| Domaine | Unity | Godot actuel | Reste à faire |
|---|---|---|---|
| Déplacement | Tactile, clavier, manette, dash | Clavier, tactile et manette, dash avec invincibilité | Le dash reste sans coût d'Impermanence |
| Combat | Auto-attaque, chargée, trois rôles | Auto-attaque, dash offensif, super, stun, recul, caméra, ralenti, normal / tank / distance | Équilibrage piloté par les données ; combat cathartique |
| Résistance à l'Impermanence | Absente | Les PV servent encore de jauge active | Résistance, érosion, dissolution, bonus d'équipement |
| Dissolution | Perte du transporté et retour | Disparition, perte des Artéfacts, résultat de run, retour au Village, vocabulaire de mort | Requalifier selon le lore de l'Impermanence |
| Génération | Seed, plan abstrait | Plan déterministe, TileMap, rendu séparé | Salles et chemins plus riches |
| Expédition | Zones, Strates, difficulté, checkpoints | Multi-Zones, Strates, compositions progressives, retour après défaite | Impermanence, boss, progression narrative |
| Sortie | Continuer, extraction sûre ou anticipée | Idem, avec Hub temporaire | Faille et compagnon d'extraction |
| Perles | Transportées puis sécurisées | Ramassage et conservation | Séparer transporté et durable |
| Artéfacts | Non identifiés, raretés, perte possible | Drop, pile générique, rareté cachée, identification, perte anticipée | Tables de loot, sécurisation durable |
| Équipement | Six slots, stats, Résonance | Six slots, compatibilités, Résonance, bonus actifs | Permanence, bonus de résistance, objets, équilibrage |
| Inventaire | Sac / Coffre 15 slots | Sac 18 slots, équipement, Coffre, drag-and-drop | Revalidation tactile sur appareil |
| Hub | Village et stations | Hub avec trois stations spatiales | Extraire le Village de la salle de test |
| Archiviste | Identification, Résonance | Identification unitaire et groupée, amélioration de Résonance | Équilibrage économique |
| Coffre | Dépôt et retrait | Dépôt et retrait d'équipements et d'Artéfacts | Revalidation tactile |
| Reliquaire | Vente | Panier, annulation, vente confirmée | Équilibrage des valeurs |
| Sauvegarde | Inventaire, équipement, Perles, Résonance, checkpoint | V1 versionnée, automatique et manuelle | Trois builds |
| Accueil | Menu blanc, reprise, nouvelle partie | Écran blanc, reprise conditionnelle, nouvelle partie confirmée, contrôles | Direction finale |
| Tutoriel | Rêve et première extraction | Absent | Première session |
| UI | Portrait / paysage, atelier de preview | DA, thème, HUD, inventaire, panneaux desktop et mobile | Revalidation tactile |
| Plateformes | Android et WebGL | Éditeur desktop | Revalidation mobile |

## Chantiers validés

1. **Projet, UI et placeholders** — architecture par domaines, polices, thème Millennium, système de résolution global, maquettes desktop et portrait, tests 001 à 008.
2. **Tactile et services responsive** — joystick, swipe-dash, super par maintien, HUD tactile, fenêtres de services recentrées, transferts rapides, anneau fléché du dernier ennemi.
3. **Fondation d'expédition** — Fragment / Région / Zone / Strate, génération déterministe, TileMap, compositions d'ennemis par Strate, caméra portrait, test 009.
4. **Équipement et services du Village** — modèle d'équipement, six slots, trois stations, Archiviste / Coffre / Reliquaire, test 010.
5. **Rareté, loot et identification** — cinq raretés et leurs formes, coûts, tirages, identification unitaire et groupée, test 011.
6. **Consolidation scripts et architecture** — fermeture des fenêtres centralisée, rendu commun des slots, source de vérité unique des Artéfacts.
7. **Mort et retour au Village** — séquence technique de fin de run, test 012 (à requalifier en dissolution).
8. **Sauvegarde durable V1** — test 013.
9. **Écran d'accueil V1** — test 014.
10. **Cohérence des menus** — Échap, blocage des modales superposées.
11. **Contrôles tactiles mobiles et navigation manette** — clos.

Les tests vivent dans `tests/` : `test_chantier_001` à `014`, `test_enemy_spawner_loop` et `test_mobile_touch_controls`.

---

# Feuille de route

## Chantier actif **[RÈGLE]**

**Résistance à l'Impermanence** (planifié, à lancer). Remplace la Vie active par la jauge de Résistance, sans seconde jauge concurrente.

**À faire :**
- renommer et requalifier la jauge active ; séparer la jauge et la statistique `Permanence` ;
- dégâts reçus et érosion naturelle continue réduisent la même source de vérité ;
- taux d'érosion éditables par Strate ; formule de réduction par la Permanence ;
- érosion suspendue au Village, en pause et pendant les transitions ;
- restauration au début d'une nouvelle expédition, jamais au simple changement de Zone ;
- garantir que dash, déplacement, attaques et supercharge ne coûtent rien ;
- à zéro : séquence existante de disparition, perte du transporté, retour au Village, désormais une dissolution ;
- remplacer les textes de mort et de défaite par le vocabulaire canonique ;
- raccorder au moins un effet d'équipement de Permanence ;
- afficher la valeur actuelle/maximale et le taux d'érosion dans le HUD de test ;
- enregistrer la télémétrie de playtest (voir GDD §3.3) ;
- `tests/test_chantier_015.gd` couvrant dégâts, érosion, progression par Strate, Permanence, absence d'érosion au Village, dash gratuit, dissolution, pertes, conservation, bonus d'équipement.

**Terminé lorsque :** aucune interface d'expédition ne présente la jauge comme des PV ; dégâts et temps réduisent la même source ; `0` Permanence ne dissout pas instantanément et permet de parcourir les premières Zones ; le taux croît avec la Strate ; le dash est libre ; zéro résistance produit une dissolution ; pertes et sauvegarde restent conformes ; le Village ne déclenche aucune érosion ; équipement et Résonance aident lisiblement à aller plus loin ; la télémétrie distingue combat et érosion ; tests 001 à 015 et boucle du spawner passent en headless ; le ressenti est validé en jeu.

## Focus choisi le 2026-11-21 **[PROPOSÉ — ordre à valider]**

Le focus déclaré : rendu DA tramé, combat cathartique avec impacts forts et ennemis qui encaissent, assets générés par code, puis tutoriel. Ordre recommandé, un chantier à la fois :

1. **DA + assets par code**, en un test d'une semaine maximum : `SubViewport` basse résolution, shader de gris et trame, tileset, trois silhouettes d'ennemis et particules d'impact générés par code. Terminé quand un APK tourne sur téléphone.
2. **Combat cathartique** dans le rendu final : arrêt sur image, éclats, morts spectaculaires, ennemis qui encaissent visiblement.
3. **Résistance à l'Impermanence**, car le tutoriel du Rêve se termine par une dissolution.
4. **Faille et compagnon d'extraction**, car le tutoriel enseigne le choix extraire / continuer.
5. **Tutoriel du Rêve.**

Avant tout chantier structurel : tous les tests doivent passer (voir `AGENTS.md`, processus de chantier).

## Ligne d'arrivée V1 **[PROPOSÉ — non validé]**

1. Un seul Fragment, 3 Régions, avec 2 Strates par Région (Strates 1 à 6).
2. Chaque Région : un tileset, deux nouveaux types d'ennemis, un boss.
3. Pas de combat final contre Oblivion : une confrontation narrative, comme le veut le canon.
4. Une seule fin en V1 : la fin C (transmission). Les fins A et B restent en banque d'idées.
5. La transmission prend une forme jouable simple, à concevoir avant le boss 3.
6. Extraction sans interface : faille et compagnon, le compagnon gardant une forme simple.
7. Un tutoriel du Rêve court, de 5 minutes environ.
8. Une expédition de 8 à 12 minutes ; V1 complète en 5 à 7 heures.
9. Modèle économique : jeu payant sans achats intégrés (à confirmer).
10. **« Fini »** : un inconnu termine la fin C sur un Android milieu de gamme, à 60 FPS stables, sans crash ni perte de sauvegarde, avec un build signé prêt pour le store.


## Ordre restant historique **[RÈGLE]**

1. Résistance à l'Impermanence.
2. Trois builds et validation mobile : stabiliser les cibles et revalider le tactile sur appareil.
3. Première session complète : onboarding, première expédition, extraction, identification, équipement, deuxième départ, validation mobile.

---
