# src/level/LootDrop.gd
extends Area2D

@export var money_amount: int = 10

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	label.text = "$%d" % money_amount
	label.hide()

func _process(_delta: float) -> void:
	if label.visible:
		label.global_position = global_position + Vector2(-8, -20)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("add_money"):
		body.add_money(money_amount)
		queue_free()
