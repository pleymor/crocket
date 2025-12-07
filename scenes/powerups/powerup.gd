class_name PowerUp
extends Area2D
## PowerUp - Collectible that grants player bonuses

var powerup_type: int = PowerUpData.Type.RANGE
var is_active: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

signal collected(by_player_id: int)


func _ready() -> void:
	body_entered.connect(_on_body_entered)

	# Create placeholder texture
	if sprite.texture == null:
		var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		sprite.texture = ImageTexture.create_from_image(img)


func setup(p_type: int) -> void:
	powerup_type = p_type
	is_active = true
	visible = true
	collision_shape.set_deferred("disabled", false)

	# Set color based on type
	var color := PowerUpData.get_color_for_type(powerup_type)
	sprite.modulate = color


func deactivate() -> void:
	is_active = false
	visible = false
	if collision_shape:
		collision_shape.set_deferred("disabled", true)


func _on_body_entered(body: Node2D) -> void:
	if not is_active:
		return

	if body is Player:
		var player := body as Player
		player.apply_powerup(powerup_type)
		collected.emit(player.player_id)

		# Return to pool
		deactivate()
		ObjectPool.return_powerup(self)
