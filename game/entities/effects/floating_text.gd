class_name FloatingText
extends Node2D
## Small world-space text popup ("+1") that rises, fades out and frees itself.
## Set `text` before adding to the tree; spawn via the scene:
## res://game/entities/effects/floating_text.tscn

@export var rise_distance := 28.0
@export var duration := 0.7
@export var text_color := Color(1.0, 0.97, 0.85)

var text := "+1"

@onready var _label: Label = $Label

func _ready() -> void:
	_label.text = text
	_label.modulate = text_color
	var tween := create_tween()
	tween.tween_property(self, "position:y", -rise_distance, duration) \
		.as_relative().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate:a", 0.0, duration) \
		.set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)
