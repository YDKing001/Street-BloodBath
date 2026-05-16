# AnimationController.gd — 动作管理系统
# 挂到任意角色节点上，统一管理动画播放/锁定/方向

extends Node
class_name AnimationController

@onready var sprite: AnimatedSprite2D = $"../AnimatedSprite2D"
@export var sprite_scale: float = 0.35
@export var directional_idle: bool = true

const IDLE_HOLD: float = 5.0
var _locked: bool = false
var _last_shot_time: float = -999.0
var _facing: String = "right"
var _facing_4dir: String = "right"
var _facing_8dir: String = "right"

signal unlocked()

func _ready() -> void:
	if sprite:
		sprite.scale = Vector2(sprite_scale, sprite_scale)
		sprite.animation_finished.connect(_on_finished)

# ========== 方向工具 ==========

func lr_from_vec(d: Vector2) -> String:
	return "right" if d.x > 0 else "left"

func dir4_from_vec(d: Vector2) -> String:
	if abs(d.x) > abs(d.y):
		return "right" if d.x > 0 else "left"
	return "down" if d.y > 0 else "up"

func dir8_from_vec(d: Vector2) -> String:
	var angle = d.angle() + TAU
	var octant = floori(fmod(angle + PI / 8, TAU) / (PI / 4))
	match octant:
		0: return "right"
		1: return "rightdown"
		2: return "down"
		3: return "leftdown"
		4: return "left"
		5: return "leftup"
		6: return "up"
		7: return "rightup"
	return "down"

func update_facing(move_dir: Vector2, aim_dir: Vector2) -> void:
	if move_dir.length() > 0.1:
		_facing = lr_from_vec(move_dir)
		_facing_4dir = dir4_from_vec(move_dir)
		_facing_8dir = dir8_from_vec(move_dir)
	elif aim_dir.length() > 0:
		_facing = lr_from_vec(aim_dir)
		_facing_4dir = dir4_from_vec(aim_dir)
		_facing_8dir = dir8_from_vec(aim_dir)

# ========== 动作播放 ==========

func _try_play(prefix: String, dir: Vector2) -> void:
	var sf = sprite.sprite_frames
	var name8 = prefix + dir8_from_vec(dir)
	if sf.has_animation(name8):
		sprite.play(name8)
		return
	var name4 = prefix + dir4_from_vec(dir)
	if sf.has_animation(name4):
		sprite.play(name4)
		return
	sprite.play(prefix + lr_from_vec(dir))

func play_shoot(dir: Vector2) -> void:
	if _locked:
		return
	var anim_name = "shoot_" + dir8_from_vec(dir)
	var sf = sprite.sprite_frames
	if not sf.has_animation(anim_name):
		anim_name = "shoot_" + dir4_from_vec(dir)
	if not sf.has_animation(anim_name):
		anim_name = "shoot_" + lr_from_vec(dir)
	if sprite.animation == anim_name and sprite.is_playing():
		_last_shot_time = Time.get_ticks_msec() / 1000.0
		return
	sprite.play(anim_name)
	_last_shot_time = Time.get_ticks_msec() / 1000.0

func play_walk(dir: Vector2) -> void:
	if _locked:
		return
	_try_play("walk_", dir)

func play_idle() -> void:
	if _locked:
		return
	var now = Time.get_ticks_msec() / 1000.0
	if now - _last_shot_time < IDLE_HOLD:
		sprite.play("idle_shoot_" + _facing)
	else:
		if directional_idle:
			var sf = sprite.sprite_frames
			var name8 = "idle_" + _facing_8dir
			if sf.has_animation(name8):
				sprite.play(name8)
			else:
				var name4 = "idle_" + _facing_4dir
				if sf.has_animation(name4):
					sprite.play(name4)
				else:
					sprite.play("idle")
		else:
			sprite.play("idle")

func play_hit() -> void:
	if _locked:
		return
	_locked = true
	sprite.modulate = Color.RED
	sprite.play("be_shot_" + _facing)
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color.WHITE

func play_dead() -> void:
	_locked = true
	sprite.play("dead_" + _facing)

func play_reload(dir: Vector2) -> void:
	if _locked:
		return
	_locked = true
	sprite.play("huandan_" + lr_from_vec(dir))

func play_roll(dir: Vector2) -> void:
	if _locked:
		return
	_locked = true
	sprite.play("fangun_" + lr_from_vec(dir))

func stop() -> void:
	sprite.stop()

# ========== 状态查询 ==========

func is_locked() -> bool:
	return _locked

func facing() -> String:
	return _facing

func _on_finished() -> void:
	var anim = sprite.animation
	if anim.begins_with("be_shot") or anim.begins_with("huandan") or anim.begins_with("fangun"):
		_locked = false
		unlocked.emit()
