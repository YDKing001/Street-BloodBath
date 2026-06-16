# src/enemies/Mercenary.gd
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 120
	move_speed = 120.0
	detect_range = 600.0
	shoot_range = 1000
	shoot_interval = 0.8
	damage = 45
	faction = "faction_police"
	is_hostile = false
	npc_name = "雇佣兵"
	money_drop = 20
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
	super._ready()
	if has_node("AnimationController"):
		$AnimationController.weapon_prefix = "M4"
