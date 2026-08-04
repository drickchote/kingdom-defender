extends Control

@export var min_margin := 16
## Peak scale applied to the wood panel when wood is collected.
@export_range(1.0, 2.0, 0.01) var pulse_scale := 1.2
## Seconds the pulse takes to settle back to normal size.
@export_range(0.05, 1.0, 0.01) var pulse_duration := 0.3

@onready var _safe_margin: MarginContainer = $SafeAreaMargin
@onready var _wood_panel: PanelContainer = $SafeAreaMargin/WoodPanel
@onready var _wood_label: Label = $SafeAreaMargin/WoodPanel/ResourceRow/WoodLabel

var _wood_amount := 0
var _pulse_tween: Tween


func _ready() -> void:
	Events.inventory_changed.connect(_on_inventory_changed)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func _on_inventory_changed(resource_type: StringName, new_amount: int) -> void:
	if resource_type != &"wood":
		return
	var increased := new_amount > _wood_amount
	_wood_amount = new_amount
	_wood_label.text = "Wood: %d" % new_amount
	if increased:
		_pulse_wood_panel()


func _pulse_wood_panel() -> void:
	if _pulse_tween and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_wood_panel.pivot_offset = _wood_panel.size * 0.5
	_wood_panel.scale = Vector2.ONE * pulse_scale
	_pulse_tween = create_tween()
	_pulse_tween.tween_property(_wood_panel, "scale", Vector2.ONE, pulse_duration) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _apply_safe_area() -> void:
	var insets := _safe_area_insets()
	_safe_margin.add_theme_constant_override("margin_left", maxi(min_margin, int(ceilf(insets.x))))
	_safe_margin.add_theme_constant_override("margin_top", maxi(min_margin, int(ceilf(insets.y))))
	_safe_margin.add_theme_constant_override("margin_right", maxi(min_margin, int(ceilf(insets.z))))
	_safe_margin.add_theme_constant_override("margin_bottom", maxi(min_margin, int(ceilf(insets.w))))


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
