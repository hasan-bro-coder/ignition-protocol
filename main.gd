extends Node3D

@onready var mouse: Sprite2D = $Mouse

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#$NavigationRegion3D.bake_navigation_mesh()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	var mouse = get_global_mouse_position()

	var diff = mouse.x - sprite_2d.global_position.x
	if diff > 25.0:
		sprite_2d.rotation_degrees = lerp(sprite_2d.rotation_degrees,tilt,delta * 20)
	elif diff < -25.0:
		sprite_2d.rotation_degrees = lerp(sprite_2d.rotation_degrees,-tilt,delta * 20)
	else:
		sprite_2d.rotation_degrees = lerp(sprite_2d.rotation_degrees,0.0,delta * 20)
	sprite_2d.global_position = lerp(sprite_2d.global_position,mouse,delta*20)
	if false:
		Global.mouse_pos = sprite_2d.global_position
	pass
	pass
