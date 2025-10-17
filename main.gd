extends Node3D

@onready var sprite_2d: Sprite2D = $CanvasLayer/Mouse
var tilt = 25.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$cache/flame.emitting = true
	$cache/flame2.emitting = true
	#$cache/GPUParticles3D.emitting = true
	$cache/smoke.emitting = true
	#$NavigationRegion3D.bake_navigation_mesh()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	#var mouse = get_viewport().get_mouse_position()
#
	#var diff = mouse.x - sprite_2d.position.x
	#if diff > 15.0:
		#sprite_2d.rotation_degrees = lerp(sprite_2d.rotation_degrees,tilt,delta * 50)
	#elif diff < -15.0:
		#sprite_2d.rotation_degrees = lerp(sprite_2d.rotation_degrees,-tilt,delta * 50)
	#else:
		#sprite_2d.rotation_degrees = lerp(sprite_2d.rotation_degrees,0.0,delta * 50)
	#sprite_2d.global_position = lerp(sprite_2d.global_position,mouse,delta*50)

	#
	pass
