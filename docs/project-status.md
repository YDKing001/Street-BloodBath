# 《喋血街头》项目状态与踩坑记录

> 更新日期：2026-05-14  
> 引擎：Godot 4.6 | 语言：GDScript | 类型：2D 斜45度俯视射击 RPG

---

## 一、当前进度

### 核心玩法 ✅ 可用
主菜单 → 街头战斗 → 捡钱 → 进商店 → 切贫民窟 → 存档/读档 → 死亡重来。完整原型跑通。

### 模块进度

| 模块 | 进度 | 说明 |
|------|------|------|
| 战斗系统 | 90% | 射掩体/HurtBox/阵营三方混战/死亡 |
| 动画系统 | 80% | AnimationController 封装，4方向 SpriteFrames |
| 角色 | 70% | 主角/帮派/警察 有动画帧，缺细节 |
| 地图场景 | 60% | 街头/贫民窟背景图，缺物件 |
| 经济商店 | 70% | 捡钱/武器店买卖 |
| 存档 | 70% | ESC菜单/保存/读取 |
| 时间系统 | 50% | 流逝正常，缺时段联动刷敌 |
| 对话系统 | 50% | DialogueData/DialogueUI 框架好，缺内容 |
| 建筑内部 | 30% | 三个空壳场景 |
| 音效 | 0% | |
| 剧情/关卡 | 0% | |

**整体约 50-55%。**

---

## 二、碰撞层系统

### 层定义

| 层 | 值 | 用途 |
|----|-----|------|
| 1 | 1 | world（墙壁/地面/边界） |
| 2 | 2 | player（角色移动体） |
| 3 | 4 | enemy（敌人移动体） |
| 4 | 8 | bullet（子弹） |
| 5 | 16 | cover（掩体） |
| 6 | 32 | hurtbox（受击检测） |

### 各节点 layer/mask

| 节点 | layer | mask | 说明 |
|------|-------|------|------|
| Player CharacterBody2D | 2 | 1 | 只与 world 碰撞 |
| Player HurtBox Area2D | 32 | 8 | 只被 bullet 检测 |
| Enemy CharacterBody2D | 4 | 1 | 只与 world 碰撞 |
| Enemy HurtBox Area2D | 32 | 8 | 只被 bullet 检测 |
| Bullet Area2D | 8 | 55 | 检测 world+player+enemy+cover+hurtbox |
| Cover StaticBody2D | 17 | 0 | 在 world(1)+cover(16) 层，不检测任何 |

### 碰撞坑

- Cover 实例本地覆盖 `collision_layer=16`，盖掉模板的 17 → 车能被穿过
- Bullet mask 没包含 HurtBox 层 → 受击不触发
- body_entered 和 area_entered 双打 → 子弹命中扣两次血。修复：body_entered 跳过有 HurtBox 子节点的角色
- 死亡后尸体吸子弹 → die() 里立即 `collision_layer=0` + `$HurtBox.monitoring=false`，同步生效不等 deferred
- 物理回调里不能同步 `CollisionShape2D.disabled=true` 或 `HurtBox.monitoring=false` → 用 `set_deferred("disabled", true)` / `set_deferred("monitoring", false)`
- **不要 queue_free HurtBox** — 尸体删了 HurtBox 后，body_entered 跳过检查失效，子弹掉到 take_damage 分支被吃掉
- 死亡清理四件套：`collision_layer=0` + `collision_mask=0` + `HurtBox.monitoring=false` + `CollisionShape2D.disabled=true`（后两个 set_deferred）

### HurtBox vs Collider 定位

| 组件 | 用途 | 大小 | 死亡处理 |
|------|------|------|----------|
| CharacterBody2D + CollisionShape2D | 移动碰撞（脚下一小块） | 小，只防穿墙 | layer=0, mask=0, shape.disabled=true |
| HurtBox (Area2D) | 伤害检测（大块区域） | 大，便于命中判定 | monitoring=false（不删节点） |

### 子弹命中流程

```
body_entered → boundary组? → 销毁
            → cover组? → 反弹
            → 有HurtBox? → 跳过（area_entered处理）
            → 有take_damage? → _hit_character → 命中销毁
            → 其余世界 → 反弹

area_entered → cover_hitbox? → 反弹
            → 父节点有take_damage? → _hit_character → 命中销毁

_hit_character: collision_layer==0 → 穿透（已死）；同阵营 → 穿透
```

### 子弹反弹规则

- 掩体车、建筑墙面 → 反弹一次，带火花
- 地图边界（boundary 组）→ 直接销毁，不反弹
- 反弹方向 = 反向 + 随机偏转 ±23°

---

## 三、场景切换

### 持久化方案

`GameState` Autoload 存储血量/金钱/武器/quest_flags，场景切换前 `save_player()`，新场景 `_ready` 时 `apply_to_player()`。

### 遇到的坑

- 血量满血假象：HUD 初始化时显示 .tscn 硬编码值，没读实际 GameState。修复：`_ready` 里手动 `_on_health_changed(player.health, player.max_health)`
- 项目打不开：`.godot/uid_cache.bin` 过期 → 删除缓存
- 贴图不更新：残留 `.import` 文件 → 删除让 Godot 重导
- `.tscn` 被编辑器暗改：去掉默认值、重排 id、加 uid

---

## 四、动画系统演变

### 第一阶段：散落在 Player/Enemy 里

`sprite.play()`、方向判断、锁定逻辑全部内联。改一个方向要动两处，容易不一致。

### 第二阶段：抽出 AnimationController

独立 `Node` 子节点，挂载到角色上。接口：

```gdscript
anim.play_shoot(dir)   # stop+play+frame=0
anim.play_walk(dir)    # 4向行走
anim.play_idle()       # 自动判定 idle/idle_shoot
anim.play_hit()        # be_shot + 锁
anim.play_dead()       # dead + 永久锁
anim.update_facing()   # 每帧更新朝向
```

### 遇到的坑

- `@export var sprite: AnimatedSprite2D` + NodePath 解析失败 → 改成 `@onready var sprite = $"../AnimatedSprite2D"` 硬取
- `class_name` 忘加 → `Could not find type`
- 敌人只有 `idle` 无方向 → 加 `directional_idle: bool` 开关
- 开枪动画没播完就被 idle 覆盖 → `play_shoot` 里加 `sprite.stop()` + `sprite.frame = 0`
- `set_physics_process(false)` 在物理回调里同步调用 → 改用 `call_deferred`

---

## 五、Sed 操作准则

### 只做单行替换

```bash
sed -i 's/old_var/new_var/' file.gd
```

### 不做多行操作

`a\`（追加）、`c\`（替换块）、带缩进匹配的替换——必出脏字符（`t` 前缀、缩进塌方、换行丢失）。

### 多行改动用 Write 重写

文件不长时，Write 整个文件比 sed 多行快得多，不会残留脏字符。

### Edit 工具匹配唯一短内容

不匹配整段代码，只匹配那一行独有的字符串。不碰缩进相关的上下文。

---

## 六、Godot 编辑器特性

| 行为 | 后果 | 应对 |
|------|------|------|
| 保存场景去掉默认值 | `collision_layer=1` 消失 | 实例化时确认 layer |
| 重排 ext_resource id | scene 文件 diff 巨大 | 不算 bug，接受 |
| 自动加 uid/unique_id | 场景文件被改 | 改完必须重开编辑器验证 |
| 节点被拖到别的父节点下 | HurtTimer 跑去 MuzzleMarker 底下 | 脚本 `$HurtTimer` 找不到 → 空指针 |
| 实例本地属性覆盖模板 | Cover 的 layer 被改 | Revert to Base 拉回模板值 |
| MP3/WAV "no resource loaders" | 新加的音效/贴图不认 | 关 Godot → 删 .godot → 重开 |
| 贴图移到新文件夹 | .tres/.tscn 里旧路径断裂，项目打不开 | `grep` 全局搜旧路径，sed 批量替换所有 `.tscn` 和 `.tres` |
| CollisionPolygon2D 难编辑 | 2D 视口选不中、无"编辑多边形"按钮 | 场景树面板里点节点 → 视口顶点直接拖；矩形用 CollisionShape2D 更方便 |
| UID 过期报警 | 贴图移到新文件夹后 .tscn 里 UID 失效，控制台刷屏警告 | 删掉 `ext_resource` 行里的 `uid="uid://..."`，Godot 改走路径查找，下次保存自动分配新 UID |
| 文件可在 VS Code 里改 | `.tscn` 路径在编辑器可视化界面看不到 | 右键 .tscn → Open With → Text Editor，搜 `pixel sprite/actor/` 批量换路径 |
| GDScript 参数遮蔽警告 | `func play(name: String)` 其中 `name` 与 `Node.name` 冲突 | 参数改名，比如 `sfx` |
| 整数除法警告 | `int_var / 60` 被当成整数除法 | 改成 `int(floor(int_var / 60.0))` |

## 十一、AI 寻路实践

### NavigationAgent2D 方案（失败）

尝试流程：给场景加 `NavigationRegion2D` → 写 `NavBaker.gd` 从碰撞体生成 NavMesh → 给敌人加 `NavigationAgent2D` → EnemyBase 调 `get_next_path_position()` 寻路。

遇到的坑：
- `NavigationPolygon.OUTLINE_TYPE_HOLE` 不存在（Godot 4.6 API 变更）
- `NavigationPolygon.make_polygons()` 不存在
- 运行时 `NavigationServer2D.bake_from_source_geometry_data()` 生成 0 个 polygon
- `@tool` 脚本 `_ready()` / `_enter_tree()` 编辑器触发不稳定
- 最终用 `NavigationMeshSourceGeometryData2D` + `bake` 生成了 3 个 polygon，但敌人原地抽搐不移动

结论：Godot 4 的代码化 NavMesh 方案不够成熟，2D 小场景不值得折腾。

### 射线视线方案（当前）

用 `PhysicsRayQueryParameters2D` 射一条 ray 到目标，判断是否有世界层碰撞体遮挡。
- 能看到 → 开枪
- 看不到 → 朝目标方向移动（`move_and_slide` 自带贴墙滑行）
- 前方有障碍 → 侧移绕开（方向锁 30 帧防抽搐）
- 子弹反弹（没打中人）→ `_on_shot_missed` 强制朝目标移动 0.5 秒

不依赖 NavMesh，纯射线 + 方向锁，简单稳定。

---

## 七、物理回调限制

`_physics_process`、`area_entered`、`body_entered` 的回调链中不能同步操作物理节点。

错误示例：
```gdscript
func die():
    set_physics_process(false)   # ❌ 在 area_entered 回调链中
    add_child(loot)               # ❌
    queue_free()                  # ❌
```

修复：
```gdscript
func die():
    call_deferred("_cleanup")   # ✅ 延迟到下一帧

func _cleanup():
    set_physics_process(false)
    add_child(loot)
    queue_free()
```

---

## 八、AI 美术生成

| 坑 | 表现 | 解决 |
|----|------|------|
| AI 生成整幅插画 | 不是序列帧，无透明间隙 | 用品红（RGB 255,0,255）纯色背景 + 逐帧分开要 |
| 透明背景做不出来 | AI 给灰色/杂色底色 | 用品红兜底，Pixelorama 魔法棒抠 |
| 帧间过渡色 | 抠完边缘有粉色半透明残渣 | 选区扩展 1-2px 二次 Delete |
| 风格不统一 | 每张图色调/比例不同 | 同一对话给旧图当参考 + 固定 seed |
| 不生成指定帧数 | 每行帧数随机 | 提示词逐帧描述动作差异 |
| 同手同脚 | 行走帧手脚同侧 | 提示词加入"左臂前摆时右腿向前"的力学描述 |
| 比例不对 | 角色 192×196 太大 | Godot 里 Sprite scale 调到 0.35 |

### 品红抠图流程

1. AI 出图 → 品红背景
2. Pixelorama 打开
3. 魔法棒 → 容差 20-30 → 点品红区域 → Delete
4. 选择 → 扩展 1px → Delete 再按一次清边缘
5. 导出透明 PNG

### 精灵表规格

- 单帧：192×196 或 256×260
- 帧间间隔：4px 品红
- 排列：4×4 网格（16帧/张）
- 角色 scale：0.35（Godot 里显示约 67×69px）

---

## 九、项目文件结构

```
src/
├── animation/AnimationController.gd   ← 动作系统
├── player/Player.gd + Player.tscn
├── enemies/EnemyBase.gd + GangEnemy/PoliceEnemy
├── weapons/WeaponBase.gd + Pistol.gd
├── bullets/Bullet.gd + Bullet.tscn
├── dialogue/DialogueData.gd + DialogueUI + DialogueTrigger
├── npc/CivilianNPC.gd + .tscn
├── level/TimeManager.gd + GameState.gd + RegionSwitch.gd +
│         InteriorEntrance.gd + LootDrop.gd + BloodDecal.tscn + Cover.tscn
├── ui/HUD.gd + PauseMenu.gd + DeathScreen.gd + MainMenu.gd + ShopUI.gd
├── shop/ShopUI.gd + ShopTrigger.gd
└── save/SaveManager.gd

scenes/
├── MainMenu.tscn + street_day.tscn + slums.tscn
├── interiors/police_station + gang_den + shop_interior
└── test.tscn（调试用）

resources/player_sprite_frames.tres + weapon_pistol.tres

assets/sprites/player2/ + blood_pool.png + wall_*/arrow_*/shop_*/police_*/gang_*

pixel sprite/all map/street01.png + slum01.png
pixel sprite/actor/player1-3.png + bang1-4.png + police1-2.png
pixel sprite/wupin/black_car.png
```

---

## 十、动画命名表

所有角色 SpriteFrames 必须包含：

| 动画名 | 说明 |
|--------|------|
| `idle` 或 `idle_down/left/right` | 站立 |
| `idle_shoot_left/right` | 持枪待命 |
| `walk_down/up/left/right` | 行走 |
| `shoot_left/right` | 射击 |
| `be_shot_left/right` | 受击 |
| `dead_left/right` | 死亡 |
