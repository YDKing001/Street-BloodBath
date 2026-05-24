# src/inventory/InteractableContainer.gd
extends Area2D

@export var container_name: String = "容器"
@export var contents: Array[Dictionary] = []  # each: { "item": ItemData, "quantity": int }
@export var one_shot: bool = true

var _player_near: bool = false

@onready var label: Label = $Label

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	label.hide()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		label.show()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = false
		label.hide()

func _process(_delta: float) -> void:
	if _player_near and Input.is_action_just_pressed("interact"):
		interact()

func interact() -> void:
	if contents.is_empty():
		return
	if get_tree().get_first_node_in_group("container_ui") or get_tree().get_first_node_in_group("inventory_ui"):
		return
	var container_ui: PackedScene = preload("res://src/ui/ContainerUI.tscn")
	var ui: CanvasLayer = container_ui.instantiate()
	get_tree().current_scene.add_child(ui)
	ui.open(self)

func remove_item(index: int) -> void:
	if index < 0 or index >= contents.size():
		return
	contents.remove_at(index)
	if contents.is_empty() and one_shot:
		queue_free()
