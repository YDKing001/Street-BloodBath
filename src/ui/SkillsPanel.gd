# ============================================================
# SkillsPanel.gd — 技能升级面板（L键打开）
#
# 职责：全屏展示等级/XP/三个技能的购买与状态
# 参考：燕云十六声
# ============================================================
extends CanvasLayer

var _bg: ColorRect
var _panel: Panel
var _level_label: Label
var _xp_label: Label
var _xp_bar: ColorRect
var _xp_bar_bg: ColorRect
var _money_label: Label
var _skill_cards: Array = []
var _built: bool = false

const CARD_DATA := [
	{id="regen",name="呼吸回血法",desc="脱战1秒后每秒回复1点生命",cost=10000,lvl=10,icon="❤"},
	{id="blood_rush",name="血怒",desc="按K激活：10秒内移速+35%，击杀+3秒+20血，冷却60秒",cost=50000,lvl=30,icon="⚡"},
	{id="revival",name="老兵不死",desc="受到致命伤害时以50%生命复活，冷却60秒",cost=100000,lvl=80,icon="🛡"},
]


func _ready() -> void:
	layer = 210
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()


func _ensure_built() -> void:
	if _built: return
	_built = true
	_build_ui()


func _build_ui() -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size

	_bg = ColorRect.new()
	_bg.name = "BG"
	_bg.size = vs
	_bg.color = Color(0,0,0,0.75)
	_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_bg.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed: _close()
	)
	add_child(_bg)

	var pw: float = minf(vs.x - 80, 750)
	var ph: float = minf(vs.y - 80, 480)
	_panel = Panel.new()
	_panel.name = "MainPanel"
	_panel.size = Vector2(pw, ph)
	_panel.position = (vs - _panel.size) / 2.0
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.03,0.03,0.06,0.96)
	ps.set_corner_radius_all(10)
	ps.border_width_left=2; ps.border_width_right=2; ps.border_width_top=2; ps.border_width_bottom=2
	ps.border_color = Color(1,0.85,0.2,0.5)
	_panel.add_theme_stylebox_override("panel", ps)
	add_child(_panel)

	# 标题
	var title := Label.new()
	title.text = "◈  技能升级"
	title.position = Vector2(20, 12)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1,0.85,0.2,1))
	_panel.add_child(title)

	var close_hint := Label.new()
	close_hint.text = "[L] 关闭"
	close_hint.position = Vector2(pw - 80, 16)
	close_hint.add_theme_font_size_override("font_size", 12)
	close_hint.add_theme_color_override("font_color", Color(0.5,0.5,0.5,1))
	_panel.add_child(close_hint)

	var sep := HSeparator.new()
	sep.size = Vector2(pw - 40, 4)
	sep.position = Vector2(20, 44)
	_panel.add_child(sep)

	# 等级/XP 区域
	var info_y: float = 56
	_level_label = Label.new()
	_level_label.position = Vector2(20, info_y)
	_level_label.add_theme_font_size_override("font_size", 18)
	_level_label.add_theme_color_override("font_color", Color.WHITE)
	_panel.add_child(_level_label)

	_money_label = Label.new()
	_money_label.position = Vector2(pw - 150, info_y)
	_money_label.add_theme_font_size_override("font_size", 14)
	_money_label.add_theme_color_override("font_color", Color(0.3,1,0.3,1))
	_panel.add_child(_money_label)

	# XP 条
	_xp_bar_bg = ColorRect.new()
	_xp_bar_bg.position = Vector2(20, info_y + 26)
	_xp_bar_bg.size = Vector2(pw - 40, 14)
	_xp_bar_bg.color = Color(0.15,0.15,0.15,1)
	_panel.add_child(_xp_bar_bg)

	_xp_bar = ColorRect.new()
	_xp_bar.position = Vector2(20, info_y + 26)
	_xp_bar.size = Vector2(0, 14)
	_xp_bar.color = Color(1,0.85,0.2,0.8)
	_panel.add_child(_xp_bar)

	_xp_label = Label.new()
	_xp_label.position = Vector2(24, info_y + 26)
	_xp_label.add_theme_font_size_override("font_size", 10)
	_xp_label.add_theme_color_override("font_color", Color.BLACK)
	_xp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_xp_label)

	# 技能卡片
	var card_y: float = info_y + 52
	var card_h: float = (ph - card_y - 12) / 3.0
	for i in range(CARD_DATA.size()):
		_build_card(i, Vector2(20, card_y + i * card_h), Vector2(pw - 40, card_h - 6))


func _build_card(index: int, pos: Vector2, size: Vector2) -> void:
	var data: Dictionary = CARD_DATA[index]
	var card := Panel.new()
	card.name = "Card_%d" % index
	card.position = pos
	card.size = size
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color(0.06,0.06,0.1,0.9)
	cs.set_corner_radius_all(8)
	cs.border_width_left=1; cs.border_width_right=1; cs.border_width_top=1; cs.border_width_bottom=1
	cs.border_color = Color(1,0.85,0.2,0.15)
	card.add_theme_stylebox_override("panel", cs)
	_panel.add_child(card)

	# 图标
	var icon := Label.new()
	icon.text = data.icon
	icon.position = Vector2(10, 6)
	icon.add_theme_font_size_override("font_size", 28)
	card.add_child(icon)

	# 名称 + 等级
	var name_lbl := Label.new()
	name_lbl.text = "%s  (Lv%d解锁)" % [data.name, data.lvl]
	name_lbl.position = Vector2(50, 8)
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	card.add_child(name_lbl)

	# 描述
	var desc_lbl := Label.new()
	desc_lbl.text = data.desc
	desc_lbl.position = Vector2(50, 30)
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color(0.65,0.65,0.65,1))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.size = Vector2(size.x - 160, 36)
	card.add_child(desc_lbl)

	# 购买按钮
	var btn := Button.new()
	btn.name = "Btn_%d" % index
	btn.position = Vector2(size.x - 130, size.y / 2 - 12)
	btn.size = Vector2(120, 28)
	btn.add_theme_font_size_override("font_size", 13)
	var sid: String = data.id
	btn.pressed.connect(func(): _try_purchase(sid))
	card.add_child(btn)
	_skill_cards.append({"card":card,"btn":btn,"name":name_lbl,"all":[icon,name_lbl,desc_lbl,btn]})


func _try_purchase(skill_id: String) -> void:
	print("[SkillsPanel] _try_purchase: ", skill_id)
	var p: Node = get_tree().get_first_node_in_group("player")
	if not p:
		print("[SkillsPanel] player not found")
		return
	if not p.has_node("SkillSystem"):
		print("[SkillsPanel] SkillSystem node not found on player")
		return
	var ss: Node = p.get_node("SkillSystem")
	print("[SkillsPanel] SkillSystem found, has purchase method: ", ss.has_method("purchase"))
	if ss.has_method("purchase"):
		var ok: bool = ss.purchase(skill_id)
		print("[SkillsPanel] purchase result: ", ok)
		if ok:
			_refresh()
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)  # 购买后确保光标不消失


func open_panel() -> void:
	_ensure_built()
	_refresh()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	show()


func _close() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	hide()


func _refresh() -> void:
	var p: Node = get_tree().get_first_node_in_group("player")
	if not p or not p.has_node("SkillSystem"): return
	var ss: Node = p.get_node("SkillSystem")
	if not ss: return

	_level_label.text = "等级 %d / %d" % [ss.level, ss.max_level]
	_money_label.text = "$%d" % p.money

	var needed: int = int(100.0 + float((ss.level - 1) * (ss.level - 1)) * 1.5)
	var pct: float = clamp(float(ss.xp) / float(needed), 0.0, 1.0)
	_xp_bar.size.x = (_xp_bar_bg.size.x - 2) * pct
	_xp_label.text = "  %d / %d XP" % [ss.xp, needed]

	for i in range(CARD_DATA.size()):
		var data: Dictionary = CARD_DATA[i]
		var card_info: Dictionary = _skill_cards[i]
		var btn: Button = card_info.btn
		var name_lbl: Label = card_info.name

		var purchased: bool = false
		match data.id:
			"regen": purchased = ss.has_regen
			"blood_rush": purchased = ss.has_blood_rush
			"revival": purchased = ss.has_revival

		if purchased:
			btn.text = "✓ 已激活"
			btn.add_theme_color_override("font_color", Color.GREEN)
			btn.disabled = true
			name_lbl.text = "%s  (Lv%d解锁)" % [data.name, data.lvl]
		elif ss.level >= data.lvl:
			if p.money >= data.cost:
				btn.text = "$%d 购买" % data.cost
				btn.add_theme_color_override("font_color", Color(1,0.85,0.2,1))
				btn.disabled = false
				name_lbl.text = "%s  (Lv%d解锁) ✔" % [data.name, data.lvl]
			else:
				btn.text = "$%d (钱不够)" % data.cost
				btn.add_theme_color_override("font_color", Color(1,0.4,0.4,1))
				btn.disabled = true
				name_lbl.text = "%s  (Lv%d解锁) ✔" % [data.name, data.lvl]
		else:
			btn.text = "Lv%d 解锁" % data.lvl
			btn.add_theme_color_override("font_color", Color.GRAY)
			btn.disabled = true


func _input(event: InputEvent) -> void:
	if not visible: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_L:
			_close()
			get_viewport().set_input_as_handled()
	if event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
