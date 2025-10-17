extends Node

@onready var player := $"../main/Player"
var player_spotted := false
var bomb_area = 4
var bombs_planted = 0
var escape_door: Node3D
