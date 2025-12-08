class_name Player
extends CharacterBody2D
## Player - Main player controller with movement, firing, and deflection

# Configuration
@export var player_id: int = 0

# Movement
var base_speed: float = 200.0
var speed_multiplier: float = 1.0
var facing_direction: Vector2 = Vector2.RIGHT

# Combat
var can_fire: bool = true
var base_fire_cooldown: float = 3.0
var cooldown_reduction: float = 0.0
var rocket_speed_bonus: float = 1.0
var explosion_range_bonus: int = 0

# Deflection
var can_deflect: bool = false
var deflect_window: float = 0.2
var deflect_cooldown: float = 0.5
var is_deflect_ready: bool = true

# Defense
var has_shield: bool = false

# State
var is_alive: bool = true

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var fire_cooldown_timer: Timer = $FireCooldownTimer
@onready var deflect_window_timer: Timer = $DeflectWindowTimer
@onready var deflect_cooldown_timer: Timer = $DeflectCooldownTimer
@onready var deflect_zone: Area2D = $DeflectZone

# Signals
signal fired(rocket: Node2D)
signal deflected(rocket: Node2D)
signal died()


func _ready() -> void:
	# Load player sprite from spritesheet
	var sheet_path := "res://assets/sprites/players/characters_sheet.png"
	if ResourceLoader.exists(sheet_path):
		var sheet: Texture2D = load(sheet_path)
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		# Each character is 32x32, sheet is 12 columns x 21 rows
		# Select different characters for each player
		# Characters at rows: 0 (knight), 3 (mage), 6 (archer), 9 (rogue)
		var char_rows: Array[int] = [0, 3, 6, 9]
		var row: int = char_rows[player_id % 4]
		atlas.region = Rect2(0, row * 32, 32, 32)
		sprite.texture = atlas
		sprite.scale = Vector2(1.5, 1.5)  # Scale up for better visibility
	else:
		# Fallback: create colored placeholder
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		var color := PlayerData.get_color_for_player(player_id)
		# Draw a simple character shape
		for x in range(32):
			for y in range(32):
				var cx := x - 16
				var cy := y - 16
				# Head (circle at top)
				if cy < -4 and cx * cx + (cy + 10) * (cy + 10) < 36:
					img.set_pixel(x, y, color)
				# Body (rectangle)
				elif cy >= -4 and cy < 8 and abs(cx) < 6:
					img.set_pixel(x, y, color)
				# Legs
				elif cy >= 8 and cy < 16 and (abs(cx - 3) < 3 or abs(cx + 3) < 3):
					img.set_pixel(x, y, color)
				else:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
		sprite.texture = ImageTexture.create_from_image(img)
		sprite.scale = Vector2(1.5, 1.5)

	# Setup timers
	fire_cooldown_timer.wait_time = base_fire_cooldown
	fire_cooldown_timer.one_shot = true
	fire_cooldown_timer.timeout.connect(_on_fire_cooldown_timeout)

	deflect_window_timer.wait_time = deflect_window
	deflect_window_timer.one_shot = true
	deflect_window_timer.timeout.connect(_on_deflect_window_timeout)

	deflect_cooldown_timer.wait_time = deflect_cooldown
	deflect_cooldown_timer.one_shot = true
	deflect_cooldown_timer.timeout.connect(_on_deflect_cooldown_timeout)

	# Connect deflect zone
	deflect_zone.area_entered.connect(_on_deflect_zone_area_entered)

	# Register with EventBus
	EventBus.player_spawned.emit(player_id, self)


func _physics_process(_delta: float) -> void:
	if not is_alive:
		return

	_handle_movement()
	_handle_actions()


func _handle_movement() -> void:
	var input_vec := Vector2.ZERO

	# Get input based on player_id
	var left_action := "move_left_%d" % player_id
	var right_action := "move_right_%d" % player_id
	var up_action := "move_up_%d" % player_id
	var down_action := "move_down_%d" % player_id

	input_vec.x = Input.get_axis(left_action, right_action)
	input_vec.y = Input.get_axis(up_action, down_action)

	# Update facing direction if moving
	if input_vec.length() > 0.1:
		# Snap to cardinal direction
		if absf(input_vec.x) > absf(input_vec.y):
			facing_direction = Vector2.RIGHT if input_vec.x > 0 else Vector2.LEFT
		else:
			facing_direction = Vector2.DOWN if input_vec.y > 0 else Vector2.UP

		# Update deflect zone rotation
		_update_deflect_zone_rotation()

	# Apply movement
	velocity = input_vec.normalized() * base_speed * speed_multiplier
	move_and_slide()


func _handle_actions() -> void:
	var fire_action := "fire_%d" % player_id
	var deflect_action := "deflect_%d" % player_id

	# Fire rocket
	if Input.is_action_just_pressed(fire_action) and can_fire:
		_fire_rocket()

	# Start deflect window
	if Input.is_action_just_pressed(deflect_action) and is_deflect_ready:
		_start_deflect()


func _fire_rocket() -> void:
	can_fire = false
	fire_cooldown_timer.wait_time = maxf(0.5, base_fire_cooldown - cooldown_reduction)
	fire_cooldown_timer.start()

	# Get rocket from pool
	var rocket := ObjectPool.get_rocket()
	if rocket == null:
		push_warning("Player %d: No rocket available in pool" % player_id)
		return

	# Configure rocket
	rocket.setup(
		player_id,
		global_position + facing_direction * 32,
		facing_direction,
		rocket_speed_bonus,
		2 + explosion_range_bonus
	)

	fired.emit(rocket)
	EventBus.rocket_fired.emit(player_id, rocket)


func _start_deflect() -> void:
	is_deflect_ready = false
	can_deflect = true
	deflect_window_timer.start()
	deflect_cooldown_timer.start()

	# Visual feedback could be added here


func _update_deflect_zone_rotation() -> void:
	# Rotate deflect zone to face the same direction as player
	deflect_zone.rotation = facing_direction.angle()


func _on_deflect_zone_area_entered(area: Area2D) -> void:
	if not can_deflect:
		return

	# Check if it's a rocket
	if area.has_method("deflect"):
		var rocket := area as Node2D
		# Check if rocket is coming towards us (not our own freshly fired rocket)
		if rocket.has_method("get_owner_id") and rocket.get_owner_id() != player_id:
			rocket.deflect(player_id)
			can_deflect = false
			deflected.emit(rocket)
			EventBus.rocket_deflected.emit(player_id, rocket)


func _on_fire_cooldown_timeout() -> void:
	can_fire = true


func _on_deflect_window_timeout() -> void:
	can_deflect = false


func _on_deflect_cooldown_timeout() -> void:
	is_deflect_ready = true


func take_damage() -> void:
	if has_shield:
		has_shield = false
		# Visual feedback for shield break
		return

	die()


func die() -> void:
	if not is_alive:
		return

	is_alive = false
	visible = false
	if collision_shape:
		collision_shape.set_deferred("disabled", true)

	died.emit()
	EventBus.player_died.emit(player_id, -1)  # -1 = unknown killer


func die_by(killer_id: int) -> void:
	if not is_alive:
		return

	is_alive = false
	visible = false
	if collision_shape:
		collision_shape.set_deferred("disabled", true)

	died.emit()
	EventBus.player_died.emit(player_id, killer_id)


func reset(spawn_position: Vector2) -> void:
	# Reset state
	is_alive = true
	visible = true
	if collision_shape:
		collision_shape.set_deferred("disabled", false)

	# Reset position
	global_position = spawn_position
	facing_direction = Vector2.RIGHT
	_update_deflect_zone_rotation()

	# Reset combat
	can_fire = true
	can_deflect = false
	is_deflect_ready = true

	# Reset power-ups (except persistent ones that are kept per-round)
	speed_multiplier = 1.0
	cooldown_reduction = 0.0
	rocket_speed_bonus = 1.0
	explosion_range_bonus = 0
	has_shield = false


func apply_powerup(powerup_type: int) -> void:
	match powerup_type:
		PowerUpData.Type.RANGE:
			explosion_range_bonus += 1
		PowerUpData.Type.SPEED:
			speed_multiplier = 1.5
		PowerUpData.Type.COOLDOWN:
			cooldown_reduction = 1.0
		PowerUpData.Type.SHIELD:
			has_shield = true
		PowerUpData.Type.FAST_ROCKET:
			rocket_speed_bonus = 1.5

	EventBus.powerup_collected.emit(player_id, powerup_type)
