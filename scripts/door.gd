extends Node3D

@onready var door: MeshInstance3D = $door
@onready var area: Area3D = $Area3D
@onready var doorcol: CollisionShape3D = $CollisionShape3D
@onready var audio: AudioStreamPlayer3D = $AudioStreamPlayer

@export var move_distance: float = 3.0
@export var move_time: float = 0.2  # Duration in seconds

var start_y: float
var is_open: bool = false
var tween: Tween

func _ready() -> void:
	start_y = door.position.y
	_move_door(start_y)
	tween = create_tween()
	tween.kill()  # Just to make sure it’s empty


func _on_area_3d_body_entered(body: Node3D) -> void:
	#if body.name == "Player" and not is_open:
		#is_open = true
		#_move_door(start_y - move_distance)
	if not is_open and (body.name == "Player" || body.is_in_group("enemy")):
		is_open = true
		_move_door(start_y - move_distance)
		


func _on_area_3d_body_exited(body: Node3D) -> void:
	#if body.name == "Player" and is_open:
		#is_open = false
		#_move_door(start_y)
	if is_open and (body.name == "Player" || body.is_in_group("enemy")):
		is_open = false
		_move_door(start_y)


func _move_door(target_y: float) -> void:
	if tween and tween.is_running():
		tween.kill()

	audio.play()
	tween = create_tween()
	tween.tween_property(door, "position:y", target_y, move_time)
	await tween.finished
	doorcol.position.y = target_y
