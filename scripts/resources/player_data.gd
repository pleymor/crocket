class_name PlayerData
extends Resource
## PlayerData - Resource holding player configuration

@export var player_id: int = 0
@export var color: Color = Color.WHITE
@export var base_speed: float = 200.0
@export var fire_cooldown: float = 3.0
@export var deflect_window: float = 0.2
@export var deflect_cooldown: float = 0.5

# Default player colors
static var PLAYER_COLORS: Array[Color] = [
	Color.CORNFLOWER_BLUE,  # Player 0
	Color.INDIAN_RED,       # Player 1
	Color.MEDIUM_SEA_GREEN, # Player 2
	Color.GOLD              # Player 3
]

static func get_color_for_player(id: int) -> Color:
	if id >= 0 and id < PLAYER_COLORS.size():
		return PLAYER_COLORS[id]
	return Color.WHITE
