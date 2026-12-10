extends Node

signal collected
var player_lives 
var player_score
var player_data
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_data = {
		player_lives: 0,
		player_score: 0
	}
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _save_player_stats(lives, score):
	player_data[player_lives] = lives
	player_data[player_score] = score
	
