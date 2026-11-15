extends HBoxContainer

const num_levels = 11

func _ready() -> void:
	for i in range(num_levels):
		var button: Button = Button.new()
		button.text = "Level " + str(i + 1)
		button.pressed.connect(_on_level_pressed.bind(i + 1))
		add_child(button)

func _on_level_pressed(level_id: int):
	#print("Clicked level: ", level_id)
	GameManager.selected_level_id = level_id
	get_tree().change_scene_to_file("res://scenes/main.tscn")
