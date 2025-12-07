# Tasks: Core Gameplay - Crocket

**Input**: Design documents from `/specs/001-core-gameplay/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

**Tests**: Inclus (constitution exige GUT testing)

**Organization**: Tâches groupées par user story pour implémentation et test indépendants.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Peut tourner en parallèle (fichiers différents, pas de dépendances)
- **[Story]**: User story concernée (US1-US8)
- Chemins exacts dans les descriptions

## Path Conventions

Structure Godot depuis plan.md:
- Scènes: `scenes/`
- Scripts: `scripts/`
- Tests: `tests/`
- Assets: `assets/`

---

## Phase 1: Setup (Infrastructure partagée)

**Purpose**: Initialisation du projet Godot et structure de base

- [ ] T001 Créer le projet Godot 4.3+ avec project.godot
- [ ] T002 [P] Créer la structure de dossiers: scenes/, scripts/, assets/, tests/
- [ ] T003 [P] Créer les sous-dossiers scenes: main/, player/, rocket/, arena/, powerups/, ui/
- [ ] T004 [P] Créer les sous-dossiers scripts: autoload/, resources/, components/
- [ ] T005 [P] Créer les sous-dossiers assets: sprites/, audio/, fonts/
- [ ] T006 Installer GUT (Godot Unit Testing) via AssetLib dans addons/gut/
- [ ] T007 Activer le plugin GUT dans Project Settings > Plugins

---

## Phase 2: Foundational (Prérequis bloquants)

**Purpose**: Infrastructure core nécessaire AVANT toute user story

**CRITICAL**: Aucune user story ne peut commencer avant la fin de cette phase

- [ ] T008 Créer EventBus autoload dans scripts/autoload/event_bus.gd
- [ ] T009 [P] Créer GameState autoload dans scripts/autoload/game_state.gd
- [ ] T010 [P] Créer ObjectPool autoload dans scripts/autoload/object_pool.gd
- [ ] T011 [P] Créer InputManager autoload dans scripts/autoload/input_manager.gd
- [ ] T012 Enregistrer les autoloads dans Project Settings > Globals
- [ ] T013 Configurer les collision layers (Players, Walls, Rockets, Explosions, PowerUps, DeflectZone) dans Project Settings
- [ ] T014 Configurer les inputs multi-joueurs dans Project Settings > Input Map (move_*, fire_*, deflect_* pour 4 joueurs)
- [ ] T015 Créer la scène principale game.tscn dans scenes/main/

**Checkpoint**: Foundation ready - implémentation des user stories peut commencer

---

## Phase 3: User Story 1 - Déplacement du joueur (Priority: P1) MVP

**Goal**: Le joueur peut se déplacer dans les 4 directions et est bloqué par les murs

**Independent Test**: Lancer le jeu, vérifier que ZQSD/flèches déplacent le personnage et qu'il ne traverse pas les murs

### Tests for User Story 1

- [ ] T016 [P] [US1] Test unitaire déplacement dans tests/test_player_movement.gd

### Implementation for User Story 1

- [ ] T017 [P] [US1] Créer PlayerData resource dans scripts/resources/player_data.gd
- [ ] T018 [US1] Créer la scène Player (CharacterBody2D) dans scenes/player/player.tscn
- [ ] T019 [US1] Implémenter le script player.gd avec move_and_slide() dans scenes/player/player.gd
- [ ] T020 [US1] Ajouter CollisionShape2D au Player
- [ ] T021 [US1] Ajouter Sprite2D placeholder au Player
- [ ] T022 [US1] Implémenter la gestion des inputs par player_id dans player.gd
- [ ] T023 [US1] Implémenter facing_direction basé sur le dernier mouvement
- [ ] T024 [US1] Créer une arène de test minimale avec TileMap dans scenes/arena/arena_test.tscn
- [ ] T025 [US1] Ajouter collision aux tiles de mur dans le TileSet
- [ ] T026 [US1] Tester le déplacement avec 2 joueurs dans game.tscn

**Checkpoint**: US1 fonctionnelle - joueur se déplace et collision avec murs OK

---

## Phase 4: User Story 2 - Tir de roquette (Priority: P1)

**Goal**: Le joueur peut tirer une roquette dans sa direction avec cooldown de 3s

**Independent Test**: Appuyer sur tir, vérifier qu'une roquette part dans la bonne direction, attendre 3s pour retirer

### Tests for User Story 2

- [ ] T027 [P] [US2] Test unitaire tir et cooldown dans tests/test_rocket_fire.gd

### Implementation for User Story 2

- [ ] T028 [P] [US2] Créer la scène Rocket (Area2D) dans scenes/rocket/rocket.tscn
- [ ] T029 [US2] Implémenter rocket.gd avec mouvement linéaire dans scenes/rocket/rocket.gd
- [ ] T030 [US2] Ajouter CollisionShape2D à la Rocket
- [ ] T031 [US2] Ajouter Sprite2D placeholder à la Rocket
- [ ] T032 [US2] Implémenter spawn de roquette dans player.gd (action fire)
- [ ] T033 [US2] Implémenter cooldown de 3s dans player.gd avec Timer
- [ ] T034 [US2] Connecter signal body_entered pour détecter collisions mur/joueur
- [ ] T035 [US2] Implémenter destruction du joueur touché via EventBus.player_died
- [ ] T036 [US2] Intégrer ObjectPool pour les roquettes

**Checkpoint**: US2 fonctionnelle - tir de roquette avec cooldown et collision

---

## Phase 5: User Story 3 - Explosion en croix (Priority: P1)

**Goal**: Les roquettes explosent en croix (4 directions) sur 2 tiles, détruisant murs destructibles

**Independent Test**: Faire exploser une roquette, vérifier propagation en croix et destruction des murs

### Tests for User Story 3

- [ ] T037 [P] [US3] Test unitaire explosion en croix dans tests/test_explosion.gd

### Implementation for User Story 3

- [ ] T038 [P] [US3] Créer la scène Explosion dans scenes/rocket/explosion.tscn
- [ ] T039 [P] [US3] Créer la scène ExplosionFlame (Area2D) dans scenes/rocket/explosion_flame.tscn
- [ ] T040 [US3] Implémenter explosion.gd avec propagation en croix dans scenes/rocket/explosion.gd
- [ ] T041 [US3] Implémenter explosion_flame.gd avec détection de collision dans scenes/rocket/explosion_flame.gd
- [ ] T042 [US3] Appeler explosion depuis rocket.gd lors de collision
- [ ] T043 [US3] Implémenter arrêt de propagation sur mur indestructible
- [ ] T044 [US3] Implémenter destruction de mur destructible via TileMap
- [ ] T045 [US3] Implémenter mort du joueur touché par flamme
- [ ] T046 [US3] Ajouter animation de propagation avec Tween (tile par tile)
- [ ] T047 [US3] Intégrer ObjectPool pour les flammes

**Checkpoint**: US3 fonctionnelle - explosions en croix avec destruction

---

## Phase 6: User Story 4 - Renvoi de roquette (Priority: P1)

**Goal**: Le joueur peut renvoyer une roquette frontale avec timing précis (~200ms)

**Independent Test**: Tirer une roquette vers un joueur, appuyer renvoi au bon moment, vérifier inversion

### Tests for User Story 4

- [ ] T048 [P] [US4] Test unitaire renvoi dans tests/test_deflection.gd

### Implementation for User Story 4

- [ ] T049 [P] [US4] Créer DeflectZone (Area2D enfant) dans player.tscn
- [ ] T050 [US4] Configurer DeflectZone en arc ~90° devant le joueur
- [ ] T051 [US4] Implémenter deflectable.gd component dans scripts/components/deflectable.gd
- [ ] T052 [US4] Implémenter fenêtre de renvoi (200ms) dans player.gd
- [ ] T053 [US4] Implémenter cooldown de renvoi (0.5s) dans player.gd
- [ ] T054 [US4] Implémenter détection roquette dans DeflectZone
- [ ] T055 [US4] Implémenter inversion de direction dans rocket.gd (méthode deflect)
- [ ] T056 [US4] Mettre à jour last_deflector_id lors du renvoi
- [ ] T057 [US4] Ajouter animation de renvoi (même sans roquette)
- [ ] T058 [US4] Émettre signal EventBus.rocket_deflected

**Checkpoint**: US4 fonctionnelle - mécanique de renvoi complète

---

## Phase 7: User Story 5 - Timer de roquette (Priority: P2)

**Goal**: Les roquettes explosent automatiquement après 5 secondes

**Independent Test**: Tirer une roquette dans le vide, vérifier explosion après 5s

### Tests for User Story 5

- [ ] T059 [P] [US5] Test unitaire timer dans tests/test_rocket_timer.gd

### Implementation for User Story 5

- [ ] T060 [US5] Créer timer_lifetime.gd component dans scripts/components/timer_lifetime.gd
- [ ] T061 [US5] Ajouter Timer (5s) à la scène Rocket
- [ ] T062 [US5] Connecter timeout à explosion dans rocket.gd
- [ ] T063 [US5] S'assurer que le timer ne se reset pas lors du renvoi

**Checkpoint**: US5 fonctionnelle - roquettes explosent après timeout

---

## Phase 8: User Story 6 - Condition de victoire (Priority: P2)

**Goal**: Détecter le dernier joueur vivant et déclarer la victoire du round

**Independent Test**: Éliminer tous les joueurs sauf un, vérifier affichage victoire

### Tests for User Story 6

- [ ] T064 [P] [US6] Test unitaire condition victoire dans tests/test_game_state.gd

### Implementation for User Story 6

- [ ] T065 [US6] Implémenter tracking des joueurs vivants dans game_state.gd
- [ ] T066 [US6] Écouter EventBus.player_died pour mettre à jour alive_players
- [ ] T067 [US6] Détecter quand 1 seul joueur reste (ou 0 pour match nul)
- [ ] T068 [US6] Émettre signal round_ended avec winner_id
- [ ] T069 [US6] Implémenter incrémentation du score dans game_state.gd
- [ ] T070 [US6] Créer scène round_end.tscn dans scenes/main/
- [ ] T071 [US6] Afficher le vainqueur et les scores dans round_end.tscn
- [ ] T072 [US6] Implémenter transition round_end → nouveau round ou game_end
- [ ] T073 [US6] Détecter game_end quand un joueur atteint rounds_to_win (3)

**Checkpoint**: US6 fonctionnelle - rounds et victoire fonctionnent

---

## Phase 9: User Story 7 - Arène avec obstacles (Priority: P2)

**Goal**: Arène générée avec murs destructibles/indestructibles, taille selon joueurs

**Independent Test**: Charger une arène, vérifier bordures, piliers, murs destructibles

### Tests for User Story 7

- [ ] T074 [P] [US7] Test unitaire génération arène dans tests/test_arena.gd

### Implementation for User Story 7

- [ ] T075 [US7] Créer TileSet avec tiles: sol, mur_indestructible, mur_destructible dans assets/
- [ ] T076 [US7] Créer scène arena.tscn avec TileMap dans scenes/arena/
- [ ] T077 [US7] Implémenter arena.gd avec génération procédurale dans scenes/arena/arena.gd
- [ ] T078 [US7] Générer bordures (murs indestructibles)
- [ ] T079 [US7] Générer piliers internes (pattern grille, indestructibles)
- [ ] T080 [US7] Générer murs destructibles (60% cases libres)
- [ ] T081 [US7] Réserver zones de spawn (coins) sans murs destructibles
- [ ] T082 [US7] Implémenter taille variable: 11x9 (2J) ou 13x11 (3-4J)
- [ ] T083 [US7] Placer les spawn_points aux coins
- [ ] T084 [US7] Connecter destruction de mur à la TileMap dans explosion.gd

**Checkpoint**: US7 fonctionnelle - arènes générées correctement

---

## Phase 10: User Story 8 - Power-ups (Priority: P2)

**Goal**: Power-ups apparaissent à la destruction des murs et améliorent le joueur

**Independent Test**: Détruire un mur, ramasser un power-up, vérifier l'effet

### Tests for User Story 8

- [ ] T085 [P] [US8] Test unitaire power-ups dans tests/test_powerups.gd

### Implementation for User Story 8

- [ ] T086 [P] [US8] Créer PowerUpData resource dans scripts/resources/powerup_data.gd
- [ ] T087 [US8] Créer scène PowerUp (Area2D) dans scenes/powerups/powerup.tscn
- [ ] T088 [US8] Implémenter powerup.gd avec types enum dans scenes/powerups/powerup.gd
- [ ] T089 [US8] Implémenter spawn de power-up (30% chance) lors destruction mur
- [ ] T090 [US8] Implémenter probabilités par type (RANGE 25%, SPEED 20%, COOLDOWN 20%, SHIELD 15%, FAST_ROCKET 20%)
- [ ] T091 [US8] Implémenter collecte par le joueur (body_entered)
- [ ] T092 [US8] Implémenter effet RANGE: +1 explosion_range_bonus dans player.gd
- [ ] T093 [US8] Implémenter effet SPEED: speed_multiplier = 1.5 dans player.gd
- [ ] T094 [US8] Implémenter effet COOLDOWN: cooldown_reduction = 1.0 dans player.gd
- [ ] T095 [US8] Implémenter effet SHIELD: has_shield = true dans player.gd
- [ ] T096 [US8] Implémenter consommation du shield lors d'un hit
- [ ] T097 [US8] Implémenter effet FAST_ROCKET: rocket_speed_bonus = 1.5 dans player.gd
- [ ] T098 [US8] Appliquer rocket_speed_bonus lors du spawn de roquette
- [ ] T099 [US8] Appliquer explosion_range_bonus lors de l'explosion
- [ ] T100 [US8] Ajouter sprites distincts par type de power-up

**Checkpoint**: US8 fonctionnelle - tous les power-ups fonctionnent

---

## Phase 11: Polish & Cross-Cutting Concerns

**Purpose**: Améliorations affectant plusieurs user stories

- [ ] T101 [P] Créer main_menu.tscn dans scenes/main/ (sélection joueurs, start)
- [ ] T102 [P] Créer HUD in-game dans scenes/ui/hud.tscn (scores, round)
- [ ] T103 [P] Créer scoreboard dans scenes/ui/scoreboard.tscn
- [ ] T104 Ajouter sprites finaux pour tous les éléments dans assets/sprites/
- [ ] T105 [P] Ajouter effets sonores (tir, explosion, renvoi, victoire) dans assets/audio/
- [ ] T106 Ajouter animations (mouvement joueur, explosion, renvoi)
- [ ] T107 Optimiser avec object pooling complet (vérifier toutes les allocations)
- [ ] T108 Tester performance: 4 joueurs, 10 roquettes, 60 FPS stable
- [ ] T109 Valider tous les tests GUT passent
- [ ] T110 Valider quickstart.md avec fresh install

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Aucune dépendance - peut démarrer immédiatement
- **Foundational (Phase 2)**: Dépend de Setup - BLOQUE toutes les user stories
- **User Stories (Phase 3-10)**: Toutes dépendent de Foundational
  - US1-US4 (P1): Dépendances séquentielles (US2 utilise player de US1, US3 utilise rocket de US2, US4 utilise rocket/player)
  - US5: Dépend de US2 (rocket)
  - US6: Dépend de US1 (player)
  - US7: Indépendante après Foundational
  - US8: Dépend de US7 (destruction murs) et US3 (explosion)
- **Polish (Phase 11)**: Dépend de toutes les user stories

### User Story Dependencies

```
US1 (Déplacement) ─────────────────────────────────────┐
     │                                                  │
     v                                                  │
US2 (Tir) ──────────────────────────────────┐          │
     │                                       │          │
     v                                       │          │
US3 (Explosion) ────────────────┐           │          │
     │                          │           │          │
     v                          │           │          │
US4 (Renvoi)                    │           │          │
                                │           │          │
US5 (Timer) ◄───────────────────┼───────────┘          │
                                │                       │
US6 (Victoire) ◄────────────────┼───────────────────────┘
                                │
US7 (Arène) ────────────────────┤
     │                          │
     v                          │
US8 (Power-ups) ◄───────────────┘
```

### Parallel Opportunities

**Setup (tous [P])**:
```
T002, T003, T004, T005 en parallèle
```

**Foundational**:
```
T009, T010, T011 en parallèle (après T008)
```

**User Stories P1 (séquentielles)**: US1 → US2 → US3 → US4

**User Stories P2 (partiellement parallèles)**:
- US5 peut démarrer dès US2 terminée
- US6 peut démarrer dès US1 terminée
- US7 peut démarrer dès Foundational terminée
- US8 doit attendre US7 et US3

---

## Implementation Strategy

### MVP First (User Story 1-4)

1. Compléter Phase 1: Setup
2. Compléter Phase 2: Foundational
3. Compléter Phase 3-6: US1-US4 (mécaniques core)
4. **STOP et VALIDER**: Gameplay de base jouable
5. Demo possible: 2 joueurs, déplacement, tir, explosion, renvoi

### Incremental Delivery

1. Setup + Foundational → Projet initialisé
2. US1 → Joueur se déplace (testable)
3. US2 → Joueur tire (testable)
4. US3 → Explosions fonctionnent (testable)
5. US4 → Renvoi fonctionne (MVP jouable!)
6. US5-US8 → Features additionnelles

### Parallel Team Strategy

Avec plusieurs développeurs après Foundational:

- **Dev A**: US1 → US2 → US3 → US4 (core gameplay)
- **Dev B**: US7 (arène) → US8 (power-ups)
- **Dev C**: US6 (game state/victoire) + Polish UI

---

## Notes

- [P] = fichiers différents, pas de dépendances
- [Story] = traçabilité vers user story
- Chaque user story est indépendamment testable (après ses dépendances)
- Tests GUT doivent échouer avant implémentation
- Commit après chaque tâche ou groupe logique
- Constitution: respecter Scene-Based Architecture et Signal-Driven Communication
