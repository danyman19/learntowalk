extends CharacterBody2D
class_name Player

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var run : bool
var jump : bool
var turn : bool
var touching: bool
var moving_dir: float
var last_turn: bool
var ray : RayCast2D

func _ready():
	ray = $RayCast2D
	moving_dir = 1.0

func get_vision():
	if ray.is_colliding():
		var collision_point = ray.get_collision_point()
		var distance = global_position.distance_to(collision_point)
		var zeroed = distance-29.26953125
		
		var proximity = 1.0 - clamp(zeroed/500.0, 0.0, 1.0)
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
	var level = GameManager.selected_level_id
	if level==3:
		position = Vector2(54,500)
	elif level==10:
		position = Vector2(54, 200)
	else:
		position = Vector2(54, 100)
	

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if is_on_floor():
		
		if Input.is_key_pressed(KEY_UP):
			velocity.y = JUMP_VELOCITY
		elif jump:
			velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	elif run:
		if turn and not last_turn:
			moving_dir = moving_dir * -1.0
			ray.target_position *= -1
			ray.force_raycast_update()
		last_turn = turn
		velocity.x = moving_dir * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	

	move_and_slide()
