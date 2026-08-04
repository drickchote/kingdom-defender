extends TileMapLayer
## Fills the ground layer deterministically from `map_seed` using the
## runtime-built GroundTileset: mostly plain grass, occasional detail tiles,
## plus a few small dirt clumps.

@export var map_seed := 7
## Chance for a cell to use a detail tile (flowers / pebbles / dirt speckle).
@export_range(0.0, 1.0) var detail_tile_chance := 0.15

const MAP_WIDTH := 64
const MAP_HEIGHT := 36
const PLAIN_TILES: Array[int] = [0, 1, 2]
const DETAIL_TILES: Array[int] = [3, 4, 5]
const DIRT_TILES: Array[int] = [6, 7]


func _ready() -> void:
	tile_set = GroundTileset.tile_set()
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	for y in MAP_HEIGHT:
		for x in MAP_WIDTH:
			var tile: int = PLAIN_TILES[rng.randi_range(0, PLAIN_TILES.size() - 1)]
			if rng.randf() < detail_tile_chance:
				tile = DETAIL_TILES[rng.randi_range(0, DETAIL_TILES.size() - 1)]
			_set_tile(Vector2i(x, y), tile)
	for i in rng.randi_range(4, 6):
		_place_dirt_clump(rng)


func _place_dirt_clump(rng: RandomNumberGenerator) -> void:
	var clump_width := rng.randi_range(2, 3)
	var clump_height := 2
	var corner := Vector2i(
		rng.randi_range(1, MAP_WIDTH - clump_width - 1),
		rng.randi_range(1, MAP_HEIGHT - clump_height - 1),
	)
	for dy in clump_height:
		for dx in clump_width:
			var tile: int = DIRT_TILES[rng.randi_range(0, DIRT_TILES.size() - 1)]
			_set_tile(corner + Vector2i(dx, dy), tile)


func _set_tile(cell: Vector2i, tile: int) -> void:
	set_cell(cell, GroundTileset.SOURCE_ID, Vector2i(tile, 0))
