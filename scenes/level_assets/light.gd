extends Area2D

var player : Player

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func link(p : Player):
	player = p

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player.touching = true

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player.touching = false
