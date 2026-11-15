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
		6: [],
		7: ["turn", "light","switch"]
	}
	
	for num in level_nodes.keys():
		if cur_level < num:
			break
		var types = level_nodes[num]
		for type in types:
			if type=="run":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/run").visible=true
			elif type=="always_on":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/always_on").visible=true
			elif type=="jump":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/jump").visible=true
			elif type=="sensor":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/sensor").visible=true
			elif type=="vision":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/vision").visible=true
			elif type=="turn":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/turn").visible = true
			elif type=="switch":
				node_editor.get_node("Panel/ScrollContainer/VBoxContainer/switch").visible = true
	

func _on_goal_reached() -> void:
	done = true
	
func on_spike_hit() -> void:
	done = true
	dead = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if running and not done:
		eval_network()
		run_behavior(true)
		status.text = "Running"
	else:
		run_behavior(false)
		status.text = "Stopped"
		if done:
			if dead:
				status.text = "you died :( try again"
			else:
				status.text = "YOU WON!!!"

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

			# Create one array for each input port.
			child.inputs.clear()
			for i in range(child.get_input_port_count()):
				child.inputs.append([])

			cur_nodes[child.description.text] = child

	# Build graph.
	for edge in edges:
		adjacency[edge.from_node].append(edge)
		indegree[edge.to_node] += 1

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
		if not result:
			result = 0

		current_node.output = result

		# Propagate values to the correct input ports.
		for edge in adjacency[current_name]:
			var target: NetworkNode = nodes[edge.to_node]

			# Store the result in the appropriate input port.
			target.inputs[edge.to_port].append(result)

			indegree[edge.to_node] -= 1

			if indegree[edge.to_node] == 0:
				queue.append(edge.to_node)

func _on_run_button_pressed() -> void:
	running = true

func _on_stop_button_pressed() -> void:
	_reset()

func _reset() -> void:
	running = false
	done = false
	dead = false
	player.reset_player()
	goal.reset_goal()
	
	var falling_block_container = level.get_node("falling_block_container")
	if falling_block_container:
		for child in falling_block_container.get_children():
			child.reset_block()

func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")


func _on_remove_button_pressed():
	for child in graph_edit.get_children():
		if child is GraphNode:
			if child.is_selected():
				child.queue_free()
