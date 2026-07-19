# ============================================================
# HUD.gd — 玩家主HUD
#
# 职责（本文件管什么）：
#   - 血条：三色重叠（白/黄/红），三角洲风格阶梯延迟消退
#   - 体力条：双色交替（白>=30% / 红<30%），同血条架构
#   - 负面效果指示器：贴图+深色背景框+顺时针倒计时弧线
#   - 弹药/时间/金钱/护甲显示
#   - 背包按钮、伤害闪红、浮动金币数字
#   - 死亡退场：黄红残影慢慢缩零
#
# 不负责（交给其他脚本）：
#   - 背包物品列表 → InventoryUI.gd
#   - 准心 → Crosshair.gd
#   - 暂停菜单 → PauseMenu.gd
#   - 死亡画面 → DeathScreen.gd
#
# 继承关系：
#   父类：CanvasLayer (z_index=100)
#   子类：无
#
# 关键状态变量（本文件是权威来源）：
#   - HealthBar_White/Yellow/Red + _hp_fill_* → 血条三层
#   - StaminaBar + _stamina_fill_* → 体力条
#   - bar_catchup_yellow/red → 延迟追赶时间常数
#   - _death_anim → 死亡退场动画状态
#
# ⚠️ 修改注意事项：
#   - 血条位置/大小在 HUD.tscn 编辑器中直接拖拽
#   - 修改 _process 时注意 _death_anim 状态的早退判定
#   - _fade_bar 同时处理主条和边框透明度
# ============================================================
extends CanvasLayer

@onready var health_label: Label = $Panel/HealthLabel
@onready var ammo_label: Label = $Panel/AmmoLabel
@onready var time_label: Label = $Panel/TimeLabel
@onready var money_label: Label = $Panel/MoneyLabel
@onready var backpack_btn: Button = $BackpackBtn
var damage_flash: ColorRect
var armor_label: Label
var _font: Font
var _quest_panel: Node

var _prev_money: int = 0
var _player: Node

# 三色血条 + 体力条 — tscn 中已有 bg ColorRect，代码创建 fill 子节点
@onready var HealthBar_White: ColorRect = $HealthBar_White
@onready var HealthBar_Yellow: ColorRect = $HealthBar_Yellow
@onready var HealthBar_Red: ColorRect = $HealthBar_Red
@onready var StaminaBar: ColorRect = $StaminaBar
@onready var BleedBG: ColorRect = $BleedBG
@onready var PainBG: ColorRect = $PainBG
@onready var FractureBG: ColorRect = $FractureBG
# 负面效果 tooltip
var _effect_tooltip: Panel
var _effect_tooltip_label: Label
var _effect_tooltip_timer: float = 0.0

# 技能 HUD 元素
var _blood_rush_icon: TextureRect
var _blood_rush_cd_label: Label
var _blood_rush_cd_arc: ColorRect
# 技能状态指示器（对齐流血/疼痛/骨折 38x38）
var _regen_bg: ColorRect
var _regen_icon: TextureRect
var _revival_bg: ColorRect
var _revival_icon: TextureRect
var _effect_tooltip_key: String = ""

@onready var BleedIcon: TextureRect = $BleedIcon
@onready var PainIcon: TextureRect = $PainIcon
@onready var FractureIcon: TextureRect = $FractureIcon
# 快捷槽
@onready var ThrowableSlot: Control = $ThrowableSlot
@onready var MedicineSlot: Control = $MedicineSlot
var _throwables: Array = []
var _medicines: Array = []
var _current_throwable_index: int = -1
var _current_medicine_index: int = -1
var _hp_fill_white: ColorRect
var _hp_fill_yellow: ColorRect
var _hp_fill_red: ColorRect
var _stamina_fill_white: ColorRect
var _stamina_fill_red: ColorRect
# 边框节点（bar -> border），_fade_bar 时间步调透明度
var _bar_borders: Dictionary = {}
# 血条阶梯消退：红黄延迟追赶白条
@export var bar_catchup_yellow: float = 0.5
@export var bar_catchup_red: float = 1.0
var _hp_display_yellow: float = 1.0
var _hp_display_red: float = 1.0
var _death_anim: float = -1.0  # <0=活, >=0=死后退场动画计时

func _ready() -> void:
	add_to_group("hud")
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	backpack_btn.pressed.connect(_open_backpack)

	# 任务追踪 UI
	_add_quest_tracker()
	# 技能面板（L 键打开）
	var sp_scn: GDScript = load("res://src/ui/SkillsPanel.gd") as GDScript
	var sp: Node = sp_scn.new()
	add_child(sp)

	armor_label = Label.new()
	armor_label.position = Vector2(6, 48)
	armor_label.add_theme_color_override("font_color", Color.WHITE)
	$Panel.add_child(armor_label)

	damage_flash = ColorRect.new()
	damage_flash.name = "DamageFlash"
	damage_flash.size = DisplayServer.window_get_size()
	damage_flash.color = Color(1, 0, 0, 0.5)
	damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	damage_flash.visible = false
	add_child(damage_flash)

	_font = SystemFont.new()

	_setup_bar_fills()

	# 负面效果背景 _draw 信号（倒计时弧线画在背景上）
	BleedBG.draw.connect(_on_bleed_icon_draw)
	PainBG.draw.connect(_on_pain_icon_draw)
	FractureBG.draw.connect(_on_fracture_icon_draw)

	_player = get_tree().get_first_node_in_group("player")
	if _player:
		_player.health_changed.connect(_on_health_changed)
		_player.player_died.connect(_on_player_died)
		_player.money_changed.connect(_on_money_changed)
		_player.equipment_changed.connect(_on_equipment_changed)
		_connect_weapon()
		_on_health_changed(_player.health, _player.max_health)
		_prev_money = _player.money
		_on_money_changed(_player.money)
		_on_equipment_changed("helmet")

	if TimeManager:
		TimeManager.time_changed.connect(_on_time_changed)
		_on_time_changed(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)

	$ThrowableSlot/ArrowBtn.pressed.connect(_on_throwable_arrow_clicked)
	$MedicineSlot/ArrowBtn.pressed.connect(_on_medicine_arrow_clicked)
	# 快捷槽数量/耐久标签（左上角）
	var tl := Label.new()
	tl.name = "QtyLabel"
	tl.add_theme_color_override("font_color", Color.WHITE)
	tl.add_theme_font_size_override("font_size", 10)
	tl.position = Vector2(2, 0)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$ThrowableSlot.add_child(tl)
	var ml := Label.new()
	ml.name = "QtyLabel"
	ml.add_theme_color_override("font_color", Color.WHITE)
	ml.add_theme_font_size_override("font_size", 10)
	ml.position = Vector2(2, 0)
	ml.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$MedicineSlot.add_child(ml)
	_refresh_quick_slots()

	# 负面效果 tooltip
	var tt_bg := StyleBoxFlat.new()
	tt_bg.bg_color = Color(0, 0, 0, 0.85)
	tt_bg.set_corner_radius_all(4)
	tt_bg.border_width_left = 1
	tt_bg.border_width_right = 1
	tt_bg.border_width_top = 1
	tt_bg.border_width_bottom = 1
	tt_bg.border_color = Color.WHITE
	_effect_tooltip = Panel.new()
	_effect_tooltip.name = "EffectTooltip"
	_effect_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_effect_tooltip.z_index = 100
	_effect_tooltip.add_theme_stylebox_override("panel", tt_bg)
	_effect_tooltip.hide()
	add_child(_effect_tooltip)
	_effect_tooltip_label = Label.new()
	_effect_tooltip_label.name = "EffectTooltipLabel"
	_effect_tooltip_label.add_theme_color_override("font_color", Color.WHITE)
	_effect_tooltip_label.position = Vector2(6, 4)
	_effect_tooltip.add_child(_effect_tooltip_label)
	# 血怒图标（左下角）
	_create_skill_hud()
	# 技能状态指示器（回血+复活，对齐流血/疼痛/骨折）
	_create_skill_indicators()


func _add_quest_tracker() -> void:

	var tracker_scn: GDScript = load("res://src/ui/QuestTrackerUI.gd") as GDScript
	var tracker: Node = tracker_scn.new()
	add_child(tracker)
	# 任务面板（J 键打开）
	var panel_scn: GDScript = load("res://src/ui/QuestPanel.gd") as GDScript
	_quest_panel = panel_scn.new()
	add_child(_quest_panel)


func _setup_bar_fills() -> void:
	# 红色血条（底层=轨道+红fill，红黄白的白灰底轨共用）
	HealthBar_Red.color = Color(0, 0, 0, 0)
	_hp_fill_red = _make_fill(Color(1, 0.15, 0.15), HealthBar_Red)
	_bar_borders[HealthBar_Red] = _add_border(HealthBar_Red)

	# 黄色血条（中层，血量30%-50%显示）
	HealthBar_Yellow.color = Color(0, 0, 0, 0)
	_hp_fill_yellow = _make_fill(Color(1, 0.85, 0.2), HealthBar_Yellow)
	_bar_borders[HealthBar_Yellow] = _add_border(HealthBar_Yellow)

	# 白色血条（顶层，血量>50%显示）— 背景轨道已抽到 BarTrack
	HealthBar_White.color = Color(0, 0, 0, 0)
	_hp_fill_white = _make_fill(Color.WHITE, HealthBar_White)
	_bar_borders[HealthBar_White] = _add_border(HealthBar_White)

	# 体力条 — 自身就是轨道，红白 fill 在上面
	StaminaBar.color = Color(0, 0, 0, 0)
	_stamina_fill_red = _make_fill(Color(1, 0.15, 0.15), StaminaBar)
	_stamina_fill_red.modulate.a = 0.0
	_stamina_fill_white = _make_fill(Color.WHITE, StaminaBar)
	_bar_borders[StaminaBar] = _add_border(StaminaBar)


func _add_border(p_bar: ColorRect) -> ColorRect:
	var border := ColorRect.new()
	border.name = p_bar.name + "_Border"
	border.color = Color(0.08, 0.08, 0.08, 0.7)
	border.offset_left = p_bar.offset_left - 1
	border.offset_top = p_bar.offset_top - 1
	border.offset_right = p_bar.offset_right + 1
	border.offset_bottom = p_bar.offset_bottom + 1
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(border)
	move_child(border, p_bar.get_index())
	return border


func _make_fill(p_color: Color, p_parent: ColorRect) -> ColorRect:
	var fill := ColorRect.new()
	fill.name = "Fill"
	fill.color = p_color
	fill.offset_left = 0
	fill.offset_top = 0
	fill.size = p_parent.size
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_parent.add_child(fill)

	# 顶部高光线（质感）
	var hl := ColorRect.new()
	hl.name = "Highlight"
	hl.color = Color(1, 1, 1, 0.25)
	hl.offset_left = 0
	hl.offset_top = 0
	hl.offset_right = fill.size.x
	hl.offset_bottom = 2
	hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.add_child(hl)

	return fill


func _set_bar_fill(fill: ColorRect, pct: float, parent_bg: ColorRect) -> void:
	var w: float = parent_bg.size.x * clamp(pct, 0.0, 1.0)
	fill.size.x = w
	# 高光线跟随填充宽度
	var hl := fill.get_node_or_null("Highlight") as ColorRect
	if hl:
		hl.offset_right = w


var _quick_slot_timer: float = 0.0

func _process(_delta: float) -> void:
	if not _player or not is_instance_valid(_player):
		return

	# 技能 UI 定时刷新

	# 技能 HUD 更新
	_update_skill_hud()
	# 快捷槽定时刷新
	_quick_slot_timer += _delta
	if _quick_slot_timer >= 1.0:
		_quick_slot_timer = 0.0
		_refresh_quick_slots()

	# 死亡后退场动画：让黄红延迟条慢慢缩到 0
	var hp_pct: float
	if _death_anim >= 0.0:
		_death_anim += _delta
		if _hp_display_red < 0.01 and _hp_display_yellow < 0.01:
			return  # 动画结束
		hp_pct = 0.0
	elif _player.is_dead:
		_death_anim = 0.0
		hp_pct = 0.0
	else:
		hp_pct = float(_player.health) / _player.max_health
	# 白条即时
	_set_bar_fill(_hp_fill_white, hp_pct, HealthBar_White)
	# 黄条延迟追赶
	if bar_catchup_yellow > 0.0:
		var ty := 1.0 - exp(-_delta / bar_catchup_yellow)
		_hp_display_yellow = lerpf(_hp_display_yellow, hp_pct, ty)
	_set_bar_fill(_hp_fill_yellow, _hp_display_yellow, HealthBar_Yellow)
	# 红条延迟追赶
	if bar_catchup_red > 0.0:
		var t_red := 1.0 - exp(-_delta / bar_catchup_red)
		_hp_display_red = lerpf(_hp_display_red, hp_pct, t_red)
	_set_bar_fill(_hp_fill_red, _hp_display_red, HealthBar_Red)

	if hp_pct > 0.5:
		_fade_bar(HealthBar_White, 0.85)
		_fade_bar(HealthBar_Yellow, 0.9)  # 黄条残影
		_fade_bar(HealthBar_Red, 0.0)
	elif hp_pct > 0.3:
		_fade_bar(HealthBar_White, 0.0)
		_fade_bar(HealthBar_Yellow, 0.85)
		_fade_bar(HealthBar_Red, 0.9)  # 红条残影
	else:
		_fade_bar(HealthBar_White, 0.0)
		_fade_bar(HealthBar_Yellow, 0.0)
		_fade_bar(HealthBar_Red, 0.85)

	# 负面效果指示器
	_update_effect_indicators()

	var stamina_pct: float = _player.stamina / _player.max_stamina
	_set_bar_fill(_stamina_fill_red, stamina_pct, StaminaBar)
	_set_bar_fill(_stamina_fill_white, stamina_pct, StaminaBar)
	if stamina_pct < 0.3:
		_fade_bar(_stamina_fill_white, 0.0)
		_fade_bar(_stamina_fill_red, 1.0)
	else:
		_fade_bar(_stamina_fill_red, 0.0)
		_fade_bar(_stamina_fill_white, 1.0)

	# 负面效果 tooltip 检测
	_update_effect_tooltip(_delta)


func _update_effect_tooltip(p_delta: float):
	var mouse_pos := get_viewport().get_mouse_position()
	var hovered_key: String = ""
	if BleedBG.visible and BleedBG.get_global_rect().has_point(mouse_pos):
		hovered_key = "bleeding"
	elif PainBG.visible and PainBG.get_global_rect().has_point(mouse_pos):
		hovered_key = "pain"
	elif FractureBG.visible and FractureBG.get_global_rect().has_point(mouse_pos):
		hovered_key = "fracture"
	elif _regen_bg and _regen_bg.visible and _regen_bg.get_global_rect().has_point(mouse_pos):
		hovered_key = "skill_regen"
	elif _revival_bg and _revival_bg.visible and _revival_bg.get_global_rect().has_point(mouse_pos):
		hovered_key = "skill_revival"
	elif get_node_or_null("BloodRushPanel") and get_node_or_null("BloodRushPanel").get_global_rect().has_point(mouse_pos):
		hovered_key = "skill_blood_rush"
	if hovered_key == "":
		_effect_tooltip_key = ""
		_effect_tooltip_timer = 0.0
		_effect_tooltip.hide()
		return
	if hovered_key != _effect_tooltip_key:
		_effect_tooltip_key = hovered_key
		_effect_tooltip_timer = 0.0
	else:
		_effect_tooltip_timer += p_delta
		if _effect_tooltip_timer >= 0.4 and not _effect_tooltip.visible:
			var info: String = ""
			match hovered_key:
				"bleeding": info = "流血\n每5秒-1生命  |  持续%d秒" % int(_player.bleeding_timer)
				"pain": info = "疼痛\n每5秒-1生命  |  持续%d秒" % int(_player.pain_timer)
				"fracture": info = "骨折\n移速×%.1f  |  持续%d秒" % [_player.fracture_speed_mult, int(_player.fracture_timer)]
				"skill_regen": info = _tooltip_regen()
				"skill_revival": info = _tooltip_revival()
				"skill_blood_rush": info = _tooltip_blood_rush()
			_effect_tooltip_label.text = info
			var label_min: Vector2 = _effect_tooltip_label.get_minimum_size()
			_effect_tooltip.size = label_min + Vector2(14, 10)
			_effect_tooltip.position = mouse_pos + Vector2(15, 15)
			var vp_size: Vector2 = get_viewport().get_visible_rect().size
			if _effect_tooltip.position.x + _effect_tooltip.size.x > vp_size.x:
				_effect_tooltip.position.x = mouse_pos.x - _effect_tooltip.size.x - 15
			if _effect_tooltip.position.y + _effect_tooltip.size.y > vp_size.y:
				_effect_tooltip.position.y = mouse_pos.y - _effect_tooltip.size.y - 15
			_effect_tooltip.visible = true


func _update_effect_indicators():
	if not _player:
		return
	var show_bleed: bool = _player.bleeding_timer > 0
	var show_pain: bool = _player.pain_timer > 0
	var show_fracture: bool = _player.fracture_timer > 0
	BleedBG.visible = show_bleed
	BleedIcon.visible = show_bleed
	PainBG.visible = show_pain
	PainIcon.visible = show_pain
	FractureBG.visible = show_fracture
	FractureIcon.visible = show_fracture
	if show_bleed:
		BleedBG.queue_redraw()
	if show_pain:
		PainBG.queue_redraw()
	if show_fracture:
		FractureBG.queue_redraw()


func _on_bleed_icon_draw():
	if not _player or _player.bleeding_timer <= 0:
		return
	_draw_effect_arc(BleedBG, _player.bleeding_timer, 300.0, Color.WHITE)

func _on_pain_icon_draw():
	if not _player or _player.pain_timer <= 0:
		return
	_draw_effect_arc(PainBG, _player.pain_timer, 300.0, Color.WHITE)

func _on_fracture_icon_draw():
	if not _player or _player.fracture_timer <= 0:
		return
	_draw_effect_arc(FractureBG, _player.fracture_timer, 600.0, Color.BLACK)

func _draw_effect_arc(icon: ColorRect, remaining: float, max_duration: float, color: Color):
	var ratio: float = clamp(remaining / max_duration, 0.0, 1.0)
	var r: float = icon.size.x / 2.0 - 4.0
	var center: Vector2 = icon.size / 2.0
	var angle_from: float = -90.0
	var _angle_to: float = angle_from + 360.0 * ratio
	var points: Array[Vector2] = [center]
	var steps: int = max(1, int(ratio * 32))
	for i in range(steps + 1):
		var a: float = deg_to_rad(angle_from - float(i) * (360.0 * ratio) / float(steps))
		points.append(center + Vector2(cos(a), sin(a)) * r)
	icon.draw_colored_polygon(PackedVector2Array(points), Color(color, 0.5))


func _fade_bar(bar: ColorRect, target_alpha: float):
	if bar.modulate.a == target_alpha:
		return
	var tw := bar.create_tween()
	tw.tween_property(bar, "modulate:a", target_alpha, 0.2)
	# 边框同步淡入淡出
	var border: ColorRect = _bar_borders.get(bar, null)
	if border:
		var tw2 := border.create_tween()
		tw2.tween_property(border, "modulate:a", target_alpha, 0.2)


func _connect_weapon() -> void:
	if not _player:
		return
	if _player.weapon:
		if not _player.weapon.ammo_changed.is_connected(_on_ammo_changed):
			_player.weapon.ammo_changed.connect(_on_ammo_changed)
		_on_ammo_changed(_player.weapon.current_ammo, _player.weapon.weapon_data.magazine_size)
	else:
		ammo_label.text = "弹药: -- / --"

func _on_equipment_changed(slot_type: String) -> void:
	if slot_type == "weapon":
		_connect_weapon()
	elif slot_type == "helmet" or slot_type == "vest":
		if _player:
			armor_label.text = "头:%d(%d) 身:%d(%d)" % [_player.head_armor, _player.head_armor_durability, _player.body_armor, _player.body_armor_durability]
		else:
			armor_label.text = "护甲: 无"

func _on_time_changed(day: int, _tod: int, _minute: int) -> void:
	time_label.text = "第%d天 %s %s" % [day, TimeManager.tod_string(), TimeManager.time_string()]

func _on_health_changed(current: int, max_hp: int) -> void:
	health_label.text = "生命: %d / %d" % [current, max_hp]

func _on_ammo_changed(current: int, max_ammo: int) -> void:
	ammo_label.text = "弹药: %d / %d" % [current, max_ammo]

func flash_damage() -> void:
	damage_flash.visible = true
	damage_flash.modulate = Color(1, 0, 0, 0.5)
	var tw := create_tween()
	tw.tween_property(damage_flash, "modulate:a", 0.0, 0.15)
	tw.tween_callback(func(): damage_flash.visible = false)


func _on_player_died() -> void:
	health_label.text = "生命: 0 / 100——你死了"
	# 血条由 _process 通过 _death_anim 延迟缩零，不强制清空

func _on_money_changed(amount: int) -> void:
	var prev := _prev_money
	_prev_money = amount
	var delta := amount - prev
	if delta != 0:
		_float_money_delta(delta)
		if delta > 0:
			AudioManager.play_ui("dollor_earn")
		var tw := create_tween()
		tw.tween_method(_set_money_display.bind(amount), float(prev), float(amount), 2.0)
	else:
		money_label.text = "$%d" % amount


func _set_money_display(value: float, _final: int) -> void:
	money_label.text = "$%d" % int(value)


func _float_money_delta(delta: int) -> void:
	var color := Color.GREEN if delta > 0 else Color.RED
	var screen_pos := money_label.get_screen_position() + Vector2(60, 0)
	var fl := preload("res://src/ui/FloatLabel.gd").new()
	fl.setup(_font, "%+d$" % delta, color, screen_pos)
	fl.offset_left = 0
	fl.offset_top = 0
	fl.offset_right = DisplayServer.window_get_size().x
	fl.offset_bottom = DisplayServer.window_get_size().y
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fl)


func show_kill_notification(enemy_name: String) -> void:
	var label := Label.new()
	label.text = "杀死了一个" + enemy_name
	label.horizontal_alignment = 2  # RIGHT
	label.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
	label.add_theme_font_size_override("font_size", 18)
	var vs := get_viewport().get_visible_rect().size
	label.offset_left = vs.x - 250
	label.offset_top = vs.y - 200
	label.offset_right = vs.x - 10
	label.offset_bottom = vs.y - 170
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "modulate", Color(1, 0.85, 0.2, 0), 2.0)
	tw.tween_property(label, "offset_top", label.offset_top - 40, 2.0)
	tw.chain().tween_callback(label.queue_free)


func _open_backpack() -> void:
	if get_tree().get_first_node_in_group("inventory_ui") or get_tree().get_first_node_in_group("container_ui"):
		return
	var inventory = load("res://src/ui/InventoryUI.tscn").instantiate()
	get_tree().current_scene.add_child(inventory)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			_toggle_backpack()
		elif event.keycode == KEY_1:
			_use_quick_throwable()
		elif event.keycode == KEY_2:
			_use_quick_medicine()
		elif event.is_action_pressed("quest_log"):
			_toggle_quest_panel()
		elif event.keycode == KEY_L:
			_toggle_skills_panel()

func _close_backpack_if_open() -> void:
	var inv = get_tree().get_first_node_in_group("inventory_ui")
	var con = get_tree().get_first_node_in_group("container_ui")
	if inv and inv.has_method("close_inventory"):
		inv.close_inventory()
	if con and con.has_method("close_panel"):
		con.close_panel()

func _close_quest_panel_if_open() -> void:
	if _quest_panel and is_instance_valid(_quest_panel) and _quest_panel.visible:
		_quest_panel.hide()

func _toggle_quest_panel() -> void:
	print("[HUD] J pressed, toggling quest panel")
	if not _quest_panel or not is_instance_valid(_quest_panel):
		# fallback: search children
		for c in get_children():
			if c.has_method("open_panel"):
				_quest_panel = c
				break
		if not _quest_panel:
			print("[HUD] QuestPanel not found!")
			return
	if _quest_panel.visible:
		print("[HUD] hiding quest panel")
		_quest_panel.hide()
	else:
		print("[HUD] opening quest panel")
		_close_backpack_if_open()
		_quest_panel.open_panel()

func _toggle_skills_panel() -> void:
	for c in get_children():
		if c.has_method("open_panel") and "SkillsPanel" in str(c.get_script()):
			if c.visible: c.hide()
			else: c.open_panel()
			return

func _toggle_backpack() -> void:
	var inv = get_tree().get_first_node_in_group("inventory_ui")
	var con = get_tree().get_first_node_in_group("container_ui")
	if inv:
		if inv.has_method("close_inventory"):
			inv.close_inventory()
	elif con:
		if con.has_method("close_panel"):
			con.close_panel()
	else:
		_close_quest_panel_if_open()
		_open_backpack()

# ========== 快捷槽 ==========

func _get_available_throwables() -> Array:
	var result: Array = []
	if not _player: return result
	for i in range(_player.backpack_size):
		var slot = _player.get_item(i)
		if slot != null:
			var item: ItemData = slot.item as ItemData
			if item and item.item_type == ItemData.ItemType.THROWABLE:
				if not result.has(item):
					result.append(item)
	return result


func _get_available_medicines() -> Array:
	var result: Array = []
	if not _player: return result
	for i in range(_player.backpack_size):
		var slot = _player.get_item(i)
		if slot != null:
			var item: ItemData = slot.item as ItemData
			if item and item.item_type == ItemData.ItemType.CONSUMABLE:
				if item.heal_amount > 0 or item.removes_bleeding or item.removes_pain or item.removes_fracture or item.removes_all:
					if not result.has(item):
						result.append(item)
	return result


func _refresh_quick_slots():
	if not _player: return
	_throwables = _get_available_throwables()
	_medicines = _get_available_medicines()

	if _throwables.size() > 0:
		if _current_throwable_index < 0 or _current_throwable_index >= _throwables.size():
			_current_throwable_index = 0
		var item: ItemData = _throwables[_current_throwable_index]
		$ThrowableSlot/ItemIcon.texture = item.icon
		$ThrowableSlot.visible = true
		$ThrowableSlot/ArrowBtn.visible = _throwables.size() > 1
		$ThrowableSlot/KeyHint.text = "1"
		var tq: Label = $ThrowableSlot/QtyLabel
		tq.text = str(_count_backpack_item(item))
		tq.visible = true
		var bg: ColorRect = $ThrowableSlot/SlotBg
		bg.color = _quality_bg(item)
	else:
		_current_throwable_index = -1
		$ThrowableSlot.visible = false

	if _medicines.size() > 0:
		if _current_medicine_index < 0 or _current_medicine_index >= _medicines.size():
			_current_medicine_index = 0
		var item: ItemData = _medicines[_current_medicine_index]
		$MedicineSlot/ItemIcon.texture = item.icon
		$MedicineSlot.visible = true
		$MedicineSlot/ArrowBtn.visible = _medicines.size() > 1
		$MedicineSlot/KeyHint.text = "2"
		var dur: int = item.current_durability
		if dur < 0: dur = item.max_durability
		var mq: Label = $MedicineSlot/QtyLabel
		if dur > 0:
			mq.text = str(dur)
			mq.visible = true
		else:
			mq.visible = false
		var bg: ColorRect = $MedicineSlot/SlotBg
		bg.color = _quality_bg(item)
	else:
		_current_medicine_index = -1
		$MedicineSlot.visible = false


func _count_backpack_item(target: ItemData) -> int:
	var count := 0
	for i in range(_player.backpack_size):
		var slot = _player.get_item(i)
		if slot != null and slot.item == target:
			count += slot.quantity
	return count


func _quality_bg(item: ItemData) -> Color:
	var c := item.rarity_color
	c.a = 0.6
	return c


func _on_throwable_arrow_clicked():
	if _throwables.size() == 0: return
	_current_throwable_index = (_current_throwable_index + 1) % _throwables.size()
	_refresh_quick_slots()


func _on_medicine_arrow_clicked():
	if _medicines.size() == 0: return
	_current_medicine_index = (_current_medicine_index + 1) % _medicines.size()
	_refresh_quick_slots()


func _use_quick_throwable():
	if _throwables.size() == 0 or _current_throwable_index < 0: return
	var item: ItemData = _throwables[_current_throwable_index]
	if _player.equipment.get("throwable") == item:
		_player._unequip_throwable()
	else:
		_player._equip_quick_throwable(item)
	_refresh_quick_slots()


func _use_quick_medicine():
	if _medicines.size() == 0 or _current_medicine_index < 0: return
	var item: ItemData = _medicines[_current_medicine_index]
	_player._use_item_by_data(item)
	_refresh_quick_slots()

# ========== 技能 HUD ==========

func _create_skill_hud() -> void:
	# 血怒图标 — 左下角（三角洲风格）
	var vs := get_viewport().get_visible_rect().size
	var icon_size := 48

	# 背景面板
	var br_panel := Panel.new()
	br_panel.name = 'BloodRushPanel'
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0, 0, 0, 0.6)
	ps.set_corner_radius_all(6)
	ps.border_width_left = 1; ps.border_width_right = 1; ps.border_width_top = 1; ps.border_width_bottom = 1
	ps.border_color = Color(1, 1, 1, 0.3)
	br_panel.add_theme_stylebox_override('panel', ps)
	br_panel.size = Vector2(icon_size + 12, icon_size + 12)
	br_panel.position = Vector2(20, vs.y - icon_size - 50)
	br_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(br_panel)

	# 技能图标
	_blood_rush_icon = TextureRect.new()
	_blood_rush_icon.name = 'BloodRushIcon'
	_blood_rush_icon.size = Vector2(icon_size, icon_size)
	_blood_rush_icon.position = Vector2(6, 6)
	_blood_rush_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	br_panel.add_child(_blood_rush_icon)

	# 血怒图标（代码生成红色闪电）
	var br_img := Image.create(icon_size, icon_size, false, Image.FORMAT_RGBA8)
	br_img.fill(Color(0.05, 0.02, 0.02, 0.9))
	# 圆角红色背景 + 白色闪电
	var br_cx: float = float(icon_size) / 2.0
	var br_cy: float = float(icon_size) / 2.0
	for y in range(icon_size):
		for x in range(icon_size):
			var bdx: float = float(x) - br_cx
			var bdy: float = float(y) - br_cy
			var bd: float = sqrt(bdx * bdx + bdy * bdy)
			if bd < br_cx - 1:
				br_img.set_pixel(x, y, Color(0.7, 0.08, 0.08, 0.95))
	# 白色闪电
	var bolt_pts := PackedVector2Array([
		Vector2(28, 5), Vector2(14, 24), Vector2(23, 24),
		Vector2(17, 43), Vector2(36, 18), Vector2(25, 18), Vector2(33, 5)
	])
	for y in range(icon_size):
		for x in range(icon_size):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), bolt_pts):
				br_img.set_pixel(x, y, Color(1, 1, 1, 1))
	_blood_rush_icon.texture = ImageTexture.create_from_image(br_img)

	# K 键提示
	var key_hint := Label.new()
	key_hint.name = 'KeyHint'
	key_hint.text = 'K'
	key_hint.position = Vector2(icon_size - 6, icon_size - 12)
	key_hint.add_theme_font_size_override('font_size', 10)
	key_hint.add_theme_color_override('font_color', Color.WHITE)
	br_panel.add_child(key_hint)

	# 冷却倒计时标签
	_blood_rush_cd_label = Label.new()
	_blood_rush_cd_label.name = 'CDLabel'
	_blood_rush_cd_label.size = Vector2(icon_size, icon_size)
	_blood_rush_cd_label.position = Vector2(6, 6)
	_blood_rush_cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_blood_rush_cd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_blood_rush_cd_label.add_theme_font_size_override('font_size', 16)
	_blood_rush_cd_label.add_theme_color_override('font_color', Color.WHITE)
	_blood_rush_cd_label.add_theme_color_override('font_outline_color', Color.BLACK)
	_blood_rush_cd_label.add_theme_constant_override('outline_size', 2)
	_blood_rush_cd_label.visible = false
	br_panel.add_child(_blood_rush_cd_label)

# 技能状态指示器 — 创建回血/复活图标，对齐流血/疼痛/骨折（38x38，间距8px）

func _create_skill_indicators() -> void:
	# 回血指示器（接在骨折 518 后面 → 564）
	_regen_bg = _make_status_indicator("RegenBG", 564, 428, _on_regen_draw)
	_regen_icon = _make_status_icon("RegenIcon", 567, 431, _make_regen_tex())
	# 复活指示器（→ 610）
	_revival_bg = _make_status_indicator("RevivalBG", 610, 428, _on_revival_draw)
	_revival_icon = _make_status_icon("RevivalIcon", 613, 431, _make_revival_tex())


func _make_status_indicator(p_name: String, p_x: float, p_y: float, p_draw: Callable) -> ColorRect:
	var bg := ColorRect.new()
	bg.name = p_name
	bg.position = Vector2(p_x, p_y)
	bg.size = Vector2(38, 38)
	bg.color = Color(0.08, 0.08, 0.08, 0.6)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.visible = false
	bg.draw.connect(p_draw)
	add_child(bg)
	return bg


func _make_status_icon(p_name: String, p_x: float, p_y: float, p_tex: Texture2D) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = p_name
	icon.position = Vector2(p_x, p_y)
	icon.size = Vector2(32, 32)
	icon.texture = p_tex
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.visible = false
	add_child(icon)
	return icon


func _make_regen_tex() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(32):
		for x in range(32):
			var hx: float = float(x) - 16.0
			var hy: float = float(y) - 12.0
			var in_left: bool = (hx + 6) * (hx + 6) + (hy - 2) * (hy - 2) < 30 and hy > -6
			var in_right: bool = (hx - 6) * (hx - 6) + (hy - 2) * (hy - 2) < 30 and hy > -6
			var in_bot: bool = abs(hx) * 1.2 + hy < 18 and hy > 2 and abs(hx) < 13
			if in_left or in_right or in_bot:
				img.set_pixel(x, y, Color(0.95, 0.15, 0.15, 1))
	return ImageTexture.create_from_image(img)


func _make_revival_tex() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(32):
		for x in range(32):
			var dx: float = float(x) - 16.0
			var dy: float = float(y) - 16.0
			var d: float = sqrt(dx * dx + dy * dy)
			if d <= 14.0 and d >= 11.0:
				img.set_pixel(x, y, Color(0.85, 0.85, 0.95, 0.9))
			if d <= 4.5:
				img.set_pixel(x, y, Color(0.9, 0.9, 1.0, 0.7))
	return ImageTexture.create_from_image(img)


func _on_regen_draw() -> void:
	if not _player or not _player.has_node("SkillSystem"):
		return
	var ss: Node = _player.get_node("SkillSystem")
	var ratio: float = 0.0
	if ss.has_regen:
		# 脱战5秒倒计时：0=刚受伤, 1=可回血
		if ss.has_method("get_regen_combat_ready"):
			ratio = ss.get_regen_combat_ready()
		else:
			ratio = 1.0 if _player.health < _player.max_health else 0.0
	_draw_status_arc(_regen_bg, ratio, Color(0.9, 0.2, 0.2, 0.6))


func _on_revival_draw() -> void:
	if not _player or not _player.has_node("SkillSystem"):
		return
	var ss: Node = _player.get_node("SkillSystem")
	var ratio: float = 1.0
	if ss.has_revival:
		var cd: float = ss.get_revival_cooldown() if ss.has_method("get_revival_cooldown") else 0.0
		ratio = 1.0 - (cd / 60.0)
	_draw_status_arc(_revival_bg, ratio, Color(0.85, 0.85, 0.95, 0.6))


func _draw_status_arc(bg: ColorRect, ratio: float, color: Color) -> void:
	var r: float = bg.size.x / 2.0 - 4.0
	var center: Vector2 = bg.size / 2.0
	var angle_from: float = -90.0
	var _angle_to: float = angle_from + 360.0 * ratio
	var points: Array[Vector2] = [center]
	var steps: int = max(1, int(ratio * 32))
	for i in range(steps + 1):
		var a: float = deg_to_rad(angle_from - float(i) * (360.0 * ratio) / float(steps))
		points.append(center + Vector2(cos(a), sin(a)) * r)
	bg.draw_colored_polygon(PackedVector2Array(points), Color(color, 0.5))

func _update_skill_hud() -> void:
	if not _player or not _player.has_node('SkillSystem'):
		return
	var ss: Node = _player.get_node('SkillSystem')
	if not ss: return

	# 血怒图标更新
	var has_br: bool = ss.has_blood_rush if ss.get('has_blood_rush') != null else false
	var br_panel := get_node_or_null('BloodRushPanel')
	if br_panel:
		if has_br:
			br_panel.modulate = Color.WHITE
			var cd: float = ss.get_blood_rush_cooldown() if ss.has_method('get_blood_rush_cooldown') else 0.0
			if cd > 0.0:
				_blood_rush_cd_label.visible = true
				_blood_rush_cd_label.text = str(int(ceil(cd)))
				_blood_rush_icon.modulate = Color(0.3, 0.3, 0.3, 1)
			elif ss.is_blood_rush_active():
				var timer: float = ss.get_blood_rush_timer()
				_blood_rush_cd_label.visible = true
				_blood_rush_cd_label.text = str(int(ceil(timer)))
				_blood_rush_cd_label.add_theme_color_override('font_color', Color(1, 0.85, 0.2, 1))
				_blood_rush_icon.modulate = Color.WHITE
			else:
				_blood_rush_cd_label.visible = false
				_blood_rush_icon.modulate = Color.WHITE
		else:
			br_panel.modulate = Color(0.3, 0.3, 0.3, 0.5)

	# 回血指示器
	var show_regen: bool = ss.has_regen if ss.get('has_regen') != null else false
	if _regen_bg:
		_regen_bg.visible = show_regen
		_regen_icon.visible = show_regen
		if show_regen:
			_regen_bg.queue_redraw()

	# 复活指示器
	var show_revival: bool = ss.has_revival if ss.get('has_revival') != null else false
	if _revival_bg:
		_revival_bg.visible = show_revival
		_revival_icon.visible = show_revival
		if show_revival:
			_revival_bg.queue_redraw()

# ========== 技能 tooltip 辅助 ==========

func _tooltip_regen() -> String:
	var txt := "呼吸回血法
脱战5秒后每秒回复0.5%生命"
	var ss := _player.get_node_or_null("SkillSystem") if _player else null
	if ss and ss.has_method("get_regen_combat_ready"):
		var rdy: float = ss.get_regen_combat_ready()
		if rdy < 1.0:
			txt += "
脱战倒计时: %.1f/5.0秒" % (rdy * 5.0)
	return txt


func _tooltip_revival() -> String:
	var txt := "老兵不死
死亡时以50%生命复活
冷却60秒"
	var ss := _player.get_node_or_null("SkillSystem") if _player else null
	if ss and ss.has_method("get_revival_cooldown"):
		var cd: float = ss.get_revival_cooldown()
		if cd > 0.0:
			txt += "
冷却剩余: %d秒" % int(ceil(cd))
		else:
			txt += "
状态: ● 就绪"
	return txt


func _tooltip_blood_rush() -> String:
	var txt := "血怒 [K键]
持续20秒: 移速×1.35 + 免减速
击杀+3秒+20血 | 冷却60秒"
	var ss := _player.get_node_or_null("SkillSystem") if _player else null
	if ss and ss.has_method("get_blood_rush_cooldown"):
		if ss.is_blood_rush_active():
			txt += "
剩余: %d秒" % int(ceil(ss.get_blood_rush_timer()))
		elif ss.get_blood_rush_cooldown() > 0.0:
			txt += "
冷却剩余: %d秒" % int(ceil(ss.get_blood_rush_cooldown()))
	return txt
