# src/ui/HUD.gd
extends CanvasLayer

@onready var health_label: Label = $Panel/HealthLabel
@onready var ammo_label: Label = $Panel/AmmoLabel
@onready var reload_bar: ProgressBar = $Panel/ReloadBar
@onready var reload_timer: Timer = $ReloadTimer
@onready var time_label: Label = $Panel/TimeLabel
@onready var money_label: Label = $Panel/MoneyLabel
@onready var backpack_btn: Button = $BackpackBtn
var armor_label: Label

var _player: Node

func _ready() -> void:
	add_to_group("hud")
	process_mode = Node.PROCESS_MODE_ALWAYS
	reload_bar.hide()
	backpack_btn.pressed.connect(_open_backpack)

	armor_label = Label.new()
	armor_label.position = Vector2(6, 48)
	armor_label.add_theme_color_override("font_color", Color.WHITE)
	$Panel.add_child(armor_label)

	_player = get_tree().get_first_node_in_group("player")
	if _player:
		_player.health_changed.connect(_on_health_changed)
		_player.player_died.connect(_on_player_died)
		_player.money_changed.connect(_on_money_changed)
		_player.equipment_changed.connect(_on_equipment_changed)
		_connect_weapon()
		_on_health_changed(_player.health, _player.max_health)
		_on_money_changed(_player.money)
		_on_equipment_changed("helmet")

	if TimeManager:
		TimeManager.time_changed.connect(_on_time_changed)
		_on_time_changed(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)

func _connect_weapon() -> void:
	if not _player:
		return
	if _player.weapon:
		if not _player.weapon.ammo_changed.is_connected(_on_ammo_changed):
			_player.weapon.ammo_changed.connect(_on_ammo_changed)
			_player.weapon.reload_started.connect(_on_reload_started)
			_player.weapon.reload_finished.connect(_on_reload_finished)
		_on_ammo_changed(_player.weapon.current_ammo, _player.weapon.weapon_data.magazine_size)
	else:
		ammo_label.text = "弹药: -- / --"

func _on_equipment_changed(slot_type: String) -> void:
	if slot_type == "weapon":
		_connect_weapon()
	elif slot_type == "helmet":
		if _player and _player.equipment.get("helmet"):
			armor_label.text = "护甲:%d 耐久:%d" % [_player.player_armor, _player.helmet_durability]
		else:
			armor_label.text = "护甲: 无"

func _on_time_changed(day: int, _tod: int, _minute: int) -> void:
	time_label.text = "第%d天 %s %s" % [day, TimeManager.tod_string(), TimeManager.time_string()]

func _on_health_changed(current: int, max_hp: int) -> void:
	health_label.text = "生命: %d / %d" % [current, max_hp]

func _on_ammo_changed(current: int, max_ammo: int) -> void:
	ammo_label.text = "弹药: %d / %d" % [current, max_ammo]

func _on_reload_started(reload_time: float) -> void:
	reload_bar.show()
	reload_bar.max_value = reload_time
	reload_bar.value = 0
	reload_timer.wait_time = reload_time
	reload_timer.start()

func _on_reload_finished() -> void:
	reload_bar.hide()
	reload_timer.stop()

func _on_player_died() -> void:
	health_label.text = "生命: 0 / 100——你死了"

func _on_money_changed(amount: int) -> void:
	money_label.text = "$%d" % amount

func _open_backpack() -> void:
	if get_tree().get_first_node_in_group("inventory_ui") or get_tree().get_first_node_in_group("container_ui"):
		return
	var inventory = load("res://src/ui/InventoryUI.tscn").instantiate()
	get_tree().current_scene.add_child(inventory)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			_toggle_backpack()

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
		_open_backpack()

func _process(_delta: float) -> void:
	if reload_timer.time_left > 0:
		reload_bar.value = reload_bar.max_value - reload_timer.time_left
