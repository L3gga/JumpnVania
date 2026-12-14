extends CharacterBody2D

@onready var enemy : AnimatedSprite2D = get_node("AnimatedSprite2D")
@onready var hitbox : Area2D = get_node("coll_checker")

signal edge
signal hit
const SPEED = 150.0
var direction
var space_state
var ray = Vector2(0, 100)
var norm

func _ready() -> void:
	direction = -1.0
	enemy.flip_h = true
	edge.connect(_turn)
	norm = RayCast2D.new()
	norm.target_position.y = 20
	norm.position.x += -15
	self.add_child(norm)
	hitbox.body_entered.connect(_on_hit)
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	edge_check()
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	enemy.play("move")
	if velocity.x == 0.0 and enemy.flip_h:
		enemy.flip_h = false
		direction = 1.0
		_translate_ray()
		
	elif velocity.x == 0.0 and !enemy.flip_h:
		enemy.flip_h = true
		direction = -1.0
		_translate_ray()
	velocity.x = direction * SPEED
	move_and_slide()
	
	
# CHECKS for edges 
func edge_check(): # implement it with RayCastQuery instead of RayCast2D!!!
	if norm.is_colliding() == false:
		edge.emit()
# TURNS AROUND ENEMY upon edge-emition
func _turn():
	if !enemy.flip_h:
		enemy.flip_h = true
	else:
		enemy.flip_h = false
	direction *= -1.0
	_translate_ray()

func _on_hit(catcher):
	hit.emit()
	
func _translate_ray():
	norm.position.x *= -1.0
