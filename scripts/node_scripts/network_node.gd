class_name NetworkNode
extends GraphNode

var node_type: ENUMS.NODE_TYPE
var description: Label
var value: Label

func _ready() -> void:
	#$vbox/description.text = description
	pass

func init(id, type, text) -> void:
	description = $vbox/description
	value = $vbox/value
	
	node_type = type
	description.text = text
	value.text = "0"
	
	setup()

func is_input():
	return node_type==ENUMS.NODE_TYPE.ALWAYS_ON
func is_behavior():
	return node_type==ENUMS.NODE_TYPE.RUN||node_type==ENUMS.NODE_TYPE.JUMP

func setup():
	if is_behavior():
		title = "Behavior node"
		set_slot(0,
		true, 0, Color.WHITE,
		false, 0, Color.WHITE)
	if is_input():
		title = "Input node"
		set_slot(0,
		false, 0, Color.WHITE,
		true, 0, Color.WHITE)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
