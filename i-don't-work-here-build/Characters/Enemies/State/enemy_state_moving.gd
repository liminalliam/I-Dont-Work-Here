class_name EnemyStateMoving
extends EnemyState

const SPEED_ROTATION := 10
const STOP_DISTANCE := 1.8

func _enter_tree() -> void:
	enemy.animation_player.play("IdleAnimation")
	
func _physics_process(delta: float) -> void:
	var walk_velocity := Vector3.ZERO
	if enemy.has_registered_player():
		var player_position := enemy.player.global_position
		var to_player := player_position - enemy.global_position
		to_player.y = 0.0

		# Turn toward the player
		if to_player.length_squared() > 0.0001:
			var target_yaw := atan2(-to_player.x, -to_player.z)
			enemy.rotation.y = lerp_angle(enemy.rotation.y, target_yaw, delta * SPEED_ROTATION)

		# Attack whenever the player is in reach and the cooldown is over
		if enemy.is_player_within_reach() and can_attack():
			enemy.time_since_last_attack = Time.get_ticks_msec()
			transition_state(CorpoDrone.State.SLASHING)
			return

		# Otherwise keep closing the distance until we're close enough
		if to_player.length() > STOP_DISTANCE:
			enemy.animation_player.play("RunCycle")
			var nav_map := enemy.navi_agent.get_navigation_map()
			enemy.navi_agent.target_position = NavigationServer3D.map_get_closest_point(nav_map, player_position)
			var direction := enemy.navi_agent.get_next_path_position() - enemy.global_position
			direction.y = 0.0
			if direction.length() < 0.1:
				direction = to_player # no usable path point, head straight at the player
			walk_velocity = direction.normalized() * enemy.speed
		else:
			enemy.animation_player.play("IdleAnimation")
	enemy.process_movement(delta, walk_velocity)

func can_attack() -> bool:
	return Time.get_ticks_msec() - enemy.time_since_last_attack > enemy.duration_between_attacks
