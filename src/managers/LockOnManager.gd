# src/managers/LockOnManager.gd — 锁定系统 Autoload
extends Node

var locked_target: Node2D = null
var _enemies: Array[Node2D] = []
var _marker: Node2D


func _ready() -> void:
	_marker = Node2D.new()
	_marker.name = "LockMarker"
	_marker.z_index = 200
	var sprite := Sprite2D.new()
	sprite.centered = true
	sprite.z_index = 200
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# 画 2px 红色矩形边框
	var c := Color(0.9, 0.15, 0.05, 0.9)
	for x in range(48):
		for y in range(48):
			if (x < 2 or x >= 46 or y < 2 or y >= 46) and (x < 44 and x >= 4 or y < 4 or y >= 44):
				pass
			elif x < 2 or x >= 46 or y < 2 or y >= 46:
				img.set_pixel(x, y, c)
	sprite.texture = ImageTexture.create_from_image(img)
	_marker.add_child(sprite)
	_marker.visible = false
	call_deferred("_add_to_root")


func _add_to_root() -> void:
	var tree := get_tree()
	if tree:
		tree.root.add_child(_marker)


func register_enemy(enemy: Node2D) -> void:
	if not _enemies.has(enemy):
		_enemies.append(enemy)


func unregister_enemy(enemy: Node2D) -> void:
	_enemies.erase(enemy)
	if locked_target == enemy:
		_on_target_lost()


func try_toggle_lock(mouse_pos: Vector2) -> void:
	if locked_target:
		clear_lock()
	else:
		locked_target = find_best_target(mouse_pos)
		if locked_target:
			_marker.visible = true
			_update_marker()


func clear_lock() -> void:
	locked_target = null
	_marker.visible = false


func find_best_target(mouse_pos: Vector2) -> Node2D:
	var best: Node2D = null
	var best_dist: float = 150.0  # 最大锁定范围
	for enemy in _enemies:
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dying") == true:
			continue
		var d := mouse_pos.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy
	return best


func get_aim_dir(from: Vector2) -> Vector2:
	if locked_target and is_instance_valid(locked_target):
		return (locked_target.global_position - from).normalized()
	return Vector2.ZERO


func _on_target_lost() -> void:
	# 当前目标失效时，自动寻找准心附近的下一个敌人
	var mouse_pos := get_viewport().get_mouse_position()
	locked_target = find_best_target(mouse_pos)
	if locked_target:
		_marker.visible = true
		_update_marker()
	else:
		clear_lock()


func _process(_delta: float) -> void:
	if locked_target:
		if not is_instance_valid(locked_target) or locked_target.is_queued_for_deletion() or locked_target.get("is_dying") == true:
			_on_target_lost()
			return
		var dist := _marker.global_position.distance_to(locked_target.global_position)
		if dist > 1200.0:
			clear_lock()
			return
		_update_marker()


func _update_marker() -> void:
	if locked_target and is_instance_valid(locked_target):
		_marker.global_position = locked_target.global_position
