# 项目核心脚本速查

| 文件 | 职责 | 关键入口 | ⚠️ 修改前必知 |
|:---|:---|:---|:---|
| `EnemyBase.gd` | 受击/死亡/掉落/射击执行/换弹/ShootLock仲裁 | `_shoot()`, `take_damage()`, `stun()`, `_start_reload()` | `_physics_process` 被 ChaseEnemy 覆盖；`take_damage` 被子类重写 |
| `ChaseEnemy.gd` | 四状态AI(巡逻/调查/追击/返回)/卡死脱困/喊话/投掷决策 | `_chase_update()`, `_physics_process()` | 覆盖了 EnemyBase 的 `_physics_process`；射击交给父类 `_shoot()`；`can_shoot` 只读 |
| `ShootController.gd` | 射击计时/fire_timer/burst/windup/stun倒计时 | `_process()` 倒计时, `stun()` | 不含 `can_shoot`（归 EnemyBase 位掩码管）；stun到期发 `stun_ended` 信号 |
| `ThrowableMechanics.gd` | 四种投掷物玩法（伤害/击退/致盲/灼烧/视野） | `setup()` → `_frag/_smoke/_flash/_molotov` | 纯逻辑无特效；由各 FX 场景在 `_ready()` 中调用 |
| `ThrowableBase.gd` | 投掷物飞行/弹跳/爆炸 | `throw_to()`, `_explode()` | 物理层，不涉及玩法伤害逻辑 |
| `Player.gd` | 主角移动/装备/捏瞬爆/预瞄抛物线 | `_throw_at()`, `_start_cooking()` | 投掷物入口（按住左键蓄力） |
| `ExplosionFX.gd` | 手雷粒子/闪光/震屏/音效 | `_ready()` | 调用 `ThrowableMechanics.setup("frag")` |
| `FlashFX.gd` | 闪光弹区域闪白/全屏闪白 | `_ready()` | 调用 `ThrowableMechanics.setup("flash")` |
| `QuestManager.gd` | 任务数据库/状态管理/进度追踪（Autoload） | `accept_quest()`, `complete_quest()`, `on_enemy_killed()`, `on_item_collected()`, `on_npc_talked()` | 内置 8 个任务；信号驱动 UI 刷新 |
| `QuestPopup.gd` | 任务接受/完成中央弹窗 | `show_accept()`, `show_complete()` | CanvasLayer layer=260；入场缩放淡入动画；`popup_closed` 信号 |
| `QuestTrackerUI.gd` | 右上角当前任务追踪面板 | `_refresh()` | CanvasLayer layer=120；监听 QuestManager 信号自动刷新 |
| `WeaponShopBoss.gd` | 武器店老板：对话/商店/任务 | `_show_main_menu()`, `_show_quest_dialog()` | 关联 quest: weapon_shop_trial, supply_shortage |
| `GangBoss.gd` | 黑老大：对话/商店/任务 | `_show_main_menu()`, `_show_quest_dialog()` | 关联 quest: gang_boss_initiation, strong_arm_tactics |
| `MercenaryInformant.gd` | 雇佣兵：对话/商店/任务/走开 | `_show_main_menu()`, `_show_quest_dialog()`, `_walk_away()` | 关联 quest: mercenary_intel, survival_instinct |
| `HostessBoss.gd` | 舞女郎：巡逻/对话/商店/任务 | `_show_main_menu()`, `_show_quest_dialog()` | 关联 quest: hostess_rumors |

## 任务系统速查

### 任务目标类型
| 类型 | 说明 | 触发方式 |
|:---|:---|:---|
| `kill` | 击杀指定 faction 的敌人 | `EnemyBase.die()` → `QuestManager.on_enemy_killed()` |
| `collect` | 收集指定 item_path 的物品 | `Player._try_add_item()` → `QuestManager.on_item_collected()` |
| `collect_ammo` | 收集任意弹药类物品 | 同上，通过 `_is_ammo_item()` 判断 |
| `talk_to` | 与指定 NPC 交谈 | 各 Boss `_start_interact()` → `QuestManager.on_npc_talked()` |
| `survive_raid` | 活过银行劫案 | BankRaidController 事件结束后调用 `on_survived_raid()` |

### 任务状态流转
```
available → (accept) → active → (all objectives done) → returnable → (complete) → completed
```

### NPC 菜单与任务集成
- NPC 主菜单动态生成：有可交任务显示"交任务"，有可接任务显示"任务"
- 接受任务 → QuestPopup 弹窗显示任务信息 + 奖励预览
- 完成任务 → NPC 完成对话 → QuestPopup 弹窗显示奖励 + 音效
- 同时只追踪一个活跃任务

## ShootLock 位掩码仲裁表

| 位 | 值 | 锁 | 谁上锁 | 谁解锁 |
|:---|:---|:---|:---|:---|
| 0 | 1 | STUNNED | `EnemyBase.stun()` | ShootController 倒计时到期 → `stun_ended` 信号 |
| 1 | 2 | RELOADING | `_start_reload()` | `await` 换弹完成 |
| 2 | 4 | FIRING | `_shoot()` | `await shoot_timer` 冷却结束 |
| 3 | 8 | HIT_STUNNED | `take_damage()` 击退 | `_stun_timer.timeout` → `_on_stun_end()` |
| 4 | 16 | DASHING | `_start_dash()` | `_process_dash()` 冲刺结束 |
| 5 | 32 | DYING | `die()` | 永不解锁 |

`can_shoot` = `_can_shoot_bits == 0`（所有位清零才能开枪），外部赋值被忽略。

## 碰撞层

| 层 | 值 | 用途 |
|:---|:---|:---|
| 1 | 1 | world |
| 2 | 2 | player |
| 3 | 4 | enemy |
| 4 | 8 | bullet |
| 5 | 16 | cover |
| 6 | 32 | hurtbox |

## 继承链

```
CharacterBody2D → EnemyBase → ChaseEnemy → GangEnemy / PoliceEnemy / SWAT / Mercenary
CharacterBody2D → Player
Node → ShootController
Node → ThrowableMechanics
```
