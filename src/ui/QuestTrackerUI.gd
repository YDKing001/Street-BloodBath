# ============================================================
# QuestTrackerUI.gd — 右上角任务追踪面板
#
# 职责：
#   - 显示所有活跃任务的标题和目标进度
#   - 目标完成时绿色显示
#   - 监听 QuestManager 信号自动刷新
#
# 父类：CanvasLayer (layer=120)
# ============================================================
extends CanvasLayer

var _panel: Panel
var _content: VBoxContainer
var _no_quest_label: Label


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_refresh()

	if QuestManager:
		QuestManager.quest_accepted.connect(_on_quest_changed)
		QuestManager.quest_completed.connect(_on_quest_completed)
		QuestManager.objective_updated.connect(_on_objective_updated)


func _build_ui() -> void:
	_panel = Panel.new()
	_panel.name = "TrackerPanel"
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.02, 0.02, 0.04, 0.85)
	panel_style.set_corner_radius_all(8)
	panel_style.border_width_left = 1
	panel_style.border_width_right = 1
	panel_style.border_width_top = 1
	panel_style.border_width_bottom = 1
	panel_style.border_color = Color(1, 0.85, 0.2, 0.3)
	_panel.add_theme_stylebox_override("panel", panel_style)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.name = "Margin"
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(margin)

	_content = VBoxContainer.new()
	_content.name = "Content"
	_content.add_theme_constant_override("separation", 4)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(_content)

	_no_quest_label = Label.new()
	_no_quest_label.name = "NoQuestLabel"
	_no_quest_label.text = "暂无任务"
	_no_quest_label.add_theme_font_size_override("font_size", 13)
	_no_quest_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
	_no_quest_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_no_quest_label)

	_position_panel()


func _position_panel() -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	_panel.position = Vector2(vs.x - 270, 80)
	# 自适应宽度
	_panel.size = Vector2(250, 0)


func _refresh() -> void:
	if not QuestManager:
		return

	# 清理
	for c in _content.get_children():
		c.queue_free()

	var quests: Array[Dictionary] = QuestManager.get_all_active_quests()
	if quests.is_empty():
		_no_quest_label = Label.new()
		_no_quest_label.text = "暂无任务"
		_no_quest_label.add_theme_font_size_override("font_size", 13)
		_no_quest_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
		_no_quest_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(_no_quest_label)
		_panel.size = Vector2(250, 30)
		_position_panel()
		return

	# 分割线样式
	var sep_style: StyleBoxFlat = StyleBoxFlat.new()
	sep_style.bg_color = Color(1, 0.85, 0.2, 0.2)
	sep_style.set_corner_radius_all(1)

	for qi in range(quests.size()):
		var quest: Dictionary = quests[qi]

		# 任务标题
		var title_lbl: Label = Label.new()
		title_lbl.text = "📋 " + quest.get("title", "")
		title_lbl.add_theme_font_size_override("font_size", 14)
		title_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(title_lbl)

		# 目标
		var all_done: bool = true
		var objectives: Array = quest.get("objectives", [])
		for obj in objectives:
			var desc_template: String = obj.get("description", "")
			var current: int = obj.get("current", 0)
			var target: int = obj.get("count", 1)
			var done: bool = current >= target
			if not done:
				all_done = false

			var line_text: String = desc_template % [current, target]
			if done:
				line_text = "✓ " + line_text

			var obj_lbl: Label = Label.new()
			obj_lbl.text = "  " + line_text
			obj_lbl.add_theme_font_size_override("font_size", 11)
			if done:
				obj_lbl.add_theme_color_override("font_color", Color(0.3, 1, 0.3, 1))
			else:
				obj_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 1))
			obj_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_content.add_child(obj_lbl)

		# 全部完成提示
		if all_done:
			var done_lbl: Label = Label.new()
			done_lbl.text = "  ✔ 全部完成，回去交任务！"
			done_lbl.add_theme_font_size_override("font_size", 11)
			done_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
			done_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_content.add_child(done_lbl)

		# 任务间分割线
		if qi < quests.size() - 1:
			var sep: HSeparator = HSeparator.new()
			sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_content.add_child(sep)

	# 等一帧让 layout 计算完成，再根据实际高度调整面板
	call_deferred("_fit_panel")


func _fit_panel() -> void:
	var h: float = 16.0  # margin top+bottom padding
	for c in _content.get_children():
		if c is Label:
			h += c.get_minimum_size().y + 2
		elif c is HSeparator:
			h += 6
	h = max(h, 30.0)
	_panel.size = Vector2(250, h)
	_position_panel()


func _on_quest_changed(_qid: String) -> void:
	_refresh()


func _on_quest_completed(_qid: String) -> void:
	await get_tree().create_timer(0.3).timeout
	_refresh()


func _on_objective_updated(_qid: String) -> void:
	print("[QuestTrackerUI] objective_updated signal received: ", _qid)
	_refresh()
