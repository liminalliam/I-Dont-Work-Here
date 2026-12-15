extends Node

var current_level: LevelZero
var current_player: Player

func register_level(level: LevelZero) -> void:
	current_level = level

func register_player(player: Player) -> void:
	current_player = player
