# src/level/EnemyLootBag.gd
extends Area2D

@export var money_amount: int = 10
@export var loot_items: Array[Dictionary] = []
@export var faction: String = "faction_gang"
@export var bag_texture: Texture2D

var _player_near: bool = false
var _empty: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	label.hide()

	var all_items: Array[Dictionary] = []
	if money_amount > 0:
		var coin: ItemData = load("res://resources/items/coin.tres")
		all_items.append({ "item": coin, "quantity": money_amount })

	for entry in loot_items:
		all_items.append(entry)

	loot_items = all_items

	if bag_texture:
		sprite.texture = bag_texture
	elif faction == "faction_police":
		sprite.texture = load("res://assets/sprites/police_bag.png")
	elif faction == "faction_mercenary":
		sprite.texture = load("res://assets/sprites/mercenary_bag.png")
		sprite.scale = Vector2(0.5, 0.5)
		$CollisionShape2D.shape.radius = 32.0
	else:
		sprite.texture = load("res://assets/sprites/bang_bag.png")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not _empty:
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
	if _empty:
		return
	if get_tree().get_first_node_in_group("container_ui") or get_tree().get_first_node_in_group("inventory_ui"):
		return
	# NPC 对话中不打开战利品
	for npc in get_tree().get_nodes_in_group("npc"):
		if npc.has_method("_is_dialog_active") and npc._is_dialog_active():
			return

	var panel = load("res://src/ui/LootPanel.tscn").instantiate()
	get_tree().current_scene.add_child(panel)
	panel.set_meta("loot_source", self)
	if panel.has_method("open_loot"):
		panel.open_loot(loot_items.duplicate(true))

func mark_empty() -> void:
	_empty = true
	label.hide()
