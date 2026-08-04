class_name GatherableComponent
extends Node

signal amount_changed(remaining: int, total: int)
signal depleted

@export var data: ResourceNodeData

var remaining: int = 0

func _ready() -> void:
	remaining = data.total_amount


func is_depleted() -> bool:
	return remaining <= 0


func gather() -> int:
	if remaining <= 0:
		return 0
	var granted := mini(data.amount_per_gather, remaining)
	remaining -= granted
	amount_changed.emit(remaining, data.total_amount)
	if remaining == 0:
		depleted.emit()
		Events.resource_node_depleted.emit(owner)
	return granted
