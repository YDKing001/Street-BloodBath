# src/enemies/GangEnemy.gd
extends "res://src/enemies/EnemyBase.gd"

func _ready() -> void:
	max_health = 3
	move_speed = 100.0
	detect_range = 400.0
	shoot_range = 300.0
	shoot_interval = 1.0
	damage = 30
	faction = "faction_gang"
	super._ready()
