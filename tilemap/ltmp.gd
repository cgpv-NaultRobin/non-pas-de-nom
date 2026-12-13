extends TileMapLayer

const LOGICAL_SOURCE_ID := 1
const LOGICAL_ATLAS_COORDS := Vector2i(0, 0)


const LOGICAL_CELLS_FOR_RENDER := [
	Vector2i( 0,  0),  # bit 1 = bottom right
	Vector2i(-1,  0),  # bit 2 = bottom left
	Vector2i( 0, -1),  # bit 4= top right
	Vector2i(-1, -1)   # bit 8 = top left
]

const RENDER_CELLS_FOR_LOGICAL := [
	Vector2i(0, 0),
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(1, 1)
]

@onready var render_tile_map_layer: TileMapLayer = $"../offset/TileMapLayer"

@export var render_source_id: int = 0

@export var render_atlas_by_mask: Array[Vector2i] = [
	Vector2i(0,0), #br/bl/tr/tl
	Vector2i(1,3), #0001
	Vector2i(0,0), #0010
	Vector2i(3,0), #0011
	Vector2i(0,2), #0100
	Vector2i(1,0), #0101
	Vector2i(2,3), #0110
	Vector2i(1,1), #0111
	Vector2i(3,3), #1000
	Vector2i(0,1), #1001
	Vector2i(3,2), #1010
	Vector2i(2,0), #1011
	Vector2i(1,2), #1100
	Vector2i(2,2), #1101
	Vector2i(3,1), #1110
	Vector2i(2,1), #1111
]


func _ready() -> void:
	self_modulate = Color(0.024, 1.0, 1.0, 0.553)
	if render_atlas_by_mask.size() < 16:
		push_error("render_atlas_by_mask must contain 16 entries!")
		return

	render_tile_map_layer.clear()

	var tiles = get_used_cells_by_id(
		LOGICAL_SOURCE_ID,
		LOGICAL_ATLAS_COORDS
	)

	for tile in tiles:
		process_tile(tile)


func process_tile(tile: Vector2i) -> void:
	for offset in RENDER_CELLS_FOR_LOGICAL:
		var render_cell = tile + offset
		update_render_cell(render_cell)


func update_render_cell(render_cell: Vector2i) -> void:
	var bitmask = get_bit_mask(render_cell)

	if bitmask == 0:
		render_tile_map_layer.erase_cell(render_cell)
		return

	var atlas_coords = render_atlas_by_mask[bitmask]

	render_tile_map_layer.set_cell(
		render_cell,
		render_source_id,
		atlas_coords
	)


func get_bit_mask(render_cell: Vector2i) -> int:
	var bitmask := 0

	for i in range(LOGICAL_CELLS_FOR_RENDER.size()):
		var logical_cell = render_cell + LOGICAL_CELLS_FOR_RENDER[i]

		if is_logical_solid(logical_cell):
			bitmask = bitmask | (1 << i)

	return bitmask


func is_logical_solid(cell: Vector2i) -> bool:
	return (
		get_cell_source_id(cell) == LOGICAL_SOURCE_ID
		and get_cell_atlas_coords(cell) == LOGICAL_ATLAS_COORDS
	)


func set_logical_solid(cell: Vector2i, solid: bool) -> void:
	if solid:
		set_cell(cell, LOGICAL_SOURCE_ID, LOGICAL_ATLAS_COORDS)
	else:
		erase_cell(cell)

	process_tile(cell)
