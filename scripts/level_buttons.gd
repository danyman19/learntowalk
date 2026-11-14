extends HBoxContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(get_children().size()):
		var button: Button = get_children()[i]
		button.pressed.connect(_on_level_pressed.bind(i+1))


func _on_level_pressed(level_id: int):
	GameManager.selected_level_id = level_id
	get_tree().change_scene_to_file("res://scenes/main.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
