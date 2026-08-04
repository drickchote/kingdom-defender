class_name Player
extends CharacterBody2D

const FloatingTextScene := preload("res://game/entities/effects/floating_text.tscn")

@export var move_speed := 200.0
@export var interaction_range := 48.0
## Where the "+N" gather popup appears relative to the gathered node.
@export var gather_popup_offset := Vector2(0, -44)

var _highlight_target: Node2D = null

@onready var _interaction_area: Area2D = $InteractionArea
@onready var _inventory: InventoryComponent = $InventoryComponent
@onready var _visual: PlayerVisual = $Visual

func _ready() -> void:
	var shape := $InteractionArea/CollisionShape2D.shape as CircleShape2D
	shape.radius = interaction_range


func _physics_process(_delta: float) -> void:
	velocity = Input.get_vector("move_left", "move_right", "move_up", "move_down") * move_speed
	move_and_slide()
	_visual.set_move_direction(velocity)
	_update_highlight_target()
	if Input.is_action_just_pressed("interact"):
		_try_gather()


func _try_gather() -> void:
	var target := _find_nearest_gatherable()
	if target == null:
		return
	var gatherable := _get_gatherable_of(target)
	if gatherable == null:
		return
	var granted := gatherable.gather()
	if granted > 0:
		_inventory.add(gatherable.data.resource_type, granted)
		_spawn_gather_popup(target, granted)


func _update_highlight_target() -> void:
	var nearest := _find_nearest_gatherable()
	if nearest == _highlight_target:
		return
	if is_instance_valid(_highlight_target) and _highlight_target.has_method("set_highlighted"):
		_highlight_target.set_highlighted(false)
	_highlight_target = nearest
	if _highlight_target != null and _highlight_target.has_method("set_highlighted"):
		_highlight_target.set_highlighted(true)


func _spawn_gather_popup(target: Node2D, amount: int) -> void:
	var popup: FloatingText = FloatingTextScene.instantiate()
	popup.text = "+%d" % amount
	get_tree().current_scene.add_child(popup)
	popup.global_position = target.global_position + gather_popup_offset


func _find_nearest_gatherable() -> Node2D:
	var nearest: Node2D = null
	var nearest_distance := INF
	for body: Node2D in _interaction_area.get_overlapping_bodies():
		if not body.is_in_group("gatherable"):
			continue
		var distance := global_position.distance_squared_to(body.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = body
	return nearest


func _get_gatherable_of(target: Node2D) -> GatherableComponent:
	if target.has_method("get_gatherable"):
		return target.get_gatherable()
	for child in target.get_children():
		if child is GatherableComponent:
			return child
	return null
