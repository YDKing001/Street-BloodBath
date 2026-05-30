# src/level/YSortByOrigin.gd — 高物件遮挡：人在前灯透明，人在后灯不透明
extends StaticBody2D

@export var base_offset: float = 0.0
@export var transparent_alpha: float = 0.4
@export var fade_speed: float = 3.0

var _target_alpha: float = 1.0


func _ready() -> void:
	if $Sprite2D:
		$Sprite2D.modulate.a = 1.0

func _process(_delta: float) -> void:
	var spr := $Sprite2D as Sprite2D
	if not spr:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		spr.modulate.a = 1.0
		return

	var my_base: float = global_position.y + base_offset
	var in_front := player.global_position.y > my_base
	_target_alpha = transparent_alpha if in_front else 1.0
	var prev: float = spr.modulate.a
	spr.modulate.a = move_toward(spr.modulate.a, _target_alpha, fade_speed * _delta)
	if abs(spr.modulate.a - prev) > 0.01:
		print("Lamp alpha: ", prev, " -> ", spr.modulate.a, " in_front=", in_front, " base=", my_base)
