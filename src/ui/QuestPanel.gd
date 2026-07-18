# ============================================================
# QuestPanel.gd — 任务日志面板（全屏）
#
# 职责：
#   - 按 J 键打开/关闭
#   - 四个分类：可接任务 / 进行中 / 已完成 / 进阶任务
#   - 锁定任务只显示名字，隐藏描述（神秘感）
#   - 鼠标点击选中 + 悬停高亮 + 滚轮滚动 + 键盘导航
#
# 父类：CanvasLayer (layer=200)
# 参考：无人深空 / 三角洲行动 / 燕云十六声 任务面板
# ============================================================
extends CanvasLayer

enum Tab { AVAILABLE, ACTIVE, COMPLETED, LOCKED }

var _bg: ColorRect
var _panel: Panel
var _title_label: Label
var _tabs: Array[Button] = []
var _current_tab: int = Tab.AVAILABLE
var _quest_list: VBoxContainer
var _scroll: ScrollContainer
var _selected_index: int = 0
var _visible_quests: Array[Dictionary] = []
var _built: bool = false


func _ready() -> void:
	add_to_group("quest_panel")
	layer = 200
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	_build_ui()


func _build_ui() -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size

	# 全屏暗色背景
	_bg = ColorRect.new()
	_bg.name = "BG"
	_bg.size = vs
	_bg.color = Color(0, 0, 0, 0.75)
	_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_bg.gui_input.connect(_on_bg_clicked)
	add_child(_bg)

	# 主面板
	_panel = Panel.new()
	_panel.name = "MainPanel"
	var panel_w: float = minf(vs.x - 80, 800)
	var panel_h: float = minf(vs.y - 60, 520)
	_panel.size = Vector2(panel_w, panel_h)
	_panel.position = (vs - _panel.size) / 2.0
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.03, 0.03, 0.06, 0.96)
	panel_style.set_corner_radius_all(10)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(1, 0.85, 0.2, 0.5)
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	# 标题栏
	var header: HBoxContainer = HBoxContainer.new()
	header.name = "Header"
	header.size = Vector2(panel_w - 20, 36)
	header.position = Vector2(10, 6)
	_panel.add_child(header)

	_title_label = Label.new()
	_title_label.name = "TitleLabel"
	_title_label.text = "◈  任务日志"
	_title_label.add_theme_font_size_override("font_size", 20)
	_title_label.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_title_label)

	var close_hint: Label = Label.new()
	close_hint.name = "CloseHint"
	close_hint.text = "[J] 关闭  |  点击空白处关闭"
	close_hint.add_theme_font_size_override("font_size", 12)
	close_hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	close_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(close_hint)

	# 分隔线
	var sep: HSeparator = HSeparator.new()
	sep.name = "SepTop"
	sep.size = Vector2(panel_w - 20, 4)
	sep.position = Vector2(10, 46)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(sep)

	# ====== 左侧分类标签栏 ======
	var sidebar: VBoxContainer = VBoxContainer.new()
	sidebar.name = "Sidebar"
	sidebar.size = Vector2(130, panel_h - 56)
	sidebar.position = Vector2(8, 54)
	sidebar.add_theme_constant_override("separation", 4)
	sidebar.mouse_filter = Control.MOUSE_FILTER_PASS
	_panel.add_child(sidebar)

	var tab_names: Array[String] = ["● 可接任务", "● 进行中", "● 已完成", "● 进阶任务"]
	for i in range(tab_names.size()):
		var btn: Button = Button.new()
		btn.name = "Tab_%d" % i
		btn.text = tab_names[i]
		btn.flat = true
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(120, 34)
		btn.add_theme_font_size_override("font_size", 14)
		var idx: int = i
		btn.pressed.connect(func(): _switch_tab(idx))
		sidebar.add_child(btn)
		_tabs.append(btn)

	# ====== 右侧内容 ======
	var content_x: float = 150
	var content_w: float = panel_w - content_x - 10

	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.size = Vector2(content_w, panel_h - 56)
	_scroll.position = Vector2(content_x, 54)
	_scroll.follow_focus = true
	_panel.add_child(_scroll)

	_quest_list = VBoxContainer.new()
	_quest_list.name = "QuestList"
	_quest_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quest_list.add_theme_constant_override("separation", 6)
	_quest_list.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.add_child(_quest_list)

	# 右侧竖分隔线
	var vsep: VSeparator = VSeparator.new()
	vsep.name = "VSep"
	vsep.size = Vector2(4, panel_h - 58)
	vsep.position = Vector2(content_x - 6, 56)
	vsep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(vsep)

	_refresh_tab()


# ====== Tab 切换 ======

func _switch_tab(idx: int) -> void:
	_current_tab = idx
	_selected_index = 0
	_refresh_tab()


func _refresh_tab() -> void:
	# 更新标签高亮
	for i in range(_tabs.size()):
		var btn: Button = _tabs[i]
		if i == _current_tab:
			btn.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
		else:
			btn.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6, 1))

	# 清空列表
	for c in _quest_list.get_children():
		c.queue_free()
	_visible_quests.clear()

	# 加载对应分类
	match _current_tab:
		Tab.AVAILABLE:
			_visible_quests = QuestManager.get_available_quests_full()
		Tab.ACTIVE:
			_visible_quests = QuestManager.get_all_active_quests()
		Tab.COMPLETED:
			_visible_quests = QuestManager.get_completed_quests_full()
		Tab.LOCKED:
			_visible_quests = QuestManager.get_locked_quests()

	# 构建列表
	if _visible_quests.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = _get_empty_text()
		empty_lbl.add_theme_font_size_override("font_size", 14)
		empty_lbl.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
		empty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_quest_list.add_child(empty_lbl)
	else:
		for i in range(_visible_quests.size()):
			var entry: Panel = _build_quest_entry(i)
			_quest_list.add_child(entry)

	# 钳制选中索引
	_selected_index = clampi(_selected_index, 0, max(0, _visible_quests.size() - 1))
	_highlight_selected()


func _get_empty_text() -> String:
	match _current_tab:
		Tab.AVAILABLE: return "  没有可接的任务"
		Tab.ACTIVE: return "  当前没有进行中的任务"
		Tab.COMPLETED: return "  还没有完成任何任务"
		Tab.LOCKED: return "  所有任务已解锁"
	return ""


# ====== 任务条目构建 ======

func _build_quest_entry(index: int) -> Panel:
	var data: Dictionary = _visible_quests[index]
	var is_locked: bool = _current_tab == Tab.LOCKED
	var is_selected: bool = index == _selected_index

	var entry: Panel = Panel.new()
	entry.name = "QuestEntry_%d" % index
	entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var entry_h: int = 180 if (is_selected and not is_locked and _current_tab != Tab.COMPLETED) else 50
	entry.custom_minimum_size = Vector2(0, entry_h)
	entry.mouse_filter = Control.MOUSE_FILTER_STOP

	var entry_style: StyleBoxFlat = StyleBoxFlat.new()
	entry_style.bg_color = Color(1, 0.85, 0.2, 0.06)
	entry_style.set_corner_radius_all(6)
	entry_style.border_width_left = 1
	entry_style.border_width_right = 1
	entry_style.border_width_top = 1
	entry_style.border_width_bottom = 1
	entry_style.border_color = Color(1, 0.85, 0.2, 0.15)
	entry.add_theme_stylebox_override("panel", entry_style)

	var margin: MarginContainer = MarginContainer.new()
	margin.name = "Margin"
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	entry.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "VBox"
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 3)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	# 标题行
	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.name = "TitleRow"
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title_row)

	if is_locked:
		var lock_icon: Label = Label.new()
		lock_icon.text = "🔒 "
		lock_icon.add_theme_font_size_override("font_size", 15)
		lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_row.add_child(lock_icon)

	var title_lbl: Label = Label.new()
	title_lbl.name = "Title"
	if is_locked:
		title_lbl.text = data.get("title", "???")
		title_lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	else:
		title_lbl.text = "◈  " + data.get("title", "")
		title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(title_lbl)

	# 发布人（右侧）
	if not is_locked:
		var giver: String = data.get("giver", "")
		if giver != "":
			var giver_lbl: Label = Label.new()
			giver_lbl.text = giver
			giver_lbl.add_theme_font_size_override("font_size", 12)
			giver_lbl.add_theme_color_override("font_color", Color(0.5, 0.7, 1, 1))
			giver_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			title_row.add_child(giver_lbl)

	# 锁定提示
	if is_locked:
		var hint: Label = Label.new()
		hint.text = "    ??? 前置任务未完成，无法查看详情"
		hint.add_theme_font_size_override("font_size", 12)
		hint.add_theme_color_override("font_color", Color(0.35, 0.35, 0.35, 1))
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(hint)
		return entry

	# 已完成任务只显示标题
	if _current_tab == Tab.COMPLETED:
		var done_lbl: Label = Label.new()
		done_lbl.text = "    ✓ 已完成"
		done_lbl.add_theme_font_size_override("font_size", 12)
		done_lbl.add_theme_color_override("font_color", Color(0.3, 1, 0.3, 1))
		done_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(done_lbl)
		return entry

	# ====== 展开详情（可接 / 进行中） ======
	if is_selected:
		_add_detail_section(vbox, data)

	# ---- 鼠标交互：悬停高亮 + 点击选中 ----
	entry.mouse_entered.connect(_make_hover_handler(entry, index, true))
	entry.mouse_exited.connect(_make_hover_handler(entry, index, false))
	entry.gui_input.connect(_make_click_handler(index))

	return entry


func _make_hover_handler(entry: Panel, index: int, entering: bool) -> Callable:
	return func():
		if _selected_index == index:
			return
		var s: StyleBoxFlat = entry.get_theme_stylebox("panel", "Panel") as StyleBoxFlat
		if not s:
			return
		if entering:
			s.border_color = Color(1, 0.85, 0.2, 0.6)
			s.bg_color = Color(1, 0.85, 0.2, 0.1)
		else:
			s.border_color = Color(1, 0.85, 0.2, 0.15)
			s.bg_color = Color(1, 0.85, 0.2, 0.04)
		entry.add_theme_stylebox_override("panel", s)


func _make_click_handler(index: int) -> Callable:
	return func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_selected_index = index
			_refresh_tab()


func _add_detail_section(vbox: VBoxContainer, data: Dictionary) -> void:
	# 描述
	var desc: Label = Label.new()
	desc.name = "Desc"
	desc.text = data.get("description", "")
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 13)
	desc.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 1))
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(desc)

	# 目标
	var objectives: Array = data.get("objectives", [])
	if not objectives.is_empty():
		var obj_header: Label = Label.new()
		obj_header.text = "  目标："
		obj_header.add_theme_font_size_override("font_size", 13)
		obj_header.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
		obj_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(obj_header)

		for obj in objectives:
			var desc_template: String = obj.get("description", "")
			var current: int = obj.get("current", 0)
			var target: int = obj.get("count", 1)
			var done: bool = current >= target
			var obj_lbl: Label = Label.new()
			if done:
				obj_lbl.text = "    ✓ " + (desc_template % [current, target])
				obj_lbl.add_theme_color_override("font_color", Color(0.3, 1, 0.3, 1))
			else:
				obj_lbl.text = "    · " + (desc_template % [current, target])
				obj_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8, 1))
			obj_lbl.add_theme_font_size_override("font_size", 12)
			obj_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vbox.add_child(obj_lbl)

	# 奖励
	var money: int = data.get("rewards_money", 0)
	var items: Array = data.get("rewards_items", [])
	var xp_r: int = data.get("xp_reward", 0)
	if money > 0 or not items.is_empty() or xp_r > 0:
		var reward_text: String = "  奖励："
		if money > 0:
			reward_text += " $%d" % money
		if xp_r > 0:
			if reward_text != "  奖励：": reward_text += "  "
			reward_text += "⭐ %d XP" % xp_r
		if not items.is_empty():
			for item_data in items:
				var path: String = item_data.get("path", "")
				var qty: int = item_data.get("qty", 1)
				if path != "" and ResourceLoader.exists(path):
					var item: ItemData = ResourceLoader.load(path) as ItemData
					if item:
						reward_text += "  %s×%d" % [item.item_name, qty]
		var reward_lbl: Label = Label.new()
		reward_lbl.text = reward_text
		reward_lbl.add_theme_font_size_override("font_size", 12)
		reward_lbl.add_theme_color_override("font_color", Color(0.3, 1, 0.3, 1))
		reward_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(reward_lbl)


# ====== 高亮 ======

func _highlight_selected() -> void:
	var real_idx: int = 0
	for i in range(_quest_list.get_child_count()):
		var child: Node = _quest_list.get_child(i)
		if not (child is Panel):
			continue
		if not child.name.begins_with("QuestEntry_"):
			continue
		var entry: Panel = child as Panel
		var entry_style: StyleBoxFlat = entry.get_theme_stylebox("panel", "Panel") as StyleBoxFlat
		if not entry_style:
			entry_style = StyleBoxFlat.new()
			entry_style.bg_color = Color(1, 0.85, 0.2, 0.06)
			entry_style.set_corner_radius_all(6)
			entry_style.border_width_left = 1
			entry_style.border_width_right = 1
			entry_style.border_width_top = 1
			entry_style.border_width_bottom = 1

		if real_idx == _selected_index:
			entry_style.border_color = Color(1, 0.85, 0.2, 1)
			entry_style.bg_color = Color(1, 0.85, 0.2, 0.12)
		else:
			entry_style.border_color = Color(1, 0.85, 0.2, 0.15)
			entry_style.bg_color = Color(1, 0.85, 0.2, 0.04)

		entry.add_theme_stylebox_override("panel", entry_style)
		real_idx += 1


# ====== 输入处理 ======

func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact"):
		_close()
		get_viewport().set_input_as_handled()
		return

	# J 键关闭
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_J:
			_close()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_TAB:
			_current_tab = (_current_tab + 1) % 4
			_selected_index = 0
			_refresh_tab()
			get_viewport().set_input_as_handled()
			return

	# 键盘上下导航
	if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		_selected_index = max(0, _selected_index - 1)
		_refresh_tab()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		_selected_index = min(_visible_quests.size() - 1, _selected_index + 1)
		_refresh_tab()
		get_viewport().set_input_as_handled()

	# 1-4 数字键切换标签
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4:
			_switch_tab(event.keycode - KEY_1)
			get_viewport().set_input_as_handled()


func _on_bg_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_close()


# ====== 打开/关闭 ======

func open_panel() -> void:
	print("[QuestPanel] open_panel() called")
	_ensure_built()
	_current_tab = Tab.ACTIVE if QuestManager.have_active_quest() else Tab.AVAILABLE
	_selected_index = 0
	_refresh_tab()
	# 显示系统光标，隐藏准心
	var crosshair := _find_crosshair()
	if crosshair and crosshair.has_method("enter_ui_mode"):
		crosshair.enter_ui_mode()
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	show()


func _close() -> void:
	# 恢复游戏鼠标模式
	var crosshair := _find_crosshair()
	if crosshair and crosshair.has_method("enter_game_mode"):
		crosshair.enter_game_mode()
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	hide()


func _find_crosshair() -> Node:
	return get_tree().get_first_node_in_group("crosshair")
