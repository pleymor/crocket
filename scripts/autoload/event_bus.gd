extends Node
## EventBus - Global signal hub for game events
## All inter-scene communication goes through here

# Gameplay events
signal rocket_fired(player_id: int, rocket: Node2D)
signal rocket_deflected(player_id: int, rocket: Node2D)
signal rocket_exploded(position: Vector2, range_tiles: int, owner_id: int)

# Player events
signal player_died(player_id: int, killer_id: int)
signal player_spawned(player_id: int, player: Node2D)

# PowerUp events
signal powerup_spawned(powerup: Node2D, position: Vector2)
signal powerup_collected(player_id: int, powerup_type: int)

# Arena events
signal wall_destroyed(tile_pos: Vector2i)

# Game flow events
signal round_started(round_number: int)
signal round_ended(winner_id: int)  # -1 for draw
signal game_ended(winner_id: int)
signal game_reset()
