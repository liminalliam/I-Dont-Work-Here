class_name EnemyStateSlashing
extends EnemyState

func _enter_tree() -> void:
	enemy.animation_player.play("SlashMotion")
	enemy.animation_player.animation_finished.connect(on_animation_finished)

func on_animation_finished(_anim_name: String) -> void:
	transition_state(CorpoDrone.State.MOVING)

func can_get_stunned() -> bool:
	return true
