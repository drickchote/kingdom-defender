extends Control

@export var button_margin := 24.0

@onready var _interact_button: TouchScreenButton = $InteractButton


func _ready() -> void:
	get_viewport().size_changed.connect(_position_interact_button)
	_position_interact_button()


func _position_interact_button() -> void:
	var canvas_size := get_viewport().get_visible_rect().size
	var insets := _safe_area_insets()
	var button_size := _interact_button.texture_normal.get_size()
	_interact_button.position = Vector2(
		canvas_size.x - button_size.x - maxf(button_margin, insets.z),
		canvas_size.y - button_size.y - maxf(button_margin, insets.w)
	)


func _safe_area_insets() -> Vector4:
	var window_size := Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return Vector4.ZERO
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var stretch_scale := get_viewport().get_visible_rect().size / window_size
	return Vector4(
		maxf(safe.position.x, 0.0) * stretch_scale.x,
		maxf(safe.position.y, 0.0) * stretch_scale.y,
		maxf(window_size.x - safe.end.x, 0.0) * stretch_scale.x,
		maxf(window_size.y - safe.end.y, 0.0) * stretch_scale.y
	)
