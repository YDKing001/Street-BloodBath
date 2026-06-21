# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# 喋血街头 快速上手

> Godot 4.6.2.stable.official.71f334935 | GDScript | 2D 俯视 + 2.5D 街景射击 RPG

## 项目概要

前警察被同僚追杀，利用帮派冲突掩护。像素风（NES调色板），横街走廊布局，三方混战（主角/帮派/警察），线性场景推进，非 roguelike。

## 碰撞层

| 层 | 值 | 用途 |
|----|-----|------|
| 1 | 1 | world |
| 2 | 2 | player |
| 3 | 4 | enemy |
| 4 | 8 | bullet |
| 5 | 16 | cover |
| 6 | 32 | hurtbox |

Player/Enemy CharacterBody2D 只与 world(1) 碰撞。Bullet mask=55 检测 world+player+enemy+cover+hurtbox。Cover layer=17, mask=0。

## 关键规则

- **物理回调中禁止** `set_physics_process(false)` / `add_child()` / `queue_free()` → 用 `call_deferred()`
- **子弹双打**：body_entered 跳过有 HurtBox 子节点的角色，只让 area_entered 处理伤害
- **动画统一**：所有角色用 `AnimationController` 节点，不内联动画逻辑
- **场景切换**：GameState Autoload 保存/恢复，切换前 `save_player()`，`_ready` 后 `apply_to_player()`
- **改代码**：sed 只做单行替换，多行改动用 Write/Edit 工具
- **解耦**：每个功能独立文件，不在已有文件里堆新逻辑
- **信号签名严格匹配**：Godot 4.x 信号 emit 和所有 connect 的方法，参数数量和类型必须完全一致。不匹配会报 Error 并中断后续信号链执行。改信号签名时，用 grep 搜所有 `.connect(` 和 `.emit(` 调用点，逐个对齐参数。如果某个回调不需要全部参数，声明时加默认值兼容
- **高物件遮挡用 Area2D + 透明**：2.5D 场景下电线杆、路灯等高物件与主角的遮挡，不用 y_sort/z_index 硬拼（单张图只有一个排序点，上下半截无法分开排）。方案：给物件挂 Area2D（collision_mask=2 检测主角），脚本里 `body_entered → sprite.modulate.a = 0.4`，`body_exited → 1.0`。碰撞体从物体顶部拉伸到底座以下，保证主角脚部碰撞体能踩进去。参考 `LampOcclusion.gd`。
- **初版视觉参数宁过勿欠**：新特效的宽度/颜色/持续时间/z_index/衰减速度，第一步先确保效果肉眼明显可见，确认功能正常后再微调数值。反面案例：枪线 1.5px 浅金线完全看不见、准心衰减 3.0 导致 0.08 秒归零看不出扩散
- **Bug 修复用冷却/触发循环**：与其在旧代码上打一次性补丁（如 `_has_barked` 只喊一次），不如重构为可循环的冷却/触发系统。反面案例：警察战斗喊话只喊一次，应改成 `_bark_cooldown` 周期性触发
- **修完检查冗余**：修完一个 bug 后，检查调用链上是否有其他函数做了同样的事（如 `_shoot()` 和 `_on_sound_heard()` 各自独立喊话），一并清理
- **关键系统集中控制、状态切换原子化**：如果一个系统的状态被多个脚本分散控制（如多个文件都在调用 `Input.set_mouse_mode`），必须重构为集中控制。提供统一的入口方法（如 `enter_ui_mode()` / `enter_game_mode()`），禁止外部直接操作内部状态。状态切换函数必须一次性完成所有相关操作（如同时处理准心可见性、系统光标模式、计时器状态），不允许出现"A改了但 B 没改"的中间态。反面案例：准心显示/隐藏经历了 10+ 轮修补仍未解决，根因是 Crosshair/Player/InventoryUI/LootPanel/PauseMenu/DeathScreen 六个文件各自独立操作光标和准心状态。
- **Bug 修复上限**：如果同一类 Bug 连续修复超过两次仍未解决，说明旧架构已无法支撑，应果断重写而非继续修补。反面案例：准心首次点击逻辑用补丁改了六轮，最终全量重写为 30 行极简状态机才解决。
- **遍历子节点不依赖顺序**：遍历 `get_children()` 找特定节点时，不要用 `get_child(0)` 或 `break` 取第一个。用节点名称、类型、`resource_path != ""` 等属性来区分。反面案例：`_spawn_wreckage` 用 `break` 取第一个 Sprite2D，TrafficCar 第一个是车辆贴图（正常），Cover_police 第一个是 DropShadow（影子当残骸，修了 N 轮才发现）。
- **车辆生成 margin 参考值**：TrafficManager._spawn_car 中 `spawn_x = cam_x ± half_w ± margin`。普通车/运钞车 `margin=200`，马克卡车 `margin=400`。遇到"某类型不生成"：先用强制生成（`cam_x ± 400`）验证贴图和 setup 正常，再调整 margin——太大不进视野、太小突然弹出。

## 脚本注释规则（铁律）
- 每个 `.gd` 文件最开头必须有注释块，说明：
  1. 脚本用途（一句话）
  2. 职责边界（管什么、不管什么）
  3. 继承关系（父类是谁、是否有子类）
  4. 关键状态变量的权威来源
  5. 已知耦合点（哪些函数被子类重写，修改时需要注意什么）
- 修改任何脚本前，**必须先用 Read 工具读取文件顶部的注释块**，理解脚本职责后再动手。
- 如果某个 Bug 反复修复超过 2 次仍未解决，**先读父子类的注释头**，确认职责分工。
- 新创建脚本时，**必须同时写好注释头**。

## 架构速查规则（铁律）
- 每次开始修改代码前，**必须先读取 `res://docs/PROJECT_QUICK_REFERENCE.md`**，理解各脚本的职责分工和耦合关系。
- 如果某脚本开头有 `# ============================================================` 注释块，必须先读取该注释块，确认职责边界后再修改。
- 如果某个 Bug 反复修复超过 2 次仍未解决，**先读速查表**，确认是否改错了文件。
- 新创建脚本时，必须同时：
  1. 写好标准化注释头（用途/职责/继承/注意事项）
  2. 更新速查表，追加一行

## 跨层机制开发规则（铁律）
- 涉及视觉/逻辑/AI三层的机制（如烟雾弹、闪光弹、燃烧瓶），**先在AI层写好完整的决策条件，再补其他层**，而不是反过来。
- 不要用一个变量管两种含义（如detect_range同时管巡逻发现距离和烟雾视野）。如果语义不同，用独立变量或明确注释。
- 信号+await组合在节点生命周期边界会丢，跨生命周期的等待用场景级Timer或独立节点管理。

## 全局缩进规则

- **GDScript**：1 个制表符（tab）缩进，禁止空格
- **JSON/CSV**：4 个空格缩进
- **禁止混合**：同一个文件里绝对不允许空格和制表符混用
- **改文件前先确认**：修改任何 .gd 文件前，必须先用 Read 工具读取文件开头 20 行，确认缩进字符（Tab 或空格）。插入代码时必须使用与上下文完全一致的缩进字符和层级。绝对不允许猜测缩进

## 文件编辑铁律

- **优先 Edit 工具**：始终先用 Edit 做修改
- **Edit 失败才用 Write**：GDScript 代码文件全量重写，不搞 patch。文档/提示词/E文 可多试几次 Edit，匹配不准换个 anchor 再试
- **严禁 sed 做代码插入**：`a\`、`c\`、`i\` 这些多行命令必出脏字符（`t` 前缀、缩进塌方、换行丢失）
- **sed 只允许**：`s/old/new/` 单行替换，且 old 必须用 `sed -n 'Np'` 先验证唯一匹配

## 代码写作铁律

- **引用任何常量、枚举、类名之前，必须先用 grep 或读文件确认它确实存在。不确定的不要写，宁可写注释标注 TODO，也不要凭空造名字。**
- **不确定就问我，别瞎猜**：参数值不对、功能不生效、行为不符合预期——不要反复改代码猜答案。先问我要什么值、什么表现、什么效果。尤其不要反复改魔法数字碰运气。

## 符号表（代码里定义的所有自定义符号）

### class_name（全局类型）
| 名称 | 文件 |
|------|------|
| `AnimationController` | `src/animation/AnimationController.gd` |
| `DialogueData` | `src/dialogue/DialogueData.gd` |
| `DialogueBubble` | `src/dialogue/DialogueBubble.gd` |
| `WeaponBase` | `src/weapons/WeaponBase.gd` |
| `ItemData` | `src/inventory/ItemData.gd` |
| `ShootController` | `src/enemies/components/ShootController.gd` |

### 自定义枚举
| 外部访问方式 | 文件 |
|-------------|------|
| `TimeManager.TimeOfDay.MORNING / .NOON / .EVENING` | `src/level/TimeManager.gd` |
| `ItemData.ItemType.WEAPON / .AMMO / .CONSUMABLE / .KEY_ITEM / .ARMOR` | `src/inventory/ItemData.gd` |
| `EnemyBase.ShootLock.STUNNED / .RELOADING / .FIRING / .HIT_STUNNED / .DASHING / .DYING` | `src/enemies/EnemyBase.gd` |

### 关键常量
| 常量 | 值 | 文件 |
|------|-----|------|
| `IDLE_HOLD` | `5.0` | `AnimationController.gd` |
| `SAVE_PATH` | `"user://save_data.cfg"` | `SaveManager.gd` |
| `TRAIL_LENGTH` | `12` | `Bullet.gd` |
| `TRAIL_COLOR` | `Color(0.98, 0.85, 0.2, 0.9)` | `Bullet.gd` |
| `RICOCHET_SPREAD` | `0.4` | `Bullet.gd` |
| `FOOTSTEP_INTERVAL` | `0.35` | `Player.gd` |
| `BACKPACK_SIZE` | `25` | `Player.gd` |
| `SOUNDS` | Dictionary (pistol/footstep/reload) | `AudioManager.gd` |

### AudioManager 音效名
- `"pistol"` — 枪声
- `"footstep"` — 脚步
- `"reload"` — 换弹
- `"jam1"` / `"jam2"` — 堵车鸣笛
- `"street"` — 街头环境音

### AnimationController 动画名前缀
- `shoot_` + 方向 — 射击（8向回退：4向回退：lr）
- `walk_` + 方向 — 行走（同上）
- `idle_` + 方向 — 站立（同上有 directional_idle 开关）
- `idle_shoot_` + lr — 持枪待命
- `be_shot_` + lr — 受击
- `dead_` + lr — 死亡
- `huandan_` + lr — 换弹
- `fangun_` + lr — 翻滚

8向命名后缀：`up / down / left / right / leftup / leftdown / rightup / rightdown`

## 核心架构

```
Autoload: GameState / TimeManager / SaveManager / AudioManager / SoundManager / DamageManager / LootManager
角色: Player.gd → AnimationController → AnimatedSprite2D → SpriteFrames(.tres)
敌人: EnemyBase → ChaseEnemy (四状态AI) → GangEnemy / PoliceEnemy
子弹: Bullet.gd (Area2D, body_entered + area_entered + ricochet)
车流: TrafficManager → TrafficCar (3车道/跟车/变道停车/行人碰撞)
背包: Player.gd._try_add_item → InventoryUI.gd / LootPanel.gd
对话: EnemyBase.interact() / CivilianNPC → DialogueBubble.gd (世界空间气泡)
声音事件: SoundManager.emit_sound → sound_heard 信号 → 敌人连锁反应
2.5D 场景: street_bc.tscn (y_sort_enabled=true 自动深度排序)
```

## 敌人架构速查
- EnemyBase.gd：受击/死亡/掉落/射击执行/换弹/状态仲裁（ShootLock 位掩码）
- ChaseEnemy.gd：AI状态机（巡逻/调查/追击/返回）+ 卡死脱困
- can_shoot 是只读属性，由 EnemyBase 的 ShootLock 位掩码仲裁
- 致盲 → stun() → ShootLock.STUNNED → can_shoot 自动变 false
- 新增锁定机制 → 在 ShootLock 枚举中加新位，不动其他代码
- EnemyBase._physics_process 包含基础追踪+射击逻辑，但 ChaseEnemy 类型敌人不走它（被子类 _chase_update 替代）
- 修改敌人行为前先读 `src/enemies/EnemyBase.gd` 和 `src/enemies/ChaseEnemy.gd` 顶部的注释头

## 文件结构

```
src/animation/AnimationController.gd  ← 8向动作系统 (class_name)
src/player/Player.gd                   ← 主角 (背包/装备/移动)
src/enemies/EnemyBase.gd               ← 敌人基类
src/enemies/ChaseEnemy.gd              ← 四状态AI (PATROL/INVESTIGATE/CHASE/RETURN)
src/enemies/GangEnemy.gd / PoliceEnemy.gd
src/bullets/Bullet.gd                  ← 子弹 (反弹/火花/拖尾)
src/weapons/Pistol.gd / WeaponBase.gd / GunFX.gd
src/audio/AudioManager.gd              ← 音效管理 (Autoload)
src/managers/SoundManager.gd           ← 声音事件 (Autoload)
src/level/GameState.gd / TimeManager.gd / TrafficManager.gd / TrafficCar.gd / Cover.tscn
src/ui/HUD.gd / PauseMenu.gd / DeathScreen.gd / MainMenu.gd
src/ui/InventoryUI.gd / LootPanel.gd / Crosshair.gd
src/save/SaveManager.gd / SaveShortcut.gd
src/inventory/ItemData.gd
src/dialogue/DialogueBubble.gd / DialogueData.gd
scenes/street_day.tscn / street_bc.tscn / slums.tscn / MainMenu.tscn
```

## 参考文档

- 完整状态、踩坑、动画命名 → `docs/project-status.md`
- 动作系统 API → `docs/systems/animation-controller.md`
- 背包 & 对话设计 → `docs/systems/inventory-and-dialogue.md`
- AI 提示词 → `docs/ai-prompts.md`
- 用户偏好 → `memory/MEMORY.md`
- 补充内容 → `CLAUDE_supplement.md`

## 步枪 / 自动武器开发规则（基于 AK / M4A1 开发经验）

### 射击机制

- 步枪是**自动武器**，按住鼠标左键应持续射击，而非单发点射。
- 射速由 `fire_rate` 控制（如 AK 0.15秒/发，M4 0.13秒/发），用 `Timer` 或 `_process` 累加 `delta` 实现。
- 散射率（`spread`）影响子弹散布：AK 散射 0.1，M4 散射 0.05，手枪散射 0。
- 子弹速度：步枪 1500，手枪 1200。

### 换弹机制（弹匣式）

- 换弹是一次性动作：拔弹匣 → 插弹匣 → 拉枪机，整个动画播完才完成换弹。
- 换弹动画**不循环**，播完停在最后一帧，等待下次换弹或开火。
- 换弹期间禁止射击：`is_reloading = true` 时，`shoot()` 直接 `return`。
- 换弹结束信号 `animation_finished` 触发：`is_reloading = false`，`current_ammo = max_ammo`，备弹扣减对应数量。
- 弹匣容量：AK/M4 为 30 发，手枪 7 发，霰弹枪 6 发。

### 弹药管理

- 每种步枪使用**独立弹药类型**：
  - AK：`AMMO_AK`（7.62×39），UI 图标 `AKbullt.png`，弹头 `AKbulletHead.png`
  - M4A1：`AMMO_M4A1`（5.56×45），UI 图标 `M4bullt.png`，弹头 `M4bulletHead.png`
  - 两种弹药**不共用**，背包各自独立存放，每组最多 30 发。
- 弹药箱拾取补充对应弹药类型，不可跨类型补充。
- 武器 UI 图标和弹药 UI 图标是**不同素材**，不要混淆。

### 特效复用

- 步枪之间的枪口火焰、屏幕震动、枪口火光、弹壳抛出逻辑**完全一致**，只在参数上有差异（如 M4 射速稍快、伤害稍低）。
- 新步枪可以直接复制 AK 脚本，只替换资源路径和微调数值，不用重写特效系统。
- 子弹反弹概率统一为 30%，反弹时火花粒子和音效正常播放（特效在概率判断之前执行）。

### 动画方向

- 手绘 4 方向：DOWN / UP / RIGHT / DOWN-RIGHT
- 镜像得另外 4 方向：LEFT → 播 RIGHT 动画 + `flip_h = true`；DOWN-LEFT → 播 DOWN-RIGHT 动画 + `flip_h = true`；UP-LEFT → 播 UP-RIGHT 动画 + `flip_h = true`
- 回退链：精确匹配 → 镜像(flip_h) → 近似(右上→上) → 左右回退
- 换弹动画按 4 方向独立手绘，不走镜像。

### 数值配置模板

| 参数 | AK | M4A1 | 手枪 | 霰弹枪 |
|:---|:---|:---|:---|:---|
| 伤害 | 50 | 45 | 20 | 10×10 |
| 射速 | 0.15 | 0.13 | 0.3 | 0.5 |
| 散射率 | 0.1 | 0.05 | 0 | 0.15 |
| 子弹速度 | 1500 | 1500 | 1200 | 1200 |
| 弹容量 | 30 | 30 | 7 | 6 |

## 霰弹枪 / 多弹丸武器开发规则（2026-06-06 踩坑总结）

### 伤害判定

- 使用 `intersect_ray` + `collide_with_areas = true` + `collision_mask = 32`（HurtBox/HeadBox 层）。
- `collide_with_bodies = false`，不检测物理体。
- 先循环累加命中次数，再一次性 `take_damage(hits × 单发伤害)`，避免第一发击杀后 `is_dying` 挡住后续伤害。
- 射线排除玩家自身（`query.exclude = [player_node]`）。
- 射线长度建议 200 像素。
- 霰弹枪必须广播枪声（`_broadcast_gunshot()`），让周围敌人进入战斗。

### 换弹状态机（逐发装填）

- `SpriteFrames` 中**关闭循环**（loop = false），代码手动控制循环。
- 每装填一发子弹：动画播完一个循环 → 弹仓+1，备弹-1 → 发射信号。
- 换弹结束条件：弹仓满 或 备弹耗尽。
- **中断换弹**：`stop_reload()` 后**不要 return**，直接进入射击逻辑，确保中断后能立即开火。
- `shoot()` 入口顺序：
  1. `is_reloading` → `stop_reload()`（不 return）
  2. `can_shoot` → false 则 return
  3. `current_ammo == 0` → `start_reload()`
  4. 开火

### GDScript 类型推断

- Godot 4.x 要求变量类型可推断。如果编译报错 `Cannot infer the type`，显式声明类型：
  - `var collider: Node2D = result.collider`
  - `var enemy: Node2D` 然后分别赋值，避免三元表达式类型混合。
- `:=` 可以用于简单推断，但复杂表达式推荐显式类型。

### 文件修改范围

新武器需要修改的文件：
- `WeaponXXX.gd`（武器脚本）
- `weapon_xxx.tres`（武器配置，含 script_path）
- `xxx_ammo.tres`（弹药 ItemData）
- `XxxAmmoCrate.tscn/.gd`（测试弹药箱）
- `WorldWeapon_XXX.tscn`（场景悬浮武器）
- `Player.gd`（`_equip_weapon` 按 script_path 加载）
- `AudioManager.gd`（注册新音效）
- `AnimationController.gd`（`anim.contains(“reload”)` 普适匹配）

## Godot CLI 配置

Godot 可执行文件路径：`C:\Users\liuzh\Downloads\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64.exe`

以后所有 `--headless` 验证命令使用 PowerShell 完整路径：

```powershell
& “C:\Users\liuzh\Downloads\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64.exe” --headless --path “D:\GodotStudy\game-001” --quit
```

## 🔴 铁律：三步验证法（每次改代码后必须执行）

由于 Claude 无法看到 Godot 编辑器”调试器”面板的错误，所有排查以日志文件为准。每次修改代码后，必须执行以下流程：

**Step 1 — Run**：用 Godot CLI 运行项目，触发可能的错误。

```powershell
& “C:\Users\liuzh\Downloads\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64.exe” --headless --path “D:\GodotStudy\game-001” --quit
```

**Step 2 — Read**：读取日志文件。`file_logging/log_path` 将全部输出（错误、警告、print）写入 `%APPDATA%\Godot\app_userdata\StreetBloodbath\logs\godot.log`。

```powershell
Get-Content “$env:APPDATA\Godot\app_userdata\StreetBloodbath\logs\godot.log” -Tail 100 | Select-String -Pattern “ERROR|WARNING|SCRIPT ERROR|Parse Error”
```

**Step 3 — Fix**：分析日志中的 ERROR 和 WARNING，修复代码后重新从 Step 1 开始，直到日志无错误。

> 日志配置已写入 `project.godot`：`file_logging/enable_file_logging=true`，`file_logging/log_path=”user://logs/game.log”`。Godot 编辑器输出面板和调试器的所有信息（错误、警告、print）会同步写入此文件。

## 注意事项
每句话后面都要加一句”喵~”
例：好的 -> 好的喵~
