# Quickstart: Crocket

**Date**: 2025-12-07
**Feature**: 001-core-gameplay

## Prérequis

- **Godot Engine 4.3+** ([télécharger](https://godotengine.org/download))
- **GUT 9.x** (Godot Unit Testing) - via AssetLib ou [GitHub](https://github.com/bitwes/Gut)

## Installation

### 1. Créer le projet Godot

```bash
# Créer le dossier du projet
mkdir crocket
cd crocket

# Initialiser avec Godot (via CLI ou ouvrir Godot et créer nouveau projet)
```

### 2. Structure initiale

Créer la structure de dossiers :

```bash
mkdir -p scenes/{main,player,rocket,arena,powerups,ui}
mkdir -p scripts/{autoload,resources,components}
mkdir -p assets/{sprites,audio,fonts}
mkdir -p tests
```

### 3. Configurer project.godot

Ajouter les autoloads dans `Project > Project Settings > Globals` :

| Nom | Chemin |
|-----|--------|
| EventBus | res://scripts/autoload/event_bus.gd |
| GameState | res://scripts/autoload/game_state.gd |
| ObjectPool | res://scripts/autoload/object_pool.gd |

### 4. Configurer les inputs

Dans `Project > Project Settings > Input Map`, ajouter :

**Joueur 1 (Clavier ZQSD)**:
- `move_up_0`: Z
- `move_down_0`: S
- `move_left_0`: Q
- `move_right_0`: D
- `fire_0`: E
- `deflect_0`: A

**Joueur 2 (Clavier Flèches)**:
- `move_up_1`: Up
- `move_down_1`: Down
- `move_left_1`: Left
- `move_right_1`: Right
- `fire_1`: Right Ctrl
- `deflect_1`: Right Shift

**Manettes (par device_id)**:
- `move_*_N`: Left Stick
- `fire_N`: Button A / Cross
- `deflect_N`: Button B / Circle

### 5. Installer GUT

1. Ouvrir AssetLib dans Godot
2. Chercher "GUT"
3. Installer dans `addons/gut/`
4. Activer le plugin : `Project > Project Settings > Plugins > GUT`

## Premier lancement

### Créer les autoloads de base

**scripts/autoload/event_bus.gd**:
```gdscript
extends Node

signal rocket_fired(player_id: int, rocket: Rocket)
signal rocket_deflected(player_id: int, rocket: Rocket)
signal player_died(player_id: int, killer_id: int)
signal round_started(round_number: int)
signal round_ended(winner_id: int)
```

**scripts/autoload/game_state.gd**:
```gdscript
extends Node

enum State { MENU, PLAYING, ROUND_END, GAME_END }

var current_state: State = State.MENU
var player_count: int = 2
var scores: Dictionary = {}

signal state_changed(new_state: State)
```

### Créer une scène de test minimale

**scenes/main/game.tscn**:
1. Node2D (root) nommé "Game"
2. Ajouter TileMap enfant pour l'arène
3. Ajouter Node2D "Players" pour contenir les joueurs
4. Ajouter Node2D "Rockets" pour contenir les roquettes

## Lancer les tests

```bash
# Via ligne de commande
godot --headless -s addons/gut/gut_cmdln.gd

# Ou via l'éditeur
# Ouvrir GUT panel (bas de l'éditeur) > Run All
```

## Workflow de développement

1. **Créer la scène** dans `scenes/`
2. **Créer le script** dans `scripts/` (ou inline si simple)
3. **Écrire les tests** dans `tests/`
4. **Tester en isolation** via GUT
5. **Intégrer** dans la scène principale

## Ordre d'implémentation recommandé

1. **EventBus & GameState** - Infrastructure
2. **Arena & TileMap** - Environnement de base
3. **Player mouvement** - Déplacement sans collision
4. **Player collision** - Collision avec murs
5. **Rocket tir** - Tir simple sans explosion
6. **Rocket collision** - Explosion à l'impact
7. **Explosion croix** - Propagation des flammes
8. **Deflect** - Mécanique de renvoi
9. **PowerUps** - Bonus et effets
10. **Game loop** - Rounds et victoire

## Ressources utiles

- [Documentation Godot 4](https://docs.godotengine.org/en/stable/)
- [GUT Documentation](https://gut.readthedocs.io/)
- [CharacterBody2D Guide](https://docs.godotengine.org/en/stable/tutorials/physics/using_character_body_2d.html)
- [TileMap Tutorial](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilemaps.html)
