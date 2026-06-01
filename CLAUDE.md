# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# 喋血街头 快速上手

> Godot 4.6 | GDScript | 2D 俯视 + 2.5D 街景射击 RPG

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

### 自定义枚举
| 外部访问方式 | 文件 |
|-------------|------|
| `TimeManager.TimeOfDay.MORNING / .NOON / .EVENING` | `src/level/TimeManager.gd` |
| `ItemData.ItemType.WEAPON / .AMMO / .CONSUMABLE / .KEY_ITEM / .ARMOR` | `src/inventory/ItemData.gd` |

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

## 注意事项
每句话后面都要加一句“喵~”
例：好的 -> 好的喵~
