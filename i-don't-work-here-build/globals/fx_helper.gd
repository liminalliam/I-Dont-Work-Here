extends Node

const BLOOD_SPURT_PREFAB := preload("res://FX/blood_spurt.tscn")
const LEATHER_BLOCK_PREFAB := preload("res://FX/leather_protection.tscn")

func create_leather_block(leather_position: Vector3) -> void:
	var leather := LEATHER_BLOCK_PREFAB.instantiate()
	GameState.current_level.add_child(leather)
	leather.global_position = leather_position

func create_blood_fx(blood_transform: Transform3D, show_sparks : bool = true) -> void:
	var blood := BLOOD_SPURT_PREFAB.instantiate()
	blood.is_sparks_shown = show_sparks
	GameState.current_level.add_child(blood)
	blood.global_transform = blood_transform
