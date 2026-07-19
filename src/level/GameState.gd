# src/level/GameState.gd
extends Node

var player_health: int = 10000
var player_max_health: int = 10000
var player_money: int = 200000
var player_level: int = 1
var player_xp: int = 0
var weapon_damage: int = 30
var weapon_magazine: int = 7
var weapon_fire_rate: float = 0.3
var quest_flags: Dictionary = {}
var backpack_data: Array = []
var equipment_data: Dictionary = { "helmet": null }
var scene_path: String = "res://scenes/street_bc.tscn"
var player_position: Vector2 = Vector2.ZERO
var seen_items: Dictionary = {}
var enemy_data: Array = []
var head_armor: int = 0
var head_armor_max: int = 30
var head_armor_durability: int = 0
var body_armor: int = 0
var body_armor_max: int = 60
var body_armor_durability: int = 0
var last_entry_position: Vector2 = Vector2.ZERO
var use_entry_position: bool = false
var death_screenshot: Texture2D = null

func set_flag(flag: String, value: bool = true) -> void:
	quest_flags[flag] = value

func has_flag(flag: String) -> bool:
	return quest_flags.get(flag, false)


func mark_item_seen(item_path: String) -> void:
	seen_items[item_path] = true


func is_item_seen(item_path: String) -> bool:
	return seen_items.get(item_path, false)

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
	# 备用：runtime创建的ItemData resource_path为空，存WeaponBase路径
	if player.weapon and player.weapon.weapon_data:
		equipment_data["weapon_data_path"] = player.weapon.weapon_data.resource_path
	equipment_data["head_armor"] = player.head_armor
	equipment_data["head_armor_max"] = player.head_armor_max
	equipment_data["head_armor_durability"] = player.head_armor_durability
	equipment_data["body_armor"] = player.body_armor
	equipment_data["body_armor_max"] = player.body_armor_max
	equipment_data["body_armor_durability"] = player.body_armor_durability
	equipment_data["current_ammo"] = player.weapon.current_ammo if player.weapon else 0
	equipment_data["vest"] = player.equipment.vest.resource_path if player.equipment.vest else null

func save_world(player: Node) -> void:
	if not player:
		return
	player_position = player.global_position
	var scene = player.get_tree().current_scene
	scene_path = scene.scene_file_path

	enemy_data = []
	for enemy in player.get_tree().get_nodes_in_group("enemies"):
		enemy_data.append({
			"faction": enemy.get("faction"),
			"health": enemy.get("health"),
			"is_dead": enemy.get("is_dying"),
			"is_hostile": enemy.get("is_hostile"),
			"pos_x": enemy.global_position.x,
			"pos_y": enemy.global_position.y,
		})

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
			var bp_item = load(entry.path) as ItemData
			if bp_item:
				player.backpack[i] = { "item": bp_item, "quantity": entry.qty }

	player.head_armor = equipment_data.get("head_armor", 0)
	player.head_armor_max = equipment_data.get("head_armor_max", 30)
	player.head_armor_durability = equipment_data.get("head_armor_durability", 0)
	player.body_armor = equipment_data.get("body_armor", 0)
	player.body_armor_max = equipment_data.get("body_armor_max", 60)
	player.body_armor_durability = equipment_data.get("body_armor_durability", 0)

	if equipment_data.has("helmet") and equipment_data.helmet:
		var helm = load(equipment_data.helmet) as ItemData
		if helm:
			player.equipment.helmet = helm

	if equipment_data.has("vest") and equipment_data.vest:
		var vest = load(equipment_data.vest) as ItemData
		if vest:
			player.equipment.vest = vest

	if equipment_data.has("weapon") and equipment_data.weapon:
		# 标准恢复：从 ItemData .tres 加载
		var wpn = load(equipment_data.weapon) as ItemData
		if wpn and player.has_method("_equip_weapon"):
			player._equip_weapon(wpn)
			player.weapon.current_ammo = equipment_data.get("current_ammo", 0)
			player.weapon.ammo_changed.emit(player.weapon.current_ammo, player.weapon.weapon_data.magazine_size)
	elif equipment_data.has("weapon_data_path") and equipment_data.weapon_data_path:
		# 备用恢复：从 WeaponBase .tres 重建 ItemData（runtime创建的武器）
		var wdata = load(equipment_data.weapon_data_path)
		if wdata and player.has_method("_equip_weapon"):
			var rebuilt := ItemData.new()
			rebuilt.item_name = wdata.weapon_name
			rebuilt.item_type = ItemData.ItemType.WEAPON
			rebuilt.weapon_data = wdata
			rebuilt.icon = wdata.world_texture
			player._equip_weapon(rebuilt)
			player.weapon.current_ammo = equipment_data.get("current_ammo", 0)
			player.weapon.ammo_changed.emit(player.weapon.current_ammo, player.weapon.weapon_data.magazine_size)

	# 商店入口位置恢复（优先于普通存档位置）
	if use_entry_position and last_entry_position != Vector2.ZERO:
		player.global_position = last_entry_position + Vector2(0, 30)
		use_entry_position = false
	elif player_position != Vector2.ZERO:
		player.global_position = player_position

	player.health_changed.emit(player.health, player.max_health)
	player.money_changed.emit(player.money)
	player.equipment_changed.emit("helmet")
	player.equipment_changed.emit("weapon")
func apply_to_enemies() -> void:
	var tree = Engine.get_main_loop() as SceneTree
	if not tree:
		return
	for enemy in tree.get_nodes_in_group("enemies"):
		for saved in enemy_data:
			if enemy.get("faction") != saved.get("faction"):
				continue
			var d = enemy.global_position.distance_to(Vector2(saved.get("pos_x", 0), saved.get("pos_y", 0)))
			if d < 32:
				if saved.get("is_dead", false):
					enemy.queue_free()
				else:
					if saved.has("health"):
						enemy.set("health", saved.health)
					if saved.has("is_hostile"):
						enemy.set("is_hostile", saved.is_hostile)
				break
