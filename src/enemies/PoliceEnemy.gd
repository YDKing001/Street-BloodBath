# src/enemies/PoliceEnemy.gd
extends "res://src/enemies/EnemyBase.gd"

func _ready() -> void:
	max_health = 4
	move_speed = 120.0
	detect_range = 450.0
	shoot_range = 350.0
	shoot_interval = 0.8
	damage = 30
	faction = "faction_police"
	money_drop = 15
	super._ready()
