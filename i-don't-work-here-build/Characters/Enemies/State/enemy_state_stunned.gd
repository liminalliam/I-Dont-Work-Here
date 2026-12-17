class_name EnemyStateStunned
extends EnemyState

const GROUND_FRICTION := 10.0
const KNOCKBACK_FORCE := 2.0

var time_start := Time.get_ticks_msec()

func _enter_tree() -> void:
	enemy.animation_player.play("Stunned")
	var knockback := KNOCKBACK_FORCE
	if state_data.knockback_force != 0:
		knockback = state_data.knockback_force
	enemy.pushback_force += state_data.impact_direction * knockback
	
func _physics_process(delta: float) -> void:
	enemy.velocity = enemy.velocity.move_toward(Vector3.ZERO, delta * GROUND_FRICTION)
	enemy.process_movement(delta)
	if Time.get_ticks_msec() - time_start > enemy.duration_stun:
		transition_state(CorpoDrone.State.MOVING)

func can_get_hurt() -> bool:
	return true

func can_get_stunned() -> bool:
	return true
