# ============================================================
# SkillSystem.gd — 升级 + 技能系统
#
# 职责：
#   - 等级/经验管理（1-80级，升级回满血）
#   - 三个技能：自动回血(Lv10/$10k)、血怒(Lv30/$50k/K键)、复活(Lv80/$100k)
#   - 战斗脱战检测
#
# 父类：Node（挂 Player 子节点）
# 信号：level_up(level), skill_purchased(id)
# ============================================================
extends Node

signal level_up(new_level: int)
signal skill_purchased(skill_id: String)

var level: int = 1
var xp: int = 0
var max_level: int = 80

# 技能购买状态
var has_regen: bool = false      # 自动回血
var has_blood_rush: bool = false # 血怒
var has_revival: bool = false    # 复活甲

# 技能参数
const REGEN_COST: int = 10000
const REGEN_LEVEL: int = 10
const REGEN_RATE: float = 1.0       # HP/s
const REGEN_DELAY: float = 1.0      # 脱战多少秒后开始回血

const BLOOD_RUSH_COST: int = 50000
const BLOOD_RUSH_LEVEL: int = 30
const BLOOD_RUSH_DURATION: float = 10.0
const BLOOD_RUSH_SPEED_MULT: float = 1.35
const BLOOD_RUSH_HEAL: int = 20       # 杀一人回血量
const BLOOD_RUSH_EXTEND: float = 3.0   # 杀一人延长时间
const BLOOD_RUSH_COOLDOWN: float = 60.0

const REVIVAL_COST: int = 100000
const REVIVAL_LEVEL: int = 80
const REVIVAL_COOLDOWN: float = 60.0
const REVIVAL_HP_PCT: float = 0.5   # 复活血量百分比

# 运行时状态
var _last_combat_time: float = -999.0
var _blood_rush_active: bool = false
var _blood_rush_timer: float = 0.0
var _blood_rush_cooldown: float = 0.0
var _revival_cooldown: float = 0.0

var _player: Node2D


func _ready() -> void:
	_player = get_parent() as Node2D
	# 从 GameState 恢复
	if GameState:
		level = GameState.player_level
		xp = GameState.player_xp
		has_regen = GameState.has_flag("skill_regen")
		has_blood_rush = GameState.has_flag("skill_blood_rush")
		has_revival = GameState.has_flag("skill_revival")


func _process(delta: float) -> void:
	# 冷却更新
	_blood_rush_cooldown = max(0.0, _blood_rush_cooldown - delta)
	_revival_cooldown = max(0.0, _revival_cooldown - delta)

	# 血怒计时
	if _blood_rush_active:
		_blood_rush_timer -= delta
		if _blood_rush_timer <= 0.0:
			_deactivate_blood_rush()

	# 自动回血
	if has_regen and _player and not _player.is_dead:
		var time_since_combat: float = Time.get_ticks_msec() / 1000.0 - _last_combat_time
		if time_since_combat >= REGEN_DELAY:
			_player.health = min(_player.max_health, _player.health + int(REGEN_RATE * delta))
			if _player.has_signal("health_changed"):
				_player.health_changed.emit(_player.health, _player.max_health)


# ====== 经验/升级 ======

func add_xp(amount: int) -> void:
	if level >= max_level:
		return
	xp += amount
	var needed := _xp_for_next_level()
	while xp >= needed and level < max_level:
		xp -= needed
		level += 1
		_on_level_up()
		needed = _xp_for_next_level()


func _xp_for_next_level() -> int:
	# 曲线公式：基础100 + (等级-1)²×1.5，经验逐步递增
	return int(100.0 + float((level - 1) * (level - 1)) * 1.5)


func _on_level_up() -> void:
	# 升级回满血
	if _player and not _player.is_dead:
		_player.health = _player.max_health
		if _player.has_signal("health_changed"):
			_player.health_changed.emit(_player.health, _player.max_health)
	level_up.emit(level)
	_save()


# ====== 技能购买 ======

func can_purchase(skill_id: String) -> bool:
	if not _player:
		return false
	match skill_id:
		"regen":
			return level >= REGEN_LEVEL and not has_regen and _player.money >= REGEN_COST
		"blood_rush":
			return level >= BLOOD_RUSH_LEVEL and not has_blood_rush and _player.money >= BLOOD_RUSH_COST
		"revival":
			return level >= REVIVAL_LEVEL and not has_revival and _player.money >= REVIVAL_COST
	return false


func purchase(skill_id: String) -> bool:
	print("[SkillSystem] purchase called: ", skill_id, " level=", level, " money=", _player.money if _player else 0)
	if not can_purchase(skill_id):
		print("[SkillSystem] can_purchase returned false")
		return false
	print("[SkillSystem] purchase successful")
	match skill_id:
		"regen":
			_player.spend_money(REGEN_COST)
			has_regen = true
		"blood_rush":
			_player.spend_money(BLOOD_RUSH_COST)
			has_blood_rush = true
		"revival":
			_player.spend_money(REVIVAL_COST)
			has_revival = true
	GameState.set_flag("skill_" + skill_id, true)
	skill_purchased.emit(skill_id)
	_save()
	return true


# ====== 技能1：自动回血 ======

func notify_combat() -> void:
	_last_combat_time = Time.get_ticks_msec() / 1000.0


# ====== 技能2：血怒 (K键) ======

func activate_blood_rush() -> bool:
	if not has_blood_rush:
		return false
	if _blood_rush_active:
		return false
	if _blood_rush_cooldown > 0.0:
		return false
	_blood_rush_active = true
	_blood_rush_timer = BLOOD_RUSH_DURATION
	_blood_rush_cooldown = BLOOD_RUSH_COOLDOWN
	if _player:
		_player.move_speed = _player.base_move_speed * BLOOD_RUSH_SPEED_MULT
	return true


func on_blood_rush_kill() -> void:
	if not _blood_rush_active:
		return
	_blood_rush_timer += BLOOD_RUSH_EXTEND
	if _player and not _player.is_dead:
		_player.health = min(_player.max_health, _player.health + BLOOD_RUSH_HEAL)
		if _player.has_signal("health_changed"):
			_player.health_changed.emit(_player.health, _player.max_health)


func _deactivate_blood_rush() -> void:
	_blood_rush_active = false
	_blood_rush_timer = 0.0
	if _player:
		_player.move_speed = _player.base_move_speed


func is_blood_rush_active() -> bool:
	return _blood_rush_active


func get_blood_rush_cooldown() -> float:
	return _blood_rush_cooldown


func get_blood_rush_timer() -> float:
	return _blood_rush_timer


# ====== 技能3：复活甲 ======

func try_revive() -> bool:
	if not has_revival:
		return false
	if _revival_cooldown > 0.0:
		return false
	_revival_cooldown = REVIVAL_COOLDOWN
	if _player:
		_player.health = int(_player.max_health * REVIVAL_HP_PCT)
		if _player.has_signal("health_changed"):
			_player.health_changed.emit(_player.health, _player.max_health)
	return true


func get_revival_cooldown() -> float:
	return _revival_cooldown


# ====== 持久化 ======

func _save() -> void:
	if GameState:
		GameState.player_level = level
		GameState.player_xp = xp
