# src/level/TallObjectOcclusion.gd — 高物件遮挡：人在前变透明，人在后不透明
extends Area2D

var _sprite: Sprite2D
var _target_alpha: float = 1.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_sprite = get_parent().get_node_or_null("Sprite2D")

func _process(_delta: float) -> void:
	if not _sprite:
		return
	_sprite.modulate.a = move_toward(_sprite.modulate.a, _target_alpha, 3.0 * _delta)

func _on_body_entered(body: Node2D) -> void:
	if body.global_position.y > global_position.y:
		_target_alpha = 0.4

func _on_body_exited(_body: Node2D) -> void:
	_target_alpha = 1.0
