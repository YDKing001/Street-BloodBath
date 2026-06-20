# ShootController.gd — 射击控制器（计时 + burst + windup，不含 can_shoot）
class_name ShootController
extends Node

var fire_timer: float = 0.0
var burst_remaining: int = 0
var burst_timer: float = 0.0
var windup_active: bool = false
var windup_remaining: float = 0.0
var stun_remaining: float = 0.0

@export var fire_rate: float = 0.3
@export var burst_chance: float = 0.0
@export var burst_count_min: int = 3
@export var burst_count_max: int = 6
@export var burst_fire_rate: float = 0.1
@export var attack_windup: float = 0.25

signal stun_ended()

func _process(delta):
	if stun_remaining > 0:
		stun_remaining -= delta
		if stun_remaining <= 0:
			stun_ended.emit()

func stun(duration: float):
	stun_remaining = duration

func consume_shot():
	fire_timer = fire_rate
