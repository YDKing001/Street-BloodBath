# src/ui/InventoryUI.gd
extends CanvasLayer

var _player: Node
var _slot_panels: Array = []
var _db_slot: int = -1
var _db_timer: float = 0.0
var _db_pos: Vector2 = Vector2.ZERO
var _drag_slot: int = -1

var _loot_mode: bool = false
var _loot_items: Array[Dictionary] = []

@onready var background: Panel = $Background
@onready var health_label: Label = $MainPanel/LeftPanel/HealthLabel
@onready var armor_label: Label = $MainPanel/LeftPanel/ArmorLabel
@onready var helmet_empty: Label = $MainPanel/LeftPanel/HelmetSlot/HelmetEmpty
@onready var helmet_icon: TextureRect = $MainPanel/LeftPanel/HelmetSlot/HelmetIcon
@onready var weapon_empty: Label = $MainPanel/LeftPanel/WeaponSlot/WeaponEmpty
@onready var weapon_icon: TextureRect = $MainPanel/LeftPanel/WeaponSlot/WeaponIcon
@onready var grid_container: GridContainer = $MainPanel/RightPanel/GridContainer
@onready var grid_title: Label = $MainPanel/RightPanel/GridTitle
@onready var popup_overlay: Panel = $PopupOverlay
@onready var action_popup: Panel = $ActionPopup


func _ready() -> void:
	add_to_group("inventory_ui")

	_player = get_tree().get_first_node_in_group("player")
	if _player:
		_player.backpack_changed.connect(_on_player_backpack_changed)
		_player.equipment_changed.connect(_on_player_equipment_changed)

	_build_grid()
	_refresh_all()

	if _player:
		$MainPanel/LeftPanel/HelmetSlot.gui_input.connect(_on_helmet_slot_input)
		$MainPanel/LeftPanel/WeaponSlot.gui_input.connect(_on_weapon_slot_input)

	_hide_crosshair()
	# paused removed for HUD animations


func _process(delta: float) -> void:
	if _db_timer > 0.0:
		_db_timer -= delta
		if _db_timer <= 0.0:
			_db_slot = -1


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

	_build_grid()
	_refresh_all()

	_hide_crosshair()
	# paused removed for HUD animations


# ========== 网格构建 ==========

func _build_grid() -> void:
	for c in grid_container.get_children():
		c.queue_free()
	_slot_panels.clear()

	var count: int = _loot_items.size() if _loot_mode else _player.backpack_size

	var slot_style := StyleBoxFlat.new()
	slot_style.bg_color = Color(0.22, 0.22, 0.28)
	slot_style.corner_radius_top_left = 4
	slot_style.corner_radius_top_right = 4
	slot_style.corner_radius_bottom_right = 4
	slot_style.corner_radius_bottom_left = 4

	for i in range(count):
		var panel := Panel.new()
		panel.custom_minimum_size = Vector2(72, 64)
		panel.add_theme_stylebox_override("panel", slot_style)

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
	armor_label.text = "护甲: %d  耐久: %d" % [_player.player_armor, _player.helmet_durability]


func _refresh_equipment() -> void:
	if not _player:
		return
	var helmet = _player.equipment.get("helmet")
	if helmet:
		helmet_icon.texture = helmet.icon
		helmet_icon.show()
		helmet_empty.hide()
	else:
		helmet_icon.texture = null
		helmet_icon.hide()
		helmet_empty.show()

	var weapon = _player.equipment.get("weapon")
	if weapon:
		weapon_icon.texture = weapon.icon
		weapon_icon.show()
		weapon_empty.hide()
	else:
		weapon_icon.texture = null
		weapon_icon.hide()
		weapon_empty.show()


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
			if qty > 1:
				qty_label.text = str(qty)
				qty_label.show()
			else:
				qty_label.hide()
		else:
			icon.texture = null
			icon.hide()
			qty_label.hide()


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
			if qty > 1:
				qty_label.text = str(qty)
				qty_label.show()
			else:
				qty_label.hide()
		else:
			icon.texture = null
			icon.hide()
			qty_label.hide()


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
		if _player.has_method("_try_add_item"):
			if _player._try_add_item(item_data, qty):
				_loot_items.remove_at(slot_index)
				_refresh_loot_grid()
				var src = get_meta("loot_source", null)
				if src and "loot_items" in src:
					src.loot_items.erase(entry)
					if src.loot_items.is_empty() and src.has_method("queue_free"):
						src.queue_free()
			else:
				grid_title.text = "— 战利品（背包已满）—"
		return

	# 普通模式双击使用
	if _player.get_item(slot_index) == null:
		return
	if _db_slot == -1:
		_db_slot = slot_index
		_db_timer = 0.3
		_drag_slot = slot_index
		_db_pos = (event as InputEventMouseButton).position
		return
	if _db_timer > 0.0 and _db_slot == slot_index:
		var mouse_pos = (event as InputEventMouseButton).position
		if mouse_pos.distance_to(_db_pos) < 10.0:
			_player._use_item(slot_index)
			_refresh_all()
			_db_slot = -1
			_db_timer = 0.0
			return
	_db_slot = -1
	_db_timer = 0.0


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
	elif item.icon:
		var pickup := Area2D.new()
		pickup.set_script(load("res://src/level/WorldItem.gd"))
		pickup.item_data = item
		pickup.item_qty = 1
		pickup.collision_layer = 64
		pickup.collision_mask = 2
		var col := CollisionShape2D.new()
		col.shape = CircleShape2D.new()
		col.shape.radius = 20.0
		pickup.add_child(col)
		var sprite := Sprite2D.new()
		sprite.texture = item.icon
		sprite.scale = Vector2(0.3, 0.3)
		sprite.centered = true
		pickup.add_child(sprite)
		pickup.global_position = drop_pos
		pickup.set_meta("bob_base_y", drop_pos.y)
		pickup.set_meta("bob_time", randf() * TAU)
		_player.get_tree().current_scene.add_child(pickup)
	_player._remove_item(slot_index, 1)


func _is_mouse_over_grid() -> bool:
	var mouse_pos := get_viewport().get_mouse_position()
	var grid_rect := grid_container.get_global_rect()
	return grid_rect.has_point(mouse_pos)


func _on_helmet_slot_input(event: InputEvent) -> void:
	if _loot_mode:
		return
	if not (event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player and _player.equipment.get("helmet"):
		_player._unequip("helmet")


func _on_weapon_slot_input(event: InputEvent) -> void:
	if _loot_mode:
		return
	if not (event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player and _player.equipment.get("weapon"):
		_player._unequip("weapon")


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT and _drag_slot != -1:
		if not _is_mouse_over_grid():
			_drop_slot_to_world(_drag_slot)
			_refresh_grid()
		_drag_slot = -1

	if event.is_action_pressed("ui_cancel"):
		close_inventory()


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
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch:
		ch.hide()


func _show_crosshair() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	var ch = get_tree().get_first_node_in_group("crosshair")
	if ch:
		ch.show()
