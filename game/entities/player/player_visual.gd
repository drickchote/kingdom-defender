class_name PlayerVisual
extends Node2D
## Procedural top-down character placeholder.
## Drawn facing +X in local space; the whole node rotates toward the movement
## direction. Replace this node with real art later without touching player.gd
## beyond the set_move_direction() call.

@export var body_color := Color(0.2, 0.4, 0.9)
@export var body_outline_color := Color(0.12, 0.24, 0.55)
@export var skin_color := Color(0.9, 0.74, 0.58)
@export var hair_color := Color(0.32, 0.2, 0.1)
@export var shadow_color := Color(0.0, 0.0, 0.0, 0.18)
@export var body_radius := 12.0
## How fast the visual turns toward the movement direction (higher = snappier).
@export var turn_speed := 14.0

# Face down at spawn.
var _facing := PI / 2


func _ready() -> void:
	rotation = _facing


func _process(delta: float) -> void:
	rotation = lerp_angle(rotation, _facing, minf(turn_speed * delta, 1.0))


## Called by the player script every physics frame with the current velocity.
func set_move_direction(direction: Vector2) -> void:
	if direction.length_squared() > 0.01:
		_facing = direction.angle()


func _draw() -> void:
	# Ground shadow (circular, so rotation is invisible on it).
	draw_circle(Vector2.ZERO, body_radius + 2.0, shadow_color)
	# Shoulders/torso: ellipse wider perpendicular to the facing direction.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.75, 1.0))
	draw_circle(Vector2.ZERO, body_radius, body_outline_color)
	draw_circle(Vector2.ZERO, body_radius - 1.5, body_color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Hands held forward; they signal the facing direction.
	var hand_offset := body_radius * 0.62
	draw_circle(Vector2(hand_offset, -body_radius * 0.62), 3.0, skin_color)
	draw_circle(Vector2(hand_offset, body_radius * 0.62), 3.0, skin_color)
	# Head: skin circle nudged forward, hair covering the back of the head,
	# leaving a sliver of face visible at the front.
	draw_circle(Vector2(2.0, 0.0), 5.5, skin_color)
	draw_circle(Vector2(-0.5, 0.0), 5.0, hair_color)
