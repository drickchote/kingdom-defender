class_name TreePreviewArt
## Debug-only top-down tree frames for the art preview exporter.
## Not wired into gameplay visuals.

const CANVAS := 48

enum Stage { FULL, WORN, SPARSE, NEAR_BARE }

const STAGE_NAMES := {
	Stage.FULL: "full",
	Stage.WORN: "worn",
	Stage.SPARSE: "sparse",
	Stage.NEAR_BARE: "near_bare",
}


static func stage_name(stage: Stage) -> String:
	return String(STAGE_NAMES[stage])


static func canopy(variant: int, stage: Stage) -> Image:
	variant = clampi(variant, 1, 3)
	var img := PixelArt.create(CANVAS, CANVAS)
	var foliage := _foliage_colors(variant)
	var fullness := _fullness_for(stage)
	_paint_shadow_blob(img, 28, 34, int(10 * fullness) + 4)
	_paint_trunk(img, fullness)
	_paint_foliage(img, variant, fullness, foliage)
	PixelArt.outline(img, PixelPalette.OUTLINE)
	return img


static func stump() -> Image:
	var img := PixelArt.create(CANVAS, CANVAS)
	_paint_shadow_blob(img, 26, 30, 8)
	PixelArt.disc(img, 24, 28, 8, PixelPalette.BARK_DARK)
	PixelArt.disc(img, 24, 27, 7, PixelPalette.BARK_LIGHT)
	PixelArt.disc(img, 24, 27, 5, PixelPalette.CREAM)
	PixelArt.disc(img, 24, 27, 3, PixelPalette.PLANK_DARK)
	PixelArt.disc(img, 24, 27, 1, PixelPalette.BARK_DARK)
	PixelArt.outline(img, PixelPalette.OUTLINE)
	return img


static func shadow() -> Image:
	var img := PixelArt.create(CANVAS, CANVAS)
	_paint_shadow_blob(img, 26, 34, 14)
	return img


static func highlight() -> Image:
	var img := PixelArt.create(CANVAS, CANVAS)
	var c := PixelPalette.HIGHLIGHT
	# Corner brackets
	_bracket(img, 6, 6, c)
	_bracket(img, 42, 6, c, true, false)
	_bracket(img, 6, 42, c, false, true)
	_bracket(img, 42, 42, c, true, true)
	return img


static func _fullness_for(stage: Stage) -> float:
	match stage:
		Stage.FULL:
			return 1.0
		Stage.WORN:
			return 0.75
		Stage.SPARSE:
			return 0.5
		Stage.NEAR_BARE:
			return 0.28
	return 1.0


static func _foliage_colors(variant: int) -> Dictionary:
	var hue_shift := 0.0
	match variant:
		1:
			hue_shift = 0.0
		2:
			hue_shift = 0.03
		3:
			hue_shift = -0.03
	return {
		"dark": _shift_hue(PixelPalette.FOLIAGE_DARK, hue_shift),
		"mid": _shift_hue(PixelPalette.FOLIAGE_MID, hue_shift),
		"light": _shift_hue(PixelPalette.FOLIAGE_LIGHT, hue_shift),
	}


static func _shift_hue(c: Color, amount: float) -> Color:
	return Color.from_hsv(fmod(c.h + amount + 1.0, 1.0), c.s, c.v, c.a)


static func _paint_shadow_blob(img: Image, cx: int, cy: int, radius: int) -> void:
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			var rx := float(x) / float(maxi(radius, 1))
			var ry := float(y) / float(maxi(int(radius * 0.55), 1))
			if rx * rx + ry * ry <= 1.0:
				PixelArt.px(img, cx + x, cy + y, PixelPalette.SHADOW)


static func _paint_trunk(img: Image, fullness: float) -> void:
	var height := 10 + int((1.0 - fullness) * 6.0)
	var top := 28 - height
	PixelArt.rect(img, Rect2i(22, top, 5, height), PixelPalette.BARK_DARK)
	PixelArt.rect(img, Rect2i(23, top, 2, height), PixelPalette.BARK_LIGHT)


static func _paint_foliage(img: Image, variant: int, fullness: float, colors: Dictionary) -> void:
	var cx := 24
	var cy := 18
	var base_r := int(14.0 * lerpf(0.45, 1.0, fullness))
	match variant:
		1: # Round
			PixelArt.disc(img, cx, cy + 2, base_r, colors.dark)
			PixelArt.disc(img, cx - 2, cy, int(base_r * 0.9), colors.mid)
			PixelArt.disc(img, cx - 5, cy - 4, int(base_r * 0.45), colors.light)
		2: # Tall
			PixelArt.disc(img, cx, cy + 4, int(base_r * 0.85), colors.dark)
			PixelArt.disc(img, cx, cy - 2, base_r, colors.mid)
			PixelArt.disc(img, cx - 3, cy - 8, int(base_r * 0.4), colors.light)
		3: # Lumpy two-lobe
			PixelArt.disc(img, cx - 5, cy + 1, int(base_r * 0.8), colors.dark)
			PixelArt.disc(img, cx + 5, cy, int(base_r * 0.75), colors.dark)
			PixelArt.disc(img, cx, cy - 2, int(base_r * 0.7), colors.mid)
			PixelArt.disc(img, cx - 6, cy - 5, int(base_r * 0.35), colors.light)
	# Browning as foliage thins
	if fullness < 0.6:
		var brown := PixelPalette.DIRT_LIGHT
		var speckles := int((1.0 - fullness) * 18.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 1000 + variant * 17 + int(fullness * 100.0)
		for i in speckles:
			var x := rng.randi_range(cx - base_r, cx + base_r)
			var y := rng.randi_range(cy - base_r, cy + base_r)
			if img.get_pixel(x, y).a > 0.0:
				PixelArt.px(img, x, y, brown)


static func _bracket(img: Image, x: int, y: int, c: Color, flip_x := false, flip_y := false) -> void:
	var dx := -1 if flip_x else 1
	var dy := -1 if flip_y else 1
	for i in 5:
		PixelArt.px(img, x + i * dx, y, c)
		PixelArt.px(img, x, y + i * dy, c)
