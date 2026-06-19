# src/enemies/SWAT.gd
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 150
	move_speed = 100.0
	detect_range = 700.0
	shoot_range = 1000
	shoot_interval = 0.2
	damage = 45
	faction = "faction_police"
	is_hostile = false
	npc_name = "特警"
	money_drop = 25
	body_armor = 60
	body_armor_durability = 200
	head_armor = 30
	head_armor_durability = 100
	enable_combat_dash = true
	dash_chance = 0.6
	burst_chance = 0.6
	burst_count_min = 3
	burst_count_max = 6
	burst_fire_rate = 0.08

	shoot_sound = "M4_fire"
	reload_sound = "M4_reload"
	throwable_scene = load("res://src/weapons/throwables/SmokeGrenade.tscn")
	throwable_scene_alt = load("res://src/weapons/throwables/Flashbang.tscn")
	throwable_cooldown = 10.0
	throwable_chance = 0.3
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
	var vest: ItemData = load("res://resources/items/bulletproof_vest_level3.tres")
	var helmet: ItemData = load("res://resources/items/helmet_basic.tres")
	loot_pool = [
		{ "item": m4_ammo, "min_qty": 1, "max_qty": 30, "chance": 1.0 },
		{ "item": vest, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": helmet, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": m4_weapon, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
	]

	super._ready()
	if has_node("AnimationController"):
		$AnimationController.weapon_prefix = "M4"
