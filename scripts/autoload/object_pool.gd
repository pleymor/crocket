extends Node
## ObjectPool - Manages reusable game objects to avoid runtime allocations

const ROCKET_POOL_SIZE := 20
const FLAME_POOL_SIZE := 100
const POWERUP_POOL_SIZE := 20

var _rocket_pool: Array[Node2D] = []
var _flame_pool: Array[Node2D] = []
var _powerup_pool: Array[Node2D] = []

var _rocket_scene: PackedScene
var _flame_scene: PackedScene
var _powerup_scene: PackedScene

var _rockets_container: Node2D
var _flames_container: Node2D
var _powerups_container: Node2D


func initialize(rockets_parent: Node2D, flames_parent: Node2D, powerups_parent: Node2D) -> void:
	_rockets_container = rockets_parent
	_flames_container = flames_parent
	_powerups_container = powerups_parent

	# Load scenes
	_rocket_scene = preload("res://scenes/rocket/rocket.tscn")
	_flame_scene = preload("res://scenes/rocket/explosion_flame.tscn")
	_powerup_scene = preload("res://scenes/powerups/powerup.tscn")

	# Pre-instantiate pools
	_init_pool(_rocket_pool, _rocket_scene, ROCKET_POOL_SIZE, _rockets_container)
	_init_pool(_flame_pool, _flame_scene, FLAME_POOL_SIZE, _flames_container)
	_init_pool(_powerup_pool, _powerup_scene, POWERUP_POOL_SIZE, _powerups_container)


func _init_pool(pool: Array, scene: PackedScene, size: int, parent: Node2D) -> void:
	for i in size:
		var instance := scene.instantiate() as Node2D
		instance.visible = false
		instance.set_process(false)
		instance.set_physics_process(false)
		if instance.has_method("deactivate"):
			instance.deactivate()
		parent.add_child(instance)
		pool.append(instance)


func get_rocket() -> Node2D:
	return _get_from_pool(_rocket_pool, _rocket_scene, _rockets_container)


func get_flame() -> Node2D:
	return _get_from_pool(_flame_pool, _flame_scene, _flames_container)


func get_powerup() -> Node2D:
	return _get_from_pool(_powerup_pool, _powerup_scene, _powerups_container)


func _get_from_pool(pool: Array, scene: PackedScene, parent: Node2D) -> Node2D:
	# Find inactive instance
	for instance in pool:
		if not instance.visible:
			return instance

	# Pool exhausted - create new instance (with warning)
	push_warning("ObjectPool: Pool exhausted, creating new instance")
	var instance := scene.instantiate() as Node2D
	instance.visible = false
	parent.add_child(instance)
	pool.append(instance)
	return instance


func return_rocket(rocket: Node2D) -> void:
	_return_to_pool(rocket)


func return_flame(flame: Node2D) -> void:
	_return_to_pool(flame)


func return_powerup(powerup: Node2D) -> void:
	_return_to_pool(powerup)


func _return_to_pool(instance: Node2D) -> void:
	instance.visible = false
	instance.set_process(false)
	instance.set_physics_process(false)
	if instance.has_method("deactivate"):
		instance.deactivate()


func clear_all() -> void:
	for rocket in _rocket_pool:
		_return_to_pool(rocket)
	for flame in _flame_pool:
		_return_to_pool(flame)
	for powerup in _powerup_pool:
		_return_to_pool(powerup)
