extends Node3D

@export_category("Flamethrower")
@export var range: float = 8.0                   # max reach of flame
@export var spread_deg: float = 22.5             # cone half-angle in degrees
@export var sample_rays: int = 12                # number of rays per physics tick
@export var damage_per_second: float = 10.0      # DPS applied when hit directly
@export var ignite_chance: float = 0.25          # chance to start burning on hit
@export var fire_tick_rate: float = 0.1          # seconds between damage samples


@onready var muzzle: Node3D = $muzzle
@onready var particles: GPUParticles3D = $flame
@onready var particles2: GPUParticles3D = $flame
@onready var smoke_particles: GPUParticles3D = $smoke
@onready var flame_light: OmniLight3D = null
@onready var audio: AudioStreamPlayer = $AudioPlayer
@onready var damagearea: Area3D = $Area3D

var _firing: bool = false
var _tick_acc: float = 0.0

func _ready():
	pass
	# Ensure off at start
	#_start_visuals()
	#_stop_visuals()
	
		
func start_firing():
	if _firing:
		return
	_firing = true
	_start_visuals()
	
	

func stop_firing():
	if not _firing:
		return
	_firing = false
	_stop_visuals()

func _start_visuals():
	particles.emitting = true
	particles2.emitting = true
	if smoke_particles:
		smoke_particles.emitting = true
	if flame_light:
		flame_light.visible = true
	if audio:
		audio.play()


@onready var flame_audio: AudioStreamPlayer = $AudioPlayer
@export var flame_sounds: Array[Resource] = [preload("uid://pbr6u5c03v70"),preload("uid://ba2vnwubvvajy"),preload("uid://dq38wbsy20l2s")]  
var last_sound_index: int = -1




func _play_next_flame_sound() -> void:
	if flame_sounds.is_empty() || flame_audio.playing:
		return

	# Choose a random index not equal to last_sound_index
	var new_index = randi() % flame_sounds.size()
	while new_index == last_sound_index and flame_sounds.size() > 1:
		new_index = randi() % flame_sounds.size()

	last_sound_index = new_index
	flame_audio.stream = flame_sounds[new_index]
	flame_audio.play()

	# Connect to finished signal so it loops with a different sound
	#flame_audio.finished.disconnect_all() # prevent duplicate connections
	flame_audio.finished.connect(_on_flame_sound_finished)
	

func _on_flame_sound_finished() -> void:
	if _firing:
		_play_next_flame_sound()

func _stop_visuals():
	particles.emitting = false
	particles2.emitting = false
	if smoke_particles:
		smoke_particles.emitting = false
	if flame_light:
		flame_light.visible = false
	if audio:
		audio.stop()

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("fire"):
		start_firing()
		_play_next_flame_sound()
		for body in damagearea.get_overlapping_bodies():
			if body.is_in_group("enemy"):
				
				body.burn()
				body.damage(2.5)
	else:
		stop_firing()
		if flame_audio.playing:
			flame_audio.stop()
	#_firing =true
	#if not _firing:
		# optionally still apply lingering burning effects to targets elsewhere
		#return

	#_tick_acc += delta
	## sample damage at fixed tick rate for stable DPS
	#if _tick_acc >= fire_tick_rate:
		#var steps = int(_tick_acc / fire_tick_rate)
		#for i in range(steps):
			#_fire_once(fire_tick_rate)
		#_tick_acc = int(_tick_acc) % max(1,int(fire_tick_rate))
	#_firing =false
#func _input(event: InputEvent) -> void:
	#if event is InputEventMouse and event.button_index == MOUSE_BUTTON_LEFT:
		#print("clicked")
		#_firing = true
	#else:
		#_firing = true
		


# single sampling pass: cast many short raycasts inside cone and apply damage
func _fire_once(sample_dt: float) -> void:
	if not muzzle:
		return

	var origin: Vector3 = muzzle.global_transform.origin
	var basis: Basis = muzzle.global_transform.basis

	var space_state = get_world_3d().direct_space_state
	var exclude := [get_parent(), self]  # exclude player & weapon; tweak if needed

	# compute forward direction (muzzle -Z forward in Godot conventions may vary)
	var forward = -basis.z.normalized()
	var hits := {}
	# cast rays in a jittered cone
	for i in range(sample_rays):
		var dir = _random_cone_direction(forward, spread_deg)
		var to = origin + dir * range
		var query = PhysicsRayQueryParameters3D.create(origin, to)
		query.exclude = exclude
		var result = space_state.intersect_ray(query)
		if not result.is_empty():
			var collider = result.collider
			# use dictionary to avoid multiple hits accumulating too much on same target in one pass
			if collider and not hits.has(collider):
				hits[collider] = result

	# apply damage to each unique collider hit
	for collider in hits.keys():
		_apply_damage_to(collider, sample_dt)

# create a random direction inside cone around 'forward' with half-angle 'cone_deg'
func _random_cone_direction(forward: Vector3, cone_deg: float) -> Vector3:
	# uniform-ish sampling across cone using spherical coordinates
	var cone_rad = deg_to_rad(cone_deg)
	# cos(theta) in [cos(cone), 1]
	var cos_theta = lerp(cos(cone_rad), 1.0, randf())
	var sin_theta = sqrt(max(0.0, 1.0 - cos_theta * cos_theta))
	var phi = randf() * TAU
	# direction in local space (z-forward)
	var local_dir = Vector3(sin_theta * cos(phi), sin_theta * sin(phi), cos_theta)
	# rotate local_dir so that local z aligns with 'forward'
	var rot = Vector3(0,0,1).cross(forward)
	if rot.length() < 1e-6:
		# forward is close to z, no rotation needed or 180 deg
		if forward.dot(Vector3(0,0,1)) < 0:
			return -local_dir
		return local_dir
	var angle = acos(clamp(Vector3(0,0,1).dot(forward), -1.0, 1.0))
	var q = Quaternion(rot.normalized(), angle)
	return (q * local_dir).normalized()

func _apply_damage_to(collider: Object, sample_dt: float) -> void:
	# If collider has `apply_damage(amount)` method, call it.
	# We scale damage by sample_dt to make DPS stable.
	var dmg = damage_per_second * sample_dt
	return
	if "apply_damage" in collider:
		collider.apply_damage(dmg)
	# If collider exposes ignite() or start_burning(), call with chance
	if "ignite" in collider:
		if randf() < ignite_chance:
			collider.ignite()
	# Fallback: if collider has a 'health' property, try to subtract
	elif collider.has_variable("health"):
		if collider.has_variable("health"):
			var h = collider.get("health")
			if typeof(h) == TYPE_FLOAT or typeof(h) == TYPE_INT:
				collider.set("health", h - dmg)
