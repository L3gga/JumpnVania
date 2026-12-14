extends Node2D

@onready var player : CharacterBody2D = get_node("CharacterBody2D")
@onready var trans : Node2D = get_node("transition")
@onready var enemy : CharacterBody2D = get_node("enemy")
@onready var health : Sprite2D = get_node("CanvasLayer/healthbar")
@onready var score : RichTextLabel = get_node("CanvasLayer/HBoxContainer/score")
@onready var coin : Area2D = get_node("Coin")
var next : PackedScene = load("res://dark_forest.tscn")
var colorRec
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	colorRec = trans.get_node("CanvasLayer/ColorRect")
	colorRec.ap.animation_finished.connect(_on_animation_finished)
	player.testSig.connect(func(): print("SIGNAL RECEIVED"))
	player.out_of_bounds.connect(func(): _my_level_was_completed())
	enemy.hit.connect(_take_live)
	EvenBus.collected.connect(_update_score)
	score.add_text(_get_score())
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# handles QUITTING the game
	if Input.is_action_pressed("ui_exit") or player.lives == 0:
		_my_level_was_completed()
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		get_tree().quit()
	
	# handles healthbar
	if player.lives == 1:
		health.texture = load("res://new_healthbar/newHealth_15.png")
	elif player.lives == 2:
		health.texture = load("res://new_healthbar/newHealth_25.png")
	elif player.lives == 3:
		health.texture = load("res://new_healthbar/newHealth_35.png")
	elif player.lives == 4:
		health.texture = load("res://new_healthbar/newHealth_45.png")
		
	# handles coin collection


func _my_level_was_completed():
	colorRec.ap.play("fade_out")
	await colorRec.ap.animation_finished
			
func _on_animation_finished(catcher):
	_save_lives()
	_save_score()
	get_tree().change_scene_to_packed(next)
	
func _take_live():
	player.lives -= 1

func _update_score():
		player.score += 1
		score.clear()
		score.add_text(_get_score()) ##STILL GETS DATA FROM TXT
	
func _save_lives():
	var file = FileAccess.open("res://stat_files/live_sheet.txt",FileAccess.WRITE)
	file.store_string(str(player.lives))
	
func _save_score():
	var file = FileAccess.open("res://stat_files/score_sheet.txt",FileAccess.WRITE)
	file.store_string(str(player.score))
	
#reads lives file
func _get_lives():
	var file = FileAccess.open("res://stat_files/live_sheet.txt",FileAccess.READ)
	var cont = file.get_as_text()
	return cont
# reads coind_score file
func _get_score():
	var file = FileAccess.open("res://stat_files/score_sheet.txt",FileAccess.READ)
	var cont = file.get_as_text()
	return cont
