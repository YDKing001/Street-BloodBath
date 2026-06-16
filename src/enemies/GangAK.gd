# src/enemies/GangAK.gd
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 100
	move_speed = 100.0
	detect_range = 400.0
	shoot_range = 900
	shoot_interval = 1.0
	damage = 50
	faction = "faction_gang"
	is_hostile = false
	npc_name = "帮派枪手"
	money_drop = 15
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
	super._ready()
	if has_node("AnimationController"):
		$AnimationController.weapon_prefix = "AK"
