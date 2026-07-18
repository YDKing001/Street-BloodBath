# BankRaidController.gd — 银行劫案时间线
#
# 8:00 初始 | 9:00 开启出生点 | 10:00 三方阵营敌对
# 挂在 street_bc 场景根节点下
class_name BankRaidController
extends Node

static var raid_active: bool = false
static var raid_target: Vector2 = Vector2(4100, 740)

var _stage_9: bool = false
var _stage_10: bool = false
var _stage_raid_over: bool = false


func _ready() -> void:
	set_process(true)


func _process(_delta: float) -> void:
	if not TimeManager: return

	var d: int = TimeManager.day
	var m: int = TimeManager.game_minute

	# 第8天 9:00 — 开启所有出生点
	if not _stage_9 and d >= 8 and m >= 540:
		_stage_9 = true
		_enable_all_spawners()

	# 第8天 10:00 — 阵营敌对
	if not _stage_10 and d >= 8 and m >= 600:
		_stage_10 = true
		_trigger_raid()

	# 第9天 0:00 — 劫案结束，存活判定
	if not _stage_raid_over and d >= 9:
		_stage_raid_over = true
		var p := get_tree().get_first_node_in_group("player")
		if p and not p.is_dead:
			if QuestManager:
				QuestManager.on_survived_raid()


func _enable_all_spawners() -> void:
	for node in get_tree().get_nodes_in_group("enemy_spawners"):
		node.set("enabled", true)


func _trigger_raid() -> void:
	raid_active = true
