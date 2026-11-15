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

var cur_texture : TextureRect

var player: Player

@export var run_texture : Texture2D
@export var jump_texture : Texture2D
@export var turn_texture : Texture2D
@export var vision_texture : Texture2D
@export var light_texture : Texture2D
@export var transparent_texture : Texture2D
@export var switch_off_texture: Texture2D
@export var switch_on_texture: Texture2D

@export var up_texture : Texture2D
@export var down_texture : Texture2D

@onready var overlay: TextureProgressBar = $TextureRect/TextureProgressBar

func _ready() -> void:
	#$vbox/description.text = description
	#overlay.position = cur_texture.position
	#overlay.size = cur_texture.size
	#overlay.min_value = 0
	#overlay.max_value = 1
	
	pass
func _process(delta: float) -> void:
	value.text = "inputs: "+str(inputs)+"\n"
	value.text += "output: "+str(output)
	if node_type==ENUMS.NODE_TYPE.SENSOR:
		var slider = get_node("vbox/sensor_slider")
		sensor_line.text = str(slider.value/100)
		
		$Control/bar.value = slider.value
		$Control/indicator.position.y = -150-slider.value*2
		if is_greater:
			$Control/indicator.position.y-=40
		

func init(id, type, text, p, is_g = false) -> void:
	player = p
	description = $vbox/description
	value = $vbox/value
	sensor_line = $vbox/sensor_line
	cur_texture = $TextureRect
	overlay = $TextureRect/TextureProgressBar
	
	node_type = type
	title = text
	#description.text = text
	value.text = "0"
	
	is_held = false
	has_feedback = false
	
	setup_slots()
	setup_texture()
	setup_UI(is_g)

func setup_texture() -> void:
	if node_type==ENUMS.NODE_TYPE.RUN:
		cur_texture.texture = run_texture
	if node_type==ENUMS.NODE_TYPE.JUMP:
		cur_texture.texture = jump_texture
	if node_type==ENUMS.NODE_TYPE.TURN:
		cur_texture.texture = turn_texture
	if node_type==ENUMS.NODE_TYPE.VISION:
		cur_texture.texture = vision_texture
	if node_type==ENUMS.NODE_TYPE.LIGHT:
		cur_texture.texture = light_texture
	if node_type==ENUMS.NODE_TYPE.SWITCH:
		cur_texture.texture = switch_off_texture
		overlay.position = Vector2(11,22)
		overlay.scale = Vector2(0.25,0.25)

func update_overlay(val: float) -> void:
	overlay.value = clamp(val, 0.0, 1.0)*100
	#print(clamp(val, 0.0, 1.0))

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
		var slider = get_node("vbox/sensor_slider")
		var res = inputs[0].max()<slider.value/100
		if is_greater:
			res = inputs[0].max()>slider.value/100
		if res:
			return 1.0
		else:
			return 0.0
	if node_type == ENUMS.NODE_TYPE.SWITCH:
		if inputs[0].is_empty() or inputs[1].is_empty():
			cur_texture.texture = switch_off_texture
			return 0.0

		var left = inputs[0].max()
		var right = inputs[1].max()
		
		if has_feedback:
			if left == 1.0:
				is_held = true
			
			var is_open = is_held
			cur_texture.texture = switch_on_texture if is_open else switch_off_texture
			return right if is_held else 0.0
		var is_open = left == 1.0
		cur_texture.texture = switch_on_texture if is_open else switch_off_texture
		return right if left == 1.0 else 0.0
	if is_behavior():
		return inputs[0].max()
	return 0.0

func setup_slots():
	if is_behavior():
		#title = "Behavior node"
		set_slot(0,
		true, 0, Color.WHITE,
		false, 0, Color.WHITE)
	elif is_input():
		#title = "Input node"
		set_slot(0,
		false, 0, Color.WHITE,
		true, 0, Color.WHITE)
	else:
		#title = "Middle node"
		
		if node_type==ENUMS.NODE_TYPE.SWITCH:
			$testing.visible = true
			set_slot(0, true, 0, Color.WHITE, false, 0, Color.WHITE)
			#set_slot(1, true, 0, Color.WHITE, false, 0, Color.WHITE)
			set_slot(1, true, 0, Color.WHITE, true, 0, Color.WHITE)
		else:
			set_slot(0, true, 0, Color.WHITE, true, 0, Color.WHITE)
		
		

func setup_UI(is_g: bool):
	if node_type==ENUMS.NODE_TYPE.SENSOR:
		is_greater=is_g
		
		var button = get_node("vbox/swap_button")
		button.pressed.connect(button_press)
		button.visible = true
		
		var slider = get_node("vbox/sensor_slider")
		slider.visible = true
		
		#var control = get_node("Control")
		#control.visible = true
		
		$Control.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		fix_button_text()

func button_press():
	is_greater=not is_greater
	fix_button_text()

func fix_button_text():
	var button = get_node("vbox/swap_button")
	if(is_greater):
		button.text="greater than"
		$Control/indicator.texture = up_texture
	else:
		button.text="less than"
		$Control/indicator.texture = down_texture
