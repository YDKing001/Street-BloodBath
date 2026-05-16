# 《喋血街头》MVP 第三阶段实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 加入对话系统、可进入建筑、路人NPC、事件触发、存档——让游戏从纯战斗变成有叙事深度的 RPG。

**Architecture:** 每个子系统完全独立。DialogueUI 是 CanvasLayer 弹窗，从 DialogueData Resource 读取台词和选项。InteriorEntrance 是 Area2D 触发器，按E加载建筑子场景。CivilianNPC 是独立角色场景。SaveManager 是 Autoload，序列化 GameState 到文件。

**解耦要求:** 每个功能必须独立文件。新功能默认创建新文件（新脚本+新场景），不往已有文件里堆逻辑。必须修改已有文件时，只加最小化的桥接代码（如信号连接），不侵入核心职责。各系统间只通过信号通讯。

**Tech Stack:** Godot 4.6, GDScript, Resource, CanvasLayer, Autoload, Area2D triggers, ConfigFile

---

### Task 1: 对话数据 Resource

**Files:**
- Create: `src/dialogue/DialogueData.gd`

没有任何依赖，纯数据 Resource。

```gdscript
# src/dialogue/DialogueData.gd
extends Resource
class_name DialogueData

@export var speaker_name: String = ""
@export var text: String = ""
@export var choices: Array[Dictionary] = []   # [{text: "选项1", next_id: 1}, ...]
@export var next_id: int = -1                  # 无选项时自动跳到下一条
@export var portrait: Texture2D                # 说话人头像（可选）
@export var quest_flag_set: String = ""        # 对话结束后设置的剧情标记
```

`choices` 的格式：
```gdscript
[
  { "text": "你是谁？", "next_id": 2 },
  { "text": "再见", "next_id": -1 }
]
```

---

### Task 2: 对话 UI

**Files:**
- Create: `src/dialogue/DialogueUI.gd`
- Create: `src/dialogue/DialogueUI.tscn`

独立 CanvasLayer，不依赖任何其他系统。

```gdscript
# src/dialogue/DialogueUI.gd
extends CanvasLayer

signal dialogue_finished()

@onready var panel: Panel = $Panel
@onready var speaker_label: Label = $Panel/SpeakerLabel
@onready var text_label: Label = $Panel/TextLabel
@onready var choices_container: VBoxContainer = $Panel/ChoicesContainer
@onready var portrait_rect: TextureRect = $Panel/Portrait

var _dialogues: Array[DialogueData] = []
var _current_index: int = 0

func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

func start_dialogue(lines: Array[DialogueData]) -> void:
	_dialogues = lines
	_current_index = 0
	show()
	_show_line(_current_index)

func _show_line(index: int) -> void:
	for child in choices_container.get_children():
		child.queue_free()

	if index < 0 or index >= _dialogues.size():
		_end_dialogue()
		return

	var line: DialogueData = _dialogues[index]
	speaker_label.text = line.speaker_name
	text_label.text = line.text
	portrait_rect.texture = line.portrait
	portrait_rect.visible = line.portrait != null

	if line.choices.size() > 0:
		for choice in line.choices:
			var btn: Button = Button.new()
			btn.text = choice["text"]
			btn.pressed.connect(_on_choice.bind(choice.get("next_id", -1)))
			choices_container.add_child(btn)
	else:
		var btn: Button = Button.new()
		btn.text = "继续"
		btn.pressed.connect(_on_choice.bind(line.next_id))
		choices_container.add_child(btn)

	if line.quest_flag_set != "" and GameState:
		GameState.set_flag(line.quest_flag_set)

func _on_choice(next_id: int) -> void:
	if next_id < 0:
		_end_dialogue()
	else:
		_show_line(next_id)

func _end_dialogue() -> void:
	hide()
	_dialogues.clear()
	dialogue_finished.emit()
```

**DialogueUI.tscn** 节点结构：
```
DialogueUI (CanvasLayer, process_mode=3)
└── Panel (锚定居中下方，offset 约 -400,300 到 400,460)
    ├── SpeakerLabel (说话人名字)
    ├── Portrait (TextureRect, 64×64, 左侧)
    ├── TextLabel (对话文本)
    └── ChoicesContainer (VBoxContainer, 按钮动态生成)
```

---

### Task 3: 对话触发器

**Files:**
- Create: `src/dialogue/DialogueTrigger.gd`

独立 Area2D，只负责"玩家进入区域 → 弹出对话 UI"。与 DialogueUI 通过 scene tree 通讯。

```gdscript
# src/dialogue/DialogueTrigger.gd
extends Area2D

@export var dialogue_lines: Array[DialogueData] = []
@export var trigger_once: bool = true

var _triggered: bool = false

@onready var label: Label = $Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	label.hide()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		label.show()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		label.hide()

func _process(_delta: float) -> void:
	if _triggered and trigger_once:
		return
	if label.visible and Input.is_action_just_pressed("interact"):
		_trigger_dialogue()

func _trigger_dialogue() -> void:
	_triggered = true
	var ui: CanvasLayer = preload("res://src/dialogue/DialogueUI.tscn").instantiate()
	get_tree().current_scene.add_child(ui)
	ui.start_dialogue(dialogue_lines)
	ui.dialogue_finished.connect(func():
		ui.queue_free()
		if _triggered and not trigger_once:
			_triggered = false
	)
```

---

### Task 4: GameState 扩展（剧情标记）

**Files:**
- Modify: `src/level/GameState.gd`（最小改动：只加 flags 字典）

GameState 里加一个 `quest_flags: Dictionary = {}`，用于存档剧情进度。

```gdscript
# 在 GameState.gd 变量区添加：
var quest_flags: Dictionary = {}

# 添加方法：
func set_flag(flag: String, value: bool = true) -> void:
	quest_flags[flag] = value

func has_flag(flag: String) -> bool:
	return quest_flags.get(flag, false)
```

---

### Task 5: 建筑入口

**Files:**
- Create: `src/level/InteriorEntrance.gd`

独立 Area2D，类似 RegionSwitch 但进入建筑子场景。

```gdscript
# src/level/InteriorEntrance.gd
extends Area2D

@export var interior_scene: String = ""
@export var entrance_label: String = "进入 (按E)"

@onready var label: Label = $Label
var player_near: bool = false

func _ready() -> void:
	body_entered.connect(func(b): if b.is_in_group("player"): player_near = true; label.show())
	body_exited.connect(func(b): if b.is_in_group("player"): player_near = false; label.hide())
	label.text = entrance_label
	label.hide()

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact"):
		if GameState:
			var player: Node = get_tree().get_first_node_in_group("player")
			if player:
				GameState.save_player(player)
		TimeManager.skip_minutes(30)
		get_tree().change_scene_to_file(interior_scene)
```

与 RegionSwitch.gd 职责分离：InteriorEntrance 只进建筑，RegionSwitch 只切区域。

---

### Task 6: 建筑内部子场景

**Files:**
- Create: `scenes/interiors/police_station.tscn`
- Create: `scenes/interiors/gang_den.tscn`
- Create: `scenes/interiors/shop_interior.tscn`

每个就是一个简单的小房间，有玩家出生点、返回出口（用 InteriorEntrance 回到街道）。

```
police_station.tscn:
  Node2D (y_sort_enabled)
  ├── Bg (Sprite2D, 灰色背景)
  ├── Player (实例)
  ├── Exit (Area2D + InteriorEntrance, 返回 street_day)
  └── Boundary (四面墙)
```

建筑内部不放敌人，可以用来触发对话或搜刮。

---

### Task 7: 路人 NPC

**Files:**
- Create: `src/npc/CivilianNPC.gd`
- Create: `src/npc/CivilianNPC.tscn`
- Create: `assets/sprites/civilian.png`（绿色小人）

完全独立角色，不能战斗，只有对话功能。

```gdscript
# src/npc/CivilianNPC.gd
extends CharacterBody2D

@export var dialogue_lines: Array[DialogueData] = []
@export var npc_name: String = "路人"

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

func _ready() -> void:
	add_to_group("npc")
	label.text = npc_name
	label.hide()

func interact() -> void:
	if dialogue_lines.is_empty():
		return
	var ui: CanvasLayer = preload("res://src/dialogue/DialogueUI.tscn").instantiate()
	get_tree().current_scene.add_child(ui)
	ui.start_dialogue(dialogue_lines)
	ui.dialogue_finished.connect(ui.queue_free)

# 由 InteractionScanner 或玩家主动调用 interact()
```

CivilianNPC 没有 _physics_process，不移动不战斗。交互由独立的 InteractionScanner 处理（Task 8）。

---

### Task 8: 通用交互扫描器

**Files:**
- Create: `src/player/InteractionScanner.gd`

独立脚本，附加到 Player 场景的额外子节点上。只扫描附近的 NPC/触发器并调用 interact。

```gdscript
# src/player/InteractionScanner.gd
extends Area2D

var nearest_interactable: Node2D = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("npc") or body.has_method("interact"):
		nearest_interactable = body

func _on_body_exited(body: Node2D) -> void:
	if body == nearest_interactable:
		nearest_interactable = null

func _process(_delta: float) -> void:
	if nearest_interactable and Input.is_action_just_pressed("interact"):
		if nearest_interactable.has_method("interact"):
			nearest_interactable.interact()
```

在 Player.tscn 里加一个 InteractionScanner (Area2D + CircleShape2D radius=60, collision_mask 包含 npc 层) 作为 Player 的子节点。不需要动 Player.gd。

---

### Task 9: 存档系统

**Files:**
- Create: `src/save/SaveManager.gd`

独立 Autoload，只负责读写文件。与 GameState 单向通讯。

```gdscript
# src/save/SaveManager.gd
extends Node

const SAVE_PATH: String = "user://save_data.cfg"

func save_game() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("player", "health", GameState.player_health)
	config.set_value("player", "max_health", GameState.player_max_health)
	config.set_value("player", "money", GameState.player_money)
	config.set_value("player", "weapon_damage", GameState.weapon_damage)
	config.set_value("player", "weapon_magazine", GameState.weapon_magazine)
	config.set_value("player", "weapon_fire_rate", GameState.weapon_fire_rate)
	config.set_value("time", "day", TimeManager.day)
	config.set_value("time", "minute", TimeManager.game_minute)
	for flag in GameState.quest_flags:
		config.set_value("flags", flag, GameState.quest_flags[flag])
	config.save(SAVE_PATH)

func load_game() -> bool:
	var config: ConfigFile = ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return false
	GameState.player_health = config.get_value("player", "health", 5)
	GameState.player_max_health = config.get_value("player", "max_health", 5)
	GameState.player_money = config.get_value("player", "money", 0)
	GameState.weapon_damage = config.get_value("player", "weapon_damage", 1)
	GameState.weapon_magazine = config.get_value("player", "weapon_magazine", 7)
	GameState.weapon_fire_rate = config.get_value("player", "weapon_fire_rate", 0.3)
	TimeManager.day = config.get_value("time", "day", 1)
	TimeManager.game_minute = config.get_value("time", "minute", 720)
	for flag in config.get_section_keys("flags"):
		GameState.quest_flags[flag] = config.get_value("flags", flag)
	TimeManager.time_changed.emit(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
	DirAccess.remove_absolute(SAVE_PATH)
```

注册为 Autoload：`SaveManager="*res://src/save/SaveManager.gd"`

---

### Task 10: 场景集成

**Files:**
- Modify: `scenes/street_day.tscn`（加 NPC、对话触发器、建筑入口实例）
- Modify: `scenes/slums.tscn`（同上）
- Modify: `src/player/Player.tscn`（加 InteractionScanner 子节点）
- Modify: `project.godot`（加 SaveManager autoload）

只加实例节点，不写新逻辑到已有文件。

---

### Task 11: 自动存档 + 快捷键

**Files:**
- Modify: `src/level/RegionSwitch.gd`（切场景前自动存档）
- Modify: `src/level/TimeManager.gd`（时段切换时自动存档）
- Create: `src/save/SaveShortcut.gd`（F5 存档 / F9 读档快捷键）

```gdscript
# src/save/SaveShortcut.gd
extends Node

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			SaveManager.save_game()
			print("游戏已保存")
		elif event.keycode == KEY_F9:
			if SaveManager.load_game():
				print("游戏已读取")
				get_tree().reload_current_scene()
```

注册为 Autoload：`SaveShortcut="*res://src/save/SaveShortcut.gd"`

---

### Task 12: 运行验证

- 走到路人旁边按 E 弹出对话，有选项可点
- 走进建筑入口按 E 加载内部场景，里面有出口可以返回
- 按 F5 存档，按 F9 读档（血量/金钱/武器/时间/剧情标记都恢复）
- 对话结束后剧情标记写入 GameState，存档包含标记
