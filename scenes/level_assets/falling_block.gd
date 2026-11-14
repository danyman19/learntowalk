extends StaticBody2D

var destroy_delay:float = 2.5
var timer:float = 0.0
var player_detected: bool = false
var disabled: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$detection_area.body_entered.connect(_on_body_entered)
	$detection_area.body_exited.connect(_on_body_exited)
	
	reset_block()

func _physics_process(delta: float) -> void:
	if player_detected:
		timer += delta

		if timer >= destroy_delay:
			disable_block()

func disable_block() -> void:
	disabled = true
	player_detected = false
	timer = 0.0

	$collision_shape.set_deferred("disabled", true)
	$detection_area.set_deferred("monitoring", false)
	visible = false

func reset_block() -> void:
	disabled = false
	player_detected = false
	timer = 0.0

	$collision_shape.set_deferred("disabled", false)
	$detection_area.set_deferred("monitoring", true)
	visible = true

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player_detected = true

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_detected = false
		timer = 0.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
