class_name LevelZero
extends Node3D

const PLAYER_PREFAB := preload("res://Characters/Player/player.tscn")

@onready var player_spawn: Node3D = %"Player Spawn"

func _ready() -> void:
	var player: Player = PLAYER_PREFAB.instantiate()
	player.global_transform = player_spawn.global_transform
	add_child(player)
# Fuck yeah its my prefab
