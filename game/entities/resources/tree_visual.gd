class_name TreeVisual
extends Node2D
## Procedural top-down tree placeholder: layered canopy circles with shading,
## per-instance hue/scale variation, a depletion state (shrinking, discoloring
## canopy, then a stump), an in-range highlight ring, and a gather shake.
## Replace this node with real art later; the tree script only calls
## set_fullness(), set_depleted(), set_highlighted() and play_gather_shake().

@export_group("Canopy")
@export var canopy_radius := 24.0
@export var canopy_offset := Vector2(0, -4)
@export var canopy_shade_color := Color(0.09, 0.42, 0.11)
@export var canopy_base_color := Color(0.13, 0.55, 0.13)
@export var canopy_highlight_color := Color(0.32, 0.66, 0.24)
@export var canopy_depleted_color := Color(0.45, 0.42, 0.18)
## Canopy scale when one gather away from depletion (matches old behavior).
@export var canopy_min_scale := 0.4

@export_group("Trunk and stump")
@export var trunk_color := Color(0.45, 0.3, 0.15)
@export var stump_color := Color(0.35, 0.25, 0.15)
@export var stump_ring_color := Color(0.6, 0.47, 0.3)
@export var shadow_color := Color(0.0, 0.0, 0.0, 0.16)

@export_group("Per-instance variation")
## Max random hue shift (0..1 hue range) applied to canopy colors.
@export var hue_variation := 0.035
## Max random uniform scale deviation, e.g. 0.12 = +/-12%.
@export var scale_variation := 0.12

@export_group("Highlight")
@export var highlight_ring_color := Color(1.0, 0.95, 0.6, 0.9)
@export var highlight_ring_width := 2.5
@export var highlight_pulse_speed := 6.0

@export_group("Gather shake")
@export var shake_duration := 0.25
@export var shake_rotation := 0.07
@export var shake_scale_punch := 1.08

var _fullness := 1.0
var _depleted := false
var _highlighted := false
var _hue_offset := 0.0
var _base_scale := Vector2.ONE
var _pulse_time := 0.0
var _shake_tween: Tween


func _ready() -> void:
	_hue_offset = randf_range(-hue_variation, hue_variation)
	_base_scale = Vector2.ONE * (1.0 + randf_range(-scale_variation, scale_variation))
	scale = _base_scale
	set_process(false)


func _process(delta: float) -> void:
	# Only runs while highlighted, to animate the ring pulse.
	_pulse_time += delta
	queue_redraw()


func set_fullness(ratio: float) -> void:
	_fullness = clampf(ratio, 0.0, 1.0)
	queue_redraw()


func set_depleted() -> void:
	_depleted = true
	set_highlighted(false)
	queue_redraw()


func set_highlighted(on: bool) -> void:
	var next := on and not _depleted
	if next == _highlighted:
		return
	_highlighted = next
	_pulse_time = 0.0
	set_process(_highlighted)
	queue_redraw()


func play_gather_shake() -> void:
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	rotation = 0.0
	scale = _base_scale
	_shake_tween = create_tween()
	_shake_tween.tween_property(self, "rotation", shake_rotation, shake_duration * 0.3)
	_shake_tween.parallel().tween_property(self, "scale", _base_scale * shake_scale_punch, shake_duration * 0.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_shake_tween.chain().tween_property(self, "rotation", -shake_rotation * 0.7, shake_duration * 0.3)
	_shake_tween.chain().tween_property(self, "rotation", 0.0, shake_duration * 0.4)
	_shake_tween.parallel().tween_property(self, "scale", _base_scale, shake_duration * 0.4) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _draw() -> void:
	if _depleted:
		_draw_stump()
	else:
		_draw_canopy()


func _draw_stump() -> void:
	draw_circle(Vector2(2, 5), 10.0, shadow_color)
	draw_circle(Vector2(0, 2), 9.0, stump_color)
	draw_circle(Vector2(0, 2), 6.0, stump_ring_color)
	draw_circle(Vector2(0, 2), 3.0, stump_color)


func _draw_canopy() -> void:
	var radius := canopy_radius * lerpf(canopy_min_scale, 1.0, _fullness)
	draw_circle(canopy_offset + Vector2(4, 6), radius, shadow_color)
	# Trunk peeks out below the canopy as it shrinks.
	draw_circle(Vector2(0, 4), 5.0, trunk_color)
	draw_circle(canopy_offset, radius, _canopy_layer_color(canopy_shade_color))
	draw_circle(canopy_offset + Vector2(-radius, -radius) * 0.08, radius * 0.9,
		_canopy_layer_color(canopy_base_color))
	draw_circle(canopy_offset + Vector2(-radius, -radius) * 0.3, radius * 0.45,
		_canopy_layer_color(canopy_highlight_color))
	if _highlighted:
		var ring := highlight_ring_color
		ring.a *= 0.55 + 0.45 * sin(_pulse_time * highlight_pulse_speed)
		draw_arc(canopy_offset, radius + 5.0, 0.0, TAU, 48, ring, highlight_ring_width, true)


func _canopy_layer_color(layer: Color) -> Color:
	var varied := Color.from_hsv(fmod(layer.h + _hue_offset + 1.0, 1.0), layer.s, layer.v, layer.a)
	return canopy_depleted_color.lerp(varied, _fullness)
