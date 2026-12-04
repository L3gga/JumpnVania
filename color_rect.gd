extends ColorRect
@onready var ap = get_node("/root/Node2D/transition/CanvasLayer/AP")
#@export var ap = AnimationPlayer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# func called externally to start the fade_out animation
#func transit():
	#print("we got here #1")
	#ap.play("fade_out")
	#print("we got here #2")
	#await ap.animation_finished
	#print("we got here #3")
