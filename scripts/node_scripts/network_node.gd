class_name NetworkNode
extends GraphNode

var node_type: ENUMS.NODE_TYPE
var description: Label
var value: Label
var sensor_line: Label
var is_greater: bool

var has_feedback := false
var is_held := false

var inputs: Array[Array]
var output: float

var player: Player

func _ready() -> void:
	#$vbox/description.text = description
	pass
func _process(delta: float) -> void:
	value.text = "inputs: "+str(inputs)+"\n"
	value.text += "output: "+str(output)
	if node_type==ENUMS.NODE_TYPE.SENSOR:
		var slider:HSlider = get_node("vbox/sensor_slider")
		sensor_line.text = str(slider.value/100)

func init(id, type, text, p) -> void:
	player = p
	description = $vbox/description
	value = $vbox/value
	sensor_line = $vbox/sensor_line
	
	node_type = type
	description.text = text
	value.text = "0"
	
	is_held = false
	has_feedback = false
	
	setup_slots()
	setup_UI()

func is_input():
	return node_type==ENUMS.NODE_TYPE.ALWAYS_ON || node_type==ENUMS.NODE_TYPE.VISION||node_type==ENUMS.NODE_TYPE.LIGHT
func is_behavior():
	return node_type==ENUMS.NODE_TYPE.RUN||node_type==ENUMS.NODE_TYPE.JUMP||node_type==ENUMS.NODE_TYPE.TURN

func evaluate():
	if node_type==ENUMS.NODE_TYPE.ALWAYS_ON:
		return 1;
	if node_type==ENUMS.NODE_TYPE.VISION:
		return player.get_vision()
	if node_type==ENUMS.NODE_TYPE.LIGHT:
		return player.get_light()
	if node_type==ENUMS.NODE_TYPE.SENSOR:
		if inputs[0].size()==0:
			return 0.0
		var slider:HSlider = get_node("vbox/sensor_slider")
		var res = inputs[0].max()<slider.value/100
		if is_greater:
			res = inputs[0].max()>slider.value/100
		if res:
			return 1.0
		else:
			return 0.0
	if node_type == ENUMS.NODE_TYPE.SWITCH:
		if inputs[0].is_empty() or inputs[1].is_empty():
			return 0.0

		var left = inputs[0].max()
		var right = inputs[1].max()

		if has_feedback:
			if left == 1.0:
				is_held = true

			return right if is_held else 0.0

		return right if left == 1.0 else 0.0
	if is_behavior():
		return inputs[0].max()
	return 0.0

func setup_slots():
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
		
		if node_type==ENUMS.NODE_TYPE.SWITCH:
			$testing.visible = true
			set_slot(0, true, 0, Color.WHITE, false, 0, Color.WHITE)
			#set_slot(1, true, 0, Color.WHITE, false, 0, Color.WHITE)
			set_slot(1, true, 0, Color.WHITE, true, 0, Color.WHITE)
		else:
			set_slot(0, true, 0, Color.WHITE, true, 0, Color.WHITE)
		
		

func setup_UI():
	if node_type==ENUMS.NODE_TYPE.SENSOR:
		is_greater=false
		var slider = HSlider.new()
		slider.name="sensor_slider"
		$vbox.add_child(slider)
		
		var button = Button.new()
		button.name="swap_button"
		button.text="less than"
		button.pressed.connect(button_press)
		$vbox.add_child(button)

func button_press():
	is_greater=not is_greater
	var button = get_node("vbox/swap_button")
	if(is_greater):
		button.text="greater than"
	else:
		button.text="less than"
