class_name EquippedItem
extends Node3D

const ZCLIP_MATERIAL := preload("res://Materials/zclip_material.tres")

@export var is_always_visable: bool
@export var shield_data: ShieldData
@export var weapon_data: WeaponData

func _ready() -> void:
	var equipped_object : Node = null
	if weapon_data:
		equipped_object = weapon_data.glb_mesh.instantiate()
	elif shield_data:
		equipped_object = shield_data.glb_mesh.instantiate()
	if equipped_object != null:
		add_child(equipped_object)
		var mesh_node := equipped_object.get_child(0) as MeshInstance3D
		if mesh_node != null and is_always_visable:
			for i in mesh_node.mesh.get_surface_count():
				var base := mesh_node.get_active_material(i) as StandardMaterial3D
				if base == null:
					continue
				var mat := base.duplicate() as StandardMaterial3D
				mat.use_z_clip_scale = true
				mat.z_clip_scale = 0.5
				mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				mesh_node.set_surface_override_material(i, mat)
