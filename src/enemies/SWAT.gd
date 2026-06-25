# ============================================================
# SWAT.gd — 特警
# 继承：ChaseEnemy → EnemyBase
# 设定：高闪避高射速，用 M4 和投掷物弥补无步枪短板
#
# 战斗参数速查：
#   max_health = 150        — 血量
#   move_speed = 150        — 移动速度
#   detect_range = 700      — 发现玩家/敌人的距离
#   shoot_range = 1000      — 开火距离
#   shoot_interval = 0.15   — 射击间隔（秒），越小越快
#   damage = 45             — 每发子弹伤害
#   burst_chance = 0.8      — 连射概率（0~1）
#   burst_count_min/max     — 连射弹数范围（3~6发）
#   burst_fire_rate = 0.08  — 连射间隔（秒）
#   enable_combat_dash = true — 开启闪避
#   dash_chance = 0.9       — 闪避触发概率
#   dash_cooldown = 1.2     — 闪避冷却（秒）
#   body_armor = 70         — 防弹衣护甲值
#   head_armor = 70         — 头盔护甲值
#   throwable_chance = 0.3  — 投掷物使用概率
#   throwable_cooldown = 10 — 投掷物冷却（秒）
# ============================================================
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 150
	move_speed = 150.0
	detect_range = 700.0
	shoot_range = 1000
	shoot_interval = 0.15
	damage = 45
	faction = "faction_police"
	is_hostile = false
	npc_name = "特警"
	money_drop = randi_range(1, 100)
	body_armor = 70
	body_armor_durability = 200
	head_armor = 70
	head_armor_durability = 200
	hearing_range = 8000.0
	max_chase_range = 5000.0
	enable_combat_dash = true
	dash_chance = 0.9
	dash_cooldown = 1.2
	burst_chance = 0.8
	burst_count_min = 3
	burst_count_max = 6
	burst_fire_rate = 0.08

	shoot_sound = "M4_fire"
	reload_sound = "M4_reload"
	throwable_scene = load("res://src/weapons/throwables/SmokeGrenade.tscn")
	throwable_scene_alt = load("res://src/weapons/throwables/Flashbang.tscn")
	throwable_cooldown = 5
	throwable_chance = 0.5
	muzzle_flash_texture = load("res://assets/sprites/rifleFlash.png")

	var d1: DialogueData = DialogueData.new()
	d1.speaker_name = "特警"
	d1.text = "正在执行清场任务，请勿靠近！"
	d1.next_id = -1
	var d2: DialogueData = DialogueData.new()
	d2.speaker_name = "特警"
	d2.text = "你已被包围，立即投降！"
	d2.next_id = -1
	var d3: DialogueData = DialogueData.new()
	d3.speaker_name = "特警"
	d3.text = "开火！"
	d3.next_id = -1
	dialogue_lines = [d1, d2, d3]
	combat_barks = ["你们这些罪犯，投降吧！", "开火！", "清除目标！"]

	var m4_ammo: ItemData = load("res://resources/items/m4a1_ammo.tres")
	var m4_weapon: ItemData = load("res://resources/items/m4a1_weapon.tres")
	var vest: ItemData = load("res://resources/items/armor/vests/vest_3_heavy.tres")
	var helmet: ItemData = load("res://resources/items/armor/helmets/helmet_3_highcut_black.tres")
	loot_pool = [
		{ "item": m4_ammo, "min_qty": 1, "max_qty": 30, "chance": 1.0 },
		{ "item": vest, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": helmet, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": m4_weapon, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
	]

	super._ready()
	if has_node("AnimationController"):
		$AnimationController.weapon_prefix = "M4"
