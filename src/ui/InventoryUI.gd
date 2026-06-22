# ============================================================
# InventoryUI.gd — 背包/装备界面
#
# 职责（本文件管什么）：
#   - 背包网格：物品图标、数量/耐久显示、品质背景色
#   - 装备槽位：头盔/武器/防弹衣/投掷物
#   - 战利品模式：容器拾取界面
#   - 物品交互：拖拽（格↔格/格→装备栏/格→战利品）、双击使用/装备
#   - 拖拽预览：自动匹配源格子图标大小（EXPAND_IGNORE_SIZE+STRETCH_SCALE）
#   - 右键丢弃、中键滚轮翻页、ScrollContainer滑条
#   - 物品悬浮Tooltip：品质色背景+白框，0.4s延迟弹出
#   - 世界物品掉落：通过 WorldItem.tscn 场景实例化
#
# 不负责（交给其他脚本）：
#   - 物品使用/装备逻辑 → Player.gd._use_item / _equip_from_item
#   - 物品数据定义 → ItemData.gd
#   - 世界物品悬停/拾取 → WorldItem.gd
#
# 继承关系：
#   父类：CanvasLayer (layer=200, 高于HUD的100)
#   子类：无
#
# 关键状态变量（本文件是权威来源）：
#   - _loot_mode / _loot_items → 战利品面板
#   - _db_slot / _db_timer → 双击检测（0.3s）
#   - _dragging / _drag_start_* → 拖拽状态
#   - _slot_panels / _slot_styles → 网格缓存
#
# ⚠️ 修改注意事项：
#   - _refresh_grid 和 _refresh_loot_grid 的耐久/数量显示需要同步维护
#   - _rarity_bg 颜色检测阈值影响品质背景色判定
#   - _drop_slot_to_world 武器用 WorldWeapon.tscn，其他用 WorldItem.tscn
#   - 拖拽新增函数在文件末尾 _start_drag / _finish_drag / _drop_to_*
# ============================================================
extends CanvasLayer

const RARITY_COLORS: Dictionary = {
	"gray": Color(0.22, 0.22, 0.28, 0.5),
	"purple": Color(0.4, 0.1, 0.4, 0.5),
	"blue": Color(0.1, 0.3, 0.5, 0.5),
	"gold": Color(0.5, 0.4, 0.1, 0.5),
}

var _player: Node
var _slot_panels: Array = []
var _slot_styles: Array[StyleBoxFlat] = []
var _db_slot: int = -1
var _db_timer: float = 0.0
var _db_pos: Vector2 = Vector2.ZERO
var _drag_slot: int = -1
# 拖拽系统
var _dragging: bool = false
var _drag_start_slot: int = -1
var _drag_start_is_loot: bool = false
var _drag_start_equip_slot: String = ""
var _drag_preview: TextureRect = null
var _drag_start_panel: Panel = null
var _pending_drag_slot: int = -1
var _pending_drag_is_loot: bool = false
var _drag_mouse_start: Vector2 = Vector2.ZERO

var _loot_mode: bool = false
var _loot_items: Array[Dictionary] = []

var _equip_styles: Dictionary = {}
# Tooltip
var _tooltip: Panel
var _tooltip_label: Label
var _tooltip_timer: float = 0.0
var _tooltip_slot_index: int = -1
var _equip_hit_areas: Dictionary = {}

@onready var background: Panel = $Background
@onready var health_label: Label = $MainPanel/LeftPanel/HealthLabel
@onready var armor_label: Label = $MainPanel/LeftPanel/ArmorLabel
@onready var helmet_empty: Label = $MainPanel/LeftPanel/HelmetSlot/HelmetEmpty
@onready var helmet_icon: TextureRect = $MainPanel/LeftPanel/HelmetSlot/HelmetIcon
@onready var weapon_empty: Label = $MainPanel/LeftPanel/WeaponSlot/WeaponEmpty
@onready var weapon_icon: TextureRect = $MainPanel/LeftPanel/WeaponSlot/WeaponIcon
@onready var vest_empty: Label = $MainPanel/LeftPanel/VestSlot/VestEmpty
@onready var vest_icon: TextureRect = $MainPanel/LeftPanel/VestSlot/VestIcon
@onready var throwable_empty: Label = $MainPanel/LeftPanel/ThrowableSlot/ThrowableEmpty
@onready var throwable_icon: TextureRect = $MainPanel/LeftPanel/ThrowableSlot/ThrowableIcon
@onready var grid_container: GridContainer = $MainPanel/RightPanel/GridContainer
@onready var grid_title: Label = $MainPanel/RightPanel/GridTitle
@onready var popup_overlay: Panel = $PopupOverlay
@onready var action_popup: Panel = $ActionPopup


func _ready() -> void:
	layer = 200
	add_to_group("inventory_ui")

	_player = get_tree().get_first_node_in_group("player")
	if _player:
		_player.backpack_changed.connect(_on_player_backpack_changed)
		_player.equipment_changed.connect(_on_player_equipment_changed)

	for slot_name in ["HelmetSlot", "VestSlot", "ThrowableSlot", "WeaponSlot"]:
		var style := StyleBoxFlat.new()
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_right = 4
		style.corner_radius_bottom_left = 4
		style.bg_color = RARITY_COLORS["gray"]
		var panel: Panel = $MainPanel/LeftPanel.get_node(slot_name)
		panel.add_theme_stylebox_override("panel", style)
		_equip_styles[slot_name] = style

	_build_grid()
	_setup_grid_scroll()
	_refresh_all()

	if _player:
		$MainPanel/LeftPanel/HelmetSlot.gui_input.connect(_on_helmet_slot_input)
		$MainPanel/LeftPanel/WeaponSlot.gui_input.connect(_on_weapon_slot_input)
		$MainPanel/LeftPanel/VestSlot.gui_input.connect(_on_vest_slot_input)
	$MainPanel/LeftPanel/ThrowableSlot.gui_input.connect(_on_throwable_slot_input)

	_hide_crosshair()
	# paused removed for HUD animations

	# Tooltip
	var tooltip_bg := StyleBoxFlat.new()
	tooltip_bg.bg_color = Color(0, 0, 0, 0.85)
	tooltip_bg.set_corner_radius_all(4)
	_tooltip = Panel.new()
	_tooltip.name = "Tooltip"
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.z_index = 100
	_tooltip.add_theme_stylebox_override("panel", tooltip_bg)
	_tooltip.hide()
	add_child(_tooltip)

	_tooltip_label = Label.new()
	_tooltip_label.name = "TooltipLabel"
	_tooltip_label.add_theme_color_override("font_color", Color.WHITE)
	_tooltip_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_tooltip_label.position = Vector2(6, 4)
	_tooltip.add_child(_tooltip_label)


func _process(delta: float) -> void:
	if _db_timer > 0.0:
		_db_timer -= delta
		if _db_timer <= 0.0:
			_db_slot = -1

	# 挂起拖拽：移动超过3px才启动预览
	if _pending_drag_slot >= 0 and not _dragging:
		if _drag_mouse_start.distance_to(get_viewport().get_mouse_position()) > 3.0:
			_start_drag(_pending_drag_slot, _pending_drag_is_loot)
			_pending_drag_slot = -1

	# 拖拽预览跟随鼠标
	if _dragging and _drag_preview:
		var mp := get_viewport().get_mouse_position()
		var hw: float = _drag_preview.size.x / 2.0
		var hh: float = _drag_preview.size.y / 2.0
		_drag_preview.offset_left = mp.x - hw
		_drag_preview.offset_top = mp.y - hh
		_drag_preview.offset_right = mp.x + hw
		_drag_preview.offset_bottom = mp.y + hh

	# Tooltip 检测
	if _loot_mode:
		_tooltip.hide()
	else:
		var hovered: int = _get_hovered_slot()
		if hovered >= 0 or hovered == -2:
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


# ========== 战利品模式 ==========

func open_as_loot(items: Array) -> void:
	_loot_mode = true
	_loot_items = items.duplicate(true)
	grid_title.text = "— 战利品 —"

	if _player:
		_player.backpack_changed.connect(_on_player_backpack_changed)
		_player.equipment_changed.connect(_on_player_equipment_changed)
		$MainPanel/LeftPanel/HelmetSlot.gui_input.connect(_on_helmet_slot_input)
		$MainPanel/LeftPanel/WeaponSlot.gui_input.connect(_on_weapon_slot_input)
		$MainPanel/LeftPanel/VestSlot.gui_input.connect(_on_vest_slot_input)

	_build_grid()
	_refresh_all()

	_hide_crosshair()
	# paused removed for HUD animations


# ========== 品质颜色 ==========

func _rarity_bg(item: ItemData) -> Color:
	if not item:
		return RARITY_COLORS["gray"]
	var rc: Color = item.rarity_color
	# 紫：高红蓝 + 低绿
	if rc.r > 0.4 and rc.g < 0.3 and rc.b > 0.4:
		return RARITY_COLORS["purple"]
	# 蓝：高蓝 + 低红
	elif rc.b > 0.5 and rc.r < 0.3:
		return RARITY_COLORS["blue"]
	# 金/橙：高红绿 + 低蓝
	elif rc.r > 0.4 and rc.g > 0.3 and rc.b < 0.3:
		return RARITY_COLORS["gold"]
	return RARITY_COLORS["gray"]


# ========== 网格构建 ==========

func _build_grid() -> void:
	for c in grid_container.get_children():
		c.queue_free()
	_slot_panels.clear()
	_slot_styles.clear()

	var count: int = _loot_items.size() if _loot_mode else _player.backpack_size

	for i in range(count):
		var panel := Panel.new()
		panel.custom_minimum_size = Vector2(72, 64)

		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = RARITY_COLORS["gray"]
		slot_style.corner_radius_top_left = 4
		slot_style.corner_radius_top_right = 4
		slot_style.corner_radius_bottom_right = 4
		slot_style.corner_radius_bottom_left = 4
		panel.add_theme_stylebox_override("panel", slot_style)
		_slot_styles.append(slot_style)

		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(icon)

		var qty_label := Label.new()
		qty_label.name = "QtyLabel"
		qty_label.add_theme_color_override("font_color", Color.WHITE)
		qty_label.add_theme_color_override("font_shadow_color", Color.BLACK)
		qty_label.add_theme_constant_override("shadow_offset_x", 1)
		qty_label.add_theme_constant_override("shadow_offset_y", 1)
		qty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		qty_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		qty_label.anchors_preset = Control.PRESET_FULL_RECT
		qty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(qty_label)

		panel.gui_input.connect(_on_slot_input.bind(i))
		grid_container.add_child(panel)
		_slot_panels.append(panel)


func _refresh_all() -> void:
	_refresh_stats()
	_refresh_equipment()
	_refresh_grid()


func _refresh_stats() -> void:
	if not _player:
		return
	health_label.text = "生命: %d/%d" % [_player.health, _player.max_health]
	armor_label.text = "头: %d(%d)  身: %d(%d)" % [_player.head_armor, _player.head_armor_durability, _player.body_armor, _player.body_armor_durability]


func _refresh_equipment() -> void:
	if not _player:
		return

	# Helmet
	var helmet: ItemData = _player.equipment.get("helmet") as ItemData
	if helmet:
		helmet_icon.texture = helmet.icon
		helmet_icon.show()
		helmet_empty.hide()
		_set_equip_style("HelmetSlot", helmet)
	else:
		helmet_icon.texture = null
		helmet_icon.hide()
		helmet_empty.show()
		_set_equip_style("HelmetSlot", null)

	# Vest
	var vest: ItemData = _player.equipment.get("vest") as ItemData
	if vest:
		vest_icon.texture = vest.icon
		vest_icon.show()
		vest_empty.hide()
		_set_equip_style("VestSlot", vest)
	else:
		vest_icon.texture = null
		vest_icon.hide()
		vest_empty.show()
		_set_equip_style("VestSlot", null)

	# Weapon
	var weapon: ItemData = _player.equipment.get("weapon") as ItemData
	if weapon:
		weapon_icon.texture = weapon.icon
		weapon_icon.show()
		weapon_empty.hide()
		_set_equip_style("WeaponSlot", weapon)
	else:
		weapon_icon.texture = null
		weapon_icon.hide()
		weapon_empty.show()
		_set_equip_style("WeaponSlot", null)

	# Throwable
	var throwable: ItemData = _player.equipment.get("throwable") as ItemData
	if throwable:
		throwable_icon.texture = throwable.icon
		throwable_icon.show()
		throwable_empty.hide()
		_set_equip_style("ThrowableSlot", throwable)
	else:
		throwable_icon.texture = null
		throwable_icon.hide()
		throwable_empty.show()
		_set_equip_style("ThrowableSlot", null)


func _set_equip_style(slot_name: String, item: ItemData) -> void:
	if not _equip_styles.has(slot_name):
		return
	var style: StyleBoxFlat = _equip_styles[slot_name]
	style.bg_color = _rarity_bg(item)
	var panel: Panel = $MainPanel/LeftPanel.get_node(slot_name)
	panel.add_theme_stylebox_override("panel", style)


func _refresh_grid() -> void:
	if _loot_mode:
		_refresh_loot_grid()
		return
	if not _player:
		return
	var bp = _player.backpack
	for i in range(_player.backpack_size):
		if i >= _slot_panels.size():
			break
		var panel: Panel = _slot_panels[i]
		var icon: TextureRect = panel.get_node("Icon")
		var qty_label: Label = panel.get_node("QtyLabel")

		icon.position = Vector2(2, 2)
		icon.size = Vector2(panel.size.x - 4, panel.size.y - 4)

		var slot = bp[i]
		if slot != null:
			var item_data: ItemData = slot["item"] as ItemData
			if item_data and item_data.icon:
				icon.texture = item_data.icon
			icon.show()
			var qty: int = slot["quantity"]
			if item_data and item_data.instant_use:
				qty_label.hide()
			elif item_data and item_data.durability > 0:
				var dur: int = item_data.current_durability
				if dur < 0: dur = item_data.durability
				qty_label.text = str(dur)
				qty_label.show()
			elif item_data and item_data.max_durability > 0:
				var dur: int = item_data.current_durability
				if dur < 0: dur = item_data.max_durability
				qty_label.text = str(dur)
				qty_label.show()
			elif qty > 1:
				qty_label.text = str(qty)
				qty_label.show()
			else:
				qty_label.hide()
			if i < _slot_styles.size():
				_slot_styles[i].bg_color = _rarity_bg(item_data)
				panel.add_theme_stylebox_override("panel", _slot_styles[i])
		else:
			icon.texture = null
			icon.hide()
			qty_label.hide()
			if i < _slot_styles.size():
				_slot_styles[i].bg_color = RARITY_COLORS["gray"]
				panel.add_theme_stylebox_override("panel", _slot_styles[i])


func _refresh_loot_grid() -> void:
	for i in range(_loot_items.size()):
		if i >= _slot_panels.size():
			break
		var panel: Panel = _slot_panels[i]
		var icon: TextureRect = panel.get_node("Icon")
		var qty_label: Label = panel.get_node("QtyLabel")

		icon.position = Vector2(2, 2)
		icon.size = Vector2(panel.size.x - 4, panel.size.y - 4)

		var entry = _loot_items[i]
		if entry != null:
			var item_data: ItemData = entry.get("item") as ItemData
			if item_data and item_data.icon:
				icon.texture = item_data.icon
			icon.show()
			var qty: int = entry.get("quantity", 1)
			if item_data and item_data.instant_use:
				qty_label.hide()
			elif item_data and item_data.durability > 0:
				var dur: int = item_data.current_durability
				if dur < 0: dur = item_data.durability
				qty_label.text = str(dur)
				qty_label.show()
			elif item_data and item_data.max_durability > 0:
				var dur: int = item_data.current_durability
				if dur < 0: dur = item_data.max_durability
				qty_label.text = str(dur)
				qty_label.show()
			elif qty > 1:
				qty_label.text = str(qty)
				qty_label.show()
			else:
				qty_label.hide()
			if i < _slot_styles.size():
				_slot_styles[i].bg_color = _rarity_bg(item_data)
				panel.add_theme_stylebox_override("panel", _slot_styles[i])
		else:
			icon.texture = null
			icon.hide()
			qty_label.hide()
			if i < _slot_styles.size():
				_slot_styles[i].bg_color = RARITY_COLORS["gray"]
				panel.add_theme_stylebox_override("panel", _slot_styles[i])


func _get_hovered_slot() -> int:
	if not _player:
		return -1
	var mouse_pos := get_viewport().get_mouse_position()
	for i in range(_slot_panels.size()):
		if _slot_panels[i].get_global_rect().has_point(mouse_pos):
			return i
	for equip_key in ["HelmetSlot", "VestSlot", "WeaponSlot", "ThrowableSlot"]:
		var panel: Panel = $MainPanel/LeftPanel.get_node(equip_key)
		if panel.get_global_rect().has_point(mouse_pos):
			return -2
	return -1


func _show_tooltip(slot_index: int):
	if not _player:
		return
	var item: ItemData = null
	if slot_index == -2:
		var equip_key: String = ""
		var mouse_pos := get_viewport().get_mouse_position()
		for ek in ["HelmetSlot", "VestSlot", "WeaponSlot", "ThrowableSlot"]:
			var p: Panel = $MainPanel/LeftPanel.get_node(ek)
			if p.get_global_rect().has_point(mouse_pos):
				equip_key = ek
				break
		if equip_key != "":
			item = _player.equipment.get(equip_key.to_lower().replace("slot", "")) as ItemData
	else:
		var slot = _player.get_item(slot_index)
		if slot != null:
			item = slot.item as ItemData

	if item == null:
		return
	var desc: String = item.description
	if desc == "":
		desc = item.item_name
	_tooltip_label.text = item.item_name + "\n" + desc
	var label_min: Vector2 = _tooltip_label.get_minimum_size()
	_tooltip.size = label_min + Vector2(14, 10)
	var style := StyleBoxFlat.new()
	var bg_c: Color = item.rarity_color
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
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	if _tooltip.position.x + _tooltip.size.x > vp_size.x:
		_tooltip.position.x = get_viewport().get_mouse_position().x - _tooltip.size.x - 15
	if _tooltip.position.y + _tooltip.size.y > vp_size.y:
		_tooltip.position.y = get_viewport().get_mouse_position().y - _tooltip.size.y - 15
	_tooltip.visible = true


func _on_player_backpack_changed(_slot_index: int) -> void:
	if not _loot_mode:
		_refresh_grid()
	_refresh_stats()


func _on_player_equipment_changed(_slot_type: String) -> void:
	_refresh_equipment()
	_refresh_stats()


func _on_slot_input(event: InputEvent, slot_index: int) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if not _player:
		return

	# 右键丢弃
	if event.button_index == MOUSE_BUTTON_RIGHT and not _loot_mode:
		_drop_slot_to_world(slot_index)
		_refresh_grid()
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if _loot_mode:
		if slot_index >= _loot_items.size():
			return
		var entry = _loot_items[slot_index]
		if entry == null:
			return
		var item_data: ItemData = entry.get("item") as ItemData
		var qty: int = entry.get("quantity", 1)
		# 双击装备类直接装上
		if _db_slot == slot_index and _db_timer > 0:
			if item_data.item_type == ItemData.ItemType.WEAPON or item_data.item_type == ItemData.ItemType.ARMOR:
				if _player.has_method("_use_item_from_loot"):
					_player._use_item_from_loot(item_data)
				_loot_items.remove_at(slot_index)
				_refresh_all()
				_db_slot = -1
				_db_timer = 0.0
			return
		_db_slot = slot_index
		_db_timer = 0.3
		# 挂起拖拽，移动超过3px才启动
		_pending_drag_slot = slot_index
		_pending_drag_is_loot = true
		_drag_mouse_start = get_viewport().get_mouse_position()
		return

	# 普通模式
	if _player.get_item(slot_index) == null:
		return
	# 挂起拖拽，移动超过3px才启动
	_pending_drag_slot = slot_index
	_pending_drag_is_loot = false
	_drag_mouse_start = get_viewport().get_mouse_position()
	# 双击检测
	if _db_slot == slot_index and _db_timer > 0:
		_player._use_item(slot_index)
		_refresh_all()
		_db_slot = -1
		_db_timer = 0.0
		return
	_db_slot = slot_index
	_db_timer = 0.3


func _drop_slot_to_world(slot_index: int) -> void:
	var slot = _player.get_item(slot_index)
	if slot == null:
		return
	var item: ItemData = slot.item as ItemData
	if item == null:
		return
	var drop_pos: Vector2 = _player.global_position + Vector2(randf_range(20, 60), randf_range(-20, 20))
	if item.item_type == ItemData.ItemType.WEAPON and item.weapon_data:
		var ww_scene := load("res://src/weapons/WorldWeapon.tscn") as PackedScene
		var ww: Area2D = ww_scene.instantiate()
		ww.weapon_resource = item.weapon_data
		ww.global_position = drop_pos
		_player.get_tree().current_scene.add_child(ww)
	else:
		var wi_scene := load("res://src/level/WorldItem.tscn") as PackedScene
		var pickup: Area2D = wi_scene.instantiate()
		pickup.item_data = item
		pickup.item_qty = 1
		pickup.global_position = drop_pos
		if item.icon:
			var sprite: Sprite2D = pickup.get_node("Sprite2D")
			sprite.texture = item.icon
			sprite.scale = Vector2(0.3, 0.3)
		_player.get_tree().current_scene.add_child(pickup)
	_player._remove_item(slot_index, 1)


var _inv_scroll_setup_done: bool = false

func _setup_grid_scroll():
	if _inv_scroll_setup_done: return
	_inv_scroll_setup_done = true
	var parent = grid_container.get_parent()
	var idx := grid_container.get_index()
	parent.remove_child(grid_container)
	var sc := ScrollContainer.new()
	sc.name = "GridScroll"
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.custom_minimum_size = Vector2(0, 400)
	grid_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(grid_container)
	parent.add_child(sc)
	parent.move_child(sc, idx)


func _is_mouse_over_grid() -> bool:
	var mouse_pos := get_viewport().get_mouse_position()
	var grid_rect := grid_container.get_global_rect()
	return grid_rect.has_point(mouse_pos)


func _on_helmet_slot_input(event: InputEvent) -> void:
	if _loot_mode: return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player and _player.equipment.get("helmet"):
		_player._unequip("helmet")


func _on_vest_slot_input(event: InputEvent) -> void:
	if _loot_mode: return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player and _player.equipment.get("vest"):
		_player._unequip("vest")


func _on_throwable_slot_input(event: InputEvent) -> void:
	if _loot_mode: return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player and _player.equipment.get("throwable"):
		_player._unequip("throwable")


func _on_weapon_slot_input(event: InputEvent) -> void:
	if _loot_mode: return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player and _player.equipment.get("weapon"):
		_player._unequip("weapon")


func _input(event: InputEvent) -> void:
	# 左键松开 → 结束拖拽或清除挂起
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _dragging:
			_finish_drag()
			return
		_pending_drag_slot = -1
		if _drag_slot != -1:
			if not _is_mouse_over_grid():
				_drop_slot_to_world(_drag_slot)
				_refresh_grid()
			_drag_slot = -1
	# 鼠标中键滚轮
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		var p := grid_container.get_parent()
		if p is ScrollContainer: p.scroll_vertical -= 100
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		var p := grid_container.get_parent()
		if p is ScrollContainer: p.scroll_vertical += 100
	if event.is_action_pressed("ui_cancel"):
		close_inventory()
		get_viewport().set_input_as_handled()


func close_inventory() -> void:
	if _player:
		if _player.backpack_changed.is_connected(_on_player_backpack_changed):
			_player.backpack_changed.disconnect(_on_player_backpack_changed)
		if _player.equipment_changed.is_connected(_on_player_equipment_changed):
			_player.equipment_changed.disconnect(_on_player_equipment_changed)
	_show_crosshair()
	if not get_tree().get_first_node_in_group("container_ui"):
		queue_free()


func _hide_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_ui_mode"):
		ch.enter_ui_mode()


func _show_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_game_mode"):
		ch.enter_game_mode()


# ========== 拖拽系统 ==========

func _start_drag(slot_index: int, is_loot: bool, equip_slot: String = ""):
	var icon_tex: Texture2D = null
	if equip_slot != "":
		var item: ItemData = _player.equipment.get(equip_slot) as ItemData
		if item: icon_tex = item.icon
	elif is_loot:
		var entry = _loot_items[slot_index]
		if entry != null: icon_tex = entry.get("item", null).icon
	else:
		var slot = _player.get_item(slot_index)
		if slot != null: icon_tex = slot.item.icon

	if not _drag_preview:
		_drag_preview = TextureRect.new()
		_drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_drag_preview.z_index = 200
		_drag_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_drag_preview.stretch_mode = TextureRect.STRETCH_SCALE
		add_child(_drag_preview)

	_dragging = true
	_drag_start_slot = slot_index
	_drag_start_is_loot = is_loot
	_drag_start_equip_slot = equip_slot

	# 取源格子图标实际大小
	var src_size: Vector2 = Vector2(44, 36)
	if equip_slot == "":
		var panel_idx := slot_index if slot_index >= 0 and slot_index < _slot_panels.size() else -1
		if panel_idx >= 0:
			var src_panel: Panel = _slot_panels[panel_idx]
			if src_panel:
				var src_icon: TextureRect = src_panel.get_node_or_null("Icon") as TextureRect
				if src_icon: src_size = src_icon.size
	_drag_preview.texture = icon_tex
	_drag_preview.size = src_size
	_drag_preview.visible = true

	if equip_slot == "" and slot_index >= 0 and slot_index < _slot_panels.size():
		_drag_start_panel = _slot_panels[slot_index]
		if _drag_start_panel:
			_drag_start_panel.modulate.a = 0.4


func _finish_drag():
	_dragging = false
	if _drag_preview:
		_drag_preview.visible = false
	if _drag_start_panel:
		_drag_start_panel.modulate.a = 1.0
		_drag_start_panel = null

	var mp := get_viewport().get_mouse_position()
	var eq_target := _get_equip_target(mp)
	if eq_target != "":
		_drop_to_equip(eq_target)
		return
	var bag_target := _get_bag_target(mp)
	if bag_target >= 0:
		_drop_to_bag(bag_target)
		return
	if _loot_mode:
		var lt := _get_loot_target(mp)
		if lt >= 0:
			_drop_to_loot(lt)
			return


func _get_equip_target(mp: Vector2) -> String:
	var m := {"helmet": "HelmetSlot", "vest": "VestSlot", "weapon": "WeaponSlot", "throwable": "ThrowableSlot"}
	for ek in m:
		var p: Panel = $MainPanel/LeftPanel.get_node(m[ek])
		if p.get_global_rect().has_point(mp):
			return ek
	return ""


func _get_bag_target(mp: Vector2) -> int:
	for i in range(_slot_panels.size()):
		if _slot_panels[i].get_global_rect().has_point(mp):
			return i
	return -1


func _get_loot_target(mp: Vector2) -> int:
	for i in range(_loot_items.size()):
		if i < _slot_panels.size() and _slot_panels[i].get_global_rect().has_point(mp):
			return i
	return -1


func _drop_to_equip(equip_slot: String):
	if _drag_start_equip_slot != "":
		var a: ItemData = _player.equipment.get(_drag_start_equip_slot) as ItemData
		var b: ItemData = _player.equipment.get(equip_slot) as ItemData
		if a: _player._equip_from_item(a, equip_slot)
		if b: _player._equip_from_item(b, _drag_start_equip_slot)
	elif _drag_start_is_loot:
		var entry = _loot_items[_drag_start_slot]
		if entry != null:
			_player._equip_from_item(entry.get("item") as ItemData, equip_slot)
			_loot_items.remove_at(_drag_start_slot)
	else:
		_player._use_item(_drag_start_slot)
	_refresh_all()


func _drop_to_bag(target: int):
	if _drag_start_is_loot:
		var entry = _loot_items[_drag_start_slot]
		if entry != null:
			if _player._try_add_item(entry.get("item") as ItemData, entry.get("quantity", 1)):
				_loot_items.remove_at(_drag_start_slot)
	elif _drag_start_equip_slot != "":
		_player._unequip(_drag_start_equip_slot)
	else:
		if _drag_start_slot != target:
			_player._swap_backpack_slots(_drag_start_slot, target)
	_refresh_all()


func _drop_to_loot(target: int):
	if not _drag_start_is_loot:
		var slot = _player.get_item(_drag_start_slot)
		if slot != null:
			var new_entry := {"item": slot.item, "quantity": slot.quantity}
			if target >= _loot_items.size():
				_loot_items.append(new_entry)
			else:
				_loot_items.insert(target, new_entry)
			_player._remove_item(_drag_start_slot, slot.quantity)
	else:
		var tmp = _loot_items[_drag_start_slot]
		_loot_items[_drag_start_slot] = _loot_items[target]
		_loot_items[target] = tmp
	_refresh_all()
