class_name EffectPreviewArt
## Debug-only gathering effect textures for the art preview exporter.
## Not wired into gameplay visuals.

static func wood_chip() -> Image:
	var img := PixelArt.create(8, 8)
	PixelArt.rect(img, Rect2i(2, 2, 4, 4), PixelPalette.BARK_LIGHT)
	PixelArt.rect(img, Rect2i(2, 5, 4, 1), PixelPalette.BARK_DARK)
	PixelArt.px(img, 3, 3, PixelPalette.CREAM)
	PixelArt.outline(img, PixelPalette.OUTLINE)
	return img
