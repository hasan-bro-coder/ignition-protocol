extends Node3D

@export var enemy_scene: PackedScene
@export var nests: Array[Vector2] = []          # predefined nest positions (x, z)
@export var enemies_per_nest: int = 30
@export var max_alive_per_nest: int = 7
@export var spawn_radius: float = 3.0           # random offset around nest
@export var activation_distance: float = 10.0   # start spawning when player is near

@onready var player: Node3D = $"../../Player"

var remaining_per_nest: Dictionary = {}         # { Vector2 -> int }
var active_nests: Dictionary = {}               # { Vector2 -> bool }
var alive_per_nest: Dictionary = {}             # { Vector2 -> int }

func _ready() -> void:
	for nest in nests:
		remaining_per_nest[nest] = enemies_per_nest
		active_nests[nest] = false
		alive_per_nest[nest] = 0

func _process(_delta: float) -> void:
	await get_tree().physics_frame

	for nest in nests:
		if remaining_per_nest[nest] > 0:
			var nest_pos = _to_world_pos(nest)
			if not active_nests[nest] and player.global_position.distance_to(nest_pos) <= activation_distance:
				active_nests[nest] = true
				_spawn_wave(nest)

# spawns up to max_alive_per_nest enemies at once
func _spawn_wave(nest: Vector2) -> void:
	#
	while alive_per_nest[nest] < max_alive_per_nest and remaining_per_nest[nest] > 0:
		await get_tree().create_timer(0.8).timeout
		_spawn_enemy(nest)
		

# handle actual enemy creation and tracking
func _spawn_enemy(nest: Vector2) -> void:
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = _random_pos_around(nest)
	enemy.add_to_group("enemy")

	alive_per_nest[nest] += 1
	remaining_per_nest[nest] -= 1

	# When enemy dies (freed), spawn another if possible
	enemy.tree_exited.connect(func():
		alive_per_nest[nest] -= 1
		if remaining_per_nest[nest] > 0:
			_spawn_enemy(nest)
		elif alive_per_nest[nest] <= 0:
			active_nests[nest] = false)

func _random_pos_around(center: Vector2) -> Vector3:
	var offset = Vector2(
		randf_range(-spawn_radius, spawn_radius),
		randf_range(-spawn_radius, spawn_radius)
	)
	var pos2d = center + offset
	return Vector3(pos2d.x, 1.0, pos2d.y)

func _to_world_pos(nest: Vector2) -> Vector3:
	return Vector3(nest.x, 1.0, nest.y)
