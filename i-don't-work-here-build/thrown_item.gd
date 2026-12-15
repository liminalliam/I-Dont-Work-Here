class_name ThrownItem
extends RigidBody3D

const PICKABLE_ITEM_PREFAB := preload("res://Scenes/Equipment/pickable_item.tscn")

@export var shield_data: ShieldData
@export var weapon_data: WeaponData
@onready var collision_shape: CollisionShape3D = %CollisionShape

var is_being_dropped: bool
var original_basis: Basis

func _ready() -> void:
	var thrown_object: Node3D = null
	original_basis = global_transform.basis
	if weapon_data != null:
		thrown_object = weapon_data.glb_mesh.instantiate()
	elif shield_data != null:
		thrown_object = shield_data.glb_mesh.instantiate()
	if thrown_object != null:
		add_child(thrown_object)
		var mesh_node := thrown_object.get_child(0) as MeshInstance3D
		collision_shape.shape = make_scaled_convex_shape(thrown_object, mesh_node)
		if not is_being_dropped:
			gravity_scale = 0
			linear_velocity = -global_basis.z * weapon_data.throw_movement_speed
			angular_velocity = -global_basis.y * weapon_data.throw_rotation_speed
		body_entered.connect(on_body_entered)

func make_scaled_convex_shape(root: Node3D, mesh_node: MeshInstance3D) -> ConvexPolygonShape3D:
	var to_body := root.transform * mesh_node.transform
	var points := PackedVector3Array()
	for p in mesh_node.mesh.create_convex_shape().points:
		points.append(to_body * p)
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape

func on_body_entered(body: Node) -> void:
	if body is CorpoDrone and not is_being_dropped:
		body.impale(self, basis)
	else:
		gravity_scale = 1
		if not sleeping_state_changed.is_connected(on_sleep):
			sleeping_state_changed.connect(on_sleep)

func on_sleep() -> void:
	var pickable_item := PICKABLE_ITEM_PREFAB.instantiate()
	pickable_item.weapon_data = weapon_data
	pickable_item.shield_data = shield_data
	pickable_item.global_transform = global_transform
	GameState.current_level.add_child(pickable_item)
	queue_free()
