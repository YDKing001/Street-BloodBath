# LootPanel.gd — 搜刮面板：左背包，右战利品
extends CanvasLayer

var _player: Node
var _player_slots: Array = []
var _loot_slots: Array = []
var _loot_items: Array[Dictionary] = []

@onready var player_grid: GridContainer = $MainPanel/PlayerPanel/PlayerGrid
@onready var loot_grid: GridContainer = $MainPanel/LootPanel/LootGrid
@onready var loot_title: Label = $MainPanel/LootPanel/LootTitle


func _ready() -> void:
	add_to_group("container_ui")
	process_mode = Node.PROCESS_MODE_ALWAYS


func open_loot(loot_items: Array) -> void:
	_player = get_tree().get_first_node_in_group("player")
	_loot_items = loot_items
	_build_player_grid()
	_build_loot_grid()
	_hide_crosshair()
	show()


func _build_player_grid() -> void:
	for c in player_grid.get_children():
		c.queue_free()
	_player_slots.clear()

	for i in range(_player.backpack_size):
		var slot = _player.get_item(i)
		var panel: Panel
		if slot and slot.item and slot.item.icon:
			panel = _make_slot(slot.item.icon, slot.quantity, slot.item)
		else:
			panel = _make_empty_slot()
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
					panel = _make_slot(item_data.icon, qty, item_data)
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


func _make_slot(icon: Texture2D, qty: int, item_data: ItemData = null) -> Panel:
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

	if qty > 1:
		var label := Label.new()
		label.text = str(qty)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_font_size_override("font_size", 10)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		label.position = Vector2(3, 3)
		label.size = Vector2(44, 36)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(label)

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

	if _player.has_method("_try_add_item"):
		if _player._try_add_item(item_data, qty):
			_loot_items.remove_at(index)
			_refresh_grids()
			_update_source()
		else:
			loot_title.text = "— 战利品（背包已满）—"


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
	if not item:
		return Color(0.22, 0.22, 0.28)
	var rc: Color = item.rarity_color
	if abs(rc.r - 0.5) < 0.01 and rc.g < 0.01 and abs(rc.b - 0.5) < 0.01:
		return Color(0.4, 0.1, 0.4, 0.5)
	elif rc.b > 0.4 and rc.r < 0.3 and rc.g < 0.3:
		return Color(0.1, 0.3, 0.5, 0.5)
	elif rc.r > 0.4 and rc.g > 0.3 and rc.b < 0.2:
		return Color(0.5, 0.4, 0.1, 0.5)
	return Color(0.22, 0.22, 0.28)


func close_panel() -> void:
	_show_crosshair()
	queue_free()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		close_panel()


func _hide_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_ui_mode"):
		ch.enter_ui_mode()


func _show_crosshair() -> void:
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch and ch.has_method("enter_game_mode"):
		ch.enter_game_mode()
