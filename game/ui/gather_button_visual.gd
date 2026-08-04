extends Control
## Purely visual overlay for the interact TouchScreenButton: draws an axe glyph
## and shrinks slightly while the button is held. Ignores all input.

@export var handle_color := Color(0.4, 0.24, 0.1, 1.0)
@export var blade_color := Color(0.93, 0.94, 0.96, 1.0)
@export var handle_width := 5.0
## Glyph center offset from the button center (leaves room for the label below).
@export var glyph_offset := Vector2(0.0, -8.0)
@export_range(0.1, 0.5, 0.01) var glyph_size_ratio := 0.24
@export_range(0.5, 1.0, 0.01) var pressed_scale := 0.92


func _ready() -> void:
	pivot_offset = size * 0.5
	var button := get_parent() as TouchScreenButton
	if button:
		button.pressed.connect(_on_button_pressed)
		button.released.connect(_on_button_released)


func _on_button_pressed() -> void:
	scale = Vector2.ONE * pressed_scale


func _on_button_released() -> void:
	scale = Vector2.ONE


func _draw() -> void:
	var center := size * 0.5 + glyph_offset
	var s := minf(size.x, size.y) * glyph_size_ratio
	var handle_from := center + Vector2(-0.8, 0.9) * s
	var handle_to := center + Vector2(0.55, -0.65) * s
	draw_line(handle_from, handle_to, handle_color, handle_width)
	var blade := PackedVector2Array([
		handle_to + Vector2(-0.55, -0.35) * s,
		handle_to + Vector2(0.45, -0.5) * s,
		handle_to + Vector2(0.65, 0.3) * s,
		handle_to + Vector2(0.05, 0.45) * s,
	])
	draw_colored_polygon(blade, blade_color)
