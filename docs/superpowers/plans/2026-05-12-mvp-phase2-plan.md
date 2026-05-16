# 《喋血街头》MVP 第二阶段实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 加入时间系统、警察阵营、贫民窟区域、三方混战、商店经济，让游戏从单场景打靶变成有时间推进的多区域 RPG。

**Architecture:** TimeManager 作为全局单例管理天数和时段（早/中/晚），信号通知 HUD 和敌人生成器。PoliceEnemy 继承 EnemyBase，与帮派天然敌对形成三方混战。ShopUI 是 CanvasLayer 弹窗，按 E 键与商店 NPC 交互。RegionSwitch 是 Area2D 触发器，走到边缘切换场景。

**Tech Stack:** Godot 4.6, GDScript, Autoload, Area2D triggers, CanvasLayer UI

**解耦要求:** 每个功能必须独立文件。新功能默认创建新文件（新脚本+新场景），不往已有文件里堆逻辑。必须修改已有文件时，只加最小化的桥接代码（如信号连接），不侵入核心职责。

---

### Task 1: 时间系统

**Files:**
- Create: `src/level/TimeManager.gd`

- [ ] **Step 1: 创建 TimeManager Autoload 脚本**

创建 `d:\GodotStudy\game-001\src\level\TimeManager.gd`：

```gdscript
# src/level/TimeManager.gd
extends Node

enum TimeOfDay { MORNING, NOON, EVENING }

var day: int = 1
var time_of_day: TimeOfDay = TimeOfDay.NOON
var game_minute: int = 720          # 中午12:00 = 720分钟
var real_seconds_per_game_minute: float = 5.0
var time_scale: float = 1.0
var _accumulated: float = 0.0
var _paused: bool = false

signal time_changed(day: int, tod: TimeOfDay, minute: int)
signal day_changed(day: int)

func _process(delta: float) -> void:
	if _paused:
		return
	_accumulated += delta * time_scale
	if _accumulated >= real_seconds_per_game_minute:
		_accumulated -= real_seconds_per_game_minute
		_advance_minute()

func _advance_minute() -> void:
	game_minute += 1
	if game_minute >= 1440:
		game_minute = 0
		day += 1
		day_changed.emit(day)

	var prev_tod: TimeOfDay = time_of_day
	if game_minute >= 360 and game_minute < 720:
		time_of_day = TimeOfDay.MORNING
	elif game_minute >= 720 and game_minute < 1080:
		time_of_day = TimeOfDay.NOON
	else:
		time_of_day = TimeOfDay.EVENING

	if time_of_day != prev_tod:
		time_changed.emit(day, time_of_day, game_minute)

func skip_minutes(minutes: int) -> void:
	for i in range(minutes):
		_advance_minute()
	time_changed.emit(day, time_of_day, game_minute)

func pause_time() -> void:
	_paused = true

func resume_time() -> void:
	_paused = false

func time_string() -> String:
	var h: int = game_minute / 60
	var m: int = game_minute % 60
	return "%02d:%02d" % [h, m]

func tod_string() -> String:
	match time_of_day:
		TimeOfDay.MORNING:
			return "早"
		TimeOfDay.NOON:
			return "中"
		TimeOfDay.EVENING:
			return "晚"
	return ""
```

- [ ] **Step 2: 注册为 Autoload**

在 Godot 编辑器中：Project → Project Settings → Autoload，添加 `res://src/level/TimeManager.gd`，名称 `TimeManager`。或者直接修改 `project.godot` 添加 autoload 段：

在 `project.godot` 末尾添加：
```
[autoload]

TimeManager="*res://src/level/TimeManager.gd"
```

- [ ] **Step 3: 验证**

在 Godot 中按 F5 运行，检查 TimeManager 是否随场景启动（可在 HUD 里打印时间确认）。

---

### Task 2: 玩家金钱系统

**Files:**
- Modify: `src/player/Player.gd`

- [ ] **Step 1: 给 Player 添加金钱**

修改 `d:\GodotStudy\game-001\src\player\Player.gd`，添加金钱变量和信号：

在 `var is_invincible` 下方添加：
```gdscript
var money: int = 0

signal money_changed(current: int)
```

在 `die()` 函数前添加：
```gdscript
func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)

func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		return true
	return false
```

- [ ] **Step 2: 敌人死亡时掉落金钱**

敌人在 `EnemyBase.die()` 后，玩家应获得金钱。这个需要在 EnemyBase 中处理。先记下，在 Task 4 中修改 EnemyBase。

---

### Task 3: HUD 扩展（时间 + 金钱）

**Files:**
- Modify: `src/ui/HUD.gd`
- Modify: `src/ui/HUD.tscn`

- [ ] **Step 1: 更新 HUD 脚本**

重写 `d:\GodotStudy\game-001\src\ui\HUD.gd`：

```gdscript
# src/ui/HUD.gd
extends CanvasLayer

@onready var health_label: Label = $Panel/HealthLabel
@onready var ammo_label: Label = $Panel/AmmoLabel
@onready var reload_bar: ProgressBar = $Panel/ReloadBar
@onready var reload_timer: Timer = $ReloadTimer
@onready var time_label: Label = $Panel/TimeLabel
@onready var money_label: Label = $Panel/MoneyLabel

func _ready() -> void:
	reload_bar.hide()

	var player: Node = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_health_changed)
		player.player_died.connect(_on_player_died)
		player.money_changed.connect(_on_money_changed)
		if player.weapon:
			player.weapon.ammo_changed.connect(_on_ammo_changed)
			player.weapon.reload_started.connect(_on_reload_started)
			player.weapon.reload_finished.connect(_on_reload_finished)
		_on_money_changed(player.money)

	if TimeManager:
		TimeManager.time_changed.connect(_on_time_changed)
		_on_time_changed(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)

func _on_time_changed(day: int, tod: int, minute: int) -> void:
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
	health_label.text = "生命: 0 / 5——你死了"

func _on_money_changed(amount: int) -> void:
	money_label.text = "$%d" % amount

func _process(_delta: float) -> void:
	if reload_timer.time_left > 0:
		reload_bar.value = reload_bar.max_value - reload_timer.time_left
```

- [ ] **Step 2: 更新 HUD 场景**

在 Godot 中打开 `src/ui/HUD.tscn`，在 Panel 下新增两个 Label：
- `TimeLabel` — offset_top=74, text="第1天 中 12:00"
- `MoneyLabel` — offset_top=94, text="$0"

同时把 Panel 的 offset_bottom 拉大到 120 左右。

---

### Task 4: 完善三方阵营 + 警察敌人

**Files:**
- Modify: `src/enemies/EnemyBase.gd`
- Create: `src/enemies/PoliceEnemy.gd`
- Create: `src/enemies/PoliceEnemy.tscn`

- [ ] **Step 1: 更新 EnemyBase —— 死亡掉落金钱**

修改 `d:\GodotStudy\game-001\src\enemies\EnemyBase.gd`：

在变量区添加：
```gdscript
@export var money_drop: int = 10
```

修改 `die()` 函数：
```gdscript
func die() -> void:
	enemy_died.emit()
	var player: Node = get_tree().get_first_node_in_group("player")
	if player and player.has_method("add_money"):
		player.add_money(money_drop)
	queue_free()
```

- [ ] **Step 2: 更新 EnemyBase —— _find_target 已在扫描三阵营**

当前 EnemyBase._find_target 已经扫描 `["faction_player", "faction_police", "faction_gang"]`，无需修改。警察加入 `faction_police` 组后自动生效。

- [ ] **Step 3: 创建 PoliceEnemy 脚本**

创建 `d:\GodotStudy\game-001\src\enemies\PoliceEnemy.gd`：

```gdscript
# src/enemies/PoliceEnemy.gd
extends "res://src/enemies/EnemyBase.gd"

func _ready() -> void:
	max_health = 4
	move_speed = 120.0
	detect_range = 450.0
	shoot_range = 350.0
	shoot_interval = 0.8
	damage = 2
	faction = "faction_police"
	money_drop = 15
	super._ready()
```

警察：更耐打（4血）、伤害更高（2）、射速更快（0.8s）、侦测范围更大。

- [ ] **Step 4: 创建 PoliceEnemy 场景**

创建 `d:\GodotStudy\game-001\src\enemies\PoliceEnemy.tscn`，结构与 GangEnemy 相同，但 Sprite2D 引用新贴图。需要先生成警察精灵图。

```gdscript
[gd_scene format=3]

[ext_resource type="Script" path="res://src/enemies/PoliceEnemy.gd" id="1_script"]
[ext_resource type="Texture2D" path="res://assets/sprites/police_enemy.png" id="2_tex"]

[sub_resource type="CapsuleShape2D" id="SubResource_1"]
radius = 10.0
height = 20.0

[node name="PoliceEnemy" type="CharacterBody2D"]
script = ExtResource("1_script")
collision_layer = 4
collision_mask = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("SubResource_1")

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource("2_tex")

[node name="MuzzleMarker" type="Marker2D" parent="."]
position = Vector2(16, 0)

[node name="ShootTimer" type="Timer" parent="."]
wait_time = 1.0
one_shot = true
```

---

### Task 5: 警察精灵图 + 商店占位图

**Files:**
- Create: `assets/sprites/police_enemy.png`
- Create: `assets/sprites/shop_npc.png`

- [ ] **Step 1: 生成警察精灵图**

用 PowerShell 生成深蓝色警察精灵（32×32，与主角/帮派相同的轮廓形状，深蓝配色）：

```powershell
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap(32, 32)
for ($y = 0; $y -lt 32; $y++) {
    for ($x = 0; $x -lt 32; $x++) {
        $cx = 16; $cy = 16
        $dist = [Math]::Sqrt(($x-$cx)*($x-$cx) + ($y-$cy)*($y-$cy))
        $head = [Math]::Sqrt(($x-16)*($x-16) + ($y-8)*($y-8))
        if ($head -le 5 -or ($dist -le 8 -and $y -gt 12)) {
            $r = 30 + ($y * 2)
            if ($r -gt 80) { $r = 80 }
            $g = 40 + ($y * 2)
            if ($g -gt 100) { $g = 100 }
            $b = 180 - ($y * 3)
            if ($b -lt 100) { $b = 100 }
            $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(255, $r, $g, $b))
        } else {
            $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
        }
    }
}
$bmp.Save("assets/sprites/police_enemy.png", [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output "Created police sprite"
```

---

### Task 6: 贫民窟区域场景

**Files:**
- Create: `scenes/slums.tscn`

- [ ] **Step 1: 创建贫民窟场景**

创建 `d:\GodotStudy\game-001\scenes\slums.tscn`，结构与 street_day 类似但布局不同：

```gdscript
[gd_scene format=3]

[ext_resource type="PackedScene" path="res://src/player/Player.tscn" id="1_player"]
[ext_resource type="PackedScene" path="res://src/enemies/GangEnemy.tscn" id="2_enemy"]
[ext_resource type="PackedScene" path="res://src/enemies/PoliceEnemy.tscn" id="3_police"]
[ext_resource type="PackedScene" path="res://src/level/Cover.tscn" id="4_cover"]
[ext_resource type="PackedScene" path="res://src/ui/HUD.tscn" id="5_hud"]

[sub_resource type="RectangleShape2D" id="WallV"]
size = Vector2(20, 800)

[sub_resource type="RectangleShape2D" id="WallH"]
size = Vector2(2000, 20)

[node name="Slums" type="Node2D"]
y_sort_enabled = true

[node name="Player" parent="." instance=ExtResource("1_player")]
position = Vector2(300, 270)

[node name="Gang1" parent="." instance=ExtResource("2_enemy")]
position = Vector2(500, 250)

[node name="Gang2" parent="." instance=ExtResource("2_enemy")]
position = Vector2(680, 270)

[node name="Gang3" parent="." instance=ExtResource("2_enemy")]
position = Vector2(850, 260)

[node name="Police1" parent="." instance=ExtResource("3_police")]
position = Vector2(1100, 280)

[node name="Cover1" parent="." instance=ExtResource("4_cover")]
position = Vector2(580, 290)

[node name="Cover2" parent="." instance=ExtResource("4_cover")]
position = Vector2(750, 280)

[node name="HUD" parent="." instance=ExtResource("5_hud")]

[node name="BoundaryLeft" type="StaticBody2D" parent="."]
collision_layer = 1
collision_mask = 0

[node name="CollisionShape2D" type="CollisionShape2D" parent="BoundaryLeft"]
position = Vector2(-20, 270)
shape = SubResource("WallV")

[node name="BoundaryRight" type="StaticBody2D" parent="."]
collision_layer = 1
collision_mask = 0

[node name="CollisionShape2D" type="CollisionShape2D" parent="BoundaryRight"]
position = Vector2(2020, 270)
shape = SubResource("WallV")

[node name="BoundaryTop" type="StaticBody2D" parent="."]
collision_layer = 1
collision_mask = 0

[node name="CollisionShape2D" type="CollisionShape2D" parent="BoundaryTop"]
position = Vector2(1000, 0)
shape = SubResource("WallH")

[node name="BoundaryBottom" type="StaticBody2D" parent="."]
collision_layer = 1
collision_mask = 0

[node name="CollisionShape2D" type="CollisionShape2D" parent="BoundaryBottom"]
position = Vector2(1000, 550)
shape = SubResource("WallH")
```

贫民窟特点：帮派多（3个）、远处有警察巡逻、帮派和警察会互相开火。

---

### Task 7: 区域切换系统

**Files:**
- Create: `src/level/RegionSwitch.gd`
- Modify: `scenes/street_day.tscn` (添加切换点)
- Modify: `scenes/slums.tscn` (添加切换点)

- [ ] **Step 1: 创建区域切换脚本**

创建 `d:\GodotStudy\game-001\src\level\RegionSwitch.gd`：

```gdscript
# src/level/RegionSwitch.gd
extends Area2D

@export var target_scene: String = ""
@export var target_spawn_point: Vector2 = Vector2.ZERO
@export var label_text: String = ""

@onready var label: Label = $Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	label.text = label_text
	label.hide()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		label.show()
		if Input.is_action_pressed("interact"):
			_switch()

func _process(_delta: float) -> void:
	var bodies = get_overlapping_bodies()
	var player_near: bool = false
	for b in bodies:
		if b.is_in_group("player"):
			player_near = true
			break
	label.visible = player_near

	if player_near and Input.is_action_just_pressed("interact"):
		_switch()

func _switch() -> void:
	if target_scene == "":
		return
	TimeManager.skip_minutes(30)
	get_tree().change_scene_to_file(target_scene)
```

- [ ] **Step 2: 在 street_day.tscn 添加切换点**

在街道场景右侧添加一个 RegionSwitch 实例：

```
[node name="ToSlums" type="Area2D" parent="."]
collision_layer = 0
collision_mask = 2

[node name="CollisionShape2D" type="CollisionShape2D" parent="ToSlums"]
shape = a RectangleShape2D (200, 200)
position = Vector2(1900, 270)

[node name="Label" type="Label" parent="ToSlums"]
text = "→ 贫民窟 (按E)"
position = Vector2(1900, 240)
```

挂载 RegionSwitch.gd，设置 target_scene="res://scenes/slums.tscn"。

在 slums.tscn 左侧也加反向切换点 target_scene="res://scenes/street_day.tscn"。

---

### Task 8: 商店系统

**Files:**
- Create: `src/shop/ShopUI.gd`
- Create: `src/shop/ShopUI.tscn`

- [ ] **Step 1: 创建 ShopUI 脚本**

创建 `d:\GodotStudy\game-001\src\shop\ShopUI.gd`：

```gdscript
# src/shop/ShopUI.gd
extends CanvasLayer

signal shop_closed()

@onready var panel: Panel = $Panel
@onready var item_list: VBoxContainer = $Panel/ItemList
@onready var money_label: Label = $Panel/MoneyLabel

var shop_items: Array[Dictionary] = [
	{ "name": "步枪", "price": 50, "damage": 2, "magazine": 30, "fire_rate": 0.15 },
	{ "name": "霰弹枪", "price": 80, "damage": 3, "magazine": 2, "fire_rate": 0.8 },
	{ "name": "弹药补给", "price": 20, "type": "ammo" },
	{ "name": "医疗包", "price": 30, "type": "heal", "amount": 2 },
]

func _ready() -> void:
	hide()
	_refresh()

func open_shop() -> void:
	_refresh()
	show()
	get_tree().paused = true

func close_shop() -> void:
	hide()
	get_tree().paused = false
	shop_closed.emit()

func _refresh() -> void:
	for child in item_list.get_children():
		child.queue_free()

	var player: Node = get_tree().get_first_node_in_group("player")
	if not player:
		return

	money_label.text = "持有: $%d" % player.money

	for i in range(shop_items.size()):
		var item: Dictionary = shop_items[i]
		var btn: Button = Button.new()
		btn.text = "%s - $%d" % [item["name"], item["price"]]
		btn.pressed.connect(_on_buy.bind(i))
		item_list.add_child(btn)

	var close_btn: Button = Button.new()
	close_btn.text = "离开"
	close_btn.pressed.connect(close_shop)
	item_list.add_child(close_btn)

func _on_buy(index: int) -> void:
	var player: Node = get_tree().get_first_node_in_group("player")
	if not player:
		return

	var item: Dictionary = shop_items[index]
	if not player.spend_money(item["price"]):
		return

	if item.has("type"):
		match item["type"]:
			"ammo":
				if player.weapon and player.weapon.has_method("_start_reload"):
					player.weapon.current_ammo = player.weapon.weapon_data.magazine_size
					player.weapon.ammo_changed.emit(player.weapon.current_ammo, player.weapon.weapon_data.magazine_size)
			"heal":
				player.heal(item.get("amount", 1))
	_refresh()
```

- [ ] **Step 2: 创建 ShopUI 场景**

创建 `d:\GodotStudy\game-001\src\shop\ShopUI.tscn`：

```
ShopUI (CanvasLayer)
└── Panel (居中，半透明深色背景)
    ├── Label "商店"
    ├── MoneyLabel (显示持有金额)
    ├── ItemList (VBoxContainer，按钮动态生成)
```

Panel 锚定居中：anchor_left=0.5, anchor_top=0.5, offset_left=-200, offset_top=-150, offset_right=200, offset_bottom=150。

- [ ] **Step 3: 在场景中添加商店触发点**

在 street_day.tscn 左侧加一个商店 NPC 区域（用 Area2D + Label 提示"按 E 打开商店"），脚本中检测 interact 按键打开 ShopUI。

---

### Task 9: 运行验证

- [ ] **Step 1: 在 Godot 中按 F5 运行**

预期：
- HUD 显示时间（第1天 中 12:00）和金钱（$0）
- 时间自然流逝（约每5秒 +1 游戏分钟）
- 走到街头右侧按 E 切换到贫民窟
- 贫民窟有 3 个帮派 + 1 个警察
- 帮派和警察会互相开火（三方混战）
- 击杀敌人掉落金钱，HUD 更新
- 按 E 打开商店可购买物品
