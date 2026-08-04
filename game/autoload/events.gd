extends Node

signal inventory_changed(resource_type: StringName, new_amount: int)
signal resource_node_depleted(node: Node2D)
