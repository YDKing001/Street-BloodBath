# src/level/GameState.gd
extends Node

var player_health: int = 5
var player_max_health: int = 5
var player_money: int = 0
var weapon_damage: int = 1
var weapon_magazine: int = 7
var weapon_fire_rate: float = 0.3
var quest_flags: Dictionary = {}

func set_flag(flag: String, value: bool = true) -> void:
	quest_flags[flag] = value

func has_flag(flag: String) -> bool:
	return quest_flags.get(flag, false)

func save_player(player: Node) -> void:
	if not player:
		return
	player_health = player.health
	player_max_health = player.max_health
	player_money = player.money
	if player.weapon and player.weapon.weapon_data:
		weapon_damage = player.weapon.weapon_data.damage
		weapon_magazine = player.weapon.weapon_data.magazine_size
		weapon_fire_rate = player.weapon.weapon_data.fire_rate

func apply_to_player(player: Node) -> void:
	if not player:
		return
	player.health = player_health
	player.max_health = player_max_health
	player.money = player_money
	if player.weapon and player.weapon.weapon_data:
		player.weapon.weapon_data.damage = weapon_damage
		player.weapon.weapon_data.magazine_size = weapon_magazine
		player.weapon.weapon_data.fire_rate = weapon_fire_rate
		player.weapon.current_ammo = weapon_magazine
	player.health_changed.emit(player.health, player.max_health)
	player.money_changed.emit(player.money)
