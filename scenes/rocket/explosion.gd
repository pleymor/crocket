class_name Explosion
extends Node2D
## Explosion - Manages cross-shaped explosion propagation

const TILE_SIZE := 64
const PROPAGATION_DELAY := 0.05  # Delay between each tile
const FLAME_DURATION := 0.5

var origin: Vector2
var range_tiles: int = 2
var owner_id: int = -1

var _flames: Array[Node2D] = []
var _arena: Node2D = null
var _flame_scene := preload("res://scenes/rocket/explosion_flame.tscn")

signal finished()


func setup(p_origin: Vector2, p_range: int, p_owner_id: int, arena: Node2D) -> void:
	range_tiles = p_range
	owner_id = p_owner_id
	_arena = arena

	# Snap origin to tile grid center
	var tile_pos := Vector2i(p_origin / TILE_SIZE)
	origin = Vector2(tile_pos) * TILE_SIZE + Vector2(TILE_SIZE / 2, TILE_SIZE / 2)
	global_position = origin


func start() -> void:
	# Spawn flame at origin
	_spawn_flame_at(Vector2.ZERO, 0)

	# Propagate in 4 cardinal directions
	for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		_propagate_in_direction(direction)


func _propagate_in_direction(direction: Vector2) -> void:
	for i in range(1, range_tiles + 1):
		var offset := direction * TILE_SIZE * i
		var world_pos := origin + offset
		var tile_pos := Vector2i(world_pos / TILE_SIZE)

		# Check for walls
		if _arena and _arena.has_method("is_indestructible_at"):
			if _arena.is_indestructible_at(tile_pos):
				# Stop propagation at indestructible wall
				break

		# Spawn flame with delay
		var delay := PROPAGATION_DELAY * i
		_spawn_flame_at(offset, delay)

		# Check for destructible walls
		if _arena and _arena.has_method("is_destructible_at"):
			if _arena.is_destructible_at(tile_pos):
				# Destroy wall and stop propagation
				if _arena.has_method("destroy_wall_at"):
					# Delay the destruction to sync with flame
					get_tree().create_timer(delay).timeout.connect(
						func(): _arena.destroy_wall_at(tile_pos)
					)
				break


func _spawn_flame_at(offset: Vector2, delay: float) -> void:
	var flame := _flame_scene.instantiate()
	add_child(flame)
	flame.position = offset  # Local position relative to explosion
	_flames.append(flame)

	# Delayed activation
	if delay > 0:
		flame.visible = false
		get_tree().create_timer(delay).timeout.connect(
			func(): _activate_flame(flame), CONNECT_ONE_SHOT
		)
	else:
		_activate_flame(flame)


func _activate_flame(flame: Node2D) -> void:
	if not is_instance_valid(flame):
		return

	flame.visible = true

	if flame.has_method("activate"):
		flame.call_deferred("activate", owner_id, FLAME_DURATION)

	# Schedule deactivation
	get_tree().create_timer(FLAME_DURATION).timeout.connect(
		func(): _deactivate_flame(flame), CONNECT_ONE_SHOT
	)


func _deactivate_flame(flame: Node2D) -> void:
	if not is_instance_valid(flame):
		return

	flame.visible = false
	if flame.has_method("deactivate"):
		flame.deactivate()
	_flames.erase(flame)

	# Check if explosion is complete
	if _flames.is_empty():
		_cleanup()


func _cleanup() -> void:
	finished.emit()
	queue_free()
