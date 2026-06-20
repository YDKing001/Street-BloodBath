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
