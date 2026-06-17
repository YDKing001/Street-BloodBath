# src/enemies/PoliceEnemy.gd
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 100
	move_speed = 120.0
	detect_range = 600
	shoot_range = 900
	shoot_interval = 0.8
	damage = 30
	faction = "faction_police"
	money_drop = 15
	is_hostile = false
	npc_name = "警察"
	var d1: DialogueData = DialogueData.new()
	d1.speaker_name = "警察"
	d1.text = "这里很危险，市民请离开。"
	d1.next_id = -1
	var d2: DialogueData = DialogueData.new()
	d2.speaker_name = "警察"
	d2.text = "我们在找你，别跑。"
	d2.next_id = -1
	var d3: DialogueData = DialogueData.new()
	d3.speaker_name = "警察"
	d3.text = "..."
	d3.next_id = -1
	dialogue_lines = [d1, d2, d3]
	patrol_barks = ["今天真安静...", "腿都站麻了...", "什么时候下班啊...", "那家店的甜甜圈味道不错。"]
	combat_barks = ["别动！", "放下武器！", "你被逮捕了！"]
	var pistol: ItemData = load("res://resources/items/pistol.tres")
	var pistol_ammo: ItemData = load("res://resources/items/pistol_ammo.tres")
	loot_pool = [
		{ "item": pistol, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": pistol_ammo, "min_qty": 5, "max_qty": 30, "chance": 1.0 },
	]
	super._ready()
