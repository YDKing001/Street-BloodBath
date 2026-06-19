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
	_throwable_hint_sprite.scale = Vector2(0.5, 0.5)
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
		_throwable_hint_label.text = "×" + str(quantity)
		_throwable_hint_label.visible = true


func clear_throwable_hint() -> void:
	if _throwable_hint_sprite:
		_throwable_hint_sprite.visible = false
	if _throwable_hint_label:
		_throwable_hint_label.visible = false
