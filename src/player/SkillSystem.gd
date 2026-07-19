# ============================================================
# SkillSystem.gd — 升级 + 技能系统
#
# 职责：
#   - 等级/经验管理（1-80级，升级回满血）
#   - 三个技能：呼吸回血法(Lv10/$10k)、血怒(Lv30/$50k/K键)、复活(Lv80/$100k)
#   - 战斗脱战检测
#   - 发射 VFX 信号给 SkillVFX.gd 处理
#
# 父类：Node（挂 Player 子节点）
# 信号：level_up(level), skill_purchased(id), regen_tick, level_up_effect,
#        blood_rush_started, blood_rush_ended, revival_triggered
# ============================================================
extends Node

signal level_up(new_level: int)
signal skill_purchased(skill_id: String)
signal regen_tick(amount: int)           # VFX: 回血气泡
signal level_up_effect()                  # VFX: 升级光圈+翅膀
signal blood_rush_started()               # VFX: 血怒激活
signal blood_rush_ended()                 # VFX: 血怒结束
signal revival_triggered()                # VFX: 老兵不死触发

var level: int = 1
var xp: int = 0
var max_level: int = 80

# 技能购买状态
var has_regen: bool = false      # 呼吸回血法
var has_blood_rush: bool = false # 血怒
var has_revival: bool = false    # 老兵不死

# 技能参数
const REGEN_COST: int = 10000
const REGEN_LEVEL: int = 10
const REGEN_PCT: float = 0.005     # 0.5% 最大生命值/秒
const REGEN_DELAY: float = 5.0    # 脱战5秒后开始回血

const BLOOD_RUSH_COST: int = 50000
const BLOOD_RUSH_LEVEL: int = 30
const BLOOD_RUSH_DURATION: float = 20.0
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
var _regen_accum: float = 0.0
var _regen_sound_cd: float = 0.0  # 回血音效冷却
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

	# 呼吸回血法（百分比 + 浮点累加器，脱战5秒后生效，满血暂停清零）
	if has_regen and _player and not _player.is_dead:
		if _player.health >= _player.max_health:
			_regen_accum = 0.0  # 满血时清零累加器，防止残留触发
		else:
			var time_since_combat: float = Time.get_ticks_msec() / 1000.0 - _last_combat_time
			if time_since_combat >= REGEN_DELAY:
				var rate: float = float(_player.max_health) * REGEN_PCT
				_regen_accum += rate * delta
				var tick: int = int(_regen_accum)
				if tick > 0:
					_regen_accum -= float(tick)
					var prev_health: int = _player.health
					_player.health = min(_player.max_health, _player.health + tick)
					var actual: int = _player.health - prev_health
					if _player.has_signal("health_changed"):
						_player.health_changed.emit(_player.health, _player.max_health)
					if actual > 0:
						regen_tick.emit(actual)
						_regen_sound_cd -= actual / (float(_player.max_health) * REGEN_PCT)
						if _regen_sound_cd <= 0.0:
							AudioManager.play_ui("regen_tick")
							_regen_sound_cd = 1.5
					_regen_accum += float(tick - actual)  # 溢出的累加器退还
			else:
				_regen_accum = 0.0  # 战斗中重置累加器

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
		AudioManager.play_ui("level_up")
		level_up_effect.emit()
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


# ====== 技能1：呼吸回血法 ======

func notify_combat() -> void:
	_last_combat_time = Time.get_ticks_msec() / 1000.0

# 暴露脱战进度给 HUD 画倒计时弧
func get_regen_combat_ready() -> float:
	if not has_regen:
		return 0.0
	var time_since_combat: float = Time.get_ticks_msec() / 1000.0 - _last_combat_time
	# 0.0=战斗中, 1.0=脱战完毕可回血
	return clamp(time_since_combat / REGEN_DELAY, 0.0, 1.0)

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
		# 清除减速负面效果 + 免疫减速
		_player.fracture_timer = 0.0
		_player.bleeding_timer = 0.0
		_player.pain_timer = 0.0
		_player.move_speed = _player.base_move_speed * BLOOD_RUSH_SPEED_MULT
		AudioManager.play_ui("blood_rush")
		blood_rush_started.emit()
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
		_regen_accum = 0.0  # 技能结束重置回血累加器
	blood_rush_ended.emit()


func is_blood_rush_active() -> bool:
	return _blood_rush_active


func get_blood_rush_cooldown() -> float:
	return _blood_rush_cooldown


func get_blood_rush_timer() -> float:
	return _blood_rush_timer


# ====== 技能3：老兵不死 ======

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
		AudioManager.play_ui("revival")
		revival_triggered.emit()
	return true


func get_revival_cooldown() -> float:
	return _revival_cooldown


# ====== 持久化 ======

func _save() -> void:
	if GameState:
		GameState.player_level = level
		GameState.player_xp = xp
