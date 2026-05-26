# src/save/SaveShortcut.gd
extends Node

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			SaveManager.save_game()
		elif event.keycode == KEY_F9:
			if SaveManager.load_latest_save():
				get_tree().change_scene_to_file(GameState.scene_path)
