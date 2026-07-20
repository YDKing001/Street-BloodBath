# HostessBoss.gd — 酒吧舞女郎（巡逻 + 对话 + 商店 + 任务）
#
# 父类：CharacterBody2D
# 关联任务：hostess_rumors
extends CharacterBody2D

# ====== 对话系统 ======
enum DState { NONE, MAIN_MENU, QUEST_DIALOG, SHOP }
var _dstate: int = DState.NONE
var _interact_cooldown: float = 0.0
var _player: Node2D = null
var _dialogs_done: bool = false
var _dialog_box: Node = null
var _shop_money: int = 500
var _quest_ids: Array[String] = ["hostess_rumors"]
var _pending_quest_id: String = ""

@export var boss_name: String = "酒吧舞女郎"
@export var label_offset: Vector2 = Vector2(-50, -80)
var shop_items: Array[Dictionary] = []

# ====== 巡逻系统 ======
enum PatrolState { IDLE, WALKING }
@export var move_speed: float = 60.0
@export var idle_time_min: float = 2.0
@export var idle_time_max: float = 6.0
@export var walk_time_min: float = 3.0
@export var walk_time_max: float = 8.0
@export var patrol_radius: float = 150.0

var _patrol_state: int = PatrolState.IDLE
var _patrol_timer: float = 0.0
var _walk_dir: Vector2 = Vector2.ZERO
var _origin_pos: Vector2
var _is_in_view: bool = false

# 避障
var _stuck_pos: Vector2 = Vector2.ZERO
var _stuck_frames: int = 0
var _blocked_cooldown: float = 0.0
var _is_pushing: bool = false
var _push_timer: float = 0.0
var _push_dir: Vector2 = Vector2.ZERO
const PUSH_TIME: float = 0.2
const SCAN_RANGE: float = 30.0
const SCAN_STEP: float = 15.0

var _name_label: Label


func _ready() -> void:
	add_to_group("interactable")
	add_to_group("npc")
	collision_layer = 4
	collision_mask = 1 | 2
	_origin_pos = global_position
	_stuck_pos = global_position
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
	_patrol_timer = randf_range(idle_time_min, idle_time_max)
	_setup_shop_items()


func _setup_shop_items() -> void:
	shop_items = [
		{ "item": "res://resources/items/water_bottle.tres", "price": 1, "max_qty": 3 },
	]


# ====== 任务状态查询 ======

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


# ====== 靠近检测 + 巡逻 ======

func _process(delta: float) -> void:
	# 夜晚或劫案期间隐藏
	if TimeManager.is_night() or BankRaidController.raid_active:
		hide()
		return
	_interact_cooldown = max(0.0, _interact_cooldown - delta)
	if _dstate != DState.NONE:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player: return
	if global_position.distance_to(player.global_position) < 60:
		if _name_label: _name_label.show()
		if Input.is_action_just_pressed("interact") and _interact_cooldown <= 0.0 and not _is_dialog_active() and not _is_loot_open():
			_start_interact(player)
	else:
		if _name_label: _name_label.hide()


func _physics_process(delta: float) -> void:
	# 对话中不巡逻
	if _dstate != DState.NONE:
		return

	# 推离
	if _is_pushing:
		_push_timer -= delta
		if _push_timer <= 0.0:
			_is_pushing = false
		else:
			velocity = _push_dir * move_speed * 1.5
			move_and_slide()
			return

	# 视野裁剪
	var cam = get_viewport().get_camera_2d()
	_is_in_view = true
	if cam:
		var vs := get_viewport().get_visible_rect().size
		var vr := Rect2(cam.global_position - vs * 0.5, vs)
		vr = vr.grow(200)
		_is_in_view = vr.has_point(global_position)
	if not _is_in_view:
		return

	_patrol_timer -= delta
	match _patrol_state:
		PatrolState.IDLE:
			velocity = Vector2.ZERO
			if _patrol_timer <= 0:
				_switch_to_walk()
		PatrolState.WALKING:
			velocity = _walk_dir * move_speed
			var dist := global_position.distance_to(_origin_pos)
			if dist > patrol_radius and _blocked_cooldown <= 0.0:
				_walk_dir = (_origin_pos - global_position).normalized()
			if _patrol_timer <= 0:
				_switch_to_idle()

	move_and_slide()
	# 相互避让
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var other := col.get_collider()
		if not other or not (other.is_in_group("civilians") or other.is_in_group("enemies") or other.is_in_group("player")):
			continue
		var my_dir := _walk_dir if _walk_dir.length() > 0.1 else Vector2.RIGHT
		var my_side := Vector2(-my_dir.y, my_dir.x) * (1.0 if randf() > 0.5 else -1.0)
		global_position += my_side * randf_range(15.0, 25.0)

	# 卡墙检测
	_blocked_cooldown -= delta
	if _patrol_state == PatrolState.WALKING and not _is_pushing:
		var moved := global_position.distance_to(_stuck_pos)
		if moved < 2.0 or get_last_slide_collision():
			_stuck_frames += 1
			if _stuck_frames >= 2 and _blocked_cooldown <= 0.0:
				_handle_blocked()
		else:
			_stuck_frames = 0
		_stuck_pos = global_position

	_update_patrol_anim()


# ====== 巡逻辅助 ======

func _switch_to_walk() -> void:
	_patrol_state = PatrolState.WALKING
	_patrol_timer = randf_range(walk_time_min, walk_time_max)
	var angles = [0, PI/2.0, PI, PI*3.0/2.0, PI/4.0, PI*3.0/4.0, PI*5.0/4.0, PI*7.0/4.0]
	_walk_dir = Vector2.RIGHT.rotated(angles[randi() % angles.size()])
	if has_node("IdleSprite"): $IdleSprite.visible = false
	if has_node("WalkSprite"): $WalkSprite.visible = true


func _switch_to_idle() -> void:
	_patrol_state = PatrolState.IDLE
	_patrol_timer = randf_range(idle_time_min, idle_time_max)
	velocity = Vector2.ZERO
	if has_node("IdleSprite"): $IdleSprite.visible = true
	if has_node("WalkSprite"): $WalkSprite.visible = false


func _update_patrol_anim() -> void:
	var a := "down"
	if velocity.length() > 5:
		var angle := velocity.angle()
		if angle > -PI/4.0 and angle <= PI/4.0: a = "right"
		elif angle > PI/4.0 and angle <= PI*3.0/4.0: a = "down"
		elif angle > PI*3.0/4.0 or angle <= -PI*3.0/4.0: a = "left"
		else: a = "up"
	var sprite: AnimatedSprite2D = $IdleSprite if _patrol_state == PatrolState.IDLE else $WalkSprite
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(a):
		sprite.play(a)


func _try_move_dir(test_dir: Vector2, dist: float) -> bool:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + test_dir * dist, collision_mask)
	query.exclude = [self]
	return space.intersect_ray(query).is_empty()


func _handle_blocked() -> void:
	if _blocked_cooldown > 0.0: return
	_stuck_frames = 0
	_stuck_pos = global_position
	var cur_dir := _walk_dir if _walk_dir.length() > 0.1 else Vector2.RIGHT
	var left_dir := Vector2(-cur_dir.y, cur_dir.x)
	var right_dir := Vector2(cur_dir.y, -cur_dir.x)
	if _try_move_dir(left_dir, 30.0):
		_walk_dir = left_dir; _blocked_cooldown = 0.5; _stuck_pos = global_position
		return
	if _try_move_dir(right_dir, 30.0):
		_walk_dir = right_dir; _blocked_cooldown = 0.5; _stuck_pos = global_position
		return
	_trigger_push()
	_blocked_cooldown = 0.5
	_stuck_pos = global_position


func _trigger_push() -> void:
	var space := get_world_2d().direct_space_state
	var blocked_sum := Vector2.ZERO
	var blocked_count := 0
	for deg in range(0, 360, int(SCAN_STEP)):
		var rad := deg_to_rad(float(deg))
		var scan_dir := Vector2.RIGHT.rotated(rad)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + scan_dir * SCAN_RANGE, 1)
		query.exclude = [self]
		if not space.intersect_ray(query).is_empty():
			blocked_sum += scan_dir; blocked_count += 1
	if blocked_count > 0:
		_push_dir = -blocked_sum.normalized()
		_push_dir += Vector2(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2))
		_push_dir = _push_dir.normalized()
	else:
		_push_dir = -velocity.normalized() if velocity.length() > 0 else Vector2.UP
	_push_timer = PUSH_TIME
	_is_pushing = true


# ====== 对话系统 ======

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
	if has_node("IdleSprite"):
		$IdleSprite.visible = true
		$IdleSprite.play(a)
	if has_node("WalkSprite"):
		$WalkSprite.visible = false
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
	_dstate = DState.NONE
	_player = null


func _new_dialog() -> Node:
	if _dialog_box and is_instance_valid(_dialog_box):
		_dialog_box.hide_all()
		_dialog_box.queue_free()
	_dialog_box = null
	var scn := load("res://src/ui/DialogBox.tscn") as PackedScene
	_dialog_box = scn.instantiate()
	get_tree().root.add_child(_dialog_box)
	return _dialog_box


func _kill_dialog() -> void:
	if _dialog_box and is_instance_valid(_dialog_box):
		_dialog_box.hide_all()
		_dialog_box.queue_free()
	_dialog_box = null


func _show_main_menu() -> void:
	_dstate = DState.MAIN_MENU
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
	var dlg := _new_dialog()
	dlg.option_selected.connect(_on_option_selected)
	dlg.show_choices(boss_name, opts)


func _on_option_selected(index: int) -> void:
	if _dstate != DState.MAIN_MENU:
		return

	var available_qid := _get_available_quest_id()
	var returnable_qid := _get_active_returnable_quest_id()
	var active_qid := _get_active_in_progress_quest_id()

	if index == 0:
		if _dialogs_done:
			_show_then_menu("改变主意了？")
		else:
			_dialogs_done = true
			var dlg := _new_dialog()
			dlg.dialogue_advanced.connect(func():
				var d2 := _new_dialog()
				d2.dialogue_advanced.connect(func():
					_show_main_menu()
				)
				d2.show_dialog("神秘奇男子", "我不吃牛肉。", true)
			)
			dlg.show_dialog(boss_name, "帅哥，来玩吗？")
	elif index == 1:
		var dlg := _new_dialog()
		dlg.show_dialog(boss_name, "想要什么？")
		await get_tree().create_timer(1.0).timeout
		_open_shop()
	elif index == 2:
		if returnable_qid != "":
			_complete_quest(returnable_qid)
		elif available_qid != "":
			_show_quest_dialog(available_qid)
		elif active_qid != "":
			_show_then_menu("按 J 键打开任务日志查看进度。")
		else:
			_show_then_farewell("我在这里等你。")
	elif index == 3:
		_show_then_farewell("我在这里等你。")


func _show_then_menu(text: String) -> void:
	var dlg := _new_dialog()
	dlg.dialogue_advanced.connect(func(): _show_main_menu())
	dlg.show_dialog(boss_name, text)


func _show_then_farewell(text: String) -> void:
	var dlg := _new_dialog()
	dlg.dialogue_advanced.connect(func():
		_kill_dialog()
		_end_interact()
	)
	dlg.show_dialog(boss_name, text)


# ========== 任务系统 ==========

func _show_quest_dialog(quest_id: String) -> void:
	_pending_quest_id = quest_id
	var defq: Dictionary = QuestManager.get_quest_def(quest_id)
	var lines: Array = defq.get("accept_dialogue", [])
	_dstate = DState.QUEST_DIALOG
	_dialog_index = 0
	_kill_dialog()

	if lines.is_empty():
		_accept_quest(quest_id)
		return

	var dlg := _new_dialog()
	dlg.dialogue_advanced.connect(_on_quest_line_advance)
	_show_single_quest_line(lines)


func _on_quest_line_advance() -> void:
	_dialog_index += 1
	var defq: Dictionary = QuestManager.get_quest_def(_pending_quest_id)
	_show_single_quest_line(defq.get("accept_dialogue", []))


func _show_single_quest_line(lines: Array) -> void:
	if _dialog_index < lines.size():
		var line: Dictionary = lines[_dialog_index]
		var dlg := _new_dialog()
		dlg.dialogue_advanced.connect(_on_quest_line_advance)
		dlg.show_dialog(line["speaker"], line["text"], line.get("is_player", false))
	else:
		_kill_dialog()
		_show_quest_accept_choice()

var _dialog_index: int = 0


func _show_quest_accept_choice() -> void:
	var dlg := _new_dialog()
	dlg.option_selected.connect(_on_quest_choice)
	dlg.show_choices(boss_name, ["接受", "拒绝"])


func _on_quest_choice(index: int) -> void:
	_kill_dialog()
	if index == 0:
		_accept_quest(_pending_quest_id)
	else:
		var dlg := _new_dialog()
		dlg.dialogue_advanced.connect(func():
			_kill_dialog()
			_show_main_menu()
		)
		dlg.show_dialog(boss_name, "好吧，不提这事了。")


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
	_dstate = DState.SHOP  # guard against re-entry during completion flow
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
		var dlg := _new_dialog()
		var comp_line: Dictionary = lines[0]
		dlg.dialogue_advanced.connect(func():
			_kill_dialog()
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


func _open_shop() -> void:
	_dstate = DState.SHOP
	_kill_dialog()
	var shop_ui_scene := load("res://src/ui/LootPanel.tscn") as PackedScene
	var shop_ui := shop_ui_scene.instantiate()
	get_tree().root.add_child(shop_ui)
	shop_ui.open_as_shop(shop_items, _player, _shop_money, boss_name)
	shop_ui.shop_closed.connect(func():
		_show_main_menu()
	)
