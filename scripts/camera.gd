

extends Camera3D
#
#
#
#@export var snap := true
#
#@onready var _prev_rotation := global_rotation
#@onready var _snap_space := global_transform


#func _process(_delta: float) -> void:
#extends Camera3D
#
@onready var target: Node3D = $"../.."
#@export var follow_speed := 5.0
#@export var deadzone_size := Vector2(2.0, 2.0) # width & height of the "box" around player
#
#var camera_target_position: Vector3
#
#func _ready():
	#if target:
		#camera_target_position = target.global_position

func _process(delta: float) -> void:
	if not target:
		return
#
	#var target_pos = target.global_position
	#var cam_pos = global_position+ Vector3(8.3,12.7,-7.7)
#
	## Calculate offset in XZ plane (assuming top-down / isometric view)
	#var offset = Vector2(target_pos.x - cam_pos.x, target_pos.z - cam_pos.z)
#
	## Check if player is outside the deadzone box
	#if abs(offset.x) > deadzone_size.x / 2 or abs(offset.y) > deadzone_size.y / 2:
		## Move camera target position smoothly
		#camera_target_position.x = target_pos.x
		#camera_target_position.z = target_pos.z
#
	## Smooth follow with lerp
	#cam_pos.x = lerp(cam_pos.x, camera_target_position.x, follow_speed * delta)
	#cam_pos.z = lerp(cam_pos.z, camera_target_position.z, follow_speed * delta)
#
	#global_position = cam_pos
	global_position = lerp(global_position,target.global_position + Vector3(8.3,12.7,-7.7),delta * 3)

	## rotation changes the snap space
	#if global_rotation != _prev_rotation:
		#_prev_rotation = global_rotation
		#_snap_space = global_transform
	#var texel_size := size / 180.0
	## camera position in snap space
	#var snap_space_position := global_position * _snap_space
	## snap!
	#var snapped_snap_space_position := snap_space_position.snapped(Vector3.ONE * texel_size)
	## how much we snapped (in snap space)
	#var snap_error := snapped_snap_space_position - snap_space_position
	#if snap:
		## apply camera offset as to not affect the actual transform
		#h_offset = snap_error.x
		#v_offset = snap_error.y
