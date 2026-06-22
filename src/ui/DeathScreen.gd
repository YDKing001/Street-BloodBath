# ============================================================
# DeathScreen.gd — 死亡画面
#
# 职责：死亡文字显示、重新开始/返回主菜单按钮、画面渐暗效果
# 父类：CanvasLayer
# ============================================================
extends CanvasLayer

func _ready() -> void:
	add_to_group("death_screen")
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_death() -> void:
	show()

func _on_load_pressed() -> void:
	if SaveManager.has_any_save():
		SaveManager.load_latest_save()
		get_tree().paused = false
		get_tree().change_scene_to_file(GameState.scene_path)

func _on_quit_pressed() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
