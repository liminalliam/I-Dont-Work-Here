class_name CorpoDrone
extends CharacterBody3D

signal scream

const RAGDOLL_DURATION_DEATH := 3.0
const AIR_FRICTION := 10.0
const GRAVITY := 20.0

@onready var animation_player: AnimationPlayer = $CorpoDroneIDontWorkHereblend/AnimationPlayer

@onready var physical_bone_body: PhysicalBone3D = %"Physical Bone Body"
@onready var collision_shape: CollisionShape3D = %CollisionShape
@onready var skeleton_simulator: PhysicalBoneSimulator3D = %PhysicalBoneSimulator3D
@onready var equipment: EquipmentComponent = %EquipmentComponent
@onready var player_detection_area: Area3D = %PlayerDetectionArea
@onready var weapon_reach_raycast: RayCast3D = %WeaponReachRaycast
@onready var health: HealthComponent = %HealthComponent
@onready var navi_agent: NavigationAgent3D = %NavigationAgent3D
@onready var physical_bone_head: PhysicalBone3D = %"Physical Bone Head"

@export var player: Player
@export var duration_between_attacks: int
@export var speed: float
@export var duration_stun: int 

enum State {MOVING, IMPALING, DYING, DEAD, SLASHING, HURT, BLOCKING, STUNNED}

var pushback_force := Vector3.ZERO
var state: State
var state_node: EnemyState
var time_since_last_attack: int

func _ready() -> void:
	player_detection_area.body_entered.connect(on_player_detected)
	switch_state(State.MOVING)
	
func switch_state(new_state: State, data: EnemyStateData = EnemyStateData.new()) -> void:
	if state_node != null:
		state_node.queue_free()
	var state_map := {
		State.DEAD : EnemyStateDead,
		State.DYING : EnemyStateDying,
		State.IMPALING : EnemyStateImpaling,
		State.MOVING : EnemyStateMoving,
		State.SLASHING : EnemyStateSlashing,
		State.HURT : EnemyStateHurt,
		State.BLOCKING : EnemyStateBlocking,
		State.STUNNED : EnemyStateStunned,
	}
	state_node = state_map[new_state].new(self, data) #as EnemyState we might need this
	state_node.transition_requested.connect(switch_state)
	state_node.name = "State: " + State.keys()[new_state]
	state = new_state
	add_child(state_node)

func impale(thrown_item: ThrownItem, item_basis: Basis) -> void:
	var state_data := EnemyStateData.new().set_thrown_item(thrown_item).set_thrown_item_basis(item_basis)
	if player == null or not equipment.has_shield() or state_node.can_get_hurt():
		switch_state(State.IMPALING, state_data)
	else:
		var hit_direction := thrown_item.global_position.direction_to(global_position)
		state_data.set_impact_direction(hit_direction)
		switch_state(State.BLOCKING, state_data)
	scream.emit()

func has_registered_player() -> bool:
	return player != null and is_instance_valid(player)
	
func is_player_within_reach() -> bool:
	if has_registered_player() and equipment.has_weapon():
		return weapon_reach_raycast.is_colliding()
	return false

func try_receive_hit(source_player: Player, damage: int) -> void:
	player = source_player
	scream.emit()
	var hit_direction := source_player.global_position.direction_to(global_position)
	var data := EnemyStateData.new().set_damage(damage).set_impact_direction(hit_direction)
	if player == null or not equipment.has_shield()or state_node.can_get_hurt():
		switch_state(State.HURT, data)
	else:
		switch_state(State.BLOCKING, data)

func try_receive_kicks(source_player: Player) -> void:
	player = source_player
	scream.emit()
	var hit_direction := source_player.global_position.direction_to(global_position)
	var data := EnemyStateData.new().set_impact_direction(hit_direction)
	if state_node.can_get_stunned() or equipment.has_shield():
		if state == State.STUNNED:
			data.set_knockback_force(3.5)
		switch_state(State.STUNNED, data)
	else:
		switch_state(State.BLOCKING, data)

func try_stun() -> void:
	if state_node.can_get_stunned():
		switch_state(State.STUNNED)

func process_movement(delta: float, desired_velocity: Vector3 = Vector3.ZERO) -> void:
	process_gravity(delta)
	process_pushback(delta)
	velocity.x = desired_velocity.x + pushback_force.x
	velocity.z = desired_velocity.z + pushback_force.z
	move_and_slide()

func process_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

func process_pushback(delta: float) -> void:
	pushback_force = pushback_force.move_toward(Vector3.ZERO, delta * AIR_FRICTION)

func on_player_detected(body: Player) -> void:
	player = body

func take_coffee_damage() -> void:
	if state_node.can_die():
		switch_state(State.DYING)
