# DeathScreen.gd — 死亡界面（截图背景 + 战后统计）
extends CanvasLayer

var _kills_police: int = 0
var _kills_gang: int = 0
var _kills_mercenary: int = 0


func _ready() -> void:
	add_to_group("death_screen")
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	if GameState.death_screenshot:
		$ScreenshotBg.texture = GameState.death_screenshot


func show_death(kp: int = 0, kg: int = 0, km: int = 0) -> void:
	show()
	_kills_police = kp
	_kills_gang = kg
	_kills_mercenary = km
	$StatsBox/KillsLabel.text = "击杀 警察:%d  帮派:%d  雇佣兵:%d" % [kp, kg, km]
	_fade_in()


func _fade_in() -> void:
	var fade := ColorRect.new()
	fade.name = "FadeIn"
	fade.color = Color(0, 0, 0, 1)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	move_child(fade, 0)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, 2.0)
	tw.tween_callback(fade.queue_free)


func _on_load_pressed() -> void:
	if SaveManager.has_any_save():
		SaveManager.load_latest_save()
		get_tree().paused = false
		get_tree().change_scene_to_file(GameState.scene_path)


func _on_quit_pressed() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
