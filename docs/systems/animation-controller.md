# AnimationController 动作管理系统

> 文件: `src/animation/AnimationController.gd`  
> 依赖: 无（独立 Node，只引用 AnimatedSprite2D）

## 职责

统一管理角色动画的播放、锁定、方向判断。角色脚本只管调用 `anim.play_shoot(dir)`，内部 stop/frame/lock 全封装。

## 接口

| 方法 | 参数 | 说明 |
|------|------|------|
| `play_shoot(dir)` | 方向 Vector2 | 强制重启动画+frame=0，记录开枪时间 |
| `play_walk(dir)` | 方向 Vector2 | 非锁定时播 walk_↑↓←→ |
| `play_idle()` | — | 5秒内开过枪播 idle_shoot，否则播 idle |
| `play_hit()` | — | 锁定动画，播 be_shot，0.1秒闪红后恢复，播完自动解锁 |
| `play_dead()` | — | 永久锁定，播 dead_*，不循环 |
| `update_facing(move, aim)` | 移动方向，瞄准方向 | 每帧调用，内部更新朝向 |
| `stop()` | — | 停止当前动画 |
| `is_locked()` | — | 是否锁定中 |
| `facing()` | — | 返回当前 L/R 朝向字符串 |
| `unlocked` | 信号 | be_shot 播完后触发 |

## 挂载方式

角色场景里加一个 `Node` 子节点，挂 `AnimationController.gd`，Inspector 里把 `sprite` 设到同级的 `AnimatedSprite2D` 节点。

```
Player (CharacterBody2D)
├── AnimationController  ← 挂脚本，sprite=NodePath("../AnimatedSprite2D")
├── AnimatedSprite2D
├── ...
```

## 内部状态

- `_locked` — `play_hit` 或 `play_dead` 后为 true，阻止其他动画
- `_last_shot_time` — 记录最近一次 `play_shoot` 的时间戳
- `_facing` — L/R 朝向（用于 shoot/idle_shoot/be_shot/dead 的后缀）
- `_facing_4dir` — 4向朝向（用于 idle 的后缀）

## 设计原则

- 动画名由 `动作_方向` 拼接（如 `shoot_left`、`walk_down`）
- SpriteFrames 里必须有对应的动画名
- `play_shoot` 每次都 stop+play+frame=0，保证枪火跟子弹同帧
- `play_hit` 自动锁→播完→解，调用方不用管
