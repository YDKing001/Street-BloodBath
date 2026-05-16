# src/save/SaveManager.gd
extends Node

const SAVE_PATH: String = "user://save_data.cfg"

func save_game() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("player", "health", GameState.player_health)
	config.set_value("player", "max_health", GameState.player_max_health)
	config.set_value("player", "money", GameState.player_money)
	config.set_value("player", "weapon_damage", GameState.weapon_damage)
	config.set_value("player", "weapon_magazine", GameState.weapon_magazine)
	config.set_value("player", "weapon_fire_rate", GameState.weapon_fire_rate)
	config.set_value("time", "day", TimeManager.day)
	config.set_value("time", "minute", TimeManager.game_minute)
	for flag in GameState.quest_flags:
		config.set_value("flags", flag, GameState.quest_flags[flag])
	config.save(SAVE_PATH)

func load_game() -> bool:
	var config: ConfigFile = ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return false
	GameState.player_health = config.get_value("player", "health", 5)
	GameState.player_max_health = config.get_value("player", "max_health", 5)
	GameState.player_money = config.get_value("player", "money", 0)
	GameState.weapon_damage = config.get_value("player", "weapon_damage", 1)
	GameState.weapon_magazine = config.get_value("player", "weapon_magazine", 7)
	GameState.weapon_fire_rate = config.get_value("player", "weapon_fire_rate", 0.3)
	TimeManager.day = config.get_value("time", "day", 1)
	TimeManager.game_minute = config.get_value("time", "minute", 720)
	if config.has_section("flags"):
		for flag in config.get_section_keys("flags"):
			GameState.quest_flags[flag] = config.get_value("flags", flag)
	TimeManager.time_changed.emit(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
	DirAccess.remove_absolute(SAVE_PATH)
