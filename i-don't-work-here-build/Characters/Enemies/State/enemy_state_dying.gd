class_name EnemyStateDying
extends EnemyState

const RAGDOLL_DURATION_DEATH := 3.0

func _enter_tree() -> void:
	enemy.equipment.drop_weapon()
	enemy.equipment.drop_shield()
	enemy.collision_shape.disabled = true
	enemy.skeleton_simulator.active = true
	enemy.skeleton_simulator.physical_bones_start_simulation()
	enemy.physical_bone_body.apply_impulse(state_data.impulse)
	var timer := get_tree().create_timer(RAGDOLL_DURATION_DEATH)
	timer.timeout.connect(freeze_ragdoll)
	
func freeze_ragdoll() -> void:
	transition_state(CorpoDrone.State.DEAD)
