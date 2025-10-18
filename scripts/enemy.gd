extends CharacterBody3D

@export var speed := 3.0
@export var attack_range := 1
@export var use_navigation := true  # toggle between nav and direct chasing
@export var soft_collision_strength := 5.0
@export var soft_collision_falloff := 0.1
@export var health: float = 100.0
@export var burn_dps_default: float = 15
@export var burn_duration_default: float = 4.0
const HEALTH_DROP = preload("uid://fndarwprqi1h")

#@onready var detection_area: Area3D = $Area3D
#@onready var soft_collision_area: Area3D = $Area3D2
@onready var mesh = $mesh/Armature
@onready var anim: AnimationPlayer = $mesh/AnimationPlayer
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var particles: GPUParticles3D = $GPUParticles3D
@onready var smoke: GPUParticles3D = $smoke

var attack_cooldown := 1.0

const BLOOD_DECAL = preload("uid://dv145t585dnsc")

enum State { IDLE, CHASE, ATTACK }
var state: State = State.IDLE
var player: Node3D
var burn_timer := 0.0
var burn_dps := 0.0
var died := false
var can_attack := true
var flame_stop_delay := 5.0
var flame_stop_timer := 0.0
var burn_start_threshold := 1.0
var burn_contact_time := 0.0
var is_on_fire := false


func _ready() -> void:
	
	player = $"../../../Player"
	nav_agent.velocity_computed.connect(_on_velocity_computed)
	$mesh/Armature/Skeleton3D/Icosphere.show()

func sum(v: Vector3) -> float:
	return v.x + v.y + v.z
	
func _physics_process(delta: float) -> void:
	
	
	if died:
		return

	# burn effect
	if burn_timer > 0.0:
		burn_contact_time += delta
		if burn_contact_time >= burn_start_threshold and not is_on_fire:
			is_on_fire = true
			$flame.emitting = true

		health -= burn_dps * delta
		burn_timer -= delta
		flame_stop_timer = flame_stop_delay

		if burn_timer <= 0.0:
			burn_dps = 0.0
			burn_contact_time = 0.0
			is_on_fire = false
		_check_death()
	else:
		if flame_stop_timer > 0.0:
			flame_stop_timer -= delta
			if flame_stop_timer <= 0.0:
				$flame.emitting = false
				burn_contact_time = 0.0
				is_on_fire = false
		
	var d := global_position - player.global_position
	if abs(sum(d)) < 20:
		if not $"../../../theme".playing:
			$"../../../theme".play()
		Global.player_spotted = true
	else:
		Global.player_spotted = false
		
	match state:
		State.IDLE:
			_process_idle(delta)
		State.CHASE:
			_process_chase(delta)
		State.ATTACK:
			_process_attack(delta)

	#_apply_soft_collision(delta)
	if not is_on_floor():
		velocity.y -= 1000 * delta
	move_and_slide()


# --- States ---

func _process_idle(delta: float) -> void:
	if Global.player_spotted and player:
		state = State.CHASE
		nav_agent.set_target_position(player.global_position)


func _process_chase(delta: float) -> void:
	if not Global.player_spotted:
		state = State.IDLE
		return

	
	anim.play("move")
	var distance := global_position.distance_to(player.global_position)
	if distance < attack_range:
		state = State.ATTACK
		return

	var direction := Vector3.ZERO

	if use_navigation:
		# only update path occasionally for performance
		var pos := nav_agent.get_next_path_position()
		if nav_agent.is_navigation_finished() or nav_agent.distance_to_target() > 1.0:
			nav_agent.set_target_position(player.global_position)
		if not nav_agent.is_navigation_finished():
			direction = (pos - global_position).normalized()
		mesh.look_at(Vector3(pos.x, global_position.y, pos.z), Vector3.UP)
		mesh.rotation_degrees.z += 90
		mesh.rotation_degrees.y += 90
	else:
		mesh.look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
		mesh.rotation_degrees.z += 90
		mesh.rotation_degrees.y += 90
		# simple chase if line of sight is clear
		#var space_state = get_world_3d().direct_space_state
		#var result = space_state.intersect_ray(
			#global_position,
			#player.global_position,
			#[self],
			#collision_mask
		#)
		#if not result or result.get("collider") == player:
		direction = (player.global_position - global_position).normalized()

	velocity = direction * speed


func _process_attack(_delta: float) -> void:
	if not player:
		state = State.IDLE
		return

	var distance := global_position.distance_to(player.global_position)
	if distance > attack_range:
		state = State.CHASE
		return

	velocity = Vector3.ZERO
	mesh.look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
	mesh.rotation_degrees.z += 90
	anim.play("attack")

	if can_attack:
		can_attack = false
		player.damage()
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true

# --- Damage and burning ---

func damage(amount: float) -> void:
	if died:
		return
	health -= amount
	_check_death()


func burn(amount_per_second: float = burn_dps_default, duration: float = burn_duration_default) -> void:
	if amount_per_second > burn_dps:
		burn_dps = amount_per_second
	burn_timer = max(burn_timer, duration)
	flame_stop_timer = flame_stop_delay  # keeps the fire going if already burning


func _check_death() -> void:
	if health <= 0.0 and not died:
		_die()


# --- Death handling ---

func maked_decal():
	var b: Node3D = BLOOD_DECAL.instantiate()
	get_parent().add_child(b)
	var m:MeshInstance3D = $mesh/Icosphere_001.duplicate()
	get_parent().add_child(m)
	m.global_position = global_position
	m.show()
	m.look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
	#m.rotation_degrees.z += 90
	m.rotation_degrees.y += 90
	b.top_level = true
	b.global_position = global_position + Vector3(randf_range(-0.5, 0.5), -0.5, randf_range(-0.5, 0.5))


func _die() -> void:
	died = true
	if randi_range(1,8) == 1:
		var h:Node3D = HEALTH_DROP.instantiate()
		get_tree().current_scene.add_child(h)
		h.global_position = global_position
	mesh.hide()
	particles.emitting = true
	smoke.emitting = true
	$CollisionShape3D.queue_free()
	$AudioStreamPlayer3D.play()
	for i in range(5):
		maked_decal()

	#await particles.finished
	await smoke.finished
	queue_free()


# --- Utility / signals ---

func _on_velocity_computed(safe_velocity: Vector3) -> void:
	if use_navigation:
		velocity = safe_velocity


#func _apply_soft_collision(delta: float) -> void:
	#if !use_navigation:
		#return
	#var push := Vector3.ZERO
	#var count := 0
	#for body in soft_collision_area.get_overlapping_bodies():
		#if body == self or not body.is_in_group("enemy"):
			#continue
		#var dir := global_position - body.global_position
		#var dist := dir.length()
		#if dist == 0.0:
			#continue
		#dir /= dist
		#var strength:float = (1.0 - clamp(dist / 2.0, 0.0, 1.0))
		#strength = pow(strength, soft_collision_falloff)
		#push += dir * strength
		#count += 1
#
	#if count > 0:
		#velocity += (push / count) * soft_collision_strength


# --- Detection area ---

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == Global.player:
		$"../../../theme".play()
		Global.player_spotted = true
		state = State.CHASE
		nav_agent.set_target_position(player.global_position)


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == Global.player and not Global.player_spotted:
		state = State.IDLE
