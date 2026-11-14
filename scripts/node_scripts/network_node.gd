class_name NetworkNode
extends GraphNode

var node_type: ENUMS.NODE_TYPE
var description: Label
var value: Label

var inputs: Array[float]
var output: float

func _ready() -> void:
	#$vbox/description.text = description
	#Hi Daniel is Stoopid
	pass
func _process(delta: float) -> void:
	value.text = "inputs: "+str(inputs)+"\n"
	value.text += "output: "+str(output)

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

func evaluate():
	if node_type==ENUMS.NODE_TYPE.ALWAYS_ON:
		return 1.0;
	if is_behavior():
		return inputs.max()
	return 0.0

func setup():
	if is_behavior():
		title = "Behavior node"
		set_slot(0,
		true, 0, Color.WHITE,
		false, 0, Color.WHITE)
	elif is_input():
		title = "Input node"
		set_slot(0,
		false, 0, Color.WHITE,
		true, 0, Color.WHITE)
	else:
		title = "Middle node"
		set_slot(0,
		true, 0, Color.WHITE,
		true, 0, Color.WHITE)
