# WeaponShopBoss.gd — 武器店老板剧情系统
#
# 职责：
#   - 靠近检测（距离<60 + E键）
#   - 对话状态机，信号驱动
#   - 商店界面委托给 LootPanel.open_as_shop()
#   - 任务系统集成（QuestManager）
#
# 父类：CharacterBody2D
# 挂载场景：res://src/npcs/YoungMan.tscn
#
# 关联任务：weapon_shop_trial, supply_shortage
#
# ============================================================
#  价格数据库（改价格直接改这里，对应 _setup_shop_items()）
# ============================================================
#  头盔：
#    helmet_1_basic             $100    (3)
#    helmet_2_standard          $300    (3)
#    helmet_3_highcut_black    $1000    (3)
#    helmet_3_highcut_green    $1000    (3)
#    helmet_4_fullface         $9999    (1)
#  防弹衣：
#    vest_1_soft                $500    (3)
#    vest_2_standard           $1200    (3)
#    vest_3_heavy              $3000    (3)
#    vest_4_fullarmor          $9999    (1)
#  武器：
#    ak_weapon                  $500    (3)
#    m4a1_weapon                $800    (3)
#    shotgun_weapon            $1200    (3)
#  弹药：
#    ak_ammo                     $50   (∞, 30发/组)
#    m4a1_ammo                   $80   (∞, 30发/组)
#    shotgun_ammo               $100   (∞, 20发/组)
#  投掷物：
#    frag_grenade                $80    (5)
#    smoke_grenade              $120    (5)
#    flashbang                  $150    (5)
#    molotov                    $100    (5)
#  药品：
#    bandage                    $100  (100)
#    painkiller                 $100  (100)
#    syringe                    $500   (30)
#    medkit                     $500   (50)
#    medical_box                $2000   (10)
#  杂物：
#    water_bottle                 $1 (1000)
# ============================================================
extends CharacterBody2D

enum DState { NONE, MAIN_MENU, DIALOG_SEQ, QUEST_DIALOG, SHOP }

var _state: int = DState.NONE
var _interact_cooldown: float = 0.0
var _player: Node2D = null
var _dialog_index: int = 0
var _dialogs_done: bool = false
var _dialog_box: Node = null
var _name_label: Label
var _shop_money: int = 114514
var _quest_ids: Array[String] = ["weapon_shop_trial", "supply_shortage", "clean_the_streets"]

@export var boss_name: String = "武器店老板"
@export var label_offset: Vector2 = Vector2(-50, -80)
var shop_items: Array[Dictionary] = []

var _dialog_lines: Array[Dictionary] = []  # 在 _ready 中用 boss_name 初始化
var _pending_quest_id: String = ""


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
	_dialog_lines = [
		{ "speaker": boss_name, "text": "想要什么装备我这里都有，只要你有足够的钱。", "is_player": false },
		{ "speaker": "神秘奇男子", "text": "是吗？那来一辆坦克。", "is_player": true },
		{ "speaker": boss_name, "text": "我们是正规商店。", "is_player": false },
		{ "speaker": "神秘奇男子", "text": "懂你意思。", "is_player": true },
	]


func _setup_shop_items() -> void:
	shop_items = [
		# ====== 头盔 ======
		{ "item": "res://resources/items/armor/helmets/helmet_1_basic.tres", "price": 100, "max_qty": 3 },
		{ "item": "res://resources/items/armor/helmets/helmet_2_standard.tres", "price": 300, "max_qty": 3 },
		{ "item": "res://resources/items/armor/helmets/helmet_3_highcut_black.tres", "price": 1000, "max_qty": 3 },
		{ "item": "res://resources/items/armor/helmets/helmet_3_highcut_green.tres", "price": 100, "max_qty": 3 },
		{ "item": "res://resources/items/armor/helmets/helmet_4_fullface.tres", "price": 9999, "max_qty": 1 },
		# ====== 防弹衣 ======
		{ "item": "res://resources/items/armor/vests/vest_1_soft.tres", "price": 500, "max_qty": 3 },
		{ "item": "res://resources/items/armor/vests/vest_2_standard.tres", "price": 1200, "max_qty": 3 },
		{ "item": "res://resources/items/armor/vests/vest_3_heavy.tres", "price": 3000, "max_qty": 3 },
		{ "item": "res://resources/items/armor/vests/vest_4_fullarmor.tres", "price": 9999, "max_qty": 1 },
		# ====== 武器 ======
		{ "item": "res://resources/items/ak_weapon.tres", "price": 500, "max_qty": 3 },
		{ "item": "res://resources/items/m4a1_weapon.tres", "price": 800, "max_qty": 3 },
		{ "item": "res://resources/items/shotgun_weapon.tres", "price": 1200, "max_qty": 3 },
		# ====== 弹药（每组30/20发） ======
		{ "item": "res://resources/items/ak_ammo.tres", "price": 50, "max_qty": 9999, "qty_per_purchase": 30 },
		{ "item": "res://resources/items/m4a1_ammo.tres", "price": 80, "max_qty": 9999, "qty_per_purchase": 30 },
		{ "item": "res://resources/items/shotgun_ammo.tres", "price": 100, "max_qty": 9999, "qty_per_purchase": 20 },
		# ====== 投掷物 ======
		{ "item": "res://resources/items/throwables/frag_grenade.tres", "price": 80, "max_qty": 5 },
		{ "item": "res://resources/items/throwables/smoke_grenade.tres", "price": 120, "max_qty": 5 },
		{ "item": "res://resources/items/throwables/flashbang.tres", "price": 150, "max_qty": 5 },
		{ "item": "res://resources/items/throwables/molotov.tres", "price": 100, "max_qty": 5 },
		# ====== 药品 ======
		{ "item": "res://resources/items/medicines/bandage.tres", "price": 100, "max_qty": 100 },
		{ "item": "res://resources/items/medicines/painkiller.tres", "price": 100, "max_qty": 100 },
		{ "item": "res://resources/items/medicines/syringe.tres", "price": 500, "max_qty": 30 },
		{ "item": "res://resources/items/medicines/medkit.tres", "price": 500, "max_qty": 50 },
		{ "item": "res://resources/items/medicines/medical_box.tres", "price": 2000, "max_qty": 10 },
		# ====== 杂物 ======
		{ "item": "res://resources/items/water_bottle.tres", "price": 1, "max_qty": 1000 },
	]


# ========== 靠近检测 ==========

func _process(delta: float) -> void:
	# 夜晚或劫案期间隐藏
	if TimeManager.is_night() or BankRaidController.raid_active:
		hide()
		return
	_interact_cooldown = max(0.0, _interact_cooldown - delta)
	if _state != DState.NONE:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player: return
	if global_position.distance_to(player.global_position) < 60:
		if _name_label: _name_label.show()
		if Input.is_action_just_pressed("interact") and _interact_cooldown <= 0.0 and not _is_dialog_active() and not _is_loot_open():
			_start_interact(player)
	else:
		if _name_label: _name_label.hide()


# ========== 交互入口 ==========

func _start_interact(player: Node2D) -> void:
	_player = player
	if _name_label: _name_label.show()
	_player.set_physics_process(false)
	set_physics_process(false)
	# 朝向对方
	var dir := (_player.global_position - global_position).normalized()
	var a := "down"
	if abs(dir.x) > abs(dir.y):
		a = "right" if dir.x > 0 else "left"
	else:
		a = "down" if dir.y > 0 else "up"
	if has_node("IdleSprite"): $IdleSprite.play(a)
	var ac = _player.get_node_or_null("AnimationController")
	if ac and ac.has_method("play_idle"): ac.play_idle()
	# 任务系统：NPC 对话进度
	if QuestManager:
		QuestManager.on_npc_talked(boss_name)
	_show_main_menu()


func _is_loot_open() -> bool:
	return get_tree().get_first_node_in_group("container_ui") != null or get_tree().get_first_node_in_group("inventory_ui") != null


func _is_dialog_active() -> bool:
	return _dialog_box != null and is_instance_valid(_dialog_box) and _dialog_box.visible

func _end_interact() -> void:
	_interact_cooldown = 0.5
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
	if _dialog_box.dialogue_advanced.is_connected(_on_dialogue_advanced):
		_dialog_box.dialogue_advanced.disconnect(_on_dialogue_advanced)
	if _dialog_box.option_selected.is_connected(_on_option_selected):
		_dialog_box.option_selected.disconnect(_on_option_selected)
	if _dialog_box.option_selected.is_connected(_on_quest_choice):
		_dialog_box.option_selected.disconnect(_on_quest_choice)


# ========== 主菜单 ==========

func _get_available_quest_id() -> String:
	for qid in _quest_ids:
		if QuestManager.is_quest_available(qid):
			return qid
	return ""


func _get_active_returnable_quest_id() -> String:
	for qid in _quest_ids:
		if QuestManager.is_quest_active(qid) and QuestManager.all_objectives_done(qid):
			return qid
	return ""

func _get_active_in_progress_quest_id() -> String:
	for qid in _quest_ids:
		if QuestManager.is_quest_active(qid) and not QuestManager.all_objectives_done(qid):
			return qid
	return ""


func _show_main_menu() -> void:
	_state = DState.MAIN_MENU
	var opts: Array = ["对话", "交易"]
	var available_qid := _get_available_quest_id()
	var returnable_qid := _get_active_returnable_quest_id()
	var active_qid := _get_active_in_progress_quest_id()
	if returnable_qid != "":
		opts.append("交任务")
	elif available_qid != "":
		opts.append("任务")
	elif active_qid != "":
		opts.append("查看任务")
	opts.append("没什么好说的了")
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.option_selected.connect(_on_option_selected)
	dlg.show_choices(boss_name, opts)


func _on_option_selected(index: int) -> void:
	if _state != DState.MAIN_MENU:
		return

	var available_qid := _get_available_quest_id()
	var returnable_qid := _get_active_returnable_quest_id()
	var active_qid := _get_active_in_progress_quest_id()

	# 对话
	if index == 0:
		if _dialogs_done:
			_show_one_liner("你到底买不买？")
		else:
			_start_dialog_seq()
	# 交易
	elif index == 1:
		_get_dialog().show_dialog(boss_name, "想买点什么？")
		await get_tree().create_timer(1.5).timeout
		_open_shop()
	# 任务/交任务/查看任务
	elif index == 2:
		if returnable_qid != "":
			_complete_quest(returnable_qid)
		elif available_qid != "":
			_show_quest_dialog(available_qid)
		elif active_qid != "":
			_show_one_liner("按 J 键打开任务日志查看进度。")
		else:
			_show_one_liner("欢迎下次再来。", true)
	# 再见
	elif index == 3:
		_show_one_liner("欢迎下次再来。", true)


# ========== 对话序列 ==========

func _start_dialog_seq() -> void:
	_state = DState.DIALOG_SEQ
	_dialog_index = 0
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.dialogue_advanced.connect(_on_dialogue_advanced)
	_show_current_line()


func _show_current_line() -> void:
	if _dialog_index < _dialog_lines.size():
		var line := _dialog_lines[_dialog_index]
		_get_dialog().show_dialog(line["speaker"], line["text"], line.get("is_player", false))
	else:
		_disconnect_dialog()
		_dialogs_done = true
		_show_main_menu()


func _on_dialogue_advanced() -> void:
	_dialog_index += 1
	_show_current_line()


# ========== 任务系统 ==========

func _show_quest_dialog(quest_id: String) -> void:
	_kill_dialog()
	_pending_quest_id = quest_id
	var defq: Dictionary = QuestManager.get_quest_def(quest_id)
	var lines: Array = defq.get("accept_dialogue", [])
	_state = DState.QUEST_DIALOG
	_dialog_index = 0
	var dlg := _get_dialog()
	_disconnect_dialog()

	if lines.is_empty():
		# 没有特殊对话，直接给任务
		_accept_quest(quest_id)
		return

	dlg.dialogue_advanced.connect(_on_quest_dialogue_advanced)
	_show_quest_line(lines)


func _show_quest_line(lines: Array) -> void:
	if _dialog_index < lines.size():
		var line: Dictionary = lines[_dialog_index]
		_get_dialog().show_dialog(line["speaker"], line["text"], line.get("is_player", false))
	else:
		_disconnect_dialog()
		_show_quest_choice()


func _on_quest_dialogue_advanced() -> void:
	_dialog_index += 1
	var defq: Dictionary = QuestManager.get_quest_def(_pending_quest_id)
	_show_quest_line(defq.get("accept_dialogue", []))


func _show_quest_choice() -> void:
	_state = DState.MAIN_MENU  # 借用主菜单状态
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.option_selected.connect(_on_quest_choice)
	dlg.show_choices(boss_name, ["接受", "拒绝"])


func _on_quest_choice(index: int) -> void:
	_disconnect_dialog()
	if index == 0:
		_accept_quest(_pending_quest_id)
	else:
		var dlg := _get_dialog()
		dlg.dialogue_advanced.connect(func():
			_disconnect_dialog()
			_show_main_menu()
		)
		dlg.show_dialog(boss_name, "行吧，改变主意了再来找我。")


func _accept_quest(quest_id: String) -> void:
	if not QuestManager.accept_quest(quest_id):
		_show_main_menu()
		return

	_kill_dialog()
	var defq: Dictionary = QuestManager.get_quest_def(quest_id)
	var quest_data := {
		"title": defq.get("title", ""),
		"description": defq.get("description", ""),
		"rewards_money": defq.get("rewards_money", 0),
		"rewards_items": defq.get("rewards_items", []),
			"xp_reward": defq.get("xp_reward", 0),
	}
	var popup := _make_quest_popup()
	popup.popup_closed.connect(func():
		popup.queue_free()
		_show_main_menu()
	)
	popup.show_accept(quest_data)


func _complete_quest(quest_id: String) -> void:
	_kill_dialog()
	_state = DState.SHOP  # guard against re-entry during completion flow
	var defq: Dictionary = QuestManager.get_quest_def(quest_id)
	var quest_data := {
		"title": defq.get("title", ""),
		"description": defq.get("description", ""),
		"rewards_money": defq.get("rewards_money", 0),
		"rewards_items": defq.get("rewards_items", []),
			"xp_reward": defq.get("xp_reward", 0),
	}

	# 先发奖励
	QuestManager.complete_quest(quest_id)

	# 显示完成对话
	var lines: Array = defq.get("complete_dialogue", [])
	if not lines.is_empty():
		var dlg := _get_dialog()
		_disconnect_dialog()
		var comp_line: Dictionary = lines[0]
		dlg.dialogue_advanced.connect(func():
			_disconnect_dialog()
			var popup := _make_quest_popup()
			popup.popup_closed.connect(func():
				popup.queue_free()
				_kill_dialog()
				_end_interact()
			)
			popup.show_complete(quest_data)
		)
		dlg.show_dialog(comp_line["speaker"], comp_line["text"], comp_line.get("is_player", false))
	else:
		var popup := _make_quest_popup()
		popup.popup_closed.connect(func():
			popup.queue_free()
			_kill_dialog()
			_end_interact()
		)
		popup.show_complete(quest_data)


func _make_quest_popup() -> Node:
	var popup_scn: GDScript = load("res://src/ui/QuestPopup.gd") as GDScript
	var popup: Node = popup_scn.new()
	get_tree().root.add_child(popup)
	return popup


# ========== 单句对话 ==========

func _show_one_liner(text: String, is_farewell: bool = false) -> void:
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.dialogue_advanced.connect(func():
		_disconnect_dialog()
		if is_farewell:
			_kill_dialog()
			_end_interact()
		else:
			_show_main_menu()
	)
	dlg.show_dialog(boss_name, text)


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
