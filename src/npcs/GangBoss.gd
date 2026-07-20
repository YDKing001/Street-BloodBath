# GangBoss.gd — 黑老大剧情+商店+任务系统
#
# 职责：
#   - 靠近检测（距离<60 + E键）
#   - 首次对话触发任务（接受得$10000，拒绝无事）
#   - 任务完成/拒绝后变为纯商店
#   - 任务系统集成（QuestManager）
#
# 父类：CharacterBody2D
# 挂载场景：res://src/npcs/GangLeader.tscn
#
# 关联任务：gang_boss_initiation, strong_arm_tactics
extends CharacterBody2D

enum DState { NONE, MAIN_MENU, DIALOG_SEQ, QUEST_CHOICE, QUEST_DIALOG, SHOP }

var _state: int = DState.NONE
var _interact_cooldown: float = 0.0
var _player: Node2D = null
var _dialog_index: int = 0
var _quest_done: bool = false
var _dialog_box: Node = null
var _name_label: Label
var _shop_money: int = 100000
var _quest_ids: Array[String] = ["gang_boss_initiation", "strong_arm_tactics"]
var _pending_quest_id: String = ""

@export var boss_name: String = "黑老大"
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
		{ "item": "res://resources/items/ak_weapon.tres", "price": 500, "max_qty": 9999 },
		{ "item": "res://resources/items/ak_ammo.tres", "price": 50, "max_qty": 9999, "qty_per_purchase": 30 },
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
	var dir := (_player.global_position - global_position).normalized()
	var a := "down"
	if abs(dir.x) > abs(dir.y):
		a = "right" if dir.x > 0 else "left"
	else:
		a = "down" if dir.y > 0 else "up"
	if has_node("IdleSprite"): $IdleSprite.play(a)
	var ac = _player.get_node_or_null("AnimationController")
	if ac and ac.has_method("play_idle"): ac.play_idle()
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
	if _dialog_box.dialogue_advanced.is_connected(_on_quest_advanced):
		_dialog_box.dialogue_advanced.disconnect(_on_quest_advanced)
	if _dialog_box.option_selected.is_connected(_on_option_selected):
		_dialog_box.option_selected.disconnect(_on_option_selected)
	if _dialog_box.option_selected.is_connected(_on_quest_selected):
		_dialog_box.option_selected.disconnect(_on_quest_selected)
	if _dialog_box.option_selected.is_connected(_on_quest_choice):
		_dialog_box.option_selected.disconnect(_on_quest_choice)


# ========== 任务状态查询 ==========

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


# ========== 主菜单 ==========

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

	if index == 0:
		if _quest_done:
			_show_one_liner("别来烦我。")
		else:
			_start_quest_dialog()
	elif index == 1:
		_get_dialog().show_dialog(boss_name, "想买什么？")
		await get_tree().create_timer(1.2).timeout
		_open_shop()
	elif index == 2:
		if returnable_qid != "":
			_complete_quest(returnable_qid)
		elif available_qid != "":
			_show_quest_dialog(available_qid)
		elif active_qid != "":
			_show_one_liner("按 J 键打开任务日志查看进度。")
		else:
			_show_one_liner("哼。", true)
	elif index == 3:
		_show_one_liner("哼。", true)


# ========== 任务对话 ==========

func _start_quest_dialog() -> void:
	_state = DState.DIALOG_SEQ
	_dialog_index = 0
	var dlg := _get_dialog()
	_disconnect_dialog()
	dlg.dialogue_advanced.connect(_on_quest_advanced)
	_show_quest_line()


func _show_quest_line() -> void:
	var lines := [
		{ "speaker": boss_name, "text": "我就知道你会来。", "is_player": false },
		{ "speaker": boss_name, "text": "和我合作，到时候五五分成，如何？", "is_player": false },
		{ "speaker": "神秘奇男子", "text": "我再考虑考虑。", "is_player": true },
		{ "speaker": boss_name, "text": "你没时间考虑了！", "is_player": false },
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
		# 接受 → 给钱
		dlg.dialogue_advanced.connect(func():
			_disconnect_dialog()
			_show_main_menu()
		)
		dlg.show_dialog(boss_name, "算你识相。这钱拿去买点好装备，别死在路边了。")
		_player.add_money(10000)
		if AudioManager.has_method("play_ui"):
			AudioManager.play_ui("dollor_earn")
	else:
		dlg.dialogue_advanced.connect(func():
			_disconnect_dialog()
			_show_main_menu()
		)
		dlg.show_dialog(boss_name, "滚吧，要你也无用。")


# ========== 任务系统（QuestManager集成） ==========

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
		_accept_quest(quest_id)
		return

	dlg.dialogue_advanced.connect(_on_quest_dialogue_advanced)
	_show_quest_dialogue_line(lines)


func _show_quest_dialogue_line(lines: Array) -> void:
	if _dialog_index < lines.size():
		var line: Dictionary = lines[_dialog_index]
		_get_dialog().show_dialog(line["speaker"], line["text"], line.get("is_player", false))
	else:
		_disconnect_dialog()
		_show_quest_accept_choice()


func _on_quest_dialogue_advanced() -> void:
	_dialog_index += 1
	var defq: Dictionary = QuestManager.get_quest_def(_pending_quest_id)
	_show_quest_dialogue_line(defq.get("accept_dialogue", []))


func _show_quest_accept_choice() -> void:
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
		dlg.show_dialog(boss_name, "没胆量的废物。")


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

	QuestManager.complete_quest(quest_id)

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
