class_name PixelArt
## Static drawing helpers for building pixel-art Images at load time.
## All coordinates are logical pixels; callers scale the resulting textures
## in the scene tree (1 logical px = 2 world units).

static func create(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


static func px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func rect(img: Image, r: Rect2i, c: Color) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			px(img, x, y, c)


## Filled circle using the integer midpoint criterion (x^2 + y^2 <= r^2).
static func disc(img: Image, cx: int, cy: int, radius: int, c: Color) -> void:
	var r2 := radius * radius
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			if x * x + y * y <= r2:
				px(img, cx + x, cy + y, c)


## Draws a 1-px outline of color `c` on every transparent pixel that touches
## an opaque pixel (4-connected).
static func outline(img: Image, c: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var src := img.duplicate() as Image
	var neighbors: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	]
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for offset in neighbors:
				var nx := x + offset.x
				var ny := y + offset.y
				if nx >= 0 and ny >= 0 and nx < w and ny < h \
						and src.get_pixel(nx, ny).a > 0.0:
					img.set_pixel(x, y, c)
					break


static func mirrored_h(img: Image) -> Image:
	var out := img.duplicate() as Image
	out.flip_x()
	return out


static func texture(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)
