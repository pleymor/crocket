class_name PowerUpData
extends Resource
## PowerUpData - Resource defining power-up types and effects

enum Type {
	RANGE,       # +1 tile explosion
	SPEED,       # x1.5 player speed
	COOLDOWN,    # -1s fire cooldown
	SHIELD,      # Survive 1 hit
	FAST_ROCKET  # x1.5 rocket speed
}

@export var type: Type = Type.RANGE
@export var color: Color = Color.WHITE

# Spawn probabilities (must sum to 100)
static var SPAWN_WEIGHTS: Dictionary = {
	Type.RANGE: 25,
	Type.SPEED: 20,
	Type.COOLDOWN: 20,
	Type.SHIELD: 15,
	Type.FAST_ROCKET: 20
}

# Colors for each type
static var TYPE_COLORS: Dictionary = {
	Type.RANGE: Color.ORANGE,
	Type.SPEED: Color.CYAN,
	Type.COOLDOWN: Color.YELLOW,
	Type.SHIELD: Color.MEDIUM_PURPLE,
	Type.FAST_ROCKET: Color.RED
}

static func get_random_type() -> Type:
	var total_weight := 0
	for weight in SPAWN_WEIGHTS.values():
		total_weight += weight

	var roll := randi() % total_weight
	var cumulative := 0

	for powerup_type in SPAWN_WEIGHTS:
		cumulative += SPAWN_WEIGHTS[powerup_type]
		if roll < cumulative:
			return powerup_type

	return Type.RANGE  # Fallback


static func get_color_for_type(powerup_type: Type) -> Color:
	return TYPE_COLORS.get(powerup_type, Color.WHITE)
