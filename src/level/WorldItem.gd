# src/level/WorldItem.gd — 世界物品浮动+E键拾取
extends Area2D

var item_data: ItemData
var item_qty: int = 1
var _base_y: float
var _t: float
var _player_near: bool = false
var _player_ref: Node2D = null


func _ready() -> void:
	_base_y = position.y
	_t = randf() * TAU
	set_process_input(true)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)


func _process(delta: float) -> void:
	_t += delta * 2.0
	position.y = _base_y + sin(_t) * 4.0


func _on_enter(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		_player_ref = body


func _on_exit(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = false
		_player_ref = null


func _input(event: InputEvent) -> void:
	if _player_near and event.is_action_pressed("interact") and _player_ref:
		if _player_ref.has_method("_try_add_item") and item_data:
			if _player_ref._try_add_item(item_data, item_qty):
				queue_free()
