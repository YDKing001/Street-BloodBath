# ============================================================
# MainMenu.gd — 主菜单
#
# 职责：继续游戏/新游戏按钮、读取存档状态、初始化GameState
# 父类：CanvasLayer
# ============================================================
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
	GameState.player_position = Vector2.ZERO
	GameState.enemy_data = []
	TimeManager.day = 1
	TimeManager.game_minute = 720
	get_tree().change_scene_to_file("res://scenes/street_bc.tscn")

func _on_continue_pressed() -> void:
	if SaveManager and SaveManager.load_latest_save():
		get_tree().change_scene_to_file(GameState.scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()
