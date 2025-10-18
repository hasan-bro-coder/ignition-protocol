extends Node

@onready var player : CharacterBody3D
var player_spotted := false
var bomb_area = 4
var bombs_planted = 0
var escape_door: Node3D
var current_scene = "main"
func reset():
	player = $"../main/Player"
	player_spotted = false
	bomb_area = 4
	bombs_planted = 0
