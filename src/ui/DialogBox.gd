# DialogBox.gd — 底部任务对话框
#
# Panel 680×160 深色黑框，屏幕正下方
# 对话模式：空格/鼠标左键 推进
# 选择模式：W↑/S↓ 导航，回车/鼠标左键 确认，▶ 高亮
extends CanvasLayer

signal dialogue_advanced()
signal option_selected(index: int)

var _mode: int = 0
var _selected: int = 0
var _option_btns: Array = []

@onready var _panel: Panel = $Panel
@onready var _name_left: Label = $Panel/Margin/VBox/NameRow/SpeakerLeft
@onready var _name_right: Label = $Panel/Margin/VBox/NameRow/SpeakerRight
@onready var _sep: HSeparator = $Panel/Margin/VBox/HSeparator
@onready var _text: Label = $Panel/Margin/VBox/TextLabel
@onready var _opt_vbox: VBoxContainer = $Panel/Margin/VBox/OptionsBox


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()


func _position_panel() -> void:
	var vs := get_viewport().get_visible_rect().size
	_panel.position = Vector2((vs.x - _panel.size.x) / 2.0, vs.y - _panel.size.y - 20)


func show_dialog(speaker: String, text: String, is_player: bool = false) -> void:
	_mode = 1
	_clear_options()
	_set_speaker(speaker, is_player)
	_text.text = text
	_text.show()
	_sep.show()
	_opt_vbox.hide()
	_position_panel()
	show()


func show_choices(speaker: String, options: Array) -> void:
	_mode = 2
	_selected = 0
	_set_speaker(speaker, false)
	_text.hide()
	_sep.show()
	_opt_vbox.show()
	_build_options(options)
	_refresh_highlight()
	_position_panel()
	show()


func hide_all() -> void:
	_mode = 0
	_clear_options()
	hide()


func _set_speaker(name: String, is_player: bool) -> void:
	if is_player:
		_name_left.text = name
		_name_right.text = ""
	else:
		_name_left.text = ""
		_name_right.text = name


func _clear_options() -> void:
	for btn in _option_btns:
		if is_instance_valid(btn):
			btn.queue_free()
	_option_btns.clear()


func _build_options(options: Array) -> void:
	_clear_options()
	for i in range(options.size()):
		var btn := Button.new()
		btn.text = "  " + options[i]
		btn.flat = true
		btn.alignment = 0
		btn.custom_minimum_size = Vector2(0, 34)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 16)
		var idx: int = i
		btn.pressed.connect(func(): option_selected.emit(idx))
		btn.mouse_entered.connect(func():
			_selected = idx
			_refresh_highlight()
		)
		_opt_vbox.add_child(btn)
		_option_btns.append(btn)


func _refresh_highlight() -> void:
	for i in range(_option_btns.size()):
		var btn: Button = _option_btns[i]
		if not is_instance_valid(btn):
			continue
		if i == _selected:
			btn.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
			var t: String = btn.text
			if not t.begins_with("▶"):
				btn.text = "▶ " + t.lstrip(" ")
		else:
			btn.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
			var t: String = btn.text
			btn.text = "  " + t.lstrip("▶ ")


func _input(event: InputEvent) -> void:
	if _mode == 0:
		return

	if _mode == 1:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			dialogue_advanced.emit()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
			dialogue_advanced.emit()
			get_viewport().set_input_as_handled()

	elif _mode == 2:
		# W/S 在 Godot 默认映射到 move_up/move_down，↑↓ 映射到 ui_up/ui_down
		if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
			_selected = max(0, _selected - 1)
			_refresh_highlight()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
			_selected = mini(_option_btns.size() - 1, _selected + 1)
			_refresh_highlight()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
			if _option_btns.size() > 0:
				option_selected.emit(_selected)
			get_viewport().set_input_as_handled()
