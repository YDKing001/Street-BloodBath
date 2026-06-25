# MercenaryInformant.gd — 雇佣兵情报员剧情+商店系统
#
# 父类：CharacterBody2D
# 挂载场景：任意有 IdleSprite/WalkSprite 的 NPC 模板
extends CharacterBody2D

enum DState { NONE, MAIN_MENU, DIALOG_SEQ, QUEST_CHOICE, SHOP }

var _state: int = DState.NONE
var _player: Node2D = null
var _dialog_index: int = 0
var _quest_done: bool = false
var _dialog_box: Node = null
var _name_label: Label
var _shop_money: int = 50000

@export var boss_name: String = "雇佣兵成员"
@export var label_offset: Vector2 = Vector2(-50, -80)
var shop_items: Array[Dictionary] = []


func _ready() -> void:
	add_to_group("interactable")
	add_to_group("npc")
	collision_layer = 4
	collision_mask = 1 | 2
	if has_node("WalkSprite"):
		$WalkSprite.visible = false
	if has_node("IdleSprite"):
		$IdleSprite.play("down")
	_name_label = Label.new()
	_name_label.text = boss_name
	_name_label.size = Vector2(120, 20)
	_name_label.position = label_offset
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	call_deferred("add_child", _name_label)
	_name_label.hide()
	_setup_shop_items()


func _setup_shop_items() -> void:
	shop_items = [
		# 药品 ×50 每种
		{ "item": "res://resources/items/medicines/bandage.tres", "price": 100, "max_qty": 50 },
		{ "item": "res://resources/items/medicines/painkiller.tres", "price": 100, "max_qty": 50 },
		{ "item": "res://resources/items/medicines/syringe.tres", "price": 500, "max_qty": 50 },
		{ "item": "res://resources/items/medicines/medkit.tres", "price": 500, "max_qty": 50 },
		{ "item": "res://resources/items/medicines/medical_box.tres", "price": 2000, "max_qty": 50 },
		# 武器各一把
		{ "item": "res://resources/items/ak_weapon.tres", "price": 500, "max_qty": 1 },
		{ "item": "res://resources/items/m4a1_weapon.tres", "price": 800, "max_qty": 1 },
		# 子弹各10叠
		{ "item": "res://resources/items/ak_ammo.tres", "price": 50, "max_qty": 10, "qty_per_purchase": 30 },
		{ "item": "res://resources/items/m4a1_ammo.tres", "price": 80, "max_qty": 10, "qty_per_purchase": 30 },
	]


# ========== 靠近检测 ==========

func _process(_delta: float) -> void:
	if _state != DState.NONE:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player: return
	if global_position.distance_to(player.global_position) < 60:
		if _name_label: _name_label.show()
		if Input.is_action_just_pressed("interact"):
			_start_interact(player)
	else:
		if _name_label: _name_label.hide()


# ========== 交互入口 ==========

func _start_interact(player: Node2D) -> void:
	_player = player
	if _name_label: _name_label.show()
	_player.set_physics_process(false)
	set_physics_process(false)
	var dir := (_player.global_position - global_position).normalized()
	var a := "down"
	if abs(dir.x) > abs(dir.y):
		a = "right" if dir.x > 0 else "left"
	else:
		a = "down" if dir.y > 0 else "up"
	if has_node("IdleSprite"): $IdleSprite.play(a)
	var ac = _player.get_node_or_null("AnimationController")
	if ac and ac.has_method("play_idle"): ac.play_idle()
	_show_main_menu()


func _end_interact() -> void:
	if _player: _player.set_physics_process(true)
	set_physics_process(true)
	if _name_label: _name_label.hide()
	_state = DState.NONE
	_player = null


# ========== DialogBox 管理 ==========

func _get_dialog() -> Node:
	if _dialog_box and is_instance_valid(_dialog_box):
		return _dialog_box
	var scn := load("res://src/ui/DialogBox.tscn") as PackedScene
	_dialog_box = scn.instantiate()
	get_tree().root.add_child(_dialog_box)
	return _dialog_box


func _kill_dialog() -> void:
	if _dialog_box and is_instance_valid(_dialog_box):
		_dialog_box.hide_all()
		_dialog_box.queue_free()
	_dialog_box = null


func _disconnect_dialog() -> void:
	if not _dialog_box or not is_instance_valid(_dialog_box):
		return
	if _dialog_box.dialogue_advanced.is_connected(_on_quest_advanced):
		_dialog_box.dialogue_advanced.disconnect(_on_quest_advanced)
	if _dialog_box.option_selected.is_connected(_on_option_selected):
		_dialog_box.option_selected.disconnect(_on_option_selected)
	if _dialog_box.option_selected.is_connected(_on_quest_selected):
		_dialog_box.option_selected.disconnect(_on_quest_selected)


# ========== 主菜单 ==========

func _show_main_menu() -> void:
	_state = DState.MAIN_MENU
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.option_selected.connect(_on_option_selected)
	dlg.show_choices(boss_name, ["对话", "交易", "没什么好说的了"])


func _on_option_selected(index: int) -> void:
	if _state == DState.MAIN_MENU:
		match index:
			0:
				if _quest_done:
					_show_one_liner("你好好想想吧。")
				else:
					_start_quest_dialog()
			1:
				_get_dialog().show_dialog(boss_name, "想买什么？")
				await get_tree().create_timer(1.2).timeout
				_open_shop()
			2:
				_show_one_liner("祝你好运。", true)


# ========== 任务对话 ==========

func _start_quest_dialog() -> void:
	_state = DState.DIALOG_SEQ
	_dialog_index = 0
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.dialogue_advanced.connect(_on_quest_advanced)
	_show_quest_line()


func _show_quest_line() -> void:
	var lines: Array[Dictionary] = [
		{ "speaker": boss_name, "text": "内部早就得到消息了，不接应我们，你最后是死路一条。", "is_player": false },
		{ "speaker": boss_name, "text": "合作的话，三七分成。", "is_player": false },
		{ "speaker": "神秘奇男子", "text": "怎么才七成？", "is_player": true },
		{ "speaker": boss_name, "text": "七成那是人家的！", "is_player": false },
		{ "speaker": "神秘奇男子", "text": "我考虑考虑。", "is_player": true },
		{ "speaker": boss_name, "text": "明天早上就行动了，没工夫浪费时间。", "is_player": false },
	]
	if _dialog_index < lines.size():
		var line: Dictionary = lines[_dialog_index]
		_get_dialog().show_dialog(line["speaker"], line["text"], line.get("is_player", false))
	else:
		_disconnect_dialog()
		_show_quest_choice()


func _on_quest_advanced() -> void:
	_dialog_index += 1
	_show_quest_line()


# ========== 任务选择：接受/拒绝 ==========

func _show_quest_choice() -> void:
	_state = DState.QUEST_CHOICE
	_quest_done = true
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.option_selected.connect(_on_quest_selected)
	dlg.show_choices(boss_name, ["接受", "拒绝"])


func _on_quest_selected(index: int) -> void:
	var dlg := _get_dialog()
	_disconnect_dialog()
	if index == 0:
		# 接受 → 给三级防弹衣 + 弹窗
		dlg.dialogue_advanced.connect(func():
			_disconnect_dialog()
			_show_main_menu()
		)
		dlg.show_dialog(boss_name, "这件装备穿上，到时候记得接应。")
		_give_reward()
	else:
		# 拒绝
		dlg.dialogue_advanced.connect(func():
			_disconnect_dialog()
			_show_main_menu()
		)
		dlg.show_dialog(boss_name, "你自己好自为之吧。")


func _give_reward() -> void:
	var vest := load("res://resources/items/armor/vests/vest_3_heavy.tres") as ItemData
	var box := load("res://resources/items/medicines/medical_box.tres") as ItemData
	if vest and _player.has_method("_try_add_item"):
		_player._try_add_item(vest, 1)
		NotificationManager.push(vest.item_name, vest.icon, 1, true, vest.rarity_color)
	if box and _player.has_method("_try_add_item"):
		_player._try_add_item(box, 1)
		NotificationManager.push(box.item_name, box.icon, 1, true, box.rarity_color)


# ========== 单句对话 ==========

func _show_one_liner(text: String, is_farewell: bool = false) -> void:
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.dialogue_advanced.connect(func():
		_disconnect_dialog()
		if is_farewell:
			_kill_dialog()
			_walk_away()
		else:
			_show_main_menu()
	)
	dlg.show_dialog(boss_name, text)


func _walk_away() -> void:
	if _player: _player.set_physics_process(true)
	if has_node("IdleSprite"): $IdleSprite.visible = false
	if has_node("WalkSprite"):
		$WalkSprite.visible = true
		$WalkSprite.play("down")
	_state = DState.NONE
	_player = null
	# 往下走，每帧检测位置
	set_physics_process(true)
	_running_away = true

var _running_away: bool = false

func _physics_process(_delta: float) -> void:
	if not _running_away: return
	velocity = Vector2(0, 120)
	move_and_slide()
	var cam := get_viewport().get_camera_2d()
	if cam:
		var vs := get_viewport().get_visible_rect().size
		if global_position.y > cam.global_position.y + vs.y * 0.5 + 200:
			queue_free()


# ========== 商店 ==========

func _open_shop() -> void:
	_state = DState.SHOP
	_kill_dialog()
	var shop_ui_scene := load("res://src/ui/LootPanel.tscn") as PackedScene
	var shop_ui := shop_ui_scene.instantiate()
	get_tree().root.add_child(shop_ui)
	shop_ui.open_as_shop(shop_items, _player, _shop_money, boss_name)
	shop_ui.shop_closed.connect(func():
		_show_main_menu()
	)
