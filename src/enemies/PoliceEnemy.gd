# src/enemies/PoliceEnemy.gd
extends "res://src/enemies/ChaseEnemy.gd"

func _ready() -> void:
	max_health = 4
	move_speed = 120.0
	detect_range = 450.0
	shoot_range = 350.0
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
	super._ready()
