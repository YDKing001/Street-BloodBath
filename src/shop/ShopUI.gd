# src/shop/ShopUI.gd
extends CanvasLayer

signal shop_closed()

@onready var money_label: Label = $Panel/MoneyLabel
@onready var item_container: VBoxContainer = $Panel/ItemContainer
@onready var info_label: Label = $Panel/InfoLabel

var shop_items: Array[Dictionary] = [
	{ "name": "步枪", "price": 50, "info": "高伤害 弹夹30发" },
	{ "name": "霰弹枪", "price": 80, "info": "散射 近距离高伤" },
	{ "name": "弹药补给", "price": 20, "info": "补满当前武器弹药" },
	{ "name": "医疗包", "price": 30, "info": "恢复2点生命" },
]

func _ready() -> void:
	hide()

func open_shop() -> void:
	_refresh()
	show()
	get_tree().paused = true
	if TimeManager:
		TimeManager.pause_time()

func close_shop() -> void:
	hide()
	get_tree().paused = false
	if TimeManager:
		TimeManager.resume_time()
	shop_closed.emit()

func _refresh() -> void:
	for child in item_container.get_children():
		child.queue_free()

	var player: Node = get_tree().get_first_node_in_group("player")
	if not player:
		return

	money_label.text = "持有: $%d" % player.money

	for i in range(shop_items.size()):
		var item: Dictionary = shop_items[i]
		var btn: Button = Button.new()
		btn.text = "%s — $%d" % [item["name"], item["price"]]
		btn.pressed.connect(_on_buy.bind(i))
		btn.mouse_entered.connect(_on_hover.bind(i))
		item_container.add_child(btn)

	var close_btn: Button = Button.new()
	close_btn.text = "离开商店"
	close_btn.pressed.connect(close_shop)
	item_container.add_child(close_btn)

func _on_hover(index: int) -> void:
	var item: Dictionary = shop_items[index]
	info_label.text = item.get("info", "")

func _on_buy(index: int) -> void:
	var player: Node = get_tree().get_first_node_in_group("player")
	if not player:
		return

	var item: Dictionary = shop_items[index]
	if not player.spend_money(item["price"]):
		info_label.text = "钱不够！"
		return

	var item_name: String = item["name"]
	match item_name:
		"步枪":
			_equip_weapon(player, 2, 30, 0.15)
			info_label.text = "购买了步枪！"
		"霰弹枪":
			_equip_weapon(player, 3, 2, 0.8)
			info_label.text = "购买了霰弹枪！"
		"弹药补给":
			if player.weapon:
				player.weapon.current_ammo = player.weapon.weapon_data.magazine_size
				player.weapon.ammo_changed.emit(player.weapon.current_ammo, player.weapon.weapon_data.magazine_size)
			info_label.text = "弹药已补满！"
		"医疗包":
			player.heal(2)
			info_label.text = "恢复了2点生命！"
	_refresh()

func _equip_weapon(player: Node, dmg: int, mag: int, rate: float) -> void:
	if not player.weapon:
		return
	player.weapon.weapon_data.damage = dmg
	player.weapon.weapon_data.magazine_size = mag
	player.weapon.weapon_data.fire_rate = rate
	player.weapon.current_ammo = mag
	player.weapon.ammo_changed.emit(player.weapon.current_ammo, mag)
