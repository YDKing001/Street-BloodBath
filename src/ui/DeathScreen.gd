# src/ui/DeathScreen.gd
extends CanvasLayer

func _ready() -> void:
	add_to_group("death_screen")
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_death() -> void:
	show()
	# 不暂停，让死亡动画继续播

func _on_load_pressed() -> void:
	if SaveManager.has_save():
		SaveManager.load_game()
		get_tree().paused = false
		get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().quit()
