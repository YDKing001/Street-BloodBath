# src/save/SaveManager.gd
extends Node

const SAVE_DIR: String = "user://saves/"

func _ready() -> void:
	DirAccess.make_dir_absolute(SAVE_DIR)

func save_game() -> String:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		GameState.save_player(player)
		GameState.save_world(player)

	var timestamp: String = Time.get_datetime_string_from_system()
	var filename: String = "save_%s.cfg" % timestamp.replace(":", "-")
	var path: String = SAVE_DIR + filename

	var config: ConfigFile = ConfigFile.new()
	config.set_value("meta", "timestamp", timestamp)
	config.set_value("meta", "scene_path", GameState.scene_path)
	config.set_value("player", "health", GameState.player_health)
	config.set_value("player", "max_health", GameState.player_max_health)
	config.set_value("player", "money", GameState.player_money)
	config.set_value("player", "weapon_damage", GameState.weapon_damage)
	config.set_value("player", "weapon_magazine", GameState.weapon_magazine)
	config.set_value("player", "weapon_fire_rate", GameState.weapon_fire_rate)
	config.set_value("player", "backpack_data", GameState.backpack_data)
	config.set_value("player", "equipment_data", GameState.equipment_data)
	config.set_value("player", "position_x", GameState.player_position.x)
	config.set_value("player", "position_y", GameState.player_position.y)
	config.set_value("time", "day", TimeManager.day)
	config.set_value("time", "minute", TimeManager.game_minute)
	for flag in GameState.quest_flags:
		config.set_value("flags", flag, GameState.quest_flags[flag])
	config.set_value("world", "enemy_data", GameState.enemy_data)
	config.save(path)
	return timestamp

func load_game(path: String) -> bool:
	var config: ConfigFile = ConfigFile.new()
	if config.load(path) != OK:
		return false
	GameState.scene_path = config.get_value("meta", "scene_path", "res://scenes/street_day.tscn")
	GameState.player_health = config.get_value("player", "health", 100)
	GameState.player_max_health = config.get_value("player", "max_health", 100)
	GameState.player_money = config.get_value("player", "money", 0)
	GameState.weapon_damage = config.get_value("player", "weapon_damage", 30)
	GameState.weapon_magazine = config.get_value("player", "weapon_magazine", 7)
	GameState.weapon_fire_rate = config.get_value("player", "weapon_fire_rate", 0.3)
	GameState.backpack_data = config.get_value("player", "backpack_data", [])
	GameState.equipment_data = config.get_value("player", "equipment_data", { "helmet": null })
	GameState.player_position = Vector2(
		config.get_value("player", "position_x", 0),
		config.get_value("player", "position_y", 0)
	)
	GameState.enemy_data = config.get_value("world", "enemy_data", [])
	TimeManager.day = config.get_value("time", "day", 1)
	TimeManager.game_minute = config.get_value("time", "minute", 720)
	if config.has_section("flags"):
		for flag in config.get_section_keys("flags"):
			GameState.quest_flags[flag] = config.get_value("flags", flag)
	TimeManager.time_changed.emit(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)
	return true

func get_save_list() -> Array:
	var list: Array = []
	var dir := DirAccess.open(SAVE_DIR)
	if dir == null:
		return list
	dir.list_dir_begin()
	var filename: String = dir.get_next()
	while filename != "":
		if not dir.current_is_dir() and filename.begins_with("save_") and filename.ends_with(".cfg"):
			var save_path: String = SAVE_DIR + filename
			var config: ConfigFile = ConfigFile.new()
			if config.load(save_path) == OK:
				var ts: String = config.get_value("meta", "timestamp", filename)
				list.append({ "path": save_path, "timestamp": ts })
		filename = dir.get_next()
	dir.list_dir_end()
	list.sort_custom(func(a, b): return a.timestamp > b.timestamp)
	return list

func delete_save(save_path: String) -> void:
	DirAccess.remove_absolute(save_path)

func has_any_save() -> bool:
	return not get_save_list().is_empty()

func load_latest_save() -> bool:
	var saves: Array = get_save_list()
	if saves.is_empty():
		return false
	return load_game(saves[0].path)

func delete_all_saves() -> void:
	var saves: Array = get_save_list()
	for entry in saves:
		DirAccess.remove_absolute(entry.path)
