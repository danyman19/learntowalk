extends Area2D

signal goal_reached

@export var inactive_texture: Texture2D
@export var active_texture: Texture2D	

var sprite: Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite = $Sprite2D
	body_entered.connect(_on_body_entered)
	sprite.texture = inactive_texture


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func reset_goal() -> void:
	sprite.texture = inactive_texture

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		goal_reached.emit()
		sprite.texture = active_texture
