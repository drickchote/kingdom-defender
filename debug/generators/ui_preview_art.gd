class_name UiPreviewArt
## Debug-only HUD / touch-control textures for the art preview exporter.
## Not wired into gameplay visuals.

static func wood_icon() -> Image:
	var img := PixelArt.create(32, 32)
	PixelArt.rect(img, Rect2i(6, 12, 22, 10), PixelPalette.BARK_LIGHT)
	PixelArt.rect(img, Rect2i(6, 18, 22, 4), PixelPalette.BARK_DARK)
	PixelArt.disc(img, 6, 16, 6, PixelPalette.CREAM)
	PixelArt.disc(img, 6, 16, 4, PixelPalette.PLANK_DARK)
	PixelArt.disc(img, 6, 16, 2, PixelPalette.BARK_DARK)
	PixelArt.outline(img, PixelPalette.OUTLINE)
	return img


static func joystick_base() -> Image:
	var img := PixelArt.create(160, 160)
	var c := Color(PixelPalette.PLANK_LIGHT, 0.35)
	var rim := Color(PixelPalette.OUTLINE, 0.55)
	_ring(img, 80, 80, 72, 78, c)
	_dashed_ring(img, 80, 80, 76, rim)
	return img


static func joystick_knob() -> Image:
	var img := PixelArt.create(72, 72)
	PixelArt.disc(img, 36, 36, 28, Color(PixelPalette.PLANK_DARK, 0.55))
	PixelArt.disc(img, 36, 36, 24, Color(PixelPalette.PLANK_LIGHT, 0.7))
	PixelArt.disc(img, 30, 30, 8, Color(PixelPalette.CREAM, 0.45))
	PixelArt.outline(img, Color(PixelPalette.OUTLINE, 0.8))
	return img


static func interact_button(pressed: bool) -> Image:
	var img := PixelArt.create(96, 96)
	var fill := PixelPalette.PLANK_LIGHT if not pressed else PixelPalette.PLANK_DARK
	var rim := PixelPalette.OUTLINE
	# Soft outer shadow
	PixelArt.disc(img, 50, 52, 40, Color(0, 0, 0, 0.22))
	PixelArt.disc(img, 48, 48, 38, fill)
	PixelArt.disc(img, 48, 48, 34, Color(fill.lightened(0.08 if not pressed else -0.05), 1.0))
	_ring(img, 48, 48, 36, 38, rim)
	# Nested axe hint (blend so transparent glyph pixels do not punch holes).
	var axe := axe_glyph()
	img.blend_rect(axe, Rect2i(0, 0, 48, 48), Vector2i(24, 16))
	return img


static func axe_glyph() -> Image:
	var img := PixelArt.create(48, 48)
	# Handle
	for i in 22:
		var t := float(i) / 21.0
		var x := int(lerpf(12, 30, t))
		var y := int(lerpf(34, 14, t))
		PixelArt.rect(img, Rect2i(x, y, 3, 3), PixelPalette.BARK_DARK)
	# Blade
	var blade := PackedVector2Array([
		Vector2(28, 10), Vector2(40, 12), Vector2(38, 22), Vector2(28, 20),
	])
	_fill_poly(img, blade, PixelPalette.IRON)
	PixelArt.px(img, 36, 13, PixelPalette.CREAM)
	PixelArt.outline(img, PixelPalette.OUTLINE)
	return img


static func _ring(img: Image, cx: int, cy: int, r_inner: int, r_outer: int, c: Color) -> void:
	var r2_out := r_outer * r_outer
	var r2_in := r_inner * r_inner
	for y in range(cy - r_outer, cy + r_outer + 1):
		for x in range(cx - r_outer, cx + r_outer + 1):
			var d := (x - cx) * (x - cx) + (y - cy) * (y - cy)
			if d <= r2_out and d >= r2_in:
				PixelArt.px(img, x, y, c)


static func _dashed_ring(img: Image, cx: int, cy: int, radius: int, c: Color) -> void:
	for a in 48:
		if (a % 4) >= 2:
			continue
		var ang := TAU * float(a) / 48.0
		var x := cx + int(round(cos(ang) * radius))
		var y := cy + int(round(sin(ang) * radius))
		PixelArt.px(img, x, y, c)
		PixelArt.px(img, x + 1, y, c)


static func _fill_poly(img: Image, points: PackedVector2Array, c: Color) -> void:
	# Simple scan-fill bounding box for the small axe blade.
	var min_x := 999
	var min_y := 999
	var max_x := -999
	var max_y := -999
	for p in points:
		min_x = mini(min_x, int(p.x))
		min_y = mini(min_y, int(p.y))
		max_x = maxi(max_x, int(p.x))
		max_y = maxi(max_y, int(p.y))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), points):
				PixelArt.px(img, x, y, c)
