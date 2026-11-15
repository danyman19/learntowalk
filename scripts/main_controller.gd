extends Node2D

var node_editor : Control
var graph_edit : GridEditor

var dead : bool
var running: bool
var done: bool

var cur_nodes: Dictionary[String, NetworkNode]
var player : Player
var status: Label

var level : Node
var goal : Area2D
var spike: Area2D

var cur_level : int

var feedback_values := {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	node_editor = $build_scene/node_editor
	graph_edit = $build_scene/node_editor/graph_edit
	player = $player
	status = $status
	
	cur_level = GameManager.selected_level_id
	var level_path = "res://scenes/levels/level%d.tscn" % GameManager.selected_level_id
	var level_scene = load(level_path)
	level = level_scene.instantiate()
	level.position.y -= 150
	add_child(level)
	
	goal = level.get_node("goal")
	if goal:
		goal.goal_reached.connect(_on_goal_reached)
	
	var spike_container = level.get_node("spike_container")
	if spike_container:
		for child in spike_container.get_children():
			child.spike_hit.connect(on_spike_hit)
	var light_container = level.get_node("light_container")
	if light_container:
		for child in light_container.get_children():
			child.link(player)
	setup_level()
	_reset()

func setup_level() -> void:
	graph_edit.link(player)
	
	var level_nodes: Dictionary[int, Array] = {
		1: ["run", "always_on"],
		2: ["jump"],
		3: ["vision"],
		4: ["sensor"],
		5: [],
		6: ["turn"],
		7: [],
		8: ["light", "switch"]
	}
	
	#print(cur_level)
	if cur_level==6:
		node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer8/").visible = true
	
	for num in level_nodes.keys():
		if cur_level < num:
			break
		var types = level_nodes[num]
		for type in types:
			if type=="always_on":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer/").visible=true
			elif type=="run":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer2/").visible=true
			elif type=="jump":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer3/").visible=true
			elif type=="vision":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer4/").visible=true
			elif type=="sensor":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer5/").visible=true
			elif type=="turn":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer6/").visible = true
			elif type=="light":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer7/").visible = true
			elif type=="switch":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/VBoxContainer8/").visible = true
	

func _on_goal_reached() -> void:
	done = true
	
func on_spike_hit() -> void:
	done = true
	dead = true
	player.die()
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
var was_running:bool
func _process(delta: float) -> void:
	print(get_viewport_rect().size)
	if running and not done:
		eval_network()
		run_behavior(true)
		status.text = "Running"
		graph_edit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		graph_edit.mouse_filter = Control.MOUSE_FILTER_STOP
		run_behavior(false)
		status.text = "Stopped"
		if done:
			if dead:
				status.text = "you died :( try again"
			else:
				status.text = "YOU WON!!!"
				var winscreen = get_node("win_screen")
				winscreen.visible = true
				winscreen.position = Vector2(-20, -6)
	if(was_running and not running):
		player.reset_player()
	was_running=running

func run_behavior(go: bool) -> void:
	var run_node : NetworkNode = cur_nodes.get("run")
	var jump_node : NetworkNode = cur_nodes.get("jump")
	var turn_node : NetworkNode = cur_nodes.get("turn")
	
	if run_node:
		if not go:
			player.run = false
		else:
			player.run = run_node.output==1.0
	if jump_node:
		if not go:
			player.jump = false
		else:
			player.jump = jump_node.output==1.0
	if turn_node:
		if not go:
			player.turn = false
		else:
			player.turn = turn_node.output==1.0

func eval_network() -> void:
	var edges = graph_edit.get_connection_list()
	var nodes := {}
	var adjacency := {}
	var indegree := {}
	cur_nodes = {}
	
	# Collect nodes and initialize dictionaries.
	for child in graph_edit.get_children():
		if child is NetworkNode:
			nodes[child.name] = child
			adjacency[child.name] = []
			indegree[child.name] = 0

			child.inputs.clear()
			for i in range(child.get_input_port_count()):
				child.inputs.append([])

			# Reset feedback detection.
			child.has_feedback = false

			cur_nodes[child.title] = child
	
	# Build graph.
	for edge in edges:
		adjacency[edge.from_node].append(edge)

		# Detect output -> own gate connections.
		if edge.from_node == edge.to_node:
			if edge.from_port == 0 and edge.to_port == 0:
				nodes[edge.from_node].has_feedback = true
		else:
			indegree[edge.to_node] += 1

	# Restore previous feedback values.
	for edge in edges:
		if edge.from_node == edge.to_node:
			if edge.from_port == 0 and edge.to_port == 0:
				var key = str(
					edge.from_node, "_",
					edge.from_port, "_",
					edge.to_port
				)

				var target: NetworkNode = nodes[edge.to_node]
				target.inputs[edge.to_port].append(
					feedback_values.get(key, 0.0)
				)

	# Find starting nodes.
	var queue := []

	for node_name in nodes:
		if indegree[node_name] == 0:
			queue.append(node_name)

	# Execute network.
	var index := 0

	while index < queue.size():
		var current_name = queue[index]
		index += 1

		var current_node: NetworkNode = nodes[current_name]

		var result = current_node.evaluate()
		if result == null:
			result = 0.0
		
		current_node.output = result
		current_node.update_overlay(result)
		#print(result)

		# Propagate values.
		for edge in adjacency[current_name]:
			var target: NetworkNode = nodes[edge.to_node]
			
			if edge.from_node == edge.to_node:
				if edge.from_port == 0 and edge.to_port == 0:
					var key = str(
						edge.from_node, "_",
						edge.from_port, "_",
						edge.to_port
					)

					# Save output for the next execution.
					feedback_values[key] = result
			else:
				target.inputs[edge.to_port].append(result)

				indegree[edge.to_node] -= 1

				if indegree[edge.to_node] == 0:
					queue.append(edge.to_node)

func _on_run_button_pressed() -> void:
	running = true
	was_running = true
	$tutorial.visible = false

func _on_stop_button_pressed() -> void:
	_reset()

func _reset() -> void:
	running = false
	done = false
	dead = false
	player.reset_player()
	goal.reset_goal()
	
	feedback_values.clear()
	for child in graph_edit.get_children():
		if child is NetworkNode:
			child.has_feedback = false
			child.is_held = false
			child.output = 0.0
			child.inputs.clear()
	
	var falling_block_container = level.get_node("falling_block_container")
	if falling_block_container:
		for child in falling_block_container.get_children():
			child.reset_block()

func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")


func _on_remove_button_pressed():
	for child in graph_edit.get_children():
		if child is GraphNode and child.is_selected():
			cur_nodes.erase(child.title)
			child.queue_free()

func _on_load_button_pressed() -> void:
	load_network()
	_reset()


func _on_save_button_pressed() -> void:
	save_network()

#func get_network_save_path() -> String:
	#var save_dir = "user://saved_networks"
#
	#DirAccess.make_dir_recursive_absolute(
		#ProjectSettings.globalize_path(save_dir)
	#)
#
	#return save_dir + "/level_" + str(GameManager.selected_level_id) + ".json"
func get_network_save_path() -> String:
	return "res://assets/solutions/level_" + str(GameManager.selected_level_id) + ".json"
func save_network() -> void:
	var save_data := {
		"nodes": [],
		"connections": [],
		"scroll_offset_x": graph_edit.scroll_offset.x,
		"scroll_offset_y": graph_edit.scroll_offset.y,
		"zoom": graph_edit.zoom
	}

	# Save nodes
	for child in graph_edit.get_children():
		if child is NetworkNode:
			var node_data := {
				"name": str(child.name),
				"scene_path": child.scene_file_path,
				"node_type": child.node_type,
				"title": child.title,
				"position_x": child.position_offset.x,
				"position_y": child.position_offset.y,
				"is_greater": child.is_greater,
				"slider_value": 0.0
			}

			# Save sensor slider settings
			if child.node_type == ENUMS.NODE_TYPE.SENSOR:
				var slider: HSlider = child.get_node("vbox/sensor_slider")
				node_data["slider_value"] = slider.value

			save_data["nodes"].append(node_data)

	# Save connections
	for edge in graph_edit.get_connection_list():
		save_data["connections"].append({
			"from_node": str(edge.from_node),
			"from_port": edge.from_port,
			"to_node": str(edge.to_node),
			"to_port": edge.to_port
		})
	var path = get_network_save_path()
	var file = FileAccess.open(path, FileAccess.WRITE)

	if file == null:
		push_error("Could not save network!")
		return

	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()

	print("Network saved!")
func load_network() -> void:
	#var path = "user://saved_network.json"
	var path = get_network_save_path()

	if not FileAccess.file_exists(path):
		push_error("No saved network found!")
		return

	var file = FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("Could not open network save!")
		return

	var json = JSON.new()
	var error = json.parse(file.get_as_text())
	file.close()

	if error != OK:
		push_error("Invalid network save file!")
		return

	var save_data = json.data

	# Clear existing connections and nodes
	graph_edit.clear_connections()
	cur_nodes.clear()
	feedback_values.clear()
	
	if graph_edit.zoom:
		graph_edit.zoom = float(save_data.get("zoom", 1.0))

	if graph_edit.scroll_offset:
		graph_edit.scroll_offset = Vector2(
			float(save_data.get("scroll_offset_x", 0.0)),
			float(save_data.get("scroll_offset_y", 0.0))
		)

	for child in graph_edit.get_children():
		if child is NetworkNode:
			child.free()

	# Recreate nodes
	for node_data in save_data["nodes"]:
		var scene_path = node_data["scene_path"]

		if scene_path.is_empty():
			scene_path = "res://scenes/network_node.tscn"
		
		var packed_scene = load(scene_path) as PackedScene

		if packed_scene == null:
			push_error("Could not load node scene: " + scene_path)
			continue

		var new_node: NetworkNode = packed_scene.instantiate()

		new_node.name = node_data["name"]

		# Add before init so @onready variables are initialized.
		graph_edit.add_child(new_node)
		
		var is_greater = node_data["is_greater"]
		
		new_node.init(
			0,
			node_data["node_type"],
			node_data["title"],
			player, is_greater
		)

		new_node.position_offset = Vector2(
			node_data["position_x"],
			node_data["position_y"]
		)

		# Restore sensor settings
		#new_node.is_greater = node_data["is_greater"]

		if new_node.node_type == ENUMS.NODE_TYPE.SENSOR:
			var slider = new_node.get_node("vbox/sensor_slider")
			slider.value = node_data["slider_value"]

			#new_node.button_press() if new_node.is_greater else null

		# Rebuild lookup dictionary
		cur_nodes[new_node.title] = new_node

	# Restore connections AFTER all nodes exist
	for connection in save_data["connections"]:
		var error_code = graph_edit.connect_node(
			connection["from_node"],
			connection["from_port"],
			connection["to_node"],
			connection["to_port"]
		)

		if error_code != OK:
			push_warning("Could not restore connection: " + str(connection))

	# Update node count
	graph_edit.node_count = graph_edit.get_child_count()

	print("Network loaded!")


func _on_win_button_pressed():
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")
