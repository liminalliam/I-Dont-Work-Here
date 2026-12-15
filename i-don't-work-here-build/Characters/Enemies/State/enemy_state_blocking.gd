class_name EnemyStateBlocking
extends EnemyState

const KNOCKBACK_FORCE := 7.4
const GROUND_FRICTION := 10.0

func _enter_tree() -> void:
	enemy.animation_player.play("Parry")
	#GameEvents.impact_felt.emit(GameEvents.ImpactIntensity.LOW) VERY INTENSE FOR NOW
	FxHelper.create_leather_block(enemy.equipment.shield_placeholder.global_position)
	enemy.pushback_force += state_data.impact_direction * KNOCKBACK_FORCE

func _physics_process(delta: float) -> void:
	enemy.velocity = enemy.velocity.move_toward(Vector3.ZERO, delta * GROUND_FRICTION)
	enemy.process_movement(delta)
	if enemy.velocity == Vector3.ZERO:
		transition_state(CorpoDrone.State.MOVING)
