extends Node2D

var node_editor : Control
var graph_edit : GridEditor
var running: bool
var done: bool
var cur_nodes: Dictionary[String, NetworkNode]
var player : Player
var status: Label

var level : Node
var goal : Area2D
var spike: Area2D

var level1 : PackedScene = preload("res://scenes/levels/level1.tscn")
var level2 : PackedScene = preload("res://scenes/levels/level2.tscn")
var level3 : PackedScene = preload("res://scenes/levels/level3.tscn")
var level4 : PackedScene = preload("res://scenes/levels/level4.tscn")
var levels: Array[PackedScene] = [level1, level2, level3, level4]
var cur_level : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	node_editor = $build_scene/node_editor
	graph_edit = $build_scene/node_editor/graph_edit
	player = $player
	status = $status
	
	player.reset_player()
	
	running = false
	done = false
	
	cur_level = GameManager.selected_level_id
	var level = levels[cur_level-1].instantiate()
	add_child(level)
	
	goal = level.get_node("goal")
	done = false
	goal.goal_reached.connect(_on_goal_reached)
	
	var spike_container = level.get_node("spike_container")
	if spike_container:
		for child in spike_container.get_children():
			child.spike_hit.connect(on_spike_hit)
	
	setup_level()

func setup_level() -> void:
	graph_edit.link(player)
	
	if cur_level==1:
		graph_edit.create_node(ENUMS.NODE_TYPE.RUN, "run")
		graph_edit.create_node(ENUMS.NODE_TYPE.ALWAYS_ON, "always on")
	elif cur_level==2:
		graph_edit.create_node(ENUMS.NODE_TYPE.RUN, "run")
		graph_edit.create_node(ENUMS.NODE_TYPE.ALWAYS_ON, "always on")
		graph_edit.create_node(ENUMS.NODE_TYPE.JUMP, "jump")
	elif cur_level==3:
		graph_edit.create_node(ENUMS.NODE_TYPE.RUN, "run")
		graph_edit.create_node(ENUMS.NODE_TYPE.ALWAYS_ON, "always on")
		graph_edit.create_node(ENUMS.NODE_TYPE.JUMP, "jump")
		graph_edit.create_node(ENUMS.NODE_TYPE.SENSOR, "sensor")
		graph_edit.create_node(ENUMS.NODE_TYPE.VISION, "vision")
	
	

func _on_goal_reached() -> void:
	done = true
	
func on_spike_hit() -> void:
	done=true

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
			status.text = "YOU WON!!!"

func run_behavior(go: bool) -> void:
	var run_node : NetworkNode = cur_nodes.get("run")
	var jump_node : NetworkNode = cur_nodes.get("jump")
	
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

		var current_node : NetworkNode = nodes[current_name]
		var result = current_node.evaluate()
		if not result:
			result = 0
		#print("evaluating ", current_node.description.text)
		current_node.output = result
		
		
		# Propagate values.
		for edge in adjacency[current_name]:
			var target = nodes[edge.to_node]
			
			#target.inputs[edge.to_port] = result
			target.inputs.append(result)
	
			indegree[edge.to_node] -= 1

			if indegree[edge.to_node] == 0:
				queue.append(edge.to_node)

func _on_run_button_pressed() -> void:
	running = true

func _on_stop_button_pressed() -> void:
	running = false
	done = false
	player.reset_player()
