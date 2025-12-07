# Data Model: Core Gameplay - Crocket

**Date**: 2025-12-07
**Feature**: 001-core-gameplay
**Status**: Implemented

## Entités

### Player (IMPLEMENTED)

```gdscript
class_name Player extends CharacterBody2D

# Identité
@export var player_id: int = 0

# Mouvement
var base_speed: float = 200.0
var speed_multiplier: float = 1.0
var facing_direction: Vector2 = Vector2.RIGHT

# Combat
var can_fire: bool = true
var fire_cooldown: float = 3.0
var cooldown_reduction: float = 0.0
var rocket_speed_multiplier: float = 1.0
var explosion_range: int = 2

# Défense
var is_deflecting: bool = false
var can_deflect: bool = true
const DEFLECT_WINDOW: float = 0.2
const DEFLECT_COOLDOWN: float = 0.5
var has_shield: bool = false

# État
var is_alive: bool = true

# Children
@onready var deflect_zone: Area2D = $DeflectZone
@onready var fire_cooldown_timer: Timer = $FireCooldownTimer
@onready var deflect_timer: Timer = $DeflectTimer
@onready var deflect_cooldown_timer: Timer = $DeflectCooldownTimer
```

**Validation**:
- `player_id` in range [0, 3]
- `speed_multiplier` > 0
- `explosion_range_bonus` >= 0

**États**:
```
[ALIVE] --hit_by_explosion--> [DEAD]
[ALIVE] --hit_by_rocket--> [DEAD] (si pas de shield)
[ALIVE] --shield_hit--> [ALIVE] (shield consommé)
```

---

### Rocket

```gdscript
class_name Rocket extends Area2D

# Propriétaire
var owner_id: int = -1
var last_deflector_id: int = -1

# Mouvement
var direction: Vector2 = Vector2.RIGHT
var base_speed: float = 300.0
var speed_multiplier: float = 1.0

# Timer
var lifetime: float = 5.0
var time_alive: float = 0.0

# État
var is_active: bool = false
var explosion_range: int = 2

# Signals
signal exploded(position: Vector2, range: int)
signal deflected_by(player_id: int)
```

**Validation**:
- `direction` must be normalized
- `lifetime` > 0
- `explosion_range` >= 1

**États**:
```
[POOLED] --spawn--> [FLYING]
[FLYING] --hit_wall--> [EXPLODING]
[FLYING] --hit_player--> [EXPLODING]
[FLYING] --timeout--> [EXPLODING]
[FLYING] --deflected--> [FLYING] (direction inversée)
[EXPLODING] --animation_done--> [POOLED]
```

---

### Explosion

```gdscript
class_name Explosion extends Node2D

# Origine
var origin: Vector2
var range: int = 2
var owner_id: int = -1

# Timing
var propagation_delay: float = 0.05  # délai entre chaque tile
var flame_duration: float = 0.5

# État
var flames: Array[ExplosionFlame] = []

# Signals
signal flame_hit_player(player_id: int)
signal flame_destroyed_wall(tile_pos: Vector2i)
signal finished()
```

---

### ExplosionFlame

```gdscript
class_name ExplosionFlame extends Area2D

var tile_position: Vector2i
var is_active: bool = false
var duration: float = 0.5

# Signals
signal hit_body(body: Node2D)
```

---

### Arena

```gdscript
class_name Arena extends Node2D

# Configuration
@export var size: Vector2i = Vector2i(13, 11)
@export var tile_size: int = 64

# Références
var tilemap: TileMap
var spawn_points: Array[Vector2] = []
var destructible_walls: Array[Vector2i] = []

# Signals
signal wall_destroyed(tile_pos: Vector2i, powerup: PowerUp)
signal arena_ready()
```

**Tailles selon joueurs**:
| Joueurs | Taille | Spawn Points |
|---------|--------|--------------|
| 2 | 11x9 | Coins opposés (TL, BR) |
| 3 | 13x11 | 3 coins (TL, TR, BL) |
| 4 | 13x11 | 4 coins |

---

### PowerUp

```gdscript
class_name PowerUp extends Area2D

enum Type {
    RANGE,       # +1 tile explosion
    SPEED,       # x1.5 vitesse joueur
    COOLDOWN,    # -1s cooldown tir
    SHIELD,      # Survit 1 hit
    FAST_ROCKET  # x1.5 vitesse roquette
}

@export var type: Type
var is_active: bool = true

# Signals
signal collected(by_player_id: int)
```

**Probabilités de drop**:
| Type | Probabilité |
|------|-------------|
| RANGE | 25% |
| SPEED | 20% |
| COOLDOWN | 20% |
| SHIELD | 15% |
| FAST_ROCKET | 20% |

**Probabilité qu'un mur contienne un power-up**: 30%

---

### GameState (Autoload)

```gdscript
extends Node

enum State {
    MENU,
    PLAYING,
    ROUND_END,
    GAME_END
}

# Configuration
var player_count: int = 2
var rounds_to_win: int = 3

# État courant
var current_state: State = State.MENU
var current_round: int = 0
var scores: Dictionary = {}  # player_id -> score
var alive_players: Array[int] = []

# Signals
signal state_changed(new_state: State)
signal round_started(round_number: int)
signal round_ended(winner_id: int)  # -1 si nul
signal game_ended(winner_id: int)
signal player_eliminated(player_id: int)
```

---

### EventBus (Autoload) - IMPLEMENTED

```gdscript
extends Node

# Gameplay events
signal rocket_fired(player_id: int, rocket: Node2D)
signal rocket_deflected(player_id: int, rocket: Node2D)
signal rocket_exploded(position: Vector2, range_tiles: int, owner_id: int)  # owner_id ajouté!
signal player_died(player_id: int, killer_id: int)
signal player_spawned(player_id: int, player: Node2D)
signal powerup_spawned(powerup: Node2D, position: Vector2)
signal powerup_collected(player_id: int, powerup_type: int)
signal wall_destroyed(tile_pos: Vector2i)

# Game flow events
signal round_started(round_number: int)
signal round_ended(winner_id: int)  # -1 for draw
signal game_ended(winner_id: int)
signal game_reset()
```

**Note**: `rocket_exploded` inclut `owner_id` pour attribuer correctement les kills via explosion.

---

## Relations

```
GameState (1) ----manages----> (*) Player
Player (1) ----fires----> (*) Rocket
Rocket (1) ----creates----> (1) Explosion
Explosion (1) ----spawns----> (*) ExplosionFlame
Arena (1) ----contains----> (*) DestructibleWall
DestructibleWall (1) ----may_drop----> (0..1) PowerUp
Player (1) ----collects----> (*) PowerUp
```

## Collision Layers

| Layer | Bit | Contenu |
|-------|-----|---------|
| 1 | Players | CharacterBody2D joueurs |
| 2 | Walls | Murs (destructibles et indestructibles) |
| 3 | Rockets | Area2D roquettes |
| 4 | Explosions | Area2D flammes |
| 5 | PowerUps | Area2D power-ups |
| 6 | DeflectZone | Area2D zone de renvoi |

**Masks**:
- Player: collide avec Walls, Rockets, Explosions, PowerUps
- Rocket: collide avec Walls, Players
- Explosion: collide avec Players, Walls (destructibles)
- DeflectZone: collide avec Rockets
