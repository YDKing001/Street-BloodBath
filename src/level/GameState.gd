# src/level/GameState.gd
extends Node

var player_health: int = 100
var player_max_health: int = 100
var player_money: int = 0
var weapon_damage: int = 30
var weapon_magazine: int = 7
var weapon_fire_rate: float = 0.3
var quest_flags: Dictionary = {}
var backpack_data: Array = []
var equipment_data: Dictionary = { "helmet": null }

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

	backpack_data = []
	for i in range(player.backpack_size):
		var slot = player.backpack[i]
		if slot != null:
			backpack_data.append({ "path": slot.item.resource_path, "qty": slot.quantity })

	equipment_data = {}
	equipment_data["helmet"] = player.equipment.helmet.resource_path if player.equipment.helmet else null
	equipment_data["weapon"] = player.equipment.weapon.resource_path if player.equipment.weapon else null
	equipment_data["player_armor"] = player.player_armor
	equipment_data["helmet_durability"] = player.helmet_durability
	equipment_data["current_ammo"] = player.weapon.current_ammo if player.weapon else 0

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

	for i in range(min(backpack_data.size(), player.backpack_size)):
		var entry = backpack_data[i]
		if entry != null and "path" in entry and entry.path:
			var item = load(entry.path) as ItemData
			if item:
				player.backpack[i] = { "item": item, "quantity": entry.qty }

	player.player_armor = equipment_data.get("player_armor", 0)
	player.helmet_durability = equipment_data.get("helmet_durability", 0)

	if equipment_data.has("helmet") and equipment_data.helmet:
		var item = load(equipment_data.helmet) as ItemData
		if item:
			player.equipment.helmet = item

	if equipment_data.has("weapon") and equipment_data.weapon:
		var item = load(equipment_data.weapon) as ItemData
		if item and player.has_method("_equip_weapon"):
			player._equip_weapon(item)
			player.weapon.current_ammo = equipment_data.get("current_ammo", 0)
			player.weapon.ammo_changed.emit(player.weapon.current_ammo, player.weapon.weapon_data.magazine_size)

	player.health_changed.emit(player.health, player.max_health)
	player.money_changed.emit(player.money)
	player.equipment_changed.emit("helmet")
	player.equipment_changed.emit("weapon")
