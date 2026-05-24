# DamageManager.gd — 伤害数字管理 Autoload
extends Node

const SCENE := preload("res://src/level/FloatingDamageNumber.tscn")

func spawn(amount: int, world_pos: Vector2, is_crit: bool = false) -> void:
	var root = get_tree().get_first_node_in_group("hud")
	if not root:
		return
	var dn: Label = SCENE.instantiate()
	root.add_child(dn)

	var vp := get_viewport()
	var screen_pos := vp.get_canvas_transform() * world_pos
	dn.position = screen_pos - dn.size / 2.0 + Vector2(0, -40)
	if dn.has_method("set_damage"):
		dn.set_damage(amount, is_crit)
