class_name EnemyStateImpaling
extends EnemyState

const EQUIPPED_ITEM_PREFAB := preload("res://Scenes/Equipment/equipped_item.tscn")
const IMPALE_INTENSITY := 100.0
const KNOCK_UP_INTENSTIY := 100.0
const BLOOD_SPURT_PREFAB := preload("res://FX/blood_spurt.tscn")

func _enter_tree() -> void:
	GameEvents.impact_felt.emit(GameEvents.ImpactIntensity.MEDIUM)
	var impaled_item := EQUIPPED_ITEM_PREFAB.instantiate() as EquippedItem
	impaled_item.weapon_data = state_data.thrown_item.weapon_data
	enemy.physical_bone_body.add_child(impaled_item)
	impaled_item.global_transform.basis = state_data.thrown_item_basis
	impaled_item.translate_object_local(impaled_item.weapon_data.impale_local_translation)
	impaled_item.rotate_object_local(Vector3.UP, impaled_item.weapon_data.impale_local_rotation)
	state_data.thrown_item.queue_free()
	var impulse := state_data.thrown_item_basis * Vector3.FORWARD * IMPALE_INTENSITY + Vector3.UP * KNOCK_UP_INTENSTIY
	FxHelper.create_blood_fx(enemy.physical_bone_head.global_transform)
	transition_state(CorpoDrone.State.DYING, EnemyStateData.new().set_impulse(impulse))
