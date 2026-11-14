extends Button

func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview := Label.new()
	preview.text = text
	set_drag_preview(preview)

	return {
		"type": ENUMS.NODE_TYPE.ALWAYS_ON
	}
