# src/ui/MainMenu.gd
extends CanvasLayer

@onready var continue_btn: Button = $Panel/ContinueBtn

func _ready() -> void:
	if SaveManager and SaveManager.has_any_save():
		continue_btn.disabled = false
	else:
		continue_btn.disabled = true

func _on_new_game_pressed() -> void:
	GameState.player_health = GameState.player_max_health
	GameState.player_money = 0
	GameState.weapon_damage = 30
	GameState.weapon_magazine = 7
	GameState.weapon_fire_rate = 0.3
	GameState.backpack_data = []
	GameState.equipment_data = { "helmet": null }
	GameState.quest_flags.clear()
	TimeManager.day = 1
	TimeManager.game_minute = 720
	get_tree().change_scene_to_file("res://scenes/street_day.tscn")

func _on_continue_pressed() -> void:
	if SaveManager and SaveManager.load_latest_save():
		get_tree().change_scene_to_file("res://scenes/street_day.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
