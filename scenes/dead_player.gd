extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

var time = 0
const fade_speed = 0.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	
	
	var parts = [$head, $body, $leftarm, $rightarm, $rightleg, $leftleg]
	
	if time <= 0.01:
		for part in parts:
			part.apply_torque_impulse(500)
	
	time += delta
	
	if time >= 2:
			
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
		var strength = randf_range(600, 800)
		
		var angle = randf_range(PI / 6.0, 5.0 / 6.0 * PI)
		
		var explode_x = strength * cos(angle)
		var explode_y = -strength * sin(angle)
		
		part.apply_impulse(Vector2(explode_x, explode_y))


func set_corpse_scale(factor: float) -> void:
	var parts = [$head, $body, $leftarm, $rightarm, $rightleg, $leftleg]

	for part in parts:
		# Scale the position relative to the corpse origin.
		part.position *= factor

		# Scale the sprite.
		var sprite = part.get_node("Sprite2D")
		sprite.position *= factor
		sprite.scale *= factor

		# Scale the collision shape.
		var collision = part.get_node("CollisionShape2D")
		collision.position *= factor

		# Duplicate the resource so we don't modify shared shapes.
		collision.shape = collision.shape.duplicate()
		_scale_shape(collision.shape, factor)


func _scale_shape(shape: Shape2D, factor: float) -> void:
	if shape is RectangleShape2D:
		shape.size *= factor

	elif shape is CircleShape2D:
		shape.radius *= factor

	elif shape is CapsuleShape2D:
		shape.radius *= factor
		shape.height *= factor

	elif shape is SegmentShape2D:
		shape.a *= factor
		shape.b *= factor

	elif shape is ConvexPolygonShape2D:
		var points = shape.points
		for i in range(points.size()):
			points[i] *= factor
		shape.points = points

	else:
		push_warning("Unsupported collision shape: " + str(shape.get_class()))
	
	
