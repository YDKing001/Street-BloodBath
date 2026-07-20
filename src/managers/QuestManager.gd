# ============================================================
# QuestManager.gd — 任务系统 Autoload
#
# 职责：
#   - 定义所有任务数据（内置数据库）
#   - 跟踪任务状态（available/active/completed）
#   - 接受/完成/放弃任务
#   - 接收外部系统的目标进度更新（击杀/收集/对话/到达）
#   - 发射信号通知 UI 刷新
#
# 不负责：
#   - 任务 UI 渲染 → QuestTrackerUI.gd / QuestPopup.gd
#   - NPC 对话内容 → 各 Boss 脚本
#
# 信号：
#   quest_accepted(quest_id)    — 任务被接受
#   quest_completed(quest_id)   — 任务完成
#   objective_updated(quest_id) — 目标进度更新
# ============================================================
extends Node

# ====== 信号 ======
signal quest_accepted(quest_id: String)
signal quest_completed(quest_id: String)
signal objective_updated(quest_id: String)

# ====== 任务状态 ======
# active_quests: { quest_id: { objectives: [...] } }
var active_quests: Dictionary = {}
var completed_quests: Array[String] = []
var _talked_npcs: Array[String] = []

# ====== 任务数据库 ======
# 所有任务定义存在 _quest_db 中
# 格式：{ quest_id: { title, description, giver, rewards_money, rewards_items, prerequisites,
#                    objectives: [{type, target, count, current, description}],
#                    accept_dialogue: [{speaker, text, is_player}],
#                    complete_dialogue: [{speaker, text, is_player}] } }
var _quest_db: Dictionary = {}

# ====== NPC 名字映射（改名只改这里） ======
const NPC := {
	"weapon": "武器店老板 迪克·比格",
	"gang": "帮派头领 戴维·大",
	"mercenary": "雇佣兵成员",
	"hostess": "酒吧舞女郎",
}

var _player: Node2D


func _ready() -> void:
	_build_quest_db()
	call_deferred("_find_player")


func _find_player() -> void:
	var tree := get_tree()
	if tree:
		_player = tree.get_first_node_in_group("player")


func get_player() -> Node2D:
	if not _player or not is_instance_valid(_player):
		_find_player()
	return _player


# ============================================================
#  任务数据库构建
# ============================================================

func _build_quest_db() -> void:
	_quest_db = {
		# ========== 任务1：武器店的考验 ==========
		"weapon_shop_trial": {
			"title": "武器店的考验",
			"description": "武器店老板想看看你的实力，去干掉几个帮派分子再来。",
			"giver": "武器店老板 迪克·比格",
			"prerequisites": [],
			"rewards_money": 500,
			"xp_reward": 380,
			"rewards_items": [
				{"path": "res://resources/items/ak_ammo.tres", "qty": 2}
			],
			"objectives": [
				{"type": "kill", "target": "faction_gang", "count": 5, "current": 0,
				 "description": "击杀帮派成员 %d/%d"}
			],
			"accept_dialogue": [
				{"speaker": "武器店老板 迪克·比格", "text": "想证明自己？去街上干掉5个帮派分子，回来我送你点好东西。", "is_player": false},
				{"speaker": "武器店老板 迪克·比格", "text": "别死在外面了，我还指望你照顾生意呢。", "is_player": false}
			],
			"complete_dialogue": [
				{"speaker": "武器店老板 迪克·比格", "text": "不错嘛！这是给你的奖励。以后有什么好货我会留给你。", "is_player": false}
			]
		},
		# ========== 任务2：黑老大的投名状 ==========
		"gang_boss_initiation": {
			"title": "黑老大的投名状",
			"description": "黑老大想拉你入伙，干掉3个警察来证明你的诚意。",
			"giver": "帮派头领 戴维·大",
			"prerequisites": [],
			"rewards_money": 10000,
			"xp_reward": 540,
			"rewards_items": [],
			"objectives": [
				{"type": "kill", "target": "faction_police", "count": 3, "current": 0,
				 "description": "击杀警察 %d/%d"}
			],
			"accept_dialogue": [
				{"speaker": "帮派头领 戴维·大", "text": "算你识相。去干掉3个条子，让我看看你的本事。", "is_player": false},
				{"speaker": "帮派头领 戴维·大", "text": "完事了回来找我，钱少不了你的。", "is_player": false}
			],
			"complete_dialogue": [
				{"speaker": "帮派头领 戴维·大", "text": "哈哈哈！有种！这钱拿去买点好装备，以后跟着我混。", "is_player": false}
			]
		},
		# ========== 任务3：雇佣兵的情报 ==========
		"mercenary_intel": {
			"title": "雇佣兵的情报",
			"description": "雇佣兵需要物资补给——收集3个绷带和3个止痛药。",
			"giver": "雇佣兵成员",
			"prerequisites": [],
			"rewards_money": 3000,
			"xp_reward": 680,
			"rewards_items": [
				{"path": "res://resources/items/throwables/frag_grenade.tres", "qty": 2}
			],
			"objectives": [
				{"type": "collect", "item_path": "res://resources/items/medicines/bandage.tres", "count": 3, "current": 0,
				 "description": "收集绷带 %d/%d"},
				{"type": "collect", "item_path": "res://resources/items/medicines/painkiller.tres", "count": 3, "current": 0,
				 "description": "收集止痛药 %d/%d"}
			],
			"accept_dialogue": [
				{"speaker": "雇佣兵成员", "text": "我们急需医疗物资。搞到3个绷带和3个止痛药，报酬丰厚。", "is_player": false}
			],
			"complete_dialogue": [
				{"speaker": "雇佣兵成员", "text": "很好，这些够我们用一阵子了。拿着，几颗手雷，关键时候能保命。", "is_player": false}
			]
		},
		# ========== 任务4：酒吧传闻 ==========
		"hostess_rumors": {
			"title": "酒吧传闻",
			"description": "舞女郎听到了一些消息，但需要你帮她打听更多——去和武器店老板、黑老大分别聊聊。",
			"giver": "酒吧舞女郎",
			"prerequisites": [],
			"rewards_money": 500,
			"xp_reward": 540,
			"rewards_items": [],
			"objectives": [
				{"type": "talk_to", "npc": "武器店老板 迪克·比格", "current": 0, "count": 1,
				 "description": "与武器店老板交谈 %d/%d"},
				{"type": "talk_to", "npc": "帮派头领 戴维·大", "current": 0, "count": 1,
				 "description": "与黑老大交谈 %d/%d"}
			],
			"accept_dialogue": [
				{"speaker": "酒吧舞女郎", "text": "最近街上不太平，你去帮我打听打听消息。", "is_player": false},
				{"speaker": "酒吧舞女郎", "text": "去问问武器店老板和黑老大，回来告诉我他们说了什么。", "is_player": false}
			],
			"complete_dialogue": [
				{"speaker": "酒吧舞女郎", "text": "谢谢你。这些消息很有用……看来暴风雨快来了。", "is_player": false}
			]
		},
		# ========== 任务5：清理街头 ==========
		"clean_the_streets": {
			"title": "清理街头",
			"description": "街上到处都是麻烦——干掉10个敌人，不分阵营。",
			"giver": "武器店老板 迪克·比格",
			"prerequisites": ["weapon_shop_trial_done"],
			"rewards_money": 50000,
			"xp_reward": 20000,
			"rewards_items": [
				{"path": "res://resources/items/medicines/medical_box.tres", "qty": 1}
			],
			"objectives": [
				{"type": "kill", "target": "any", "count": 10, "current": 0,
				 "description": "击杀任意敌人 %d/%d"}
			],
			"accept_dialogue": [],
			"complete_dialogue": []
		},
		# ========== 任务6：补给不足 ==========
		"supply_shortage": {
			"title": "补给不足",
			"description": "武器店老板弹药短缺，帮他收集4份任意弹药。",
			"giver": "武器店老板 迪克·比格",
			"prerequisites": ["weapon_shop_trial_done"],
			"rewards_money": 800,
			"xp_reward": 350,
			"rewards_items": [
				{"path": "res://resources/items/ak_ammo.tres", "qty": 3}
			],
			"objectives": [
				{"type": "collect_ammo", "count": 4, "current": 0,
				 "description": "收集任意弹药 %d/%d"}
			],
			"accept_dialogue": [
				{"speaker": "武器店老板 迪克·比格", "text": "最近货进不来，帮我收集4份弹药，什么口径都行。", "is_player": false}
			],
			"complete_dialogue": [
				{"speaker": "武器店老板 迪克·比格", "text": "帮大忙了！这些弹药够我撑一阵子。", "is_player": false}
			]
		},
		# ========== 任务7：强硬手段 ==========
		"strong_arm_tactics": {
			"title": "强硬手段",
			"description": "黑老大要你去警告雇佣兵——干掉5个雇佣兵。",
			"giver": "帮派头领 戴维·大",
			"prerequisites": ["gang_boss_initiation_done"],
			"rewards_money": 5000,
			"xp_reward": 600,
			"rewards_items": [
				{"path": "res://resources/items/armor/vests/vest_3_heavy.tres", "qty": 1}
			],
			"objectives": [
				{"type": "kill", "target": "faction_mercenary", "count": 5, "current": 0,
				 "description": "击杀雇佣兵 %d/%d"}
			],
			"accept_dialogue": [
				{"speaker": "帮派头领 戴维·大", "text": "那群雇佣兵太嚣张了，去给他们点教训。宰5个回来，重重有赏。", "is_player": false}
			],
			"complete_dialogue": [
				{"speaker": "帮派头领 戴维·大", "text": "干得漂亮！这件防弹衣是我私藏的，穿上它没人能动你。", "is_player": false}
			]
		},
		# ========== 任务8：生存法则 ==========
		"survival_instinct": {
			"title": "生存法则",
			"description": "三大阵营第五天早上将在银行交火——消灭所有敌人，活下来就是赢家。任务自动完成。",
			"auto_complete": true,
			"giver": "神秘奇男子",
			"prerequisites": ["mercenary_intel_done"],
			"rewards_money": 50000,
			"xp_reward": 80000,
			"rewards_items": [
				{"path": "res://resources/items/medicines/medical_box.tres", "qty": 2}
			],
			"objectives": [
				{"type": "survive_raid", "count": 1, "current": 0,
				 "description": "活过银行劫案 %d/%d"}
			],
			"accept_dialogue": [
				{"speaker": "雇佣兵成员", "text": "第5天上午10点，银行。不管发生什么，活着出来。", "is_player": false}
			],
			"complete_dialogue": [
				{"speaker": "雇佣兵成员", "text": "你居然活下来了……看来我没看错人。这是你的报酬。", "is_player": false}
			]
		},
	}


# ============================================================
#  公共 API
# ============================================================

func get_quest_def(quest_id: String) -> Dictionary:
	return _quest_db.get(quest_id, {})


func get_available_quests() -> Array[String]:
	"""返回所有可接受的任务 ID 列表"""
	var result: Array[String] = []
	for qid in _quest_db:
		if qid in completed_quests:
			continue
		if qid in active_quests:
			continue
		var defq: Dictionary = _quest_db[qid]
		var prereqs: Array = defq.get("prerequisites", [])
		var ok := true
		for p in prereqs:
			var base: String = p.replace("_done", "") if p.ends_with("_done") else p
			if not (base in completed_quests):
				ok = false
				break
		if ok:
			result.append(qid)
	return result


func is_quest_available(quest_id: String) -> bool:
	if quest_id in completed_quests:
		return false
	if quest_id in active_quests:
		return false
	var defq: Dictionary = _quest_db.get(quest_id, {})
	for p in defq.get("prerequisites", []):
		# p 格式为 "quest_id_done"，需去掉 _done 后缀比对 completed_quests
		var base_qid: String = p.replace("_done", "") if p.ends_with("_done") else p
		print("[QuestManager] prereq fail: ", quest_id, " needs ", base_qid, " but completed=", completed_quests)
		if not (base_qid in completed_quests):
			return false
	return true


func is_quest_active(quest_id: String) -> bool:
	return quest_id in active_quests


func is_quest_completed(quest_id: String) -> bool:
	return quest_id in completed_quests


func get_active_quest() -> Dictionary:
	"""返回第一个活跃任务（向后兼容）"""
	return _build_quest_summary(active_quests.keys()[0]) if not active_quests.is_empty() else {}


func get_all_active_quests() -> Array[Dictionary]:
	"""返回所有活跃任务列表（QuestTrackerUI / QuestPanel 用）"""
	var result: Array[Dictionary] = []
	for qid in active_quests:
		var summary: Dictionary = _build_quest_summary(qid)
		if not summary.is_empty():
			result.append(summary)
	return result


func _build_quest_summary(qid: String) -> Dictionary:
	var data: Dictionary = active_quests.get(qid, {})
	var defq: Dictionary = _quest_db.get(qid, {})
	if defq.is_empty():
		return {}
	return {
		"quest_id": qid,
		"title": defq.get("title", ""),
		"description": defq.get("description", ""),
		"giver": defq.get("giver", ""),
		"objectives": data.get("objectives", []),
		"rewards_money": defq.get("rewards_money", 0),
		"xp_reward": defq.get("xp_reward", 0),
		"rewards_items": defq.get("rewards_items", []),
	}


# ============================================================
#  任务操作：接受 / 完成 / 放弃
# ============================================================

func accept_quest(quest_id: String) -> bool:
	if not is_quest_available(quest_id):
		return false

	var defq: Dictionary = _quest_db[quest_id]
	var objectives: Array = []
	for obj in defq.get("objectives", []):
		var copy: Dictionary = obj.duplicate(true)
		copy["current"] = 0
		# 预检：talk_to 类型，如果该 NPC 已经对话过则直接完成
		if obj.get("type") == "talk_to":
			var npc: String = obj.get("npc", "")
			if npc != "" and npc in _talked_npcs:
				copy["current"] = obj.get("count", 1)
				print("[QuestManager] pre-check: talk_to '", npc, "' already done for quest ", quest_id)
		objectives.append(copy)

	active_quests[quest_id] = {"objectives": objectives}
	GameState.set_flag(quest_id + "_accepted", true)
	quest_accepted.emit(quest_id)
	print("[QuestManager] 接受任务: ", defq.get("title", quest_id))
	# 自动完成：如果前置条件已满足（如银行劫案已活过才接任务）
	if defq.get("auto_complete", false):
		_auto_complete_if_done(quest_id)
	return true


func complete_quest(quest_id: String) -> bool:
	if not (quest_id in active_quests):
		return false

	var defq: Dictionary = _quest_db[quest_id]

	# 发奖励
	var player := get_player()
	if player:
		var money: int = defq.get("rewards_money", 0)
		if money > 0:
			player.add_money(money)
			if AudioManager.has_method("play_ui"):
				AudioManager.play_ui("dollor_earn")
				# 任务经验奖励（大量）
				if player.has_node("SkillSystem"):
					var ss := player.get_node("SkillSystem")
					if ss and ss.has_method("add_xp"):
						var xp_r: int = defq.get("xp_reward", 300)
						ss.add_xp(xp_r)
		for item_data in defq.get("rewards_items", []):
			var path: String = item_data.get("path", "")
			var _qty: int = item_data.get("qty", 1)
			if path != "" and ResourceLoader.exists(path):
				var item := ResourceLoader.load(path) as ItemData
				if item and player.has_method("_try_add_item"):
					for _i in range(_qty):
						player._try_add_item(item, 1)
					# 首次获得弹窗（法环式大图标）
					var is_first := false
					if GameState and not GameState.is_item_seen(path):
						GameState.mark_item_seen(path)
						is_first = true
					NotificationManager.push(item.item_name, item.icon, _qty, is_first, item.rarity_color)

	# 完成 → 从活跃移除，加入完成列表
	var _data = active_quests[quest_id]
	active_quests.erase(quest_id)
	completed_quests.append(quest_id)
	var flag: String = quest_id + "_done"
	GameState.set_flag(flag, true)
	quest_completed.emit(quest_id)
	print("[QuestManager] 完成任务: ", defq.get("title", quest_id))
	# 自动接后续任务（防止 NPC 离开场景后任务无法接取）
	_auto_accept_followups(quest_id)
	return true


func abandon_quest(quest_id: String) -> bool:
	if not (quest_id in active_quests):
		return false
	active_quests.erase(quest_id)
	GameState.set_flag(quest_id + "_accepted", false)
	print("[QuestManager] 放弃任务: ", quest_id)
	return true


func have_active_quest() -> bool:
	return not active_quests.is_empty()


# ============================================================
#  目标进度更新（由外部系统调用）
# ============================================================

func on_enemy_killed(faction: String) -> void:
	for qid in active_quests:
		var data: Dictionary = active_quests[qid]
		for obj in data.get("objectives", []):
			if obj.get("type") != "kill":
				continue
			var target: String = obj.get("target", "")
			if target == "any" or target == faction:
				obj["current"] = obj.get("current", 0) + 1
				_check_objective_complete(qid)
				objective_updated.emit(qid)
				return


func on_item_collected(item_path: String) -> void:
	for qid in active_quests:
		var data: Dictionary = active_quests[qid]
		for obj in data.get("objectives", []):
			var otype: String = obj.get("type", "")
			if otype == "collect" and obj.get("item_path", "") == item_path:
				obj["current"] = obj.get("current", 0) + 1
				_check_objective_complete(qid)
				objective_updated.emit(qid)
				return
			if otype == "collect_ammo":
				# 检测是否是任意弹药类型
				if _is_ammo_item(item_path):
					obj["current"] = obj.get("current", 0) + 1
					_check_objective_complete(qid)
					objective_updated.emit(qid)
					return


func on_npc_talked(npc_name: String) -> void:
	print("[QuestManager] on_npc_talked: ", npc_name)
	# 记录对话（用于接受任务时预检）
	if npc_name != "" and not (npc_name in _talked_npcs):
		_talked_npcs.append(npc_name)
		print("[QuestManager] recorded new talk: ", npc_name)
	# 更新活跃任务目标
	for qid in active_quests:
		var data: Dictionary = active_quests[qid]
		for obj in data.get("objectives", []):
			if obj.get("type") == "talk_to" and obj.get("npc", "") == npc_name:
				print("[QuestManager] found matching objective in quest ", qid, " current=", obj.get("current", 0), " count=", obj.get("count", 1))
				if obj.get("current", 0) < obj.get("count", 1):
					obj["current"] = obj.get("current", 0) + 1
					print("[QuestManager] updated to ", obj["current"])
					_check_objective_complete(qid)
					objective_updated.emit(qid)
					return
	print("[QuestManager] no matching active talk_to objective for ", npc_name)


func on_survived_raid() -> void:
	for qid in active_quests:
		var data: Dictionary = active_quests[qid]
		for obj in data.get("objectives", []):
			if obj.get("type") == "survive_raid":
				obj["current"] = 1
				_check_objective_complete(qid)
				objective_updated.emit(qid)
				return


# ============================================================
#  任务面板 API（QuestPanel 用）
# ============================================================

func get_locked_quests() -> Array[Dictionary]:
	"""返回锁定的任务列表（前置未满足），只含 title 和 giver"""
	var result: Array[Dictionary] = []
	for qid in _quest_db:
		if qid in completed_quests or qid in active_quests:
			continue
		var defq: Dictionary = _quest_db[qid]
		var prereqs: Array = defq.get("prerequisites", [])
		if prereqs.is_empty():
			continue  # 没前置的不是锁定，是可接
		var locked := false
		for p in prereqs:
			var base: String = p.replace("_done", "") if p.ends_with("_done") else p
			if not (base in completed_quests):
				locked = true
				break
		if locked:
			result.append({
				"quest_id": qid,
				"title": defq.get("title", "???"),
				"giver": defq.get("giver", ""),
			})
	return result


func get_available_quests_full() -> Array[Dictionary]:
	"""返回可接任务列表（含完整信息）"""
	var result: Array[Dictionary] = []
	for qid in get_available_quests():
		var defq: Dictionary = _quest_db[qid]
		result.append({
			"quest_id": qid,
			"title": defq.get("title", ""),
			"description": defq.get("description", ""),
			"giver": defq.get("giver", ""),
			"rewards_money": defq.get("rewards_money", 0),
			"xp_reward": defq.get("xp_reward", 0),
			"rewards_items": defq.get("rewards_items", []),
			"objectives": defq.get("objectives", []),
		})
	return result


func get_completed_quests_full() -> Array[Dictionary]:
	"""返回已完成任务列表"""
	var result: Array[Dictionary] = []
	for qid in completed_quests:
		var defq: Dictionary = _quest_db.get(qid, {})
		if not defq.is_empty():
			result.append({
				"quest_id": qid,
				"title": defq.get("title", ""),
				"giver": defq.get("giver", ""),
			})
	return result


# ============================================================
#  内部方法
# ============================================================

# 自动接后续任务：完成某任务后，自动接受以它为前置的后续任务
func _auto_accept_followups(completed_qid: String) -> void:
	var _expected_flag: String = completed_qid + "_done"
	for qid in _quest_db:
		var defq: Dictionary = _quest_db[qid]
		var prereqs: Array = defq.get("prerequisites", [])
		if prereqs.is_empty():
			continue
		for p in prereqs:
			var base: String = p.replace("_done", "") if p.ends_with("_done") else p
			if base == completed_qid:
				# 这个任务的前置刚刚完成，且是可接状态
				if is_quest_available(qid):
					accept_quest(qid)
					print("[QuestManager] auto-accept: ", qid, " (NPC may be gone)")
				break

# 自动完成检测：接任务时如果完成条件已满足则直接完成
func _auto_complete_if_done(quest_id: String) -> void:
	match quest_id:
		"survival_instinct":
			if BankRaidController.raid_survived:
				# 目标已完成
				var data: Dictionary = active_quests.get(quest_id, {})
				for obj in data.get("objectives", []):
					obj["current"] = obj.get("count", 1)
				complete_quest(quest_id)
				return
	# 其他情况：正常走目标检测
	_check_objective_complete(quest_id)

func _check_objective_complete(quest_id: String) -> void:
	var data: Dictionary = active_quests.get(quest_id, {})
	var all_done := true
	for obj in data.get("objectives", []):
		if obj.get("current", 0) < obj.get("count", 1):
			all_done = false
			break
	if all_done:
		print("[QuestManager] 所有目标完成: ", quest_id)
		var defq: Dictionary = _quest_db.get(quest_id, {})
		if defq.get("auto_complete", false):
			# 自动提交（NPC 已离开场景的情况）
			complete_quest(quest_id)
		else:
			# 不自动 complete，需要玩家回 NPC 交任务
			# 但发信号通知 UI
			objective_updated.emit(quest_id)


func _is_ammo_item(item_path: String) -> bool:
	return item_path.find("ammo") != -1


func all_objectives_done(quest_id: String) -> bool:
	var data: Dictionary = active_quests.get(quest_id, {})
	if data.is_empty():
		return false
	for obj in data.get("objectives", []):
		if obj.get("current", 0) < obj.get("count", 1):
			return false
	return true


# ============================================================
#  存档相关
# ============================================================

func get_save_data() -> Dictionary:
	return {
		"active_quests": active_quests.duplicate(true),
		"completed_quests": completed_quests.duplicate(),
	}


func restore_from_save(data: Dictionary) -> void:
	if data.is_empty():
		return
	active_quests = data.get("active_quests", {}).duplicate(true)
	completed_quests = data.get("completed_quests", []).duplicate()
