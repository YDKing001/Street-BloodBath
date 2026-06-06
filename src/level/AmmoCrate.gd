# src/level/AmmoCrate.gd — AK 弹药箱拾取（合金弹头风格反馈）
extends Node2D

@export var ammo_resource: ItemData
@export var ammo_qty: int = 200

var _player_ref: Node2D = null
var is_looted: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label
@onready var interact_area: Area2D = $InteractArea
@onready var body: StaticBody2D = $Body


func _ready() -> void:
	label.hide()
	# 给 InteractArea 加碰撞体
	var rect := RectangleShape2D.new()
	rect.size = Vector2(77, 57)
	var col := CollisionShape2D.new()
	col.shape = rect
	interact_area.add_child(col)

	interact_area.body_entered.connect(_on_enter)
	interact_area.body_exited.connect(_on_exit)


func _on_enter(body_node: Node2D) -> void:
	if is_looted:
		return
	if body_node.is_in_group("player"):
		_player_ref = body_node
		label.show()


func _on_exit(body_node: Node2D) -> void:
	if body_node.is_in_group("player"):
		_player_ref = null
		label.hide()


func _input(event: InputEvent) -> void:
	if is_looted:
		return
	if not _player_ref:
		return
	if not event.is_action_pressed("interact"):
		return
	if not _player_ref.has_method("_try_add_item") or not ammo_resource:
		return

	if _player_ref._try_add_item(ammo_resource, ammo_qty):
		_pickup()
	else:
		_show_full_tip()


func _pickup() -> void:
	is_looted = true
	_player_ref = null
	label.hide()
	interact_area.set_deferred("monitoring", false)

	# 物理体立即禁用，玩家可穿行
	body.collision_layer = 0
	body.collision_mask = 0

	# 拾取音效
	AudioManager.play("dollor_earn", global_position, 0.0, false, randf_range(0.9, 1.1))

	# 浮动文字 "+200 AK AMMO"
	_float_text()

	# 箱子消失动画
	_vanish()


func _float_text() -> void:
	var tip := Label.new()
	tip.text = "+200 AK AMMO"
	tip.add_theme_color_override("font_color", Color(1, 0.65, 0, 1))
	tip.add_theme_color_override("font_shadow_color", Color.BLACK)
	tip.add_theme_constant_override("shadow_offset_x", 1)
	tip.add_theme_constant_override("shadow_offset_y", 1)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.position = Vector2(-50, -60)
	add_child(tip)

	var tw := create_tween()
	tw.tween_property(tip, "position:y", tip.position.y - 30, 0.6)
	tw.parallel().tween_property(tip, "modulate:a", 0.0, 0.6)
	tw.tween_callback(tip.queue_free)


func _vanish() -> void:
	var tw := create_tween()
	# 步骤1：0.1 秒闪白
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.1)
	# 步骤2：0.2 秒淡出 + 缩小
	tw.tween_property(sprite, "modulate:a", 0.0, 0.2)
	tw.parallel().tween_property(self, "scale", Vector2(0.5, 0.5), 0.2)
	tw.tween_callback(queue_free)


func _show_full_tip() -> void:
	var tip := Label.new()
	tip.text = "背包已满"
	tip.add_theme_color_override("font_color", Color.WHITE)
	tip.add_theme_color_override("font_shadow_color", Color.BLACK)
	tip.add_theme_constant_override("shadow_offset_x", 1)
	tip.add_theme_constant_override("shadow_offset_y", 1)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.position = Vector2(-40, -70)
	add_child(tip)
	var tw := create_tween()
	tw.tween_property(tip, "position:y", tip.position.y - 25, 0.6)
	tw.parallel().tween_property(tip, "modulate:a", 0.0, 0.6)
	tw.tween_callback(tip.queue_free)
