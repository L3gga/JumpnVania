extends Node2D
@onready var player : CharacterBody2D = get_node("CharacterBody2D")
@onready var trans : Node2D = get_node("transition")
@onready var enemy : CharacterBody2D = get_node("enemy")
@onready var cam : Camera2D = get_node("Camera2D")
@onready var health : Sprite2D = get_node("CanvasLayer/healthbar")
@onready var water : Area2D = get_node("water")
@onready var global = load("res://global.gd").new()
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
	print(global.player_lives)
	print(global.player_score)
	#player.lives = global.player_lives
	#player.score = global.player_score
	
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

func _my_level_was_completed():
	if !out:
		colorRec.ap.play("fade_out")
		await colorRec.ap.animation_finished	
		out = true
	
func _on_animation_finished(catcher):
	get_tree().change_scene_to_packed(next)	
	
func _take_live():
	player.lives -= 1
