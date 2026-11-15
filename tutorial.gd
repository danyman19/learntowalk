extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	var cur_level = GameManager.selected_level_id
	var label = $tutorial_text
	var sprite = $speech_bubble
	var button = $close_button
	
	if cur_level == 1:
		label.position.y=770
		sprite.scale.y=1.2
		button.position.y=1000
		label.text = "Welcome to Learn to Walk. Your job is to help program me, a very \n
		thirsty robot, to drink a refreshing glass of water. To start, try dragging \n
		an Always On and a Run node from the bottom left into the workspace to \n
		the bottom right. Then, try connecting the Always On to the Run. \n
		Click the green play button, and I'll execute the program.\n
		If you need to start over, hit the red stop button."
	elif cur_level ==2:
		label.text = "Congratulations of clearing Level 1. I've now unlocked the ability to jump. \n
		Try powering the jump node to see how it works. Keep in mind that \n
		you can have multiple inputs and outputs for each node. \n
		If you need to delete a node, select the node then click the trashcan icon."
	elif cur_level==3:
		button.position.x=500
		label.text="I can now use the vision node. The vision node will \n
		produce a higher value as I get closer to an obstacle. \n
		Actions such as Run and Jump only activate when they receive a signal of 1.0"
	elif cur_level==4:
		label.position.x=330
		label.position.y=830
		sprite.position.x=550
		sprite.position.y=1000
		sprite.scale.y=1.01
		button.position.y=1000
		label.text="I have now unlocked the sensor node. The sensor node \n
		checks if an input is greater than or less than a value, and produces \n
		a 1 if the condition is met, or a 0 if it is not. Try using the sensor node \n
		with the vision node to time my actions at the right distance from objects."
	elif cur_level==7:
		label.position.x=280
		label.position.y=750
		sprite.position.y=800
		sprite.position.x=550
		sprite.scale.y=0.3
		sprite.scale.x=1.4
		button.position.y = 777
		
		label.text="I now have access to the turn node. Powering this node will allow me to turn around 180 degrees."
	elif cur_level==9:
		label.position.x=300
		label.position.y=750
		sprite.position.y=820
		sprite.scale.y=1.01
		button.position.y=846
		label.text="I can now use the light and switch nodes. The light node\n
		outputs a signal of 1 as long as I am in the light. The switch\n
		node only lets a signal through if its top connection receives a signal of 1."
	else:
		visible=false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_button_pressed():
	visible=false
