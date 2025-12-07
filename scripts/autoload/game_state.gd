extends Node
## GameState - Manages game flow, rounds, and scores

enum State {
	MENU,
	PLAYING,
	ROUND_END,
	GAME_END
}

# Configuration
@export var rounds_to_win: int = 3

# Current state
var current_state: State = State.MENU
var player_count: int = 2
var current_round: int = 0
var scores: Dictionary = {}  # player_id -> score
var alive_players: Array[int] = []

# Signals
signal state_changed(new_state: State)

func _ready() -> void:
	EventBus.player_died.connect(_on_player_died)
	EventBus.game_reset.connect(_on_game_reset)


func start_game(num_players: int) -> void:
	player_count = clampi(num_players, 2, 4)
	current_round = 0
	scores.clear()
	for i in player_count:
		scores[i] = 0
	_start_new_round()


func _start_new_round() -> void:
	current_round += 1
	alive_players.clear()
	for i in player_count:
		alive_players.append(i)
	_change_state(State.PLAYING)
	EventBus.round_started.emit(current_round)


func _on_player_died(player_id: int, _killer_id: int) -> void:
	if player_id in alive_players:
		alive_players.erase(player_id)

	# Check for round end
	if alive_players.size() <= 1:
		_end_round()


func _end_round() -> void:
	var winner_id: int = -1  # -1 = draw

	if alive_players.size() == 1:
		winner_id = alive_players[0]
		scores[winner_id] += 1

	_change_state(State.ROUND_END)
	EventBus.round_ended.emit(winner_id)

	# Check for game end
	for player_id in scores:
		if scores[player_id] >= rounds_to_win:
			_end_game(player_id)
			return


func _end_game(winner_id: int) -> void:
	_change_state(State.GAME_END)
	EventBus.game_ended.emit(winner_id)


func _change_state(new_state: State) -> void:
	current_state = new_state
	state_changed.emit(new_state)


func _on_game_reset() -> void:
	current_state = State.MENU
	current_round = 0
	scores.clear()
	alive_players.clear()


func is_player_alive(player_id: int) -> bool:
	return player_id in alive_players


func get_winner_score() -> int:
	var max_score := 0
	for score in scores.values():
		max_score = maxi(max_score, score)
	return max_score
