extends Camera3D

@onready var target: Node3D = $"../.."

var shake_intensity: float = 0.0
var shake_decay: float = 2.0
var shake_offset: Vector3 = Vector3.ZERO
var rng := RandomNumberGenerator.new()

func _process(delta: float) -> void:
	if not target:
		return

	# Smooth follow
	global_position = lerp(global_position, target.global_position + Vector3(8.3, 12.7, -7.7), delta * 2)

	# Apply shake offset
	if shake_intensity > 0.01:
		shake_offset.x = (rng.randf() * 2.0 - 1.0) * shake_intensity
		shake_offset.y = (rng.randf() * 2.0 - 1.0) * shake_intensity
		shake_offset.z = (rng.randf() * 2.0 - 1.0) * shake_intensity
		global_position += shake_offset
		shake_intensity = lerp(shake_intensity, 0.0, delta * shake_decay)
	else:
		shake_offset = Vector3.ZERO


func start_shake(intensity: float, duration: float = 0.5) -> void:
	shake_intensity = intensity
	shake_decay = intensity / duration
