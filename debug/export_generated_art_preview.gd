@tool
extends EditorScript
## Development-only pixel-art preview exporter.
##
## Run from the Godot editor (Script → File → Run) while this script is open.
## Never included in gameplay; writes only under res://debug/generated-art-preview/.
## Does not modify in-game visuals or game/assets source art.

func _run() -> void:
	print("--- Generated art preview export starting ---")
	var dir_err := PreviewPngWriter.ensure_preview_dir()
	if dir_err != OK and dir_err != ERR_ALREADY_EXISTS:
		push_error("Aborting export: could not create preview directory.")
		return

	var ok := 0
	var failed := 0

	var result := _export_player()
	ok += result.ok
	failed += result.failed

	result = _export_trees()
	ok += result.ok
	failed += result.failed

	result = _export_terrain()
	ok += result.ok
	failed += result.failed

	result = _export_effects()
	ok += result.ok
	failed += result.failed

	result = _export_ui()
	ok += result.ok
	failed += result.failed

	print("--- Export finished: %d written, %d failed ---" % [ok, failed])
	if failed > 0:
		push_error("Generated art preview export completed with errors.")


func _export_player() -> Dictionary:
	var ok := 0
	var failed := 0
	for anim in PlayerPreviewArt.ANIMS:
		for facing in PlayerPreviewArt.FACINGS:
			var count := PlayerPreviewArt.frame_count(anim)
			for i in count:
				var name := "player_%s_%s_%02d.png" % [String(anim), String(facing), i]
				if PreviewPngWriter.save(PlayerPreviewArt.frame(anim, facing, i), name) == OK:
					ok += 1
				else:
					failed += 1
			var sheet_name := "player_%s_%s_sheet.png" % [String(anim), String(facing)]
			if PreviewPngWriter.save(PlayerPreviewArt.sheet(anim, facing), sheet_name) == OK:
				ok += 1
			else:
				failed += 1
	return {"ok": ok, "failed": failed}


func _export_trees() -> Dictionary:
	var ok := 0
	var failed := 0
	var stages: Array = [
		TreePreviewArt.Stage.FULL,
		TreePreviewArt.Stage.WORN,
		TreePreviewArt.Stage.SPARSE,
		TreePreviewArt.Stage.NEAR_BARE,
	]
	for variant in range(1, 4):
		for stage in stages:
			var stage_label := TreePreviewArt.stage_name(stage)
			var name := "tree_variant_%02d_%s.png" % [variant, stage_label]
			if PreviewPngWriter.save(TreePreviewArt.canopy(variant, stage), name) == OK:
				ok += 1
			else:
				failed += 1
	if PreviewPngWriter.save(TreePreviewArt.stump(), "tree_stump.png") == OK:
		ok += 1
	else:
		failed += 1
	if PreviewPngWriter.save(TreePreviewArt.shadow(), "tree_shadow.png") == OK:
		ok += 1
	else:
		failed += 1
	if PreviewPngWriter.save(TreePreviewArt.highlight(), "tree_highlight.png") == OK:
		ok += 1
	else:
		failed += 1
	return {"ok": ok, "failed": failed}


func _export_terrain() -> Dictionary:
	var ok := 0
	var failed := 0
	var atlas := GroundTileset.atlas_image()
	if PreviewPngWriter.save(atlas, "terrain_atlas.png") == OK:
		ok += 1
	else:
		failed += 1
	return {"ok": ok, "failed": failed}


func _export_effects() -> Dictionary:
	var ok := 0
	var failed := 0
	if PreviewPngWriter.save(EffectPreviewArt.wood_chip(), "effect_wood_chip.png") == OK:
		ok += 1
	else:
		failed += 1
	return {"ok": ok, "failed": failed}


func _export_ui() -> Dictionary:
	var ok := 0
	var failed := 0
	var items: Array = [
		[UiPreviewArt.wood_icon(), "hud_wood_icon.png"],
		[UiPreviewArt.joystick_base(), "joystick_base.png"],
		[UiPreviewArt.joystick_knob(), "joystick_knob.png"],
		[UiPreviewArt.interact_button(false), "interact_button.png"],
		[UiPreviewArt.interact_button(true), "interact_button_pressed.png"],
		[UiPreviewArt.axe_glyph(), "interact_axe_glyph.png"],
	]
	for item in items:
		if PreviewPngWriter.save(item[0], item[1]) == OK:
			ok += 1
		else:
			failed += 1
	return {"ok": ok, "failed": failed}
