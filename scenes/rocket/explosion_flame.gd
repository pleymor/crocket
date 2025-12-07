class_name ExplosionFlame
extends Area2D
## ExplosionFlame - Single tile of explosion that damages players

var owner_id: int = -1
var duration: float = 0.5
var is_active: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)

	# Create placeholder texture
	if sprite.texture == null:
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		sprite.texture = ImageTexture.create_from_image(img)


func activate(p_owner_id: int, p_duration: float) -> void:
	owner_id = p_owner_id
	duration = p_duration
	is_active = true
	visible = true
	call_deferred("set_physics_process", true)
	collision_shape.set_deferred("disabled", false)

	# Visual effect
	modulate = Color(1, 0.6, 0, 1)  # Orange flame color


func deactivate() -> void:
	is_active = false
	visible = false
	call_deferred("set_physics_process", false)
	if collision_shape:
		collision_shape.set_deferred("disabled", true)


func _on_body_entered(body: Node2D) -> void:
	if not is_active:
		return

	# Damage players
	if body is Player:
		var player := body as Player
		player.die_by(owner_id)
