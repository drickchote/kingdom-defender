class_name PreviewPngWriter
## Writes PNG previews only under res://debug/generated-art-preview/.
## Editor/debug use only — never call from gameplay.

const PREVIEW_RES_DIR := "res://debug/generated-art-preview"


static func ensure_preview_dir() -> Error:
	var abs_dir := ProjectSettings.globalize_path(PREVIEW_RES_DIR)
	var err := DirAccess.make_dir_recursive_absolute(abs_dir)
	if err != OK and err != ERR_ALREADY_EXISTS:
		push_error("PreviewPngWriter: failed to create %s (%s)" % [PREVIEW_RES_DIR, error_string(err)])
		return err
	return OK


static func save(image: Image, file_name: String) -> Error:
	if image == null:
		push_error("PreviewPngWriter: null image for '%s'" % file_name)
		return ERR_INVALID_PARAMETER
	if file_name.is_empty() or file_name.contains("..") or file_name.contains("/") or file_name.contains("\\"):
		push_error("PreviewPngWriter: refused unsafe file name '%s'" % file_name)
		return ERR_INVALID_PARAMETER
	var res_path := "%s/%s" % [PREVIEW_RES_DIR, file_name]
	if not _is_under_preview_dir(res_path):
		push_error("PreviewPngWriter: refused write outside preview dir: %s" % res_path)
		return ERR_FILE_CANT_WRITE
	var abs_path := ProjectSettings.globalize_path(res_path)
	var err := image.save_png(abs_path)
	if err != OK:
		push_error("PreviewPngWriter: save_png failed for %s (%s)" % [res_path, error_string(err)])
		return err
	print("Exported: ", res_path)
	return OK


static func _is_under_preview_dir(res_path: String) -> bool:
	var normalized := res_path.replace("\\", "/")
	var prefix := PREVIEW_RES_DIR + "/"
	return normalized.begins_with(prefix) and normalized.length() > prefix.length()
