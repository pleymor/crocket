# Quickstart: Crocket

**Date**: 2025-12-07
**Feature**: 001-core-gameplay
**Status**: Implemented

## Prérequis

- **Godot Engine 4.3+** - binaire local dans le projet ou installé globalement

## Lancer le jeu (Quick Start)

```bash
# Si Godot est installé localement dans le projet:
./godot --path /home/pleymor/projects/crocket

# Si Godot est installé globalement:
godot --path /home/pleymor/projects/crocket
```

## Contrôles

| Joueur | Déplacement | Tir | Renvoi |
|--------|-------------|-----|--------|
| J1 | Z Q S D | E | A |
| J2 | ↑ ← ↓ → | Ctrl Droit | Shift Droit |

## Installation Godot (si nécessaire)

```bash
# Télécharger Godot 4.3
curl -L "https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip" -o godot.zip
python3 -m zipfile -e godot.zip .
mv Godot_v4.3-stable_linux.x86_64 godot
chmod +x godot
```

## Structure du projet

```
crocket/
├── project.godot          # Configuration Godot + autoloads + inputs
├── scenes/
│   ├── main/
│   │   ├── main_menu.tscn/.gd
│   │   └── game.tscn/.gd
│   ├── player/
│   │   └── player.tscn/.gd
│   ├── rocket/
│   │   ├── rocket.tscn/.gd
│   │   ├── explosion.tscn/.gd
│   │   └── explosion_flame.tscn/.gd
│   ├── arena/
│   │   └── arena.tscn/.gd
│   └── powerups/
│       └── powerup.tscn/.gd
└── scripts/
    ├── autoload/
    │   ├── event_bus.gd
    │   ├── game_state.gd
    │   └── object_pool.gd
    └── resources/
        ├── player_data.gd
        └── powerup_data.gd
```

## Autoloads configurés

| Nom | Chemin |
|-----|--------|
| EventBus | res://scripts/autoload/event_bus.gd |
| GameState | res://scripts/autoload/game_state.gd |
| ObjectPool | res://scripts/autoload/object_pool.gd |
| PlayerData | res://scripts/resources/player_data.gd |
| PowerUpData | res://scripts/resources/powerup_data.gd |

## Gameplay

### Objectif
Éliminer les autres joueurs avec vos roquettes. Le dernier survivant gagne le round.
Premier à 3 rounds gagne la partie.

### Mécaniques
- **Tir**: Les roquettes partent dans la direction du joueur (cooldown 3s)
- **Renvoi**: Appuyer au bon moment renvoie une roquette frontale
- **Explosions**: En croix sur 2 tiles (+ avec power-ups)
- **Timer**: Les roquettes explosent après 5s (même renvoyées)

### Power-ups
- 🔴 **RANGE**: +1 tile d'explosion
- 🟢 **SPEED**: x1.5 vitesse joueur
- 🔵 **COOLDOWN**: -1s de recharge
- 🟡 **SHIELD**: Survit 1 hit
- 🟣 **FAST_ROCKET**: x1.5 vitesse de roquette

## Ressources

- [Documentation Godot 4](https://docs.godotengine.org/en/stable/)
- [CharacterBody2D Guide](https://docs.godotengine.org/en/stable/tutorials/physics/using_character_body_2d.html)
