extends TextureButton

@export var type: ENUMS.NODE_TYPE
func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview := Label.new()
	set_drag_preview(preview)

	return{
		"type": type
	}
	
