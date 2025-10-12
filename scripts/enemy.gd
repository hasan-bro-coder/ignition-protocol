extends CharacterBody3D

@export var speed := 3.0
@export var attack_range := 1.5
@onready var detection_area: Area3D = $Area3D
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var soft_collision_area: Area3D = $Area3D2
@export var soft_collision_strength := 5.0
@export var soft_collision_falloff := 0.1
enum State { IDLE, CHASE, ATTACK }
var state: State = State.IDLE

var player: Node3D

func _ready() -> void:
	player = Global.player


	# Optional: random idle delay or patrol setup here
	nav_agent.velocity_computed.connect(_on_velocity_computed)

func _physics_process(delta: float) -> void:
	match state:
		State.IDLE:
			_process_idle(delta)
		State.CHASE:
			_process_chase(delta)
		State.ATTACK:
			_process_attack(delta)


func _process_idle(delta: float) -> void:
	# If global says player spotted, chase too
	if Global.player_spotted and player:
		state = State.CHASE
		return

	# Otherwise idle or patrol here
	velocity = Vector3.ZERO
	_apply_soft_collision(delta)
	move_and_slide()


func _process_chase(delta: float) -> void:
	if not player:
		state = State.IDLE
		return

	var distance = global_position.distance_to(player.global_position)

	# If player within attack range
	if distance < attack_range:
		state = State.ATTACK
		return

	# Update destination if needed
	nav_agent.set_target_position(player.global_position)

	if nav_agent.is_navigation_finished():
		return

	var next_path_pos = nav_agent.get_next_path_position()
	var direction = (next_path_pos - global_position).normalized()

	velocity = direction * speed
	_apply_soft_collision(delta)
	move_and_slide()


func _process_attack(delta: float) -> void:
	if not player:
		state = State.IDLE
		return

	var distance = global_position.distance_to(player.global_position)
	if distance > attack_range * 1.2:
		state = State.CHASE
		return

	# Face player
	look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)

	# Perform attack logic (e.g., reduce HP, spawn particles, play anim)
	print("Attacking player!")
	velocity = Vector3.ZERO
	_apply_soft_collision(delta)
	move_and_slide()


# --- Signals ---

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == Global.player:
		Global.player_spotted = true
		state = State.CHASE


func _on_area_3d_body_exited(body: Node3D) -> void:
	# Only stop chasing if global alert is false
	if body == Global.player and not Global.player_spotted:
		state = State.IDLE


func _on_velocity_computed(safe_velocity: Vector3) -> void:
	velocity = safe_velocity
	move_and_slide()

func _apply_soft_collision(delta: float) -> void:
	
	var push := Vector3.ZERO
	var overlap_count := 0

	for body in soft_collision_area.get_overlapping_bodies():
		if body == self:
			continue
		if not body.is_in_group("enemy"):
			continue

		var dir = global_position - body.global_position
		var dist = dir.length()
		if dist == 0:
			continue

		dir = dir.normalized()

		var radius = 2
		var push_strength = (1.0 - clamp(dist / radius, 0.0, 1.0))
		push_strength = pow(push_strength, soft_collision_falloff)

		push += dir * push_strength
		overlap_count += 1

	if overlap_count > 0:
		push /= overlap_count
		velocity += push * soft_collision_strength 

func _on_area_3d_2_body_entered(body: Node3D) -> void:
	_apply_soft_collision(1)
	pass # Replace with function body.
