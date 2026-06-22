# ============================================================
# PauseMenu.gd — 暂停菜单
#
# 职责：ESC暂停、存档/读档槽位管理、返回主菜单、退出游戏
# 父类：CanvasLayer
# ============================================================
extends CanvasLayer

@onready var panel: Panel = $Panel
@onready var save_list: VBoxContainer = $Panel/ScrollContainer/SaveList
@onready var confirm_panel: Panel = $ConfirmPanel
@onready var confirm_label: Label = $ConfirmPanel/ConfirmLabel

var _esc_ready: bool = false
var _pending_delete_path: String = ""


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_unhandled_input(true)
	confirm_panel.hide()


func _process(_delta: float) -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if not _esc_ready:
		_esc_ready = true
		return
	if event.is_action_pressed("ui_cancel"):
		if confirm_panel.visible:
			_confirm_no()
		elif visible:
			close_menu()
		else:
			open_menu()


func open_menu() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_ui_mode"):
		ch.enter_ui_mode()
	_refresh_save_list()
	show()
	get_tree().paused = true


func close_menu() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_game_mode"):
		ch.enter_game_mode()
	hide()
	get_tree().paused = false


func _refresh_save_list() -> void:
	for c in save_list.get_children():
		c.queue_free()

	var saves: Array = SaveManager.get_save_list()
	if saves.is_empty():
		var empty_label := Label.new()
		empty_label.text = "暂无存档"
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		save_list.add_child(empty_label)
		return

	for entry in saves:
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(0, 32)

		var label := Label.new()
		label.text = entry.timestamp
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(label)

		var load_btn := Button.new()
		load_btn.text = "加载"
		load_btn.custom_minimum_size = Vector2(50, 28)
		load_btn.pressed.connect(_on_load_slot.bind(entry.path))
		row.add_child(load_btn)

		var del_btn := Button.new()
		del_btn.text = "删除"
		del_btn.custom_minimum_size = Vector2(50, 28)
		del_btn.pressed.connect(_on_delete_click.bind(entry.path, entry.timestamp))
		row.add_child(del_btn)

		save_list.add_child(row)


func _on_save_pressed() -> void:
	var ts: String = SaveManager.save_game()
	_refresh_save_list()
	var ok := Label.new()
	ok.text = "已保存: %s" % ts
	ok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ok.add_theme_color_override("font_color", Color.GREEN)
	save_list.add_child(ok)
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(ok):
		ok.queue_free()


func _on_load_slot(path: String) -> void:
	if not SaveManager.load_game(path):
		return
	get_tree().paused = false
	get_tree().change_scene_to_file(GameState.scene_path)


func _on_delete_click(path: String, timestamp: String) -> void:
	_pending_delete_path = path
	confirm_label.text = "确认删除存档？\n%s" % timestamp
	confirm_panel.show()


func _confirm_yes() -> void:
	if _pending_delete_path != "":
		SaveManager.delete_save(_pending_delete_path)
		_pending_delete_path = ""
	confirm_panel.hide()
	_refresh_save_list()


func _confirm_no() -> void:
	_pending_delete_path = ""
	confirm_panel.hide()


func _on_quit_pressed() -> void:
	get_tree().paused = false
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_ui_mode"):
		ch.enter_ui_mode()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
