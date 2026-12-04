extends Node2D

@onready var player : CharacterBody2D = get_node("CharacterBody2D")
@onready var trans : Node2D = get_node("transition")
@onready var enemy : CharacterBody2D = get_node("enemy")
@onready var health : Sprite2D = get_node("healthbar")
var next : PackedScene = load("res://dark_forest.tscn")
var colorRec
var lives = 5
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	colorRec = trans.get_node("CanvasLayer/ColorRect")
	colorRec.ap.animation_finished.connect(_on_animation_finished)
	player.testSig.connect(func(): print("SIGNAL RECEIVED"))
	player.out_of_bounds.connect(func(): _my_level_was_completed())
	enemy.hit.connect(_take_live)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# handles QUITTING the game
	if Input.is_action_pressed("ui_exit") or lives == 0:
		_my_level_was_completed()
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		get_tree().quit()
	
	# handles healthbar
	if lives == 1:
		health.texture = load("res://new_healthbar/newHealth_15.png")
	elif lives == 2:
		health.texture = load("res://new_healthbar/newHealth_25.png")
	elif lives == 3:
		health.texture = load("res://new_healthbar/newHealth_35.png")
	elif lives == 4:
		health.texture = load("res://new_healthbar/newHealth_45.png")

func _my_level_was_completed():
	colorRec.ap.play("fade_out")
	await colorRec.ap.animation_finished
			
func _on_animation_finished(catcher):
	get_tree().change_scene_to_packed(next)
	
func _take_live():
	lives -= 1
	
