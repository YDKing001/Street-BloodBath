# CLAUDE.md — 喋血街头 快速上手

> Godot 4.6 | GDScript | 2D 斜45度俯视射击 RPG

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

## 核心架构

```
Autoload: GameState / TimeManager / SaveManager
角色: Player.gd → AnimationController → AnimatedSprite2D
敌人: EnemyBase.gd → AnimationController → AnimatedSprite2D
子弹: Bullet.gd (Area2D, body_entered + area_entered)
```

## 文件结构

```
src/animation/AnimationController.gd  ← 动作系统 (class_name)
src/player/Player.gd                   ← 主角 (~110行)
src/enemies/EnemyBase.gd               ← 敌人基类
src/bullets/Bullet.gd                  ← 子弹
src/level/GameState.gd / TimeManager.gd / Cover.tscn
src/ui/HUD.gd / PauseMenu.gd / DeathScreen.gd / MainMenu.gd
src/save/SaveManager.gd
src/dialogue/DialogueUI.gd / DialogueData.gd
src/shop/ShopUI.gd
scenes/street_day.tscn / slums.tscn / MainMenu.tscn
```

## 参考文档

- 完整状态、踩坑、动画命名 → `docs/project-status.md`
- 动作系统 API → `docs/systems/animation-controller.md`
- AI 提示词 → `docs/ai-prompts.md`
- 用户偏好 → `memory/MEMORY.md`（解耦/sed规则/agent流程）
