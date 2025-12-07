# Tasks: Core Gameplay - Crocket

**Input**: Design documents from `/specs/001-core-gameplay/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

**Tests**: Non implémentés (GUT non installé)

**Organization**: Tâches groupées par user story pour implémentation et test indépendants.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Peut tourner en parallèle (fichiers différents, pas de dépendances)
- **[Story]**: User story concernée (US1-US8)
- Chemins exacts dans les descriptions

---

## Phase 1: Setup (Infrastructure partagée) ✅ COMPLETED

**Purpose**: Initialisation du projet Godot et structure de base

- [x] T001 Créer le projet Godot 4.3+ avec project.godot
- [x] T002 [P] Créer la structure de dossiers: scenes/, scripts/
- [x] T003 [P] Créer les sous-dossiers scenes: main/, player/, rocket/, arena/, powerups/
- [x] T004 [P] Créer les sous-dossiers scripts: autoload/, resources/
- [ ] ~~T005 [P] Créer les sous-dossiers assets: sprites/, audio/, fonts/~~ (non nécessaire - placeholders programmatiques)
- [ ] ~~T006 Installer GUT (Godot Unit Testing)~~ (reporté)
- [ ] ~~T007 Activer le plugin GUT~~ (reporté)

---

## Phase 2: Foundational (Prérequis bloquants) ✅ COMPLETED

**Purpose**: Infrastructure core nécessaire AVANT toute user story

- [x] T008 Créer EventBus autoload dans scripts/autoload/event_bus.gd
- [x] T009 [P] Créer GameState autoload dans scripts/autoload/game_state.gd
- [x] T010 [P] Créer ObjectPool autoload dans scripts/autoload/object_pool.gd
- [ ] ~~T011 [P] Créer InputManager autoload~~ (géré dans project.godot Input Map)
- [x] T012 Enregistrer les autoloads dans Project Settings > Globals
- [x] T013 Configurer les collision layers (Players, Walls, Rockets, Explosions, PowerUps, DeflectZone)
- [x] T014 Configurer les inputs multi-joueurs dans Input Map
- [x] T015 Créer la scène principale game.tscn dans scenes/main/

---

## Phase 3: User Story 1 - Déplacement du joueur ✅ COMPLETED

**Goal**: Le joueur peut se déplacer dans les 4 directions et est bloqué par les murs

### Tests for User Story 1
- [ ] T016 [P] [US1] Test unitaire déplacement (reporté)

### Implementation for User Story 1
- [x] T017 [P] [US1] Créer PlayerData resource dans scripts/resources/player_data.gd
- [x] T018 [US1] Créer la scène Player (CharacterBody2D) dans scenes/player/player.tscn
- [x] T019 [US1] Implémenter le script player.gd avec move_and_slide()
- [x] T020 [US1] Ajouter CollisionShape2D au Player
- [x] T021 [US1] Ajouter Sprite2D placeholder au Player (généré programmatiquement)
- [x] T022 [US1] Implémenter la gestion des inputs par player_id
- [x] T023 [US1] Implémenter facing_direction basé sur le dernier mouvement
- [x] T024 [US1] Créer arène avec collisions (custom _draw() + StaticBody2D dynamiques)
- [x] T025 [US1] Ajouter collision aux murs via StaticBody2D
- [x] T026 [US1] Tester le déplacement avec 2 joueurs

---

## Phase 4: User Story 2 - Tir de roquette ✅ COMPLETED

**Goal**: Le joueur peut tirer une roquette dans sa direction avec cooldown de 3s

### Tests for User Story 2
- [ ] T027 [P] [US2] Test unitaire tir et cooldown (reporté)

### Implementation for User Story 2
- [x] T028 [P] [US2] Créer la scène Rocket (Area2D) dans scenes/rocket/rocket.tscn
- [x] T029 [US2] Implémenter rocket.gd avec mouvement linéaire
- [x] T030 [US2] Ajouter CollisionShape2D à la Rocket
- [x] T031 [US2] Ajouter Sprite2D placeholder à la Rocket
- [x] T032 [US2] Implémenter spawn de roquette dans player.gd
- [x] T033 [US2] Implémenter cooldown de 3s avec Timer
- [x] T034 [US2] Connecter signal body_entered pour collisions mur/joueur
- [x] T035 [US2] Implémenter destruction du joueur touché via EventBus.player_died
- [x] T036 [US2] Intégrer ObjectPool pour les roquettes

---

## Phase 5: User Story 3 - Explosion en croix ✅ COMPLETED

**Goal**: Les roquettes explosent en croix (4 directions) sur 2 tiles

### Tests for User Story 3
- [ ] T037 [P] [US3] Test unitaire explosion en croix (reporté)

### Implementation for User Story 3
- [x] T038 [P] [US3] Créer la scène Explosion dans scenes/rocket/explosion.tscn
- [x] T039 [P] [US3] Créer la scène ExplosionFlame (Area2D) dans scenes/rocket/explosion_flame.tscn
- [x] T040 [US3] Implémenter explosion.gd avec propagation en croix
- [x] T041 [US3] Implémenter explosion_flame.gd avec détection de collision
- [x] T042 [US3] Appeler explosion depuis rocket.gd lors de collision
- [x] T043 [US3] Implémenter arrêt de propagation sur mur indestructible
- [x] T044 [US3] Implémenter destruction de mur destructible
- [x] T045 [US3] Implémenter mort du joueur touché par flamme
- [x] T046 [US3] Ajouter animation de propagation avec timers (tile par tile)
- [x] T047 [US3] Flammes instanciées comme enfants de l'explosion (pas ObjectPool)

**Implementation Note**: Les flammes sont créées comme enfants de l'Explosion node pour simplifier la gestion du cycle de vie. Utilisation de `call_deferred()` pour éviter les erreurs physics.

---

## Phase 6: User Story 4 - Renvoi de roquette ✅ COMPLETED

**Goal**: Le joueur peut renvoyer une roquette frontale avec timing précis (~200ms)

### Tests for User Story 4
- [ ] T048 [P] [US4] Test unitaire renvoi (reporté)

### Implementation for User Story 4
- [x] T049 [P] [US4] Créer DeflectZone (Area2D enfant) dans player.tscn
- [x] T050 [US4] Configurer DeflectZone en arc devant le joueur
- [ ] ~~T051 [US4] Implémenter deflectable.gd component~~ (intégré dans rocket.gd)
- [x] T052 [US4] Implémenter fenêtre de renvoi (200ms) dans player.gd
- [x] T053 [US4] Implémenter cooldown de renvoi (0.5s) dans player.gd
- [x] T054 [US4] Implémenter détection roquette dans DeflectZone
- [x] T055 [US4] Implémenter inversion de direction dans rocket.gd (méthode deflect)
- [x] T056 [US4] Mettre à jour last_deflector_id lors du renvoi
- [ ] ~~T057 [US4] Ajouter animation de renvoi~~ (reporté - polish)
- [x] T058 [US4] Émettre signal EventBus.rocket_deflected

---

## Phase 7: User Story 5 - Timer de roquette ✅ COMPLETED

**Goal**: Les roquettes explosent automatiquement après 5 secondes

### Tests for User Story 5
- [ ] T059 [P] [US5] Test unitaire timer (reporté)

### Implementation for User Story 5
- [ ] ~~T060 [US5] Créer timer_lifetime.gd component~~ (intégré dans rocket.gd)
- [x] T061 [US5] Ajouter Timer (5s) à la scène Rocket
- [x] T062 [US5] Connecter timeout à explosion dans rocket.gd
- [x] T063 [US5] Timer ne se reset pas lors du renvoi (vérifié)

---

## Phase 8: User Story 6 - Condition de victoire ✅ COMPLETED

**Goal**: Détecter le dernier joueur vivant et déclarer la victoire du round

### Tests for User Story 6
- [ ] T064 [P] [US6] Test unitaire condition victoire (reporté)

### Implementation for User Story 6
- [x] T065 [US6] Implémenter tracking des joueurs vivants dans game_state.gd
- [x] T066 [US6] Écouter EventBus.player_died pour mettre à jour alive_players
- [x] T067 [US6] Détecter quand 1 seul joueur reste (ou 0 pour match nul)
- [x] T068 [US6] Émettre signal round_ended avec winner_id
- [x] T069 [US6] Implémenter incrémentation du score dans game_state.gd
- [ ] ~~T070 [US6] Créer scène round_end.tscn~~ (UI intégrée dans game.tscn)
- [x] T071 [US6] Afficher le vainqueur et les scores (via Labels dans game.tscn)
- [x] T072 [US6] Implémenter transition vers nouveau round
- [x] T073 [US6] Détecter game_end quand un joueur atteint rounds_to_win (3)

---

## Phase 9: User Story 7 - Arène avec obstacles ✅ COMPLETED

**Goal**: Arène générée avec murs destructibles/indestructibles, taille selon joueurs

### Tests for User Story 7
- [ ] T074 [P] [US7] Test unitaire génération arène (reporté)

### Implementation for User Story 7
- [ ] ~~T075 [US7] Créer TileSet avec tiles~~ (remplacé par custom _draw())
- [x] T076 [US7] Créer scène arena.tscn dans scenes/arena/
- [x] T077 [US7] Implémenter arena.gd avec génération procédurale
- [x] T078 [US7] Générer bordures (murs indestructibles)
- [x] T079 [US7] Générer piliers internes (pattern grille, indestructibles)
- [x] T080 [US7] Générer murs destructibles (~40% cases libres)
- [x] T081 [US7] Réserver zones de spawn (coins) sans murs destructibles
- [x] T082 [US7] Implémenter taille variable selon joueurs
- [x] T083 [US7] Placer les spawn_points aux coins
- [x] T084 [US7] Connecter destruction de mur dans explosion.gd

**Implementation Note**: Utilisation de `_draw()` pour le rendu et création dynamique de `StaticBody2D` pour chaque mur.

---

## Phase 10: User Story 8 - Power-ups ✅ COMPLETED

**Goal**: Power-ups apparaissent à la destruction des murs et améliorent le joueur

### Tests for User Story 8
- [ ] T085 [P] [US8] Test unitaire power-ups (reporté)

### Implementation for User Story 8
- [x] T086 [P] [US8] Créer PowerUpData resource dans scripts/resources/powerup_data.gd
- [x] T087 [US8] Créer scène PowerUp (Area2D) dans scenes/powerups/powerup.tscn
- [x] T088 [US8] Implémenter powerup.gd avec types enum
- [x] T089 [US8] Implémenter spawn de power-up (30% chance) lors destruction mur
- [x] T090 [US8] Implémenter probabilités par type
- [x] T091 [US8] Implémenter collecte par le joueur (body_entered)
- [x] T092 [US8] Implémenter effet RANGE: +1 explosion_range
- [x] T093 [US8] Implémenter effet SPEED: speed_multiplier *= 1.5
- [x] T094 [US8] Implémenter effet COOLDOWN: -1s cooldown
- [x] T095 [US8] Implémenter effet SHIELD: has_shield = true
- [x] T096 [US8] Implémenter consommation du shield lors d'un hit
- [x] T097 [US8] Implémenter effet FAST_ROCKET: rocket_speed_multiplier *= 1.5
- [x] T098 [US8] Appliquer rocket_speed au spawn de roquette
- [x] T099 [US8] Appliquer explosion_range lors de l'explosion
- [x] T100 [US8] Sprites distincts par type (couleurs différentes via modulate)

---

## Phase 11: Polish & Cross-Cutting Concerns 🔄 PARTIAL

**Purpose**: Améliorations affectant plusieurs user stories

- [x] T101 [P] Créer main_menu.tscn dans scenes/main/ (sélection joueurs, start)
- [x] T102 [P] Créer UI in-game (CanvasLayer avec Labels pour scores, round, messages)
- [ ] ~~T103 [P] Créer scoreboard séparé~~ (intégré dans game.tscn)
- [ ] T104 Ajouter sprites finaux (actuellement placeholders programmatiques)
- [ ] T105 [P] Ajouter effets sonores
- [ ] T106 Ajouter animations (mouvement joueur, explosion, renvoi)
- [x] T107 Optimiser avec object pooling (rockets, powerups)
- [x] T108 Fix: Utiliser call_deferred/set_deferred pour physics callbacks
- [ ] T109 Valider tous les tests GUT passent (GUT non installé)
- [x] T110 Valider quickstart.md avec fresh install

---

## Summary

| Phase | Status | Tasks Done | Tasks Total |
|-------|--------|------------|-------------|
| Setup | ✅ | 4/7 | (3 reportés) |
| Foundational | ✅ | 7/8 | (1 non nécessaire) |
| US1 Déplacement | ✅ | 10/11 | (1 test reporté) |
| US2 Tir | ✅ | 9/10 | (1 test reporté) |
| US3 Explosion | ✅ | 10/11 | (1 test reporté) |
| US4 Renvoi | ✅ | 9/11 | (1 test + 1 polish) |
| US5 Timer | ✅ | 3/4 | (1 test reporté) |
| US6 Victoire | ✅ | 8/10 | (1 test + 1 intégré) |
| US7 Arène | ✅ | 9/11 | (1 test + 1 approach différent) |
| US8 Power-ups | ✅ | 15/16 | (1 test reporté) |
| Polish | 🔄 | 5/10 | |

**Total**: 89/109 tâches complétées (82%)

## Implementation Deviations

1. **Pas de TileMap**: Rendu via `_draw()` + `StaticBody2D` dynamiques pour les murs
2. **Pas de components séparés**: Logique intégrée dans les scripts principaux (rocket.gd, player.gd)
3. **GUT non installé**: Tests unitaires reportés
4. **UI simplifiée**: Intégrée dans game.tscn au lieu de scènes séparées
5. **Physics callbacks**: Utilisation systématique de `call_deferred()` et `set_deferred()`
6. **Flammes**: Instanciées comme enfants de Explosion au lieu du pool

---

## Notes

- Le jeu est jouable avec toutes les mécaniques core
- Contrôles: J1 (ZQSD + E/A), J2 (Flèches + RCtrl/RShift)
- Lancer: `./godot --path /home/pleymor/projects/crocket`
