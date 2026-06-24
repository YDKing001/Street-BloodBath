# ============================================================
# LootPanel.gd — 搜刮面板 / 商店面板
#
# 职责：
#   - 左侧：玩家背包 + 装备槽 + (商店模式)双方金钱
#   - 右侧：战利品 / 商店商品
#   - 拖拽：背包↔装备↔战利品
#   - 商店模式：左键购买、右键卖出、双击使用、ESC关闭
#
# 父类：CanvasLayer (layer=200)
# ============================================================
extends CanvasLayer

var _player: Node
var _player_slots: Array = []
var _loot_slots: Array = []
var _loot_items: Array[Dictionary] = []

# 商店模式
var _shop_mode: bool = false
var _shop_items: Array = []
var _shop_player: Node2D = null
var _shop_money: int = 0
var _player_money_label: Label = null
var _shop_money_label: Label = null

signal shop_closed()

# Tooltip
var _tooltip: Panel
var _tooltip_label: Label
var _tooltip_timer: float = 0.0
var _tooltip_slot_index: int = -1
var _tooltip_is_loot: bool = false

@onready var player_grid: GridContainer = $MainPanel/PlayerPanel/PlayerGrid
@onready var loot_grid: GridContainer = $MainPanel/LootPanel/LootGrid
@onready var loot_title: Label = $MainPanel/LootPanel/LootTitle
@onready var left_panel: Panel = $LeftPanel
@onready var char_title: Label = $LeftPanel/CharacterTitle
@onready var health_label: Label = $LeftPanel/HealthLabel
@onready var armor_label: Label = $LeftPanel/ArmorLabel
@onready var helmet_icon: TextureRect = $LeftPanel/HelmetSlot/HelmetIcon
@onready var weapon_icon: TextureRect = $LeftPanel/WeaponSlot/WeaponIcon
@onready var vest_icon: TextureRect = $LeftPanel/VestSlot/VestIcon
@onready var helmet_empty: Label = $LeftPanel/HelmetSlot/HelmetEmpty
@onready var vest_empty: Label = $LeftPanel/VestSlot/VestEmpty
@onready var weapon_empty: Label = $LeftPanel/WeaponSlot/WeaponEmpty

var _dragging: bool = false
var _drag_start_type: String = ""
var _drag_start_index: int = -1
var _drag_start_equip: String = ""
var _drag_preview: TextureRect = null
var _db_slot: int = -1
var _db_timer: float = 0.0


func _ready() -> void:
	layer = 200
	add_to_group("container_ui")
	process_mode = Node.PROCESS_MODE_ALWAYS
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
	if _db_timer > 0.0:
		_db_timer -= delta
		if _db_timer <= 0.0:
			_db_slot = -1
	if _dragging and _drag_preview:
		var mp := get_viewport().get_mouse_position()
		var hw: float = _drag_preview.size.x / 2.0
		var hh: float = _drag_preview.size.y / 2.0
		_drag_preview.offset_left = mp.x - hw
		_drag_preview.offset_top = mp.y - hh
		_drag_preview.offset_right = mp.x + hw
		_drag_preview.offset_bottom = mp.y + hh
	if not _shop_mode:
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
	if not _player: return
	var item_data: ItemData = null
	if _tooltip_is_loot:
		if index < _loot_items.size():
			item_data = _loot_items[index].get("item") as ItemData
	else:
		var slot = _player.get_item(index)
		if slot: item_data = slot.item as ItemData
	if item_data == null: return
	var desc: String = item_data.description
	if desc == "": desc = item_data.item_name
	_tooltip_label.text = item_data.item_name + "\n" + desc
	var label_min := _tooltip_label.get_minimum_size()
	_tooltip.size = label_min + Vector2(14, 10)
	var style := StyleBoxFlat.new()
	var bg_c := item_data.rarity_color
	bg_c.a = 0.9
	style.bg_color = bg_c
	style.border_width_left = 1; style.border_width_right = 1
	style.border_width_top = 1; style.border_width_bottom = 1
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


# ========== 战利品模式 ==========

func open_loot(loot_items: Array) -> void:
	_player = get_tree().get_first_node_in_group("player")
	_loot_items = loot_items
	_shop_mode = false
	if _player and not _player.equipment_changed.is_connected(_on_equipment_changed):
		_player.equipment_changed.connect(_on_equipment_changed)
	_restore_left_panel()
	_setup_scroll()
	_build_player_grid()
	_build_loot_grid()
	_refresh_equipment()
	_setup_equip_drag()
	_hide_crosshair()
	show()


# ========== 商店模式 ==========

func open_as_shop(items: Array, player: Node2D, shop_money: int = 0, shop_name: String = "武器店") -> void:
	_shop_mode = true
	_shop_items = items
	_shop_player = player
	_shop_money = shop_money
	_player = player
	loot_title.text = "— " + shop_name + " —"
	_make_money_labels()
	_setup_scroll()
	_build_player_grid()
	_build_shop_grid()
	_refresh_equipment()
	_setup_equip_drag()
	_hide_crosshair()
	show()


func _make_money_labels() -> void:
	_cleanup_money_labels()
	health_label.hide()
	armor_label.hide()
	char_title.text = "— 资金 —"
	_player_money_label = Label.new()
	_player_money_label.text = "你: $" + str(_player.money if "money" in _player else 0)
	_player_money_label.position = Vector2(10, 40)
	_player_money_label.size = Vector2(160, 22)
	_player_money_label.add_theme_color_override("font_color", Color(0.3, 1, 0.3, 1))
	_player_money_label.add_theme_font_size_override("font_size", 14)
	left_panel.add_child(_player_money_label)
	var main_panel := $MainPanel
	_shop_money_label = Label.new()
	_shop_money_label.text = "店: $" + str(_shop_money)
	_shop_money_label.position = Vector2(330, 368)
	_shop_money_label.size = Vector2(280, 22)
	_shop_money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_shop_money_label.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
	_shop_money_label.add_theme_font_size_override("font_size", 14)
	main_panel.add_child(_shop_money_label)
	_refresh_money_labels()


func _cleanup_money_labels() -> void:
	if _player_money_label and is_instance_valid(_player_money_label):
		_player_money_label.queue_free()
	_player_money_label = null
	if _shop_money_label and is_instance_valid(_shop_money_label):
		_shop_money_label.queue_free()
	_shop_money_label = null


func _restore_left_panel() -> void:
	_cleanup_money_labels()
	health_label.show()
	armor_label.show()
	char_title.text = "— 角色 —"


func _refresh_money_labels() -> void:
	if _player_money_label and is_instance_valid(_player_money_label):
		_player_money_label.text = "你: $" + str(_player.money if "money" in _player else 0)
	if _shop_money_label and is_instance_valid(_shop_money_label):
		_shop_money_label.text = "店: $" + str(_shop_money)


# ========== 通用：从条目获取 ItemData ==========

func _get_item_from_entry(entry: Dictionary) -> ItemData:
	# 优先直接用存储的对象（卖出物品无文件路径）
	var obj = entry.get("item_data")
	if obj is ItemData:
		return obj
	# 否则从文件路径加载
	var path: String = entry.get("item", "")
	if path == "" or path == "res://":
		return null
	return load(path) as ItemData


# ========== 价格计算 ==========

func _get_item_price(entry: Dictionary) -> int:
	var base: int = entry.get("price", 0)
	if base <= 0:
		base = 100
	var item_res := _get_item_from_entry(entry)
	if item_res == null:
		return base
	if item_res.durability > 0 and item_res.max_durability > 0:
		var dur: int = item_res.current_durability
		if dur < 0: dur = item_res.max_durability
		return max(1, int(float(base) * float(dur) / float(item_res.max_durability)))
	return base


func _build_shop_grid() -> void:
	for c in loot_grid.get_children():
		c.queue_free()
	_loot_slots.clear()

	for i in range(_shop_items.size()):
		var entry = _shop_items[i]
		var item_res := _get_item_from_entry(entry)
		if item_res == null:
			continue

		var price: int = _get_item_price(entry)

		var panel := Panel.new()
		panel.custom_minimum_size = Vector2(50, 42)
		var ss := StyleBoxFlat.new()
		var bg_c := item_res.rarity_color
		bg_c.a = 0.35
		ss.bg_color = bg_c
		ss.corner_radius_top_left = 3; ss.corner_radius_top_right = 3
		ss.corner_radius_bottom_right = 3; ss.corner_radius_bottom_left = 3
		panel.add_theme_stylebox_override("panel", ss)

		if item_res.icon:
			var tex := TextureRect.new()
			tex.texture = item_res.icon
			tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tex.position = Vector2(3, 3)
			tex.size = Vector2(44, 36)
			panel.add_child(tex)

		var price_label := Label.new()
		price_label.text = "$" + str(price)
		price_label.position = Vector2(2, 2)
		price_label.add_theme_color_override("font_color", Color(1, 0.9, 0.3, 1))
		price_label.add_theme_font_size_override("font_size", 10)
		panel.add_child(price_label)

		var qty_label := Label.new()
		qty_label.text = str(entry["max_qty"])
		qty_label.position = Vector2(panel.custom_minimum_size.x - 18, panel.custom_minimum_size.y - 16)
		qty_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
		qty_label.add_theme_font_size_override("font_size", 10)
		panel.add_child(qty_label)

		var idx: int = i
		panel.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_on_shop_item_clicked(idx)
		)

		loot_grid.add_child(panel)
		_loot_slots.append(panel)


func _on_shop_item_clicked(index: int) -> void:
	if not _shop_player: return
	if index < 0 or index >= _shop_items.size(): return

	var entry = _shop_items[index]
	var price: int = _get_item_price(entry)
	var current_qty: int = entry["max_qty"]
	if current_qty <= 0: return
	if not _shop_player.has_method("spend_money"): return

	if _shop_player.spend_money(price):
		_shop_money += price
		var item_res := _get_item_from_entry(entry)
		if item_res == null:
			_shop_player.add_money(price)
			_shop_money -= price
			return
		var qty: int = entry.get("qty_per_purchase", 1)
		if _shop_player.has_method("_try_add_item"):
			if _shop_player._try_add_item(item_res, qty):
				entry["max_qty"] = current_qty - 1
				if AudioManager.has_method("play_ui"):
					AudioManager.play_ui("dollor_earn")
				_build_player_grid()
				_build_shop_grid()
				_refresh_money_labels()


# ========== 右键卖出（商店模式） ==========

func _sell_item(index: int) -> void:
	if not _shop_player: return
	var slot = _player.get_item(index)
	if slot == null: return
	var item: ItemData = slot.item as ItemData
	if item == null: return

	var price: int = 100
	if item.durability > 0 and item.max_durability > 0:
		var dur: int = item.current_durability
		if dur < 0: dur = item.max_durability
		price = max(1, int(float(price) * float(dur) / float(item.max_durability)))

	# 老板钱不够不收
	if _shop_money < price:
		return

	# 加入商店：有路径用路径，无路径存对象本体
	var sold: Dictionary = { "price": price, "max_qty": 1 }
	var rpath: String = item.resource_path
	if rpath != "" and rpath != "res://":
		sold["item"] = rpath
	else:
		sold["item_data"] = item
	_shop_items.append(sold)

	_player._remove_item(index, 1)
	_player.add_money(price)
	_shop_money -= price
	if _shop_money < 0: _shop_money = 0

	if AudioManager.has_method("play_ui"):
		AudioManager.play_ui("dollor_earn")

	_build_player_grid()
	_build_shop_grid()
	_refresh_money_labels()
	_refresh_equipment()


# ========== 网格/装备 ==========

var _scroll_setup_done: bool = false

func _setup_scroll():
	if _scroll_setup_done: return
	_scroll_setup_done = true

	# 左侧背包滚动 — 用玩家网格原有的 offset 作为 ScrollContainer 的边界
	var pp = player_grid.get_parent()
	var pidx := player_grid.get_index()
	var pg_orig := Rect2(player_grid.offset_left, player_grid.offset_top, player_grid.offset_right - player_grid.offset_left, player_grid.offset_bottom - player_grid.offset_top)
	pp.remove_child(player_grid)
	var psc := ScrollContainer.new()
	psc.name = "PlayerScroll"
	psc.offset_left = pg_orig.position.x
	psc.offset_top = pg_orig.position.y
	psc.offset_right = pg_orig.position.x + pg_orig.size.x
	psc.offset_bottom = pg_orig.position.y + pg_orig.size.y
	psc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	psc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	player_grid.offset_left = 0
	player_grid.offset_top = 0
	player_grid.offset_right = pg_orig.size.x
	player_grid.offset_bottom = 0  # GridContainer 自动撑高
	player_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	psc.add_child(player_grid)
	pp.add_child(psc)
	pp.move_child(psc, pidx)

	# 右侧商品滚动 — 同理取原 loot_grid 的边界
	var lp = loot_grid.get_parent()
	var lidx := loot_grid.get_index()
	var lg_orig := Rect2(loot_grid.offset_left, loot_grid.offset_top, loot_grid.offset_right - loot_grid.offset_left, loot_grid.offset_bottom - loot_grid.offset_top)
	lp.remove_child(loot_grid)
	var lsc := ScrollContainer.new()
	lsc.name = "LootScroll"
	lsc.offset_left = lg_orig.position.x
	lsc.offset_top = lg_orig.position.y
	lsc.offset_right = lg_orig.position.x + lg_orig.size.x
	lsc.offset_bottom = lg_orig.position.y + lg_orig.size.y
	lsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lsc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	loot_grid.offset_left = 0
	loot_grid.offset_top = 0
	loot_grid.offset_right = lg_orig.size.x
	loot_grid.offset_bottom = 0
	loot_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lsc.add_child(loot_grid)
	lp.add_child(lsc)
	lp.move_child(lsc, lidx)


func _refresh_equipment():
	if not _player: return
	var icons := {"helmet": helmet_icon, "vest": vest_icon, "weapon": weapon_icon}
	var empties := {"helmet": helmet_empty, "vest": vest_empty, "weapon": weapon_empty}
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
	var eq_slots := {"helmet": "HelmetSlot", "vest": "VestSlot", "weapon": "WeaponSlot"}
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
	ss.corner_radius_top_left = 3; ss.corner_radius_top_right = 3
	ss.corner_radius_bottom_right = 3; ss.corner_radius_bottom_left = 3
	panel.add_theme_stylebox_override("panel", ss)
	return panel


func _make_slot(icon: Texture2D, qty: int, item_data: ItemData, _is_loot: bool) -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(50, 42)
	var ss := StyleBoxFlat.new()
	ss.bg_color = _rarity_bg(item_data)
	ss.corner_radius_top_left = 3; ss.corner_radius_top_right = 3
	ss.corner_radius_bottom_right = 3; ss.corner_radius_bottom_left = 3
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


# ========== 槽位点击 ==========

func _on_loot_slot_clicked(event: InputEvent, index: int) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if index >= _loot_items.size(): return
	var entry = _loot_items[index]
	if entry == null: return
	var item_data: ItemData = entry.get("item") as ItemData
	var qty: int = entry.get("quantity", 1)
	if item_data.item_type == ItemData.ItemType.KEY_ITEM and item_data.item_name == "美元":
		if _player.has_method("add_money"):
			_player.add_money(qty)
		_loot_items.remove_at(index)
		_refresh_grids()
		_update_source()
		return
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
	_db_slot = index; _db_timer = 0.3
	_start_drag("loot", index, "")


func _on_player_slot_clicked(event: InputEvent, index: int) -> void:
	if not (event is InputEventMouseButton and event.pressed): return
	if _shop_mode and event.button_index == MOUSE_BUTTON_RIGHT:
		_sell_item(index)
		return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		var slot = _player.get_item(index)
		if slot: _drop_to_world(index)
		return
	if event.button_index != MOUSE_BUTTON_LEFT: return
	if _db_slot == index and _db_timer > 0:
		_player._use_item(index)
		_refresh_grids()
		if _shop_mode:
			_build_shop_grid()
			_refresh_equipment()
			_refresh_money_labels()
		_db_slot = -1; _db_timer = 0.0
		return
	_db_slot = index; _db_timer = 0.3
	_start_drag("player", index, "")


func _refresh_grids() -> void:
	_build_player_grid()
	if _shop_mode:
		_build_shop_grid()
	else:
		_build_loot_grid()


func _update_source() -> void:
	var src = get_meta("loot_source", null)
	if src and "loot_items" in src:
		src.loot_items = _loot_items.duplicate(true)
		if src.loot_items.is_empty() and src.has_method("queue_free"):
			src.queue_free()


func _rarity_bg(item: ItemData) -> Color:
	if not item: return Color(0.22, 0.22, 0.28)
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
	_cleanup_money_labels()
	_restore_left_panel()
	_show_crosshair()
	if _shop_mode:
		_shop_mode = false
		shop_closed.emit()
	queue_free()




func _scroll_at_mouse(amount: int) -> void:
	var mp := get_viewport().get_mouse_position()
	# 判断鼠标在哪一侧，滚对应的滚动容器
	var ps := player_grid.get_parent()
	var ls := loot_grid.get_parent()
	if ls is ScrollContainer and ls.get_global_rect().has_point(mp):
		ls.scroll_vertical += amount
	elif ps is ScrollContainer:
		ps.scroll_vertical += amount
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _dragging:
			_finish_drag()
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_scroll_at_mouse(-100)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_scroll_at_mouse(100)
	if event.is_action_pressed("ui_cancel"):
		if _shop_mode:
			_shop_mode = false
			shop_closed.emit()
		close_panel()
		get_viewport().set_input_as_handled()


func _hide_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_ui_mode"): ch.enter_ui_mode()


func _show_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_game_mode"): ch.enter_game_mode()


# ========== 拖拽 ==========

func _on_equip_slot_input(event: InputEvent, equip_key: String) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player.equipment.get(equip_key) == null: return
	_player._unequip(equip_key)
	_refresh_grids()
	_refresh_equipment()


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
	if _drag_preview: _drag_preview.visible = false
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
	var slots := {"helmet": "HelmetSlot", "vest": "VestSlot", "weapon": "WeaponSlot"}
	for ek in slots:
		var p: Panel = $LeftPanel.get_node(slots[ek])
		if p.get_global_rect().has_point(mp): return ek
	return ""


func _get_player_slot(mp: Vector2) -> int:
	for i in range(_player_slots.size()):
		if _player_slots[i].get_global_rect().has_point(mp): return i
	return -1


func _get_loot_slot(mp: Vector2) -> int:
	for i in range(_loot_slots.size()):
		if _loot_slots[i].get_global_rect().has_point(mp): return i
	return -1


func _drop_to_equip(equip_key: String):
	if _drag_start_type == "equip":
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
