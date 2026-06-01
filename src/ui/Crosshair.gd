# 衰减速度 0.6 = 连续手枪射击时扩散逐枪累积，停止射击约 1.7 秒后完全归零
extends Node2D

@export var spread_increase_per_shot: float = 0.9
@export var spread_decay_per_second: float = 1.2
@export var min_scale: Vector2 = Vector2(0.8, 0.8)
@export var max_scale: Vector2 = Vector2(1.5, 1.5)

var spread: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("crosshair")
	z_index = 100
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _process(delta: float) -> void:
	spread = max(0.0, spread - spread_decay_per_second * delta)
	sprite.scale = min_scale.lerp(max_scale, spread)
	if LockOnManager.locked_target:
		global_position = LockOnManager.locked_target.global_position
	else:
		global_position = get_global_mouse_position()


func add_spread(_muzzle_pos: Vector2 = Vector2.ZERO, _dir: Vector2 = Vector2.ZERO) -> void:
	spread = min(1.0, spread + spread_increase_per_shot)


func reset_spread() -> void:
	spread = 0.0
