extends CharacterBody2D

@onready var tileM : TileMap = get_node("/root/Node2D/TM") 
@onready var player : AnimatedSprite2D = get_node("AnimatedSprite2D")
@onready var slash : AnimatedSprite2D = get_node("AnimatedSprite2D2")
@onready var timer : Timer = get_node("dash_timer")
@onready var cooldown : Timer = get_node("cooldown_timer")
@onready var punch_timer : Timer = get_node("punch_timer")

signal testSig # just for signal-testing
signal out_of_bounds
signal dash_cooldown

const SPEED = 400.0
const JUMP_VELOCITY = -500.0
const FALL_FACTOR_SLOW = 0.1 # scales gravity down
const DASH_SPEED = 400.0 # is added to horizontal velocity when dash = true
var fall_factor_fast = 1.25 # scales gravity up
var vert # "detects" upward/vertical movement
var dir # takes either 1 or -1 to determine direction outside of _process scope
var dash = false
var cool = false
var punching = false
var border
var sink = false
var score = 0
var lives = 5

func _ready() -> void:
	# DASH TIMER
	timer.timeout.connect(_on_timer_timeout)
	timer.set_one_shot(true)
	
	# DASH COOLDOWN
	cooldown.timeout.connect(func(): cool = false)
	cooldown.set_one_shot(true)
	
	# PUNCH TIMER
	var slash_lam = func() -> void:
							punching = false
							slash.visible = false
	punch_timer.timeout.connect(slash_lam)
	punch_timer.set_one_shot(true)
	border = get_viewport_rect().size

func _physics_process(delta: float) -> void:
	_bound_check()
	print(sink)
	# ADD THE GRAVITY.
	if not is_on_floor() and !dash: # collision-check????
		velocity += (get_gravity() * fall_factor_fast) * delta
	if not is_on_floor() and dash:
		velocity += (get_gravity() * FALL_FACTOR_SLOW) * delta
	if sink:
		velocity.y *= 0.65
		
		
	
	# HANDLE JUMP.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		player.play("jump_up")
		testSig.emit()
	if velocity.y < 0 and !vert:
		player.play("fall")
	
	# HANDLE SLASH
	if Input.is_action_just_pressed("ui_punch") and !punching:
		player.play("slash")
		slash.play("default")
		punching = true
		slash.visible = true
		punch_timer.start()
		
		
		
	# HANDLE WALK AND DASH
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction and !dash:
		velocity.x = direction * SPEED
		_dir_check()
		if Input.is_action_just_pressed("ui_dash") and velocity.x != 0 and !dash:
			print("dash was just pressed")
			_on_dash(direction)
			print(velocity.x)		
			#await timer.timeout
	elif direction and dash and !cool:
		_dir_check()
		player.play("exp_jump")
		velocity.x = direction * (SPEED + DASH_SPEED)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if !vert and !punching:
			player.play("idle")
		else: 
			player.play("slash")
			slash.play("default")
			
	# HANDLE CLIMBING
	var dir_vertical = Input.get_axis("ui_up", "ui_down")
	if dir_vertical != 0:
		vert = true
		for child in tileM.get_children():
			if child.has_method("overlaps_body") and child.overlaps_body(self):
				velocity.y = dir_vertical * (SPEED * 0.75)
				global_position.x = child.global_position.x
				if player.animation != "climb":
					player.play("climb")	
					#velocity -= get_gravity() * delta
	else:
		vert = false		
		
	# HANDLES SWIMMING
	if(Input.is_action_pressed("ui_up") and sink):
		velocity.y = dir_vertical * (SPEED * 0.65)
	
	# MOVEMENT-METHOD
	move_and_slide()
	
# DISABLES dash "state"
func _on_timer_timeout():
	dash = false
	cool = true
	cooldown.start()
	
		
# STARTS the dash_timer and sets dash "state" (via bool)
func _on_dash(direct_2):
	player.play("exp_jump")
	timer.start()
	dash = true	
	
# CHECKS movement-direction and flips animatedSprite accordingly	
func _dir_check():
	# WALKING ANIMATION RIGHT
	if velocity.x > 0 and velocity.y != JUMP_VELOCITY:
		player.flip_h = false
		player.play("walking")
		slash.flip_h = false
		if slash.position.x < 0:
			slash.position.x *= -1
			
			
	# WALKING ANIMATION LEFT	
	if velocity.x < 0 and velocity.y != JUMP_VELOCITY:
		player.flip_h = true
		player.play("walking")
		slash.flip_h = true
		if slash.position.x > 0:
			slash.position.x *= -1 
# CHECKS wether the player is within the borders of the scene
func _bound_check():
	if global_position.x > border.x + 30.0:
		out_of_bounds.emit()
		


	
