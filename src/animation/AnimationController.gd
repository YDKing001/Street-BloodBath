# AnimationController.gd — 动作管理系统
# 挂到任意角色节点上，统一管理动画播放/锁定/方向
# weapon_prefix: ""=空手(idle_/walk_), "PS"=手枪(PSshoot_/PSwalk_/PSreload_), "AK"=步枪(AKshoot_/AKwalk_/AKreload_), "M4"=M4A1, "SG"=霰弹枪

extends Node
class_name AnimationController

@onready var sprite: AnimatedSprite2D = $"../AnimatedSprite2D"
@export var sprite_scale: float = 0.35
@export var directional_idle: bool = true

const IDLE_HOLD: float = 5.0
var weapon_prefix: String = ""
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

func update_facing(move_dir: Vector2, _aim_dir: Vector2) -> void:
	if move_dir.length() > 0.1:
		_facing = lr_from_vec(move_dir)
		_facing_4dir = dir4_from_vec(move_dir)
		_facing_8dir = dir8_from_vec(move_dir)
	# 静止时保持最后移动方向，不跟随准心/鼠标


# ========== 镜像/回退工具 ==========

func _mirror_dir(dir8: String) -> String:
	match dir8:
		"left": return "right"
		"leftdown": return "rightdown"
		"leftup": return "rightup"
	return dir8

func _approx_dir(dir8: String) -> String:
	# 右上/左上未手绘 → 回退到正上
	match dir8:
		"rightup": return "up"
		"leftup": return "up"
	return dir8

func _is_left(dir8: String) -> bool:
	return dir8.begins_with("left")


# ========== 核心播放 ==========

func _play_action(action: String, dir: Vector2) -> bool:
	var sf = sprite.sprite_frames
	var dir8 = dir8_from_vec(dir)
	var full_prefix = weapon_prefix + action + "_"

	# 1. 精确匹配
	var exact = full_prefix + dir8
	if sf.has_animation(exact):
		sprite.flip_h = false
		sprite.play(exact)
		print("[AnimationController] play: ", exact)
		return true

	# 2. 镜像回退 (left → right + flip_h)
	var mirror_dir8 = _mirror_dir(dir8)
	if mirror_dir8 != dir8:
		var mirror_name = full_prefix + mirror_dir8
		if sf.has_animation(mirror_name):
			sprite.flip_h = true
			sprite.play(mirror_name)
			print("[AnimationController] play: ", mirror_name, " (flip)")
			return true

	# 3. 近似回退 (rightup → up, leftup → up + flip_h)
	var approx_dir8 = _approx_dir(dir8)
	if approx_dir8 != dir8:
		var approx_name = full_prefix + approx_dir8
		if sf.has_animation(approx_name):
			sprite.flip_h = _is_left(dir8)
			sprite.play(approx_name)
			print("[AnimationController] play: ", approx_name, " (approx)")
			return true

	# 4. lr 回退
	var lr = lr_from_vec(dir)
	var lr_name = full_prefix + lr
	if sf.has_animation(lr_name):
		sprite.flip_h = lr == "left"
		sprite.play(lr_name)
		print("[AnimationController] play: ", lr_name, " (lr fallback)")
		return true

	return false


# ========== 动作播放 ==========

func play_shoot(dir: Vector2) -> void:
	if _locked:
		return
	# 开枪时更新站立朝向为开枪方向
	_facing = lr_from_vec(dir)
	_facing_4dir = dir4_from_vec(dir)
	_facing_8dir = dir8_from_vec(dir)
	var sf = sprite.sprite_frames
	var dir8 = _facing_8dir
	var full_prefix = weapon_prefix + "shoot_"

	var final_name = full_prefix + dir8
	if not sf.has_animation(final_name):
		var mirror = _mirror_dir(dir8)
		if mirror != dir8 and sf.has_animation(full_prefix + mirror):
			final_name = full_prefix + mirror
		else:
			var approx = _approx_dir(dir8)
			if approx != dir8 and sf.has_animation(full_prefix + approx):
				final_name = full_prefix + approx
			else:
				final_name = full_prefix + lr_from_vec(dir)

	if sprite.animation == final_name and sprite.is_playing():
		_last_shot_time = Time.get_ticks_msec() / 1000.0
		return

	_play_action("shoot", dir)
	_last_shot_time = Time.get_ticks_msec() / 1000.0


func play_walk(dir: Vector2) -> void:
	if _locked:
		return
	if not _play_action("walk", dir):
		_try_play("walk_", dir)


func _try_play(prefix: String, dir: Vector2) -> void:
	var sf = sprite.sprite_frames
	var name8 = prefix + dir8_from_vec(dir)
	if sf.has_animation(name8):
		sprite.flip_h = false
		sprite.play(name8)
		return
	var name4 = prefix + dir4_from_vec(dir)
	if sf.has_animation(name4):
		sprite.flip_h = false
		sprite.play(name4)
		return
	sprite.flip_h = dir.x < 0
	sprite.play(prefix + lr_from_vec(dir))


func play_idle() -> void:
	if _locked:
		return

	if not directional_idle:
		if sprite.sprite_frames.has_animation("idle_right"):
			sprite.flip_h = _is_left(_facing_8dir)
			sprite.play("idle_right")
		else:
			sprite.play("idle")
		return

	if weapon_prefix != "":
		if _play_idle_with_prefix(weapon_prefix):
			return

	var sf = sprite.sprite_frames
	var dir8 = _facing_8dir

	# 1. 精确匹配
	var name8 = "idle_" + dir8
	if sf.has_animation(name8):
		sprite.flip_h = false
		sprite.play(name8)
		return

	# 2. 镜像回退
	var mirror = _mirror_dir(dir8)
	if mirror != dir8:
		var mirror_name = "idle_" + mirror
		if sf.has_animation(mirror_name):
			sprite.flip_h = true
			sprite.play(mirror_name)
			return

	# 3. 4方向回退
	var dir4 = _facing_4dir
	var name4 = "idle_" + dir4
	if sf.has_animation(name4):
		sprite.flip_h = false
		sprite.play(name4)
		return

	# 4. 4方向镜像回退
	var mirror4 = _mirror_dir(dir4)
	if mirror4 != dir4:
		var mirror4_name = "idle_" + mirror4
		if sf.has_animation(mirror4_name):
			sprite.flip_h = true
			sprite.play(mirror4_name)
			return

	# 5. 终极回退
	if sf.has_animation("idle_right"):
		sprite.flip_h = _is_left(dir8)
		sprite.play("idle_right")
	else:
		sprite.play("idle")


func _play_idle_with_prefix(prefix: String) -> bool:
	var dir8 = _facing_8dir
	var sf = sprite.sprite_frames
	var full_prefix = prefix + "idle_"

	if sf.has_animation(full_prefix + dir8):
		sprite.flip_h = false
		sprite.play(full_prefix + dir8)
		return true

	var mirror = _mirror_dir(dir8)
	if mirror != dir8 and sf.has_animation(full_prefix + mirror):
		sprite.flip_h = true
		sprite.play(full_prefix + mirror)
		return true

	var approx = _approx_dir(dir8)
	if approx != dir8 and sf.has_animation(full_prefix + approx):
		sprite.flip_h = _is_left(dir8)
		sprite.play(full_prefix + approx)
		return true

	# walk 第一帧回退
	var walk_prefix = prefix + "walk_"
	if sf.has_animation(walk_prefix + dir8):
		sprite.flip_h = false
		sprite.play(walk_prefix + dir8)
		sprite.frame = 0
		sprite.pause()
		return true
	if mirror != dir8 and sf.has_animation(walk_prefix + mirror):
		sprite.flip_h = true
		sprite.play(walk_prefix + mirror)
		sprite.frame = 0
		sprite.pause()
		return true
	if approx != dir8 and sf.has_animation(walk_prefix + approx):
		sprite.flip_h = _is_left(dir8)
		sprite.play(walk_prefix + approx)
		sprite.frame = 0
		sprite.pause()
		return true

	return false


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
	if weapon_prefix != "":
		_play_action("reload", dir)
	else:
		sprite.play("huandan_" + lr_from_vec(dir))


func play_roll(dir: Vector2) -> void:
	_locked = true
	sprite.play("fangun_" + lr_from_vec(dir))


func stop() -> void:
	sprite.stop()


func cancel_action() -> void:
	sprite.stop()
	_locked = false
	unlocked.emit()


func facing_vec() -> Vector2:
	match _facing_8dir:
		"right": return Vector2(1, 0)
		"left": return Vector2(-1, 0)
		"up": return Vector2(0, -1)
		"down": return Vector2(0, 1)
		"rightup": return Vector2(1, -1)
		"leftup": return Vector2(-1, -1)
		"rightdown": return Vector2(1, 1)
		"leftdown": return Vector2(-1, 1)
	return Vector2(1, 0)


func is_locked() -> bool:
	return _locked

func facing() -> String:
	return _facing

func _on_finished() -> void:
	var anim = sprite.animation
	if anim.begins_with("be_shot") or anim.begins_with("huandan") or anim.begins_with("fangun") or anim.contains("reload"):
		_locked = false
		unlocked.emit()
