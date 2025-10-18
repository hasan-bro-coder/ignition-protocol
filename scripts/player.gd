extends CharacterBody3D

const SPEED = 7.0
const JUMP_VELOCITY = 4.5

@onready var camera: Camera3D = $camerapivot/Camera3D
@onready var anim: AnimationPlayer = $mesh/AnimationPlayer
@onready var mesh: Node3D = $mesh
@onready var walksound: AudioStreamPlayer = $AudioStreamPlayer
@onready var health_bar: ProgressBar = $CanvasLayer/Control/ProgressBar
const DEATH_SCREEN = preload("uid://itxpmclti8sy")

@export var ground_y: float = 0.0
@export var rotate_speed: float = 12.0
var health = 100:
	set(val):
		health = min(100,val)
		health_bar.value = health
		if health < 30:
			$AudioStreamPlayer4.play()
		else:
			$AudioStreamPlayer4.stop()
enum Looking {
	FORWARD,
	BACKWARD,
	LEFT,
	RIGHT
}

# Helper function to get the current look direction (0-7)
func get_look_direction() -> int:
	var look_angle = mesh.rotation.y
	var angle_deg = rad_to_deg(look_angle)
	# Normalize to 0-360
	angle_deg = fmod(angle_deg + 360.0, 360.0)
	# Convert to 0-7 direction index (0=forward, 2=right, 4=back, 6=left)
	var dir_index = int(round(angle_deg / 45.0)) % 8
	return dir_index

# Helper function to get movement direction (0-7) from input
func get_move_direction(input_dir: Vector2) -> int:
	if input_dir.length() < 0.1:
		return -1  # Not moving
	
	# Calculate angle from input (-180 to 180)
	var move_angle = rad_to_deg(atan2(input_dir.x, -input_dir.y))
	# Normalize to 0-360
	move_angle = fmod(move_angle + 360.0, 360.0)
	# Convert to 0-7 direction index
	var dir_index = int(round(move_angle / 45.0)) % 8
	return dir_index

# Main function to play the correct leg animation
func play_leg_animation(look_dir: int, move_dir: int) -> void:
	# If not moving, stop animation
	if move_dir == -1:
		#anim.stop()
		#anim.play("idle")
		walksound.stop()
		return
	if !walksound.playing:
		walksound.play()
	
	# Calculate relative direction (where we're moving relative to where we're looking)
	var relative_dir = (move_dir - look_dir + 8) % 8
		
	
	# Map to 4 animations based on relative direction
	match [move_dir,look_dir]:
		[6,6],[2,2]:
			anim.play("backward")
		[2,6],[6,2]: 
			anim.play("forward")
		_:
			match relative_dir:
				0, 1:  # Moving forward or forward-right relative to look
					anim.play("forward")
				2,3:  # Moving right or back-right relative to look
					anim.play("right")
				4, 5:  # Moving backward or back-left relative to look
					anim.play("backward")
				6, 7:  # Moving left or forward-left relative to look
					anim.play("left")

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Jump

	
	# Movement
	var input_dir := -Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()
	
	# --- Mouse look with 8-direction smoothing ---
	var space_state = get_world_3d().direct_space_state
	var mouse_position = get_viewport().get_mouse_position()
	var ray_origin = camera.project_ray_origin(mouse_position)
	var ray_end = ray_origin + camera.project_ray_normal(mouse_position) * 2000
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [self]
	var intersection = space_state.intersect_ray(query)
	
	if not intersection.is_empty():
		var pos = intersection.position
		var look_pos = Vector3(pos.x, 0, pos.z)
		var to_target = look_pos - global_transform.origin
		to_target.y = 0
		if to_target.length_squared() > 0.001:
			var angle = atan2(to_target.x, to_target.z)
			# Clamp to 8 directions (every 45 degrees)
			var sector_angle = deg_to_rad(45)
			var target_angle = round(angle / sector_angle) * sector_angle
			
			# Smoothly rotate toward the snapped direction
			var current_angle = mesh.rotation.y
			var smooth_angle = lerp_angle(current_angle, target_angle, delta * 10.0)
			mesh.rotation = Vector3(0, smooth_angle, 0)
	
	# --- ANIMATION LOGIC (replaces the old simple animation code) ---
	var look_dir = get_look_direction()
	var move_dir = get_move_direction(input_dir)
	play_leg_animation(look_dir, move_dir)

func damage():
	$AudioStreamPlayer2.play()
	if health <= 0:
		return
	health -= 5
	if health <= 0:
		hide()
		$AudioStreamPlayer3.play()
		await $AudioStreamPlayer3.finished
		get_tree().change_scene_to_packed(DEATH_SCREEN)
	

func _handle_aim_towards_mouse(delta: float) -> void:
	# Raycast from camera through mouse to find a point to look at.
	# Prefer hitting world geometry; fallback to a horizontal plane at ground_y.
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = camera.project_ray_origin(mouse_pos)
	var to: Vector3 = from + camera.project_ray_normal(mouse_pos) * 2000.0
	var space_state = get_world_3d().direct_space_state
	var exclude = [self]
	var result = space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, exclude))
	var target_pos: Vector3
	if result:
		target_pos = result.position
	else:
		# compute intersection with horizontal plane at ground_y
		var dir = (to - from).normalized()
		if abs(dir.y) > 0.0001:
			var t = (ground_y - from.y) / dir.y
			target_pos = from + dir * t
		else:
			target_pos = global_transform.origin + Vector3.FORWARD
	# Build direction on XZ plane only
	var look_dir = (target_pos - global_transform.origin)
	look_dir.y = 0
	if look_dir.length_squared() < 0.0001:
		return
	look_dir = look_dir.normalized()
	var target_rot_y = atan2(-look_dir.x, -look_dir.z)  # Godot forward = -Z
	# Smoothly interpolate current yaw toward target
	var current_rot = rotation
	var new_yaw = target_rot_y
	#lerp_angle(current_rot.y, target_rot_y, clamp(rotate_speed * delta, 0.5, 1))
	rotation = Vector3(current_rot.x, new_yaw, current_rot.z)
	# Flamethrower input (hold to fire)
	#if Input.is_action_pressed("fire"):
		#_start_flamethrower()
	#else:
		#_stop_flamethrower()

#extends CharacterBody3D
#
#@export var speed = 4
#@export var gravity: float = 30.0                 # gravity applied on Y
#
#func get_input(delta):
	#var input_direction = -Input.get_vector("left", "right", "forward", "back")
	#velocity = Vector3(input_direction.x * speed,velocity.y,input_direction.y * speed) 
	#if not is_on_floor():
		#velocity.y -= gravity * delta
	#else:
		#velocity.y = 0.0
#
#func _physics_process(delta: float) -> void:
	#get_input(delta)
	#move_and_slide()
#
#


#extends CharacterBody3D
#
## --- tunables ---
#@export var speed: float = 6.0                    # movement speed (m/s)
#@export var accel: float = 12.0                   # movement acceleration
#@export var deaccel: float = 16.0                 # deceleration when no input
#@export var rotate_speed: float = 12.0            # how fast the character rotates to face mouse
 #
## Node paths (adjust if your tree differs)
#
## --- internal ---
#var desired_velocity: Vector3 = Vector3.ZERO
#@onready var camera: Camera3D = $camerapivot/Camera3D
#@onready var flamethrower_node: Node3D = $gun
#
#func _ready():
	#anim.play("idle")
	#if not cam:
		#push_warning("No camera found. Set `camera_path` or ensure viewport has a Camera3D.")
	## Optional: make flamethrower_node default to a child named "Flamethrower"
	#if not flamethrower_node:
		#flamethrower_node = $Flamethrower if has_node("Flamethrower") else null
#
#func _physics_process(delta: float) -> void:
	#_handle_movement(delta)
	##_handle_aim_towards_mouse(delta)
	#_handle_gravity(delta)
	#move_and_slide()
#
#func _handle_movement(delta: float) -> void:
	## Read input (8-directional)
	#var in_x := int(Input.is_action_pressed("left")) - int(Input.is_action_pressed("right"))
	#var in_z := int(Input.is_action_pressed("forward")) - int(Input.is_action_pressed("back"))
	#var input_vec := Vector3(in_x, 0.0, in_z)
	#if input_vec.length() > 0.0:
		#input_vec = input_vec.normalized()
		## Note: movement is in world-space XZ. If you want camera-relative movement,
		## transform by camera basis (uncomment below)
		##
		## var cam_basis = cam.global_transform.basis
		## var forward = -cam_basis.z
		## forward.y = 0; forward = forward.normalized()
		## var right = cam_basis.x; right.y = 0; right = right.normalized()
		## input_vec = (right * in_x + forward * -in_z).normalized()
		#desired_velocity = input_vec * speed
		## accelerate toward desired
		#velocity.x = move_toward(velocity.x, desired_velocity.x, accel * delta)
		#velocity.z = move_toward(velocity.z, desired_velocity.z, accel * delta)
	#else:
		## decelerate to stop
		#velocity.x = move_toward(velocity.x, 0.0, deaccel * delta)
		#velocity.z = move_toward(velocity.z, 0.0, deaccel * delta)
#
#func _handle_gravity(delta: float) -> void:
	#if not is_on_floor():
		#velocity.y -= gravity * delta
	#else:
		#velocity.y = 0.0
##
##func _handle_aim_towards_mouse(delta: float) -> void:
	##if not cam:
		##return
##
	### Raycast from camera through mouse to find a point to look at.
	### Prefer hitting world geometry; fallback to a horizontal plane at ground_y.
	##var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	##var from: Vector3 = cam.project_ray_origin(mouse_pos)
	##var to: Vector3 = from + cam.project_ray_normal(mouse_pos) * 2000.0
##
	##var space_state = get_world_3d().direct_space_state
	##var exclude = [self]
	##var p = PhysicsRayQueryParameters3D.create(from, to,0xffffffff ,exclude)
	##var result = space_state.intersect_ray(p)
##
	##var target_pos: Vector3
	##if result:
		##target_pos = result.position
	##else:
		### compute intersection with horizontal plane at ground_y
		##var dir = (to - from).normalized()
		##if abs(dir.y) > 0.0001:
			##var t = (ground_y - from.y) / dir.y
			##target_pos = from + dir * t
		##else:
			##target_pos = global_transform.origin + Vector3.FORWARD
##
	### Build direction on XZ plane only
	##var look_dir = (target_pos - global_transform.origin)
	##look_dir.y = 0
	##if look_dir.length_squared() < 0.0001:
		##return
##
	##look_dir = look_dir.normalized()
	##var target_rot_y = atan2(-look_dir.x, -look_dir.z)  # Godot forward = -Z
	### Smoothly interpolate current yaw toward target
	##var current_rot = rotation
	##var new_yaw = lerp_angle(current_rot.y, target_rot_y, clamp(rotate_speed * delta, 0, 1))
	##rotation = Vector3(current_rot.x, new_yaw, current_rot.z)
##
	### Flamethrower input (hold to fire)
	##if Input.is_action_pressed("fire"):
		##_start_flamethrower()
	##else:
		##_stop_flamethrower()
##
### --- Flamethrower hooks (implement visuals / damage separately) ---
##var _is_firing: bool = false
##
##func _start_flamethrower() -> void:
	##if _is_firing:
		##return
	##_is_firing = true
	##if flamethrower_node:
		### Example: if it's a ParticleSystem3D, start emitting:
		##if "emitting" in flamethrower_node:
			##flamethrower_node.emitting = true
		### Or call an animation / sound start here
	### TODO: add logic to apply damage in a cone / raycast per physics tick
##
##func _stop_flamethrower() -> void:
	##if not _is_firing:
		##return
	##_is_firing = false
	##if flamethrower_node:
		##if "emitting" in flamethrower_node:
			##flamethrower_node.emitting = false
		### stop sounds/anim here
