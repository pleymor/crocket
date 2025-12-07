extends Node2D
## Game - Main game controller that orchestrates gameplay

const EXPLOSION_SCENE := preload("res://scenes/rocket/explosion.gd")

@export var player_count: int = 2

# References
@onready var arena: Arena = $Arena
@onready var players_container: Node2D = $Players
@onready var rockets_container: Node2D = $Rockets
@onready var flames_container: Node2D = $Flames
@onready var powerups_container: Node2D = $PowerUps
@onready var explosions_container: Node2D = $Explosions
@onready var ui_layer: CanvasLayer = $UILayer
@onready var round_label: Label = $UILayer/RoundLabel
@onready var message_label: Label = $UILayer/MessageLabel

var _players: Array[Player] = []
var _player_scene := preload("res://scenes/player/player.tscn")


func _ready() -> void:
	# Initialize object pool
	ObjectPool.initialize(rockets_container, flames_container, powerups_container)

	# Connect signals
	EventBus.round_started.connect(_on_round_started)
	EventBus.round_ended.connect(_on_round_ended)
	EventBus.game_ended.connect(_on_game_ended)
	EventBus.rocket_exploded.connect(_on_rocket_exploded)
	EventBus.powerup_collected.connect(_on_powerup_collected)

	# Start game
	_start_game()


func _start_game() -> void:
	# Create players
	_create_players()

	# Generate arena
	arena.generate(player_count)

	# Start first round
	GameState.start_game(player_count)


func _create_players() -> void:
	for i in range(player_count):
		var player := _player_scene.instantiate() as Player
		player.player_id = i
		players_container.add_child(player)
		_players.append(player)


func _spawn_players() -> void:
	for i in range(_players.size()):
		var player := _players[i]
		var spawn_pos := arena.get_spawn_point(i)
		player.reset(spawn_pos)


func _on_round_started(round_number: int) -> void:
	# Clear existing objects
	ObjectPool.clear_all()
	_clear_explosions()

	# Spawn players at their positions
	_spawn_players()

	# Update UI
	round_label.text = "Round %d" % round_number
	message_label.text = ""

	# Center camera on arena
	_center_view()


func _on_round_ended(winner_id: int) -> void:
	if winner_id >= 0:
		var color := PlayerData.get_color_for_player(winner_id)
		message_label.text = "Player %d wins!" % (winner_id + 1)
		message_label.modulate = color
	else:
		message_label.text = "Draw!"
		message_label.modulate = Color.WHITE

	# Show scores
	_update_score_display()

	# Wait then start next round
	await get_tree().create_timer(2.0).timeout

	if GameState.current_state != GameState.State.GAME_END:
		GameState._start_new_round()


func _on_game_ended(winner_id: int) -> void:
	var color := PlayerData.get_color_for_player(winner_id)
	message_label.text = "Player %d wins the game!" % (winner_id + 1)
	message_label.modulate = color

	# Wait then return to menu or restart
	await get_tree().create_timer(3.0).timeout
	_restart_game()


func _on_rocket_exploded(position: Vector2, range_tiles: int, p_owner_id: int) -> void:
	# Defer spawning to avoid physics callback issues
	call_deferred("_spawn_explosion", position, range_tiles, p_owner_id)


func _on_powerup_collected(player_id: int, powerup_type: int) -> void:
	var player_color := PlayerData.get_color_for_player(player_id)
	var powerup_name := ""
	var powerup_effect := ""

	match powerup_type:
		PowerUpData.Type.RANGE:
			powerup_name = "PORTEE"
			powerup_effect = "+1 tile explosion"
		PowerUpData.Type.SPEED:
			powerup_name = "VITESSE"
			powerup_effect = "x1.5 vitesse"
		PowerUpData.Type.COOLDOWN:
			powerup_name = "COOLDOWN"
			powerup_effect = "-1s recharge"
		PowerUpData.Type.SHIELD:
			powerup_name = "BOUCLIER"
			powerup_effect = "survit 1 hit"
		PowerUpData.Type.FAST_ROCKET:
			powerup_name = "ROQUETTE+"
			powerup_effect = "x1.5 vitesse tir"

	message_label.text = "P%d: %s (%s)" % [player_id + 1, powerup_name, powerup_effect]
	message_label.modulate = player_color

	# Clear message after 2 seconds
	get_tree().create_timer(2.0).timeout.connect(func():
		if message_label.text.begins_with("P%d" % (player_id + 1)):
			message_label.text = ""
	)


func _spawn_explosion(position: Vector2, range_tiles: int, p_owner_id: int = -1) -> void:
	var explosion_scene := preload("res://scenes/rocket/explosion.tscn")
	var explosion := explosion_scene.instantiate()
	explosions_container.add_child(explosion)
	explosion.setup(position, range_tiles, p_owner_id, arena)
	explosion.start()


func _clear_explosions() -> void:
	for child in explosions_container.get_children():
		child.queue_free()


func _center_view() -> void:
	# Center the view on the arena
	var center := arena.get_center()
	# Could move camera here if using Camera2D


func _update_score_display() -> void:
	var score_text := ""
	for i in range(player_count):
		var score: int = GameState.scores.get(i, 0)
		score_text += "P%d: %d  " % [i + 1, score]
	# Could update a score label here


func _restart_game() -> void:
	EventBus.game_reset.emit()
	_start_game()


func _input(event: InputEvent) -> void:
	# Debug: Press R to restart
	if event.is_action_pressed("ui_home"):
		_restart_game()

	# Debug: Press Escape to quit
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
