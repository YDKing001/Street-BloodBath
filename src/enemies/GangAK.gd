# ============================================================
# GangAK.gd — 帮派枪手
# 继承：ChaseEnemy → EnemyBase
# 设定：高伤害低血量，AK连射，会扔燃烧瓶
#
# 战斗参数速查：
#   max_health = 100        — 血量
#   move_speed = 100        — 移动速度
#   detect_range = 400      — 发现距离
#   shoot_range = 900       — 开火距离
#   shoot_interval = 0.4    — 射击间隔（秒）
#   damage = 50             — 每发子弹伤害（AK高伤）
#   burst_chance = 0.4      — 连射概率
#   burst_count_min/max     — 连射弹数（2~4发）
#   burst_fire_rate = 0.12  — 连射间隔（秒）
#   throwable_chance = 0.35 — 投掷物（燃烧瓶）概率
#   throwable_cooldown = 10 — 投掷物冷却（秒）
# ============================================================
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 150
	move_speed = 100.0
	detect_range = 400.0
	shoot_range = 900
	shoot_interval = 0.4
	damage = 50
	faction = "faction_gang"
	is_hostile = false
	npc_name = "帮派枪手"
	money_drop = randi_range(1, 100)
	body_armor = 30
	body_armor_durability = 100
	head_armor = 30
	head_armor_durability = 100

	shoot_sound = "AK_fire"
	reload_sound = "AK_reload"
	throwable_scene = load("res://src/weapons/throwables/Molotov.tscn")
	throwable_cooldown = 10.0
	throwable_chance = 0.35
	muzzle_flash_texture = load("res://assets/sprites/rifleFlash.png")
	burst_chance = 0.4
	burst_count_min = 2
	burst_count_max = 4
	burst_fire_rate = 0.12

	var d1: DialogueData = DialogueData.new()
	d1.speaker_name = "帮派枪手"
	d1.text = "你他妈谁啊？"
	d1.next_id = -1
	var d2: DialogueData = DialogueData.new()
	d2.speaker_name = "帮派枪手"
	d2.text = "这块地盘是我们的！"
	d2.next_id = -1
	var d3: DialogueData = DialogueData.new()
	d3.speaker_name = "帮派枪手"
	d3.text = "去死吧！"
	d3.next_id = -1
	dialogue_lines = [d1, d2, d3]
	combat_barks = ["吃子弹吧！", "这片地盘是我们的！", "去死！"]

	var ak_ammo: ItemData = load("res://resources/items/ak_ammo.tres")
	var ak_weapon: ItemData = load("res://resources/items/ak_weapon.tres")
	var vest: ItemData = load("res://resources/items/armor/vests/vest_1_soft.tres")
	var helmet: ItemData = load("res://resources/items/armor/helmets/helmet_1_basic.tres")
	loot_pool = [
		{ "item": ak_ammo, "min_qty": 1, "max_qty": 30, "chance": 1.0 },
		{ "item": vest, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": helmet, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": ak_weapon, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
	]

	super._ready()
	if has_node("AnimationController"):
		$AnimationController.weapon_prefix = "AK"
