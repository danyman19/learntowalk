extends CharacterBody2D
class_name Player

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var run : bool
var jump : bool
var turn : bool
var touching: bool
var moving_dir: float
var real_dir: float
var last_turn: bool
var ray : RayCast2D
var turn_requested: bool = false

var dead: bool = false
@onready var sprite = $Sprite2D

@export var dead_scene: PackedScene
var corpse

@onready var sprite = $Sprite2D


func _ready():
	ray = $RayCast2D
	moving_dir = 1.0
	real_dir = 1.0

func get_vision():
	if ray.is_colliding():
		var collision_point = ray.get_collision_point()
		var distance = global_position.distance_to(collision_point)
		#var zeroed = distance-29.26953125
		var zeroed = distance-21.0748291015625
		
		var max = 300.0
		var proximity = 1.0 - clamp(zeroed/max, 0.0, 1.0)
		var rounded = ceil(proximity*100.0)/100.0
		if(rounded>=0.98):
			return 1.0
		return rounded
	return 0.0

func get_light():
	if touching:
		return 1.0
	else:
		return 0.0

func _process(delta: float) -> void:
	#print(get_vision())
	pass


func reset_player() -> void:
	if corpse:
		corpse.queue_free()

	dead = false
	visible = true
	var level = GameManager.selected_level_id
	turn_requested = false
	moving_dir = 1.0
	real_dir = 1.0
	reset_raycast()
	
	if level==3:
		position = Vector2(54,500)
	elif level==10:
		position = Vector2(54, 200)
	else:
		position = Vector2(54, 100)
	
	$CollisionShape2D.set_deferred("disabled", false)

		
	
	velocity.x = 0
	velocity.y = 0

func reset_raycast() -> void:
	if real_dir == 1.0:
		ray.target_position.x = abs(ray.target_position.x)
		sprite.flip_h=false
	elif real_dir == -1.0:
		ray.target_position.x = -abs(ray.target_position.x)
		sprite.flip_h=true

func _physics_process(delta: float) -> void:
	
	if dead:
		return
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if turn and not turn_requested:
		moving_dir *= -1.0
		turn_requested = true
	if not turn:
		turn_requested = false	
	
	# Handle jump.
	if is_on_floor():
		if real_dir != moving_dir:
			real_dir = moving_dir
			reset_raycast()
		
		if Input.is_key_pressed(KEY_UP):
			velocity.y = JUMP_VELOCITY
		elif jump:
			velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		
	#elif is_on_floor():
	elif run:
		velocity.x = real_dir * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	move_and_slide()
	
func die():
	if dead:
		return

	dead = true
	visible = false

	# Disable the player's collision shape.
	$CollisionShape2D.set_deferred("disabled", true)

	var old_pos = position
	#global_position.x = -500

	
	corpse = dead_scene.instantiate()

	# Apply scaling BEFORE adding the corpse to the scene tree.
	corpse.set_corpse_scale(0.5)
	corpse.position = old_pos
	
	get_parent().add_child(corpse)

	corpse.explode()
	
	var level = GameManager.selected_level_id
	if level==3:
		position = Vector2(54,500)
	elif level==10:
		position = Vector2(54, 200)
	else:
		position = Vector2(54, 100)
	
	

	
