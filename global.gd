extends Node
var player_lives = 0
var player_score = 0

# Called when the node enters the scene tree for the first time.


func pass_lives_score(lives, score):
	player_lives = lives
	player_score = score
func get_lives_score(lives, score):
	lives = player_lives
	score = player_score
