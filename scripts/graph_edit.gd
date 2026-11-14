extends GraphEdit

var network_node_scene = preload("res://scenes/network_node.tscn")
var node_count := 0
var offset: Vector2

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary

func _ready() -> void:
	create_node(ENUMS.NODE_TYPE.RUN, "run")
	create_node(ENUMS.NODE_TYPE.JUMP, "jump")
	create_node(ENUMS.NODE_TYPE.ALWAYS_ON, "always on")
	create_node(ENUMS.NODE_TYPE.SENSOR, "sensor")
	create_node(ENUMS.NODE_TYPE.VISION, "vision")

func _process(delta: float) -> void:
	pass

func create_node(node_type: ENUMS.NODE_TYPE, description: String):
	create_node_at_pos(node_type, description, offset)
	offset += Vector2(20,20)

func create_node_at_pos(node_type: ENUMS.NODE_TYPE, description: String, position: Vector2) -> void:
	var new_node : NetworkNode = network_node_scene.instantiate()
	node_count += 1
	new_node.init(node_count, node_type, description)
	
	add_child(new_node)
	new_node.position_offset = (position + scroll_offset) / zoom

func _drop_data(position: Vector2, data: Variant) -> void:
	if not _can_drop_data(position, data):
		return
	
	create_node_at_pos(data.get("type"), "", position)


func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	connect_node(from_node, from_port, to_node, to_port)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
	
			var connection = get_closest_connection_at_point(
				event.position,
				12.0
			)

			if not connection.is_empty():
				disconnect_node(
					connection.from_node,
					connection.from_port,
					connection.to_node,
					connection.to_port
				)

				accept_event()
