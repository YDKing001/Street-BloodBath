# 《喋血街头》MVP 第一阶段实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 跑通核心战斗循环——玩家在街头移动射击，基础帮派敌人出现并交火，掩体遮挡子弹。

**Architecture:** CharacterBody2D 处理玩家/敌人物理移动，Area2D 高速子弹做碰撞检测，TileMapLayer 铺 16×16 等距瓦片，Y-sort 处理遮挡。武器用自定义 Resource 存储数据，基类 WeaponBase 处理射击逻辑。

**Tech Stack:** Godot 4.6, GDScript, TileMapLayer, CharacterBody2D, Area2D, Camera2D

---

### Task 1: 项目基础设置

**Files:**
- Modify: `project.godot`
- Create: `assets/tilesets/street_tiles.tres`

- [ ] **Step 1: 更新项目设置**

打开 `project.godot`，修改项目名称为"喋血街头"，保持主场景为 `occasion_1.tscn`（后续替换），添加项目全局配置。

在 Godot 编辑器中操作：
1. Project → Project Settings → General → Application → Name: `喋血街头`
2. Project → Project Settings → Input Map，添加以下按键映射：

```
move_up: W
move_down: S  
move_left: A
move_right: D
shoot: Mouse Left Button
reload: R
interact: E
```

Window 设置：
- Display → Window → Size → Width: 640
- Display → Window → Size → Height: 360
- Display → Window → Stretch → Mode: canvas_items
- Display → Window → Stretch → Aspect: keep

- [ ] **Step 2: 创建占位瓦片集**

在 Godot 中创建一个临时 16×16 的基础瓦片集，用于搭建街道原型。暂时用纯色方块区分不同区域（灰色=路面，棕色=建筑墙，黄色=人行道）。

操作：右键 `assets/tilesets/` → New Resource → TileSet，命名为 `street_tiles.tres`。
创建 3 个占位纹理（32×32 像素的纯色 PNG），分别作为路面、建筑墙、人行道占位。

- [ ] **Step 3: 创建目录结构**

在 `res://` 下创建所有需要的目录：
```
src/player/
src/enemies/
src/weapons/
src/bullets/
src/ui/
scenes/
assets/tilesets/
assets/sprites/
assets/ui/
assets/sfx/
resources/
```

- [ ] **Step 4: 提交**

不提交（项目无 git 仓库），但在 Godot 中保存所有更改。

---

### Task 2: 子弹系统

**Files:**
- Create: `src/bullets/Bullet.gd`
- Create: `src/bullets/Bullet.tscn`

- [ ] **Step 1: 创建 Bullet 脚本**

```gdscript
# src/bullets/Bullet.gd
extends Area2D

var speed: float = 600.0
var direction: Vector2 = Vector2.RIGHT
var damage: int = 1
var shooter_faction: String = ""

@onready var timer: Timer = $Timer

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	timer.timeout.connect(queue_free)
	timer.start(3.0)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("cover"):
		queue_free()
		return
	if body.has_method("take_damage"):
		if body.get("faction") != shooter_faction:
			body.take_damage(damage)
			queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("cover_hitbox"):
		queue_free()
```

- [ ] **Step 2: 创建 Bullet 场景**

在 Godot 中：
1. 创建新场景，根节点 `Area2D`，命名为 `Bullet`
2. 添加 `CollisionShape2D` 子节点，shape 选 `CircleShape2D`，半径 3px
3. 添加 `Timer` 子节点，命名为 `Timer`，wait_time = 3.0，one_shot = true
4. 添加 `Sprite2D` 子节点，用一个小圆点或 4×4 的白色方块作为占位
5. 挂载 `Bullet.gd`
6. 保存为 `src/bullets/Bullet.tscn`

- [ ] **Step 3: 保存并验证**

在 Godot 中打开 Bullet.tscn，确认节点结构正确：
```
Bullet (Area2D)
├── CollisionShape2D
├── Timer
└── Sprite2D
```

---

### Task 3: 武器系统

**Files:**
- Create: `resources/weapon_pistol.tres`
- Create: `src/weapons/WeaponBase.gd`
- Create: `src/weapons/Pistol.gd`

- [ ] **Step 1: 创建武器数据 Resource**

```gdscript
# src/weapons/WeaponBase.gd
extends Resource
class_name WeaponBase

@export var weapon_name: String = "手枪"
@export var damage: int = 1
@export var fire_rate: float = 0.3          # 射击间隔（秒）
@export var magazine_size: int = 7
@export var reload_time: float = 1.0
@export var bullet_speed: float = 600.0
@export var bullet_spread: float = 0.0       # 散布角度（度）
@export var bullets_per_shot: int = 1        # 一次射出几颗（霰弹枪用）
@export var auto_fire: bool = false          # 是否可自动连发
```

- [ ] **Step 2: 创建手枪 Resource**

在 Godot 中：右键 `resources/` → New Resource → WeaponBase。
设置属性：
```
weapon_name = "手枪"
damage = 1
fire_rate = 0.3
magazine_size = 7
reload_time = 1.0
bullet_speed = 600.0
bullet_spread = 0.0
bullets_per_shot = 1
auto_fire = false
```
保存为 `weapon_pistol.tres`。

- [ ] **Step 3: 创建手枪逻辑脚本**

```gdscript
# src/weapons/Pistol.gd
extends Node2D
class_name Pistol

@export var weapon_data: WeaponBase

var current_ammo: int = 0
var can_shoot: bool = true
var is_reloading: bool = false

signal ammo_changed(current: int, max_ammo: int)
signal reload_started(reload_time: float)
signal reload_finished()

func _ready() -> void:
	current_ammo = weapon_data.magazine_size

func shoot(faction: String, muzzle_pos: Vector2, dir: Vector2) -> void:
	if not can_shoot or is_reloading:
		return
	if current_ammo <= 0:
		_start_reload()
		return
	
	var bullet: Area2D = preload("res://src/bullets/Bullet.tscn").instantiate()
	bullet.position = muzzle_pos
	bullet.direction = dir
	bullet.damage = weapon_data.damage
	bullet.shooter_faction = faction
	
	if weapon_data.bullet_spread > 0:
		var spread_rad: float = deg_to_rad(weapon_data.bullet_spread)
		bullet.direction = dir.rotated(randf_range(-spread_rad, spread_rad))
	
	get_tree().current_scene.add_child(bullet)
	
	current_ammo -= 1
	ammo_changed.emit(current_ammo, weapon_data.magazine_size)
	can_shoot = false
	await get_tree().create_timer(weapon_data.fire_rate).timeout
	can_shoot = true

func reload() -> void:
	if is_reloading or current_ammo == weapon_data.magazine_size:
		return
	_start_reload()

func _start_reload() -> void:
	is_reloading = true
	can_shoot = false
	reload_started.emit(weapon_data.reload_time)
	await get_tree().create_timer(weapon_data.reload_time).timeout
	current_ammo = weapon_data.magazine_size
	is_reloading = false
	can_shoot = true
	ammo_changed.emit(current_ammo, weapon_data.magazine_size)
	reload_finished.emit()
```

- [ ] **Step 4: 保存所有文件**

---

### Task 4: 玩家系统

**Files:**
- Create: `src/player/Player.gd`
- Create: `src/player/Player.tscn`

- [ ] **Step 1: 创建 Player 脚本**

```gdscript
# src/player/Player.gd
extends CharacterBody2D
class_name Player

var faction: String = "faction_player"

@export var move_speed: float = 200.0
@export var max_health: int = 5
@export var invincible_time: float = 0.5

var health: int = max_health
var is_invincible: bool = false

var weapon: Pistol

@onready var sprite: Sprite2D = $Sprite2D
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var hurt_timer: Timer = $HurtTimer

signal health_changed(current: int, max_hp: int)
signal player_died()

func _ready() -> void:
	add_to_group("player")
	add_to_group(faction)
	
	weapon = Pistol.new()
	var pistol_data: WeaponBase = load("res://resources/weapon_pistol.tres")
	weapon.weapon_data = pistol_data
	add_child(weapon)
	weapon.position = Vector2.ZERO
	
	weapon.ammo_changed.connect(_on_ammo_changed)
	weapon.reload_started.connect(_on_reload_started)
	weapon.reload_finished.connect(_on_reload_finished)
	
	health_changed.emit(health, max_health)
	weapon.ammo_changed.emit(weapon.current_ammo, weapon.weapon_data.magazine_size)

func _physics_process(_delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir.normalized() * move_speed
	move_and_slide()
	
	look_at(get_global_mouse_position())
	
	if Input.is_action_pressed("shoot"):
		var dir: Vector2 = (get_global_mouse_position() - global_position).normalized()
		weapon.shoot(faction, muzzle_marker.global_position, dir)
	
	if Input.is_action_just_pressed("reload"):
		weapon.reload()

func take_damage(amount: int) -> void:
	if is_invincible:
		return
	health -= amount
	is_invincible = true
	hurt_timer.start(invincible_time)
	
	# 受伤闪烁
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color.WHITE
	
	health_changed.emit(health, max_health)
	if health <= 0:
		die()

func die() -> void:
	player_died.emit()
	set_physics_process(false)
	hide()

func _on_hurt_timer_timeout() -> void:
	is_invincible = false

func heal(amount: int) -> void:
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)

func _on_ammo_changed(current: int, max_ammo: int) -> void:
	pass  # HUD 连接后处理

func _on_reload_started(reload_time: float) -> void:
	pass  # HUD 显示换弹中

func _on_reload_finished() -> void:
	pass  # HUD 换弹完成
```

- [ ] **Step 2: 创建 Player 场景**

在 Godot 中：
1. 创建新场景，根节点 `CharacterBody2D`，命名为 `Player`
2. 添加 `CollisionShape2D`，shape 选 `CapsuleShape2D`，radius=10, height=20
3. 添加 `Sprite2D`，用 32×32 的蓝色方块占位
4. 添加 `Camera2D`，drag margins 设置 left/right/top/bottom 各 0.5，使镜头有一定缓冲
5. 添加 `Marker2D`，命名 `MuzzleMarker`，放在角色前方约 16px 处（枪口位置）
6. 添加 `Timer`，命名 `HurtTimer`，wait_time=0.5，one_shot=true，连接 `timeout` 到 `_on_hurt_timer_timeout`
7. 挂载 `Player.gd`
8. 保存为 `src/player/Player.tscn`

- [ ] **Step 3: 确认场景结构**

```
Player (CharacterBody2D)
├── CollisionShape2D
├── Sprite2D
├── Camera2D
├── MuzzleMarker (Marker2D)
└── HurtTimer (Timer)
```

---

### Task 5: 基础敌人

**Files:**
- Create: `src/enemies/EnemyBase.gd`
- Create: `src/enemies/GangEnemy.gd`
- Create: `src/enemies/GangEnemy.tscn`

- [ ] **Step 1: 创建 EnemyBase 脚本**

```gdscript
# src/enemies/EnemyBase.gd
extends CharacterBody2D
class_name EnemyBase

@export var max_health: int = 3
@export var move_speed: float = 100.0
@export var detect_range: float = 400.0
@export var shoot_range: float = 300.0
@export var shoot_interval: float = 1.0
@export var damage: int = 1
@export var faction: String = "faction_gang"

var health: int = max_health
var can_shoot: bool = true
var target: Node2D = null
var bullet_scene: PackedScene = preload("res://src/bullets/Bullet.tscn")

@onready var sprite: Sprite2D = $Sprite2D
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var shoot_timer: Timer = $ShootTimer

signal enemy_died()

func _ready() -> void:
	add_to_group(faction)
	shoot_timer.wait_time = shoot_interval

func _physics_process(_delta: float) -> void:
	if target == null:
		_find_target()
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	var dist: float = global_position.distance_to(target.global_position)
	var dir: Vector2 = (target.global_position - global_position).normalized()
	look_at(target.global_position)
	
	if dist > shoot_range:
		velocity = dir * move_speed
	elif dist < shoot_range * 0.5:
		velocity = -dir * move_speed * 0.5
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	
	if dist <= shoot_range and can_shoot:
		_shoot()

func _find_target() -> void:
	var nearest_dist: float = detect_range
	var nearest_target: Node2D = null
	
	for enemy_faction in ["faction_player", "faction_police", "faction_gang"]:
		if enemy_faction == faction:
			continue
		var enemies: Array[Node] = get_tree().get_nodes_in_group(enemy_faction)
		for enemy in enemies:
			if enemy == self:
				continue
			var d: float = global_position.distance_to(enemy.global_position)
			if d < nearest_dist:
				nearest_dist = d
				nearest_target = enemy
	
	target = nearest_target

func _shoot() -> void:
	can_shoot = false
	var bullet: Area2D = bullet_scene.instantiate()
	bullet.position = muzzle_marker.global_position
	bullet.direction = (target.global_position - muzzle_marker.global_position).normalized()
	bullet.damage = damage
	bullet.shooter_faction = faction
	get_tree().current_scene.add_child(bullet)
	
	shoot_timer.start()
	await shoot_timer.timeout
	can_shoot = true

func take_damage(amount: int) -> void:
	health -= amount
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color.WHITE
	
	if health <= 0:
		die()

func die() -> void:
	enemy_died.emit()
	queue_free()
```

- [ ] **Step 2: 创建 GangEnemy 脚本**

```gdscript
# src/enemies/GangEnemy.gd
extends EnemyBase
class_name GangEnemy

func _ready() -> void:
	max_health = 3
	move_speed = 100.0
	detect_range = 400.0
	shoot_range = 300.0
	shoot_interval = 1.0
	damage = 1
	faction = "faction_gang"
	super._ready()
```

- [ ] **Step 3: 创建 GangEnemy 场景**

在 Godot 中：
1. 创建新场景，根节点 `CharacterBody2D`，命名为 `GangEnemy`
2. 添加 `CollisionShape2D`，CapsuleShape2D，radius=10, height=20
3. 添加 `Sprite2D`，32×32 红色方块占位
4. 添加 `Marker2D`，命名 `MuzzleMarker`，在角色前方 16px
5. 添加 `Timer`，命名 `ShootTimer`，wait_time=1.0，one_shot=true
6. 挂载 `GangEnemy.gd`
7. 保存为 `src/enemies/GangEnemy.tscn`

- [ ] **Step 4: 确认场景结构**

```
GangEnemy (CharacterBody2D)
├── CollisionShape2D
├── Sprite2D
├── MuzzleMarker (Marker2D)
└── ShootTimer (Timer)
```

---

### Task 6: HUD 界面

**Files:**
- Create: `src/ui/HUD.gd`
- Create: `src/ui/HUD.tscn`

- [ ] **Step 1: 创建 HUD 脚本**

```gdscript
# src/ui/HUD.gd
extends CanvasLayer
class_name HUD

@onready var health_label: Label = $Panel/HealthLabel
@onready var ammo_label: Label = $Panel/AmmoLabel
@onready var reload_bar: ProgressBar = $Panel/ReloadBar
@onready var reload_timer: Timer = $ReloadTimer

func _ready() -> void:
	reload_bar.hide()
	
	var player: Player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_health_changed)
		player.player_died.connect(_on_player_died)
		if player.weapon:
			player.weapon.ammo_changed.connect(_on_ammo_changed)
			player.weapon.reload_started.connect(_on_reload_started)
			player.weapon.reload_finished.connect(_on_reload_finished)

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

func _process(_delta: float) -> void:
	if reload_timer.time_left > 0:
		reload_bar.value = reload_bar.max_value - reload_timer.time_left
```

- [ ] **Step 2: 创建 HUD 场景**

在 Godot 中：
1. 创建新场景，根节点 `CanvasLayer`，命名为 `HUD`
2. 添加 `Panel` 子节点（或 `Control`），放在左上角
3. Panel 下添加：
   - `Label`，命名 `HealthLabel`，text="生命: 5 / 5"
   - `Label`，命名 `AmmoLabel`，text="弹药: 7 / 7"
   - `ProgressBar`，命名 `ReloadBar`，默认隐藏
4. 添加 `Timer` 子节点，命名 `ReloadTimer`
5. 挂载 `HUD.gd`
6. 保存为 `src/ui/HUD.tscn`

- [ ] **Step 3: 确认节点结构**

```
HUD (CanvasLayer)
├── Panel (Control)
│   ├── HealthLabel (Label)
│   ├── AmmoLabel (Label)
│   └── ReloadBar (ProgressBar)
└── ReloadTimer (Timer)
```

---

### Task 7: 掩体系统

**Files:**
- Create: `src/level/Cover.tscn`

- [ ] **Step 1: 创建掩体场景**

在 Godot 中：
1. 创建新场景，根节点 `StaticBody2D`，命名为 `Cover`
2. 添加 `CollisionShape2D`，shape 选 `RectangleShape2D`，size 根据掩体类型调整（如汽车 48×96，垃圾桶 16×16）
3. 添加 `Sprite2D`，灰色方块占位
4. 将根节点加入 group `cover`
5. 保存为 `src/level/Cover.tscn`

注意：掩体不需要脚本，纯静态物理体。子弹检测到 `cover` group 时自动销毁。

- [ ] **Step 2: 验证碰撞层设置**

在项目中设置 Physics Layers：
1. Project Settings → Layer Names → 2d Physics：
   - Layer 1: `world`（墙壁、地面边界）
   - Layer 2: `player`（玩家碰撞体）
   - Layer 3: `enemy`（敌人碰撞体）
   - Layer 4: `bullet`（子弹碰撞体）
   - Layer 5: `cover`（掩体）

Bullet 的 `collision_mask` 勾选 layer 1(world) 和 layer 5(cover) 以及 layer 2(player)/layer 3(enemy) 按阵营区分（但子弹用 `body_entered` + group 判定，所以 mask 勾选所有物理层即可）。

---

### Task 8: 街头场景搭建 (GameWorld)

**Files:**
- Create: `scenes/street_day.tscn`

- [ ] **Step 1: 创建街头场景**

在 Godot 中：
1. 创建新场景，根节点 `Node2D`，命名为 `StreetDay`
2. 启用 `y_sort_enabled = true`
3. 添加 `TileMapLayer` 子节点，命名为 `GroundLayer`，z_index = -10
4. 添加 `TileMapLayer` 子节点，命名为 `WallLayer`，z_index = 0
5. 使用占位瓦片绘制一条横向街道：
   - 中间灰色（路面），宽约 6-8 格（每格 16px，即 96-128px 路面宽度）
   - 两侧棕色（建筑墙面），形成走廊
   - 上方黄色带（人行道）
6. 场景总宽约 1200-1600px（约 75-100 格），给镜头左右留出空间

- [ ] **Step 2: 添加背景**

添加 `Sprite2D` 节点，命名 `Bg`，挂载现有 `bg.png` 作为背景底图，z_index = -100。如果 bg.png 尺寸不合适，先拉伸到场景宽度。

- [ ] **Step 3: 放置玩家**

拖入 `Player.tscn` 实例，放在场景左侧约 200px 处。

- [ ] **Step 4: 放置掩体和敌人**

在场景中部放置：
- 2-3 个 `Cover.tscn` 实例（汽车、垃圾桶）
- 2 个 `GangEnemy.tscn` 实例，分散在不同位置

- [ ] **Step 5: 添加 HUD**

拖入 `HUD.tscn` 实例。

- [ ] **Step 6: 设置场景边界**

添加 `StaticBody2D` 子节点作为场景边界（左右两端各一个竖墙 + 上下各一个横墙），`CollisionShape2D` 用 RectangleShape2D，使其不可穿越。这些边界属于 layer 1 (world)。

- [ ] **Step 7: 保存场景**

保存为 `scenes/street_day.tscn`。

- [ ] **Step 8: 设置主场景**

在 `project.godot` 中设置 `run/main_scene="res://scenes/street_day.tscn"` 或直接右键 `street_day.tscn` → Set As Main Scene。

---

### Task 9: 运行验证

- [ ] **Step 1: 按 F5 运行游戏**

预期效果：
- 看到横向街道，两侧建筑，背景图
- WASD 移动玩家，角色面朝鼠标方向
- 点击鼠标左键射击，子弹沿瞄准方向飞行
- 子弹碰到墙壁或掩体消失
- 敌人检测到玩家后移动并射击
- 玩家/敌人受击时有闪红反馈
- HUD 显示血量和弹药
- 按 R 换弹，ProgressBar 显示换弹进度
- 玩家血量为 0 时停止操作

- [ ] **Step 2: 调试清单**

可能出现的问题及修复方向：
- 子弹飞出屏幕不消失 → 检查 Timer timeout 是否正确连接
- 敌人不射击 → 检查 shoot_timer 是否启动
- 碰撞不触发 → 检查 collision_mask 和 layer 设置
- 瞄准方向不对 → 检查 `look_at` 和 muzzle marker 位置
