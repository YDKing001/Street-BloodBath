# src/level/ShopTrigger.gd
extends Area2D

var shop_ui = null
var player_near: bool = false

@onready var label: Label = $Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	label.hide()
	shop_ui = preload("res://src/shop/ShopUI.tscn")
	label.text = "商店 (按E)"

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true
		label.show()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		label.hide()

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact"):
		_open_shop()

func _open_shop() -> void:
	var ui: CanvasLayer = shop_ui.instantiate()
	get_tree().current_scene.add_child(ui)
	ui.open_shop()
	ui.shop_closed.connect(func(): ui.queue_free())
