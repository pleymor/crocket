class_name Rocket
extends Area2D
## Rocket - Projectile that explodes on impact or after timeout

# Configuration
var owner_id: int = -1
var last_deflector_id: int = -1
var direction: Vector2 = Vector2.RIGHT
var base_speed: float = 300.0
var speed_multiplier: float = 1.0
var explosion_range: int = 2

# Timer
var lifetime: float = 5.0
var time_alive: float = 0.0

# State
var is_active: bool = false

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var lifetime_timer: Timer = $LifetimeTimer

# Signals
signal exploded(pos: Vector2, range_tiles: int)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	lifetime_timer.timeout.connect(_on_lifetime_timeout)

	# Load rocket sprite or create placeholder
	var rocket_path := "res://assets/sprites/rockets/rocket.png"
	if ResourceLoader.exists(rocket_path):
		sprite.texture = load(rocket_path)
	elif sprite.texture == null:
		var img := Image.create(16, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		sprite.texture = ImageTexture.create_from_image(img)


func _physics_process(delta: float) -> void:
	if not is_active:
		return

	# Move in direction
	position += direction * base_speed * speed_multiplier * delta

	# Track time alive
	time_alive += delta


func setup(
	p_owner_id: int,
	spawn_position: Vector2,
	p_direction: Vector2,
	p_speed_multiplier: float = 1.0,
	p_explosion_range: int = 2
) -> void:
	owner_id = p_owner_id
	last_deflector_id = p_owner_id
	global_position = spawn_position
	direction = p_direction.normalized()
	speed_multiplier = p_speed_multiplier
	explosion_range = p_explosion_range
	time_alive = 0.0

	# Update visual rotation
	rotation = direction.angle()

	# Activate
	activate()

	# Start lifetime timer
	lifetime_timer.wait_time = lifetime
	lifetime_timer.start()


func activate() -> void:
	is_active = true
	visible = true
	set_physics_process(true)
	collision_shape.set_deferred("disabled", false)


func deactivate() -> void:
	is_active = false
	visible = false
	set_physics_process(false)
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	if lifetime_timer:
		lifetime_timer.stop()


func deflect(deflector_id: int) -> void:
	# Reverse direction
	direction = -direction
	rotation = direction.angle()

	# Update ownership
	last_deflector_id = deflector_id

	# Speed up slightly on deflect
	speed_multiplier *= 1.1

	# Note: Timer does NOT reset on deflect


func explode() -> void:
	if not is_active:
		return

	var explode_position := global_position
	var explode_range := explosion_range
	var explode_owner := last_deflector_id

	# Deactivate first
	deactivate()

	# Return to pool
	ObjectPool.return_rocket(self)

	# Emit signals
	exploded.emit(explode_position, explode_range)
	EventBus.rocket_exploded.emit(explode_position, explode_range, explode_owner)


func get_owner_id() -> int:
	return last_deflector_id


func _on_body_entered(body: Node2D) -> void:
	if not is_active:
		return

	# Hit a wall (StaticBody2D)
	if body is StaticBody2D:
		explode()
		return

	# Hit a player
	if body is Player:
		var player := body as Player
		# Don't hit the owner immediately after firing
		if player.player_id == owner_id and time_alive < 0.1:
			return

		player.die_by(last_deflector_id)
		explode()


func _on_area_entered(area: Area2D) -> void:
	# Rockets don't collide with each other (pass through)
	pass


func _on_lifetime_timeout() -> void:
	explode()
