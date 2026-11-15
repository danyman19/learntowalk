extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	explode()

var time = 0
const fade_speed = 0.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	time += delta
	
	if time >= 2:
		
		var parts = [$head, $body, $leftarm, $rightarm, $rightleg, $leftleg]
	
		for part in parts:
			var s = part.get_node("Sprite2D")
		
			if s.modulate.a > 0.0:
				s.modulate.a -= fade_speed * delta
			else:
				queue_free()
	
	pass
	
	
func explode():
	
	var parts = [$head, $body, $leftarm, $rightarm, $rightleg, $leftleg]
	
	for part in parts:
		var strength = randf_range(15, 30)
		
		strength *= part.get_node("CollisionShape2D").shape.get_rect().size.x
		
		var angle = randf_range(PI / 6.0, 5.0 / 6.0 * PI)
		
		var explode_x = strength * cos(angle)
		var explode_y = -strength * sin(angle)
		
		part.apply_impulse(Vector2(explode_x, explode_y))
		part.apply_torque_impulse(strength * 50 * (float(randi_range(0, 1)) - 0.5))
	
	
	
