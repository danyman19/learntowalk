extends Node2D

var node_editor : Control
var graph_edit : GraphEdit
var running: bool
var cur_nodes: Dictionary[String, NetworkNode]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	node_editor = $build_scene/node_editor
	graph_edit = $build_scene/node_editor/graph_edit

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if running:
		eval_network()
		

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
