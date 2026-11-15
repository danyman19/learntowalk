class_name GridEditor
extends GraphEdit

var network_node_scene = preload("res://scenes/network_node.tscn")
var node_count := 0
var offset: Vector2

var player : Player

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary

func link(p: Player):
	player = p

func _ready() -> void:
	add_theme_color_override("connection_color", Color.GRAY)
	
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	#mouse_filter = Control.MOUSE_FILTER_STOP
	pass	

func _process(delta: float) -> void:
	pass

func create_node(node_type: ENUMS.NODE_TYPE, description: String):
	create_node_at_pos(node_type, description, offset)
	offset += Vector2(20,20)

func create_node_at_pos(node_type: ENUMS.NODE_TYPE, description: String, position: Vector2) -> void:
	var new_node : NetworkNode = network_node_scene.instantiate()
	node_count += 1
	new_node.init(node_count, node_type, description, player)
	
	add_child(new_node)
	new_node.position_offset = (position + scroll_offset) / zoom

func _drop_data(position: Vector2, data: Variant) -> void:
	if not _can_drop_data(position, data):
		return
	var get_description: Dictionary[ENUMS.NODE_TYPE, String] ={
		ENUMS.NODE_TYPE.RUN:"run",
		ENUMS.NODE_TYPE.ALWAYS_ON:"always on",
		ENUMS.NODE_TYPE.VISION:"vision",
		ENUMS.NODE_TYPE.JUMP:"jump",
		ENUMS.NODE_TYPE.SENSOR:"sensor",
		ENUMS.NODE_TYPE.TURN: "turn",
		ENUMS.NODE_TYPE.LIGHT: "light",
		ENUMS.NODE_TYPE.SWITCH: "switch"
	}
	var cur_type = data.get("type")
	var valid = true
	if cur_type == ENUMS.NODE_TYPE.RUN or cur_type == ENUMS.NODE_TYPE.JUMP or cur_type == ENUMS.NODE_TYPE.TURN:
		for child in get_children():
			if child is NetworkNode:
				if child.node_type==cur_type:
					valid=false
	if valid:
		create_node_at_pos(data.get("type"), get_description[data.get("type")], position)


func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	connect_node(from_node, from_port, to_node, to_port)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var hovered = get_viewport().gui_get_hovered_control()
			if hovered is GraphNode:
				hovered.queue_free()
	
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
			
			


func _on_node_selected(node: Node) -> void:
	if node.node_type==ENUMS.NODE_TYPE.SENSOR:
		node.get_node("Control").visible = true


func _on_node_deselected(node: Node) -> void:
	node.get_node("Control").visible = false
