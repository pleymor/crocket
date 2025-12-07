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

### Source Code (repository root)

```text
project.godot
scenes/
├── main/
│   ├── main_menu.tscn       # Menu principal
│   ├── game.tscn            # Scene de jeu principale
│   └── round_end.tscn       # Ecran fin de round
├── player/
│   ├── player.tscn          # CharacterBody2D joueur
│   └── player_hud.tscn      # Indicateur joueur (vie, power-ups)
├── rocket/
│   ├── rocket.tscn          # Area2D roquette
│   └── explosion.tscn       # Explosion en croix
├── arena/
│   ├── arena.tscn           # TileMap arène
│   ├── wall_destructible.tscn
│   └── wall_indestructible.tscn
├── powerups/
│   └── powerup.tscn         # Power-up générique
└── ui/
    ├── hud.tscn             # HUD in-game
    └── scoreboard.tscn      # Tableau des scores

scripts/
├── autoload/
│   ├── event_bus.gd         # Singleton signals globaux
│   ├── game_state.gd        # État du jeu (scores, round)
│   └── input_manager.gd     # Mapping inputs multi-joueurs
├── resources/
│   ├── player_data.gd       # Resource joueur
│   └── powerup_data.gd      # Resource power-up
└── components/
    ├── deflectable.gd       # Component renvoi
    ├── poolable.gd          # Component object pool
    └── timer_lifetime.gd    # Component timer auto-destruction

assets/
├── sprites/
├── audio/
└── fonts/

tests/
├── test_rocket.gd
├── test_deflection.gd
├── test_explosion.gd
└── test_powerups.gd
```

**Structure Decision**: Structure Godot standard avec séparation scenes/scripts/assets. Les autoloads gèrent l'état global et la communication. Les components sont des scripts réutilisables attachables.

## Complexity Tracking

> Aucune violation de constitution détectée. Pas de complexité injustifiée.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| - | - | - |
