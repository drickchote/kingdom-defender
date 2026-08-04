class_name PlayerPreviewArt
## Debug-only top-down villager frames for the art preview exporter.
## Not wired into gameplay visuals.

const FRAME_W := 32
const FRAME_H := 40

const ANIMS: Array[StringName] = [&"idle", &"walk", &"gather"]
const FACINGS: Array[StringName] = [&"down", &"up", &"side", &"left"]
const FRAME_COUNTS := {
	&"idle": 2,
	&"walk": 4,
	&"gather": 4,
}


static func frame_count(anim: StringName) -> int:
	return int(FRAME_COUNTS.get(anim, 0))


static func frame(anim: StringName, facing: StringName, index: int) -> Image:
	var count := frame_count(anim)
	if count <= 0:
		push_error("PlayerPreviewArt: unknown anim '%s'" % String(anim))
		return PixelArt.create(FRAME_W, FRAME_H)
	index = clampi(index, 0, count - 1)
	if facing == &"left":
		return PixelArt.mirrored_h(_paint(anim, &"side", index))
	if facing != &"down" and facing != &"up" and facing != &"side":
		push_error("PlayerPreviewArt: unknown facing '%s'" % String(facing))
		facing = &"down"
	return _paint(anim, facing, index)


static func frames(anim: StringName, facing: StringName) -> Array[Image]:
	var out: Array[Image] = []
	for i in frame_count(anim):
		out.append(frame(anim, facing, i))
	return out


static func sheet(anim: StringName, facing: StringName) -> Image:
	var count := frame_count(anim)
	var strip := PixelArt.create(FRAME_W * count, FRAME_H)
	for i in count:
		var fr := frame(anim, facing, i)
		strip.blit_rect(fr, Rect2i(0, 0, FRAME_W, FRAME_H), Vector2i(i * FRAME_W, 0))
	return strip


static func _paint(anim: StringName, facing: StringName, index: int) -> Image:
	var img := PixelArt.create(FRAME_W, FRAME_H)
	var bob := 0
	if anim == &"idle" and index == 1:
		bob = 1
	var leg_phase := index % 2
	if anim == &"walk":
		leg_phase = index % 4
	var arm_raise := 0
	if anim == &"gather":
		arm_raise = mini(index, 2)

	# Soft ground contact shadow (not the separate shadow asset).
	PixelArt.disc(img, 16, 36, 6, PixelPalette.SHADOW)
	PixelArt.disc(img, 16, 36, 4, Color(0, 0, 0, 0.12))

	match facing:
		&"down":
			_paint_down(img, bob, leg_phase, arm_raise, anim)
		&"up":
			_paint_up(img, bob, leg_phase, arm_raise, anim)
		&"side":
			_paint_side(img, bob, leg_phase, arm_raise, anim)
	PixelArt.outline(img, PixelPalette.OUTLINE)
	return img


static func _paint_down(img: Image, bob: int, leg_phase: int, arm_raise: int, anim: StringName) -> void:
	var y := 10 + bob
	# Boots
	var left_boot := Vector2i(12, 32)
	var right_boot := Vector2i(18, 32)
	if anim == &"walk":
		if leg_phase == 0 or leg_phase == 1:
			left_boot.y = 31
			right_boot.y = 33
		elif leg_phase == 2 or leg_phase == 3:
			left_boot.y = 33
			right_boot.y = 31
	PixelArt.rect(img, Rect2i(left_boot.x, left_boot.y, 4, 3), PixelPalette.BOOTS)
	PixelArt.rect(img, Rect2i(right_boot.x, right_boot.y, 4, 3), PixelPalette.BOOTS)
	# Tunic body
	PixelArt.rect(img, Rect2i(11, y + 10, 10, 12), PixelPalette.TUNIC)
	PixelArt.rect(img, Rect2i(11, y + 16, 10, 4), PixelPalette.TUNIC_DARK)
	# Arms / hands
	var hand_y := y + 14 - arm_raise * 2
	if anim == &"gather" and arm_raise >= 2:
		# Chop: both hands forward
		PixelArt.disc(img, 12, hand_y - 2, 2, PixelPalette.SKIN)
		PixelArt.disc(img, 20, hand_y - 2, 2, PixelPalette.SKIN)
	else:
		PixelArt.disc(img, 10, hand_y, 2, PixelPalette.SKIN)
		PixelArt.disc(img, 22, hand_y, 2, PixelPalette.SKIN)
	# Head
	PixelArt.disc(img, 16, y + 5, 5, PixelPalette.SKIN)
	PixelArt.disc(img, 16, y + 3, 5, PixelPalette.HAIR)
	PixelArt.disc(img, 16, y + 6, 3, PixelPalette.SKIN)


static func _paint_up(img: Image, bob: int, leg_phase: int, arm_raise: int, anim: StringName) -> void:
	var y := 10 + bob
	var left_boot := Vector2i(12, 32)
	var right_boot := Vector2i(18, 32)
	if anim == &"walk":
		if leg_phase == 0 or leg_phase == 1:
			left_boot.y = 31
			right_boot.y = 33
		else:
			left_boot.y = 33
			right_boot.y = 31
	PixelArt.rect(img, Rect2i(left_boot.x, left_boot.y, 4, 3), PixelPalette.BOOTS)
	PixelArt.rect(img, Rect2i(right_boot.x, right_boot.y, 4, 3), PixelPalette.BOOTS)
	PixelArt.rect(img, Rect2i(11, y + 10, 10, 12), PixelPalette.TUNIC)
	PixelArt.rect(img, Rect2i(11, y + 16, 10, 4), PixelPalette.TUNIC_DARK)
	var hand_y := y + 14 - arm_raise * 2
	PixelArt.disc(img, 10, hand_y, 2, PixelPalette.SKIN)
	PixelArt.disc(img, 22, hand_y, 2, PixelPalette.SKIN)
	# Hair covers face from behind
	PixelArt.disc(img, 16, y + 5, 5, PixelPalette.HAIR)
	PixelArt.disc(img, 16, y + 3, 4, PixelPalette.HAIR)


static func _paint_side(img: Image, bob: int, leg_phase: int, arm_raise: int, anim: StringName) -> void:
	var y := 10 + bob
	# Boots (overlapping profile)
	var back_boot_y := 32
	var front_boot_y := 32
	if anim == &"walk":
		back_boot_y = 31 if (leg_phase % 2) == 0 else 33
		front_boot_y = 33 if (leg_phase % 2) == 0 else 31
	PixelArt.rect(img, Rect2i(13, back_boot_y, 4, 3), PixelPalette.BOOTS)
	PixelArt.rect(img, Rect2i(17, front_boot_y, 4, 3), PixelPalette.BOOTS)
	PixelArt.rect(img, Rect2i(12, y + 10, 9, 12), PixelPalette.TUNIC)
	PixelArt.rect(img, Rect2i(12, y + 16, 9, 4), PixelPalette.TUNIC_DARK)
	# Forward arm
	var hand := Vector2i(24, y + 14)
	if anim == &"gather":
		hand = Vector2i(24 + arm_raise, y + 12 - arm_raise * 3)
	elif anim == &"walk":
		hand.x += 1 if (leg_phase % 2) == 0 else -1
		hand.y += 1 if (leg_phase % 2) == 0 else -1
	PixelArt.disc(img, hand.x, hand.y, 2, PixelPalette.SKIN)
	# Head profile (face to the right)
	PixelArt.disc(img, 18, y + 5, 5, PixelPalette.SKIN)
	PixelArt.disc(img, 16, y + 4, 5, PixelPalette.HAIR)
	PixelArt.disc(img, 20, y + 6, 2, PixelPalette.SKIN)
