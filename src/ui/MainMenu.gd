# MainMenu.gd — 主菜单（纯黑背景 + 涂鸦标题 + 呼吸抖动）
extends CanvasLayer

@onready var continue_btn: Button = $BtnPanel/ContinueBtn


func _ready() -> void:
	if SaveManager and SaveManager.has_any_save():
		continue_btn.disabled = false
	_start_title_effects()


func _start_title_effects() -> void:
	var tw := create_tween()
	tw.set_loops()
	tw.tween_property($TitlePanel/TitleTex, "modulate:a", 0.85, 1.5)
	tw.tween_property($TitlePanel/TitleTex, "modulate:a", 1.0, 1.5)

	_animate_blood($TitlePanel/BloodDrip, 1.8)
	_animate_blood($TitlePanel/BloodDrip2, 2.3)


func _animate_blood(drip: ColorRect, duration: float) -> void:
	var orig_y := drip.position.y
	var tw := create_tween()
	tw.set_loops()
	tw.tween_property(drip, "position:y", orig_y + 2, duration)
	tw.parallel().tween_property(drip, "modulate:a", 0.2, duration)
	tw.tween_property(drip, "position:y", orig_y, 0.1)
	tw.parallel().tween_property(drip, "modulate:a", 0.8, 0.1)


func _process(_delta: float) -> void:
	var title := $TitlePanel/TitleTex
	# 呼吸效果
	var pulse := sin(Time.get_ticks_msec() * 0.0015) * 0.1
	title.modulate.a = 0.9 + pulse

	# 随机微抖
	if randi() % 30 == 0:
		title.position = Vector2(-21, -1)
	else:
		title.position = Vector2(-20, 0)


func _on_new_game_pressed() -> void:
	GameState.player_health = GameState.player_max_health
	GameState.player_money = 1250
	GameState.backpack_data = []
	GameState.equipment_data = { "helmet": null }
	GameState.quest_flags.clear()
	GameState.player_position = Vector2.ZERO
	GameState.enemy_data = []
	GameState.death_screenshot = null
	TimeManager.day = 7
	TimeManager.game_minute = 480
	get_tree().change_scene_to_file("res://scenes/street_bc.tscn")


func _on_continue_pressed() -> void:
	if SaveManager and SaveManager.load_latest_save():
		get_tree().change_scene_to_file(GameState.scene_path)


func _on_quit_pressed() -> void:
	get_tree().quit()
