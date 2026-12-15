class_name PlayerStateThrowing
extends PlayerState
#Fucking Animation won't trigger.... Not Loop How to fix??? TRY play_animation??
func _ready() -> void:
	player.animation_player.play("ThrowIt")
	player.animation_player.animation_finished.connect(on_animation_finished)

func _physics_process(delta: float) -> void:
	player.process_movement(delta)

func on_animation_finished(_anim_name: String) -> void:
	player.equipment.throw_weapon()
	transition_state(Player.State.MOVING)
	
