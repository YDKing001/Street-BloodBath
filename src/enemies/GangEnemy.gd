# src/enemies/GangEnemy.gd
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 100
	move_speed = 100.0
	detect_range = 400.0
	shoot_range = 900
	shoot_interval = 1.0
	damage = 30
	faction = "faction_gang"
	is_hostile = false
	npc_name = "帮派成员"
	var d1: DialogueData = DialogueData.new()
	d1.speaker_name = "帮派成员"
	d1.text = "嘿，你在这片街区干什么？"
	d1.next_id = -1
	var d2: DialogueData = DialogueData.new()
	d2.speaker_name = "帮派成员"
	d2.text = "别惹麻烦，快走开。"
	d2.next_id = -1
	var d3: DialogueData = DialogueData.new()
	d3.speaker_name = "帮派成员"
	d3.text = "再不滚开，我要干你了！"
	d3.next_id = -1
	dialogue_lines = [d1, d2, d3]
	combat_barks = ["干死他！", "搞什么！", "弄他！"]
	var pistol: ItemData = load("res://resources/items/pistol.tres")
	var pistol_ammo: ItemData = load("res://resources/items/pistol_ammo.tres")
	loot_pool = [
		{ "item": pistol, "min_qty": 1, "max_qty": 1, "chance": 1.0 },
		{ "item": pistol_ammo, "min_qty": 5, "max_qty": 30, "chance": 1.0 },
	]
	super._ready()
