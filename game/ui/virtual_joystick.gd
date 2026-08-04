extends Control

const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]

@export var radius := 80.0
@export var base_color := Color(1.0, 1.0, 1.0, 0.2)
@export var knob_color := Color(1.0, 1.0, 1.0, 0.55)
@export_range(0.1, 1.0, 0.05) var knob_radius_ratio := 0.45
@export var ring_width := 2.0

@export_group("Pressed State")
## Base fill while the joystick is actively touched (more opaque than the resting hint).
@export var base_pressed_color := Color(1.0, 1.0, 1.0, 0.3)
## Knob fill while the joystick is actively touched.
@export var knob_pressed_color := Color(1.0, 1.0, 1.0, 0.85)

@export_group("Direction Indicator")
## Wedge drawn from the base center toward the knob; alpha scales with deflection.
@export var direction_color := Color(1.0, 0.93, 0.6, 0.45)
@export_range(0.2, 2.0, 0.05) var direction_wedge_angle := 0.9
@export var direction_wedge_segments := 12

@export_group("Resting Hint")
## Faint circle showing where the joystick usually lives while not touched.
@export var show_resting_hint := true
@export var hint_color := Color(1.0, 1.0, 1.0, 0.05)
@export var hint_ring_color := Color(1.0, 1.0, 1.0, 0.14)
## Distance of the hint center from the bottom-left corner of the screen.
@export var hint_offset := Vector2(170.0, 170.0)

var _touch_index := -1
var _origin := Vector2.ZERO
var _knob_offset := Vector2.ZERO


func _ready() -> void:
	resized.connect(queue_redraw)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)


func _exit_tree() -> void:
	if _touch_index != -1:
		_release()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and _touch_index != -1:
		_release()


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if _touch_index != -1:
			return
		if event.position.x >= get_viewport().get_visible_rect().size.x * 0.5:
			return
		_touch_index = event.index
		_origin = event.position
		_knob_offset = Vector2.ZERO
		queue_redraw()
	elif event.index == _touch_index:
		_release()


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index != _touch_index:
		return
	_knob_offset = (event.position - _origin).limit_length(radius)
	_update_actions()
	queue_redraw()


func _release() -> void:
	_touch_index = -1
	_knob_offset = Vector2.ZERO
	for action in MOVE_ACTIONS:
		Input.action_release(action)
	queue_redraw()


func _update_actions() -> void:
	# Raw strengths only; Input.get_vector applies the InputMap deadzone once.
	var strength := _knob_offset / radius
	_apply_axis(clampf(strength.x, -1.0, 1.0), &"move_left", &"move_right")
	_apply_axis(clampf(strength.y, -1.0, 1.0), &"move_up", &"move_down")


func _apply_axis(value: float, negative_action: StringName, positive_action: StringName) -> void:
	if value < 0.0:
		Input.action_release(positive_action)
		Input.action_press(negative_action, -value)
	elif value > 0.0:
		Input.action_release(negative_action)
		Input.action_press(positive_action, value)
	else:
		Input.action_release(negative_action)
		Input.action_release(positive_action)


func _draw() -> void:
	if _touch_index == -1:
		if show_resting_hint:
			_draw_resting_hint()
		return
	draw_circle(_origin, radius, base_pressed_color)
	draw_arc(_origin, radius, 0.0, TAU, 48, knob_pressed_color, ring_width)
	_draw_direction_wedge()
	var deflected := _knob_offset.length_squared() > 0.0
	draw_circle(_origin + _knob_offset, radius * knob_radius_ratio, knob_pressed_color if deflected else knob_color)


func _draw_resting_hint() -> void:
	var hint_center := Vector2(hint_offset.x, size.y - hint_offset.y)
	draw_circle(hint_center, radius, hint_color)
	draw_arc(hint_center, radius, 0.0, TAU, 48, hint_ring_color, ring_width)
	draw_circle(hint_center, radius * knob_radius_ratio, hint_ring_color)


func _draw_direction_wedge() -> void:
	var strength := _knob_offset.length() / radius
	if strength < 0.05:
		return
	var wedge_color := direction_color
	wedge_color.a *= strength
	var angle := _knob_offset.angle()
	var points := PackedVector2Array()
	points.resize(direction_wedge_segments + 2)
	points[0] = _origin
	for i in direction_wedge_segments + 1:
		var a := angle - direction_wedge_angle * 0.5 \
			+ direction_wedge_angle * float(i) / float(direction_wedge_segments)
		points[i + 1] = _origin + Vector2.from_angle(a) * radius
	draw_colored_polygon(points, wedge_color)
