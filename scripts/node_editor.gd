extends Control

const NETWORK_NODE = preload("res://scenes/network_node.tscn")

@onready var add_button = $panel/vbox/add_node_button
@onready var graph_edit = $graph_edit
var node_count = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	#graph_edit.connection_request.connect(_on_connection_request)
	#graph_edit.disconnection_request.connect(_on_disconnection_request)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
