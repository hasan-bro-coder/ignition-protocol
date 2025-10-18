extends Node3D

@onready var sprite_2d: Sprite2D = $CanvasLayer/Mouse
@onready var color_rect: ColorRect = $intro/ColorRect
@onready var label: Label = $intro/Label

var tilt = 25.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.reset()
	Global.current_scene = "res://main3.tscn"
	$cache/flame.emitting = true
	$cache/flame2.emitting = true
	#$cache/GPUParticles3D.emitting = true
	$cache/smoke.emitting = true
	$cache/fire.emitting = true
	$cache/smoke.emitting = true
	#$NavigationRegion3D.bake_navigation_mesh()
	
	
	# Fade in
	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.5)
	await tween.finished
	await get_tree().create_timer(2).timeout
	# Fade out
	var tween2 = create_tween()
	tween2.tween_property(label, "modulate:a", 0.0, 0.5)
	tween2.tween_property(color_rect, "modulate:a", 0.0, 0.5)
	await tween2.finished
	$intro.queue_free()  # remove overlay after it's done
	
	pass # Replace with function body.


func blast():
	$Player.hide()
	$Player.global_position.y = 100
	$Camera3D.current = true
	$AudioStreamPlayer2.play()
	await $AudioStreamPlayer2.finished
	$fire.emitting = true
	$smoke.emitting = true
	$AudioStreamPlayer.play()
	await $AudioStreamPlayer.finished
	
	get_tree().change_scene_to_file("res://scene/gameOver.tscn")
	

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
