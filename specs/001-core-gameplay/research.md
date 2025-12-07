# Research: Core Gameplay - Crocket

**Date**: 2025-12-07
**Feature**: 001-core-gameplay

## Décisions Techniques

### 1. Mouvement du joueur

**Decision**: CharacterBody2D avec `move_and_slide()`

**Rationale**:
- CharacterBody2D gère nativement les collisions avec les murs
- `move_and_slide()` permet un mouvement fluide sans traverser les obstacles
- Support natif des tiles de collision via TileMap

**Alternatives considérées**:
- RigidBody2D: Trop de physique réaliste, pas adapté au gameplay arcade
- Area2D + code manuel: Réinventer la roue, plus de bugs potentiels

### 2. Système de roquettes

**Decision**: Area2D avec mouvement linéaire + timer

**Rationale**:
- Area2D permet de détecter les collisions sans physique
- Signal `body_entered` pour détecter joueurs et murs
- Timer intégré pour l'explosion automatique (5s)

**Alternatives considérées**:
- RigidBody2D: Physique non désirée, trajectoire imprévisible
- Raycast continu: Plus complexe, moins performant

### 3. Détection du renvoi (deflect)

**Decision**: Zone de détection frontale (Area2D enfant du joueur)

**Rationale**:
- Area2D en arc de ~90° devant le joueur
- Quand roquette entre dans la zone + bouton renvoi pressé = deflect
- Fenêtre de timing via état "deflect_active" de ~200ms

**Implémentation**:
```gdscript
# Sur Player
var can_deflect: bool = false
var deflect_cooldown: float = 0.5

func _input(event):
    if event.is_action_pressed("deflect"):
        start_deflect_window()

func start_deflect_window():
    can_deflect = true
    $DeflectTimer.start(0.2)  # 200ms window

func _on_deflect_area_entered(body):
    if body is Rocket and can_deflect:
        body.deflect(global_position)
```

**Alternatives considérées**:
- Timing basé sur distance: Moins intuitif pour le joueur
- Renvoi automatique: Retire le skill, moins intéressant

### 4. Explosion en croix

**Decision**: Spawn de 4 Area2D linéaires depuis le point d'impact

**Rationale**:
- Chaque branche = Area2D rectangulaire
- Propagation animée (tile par tile) via Tween
- Arrêt à la collision avec mur indestructible
- Destruction des murs destructibles au passage

**Implémentation**:
```gdscript
func explode():
    for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
        spawn_explosion_branch(direction, explosion_range)

func spawn_explosion_branch(dir: Vector2, range: int):
    for i in range(1, range + 1):
        var tile_pos = position + dir * TILE_SIZE * i
        if is_indestructible_wall(tile_pos):
            break
        spawn_flame(tile_pos)
        if is_destructible_wall(tile_pos):
            destroy_wall(tile_pos)
            break  # L'explosion s'arrête après destruction
```

### 5. Object Pooling

**Decision**: Pool pour Rocket et Explosion (flammes)

**Rationale**:
- Évite les allocations en runtime (GC spikes)
- Pool de 20 roquettes et 100 flammes suffisant
- Réutilisation via `reset()` et `activate()`

**Implémentation**:
```gdscript
# Autoload ObjectPool
var rocket_pool: Array[Rocket] = []
const ROCKET_POOL_SIZE = 20

func _ready():
    for i in ROCKET_POOL_SIZE:
        var rocket = preload("res://scenes/rocket/rocket.tscn").instantiate()
        rocket.deactivate()
        rocket_pool.append(rocket)

func get_rocket() -> Rocket:
    for rocket in rocket_pool:
        if not rocket.is_active:
            return rocket
    # Pool exhausted - extend if needed
    return null
```

### 6. Gestion des inputs multi-joueurs

**Decision**: InputMap dynamique par joueur

**Rationale**:
- Godot 4 supporte les device_id pour différencier les manettes
- Clavier: ZQSD (P1), Flèches (P2)
- Manettes: device 0, 1, 2, 3

**Implémentation**:
```gdscript
# player.gd
@export var player_id: int = 0

func _physics_process(delta):
    var input_vec = Vector2.ZERO
    input_vec.x = Input.get_axis("move_left_%d" % player_id, "move_right_%d" % player_id)
    input_vec.y = Input.get_axis("move_up_%d" % player_id, "move_down_%d" % player_id)
    velocity = input_vec.normalized() * speed
    move_and_slide()
```

### 7. Power-ups

**Decision**: Resource-based avec effet appliqué au Player

**Rationale**:
- PowerUpData (Resource) définit type, durée, valeur
- Player stocke les power-ups actifs dans un dictionnaire
- Effets appliqués via modificateurs (speed_multiplier, range_bonus, etc.)

**Types**:
| Type | Effet | Durée |
|------|-------|-------|
| RANGE | +1 tile explosion | Permanent (round) |
| SPEED | x1.5 vitesse joueur | Permanent (round) |
| COOLDOWN | -1s cooldown tir | Permanent (round) |
| SHIELD | Survit 1 hit | Jusqu'à utilisation |
| FAST_ROCKET | x1.5 vitesse roquette | Permanent (round) |

### 8. Génération d'arène

**Decision**: TileMap avec génération procédurale simple

**Rationale**:
- Bordures = murs indestructibles
- Grille interne avec pattern régulier de piliers indestructibles
- Murs destructibles placés aléatoirement (60% des cases libres)
- Spawn points aux 4 coins, zone de sécurité garantie

**Tailles**:
- 2 joueurs: 11x9 tiles
- 3-4 joueurs: 13x11 tiles

## Risques identifiés

| Risque | Mitigation |
|--------|------------|
| Timing du renvoi difficile à calibrer | Paramètre ajustable, tests utilisateurs |
| Performance avec beaucoup d'explosions | Object pooling, limite de roquettes simultanées |
| Collisions manquées à haute vitesse | CCD (Continuous Collision Detection) si nécessaire |

## Dépendances externes

| Dépendance | Version | Usage |
|------------|---------|-------|
| Godot Engine | 4.3+ | Moteur de jeu |
| GUT | 9.x | Tests unitaires |

## Prochaines étapes

- Phase 1: data-model.md (entités détaillées)
- Phase 1: quickstart.md (guide de démarrage)
