extends TextureButton

@export var type: ENUMS.NODE_TYPE
func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview := TextureRect.new()
	preview.texture=texture_normal
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.custom_minimum_size=Vector2(50, 50)
	preview.size=Vector2(50, 50)
	set_drag_preview(preview)

	return{
		"type": type
	}
	
