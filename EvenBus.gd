extends Node

signal collected
var player_lives 
var player_score
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _save_player_stats(lives, score):
	player_lives = lives
	player_score = score
	
