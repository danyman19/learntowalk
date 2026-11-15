extends Node2D

const num_levels = 11

func _ready() -> void:
	for i in range(num_levels):
		var button = get_children()[i]
		
		if i>=5 and i<=7:
			button.pressed.connect(_on_level_pressed.bind(i + 2))
		elif i==8:
			button.pressed.connect(_on_level_pressed.bind(6))
		else:
			button.pressed.connect(_on_level_pressed.bind(i + 1))
		
func _on_level_pressed(level_id: int):
	#print("Clicked level: ", level_id)
	GameManager.selected_level_id = level_id
	get_tree().change_scene_to_file("res://scenes/main.tscn")
