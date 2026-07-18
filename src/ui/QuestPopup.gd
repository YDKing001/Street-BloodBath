# ============================================================
# QuestPopup.gd — 任务接受/完成中央弹窗
#
# 职责：
#   - 显示"任务接受"或"任务完成"的全屏弹窗
#   - 展示任务标题、描述、奖励
#   - 入场动画（缩放+淡入）
#   - 按 E/Enter 关闭
#
# 父类：CanvasLayer (layer=260)
# 使用方式：QuestPopup.show_accept(quest_data) / show_complete(quest_data)
# ============================================================
extends CanvasLayer

signal popup_closed()

var _panel: Panel
var _title_label: Label
var _quest_title: Label
var _desc_label: Label
var _rewards_label: Label
var _rewards_items: VBoxContainer
var _prompt_label: Label
var _tween: Tween
var _built: bool = false


func _ready() -> void:
	layer = 260
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	_ensure_built()


func _ensure_built() -> void:
	if _built:
		return
	_build_ui()
	_built = true


func _build_ui() -> void:
	# 全屏背景遮罩
	var bg := ColorRect.new()
	bg.name = "BG"
	bg.size = DisplayServer.window_get_size()
	bg.color = Color(0, 0, 0, 0.7)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	# 中央面板
	_panel = Panel.new()
	_panel.name = "Panel"
	_panel.size = Vector2(500, 340)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.05, 0.05, 0.08, 0.95)
	panel_style.set_corner_radius_all(12)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(1, 0.85, 0.2, 0.6)
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	# 弹窗标题（任务接受 / 任务完成）
	_title_label = Label.new()
	_title_label.name = "TitleLabel"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 24)
	_title_label.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
	_title_label.size = Vector2(460, 36)
	_title_label.position = Vector2(20, 16)
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_title_label)

	# 任务名
	_quest_title = Label.new()
	_quest_title.name = "QuestTitle"
	_quest_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quest_title.add_theme_font_size_override("font_size", 20)
	_quest_title.add_theme_color_override("font_color", Color.WHITE)
	_quest_title.size = Vector2(460, 28)
	_quest_title.position = Vector2(20, 56)
	_quest_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_quest_title)

	# 分隔线
	var sep := HSeparator.new()
	sep.name = "Separator"
	sep.size = Vector2(440, 4)
	sep.position = Vector2(30, 92)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(sep)

	# 描述
	_desc_label = Label.new()
	_desc_label.name = "DescLabel"
	_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_font_size_override("font_size", 15)
	_desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8, 1))
	_desc_label.size = Vector2(440, 60)
	_desc_label.position = Vector2(30, 104)
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_desc_label)

	# 奖励标签
	_rewards_label = Label.new()
	_rewards_label.name = "RewardsLabel"
	_rewards_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_rewards_label.add_theme_font_size_override("font_size", 14)
	_rewards_label.add_theme_color_override("font_color", Color(0.3, 1, 0.3, 1))
	_rewards_label.size = Vector2(440, 24)
	_rewards_label.position = Vector2(30, 170)
	_rewards_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_rewards_label)

	# 奖励物品列表
	_rewards_items = VBoxContainer.new()
	_rewards_items.name = "RewardsItems"
	_rewards_items.position = Vector2(30, 196)
	_rewards_items.size = Vector2(440, 60)
	_rewards_items.add_theme_constant_override("separation", 2)
	_rewards_items.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_rewards_items)

	# 底部提示
	_prompt_label = Label.new()
	_prompt_label.name = "PromptLabel"
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 13)
	_prompt_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	_prompt_label.size = Vector2(460, 22)
	_prompt_label.position = Vector2(20, 300)
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_prompt_label)

	# bg 点击关闭
	bg.gui_input.connect(_on_bg_clicked)


func _position_panel() -> void:
	var vs := get_viewport().get_visible_rect().size
	_panel.position = (vs - _panel.size) / 2.0
	for child in get_children():
		if child is ColorRect:
			child.size = vs


func show_accept(quest_data: Dictionary) -> void:
	_ensure_built()
	AudioManager.play_ui("quest_accept")
	_position_panel()
	_title_label.text = "◈  任务接受  ◈"
	_title_label.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
	_quest_title.text = quest_data.get("title", "")
	_desc_label.text = quest_data.get("description", "")

	# 奖励
	var money: int = quest_data.get("rewards_money", 0)
	var items: Array = quest_data.get("rewards_items", [])
	var xp_r: int = quest_data.get("xp_reward", 0)

	var reward_lines: String = ""
	if money > 0:
		reward_lines += "💰 $%d" % money
	if xp_r > 0:
		if reward_lines != "": reward_lines += "  "
		reward_lines += "⭐ %d XP" % xp_r
	if not items.is_empty():
		if reward_lines != "": reward_lines += "  "
		reward_lines += "📦"
	_rewards_label.text = reward_lines

	# 清空旧物品显示
	for c in _rewards_items.get_children():
		c.queue_free()

	for item_data in items:
		var path: String = item_data.get("path", "")
		var qty: int = item_data.get("qty", 1)
		if path != "" and ResourceLoader.exists(path):
			var item := ResourceLoader.load(path) as ItemData
			if item:
				var hbox := HBoxContainer.new()
				hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var icon := TextureRect.new()
				icon.texture = item.icon
				icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.size = Vector2(20, 20)
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				hbox.add_child(icon)
				var lbl := Label.new()
				lbl.text = " %s ×%d" % [item.item_name, qty]
				lbl.add_theme_font_size_override("font_size", 13)
				lbl.add_theme_color_override("font_color", item.rarity_color)
				lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				hbox.add_child(lbl)
				_rewards_items.add_child(hbox)

	if money > 0 or not items.is_empty():
		_rewards_label.show()
		_rewards_items.show()
	else:
		_rewards_label.hide()
		_rewards_items.hide()

	_prompt_label.text = "按 E 继续"

	# 入场动画
	show()
	_animate_in()


func show_complete(quest_data: Dictionary) -> void:
	_ensure_built()
	AudioManager.play_ui("quest_complete")
	_position_panel()
	_title_label.text = "◈  任务完成  ◈"
	_title_label.add_theme_color_override("font_color", Color(0.3, 1, 0.3, 1))
	_quest_title.text = quest_data.get("title", "")
	_desc_label.text = quest_data.get("description", "")

	var money: int = quest_data.get("rewards_money", 0)
	var items: Array = quest_data.get("rewards_items", [])
	var xp_r: int = quest_data.get("xp_reward", 0)

	var reward_lines: String = ""
	if money > 0:
		reward_lines += "💰 $%d" % money
	if xp_r > 0:
		if reward_lines != "": reward_lines += "  "
		reward_lines += "⭐ %d XP" % xp_r
	if not items.is_empty():
		if reward_lines != "": reward_lines += "  "
		reward_lines += "📦"
	_rewards_label.text = reward_lines

	# 清空旧物品显示
	for c in _rewards_items.get_children():
		c.queue_free()

	for item_data in items:
		var path: String = item_data.get("path", "")
		var qty: int = item_data.get("qty", 1)
		if path != "" and ResourceLoader.exists(path):
			var item := ResourceLoader.load(path) as ItemData
			if item:
				var hbox := HBoxContainer.new()
				hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var icon := TextureRect.new()
				icon.texture = item.icon
				icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.size = Vector2(20, 20)
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				hbox.add_child(icon)
				var lbl := Label.new()
				lbl.text = " %s ×%d" % [item.item_name, qty]
				lbl.add_theme_font_size_override("font_size", 13)
				lbl.add_theme_color_override("font_color", item.rarity_color)
				lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				hbox.add_child(lbl)
				_rewards_items.add_child(hbox)

	if money > 0 or not items.is_empty():
		_rewards_label.show()
		_rewards_items.show()
	else:
		_rewards_label.hide()
		_rewards_items.hide()

	_prompt_label.text = "按 E 继续"

	show()
	_animate_in()


func _animate_in() -> void:
	_panel.modulate.a = 0
	_panel.scale = Vector2(0.85, 0.85)
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_tween.tween_property(_panel, "modulate:a", 1.0, 0.35)
	_tween.tween_property(_panel, "scale", Vector2(1.0, 1.0), 0.4)


func _on_bg_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_close()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_panel, "modulate:a", 0.0, 0.2)
	tw.tween_property(_panel, "scale", Vector2(0.9, 0.9), 0.2)
	tw.tween_callback(func():
		hide()
		popup_closed.emit()
	)
