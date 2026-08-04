class_name GatherableTree
extends StaticBody2D

@onready var _gatherable: GatherableComponent = $GatherableComponent
@onready var _visual: TreeVisual = $Visual
@onready var _chips: CPUParticles2D = $Chips

func _ready() -> void:
	_gatherable.amount_changed.connect(_on_amount_changed)
	_gatherable.depleted.connect(_on_depleted)


func get_gatherable() -> GatherableComponent:
	return _gatherable


## Called by the player when this tree becomes / stops being the nearest
## gatherable target in interaction range.
func set_highlighted(on: bool) -> void:
	_visual.set_highlighted(on and not _gatherable.is_depleted())


func _on_amount_changed(remaining: int, total: int) -> void:
	_visual.set_fullness(float(remaining) / float(total))
	_visual.play_gather_shake()
	_chips.restart()


func _on_depleted() -> void:
	remove_from_group("gatherable")
	_visual.set_depleted()
