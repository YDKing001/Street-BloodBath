# src/ui/ContainerUI.gd — 统一掉包面板：左背包，右容器
extends CanvasLayer

var _container: Node = null
var _player: Node = null
var _checkboxes: Array[CheckBox] = []
var _bp_slots: Array = []
var _db_slot: int = -1
var _db_timer: float = 0.0
var _db_pos: Vector2 = Vector2.ZERO

signal container_closed()

@onready var panel: Panel = $Panel
@onready var title_label: Label = $Panel/TitleLabel
@onready var backpack_grid: GridContainer = $Panel/BackpackGrid
@onready var item_list: VBoxContainer = $Panel/ScrollContainer/ItemList
@onready var message_label: Label = $Panel/MessageLabel
@onready var pickup_btn: Button = $Panel/ButtonBar/PickupBtn
@onready var close_btn: Button = $Panel/ButtonBar/CloseBtn

func _ready() -> void:
	add_to_group("container_ui")
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if _db_timer > 0.0:
		_db_timer -= delta
		if _db_timer <= 0.0:
			_db_slot = -1

func open(container: Node) -> void:
	_container = container
	_player = get_tree().get_first_node_in_group("player")
	title_label.text = container.get("container_name") if "container_name" in container else "容器"
	_build_backpack_grid()
	_build_item_list()
	show()
	get_tree().paused = true

func _build_backpack_grid() -> void:
	for c in backpack_grid.get_children():
		c.queue_free()
	_bp_slots.clear()

	var slot_style := StyleBoxFlat.new()
	slot_style.bg_color = Color(0.22, 0.22, 0.28)
	slot_style.corner_radius_top_left = 3
	slot_style.corner_radius_top_right = 3
	slot_style.corner_radius_bottom_right = 3
	slot_style.corner_radius_bottom_left = 3

	for i in range(_player.backpack_size):
		var panel_slot := Panel.new()
		panel_slot.custom_minimum_size = Vector2(40, 36)
		panel_slot.add_theme_stylebox_override("panel", slot_style)

		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(2, 2)
		icon.size = Vector2(36, 32)
		panel_slot.add_child(icon)

		panel_slot.gui_input.connect(_on_bp_slot_input.bind(i))
		backpack_grid.add_child(panel_slot)
		_bp_slots.append(panel_slot)

	_refresh_backpack_grid()

func _refresh_backpack_grid() -> void:
	if not _player:
		return
	for i in range(_player.backpack_size):
		if i >= _bp_slots.size():
			break
		var panel_slot: Panel = _bp_slots[i]
		var icon: TextureRect = panel_slot.get_node("Icon")
		var slot = _player.get_item(i)
		if slot and slot.item.icon:
			icon.texture = slot.item.icon
			icon.show()
		else:
			icon.texture = null
			icon.hide()

func _on_bp_slot_input(event: InputEvent, slot_index: int) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _player.get_item(slot_index) == null:
		return

	if _db_slot == -1:
		_db_slot = slot_index
		_db_timer = 0.3
		_db_pos = (event as InputEventMouseButton).position
		return

	if _db_timer > 0.0 and _db_slot == slot_index:
		var mouse_pos = (event as InputEventMouseButton).position
		if mouse_pos.distance_to(_db_pos) < 10.0:
			_player._use_item(slot_index)
			_refresh_backpack_grid()
			_db_slot = -1
			_db_timer = 0.0
			return

	_db_slot = -1
	_db_timer = 0.0

func _build_item_list() -> void:
	for c in item_list.get_children():
		c.queue_free()
	_checkboxes.clear()
	message_label.hide()

	var items = _get_container_items()
	if items.is_empty():
		var empty_label: Label = Label.new()
		empty_label.text = "（空）"
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item_list.add_child(empty_label)
		pickup_btn.disabled = true
		return

	pickup_btn.disabled = false
	for i in range(items.size()):
		var entry = items[i]
		if entry == null:
			continue
		var item_data = entry.get("item")
		var qty = entry.get("quantity", 1)
		if item_data == null:
			continue

		var hbox: HBoxContainer = HBoxContainer.new()
		var check: CheckBox = CheckBox.new()
		var item_label: Label = Label.new()
		item_label.text = "%s x %d" % [item_data.item_name, qty]
		item_label.size_flags_horizontal = 3
		hbox.add_child(check)
		hbox.add_child(item_label)
		item_list.add_child(hbox)
		_checkboxes.append(check)

func _get_container_items() -> Array[Dictionary]:
	if _container == null:
		return []
	if "contents" in _container and _container.contents != null:
		return _container.contents
	if "loot_items" in _container and _container.loot_items != null:
		return _container.loot_items
	return []

func _on_pickup_pressed() -> void:
	if _player == null or _container == null:
		return
	var items = _get_container_items()
	var picked_any: bool = false
	var full_msg_shown: bool = false

	for i in range(items.size()):
		if i >= _checkboxes.size():
			break
		if not _checkboxes[i].button_pressed:
			continue
		var entry = items[i]
		if entry == null:
			continue
		var item_data = entry.get("item")
		var qty = entry.get("quantity", 1)
		if item_data == null:
			continue

		if _player.has_method("_try_add_item"):
			var added: bool = _player._try_add_item(item_data, qty)
			if added:
				picked_any = true
				items[i] = null
			else:
				if not full_msg_shown:
					message_label.text = "背包已满"
					message_label.show()
					full_msg_shown = true

	var cleaned: Array[Dictionary] = []
	for entry in items:
		if entry != null:
			cleaned.append(entry)

	if "contents" in _container and _container.contents != null:
		_container.contents = cleaned
	if "loot_items" in _container and _container.loot_items != null:
		_container.loot_items = cleaned

	if picked_any:
		message_label.text = "已拾取物品"
		message_label.show()
		_build_item_list()
		_refresh_backpack_grid()

	if cleaned.is_empty():
		if _container is Node and _container.has_method("queue_free"):
			_container.queue_free()
		close_container()

func _on_close_pressed() -> void:
	close_container()

func close_container() -> void:
	hide()
	get_tree().paused = false
	container_closed.emit()
	queue_free()
