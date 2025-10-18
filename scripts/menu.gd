extends Node3D



func _ready() -> void:
	pass



func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/help.tscn")
	pass # Replace with function body.


func _on_button_2_pressed() -> void:
	if $CanvasLayer/Control/Panel.hidden:
		$CanvasLayer/Control/Panel.show()
	else:
		$CanvasLayer/Control/Panel.hide()
		
	pass # Replace with function body.
