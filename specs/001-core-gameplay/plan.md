# Implementation Plan: Core Gameplay - Crocket

**Branch**: `001-core-gameplay` | **Date**: 2025-12-07 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-core-gameplay/spec.md`

## Summary

Développement d'un jeu multijoueur local (2-4 joueurs) de type Bomberman en vue de dessus avec Godot 4. Les joueurs tirent des roquettes au lieu de poser des bombes, avec une mécanique de renvoi permettant de dévier les roquettes frontales. Explosions en croix, power-ups variés, arènes avec murs destructibles/indestructibles.

## Technical Context

**Language/Version**: GDScript (Godot 4.x)
**Primary Dependencies**: Godot Engine 4.3+, GUT (Godot Unit Testing)
**Storage**: N/A (jeu local, pas de persistance requise au-delà des scores de session)
**Testing**: GUT pour tests unitaires
**Target Platform**: Desktop (Windows, Linux, macOS)
**Project Type**: Single project (jeu Godot)
**Performance Goals**: 60 FPS stable, input-to-action < 50ms
**Constraints**: 4 joueurs max, 10 roquettes simultanées, local multiplayer uniquement
**Scale/Scope**: 1 arène de base, 5 types de power-ups, 8 user stories

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principe | Statut | Conformité |
|----------|--------|------------|
| I. Scene-Based Architecture | PASS | Chaque entité (Player, Rocket, Explosion, Arena, PowerUp) = scène indépendante |
| II. Signal-Driven Communication | PASS | EventBus autoload pour game_over, round_start, player_died, rocket_deflected |
| III. Séparation Logique/Présentation | PASS | Scripts logiques séparés des AnimationPlayers |
| IV. Testing via GUT | PASS | Tests prévus pour: tir, collision, renvoi, timer, power-ups |
| V. Performance First | PASS | Object pooling pour roquettes/explosions, collision native Godot |

**Constitution Gate: PASSED**

## Project Structure

### Documentation (this feature)

```text
specs/001-core-gameplay/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
└── tasks.md             # Phase 2 output (/speckit.tasks)
```

### Source Code (repository root) - IMPLEMENTED

```text
project.godot
scenes/
├── main/
│   ├── main_menu.tscn/.gd   # Menu principal (sélection joueurs)
│   └── game.tscn/.gd        # Scene de jeu principale + UI intégrée
├── player/
│   └── player.tscn/.gd      # CharacterBody2D joueur avec DeflectZone intégrée
├── rocket/
│   ├── rocket.tscn/.gd      # Area2D roquette avec Timer lifetime
│   ├── explosion.tscn/.gd   # Gestionnaire d'explosion en croix
│   └── explosion_flame.tscn/.gd  # Flamme individuelle (Area2D)
├── arena/
│   └── arena.tscn/.gd       # Arène avec génération procédurale + custom _draw()
└── powerups/
    └── powerup.tscn/.gd     # Power-up générique (Area2D)

scripts/
├── autoload/
│   ├── event_bus.gd         # Singleton signals globaux
│   ├── game_state.gd        # État du jeu (scores, round, alive players)
│   └── object_pool.gd       # Pool pour rockets, flames, powerups
└── resources/
    ├── player_data.gd       # Données statiques joueur (couleurs)
    └── powerup_data.gd      # Enum et données power-ups
```

**Implementation Notes**:
- Pas de TileMap avec textures: utilisation de custom `_draw()` pour le rendu de l'arène
- Murs créés dynamiquement comme `StaticBody2D` pour les collisions
- UI intégrée directement dans game.tscn (CanvasLayer avec Labels)
- `explosion_flame.tscn` ajouté pour gérer les flammes individuelles
- Utilisation de `call_deferred()` et `set_deferred()` pour éviter les erreurs de physics callbacks

## Complexity Tracking

> Aucune violation de constitution détectée. Pas de complexité injustifiée.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| - | - | - |
