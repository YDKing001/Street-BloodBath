# ============================================================
# Crosshair.gd — 准心系统
#
# 职责（本文件管什么）：
#   - 鼠标隐藏 + 自定义准心精灵跟随
#   - 射击扩散/衰减（开火增大 → 时间消退）
#   - 首次显示逻辑：战斗状态检测 + 10s超时自动隐藏
#   - UI模式切换：enter_ui_mode/enter_game_mode 集中管理光标状态
#   - 悬停检测：HoverArea 检测敌人/掩体
#   - 投掷物提示图标（装备投掷物时显示数量）
#
# 不负责（交给其他脚本）：
#   - 射击执行 → Player.gd / WeaponBase
#   - 投掷物投掷 → Player.gd
#   - 锁定系统 → LockOnManager
#
# 继承关系：
#   父类：Node2D
#   子类：无
#
# 关键状态变量（本文件是权威来源）：
#   - spread → 当前扩散值（影响准心缩放）
#   - _aim_visible → 准心是否可见
#   - enter_ui_mode/enter_game_mode → 准心+光标统一状态切换
#
# ⚠️ 修改注意事项：
#   - 禁止其他文件直接操作 Input.set_mouse_mode，统一走 enter_ui_mode/enter_game_mode
#   - 修改状态切换函数时必须一次性完成所有相关操作（准心+光标+计时器）
# ============================================================
extends Node2D

@export var spread_increase_per_shot: float = 0.9
@export var spread_decay_per_second: float = 1.2
@export var min_scale: Vector2 = Vector2(0.8, 0.8)
@export var max_scale: Vector2 = Vector2(1.5, 1.5)

var spread: float = 0.0
var _hover_count: int = 0
var _aim_visible: bool = false
var _aim_timer: float = 0.0
const AIM_TIMEOUT: float = 10.0

var _throwable_hint_sprite: Sprite2D
var _throwable_hint_label: Label

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("crosshair")
	z_index = 100
	_aim_visible = false
	visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

	var hover_area := Area2D.new()
	hover_area.name = "HoverArea"
	hover_area.collision_layer = 0
	hover_area.collision_mask = 4 | 32
	var hover_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	hover_shape.shape = circle
	hover_area.add_child(hover_shape)
	hover_area.body_entered.connect(_on_hover_enter)
	hover_area.body_exited.connect(_on_hover_exit)
	hover_area.area_entered.connect(_on_hover_enter)
	hover_area.area_exited.connect(_on_hover_exit)
	add_child(hover_area)

	# 投掷物提示图标
	_throwable_hint_sprite = Sprite2D.new()
	_throwable_hint_sprite.name = "ThrowableHint"
	_throwable_hint_sprite.visible = false
	_throwable_hint_sprite.scale = Vector2(0.15, 0.15)
	_throwable_hint_sprite.position = Vector2(20, -10)
	_throwable_hint_sprite.z_index = 101
	add_child(_throwable_hint_sprite)

	_throwable_hint_label = Label.new()
	_throwable_hint_label.name = "ThrowableLabel"
	_throwable_hint_label.visible = false
	_throwable_hint_label.position = Vector2(32, 6)
	_throwable_hint_label.add_theme_color_override("font_color", Color.WHITE)
	_throwable_hint_label.add_theme_font_size_override("font_size", 12)
	_throwable_hint_label.z_index = 101
	add_child(_throwable_hint_label)


func _process(delta: float) -> void:
	spread = max(0.0, spread - spread_decay_per_second * delta)
	sprite.scale = min_scale.lerp(max_scale, spread)

	if LockOnManager.locked_target:
		global_position = LockOnManager.locked_target.global_position
	else:
		global_position = get_global_mouse_position()

	if _aim_visible:
		_aim_timer -= delta
		if _aim_timer <= 0.0:
			_hide_aim()


func try_show_aim() -> bool:
	if _aim_visible:
		_aim_timer = AIM_TIMEOUT
		return true
	else:
		_aim_visible = true
		_aim_timer = AIM_TIMEOUT
		visible = true
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		return false


func _hide_aim() -> void:
	_aim_visible = false
	visible = false
	_aim_timer = 0.0


func enter_ui_mode() -> void:
	_aim_visible = false
	visible = false
	_aim_timer = 0.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func enter_game_mode() -> void:
	_aim_visible = false
	visible = false
	_aim_timer = 0.0
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func add_spread(_muzzle_pos: Vector2 = Vector2.ZERO, _dir: Vector2 = Vector2.ZERO) -> void:
	spread = min(1.0, spread + spread_increase_per_shot)


func reset_spread() -> void:
	spread = 0.0


func _on_hover_enter(node: Node2D) -> void:
	var parent := node
	while parent:
		if parent.is_in_group("player"):
			return
		if node is Area2D:
			parent = node.get_parent()
			if parent and parent.is_in_group("player"):
				return
		break
	_hover_count += 1
	sprite.modulate = Color.RED


func _on_hover_exit(node: Node2D) -> void:
	var parent := node
	while parent:
		if parent.is_in_group("player"):
			return
		if node is Area2D:
			parent = node.get_parent()
			if parent and parent.is_in_group("player"):
				return
		break
	_hover_count -= 1
	if _hover_count <= 0:
		_hover_count = 0
		sprite.modulate = Color.WHITE


# ========== 投掷物提示 ==========

func set_throwable_hint(icon: Texture2D, quantity: int) -> void:
	if _throwable_hint_sprite:
		_throwable_hint_sprite.texture = icon
		_throwable_hint_sprite.visible = true
	if _throwable_hint_label:
		_throwable_hint_label.text = "x" + str(quantity)
		_throwable_hint_label.visible = true


func clear_throwable_hint() -> void:
	if _throwable_hint_sprite:
		_throwable_hint_sprite.visible = false
	if _throwable_hint_label:
		_throwable_hint_label.visible = false
