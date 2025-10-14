extends Node

@export var enemy_scene: PackedScene = preload("uid://dn8316yg50xvj")
@export var nav_region: NavigationRegion3D
@export var nests: Array[Vector3] = [] # nest spawn points
@export var max_active_enemies: int = 7
@export var enemies_per_nest: int = 30
@export var respawn_delay: float = 2.0 # seconds between spawns after one dies
@export var spawn_distance_variation: float = 3.0 # random offset around nest

var active_enemies: Array[Node3D] = []
var nest_remaining: Dictionary = {} # { nest_position: remaining_count }

signal all_waves_finished

func _ready() -> void:
	for pos in nests:
		nest_remaining[pos] = enemies_per_nest
	#Global.connect("player_alerted", Callable(self, "_on_player_alerted"))
	_on_player_alerted()


func _on_player_alerted() -> void:
	# start spawning from all nests when the player is detected
	for nest_pos in nests:
		for i in range(7):
			_spawn_from_nest(nest_pos)


func _spawn_from_nest(nest_pos: Vector3) -> void:
	if nest_remaining[nest_pos] <= 0:
		return
	if active_enemies.size() >= max_active_enemies:
		return

	var spawn_pos = _get_random_navmesh_point_around(nest_pos)
	if not spawn_pos:
		return

	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = spawn_pos
	enemy.add_to_group("enemy")

	active_enemies.append(enemy)
	nest_remaining[nest_pos] -= 1

	# connect to death
	if enemy.has_signal("tree_exited"):
		
		enemy.tree_exited.connect(func():
			active_enemies.erase(enemy)
			if nest_remaining[nest_pos] > 0:
				await get_tree().create_timer(respawn_delay).timeout
				_spawn_from_nest(nest_pos)
			elif _all_nests_finished():
				all_waves_finished.emit()
		)


func _get_random_navmesh_point_around(center: Vector3) -> Vector3:
	if not nav_region:
		return center

	var nav_map = nav_region.get_navigation_map()
	if not nav_map:
		return center

	var random_offset = Vector3(
		randf_range(-spawn_distance_variation, spawn_distance_variation),
		1.0,
		randf_range(-spawn_distance_variation, spawn_distance_variation)
	)
	var candidate = center + random_offset
	return candidate
	#NavigationServer3D.map_get_closest_point(nav_map, candidate)


func _all_nests_finished() -> bool:
	for count in nest_remaining.values():
		if count > 0:
			return false
	return true









#@export var nests: Array[Vector3] = []
#@export var enemy_scene: PackedScene = preload("uid://dn8316yg50xvj")
#
#func _ready() -> void:
	#_spawn_enemy(nests[0]+Vector3(randi_range(-5,5),0,randi_range(-5,5)))
	#pass
#
#var time = 1
#
#func _physics_process(delta: float) -> void:
	#if time < 0:
		#_spawn_enemy(nests[0]+Vector3(randi_range(-5,5),0,randi_range(-5,5)))
		#time = 1
	#time -= delta
	#pass













#@export var nav_region: NavigationRegion3D
#@export var nests: Array[Vector3] = [] # nest spawn points
#@export var max_active_enemies: int = 7
#@export var enemies_per_nest: int = 30
#@export var respawn_delay: float = 2.0 # seconds between spawns after one dies
#@export var spawn_distance_variation: float = 3.0 # random offset around nest
#
#var active_enemies: Array[Node3D] = []
#var nest_remaining: Dictionary = {} # { nest_position: remaining_count }
#
#signal all_waves_finished
#
#func _ready() -> void:
	#for pos in nests:
		#nest_remaining[pos] = enemies_per_nest
	#_spawn_from_nest(Vector3(5,4,5))
	##Global.connect("player_alerted", Callable(self, "_on_player_alerted"))
#
#
#func _on_player_alerted() -> void:
	## start spawning from all nests when the player is detected
	#for nest_pos in nests:
		#_spawn_from_nest(nest_pos)
#
#
#func _spawn_from_nest(nest_pos: Vector3) -> void:
	#if nest_remaining[nest_pos] <= 0:
		#return
	#if active_enemies.size() >= max_active_enemies:
		#return
#
	#var spawn_pos = nest_pos
	#if not spawn_pos:
		#return
#
	#var enemy = enemy_scene.instantiate()
	#add_child(enemy)
	#enemy.global_position = spawn_pos+Vector3(randi_range(-5,5),0,randi_range(-5,5))
	#enemy.add_to_group("enemy")
#
	#active_enemies.append(enemy)
	#nest_remaining[nest_pos] -= 1
#
	## connect to death
	#if enemy.has_signal("tree_exited"):
		#enemy.tree_exited.connect(func():
			#active_enemies.erase(enemy)
			#if nest_remaining[nest_pos] > 0:
				#await get_tree().create_timer(respawn_delay).timeout
				#_spawn_from_nest(nest_pos)
			#elif _all_nests_finished():
				#all_waves_finished.emit()
		#)


#func _get_random_navmesh_point_around(center: Vector3) -> Vector3:
	#if not nav_region:
		#return center
#
	#var nav_map = nav_region.get_navigation_map()
	#if not nav_map:
		#return center
#
	#var random_offset = Vector3(
		#randf_range(-spawn_distance_variation, spawn_distance_variation),
		#0.0,
		#randf_range(-spawn_distance_variation, spawn_distance_variation)
	#)
	#var candidate = center + random_offset
	#return NavigationServer3D.map_get_closest_point(nav_map, candidate)

#
#func _all_nests_finished() -> bool:
	#for count in nest_remaining.values():
		#if count > 0:
			#return false
	#return true


#func _spawn_enemy(position: Vector3) -> void:
	#var enemy = enemy_scene.instantiate()
	#add_child(enemy)
	#enemy.global_position = position
	#enemy.add_to_group("enemies")


#func _get_random_navmesh_point() -> Vector3:
	#if not nav_region:
		#push_warning("EnemyHandler: nav_region not assigned.")
		#return Vector3.ZERO
#
	#var nav_map = nav_region.get_navigation_map()
	#if not nav_map:
		#return Vector3.ZERO
#
	#var random_dir = Vector3(
		#randf_range(-1.0, 1.0),
		#0.0,
		#randf_range(-1.0, 1.0)
	#).normalized() * randf_range(5.0, random_spawn_radius)
#
	#var origin = random_dir
	#var target = Vector3(randi_range(0,5),2,randi_range(0,5))
	##NavigationServer3D.map_get_closest_point(nav_map, origin)
	#return target
