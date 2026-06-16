# src/enemies/SWAT.gd
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 150
	move_speed = 100.0
	detect_range = 700.0
	shoot_range = 1000
	shoot_interval = 0.7
	damage = 45
	faction = "faction_police"
	is_hostile = false
	npc_name = "特警"
	money_drop = 25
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
	super._ready()
	if has_node("AnimationController"):
		$AnimationController.weapon_prefix = "M4"
