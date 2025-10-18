extends Node3D

const MAIN = preload("uid://v3f0b8top42v")
const MENU = preload("uid://djftlwq6w442j")

func _ready() -> void:
	pass


func _on_area_3d_body_entered(body: Node3D) -> void:
	#if body.name == "Player" and not is_open:
		#is_open = true
		#_move_door(start_y - move_distance)
	if Global.bombs_planted == Global.bomb_area and body.name == "Player":
		get_tree().current_scene.blast()
		#get_tree().change_scene_to_packed(MENU)
		
