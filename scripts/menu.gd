extends Node3D


const MAIN = preload("uid://v3f0b8top42v")

func _ready() -> void:
	pass



func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	get_tree().change_scene_to_packed(MAIN)
	pass # Replace with function body.
