extends Node3D

@export var bomb_scene: PackedScene
@export var plant_time: float = 5.0
@export var bomb_spawn_offset: Vector3 = Vector3(0, 0, 0) # local offset for bomb placement
@export var show_countdown_label: bool = true

@onready var timer_label: Label = $CanvasLayer/timer
@onready var area: Area3D = $Area3D

var _time_left: float = 0.0
var _player_inside: bool = false
var _planted: bool = false

signal bomb_planted(bomb_node: Node3D)

func _ready() -> void:
	_time_left = plant_time
	if timer_label:
		timer_label.visible = show_countdown_label and false
	# connect signals if not already connected in the editor


func _process(delta: float) -> void:
	if _planted:
		return

	if _player_inside:
		_time_left -= delta
		_update_label()

		if _time_left <= 0.0:
			_time_left = 0.0
			_plant_bomb()
	else:
		# ensure label hidden and timer reset if player not in area
		# (do not overwrite if countdown currently running and player is inside)
		pass


# Signal callbacks from Area3D
func _on_area_3d_body_entered(body: Node3D) -> void:
	# only react to the actual player
	if not Global.has_method("player") and Global.player == null:
		# if Global.player isn't set you can compare by group or another method
		pass

	if body == Global.player:
		_player_inside = true
		_time_left = plant_time
		_update_label(true)


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == Global.player:
		_player_inside = false
		_time_left = plant_time
		_update_label(false)


func _blast():
	pass

# helper to update the on-screen label
func _update_label(show: bool = true) -> void:
	if not timer_label:
		return
	if show and _player_inside:
		timer_label.visible = true
		timer_label.text = str(round(_time_left)) + "s"
	else:
		timer_label.visible = false


# Spawn the bomb
func _plant_bomb() -> void:
	if _planted:
		return
	_planted = true

	if bomb_scene:
		$AudioStreamPlayer2.play()
		var bomb = bomb_scene.instantiate() as Node3D
		# spawn at this node's position + offset (convert local offset to global)
		var spawn_pos = global_transform * bomb_spawn_offset
		get_tree().current_scene.add_child(bomb) # add to root scene so it's not removed with this node
		bomb.global_position = spawn_pos
		$MeshInstance3D.hide()
		emit_signal("bomb_planted", bomb)
	Global.bombs_planted += 1
	if Global.bomb_area == Global.bombs_planted:
		$"../../CanvasLayer/bomblabel".text = "Escape"
		$"../../CanvasLayer/TextureRect".hide()
		$"../../EscapeDoor".show()
	else:
		$"../../CanvasLayer/bomblabel".text = str(Global.bomb_area - Global.bombs_planted)
	# hide label and reset state (if you want to reuse, change logic)
	
	if timer_label:
		timer_label.visible = false

	# optional: play sound or particle effect here
	# Example: $PlantSound.play() or spawn a particle node

	# If you want this area to be reusable (plant multiple bombs), set `_planted = false` and reset `_time_left` after some delay.
