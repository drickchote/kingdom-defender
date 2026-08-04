class_name GroundTileset
## Builds (once per run) the runtime TileSet used by the ground TileMapLayer:
## one generated atlas of eight 16×16 grass/dirt tiles, no physics.
##
## Atlas coords (x, 0):
##   0-2  plain grass variants (distinct seeded dither speckles)
##   3    grass + flowers
##   4    grass + pebbles
##   5    grass + dirt speckle
##   6-7  dirt patch variants

const TILE := 16
const TILE_COUNT := 8
const SOURCE_ID := 0
const ATLAS_SEED := 20260728

static var _tile_set: TileSet
static var _atlas: Image


## Same atlas pixels used by the live TileSet. Returns a duplicate so callers
## cannot mutate the cached image. Debug preview exporters reuse this.
static func atlas_image() -> Image:
	_ensure_atlas()
	return _atlas.duplicate()


static func tile_set() -> TileSet:
	if _tile_set == null:
		_tile_set = _build()
	return _tile_set


static func _ensure_atlas() -> void:
	if _atlas == null:
		_atlas = _build_atlas()


static func _build_atlas() -> Image:
	var atlas := PixelArt.create(TILE * TILE_COUNT, TILE)
	var rng := RandomNumberGenerator.new()
	rng.seed = ATLAS_SEED
	for i in TILE_COUNT:
		_draw_tile(atlas, i, rng)
	return atlas


static func _build() -> TileSet:
	_ensure_atlas()
	var source := TileSetAtlasSource.new()
	source.texture = PixelArt.texture(_atlas)
	source.texture_region_size = Vector2i(TILE, TILE)
	for i in TILE_COUNT:
		source.create_tile(Vector2i(i, 0))
	var result := TileSet.new()
	result.tile_size = Vector2i(TILE, TILE)
	result.add_source(source, SOURCE_ID)
	return result


static func _draw_tile(atlas: Image, index: int, rng: RandomNumberGenerator) -> void:
	var origin := index * TILE
	PixelArt.rect(atlas, Rect2i(origin, 0, TILE, TILE), PixelPalette.GRASS_MID)
	_dither_grass(atlas, origin, rng, 8)
	match index:
		3:
			_add_flowers(atlas, origin, rng)
		4:
			_add_pebbles(atlas, origin, rng)
		5:
			_add_dirt_speckle(atlas, origin, rng)
		6, 7:
			_add_dirt_patch(atlas, origin, rng)


static func _dither_grass(atlas: Image, origin: int, rng: RandomNumberGenerator, count: int) -> void:
	for i in count:
		var x := origin + rng.randi_range(0, TILE - 1)
		var y := rng.randi_range(0, TILE - 1)
		var shade := PixelPalette.GRASS_LIGHT if rng.randf() < 0.5 else PixelPalette.GRASS_DARK
		PixelArt.px(atlas, x, y, shade)


static func _add_flowers(atlas: Image, origin: int, rng: RandomNumberGenerator) -> void:
	for i in rng.randi_range(2, 3):
		var x := origin + rng.randi_range(1, TILE - 2)
		var y := rng.randi_range(1, TILE - 3)
		var petal := PixelPalette.CREAM if rng.randf() < 0.5 else PixelPalette.ROSE
		PixelArt.px(atlas, x, y, petal)
		PixelArt.px(atlas, x, y + 1, PixelPalette.GRASS_DARK)


static func _add_pebbles(atlas: Image, origin: int, rng: RandomNumberGenerator) -> void:
	for i in 2:
		var x := origin + rng.randi_range(1, TILE - 3)
		var y := rng.randi_range(1, TILE - 3)
		PixelArt.rect(atlas, Rect2i(x, y, 2, 2), PixelPalette.IRON)
		PixelArt.rect(atlas, Rect2i(x, y + 2, 2, 1), PixelPalette.OUTLINE)


static func _add_dirt_speckle(atlas: Image, origin: int, rng: RandomNumberGenerator) -> void:
	for i in 5:
		var x := origin + rng.randi_range(0, TILE - 1)
		var y := rng.randi_range(0, TILE - 1)
		PixelArt.px(atlas, x, y, PixelPalette.DIRT_LIGHT)


static func _add_dirt_patch(atlas: Image, origin: int, rng: RandomNumberGenerator) -> void:
	var cx := origin + TILE / 2 + rng.randi_range(-1, 1)
	var cy := TILE / 2 + rng.randi_range(-1, 1)
	PixelArt.disc(atlas, cx, cy, 6, PixelPalette.DIRT_DARK)
	PixelArt.disc(atlas, cx, cy - 1, 5, PixelPalette.DIRT_LIGHT)
