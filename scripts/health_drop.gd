extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("move")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		body.health += 15
		$AudioStreamPlayer.play()
		$Sphere.hide()
		await $AudioStreamPlayer.finished
		queue_free()
	pass # Replace with function body.
