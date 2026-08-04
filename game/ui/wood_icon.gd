extends Control
## Procedurally drawn wood-log icon for the HUD resource row. Purely visual.

@export var bark_color := Color(0.45, 0.3, 0.15, 1.0)
@export var bark_shadow_color := Color(0.35, 0.22, 0.1, 1.0)
@export var cut_face_color := Color(0.84, 0.68, 0.44, 1.0)
@export var ring_color := Color(0.6, 0.44, 0.26, 1.0)


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var s := size
	# Log body lying horizontally, with a darker underside stripe.
	var body := Rect2(s.x * 0.16, s.y * 0.28, s.x * 0.76, s.y * 0.44)
	draw_rect(body, bark_color)
	draw_rect(
		Rect2(body.position + Vector2(0.0, body.size.y * 0.6), Vector2(body.size.x, body.size.y * 0.4)),
		bark_shadow_color
	)
	# Cut face with growth rings on the left end.
	var cut_center := Vector2(s.x * 0.16, s.y * 0.5)
	var cut_radius := s.y * 0.25
	draw_circle(cut_center, cut_radius, cut_face_color)
	draw_arc(cut_center, cut_radius, 0.0, TAU, 24, ring_color, 1.5)
	draw_arc(cut_center, cut_radius * 0.55, 0.0, TAU, 20, ring_color, 1.0)
	draw_circle(cut_center, cut_radius * 0.18, ring_color)
