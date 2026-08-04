class_name InventoryComponent
extends Node

var _counts: Dictionary = {}

func add(resource_type: StringName, amount: int) -> void:
	var new_total: int = _counts.get(resource_type, 0) + amount
	_counts[resource_type] = new_total
	Events.inventory_changed.emit(resource_type, new_total)


func get_amount(resource_type: StringName) -> int:
	return _counts.get(resource_type, 0)
