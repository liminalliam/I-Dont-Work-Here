class_name OfficeBase
extends Node3D

@onready var floors: GridMap = %Floors
@onready var ceiling: GridMap = %Ceiling
@onready var enemies: Node3D = %Enemies

var cell_ids_with_no_ceiling := []
# if this works right we will have ceilings that won't be in the way when editting
func _ready() -> void:
	fill_ceilings()
	prep_enemies()

func fill_ceilings() -> void:
	for cell_name : String in ["Ground", "Hole-Corner", "Hole-Side", "Hole-UTurn"]:
		cell_ids_with_no_ceiling.push_back(floors.mesh_library.find_item_by_name(cell_name))
	var used_cells : Array[Vector3i] = floors.get_used_cells()
	for cell_coords in used_cells:
		var tile_id: int = floors.get_cell_item(cell_coords)
		if cell_ids_with_no_ceiling.has(tile_id):
			ceiling.set_cell_item(cell_coords, 0)
# bad news, this doesn't cover over the hole because of the different layer
func prep_enemies() -> void:
	for enemy: CorpoDrone in enemies.get_children():
		enemy.scream.connect(on_scream_heard)

func on_scream_heard() -> void:
	for enemy: CorpoDrone in enemies.get_children():
		enemy.player = GameState.current_player
