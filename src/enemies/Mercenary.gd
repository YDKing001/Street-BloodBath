# ============================================================
# Mercenary.gd — 雇佣兵
# 继承：ChaseEnemy → EnemyBase
# 设定：均衡型，有闪避有连射，会扔手雷
#
# 战斗参数速查：
#   max_health = 120        — 血量
#   move_speed = 120        — 移动速度
#   detect_range = 600      — 发现敌人的距离
#   shoot_range = 1000      — 开火距离
#   shoot_interval = 0.3    — 射击间隔（秒）
#   damage = 45             — 每发子弹伤害
#   burst_chance = 0.5      — 连射概率
#   burst_count_min/max     — 连射弹数（3~5发）
#   burst_fire_rate = 0.10  — 连射间隔（秒）
#   enable_combat_dash = true — 开启闪避
#   dash_chance = 0.5       — 闪避概率
#   body_armor = 60         — 防弹衣护甲值
#   throwable_chance = 0.25 — 投掷物（手雷）概率
#   throwable_cooldown = 10 — 投掷物冷却（秒）
# ============================================================
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 120
	move_speed = 120.0
	detect_range = 600.0
	shoot_range = 1000
	shoot_interval = 0.3
	damage = 45
	faction = "faction_mercenary"
	is_hostile = false
	npc_name = "雇佣兵"
	money_drop = randi_range(1, 100)
	body_armor = 70
	body_armor_durability = 200
	head_armor = 70
	head_armor_durability = 200
	enable_combat_dash = true
	dash_chance = 0.5
	burst_chance = 0.5
	burst_count_min = 3
	burst_count_max = 5
	burst_fire_rate = 0.10

	shoot_sound = "M4_fire"
	throwable_scene = load("res://src/weapons/throwables/FragGrenade.tscn")
	throwable_cooldown = 10.0
	throwable_chance = 0.25
	muzzle_flash_texture = load("res://assets/sprites/rifleFlash.png")

	var d1: DialogueData = DialogueData.new()
	d1.speaker_name = "雇佣兵"
	d1.text = "目标确认，准备交火。"
	d1.next_id = -1
	var d2: DialogueData = DialogueData.new()
	d2.speaker_name = "雇佣兵"
	d2.text = "放下武器，你无路可逃！"
	d2.next_id = -1
	var d3: DialogueData = DialogueData.new()
	d3.speaker_name = "雇佣兵"
	d3.text = "这是最后的警告！"
	d3.next_id = -1
	dialogue_lines = [d1, d2, d3]
	combat_barks = ["目标锁定！", "火力压制！", "掩护我！"]

	var m4_ammo: ItemData = load("res://resources/items/m4a1_ammo.tres")
	var m4_weapon: ItemData = load("res://resources/items/m4a1_weapon.tres")
	var vest: ItemData = load("res://resources/items/armor/vests/vest_3_heavy.tres")
	var helmet: ItemData = load("res://resources/items/armor/helmets/helmet_3_highcut_green.tres")
	loot_pool = [
		{ "item": m4_ammo, "min_qty": 1, "max_qty": 30, "chance": 1.0 },
		{ "item": vest, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": helmet, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": m4_weapon, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
	]

	super._ready()
	if has_node("AnimationController"):
		$AnimationController.weapon_prefix = "M4"
