extends Node2D


func _ready() -> void:
	print("READY")

func _process(_delta: float) -> void:
	print("PROCESS")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		print("Keyboard input detected")

	if event is InputEventMouseButton and event.pressed:
		print("Mouse input detected")
