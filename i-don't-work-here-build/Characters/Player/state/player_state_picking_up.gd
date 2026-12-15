class_name PlayerStatePickingUp
extends PlayerState
#This animation too?? Like what the fuck?
func _enter_tree() -> void:
	player.animation_player.play("PickUp")
	player.animation_player.animation_finished.connect(on_animation_finished)
	var pickable_object :=  player.current_pickable_focused_item
	if pickable_object.weapon_data != null:
		player.equipment.equip_weapon(pickable_object.weapon_data, pickable_object.global_transform)
	elif pickable_object.shield_data != null:
		player.equipment.equip_shield(pickable_object.shield_data, pickable_object.global_transform)
	pickable_object.queue_free()
	player.current_pickable_focused_item = null
	
func on_animation_finished(_anim_name: String) -> void:
	transition_state(Player.State.MOVING)
