# ============================================================
# LootPanel.gd — 搜刮面板：左背包+装备，右战利品
#
# 职责（本文件管什么）：
#   - 左侧：玩家背包网格 + 装备槽位（头盔/武器/防弹衣/投掷物）
#   - 右侧：战利品网格
#   - 拖拽：背包↔装备↔战利品，预览跟随鼠标
#   - 双击使用/装备、右键丢弃、中键滚轮翻页
#   - 物品悬浮Tooltip（品质色背景+白框，0.4s延迟）
#   - 装备栏空标签正确显隐、equipment_changed信号刷新
#
# 不负责（交给其他脚本）：
#   - 实际装备/使用逻辑 → Player.gd
#   - 物品数据定义 → ItemData.gd
#   - 战利品来源（EnemyLootBag等）
#
# 继承关系：
#   父类：CanvasLayer (layer=200)
#   子类：无
#
# 关键状态变量：
#   - _loot_items → 战利品数据
#   - _dragging / _drag_start_* → 拖拽状态
#   - _db_slot / _db_timer → 双击检测
#
# ⚠️ 修改注意事项：
#   - _refresh_grids 会同时重建玩家和战利品两个网格
#   - 节点路径：LeftPanel在根下（非MainPanel内）
# ============================================================
extends CanvasLayer

var _player: Node
var _player_slots: Array = []
var _loot_slots: Array = []
var _loot_items: Array[Dictionary] = []

# Tooltip
var _tooltip: Panel
var _tooltip_label: Label
var _tooltip_timer: float = 0.0
var _tooltip_slot_index: int = -1
var _tooltip_is_loot: bool = false

@onready var player_grid: GridContainer = $MainPanel/PlayerPanel/PlayerGrid
@onready var loot_grid: GridContainer = $MainPanel/LootPanel/LootGrid
@onready var loot_title: Label = $MainPanel/LootPanel/LootTitle
# 装备槽
@onready var helmet_icon: TextureRect = $LeftPanel/HelmetSlot/HelmetIcon
@onready var weapon_icon: TextureRect = $LeftPanel/WeaponSlot/WeaponIcon
@onready var vest_icon: TextureRect = $LeftPanel/VestSlot/VestIcon
@onready var throwable_icon: TextureRect = $LeftPanel/ThrowableSlot/ThrowableIcon
@onready var helmet_empty: Label = $LeftPanel/HelmetSlot/HelmetEmpty
@onready var vest_empty: Label = $LeftPanel/VestSlot/VestEmpty
@onready var weapon_empty: Label = $LeftPanel/WeaponSlot/WeaponEmpty
@onready var throwable_empty: Label = $LeftPanel/ThrowableSlot/ThrowableEmpty

# 拖拽
var _dragging: bool = false
var _drag_start_type: String = ""  # "player" / "loot" / "equip"
var _drag_start_index: int = -1
var _drag_start_equip: String = ""
var _drag_preview: TextureRect = null
# 双击检测
var _db_slot: int = -1
var _db_timer: float = 0.0
var _drag_start_panel: Panel = null


func _ready() -> void:
	layer = 200
	add_to_group("container_ui")
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Tooltip
	var tt_bg := StyleBoxFlat.new()
	tt_bg.bg_color = Color(0, 0, 0, 0.85)
	tt_bg.set_corner_radius_all(4)
	_tooltip = Panel.new()
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.z_index = 100
	_tooltip.add_theme_stylebox_override("panel", tt_bg)
	_tooltip.hide()
	add_child(_tooltip)
	_tooltip_label = Label.new()
	_tooltip_label.add_theme_color_override("font_color", Color.WHITE)
	_tooltip_label.position = Vector2(6, 4)
	_tooltip.add_child(_tooltip_label)


func _process(delta: float) -> void:
	# 双击计时
	if _db_timer > 0.0:
		_db_timer -= delta
		if _db_timer <= 0.0:
			_db_slot = -1
	# 拖拽预览跟随鼠标
	if _dragging and _drag_preview:
		var mp := get_viewport().get_mouse_position()
		var hw: float = _drag_preview.size.x / 2.0
		var hh: float = _drag_preview.size.y / 2.0
		_drag_preview.offset_left = mp.x - hw
		_drag_preview.offset_top = mp.y - hh
		_drag_preview.offset_right = mp.x + hw
		_drag_preview.offset_bottom = mp.y + hh

	# Tooltip
	var hovered := _get_hovered()
	if hovered >= 0:
		if hovered != _tooltip_slot_index:
			_tooltip_slot_index = hovered
			_tooltip_timer = 0.0
		else:
			_tooltip_timer += delta
			if _tooltip_timer >= 0.4 and not _tooltip.visible:
				_show_tooltip(hovered)
	else:
		_tooltip_slot_index = -1
		_tooltip_timer = 0.0
		_tooltip.hide()


func _get_hovered() -> int:
	var mp := get_viewport().get_mouse_position()
	for i in range(_player_slots.size()):
		if _player_slots[i].get_global_rect().has_point(mp):
			_tooltip_is_loot = false
			return i
	for i in range(_loot_slots.size()):
		if _loot_slots[i].get_global_rect().has_point(mp):
			_tooltip_is_loot = true
			return i
	return -1


func _show_tooltip(index: int):
	if not _player:
		return
	var item_data: ItemData = null
	if _tooltip_is_loot:
		if index < _loot_items.size():
			item_data = _loot_items[index].get("item") as ItemData
	else:
		var slot = _player.get_item(index)
		if slot: item_data = slot.item as ItemData
	if item_data == null:
		return
	var desc: String = item_data.description
	if desc == "":
		desc = item_data.item_name
	_tooltip_label.text = item_data.item_name + "\n" + desc
	var label_min := _tooltip_label.get_minimum_size()
	_tooltip.size = label_min + Vector2(14, 10)
	# 品质色背景 + 白框
	var style := StyleBoxFlat.new()
	var bg_c := item_data.rarity_color
	bg_c.a = 0.9
	style.bg_color = bg_c
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = Color.WHITE
	style.set_corner_radius_all(4)
	_tooltip.add_theme_stylebox_override("panel", style)
	_tooltip.position = get_viewport().get_mouse_position() + Vector2(15, 15)
	var vp_size := get_viewport().get_visible_rect().size
	if _tooltip.position.x + _tooltip.size.x > vp_size.x:
		_tooltip.position.x = get_viewport().get_mouse_position().x - _tooltip.size.x - 15
	if _tooltip.position.y + _tooltip.size.y > vp_size.y:
		_tooltip.position.y = get_viewport().get_mouse_position().y - _tooltip.size.y - 15
	_tooltip.visible = true


func open_loot(loot_items: Array) -> void:
	_player = get_tree().get_first_node_in_group("player")
	_loot_items = loot_items
	if _player and not _player.equipment_changed.is_connected(_on_equipment_changed):
		_player.equipment_changed.connect(_on_equipment_changed)
	_setup_scroll()
	_build_player_grid()
	_build_loot_grid()
	_refresh_equipment()
	_setup_equip_drag()
	_hide_crosshair()
	show()


var _scroll_setup_done: bool = false

func _setup_scroll():
	if _scroll_setup_done:
		return
	_scroll_setup_done = true
	var parent = player_grid.get_parent()
	var idx := player_grid.get_index()
	parent.remove_child(player_grid)
	var sc := ScrollContainer.new()
	sc.name = "PlayerScroll"
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.custom_minimum_size = Vector2(0, 400)
	player_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(player_grid)
	parent.add_child(sc)
	parent.move_child(sc, idx)


func _refresh_equipment():
	if not _player: return
	var icons := {"helmet": helmet_icon, "vest": vest_icon, "weapon": weapon_icon, "throwable": throwable_icon}
	var empties := {"helmet": helmet_empty, "vest": vest_empty, "weapon": weapon_empty, "throwable": throwable_empty}
	for ek in icons:
		var item: ItemData = _player.equipment.get(ek) as ItemData
		if item and item.icon:
			icons[ek].texture = item.icon
			icons[ek].show()
			empties[ek].hide()
		else:
			icons[ek].texture = null
			icons[ek].hide()
			empties[ek].show()


func _setup_equip_drag():
	var eq_slots := {"helmet": "HelmetSlot", "vest": "VestSlot", "weapon": "WeaponSlot", "throwable": "ThrowableSlot"}
	for equip_key in eq_slots:
		var panel: Panel = $LeftPanel.get_node(eq_slots[equip_key])
		if panel.gui_input.is_connected(_on_equip_slot_input):
			panel.gui_input.disconnect(_on_equip_slot_input)
		panel.gui_input.connect(_on_equip_slot_input.bind(equip_key))


func _build_player_grid() -> void:
	for c in player_grid.get_children():
		c.queue_free()
	_player_slots.clear()

	for i in range(_player.backpack_size):
		var slot = _player.get_item(i)
		var panel: Panel
		if slot and slot.item and slot.item.icon:
			panel = _make_slot(slot.item.icon, slot.quantity, slot.item, false)
		else:
			panel = _make_empty_slot()
		panel.gui_input.connect(_on_player_slot_clicked.bind(i))
		player_grid.add_child(panel)
		_player_slots.append(panel)


func _build_loot_grid() -> void:
	for c in loot_grid.get_children():
		c.queue_free()
	_loot_slots.clear()

	for i in range(max(_loot_items.size(), 25)):
		var panel: Panel
		if i < _loot_items.size():
			var entry = _loot_items[i]
			if entry != null:
				var item_data: ItemData = entry.get("item") as ItemData
				var qty: int = entry.get("quantity", 1)
				if item_data != null:
					panel = _make_slot(item_data.icon, qty, item_data, true)
					panel.gui_input.connect(_on_loot_slot_clicked.bind(i))
					loot_grid.add_child(panel)
					_loot_slots.append(panel)
					continue
		panel = _make_empty_slot()
		panel.gui_input.connect(_on_loot_slot_clicked.bind(i))
		loot_grid.add_child(panel)
		_loot_slots.append(panel)


func _make_empty_slot() -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(50, 42)
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(0.22, 0.22, 0.28)
	ss.corner_radius_top_left = 3
	ss.corner_radius_top_right = 3
	ss.corner_radius_bottom_right = 3
	ss.corner_radius_bottom_left = 3
	panel.add_theme_stylebox_override("panel", ss)
	return panel


func _make_slot(icon: Texture2D, qty: int, item_data: ItemData, _is_loot: bool) -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(50, 42)
	var ss := StyleBoxFlat.new()
	ss.bg_color = _rarity_bg(item_data)
	ss.corner_radius_top_left = 3
	ss.corner_radius_top_right = 3
	ss.corner_radius_bottom_right = 3
	ss.corner_radius_bottom_left = 3
	panel.add_theme_stylebox_override("panel", ss)

	if icon:
		var tex := TextureRect.new()
		tex.texture = icon
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.position = Vector2(3, 3)
		tex.size = Vector2(44, 36)
		panel.add_child(tex)

	# 药品显示耐久，其他显示数量（与 InventoryUI 一致）
	var label := Label.new()
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.anchors_preset = Control.PRESET_FULL_RECT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)

	if item_data and item_data.instant_use:
		label.hide()
	elif item_data and item_data.durability > 0:
		var dur: int = item_data.current_durability
		if dur < 0: dur = item_data.durability
		label.text = str(dur)
		label.show()
	elif item_data and item_data.max_durability > 0:
		var dur: int = item_data.current_durability
		if dur < 0: dur = item_data.max_durability
		label.text = str(dur)
		label.show()
	elif qty > 1:
		label.text = str(qty)
		label.show()
	else:
		label.hide()

	return panel


func _on_loot_slot_clicked(event: InputEvent, index: int) -> void:
	if not (event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if index >= _loot_items.size():
		return

	var entry = _loot_items[index]
	if entry == null:
		return
	var item_data: ItemData = entry.get("item") as ItemData
	var qty: int = entry.get("quantity", 1)

	# 美元直接加钱，不占背包
	if item_data.item_type == ItemData.ItemType.KEY_ITEM and item_data.item_name == "美元":
		if _player.has_method("add_money"):
			_player.add_money(qty)
		_loot_items.remove_at(index)
		_refresh_grids()
		_update_source()
		return

	# 双击装备类直接装上
	if _db_slot == index and _db_timer > 0:
		if item_data.item_type == ItemData.ItemType.WEAPON or item_data.item_type == ItemData.ItemType.ARMOR:
			var slot: String = "helmet"
			if item_data.item_type == ItemData.ItemType.WEAPON: slot = "weapon"
			elif "防弹" in item_data.item_name: slot = "vest"
			_player._equip_from_item(item_data, slot)
			_loot_items.remove_at(index)
			_refresh_grids()
			_refresh_equipment()
			_update_source()
			_db_slot = -1; _db_timer = 0.0
			return
	# 单机开始拖拽
	_db_slot = index; _db_timer = 0.3
	_start_drag("loot", index, "")


func _refresh_grids() -> void:
	_build_player_grid()
	_build_loot_grid()


func _update_source() -> void:
	var src = get_meta("loot_source", null)
	if src and "loot_items" in src:
		src.loot_items = _loot_items.duplicate(true)
		if src.loot_items.is_empty() and src.has_method("queue_free"):
			src.queue_free()


func _rarity_bg(item: ItemData) -> Color:
	# 与 InventoryUI 一致的品质色检测
	if not item:
		return Color(0.22, 0.22, 0.28)
	var rc: Color = item.rarity_color
	if rc.r > 0.4 and rc.g < 0.3 and rc.b > 0.4:
		return Color(0.4, 0.1, 0.4, 0.5)
	elif rc.b > 0.5 and rc.r < 0.3:
		return Color(0.1, 0.3, 0.5, 0.5)
	elif rc.r > 0.4 and rc.g > 0.3 and rc.b < 0.3:
		return Color(0.5, 0.4, 0.1, 0.5)
	return Color(0.22, 0.22, 0.28)


func _on_equipment_changed(_slot: String):
	_refresh_equipment()


func close_panel() -> void:
	if _player and _player.equipment_changed.is_connected(_on_equipment_changed):
		_player.equipment_changed.disconnect(_on_equipment_changed)
	_show_crosshair()
	queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _dragging:
			_finish_drag()
			return
	# 鼠标中键滚轮翻页
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		var sc := player_grid.get_parent()
		if sc is ScrollContainer:
			sc.scroll_vertical -= 100
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		var sc := player_grid.get_parent()
		if sc is ScrollContainer:
			sc.scroll_vertical += 100
	if event.is_action_pressed("ui_cancel"):
		close_panel()
		get_viewport().set_input_as_handled()


func _hide_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_ui_mode"):
		ch.enter_ui_mode()


func _show_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_game_mode"):
		ch.enter_game_mode()


# ========== 拖拽系统 ==========

func _on_equip_slot_input(event: InputEvent, equip_key: String) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player.equipment.get(equip_key) == null:
		return
	_player._unequip(equip_key)
	_refresh_grids()
	_refresh_equipment()


func _on_player_slot_clicked(event: InputEvent, index: int) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		var slot = _player.get_item(index)
		if slot: _drop_to_world(index)
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	# 双击使用
	if _db_slot == index and _db_timer > 0:
		_player._use_item(index)
		_refresh_grids()
		_db_slot = -1; _db_timer = 0.0
		return
	_db_slot = index; _db_timer = 0.3
	_start_drag("player", index, "")


func _drop_to_world(index: int):
	var slot = _player.get_item(index)
	if slot == null: return
	var player_node: Node2D = _player as Node2D
	var drop_pos: Vector2 = player_node.global_position + Vector2(randf_range(20, 60), randf_range(-20, 20))
	var wi := load("res://src/level/WorldItem.tscn") as PackedScene
	var pickup: Area2D = wi.instantiate()
	pickup.item_data = slot.item
	pickup.item_qty = 1
	pickup.global_position = drop_pos
	if slot.item.icon:
		var sprite: Sprite2D = pickup.get_node("Sprite2D")
		sprite.texture = slot.item.icon
		sprite.scale = Vector2(0.3, 0.3)
	_player.get_tree().current_scene.add_child(pickup)
	_player._remove_item(index, 1)
	_refresh_grids()


func _start_drag(p_type: String, index: int, equip_key: String):
	var icon_tex: Texture2D = null
	if p_type == "player":
		var slot = _player.get_item(index)
		if slot: icon_tex = slot.item.icon
	elif p_type == "loot":
		if index < _loot_items.size():
			var entry = _loot_items[index]
			if entry: icon_tex = entry.get("item", null).icon
	elif p_type == "equip":
		var item: ItemData = _player.equipment.get(equip_key) as ItemData
		if item: icon_tex = item.icon
	if icon_tex == null: return

	_dragging = true
	_drag_start_type = p_type
	_drag_start_index = index
	_drag_start_equip = equip_key
	if not _drag_preview:
		_drag_preview = TextureRect.new()
		_drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_drag_preview.z_index = 200
		add_child(_drag_preview)
	_drag_preview.texture = icon_tex
	_drag_preview.size = Vector2(44, 36)
	_drag_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_drag_preview.stretch_mode = TextureRect.STRETCH_SCALE
	_drag_preview.visible = true


func _finish_drag():
	_dragging = false
	if _drag_preview:
		_drag_preview.visible = false

	var mp := get_viewport().get_mouse_position()
	var eq_target := _get_equip_target(mp)
	if eq_target != "":
		_drop_to_equip(eq_target)
		return
	var player_target := _get_player_slot(mp)
	if player_target >= 0:
		_drop_to_player(player_target)
		return
	if _loot_items.size() > 0:
		var loot_target := _get_loot_slot(mp)
		if loot_target >= 0:
			_drop_to_loot(loot_target)
			return


func _get_equip_target(mp: Vector2) -> String:
	var slots := {"helmet": "HelmetSlot", "vest": "VestSlot", "weapon": "WeaponSlot", "throwable": "ThrowableSlot"}
	for ek in slots:
		var p: Panel = $LeftPanel.get_node(slots[ek])
		if p.get_global_rect().has_point(mp):
			return ek
	return ""


func _get_player_slot(mp: Vector2) -> int:
	for i in range(_player_slots.size()):
		if _player_slots[i].get_global_rect().has_point(mp):
			return i
	return -1


func _get_loot_slot(mp: Vector2) -> int:
	for i in range(_loot_slots.size()):
		if _loot_slots[i].get_global_rect().has_point(mp):
			return i
	return -1


func _drop_to_equip(equip_key: String):
	if _drag_start_type == "equip":
		# 交换装备
		var a := _player.equipment.get(_drag_start_equip) as ItemData
		var b := _player.equipment.get(equip_key) as ItemData
		if a: _player._equip_from_item(a, equip_key)
		if b: _player._equip_from_item(b, _drag_start_equip)
	elif _drag_start_type == "loot":
		var entry = _loot_items[_drag_start_index]
		if entry:
			_player._equip_from_item(entry.get("item") as ItemData, equip_key)
			_loot_items.remove_at(_drag_start_index)
	elif _drag_start_type == "player":
		_player._use_item(_drag_start_index)
	_refresh_grids()
	_refresh_equipment()


func _drop_to_player(target: int):
	if _drag_start_type == "player":
		_player._swap_backpack_slots(_drag_start_index, target)
	elif _drag_start_type == "loot":
		var entry = _loot_items[_drag_start_index]
		if entry and _player._try_add_item(entry.get("item") as ItemData, entry.get("quantity", 1)):
			_loot_items.remove_at(_drag_start_index)
	elif _drag_start_type == "equip":
		_player._unequip(_drag_start_equip)
	_refresh_grids()
	_refresh_equipment()


func _drop_to_loot(target: int):
	if _drag_start_type == "player":
		var slot = _player.get_item(_drag_start_index)
		if slot:
			if target >= _loot_items.size():
				_loot_items.append({"item": slot.item, "quantity": 1})
			else:
				_loot_items.insert(target, {"item": slot.item, "quantity": 1})
			_player._remove_item(_drag_start_index, 1)
	elif _drag_start_type == "equip":
		_player._unequip(_drag_start_equip)
	_refresh_grids()
	_refresh_equipment()
