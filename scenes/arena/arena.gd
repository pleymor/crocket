class_name Arena
extends Node2D
## Arena - Manages the game arena with procedural wall generation

const TILE_SIZE := 64

enum TileType {
	FLOOR = 0,
	WALL_INDESTRUCTIBLE = 1,
	WALL_DESTRUCTIBLE = 2
}

# Configuration
@export var arena_size: Vector2i = Vector2i(13, 11)
@export var destructible_fill_ratio: float = 0.6
@export var powerup_spawn_chance: float = 0.3

# References
@onready var tilemap: TileMapLayer = $TileMapLayer
@onready var walls_container: Node2D = $Walls

var spawn_points: Array[Vector2] = []
var _destructible_positions: Array[Vector2i] = []

signal wall_destroyed(tile_pos: Vector2i)
signal arena_ready()

# Visual grid data
var _grid: Dictionary = {}  # Vector2i -> TileType
var _wall_bodies: Dictionary = {}  # Vector2i -> StaticBody2D

# Tile textures
var _floor_texture: Texture2D
var _wall_indestructible_texture: Texture2D
var _wall_destructible_texture: Texture2D


func _ready() -> void:
	EventBus.wall_destroyed.connect(_on_wall_destroyed)
	_load_textures()


func _load_textures() -> void:
	# Try to load tile textures from assets
	var floor_path := "res://assets/sprites/tiles/floor.png"
	var wall_ind_path := "res://assets/sprites/tiles/wall_indestructible.png"
	var wall_dest_path := "res://assets/sprites/tiles/wall_destructible.png"

	if ResourceLoader.exists(floor_path):
		_floor_texture = load(floor_path)
	if ResourceLoader.exists(wall_ind_path):
		_wall_indestructible_texture = load(wall_ind_path)
	if ResourceLoader.exists(wall_dest_path):
		_wall_destructible_texture = load(wall_dest_path)


func _draw() -> void:
	# Draw all tiles
	for pos in _grid:
		var tile_type: TileType = _grid[pos]
		var draw_pos := Vector2(pos) * TILE_SIZE
		var rect := Rect2(draw_pos, Vector2(TILE_SIZE, TILE_SIZE))

		match tile_type:
			TileType.FLOOR:
				if _floor_texture:
					draw_texture(_floor_texture, draw_pos)
				else:
					draw_rect(rect, Color(0.15, 0.15, 0.2))
			TileType.WALL_INDESTRUCTIBLE:
				if _wall_indestructible_texture:
					draw_texture(_wall_indestructible_texture, draw_pos)
				else:
					draw_rect(rect, Color(0.3, 0.3, 0.35))
					draw_rect(rect.grow(-2), Color(0.4, 0.4, 0.45))
			TileType.WALL_DESTRUCTIBLE:
				if _wall_destructible_texture:
					draw_texture(_wall_destructible_texture, draw_pos)
				else:
					draw_rect(rect, Color(0.5, 0.3, 0.2))
					draw_rect(rect.grow(-2), Color(0.6, 0.4, 0.25))


func generate(player_count: int) -> void:
	# Adjust size based on player count
	if player_count <= 2:
		arena_size = Vector2i(11, 9)
	else:
		arena_size = Vector2i(13, 11)

	_clear_arena()
	_generate_borders()
	_generate_pillars()
	_generate_destructible_walls()
	_setup_spawn_points(player_count)
	queue_redraw()

	arena_ready.emit()


func _clear_arena() -> void:
	if tilemap:
		tilemap.clear()
	_destructible_positions.clear()
	spawn_points.clear()
	_grid.clear()

	# Clear existing wall bodies
	for body in _wall_bodies.values():
		body.queue_free()
	_wall_bodies.clear()

	# Fill with floor
	for x in range(arena_size.x):
		for y in range(arena_size.y):
			_grid[Vector2i(x, y)] = TileType.FLOOR

	queue_redraw()


func _generate_borders() -> void:
	# Top and bottom walls
	for x in range(arena_size.x):
		_set_indestructible(Vector2i(x, 0))
		_set_indestructible(Vector2i(x, arena_size.y - 1))

	# Left and right walls
	for y in range(arena_size.y):
		_set_indestructible(Vector2i(0, y))
		_set_indestructible(Vector2i(arena_size.x - 1, y))


func _generate_pillars() -> void:
	# Create grid pattern of indestructible pillars (every 2 tiles)
	for x in range(2, arena_size.x - 2, 2):
		for y in range(2, arena_size.y - 2, 2):
			_set_indestructible(Vector2i(x, y))


func _generate_destructible_walls() -> void:
	# Get all valid positions (not borders, pillars, or spawn zones)
	var valid_positions: Array[Vector2i] = []

	for x in range(1, arena_size.x - 1):
		for y in range(1, arena_size.y - 1):
			var pos := Vector2i(x, y)

			# Skip pillars
			if x % 2 == 0 and y % 2 == 0:
				continue

			# Skip spawn zones (corners + 2 adjacent tiles)
			if _is_spawn_zone(pos):
				continue

			valid_positions.append(pos)

	# Randomly fill with destructible walls
	valid_positions.shuffle()
	var walls_to_place := int(valid_positions.size() * destructible_fill_ratio)

	for i in range(walls_to_place):
		_set_destructible(valid_positions[i])


func _is_spawn_zone(pos: Vector2i) -> bool:
	# Define spawn zones at corners (3x3 area)
	var corners: Array[Vector2i] = [
		Vector2i(1, 1),  # Top-left
		Vector2i(arena_size.x - 2, 1),  # Top-right
		Vector2i(1, arena_size.y - 2),  # Bottom-left
		Vector2i(arena_size.x - 2, arena_size.y - 2)  # Bottom-right
	]

	for corner: Vector2i in corners:
		if abs(pos.x - corner.x) <= 1 and abs(pos.y - corner.y) <= 1:
			return true

	return false


func _setup_spawn_points(player_count: int) -> void:
	var corner_positions: Array[Vector2i] = [
		Vector2i(1, 1),
		Vector2i(arena_size.x - 2, 1),
		Vector2i(1, arena_size.y - 2),
		Vector2i(arena_size.x - 2, arena_size.y - 2)
	]

	for i in range(player_count):
		var tile_pos: Vector2i = corner_positions[i % 4]
		var world_pos := tile_to_world(tile_pos)
		spawn_points.append(world_pos)


func _set_indestructible(pos: Vector2i) -> void:
	_grid[pos] = TileType.WALL_INDESTRUCTIBLE
	_create_wall_body(pos)


func _set_destructible(pos: Vector2i) -> void:
	_grid[pos] = TileType.WALL_DESTRUCTIBLE
	_destructible_positions.append(pos)
	_create_wall_body(pos)


func _create_wall_body(pos: Vector2i) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(pos) * TILE_SIZE + Vector2(TILE_SIZE / 2, TILE_SIZE / 2)
	body.collision_layer = 2  # Walls layer
	body.collision_mask = 0

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(TILE_SIZE, TILE_SIZE)
	shape.shape = rect
	body.add_child(shape)

	add_child(body)
	_wall_bodies[pos] = body


func is_indestructible_at(tile_pos: Vector2i) -> bool:
	return _grid.get(tile_pos, TileType.FLOOR) == TileType.WALL_INDESTRUCTIBLE


func is_destructible_at(tile_pos: Vector2i) -> bool:
	return tile_pos in _destructible_positions


func destroy_wall_at(tile_pos: Vector2i) -> void:
	if tile_pos not in _destructible_positions:
		return

	_destructible_positions.erase(tile_pos)
	_grid[tile_pos] = TileType.FLOOR

	# Remove collision body
	if tile_pos in _wall_bodies:
		_wall_bodies[tile_pos].queue_free()
		_wall_bodies.erase(tile_pos)

	queue_redraw()
	wall_destroyed.emit(tile_pos)

	# Chance to spawn powerup
	if randf() < powerup_spawn_chance:
		_spawn_powerup(tile_pos)


func _spawn_powerup(tile_pos: Vector2i) -> void:
	var powerup := ObjectPool.get_powerup()
	if powerup == null:
		return

	var world_pos := tile_to_world(tile_pos)
	powerup.global_position = world_pos

	var powerup_type := PowerUpData.get_random_type()
	if powerup.has_method("setup"):
		powerup.setup(powerup_type)

	EventBus.powerup_spawned.emit(powerup, world_pos)


func _on_wall_destroyed(tile_pos: Vector2i) -> void:
	# Already handled in destroy_wall_at
	pass


func tile_to_world(tile_pos: Vector2i) -> Vector2:
	return Vector2(tile_pos) * TILE_SIZE + Vector2(TILE_SIZE / 2, TILE_SIZE / 2)


func world_to_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(world_pos / TILE_SIZE)


func get_spawn_point(player_id: int) -> Vector2:
	if player_id < spawn_points.size():
		return spawn_points[player_id]
	return Vector2.ZERO


func get_center() -> Vector2:
	return Vector2(arena_size) * TILE_SIZE / 2
