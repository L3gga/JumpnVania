extends Node2D
@onready var player : CharacterBody2D = get_node("CharacterBody2D")
@onready var trans : Node2D = get_node("transition")
@onready var enemy : CharacterBody2D = get_node("enemy")
@onready var cam : Camera2D = get_node("Camera2D")
@onready var health : Sprite2D = get_node("CanvasLayer/healthbar")
@onready var water : Area2D = get_node("water")
@onready var score : RichTextLabel = get_node("CanvasLayer/score")
var border
var next : PackedScene = load("res://node_2dc.tscn")
var out = false
var colorRec

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	border = get_viewport_rect().size 
	colorRec = trans.get_node("CanvasLayer/ColorRect")
	colorRec.ap.animation_finished.connect(_on_animation_finished)
	enemy.hit.connect(_take_live)
	water.body_entered.connect(func(catcher): player.sink = true)
	water.body_exited.connect(func(catcherd): player.sink = false)
	EvenBus.collected.connect(_one_up)
	player.lives = int(_get_lives())
	player.score = int(_get_score())
	score.add_text(_get_score())
	print(int(_get_lives()))
	print(int(_get_score()))
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	# locks camera onto player
	cam.global_position.x = player.global_position.x
	if cam.global_position.x < border.x / 2: 
		cam.global_position.x = border.x / 2
		
	# handles quitting and dying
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
	
	# handles water
	
		
	if player.global_position.x < 70.0:
		_my_level_was_completed()
		
	elif player.global_position.y > border.y + 70.0:
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		get_tree().quit()

# implements fade out animaton
func _my_level_was_completed():
	if !out:
		colorRec.ap.play("fade_out")
		await colorRec.ap.animation_finished	
		out = true
	
# loads the NEXT SCENE
func _on_animation_finished(catcher):
	get_tree().change_scene_to_packed(next)	
	
# subtrcts LIVES
func _take_live():
	player.lives -= 1
	
# saves number of lives left in a txt file 
func _save_lives():
	var file = FileAccess.open("res://stat_files/live_sheet.txt",FileAccess.WRITE)
	file.store_string(str(player.lives.to_string))

# saves coin-score in a txt file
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
	
func _one_up():
	player.score += 1
	score.clear()
	score.add_text(_get_score())
