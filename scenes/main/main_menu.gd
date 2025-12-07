extends Control
## MainMenu - Game start menu with player count selection

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var player_count_label: Label = $VBoxContainer/PlayerCountContainer/PlayerCountLabel
@onready var start_button: Button = $VBoxContainer/StartButton

var selected_player_count: int = 2


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	_update_player_count_display()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		selected_player_count = maxi(2, selected_player_count - 1)
		_update_player_count_display()
	elif event.is_action_pressed("ui_right"):
		selected_player_count = mini(4, selected_player_count + 1)
		_update_player_count_display()
	elif event.is_action_pressed("ui_accept"):
		_on_start_pressed()


func _update_player_count_display() -> void:
	player_count_label.text = "%d Players" % selected_player_count


func _on_start_pressed() -> void:
	# Store player count and switch to game scene
	var game_scene := preload("res://scenes/main/game.tscn").instantiate()
	game_scene.player_count = selected_player_count

	get_tree().root.add_child(game_scene)
	queue_free()
