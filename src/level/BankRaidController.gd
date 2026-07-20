# BankRaidController.gd — 银行劫案时间线
class_name BankRaidController
extends Node

static var raid_active: bool = false
static var raid_survived: bool = false  # 玩家活过了劫案
static var raid_target: Vector2 = Vector2(4100, 740)

var _spawned: int = 0
var _killed: int = 0
var _raid_complete: bool = false

var _stage_9: bool = false
var _stage_10: bool = false
var _stage_raid_over: bool = false


func _ready() -> void:
	add_to_group("bank_raid_controller")
	set_process(true)


func _process(_delta: float) -> void:
	if not TimeManager: return

	var d: int = TimeManager.day
	var m: int = TimeManager.game_minute

	if not _stage_9 and d >= 8 and m >= 540:
		_stage_9 = true
		_enable_all_spawners()

	if not _stage_10 and d >= 8 and m >= 600:
		_stage_10 = true
		_trigger_raid()

	# 所有非警察敌人死光 = 任务完成
	if not _raid_complete and _stage_9:
		var has_enemy := false
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
				continue
			if enemy.get("is_dying"):
				continue
			if enemy.get("faction") == "faction_police":
				continue
			has_enemy = true
			break
		if not has_enemy:
			_raid_complete = true
			_on_raid_complete()


func _enable_all_spawners() -> void:
	for node in get_tree().get_nodes_in_group("enemy_spawners"):
		node.set("enabled", true)


func _trigger_raid() -> void:
	raid_active = true
	# 劫案开始：清除所有敌人对玩家的仇恨，让他们专注阵营互殴
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion():
			enemy.set("player_attacked_me", false)
			enemy.set("target", null)
			if enemy.has_method("_switch_state"):
				enemy._switch_state(0)  # PATROL


func _on_raid_complete() -> void:
	raid_survived = true
	for node in get_tree().get_nodes_in_group("enemy_spawners"):
		node.queue_free()
	var p := get_tree().get_first_node_in_group("player")
	if p and not p.is_dead:
		if QuestManager:
			QuestManager.on_survived_raid()
	_show_raid_complete_banner()
	print("[BankRaid] 劫案结束！ spawned=", _spawned, " killed=", _killed)


func _show_raid_complete_banner() -> void:
	var banner := CanvasLayer.new()
	banner.layer = 300
	get_tree().root.add_child(banner)

	var vs := DisplayServer.window_get_size()
	var bg := ColorRect.new()
	bg.size = vs
	bg.color = Color(0, 0, 0, 0.5)
	banner.add_child(bg)

	var label := Label.new()
	label.text = "银行劫案结束"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.anchor_right = 1.0
	label.anchor_bottom = 1.0
	label.add_theme_font_size_override("font_size", 64)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.1, 1))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	banner.add_child(label)

	# 淡入
	label.modulate.a = 0.0
	var tw := banner.create_tween()
	tw.tween_property(label, "modulate:a", 1.0, 0.3)
	# 停留
	tw.tween_interval(2.0)
	# 淡出
	tw.tween_property(label, "modulate:a", 0.0, 0.5)
	# 清理
	tw.tween_callback(banner.queue_free)


# 出生点每生成一个敌人就调用
static func notify_spawned(faction: String) -> void:
	if faction == "faction_police": return  # 特警不参与统计
	var ctrl := _find()
	if not ctrl: return
	ctrl._spawned += 1


# 任意帮派/雇佣兵死亡就调用（谁杀的都算）
static func notify_raid_enemy_killed(faction: String) -> void:
	if faction == "faction_police": return  # 特警不参与统计
	var ctrl := _find()
	if not ctrl: return
	if not ctrl._stage_9: return  # 劫案未开始，不计数
	ctrl._killed += 1


static func _find() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if not tree: return null
	var nodes := tree.get_nodes_in_group("bank_raid_controller")
	if nodes.is_empty(): return null
	return nodes[0]