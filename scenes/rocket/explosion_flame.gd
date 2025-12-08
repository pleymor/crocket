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

	# Create flame texture - radial gradient
	if sprite.texture == null:
		var size := 32
		var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
		var center := Vector2(size / 2, size / 2)

		for x in range(size):
			for y in range(size):
				var dist := Vector2(x, y).distance_to(center)
				var norm_dist := dist / (size / 2)

				if norm_dist < 1.0:
					# Gradient from yellow center to orange/red edge
					var alpha := 1.0 - norm_dist * 0.5
					var r := 1.0
					var g := 0.8 - norm_dist * 0.5
					var b := 0.2 - norm_dist * 0.2
					img.set_pixel(x, y, Color(r, maxf(0, g), maxf(0, b), alpha))
				else:
					img.set_pixel(x, y, Color(0, 0, 0, 0))

		sprite.texture = ImageTexture.create_from_image(img)


func activate(p_owner_id: int, p_duration: float) -> void:
	owner_id = p_owner_id
	duration = p_duration
	is_active = true
	visible = true
	call_deferred("set_physics_process", true)
	collision_shape.set_deferred("disabled", false)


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
