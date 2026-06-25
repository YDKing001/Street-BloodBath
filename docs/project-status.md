# 《喋血街头》项目状态与踩坑记录

> 更新日期：2026-06-25  
> 引擎：Godot 4.6.2 | 语言：GDScript | 类型：2D 俯视 + 2.5D 街景射击 RPG  
> 阶段：**Alpha** — 交易NPC/银行劫案/死亡界面/主菜单全面升级

---

## 〇、项目愿景

### 核心灵感来源

| 游戏 | 借鉴方向 |
|------|----------|
| Beat Cop | 街区命名、城市切换概念 |
| 迈阿密热线 | 枪械手感、快节奏战斗、俯视视角 |
| 这是我的战争 | 时间段系统、生存要素 |
| 王国两位君主 | 载具去下个城市 + 招人 + 带人回来大决战、城市=岛各有特色 |

### 总体结构

```
序章：毒贩中心外发现腐败 → 被夜袭(分支) → 反击 → 主街巷战 → 直升机逃离
  ↓
第二章：第二个城市（新机制、新挑战）
  ↓
第三章：第三个城市
  ↓
  ... 招募人手、积累资源 ...
  ↓
最终章：带着队伍杀回，大决战
```

每个城市/街区各有一种特色机制（类似王国每个岛有不同挑战）。

### 当前主街设定

现在的主街（暂时叫这个名字，会改成州/城市名）是序章第五幕巷战的主舞台。主角的家也在主街，单人独居（便于剧情推进）。主角和队友是在**毒贩中心外**执行任务时发现局长与毒贩交易的机密文件，不是在主街上发现的。

---

## 一、当前进度

### 核心玩法 ✅ 可用
主菜单 → 街头战斗 → 捡钱 → 进商店 → 切贫民窟 → 存档/读档 → 死亡重来。完整原型跑通。

### 模块进度

| 模块 | 进度 | 说明 |
|------|------|------|
| 战斗系统 | 90% | 子弹反弹/掩体/HurtBox/三方混战/死亡清理 |
| 动画系统 | 85% | AnimationController 8向封装，换弹/翻滚动画 |
| 角色 | 75% | 主角/帮派/警察 8向帧，换弹/翻滚动画 |
| 地图场景 | 65% | 街头/贫民窟背景图，建筑碰撞多边形，车遮挡半透明 |
| 背包系统 | 70% | ItemData/25格/装备槽/LootPanel搜刮/双击使用/敌人掉包 |
| 对话系统 | 70% | DialogueBubble 世界气泡/按E推进/CivilianNPC状态机 |
| 搜刮系统 | 70% | LootPanel左右分屏/单击拾取/美元直接加钱/护甲耐久实时 |
| 伤害数字 | 80% | FloatingDamageNumber+DmageManager/canvas_transform转换 |
| 护甲系统 | 85% | 头/身分部位减伤（30%/60%）/护甲值消耗/碎甲卸下/HUD实时/品质色 |
| 经济商店 | 70% | 捡钱/武器店买卖 |
| 存档 | 80% | ESC菜单/保存读取/武器弹药护甲跨场景恢复 |
| 音效 | 40% | AudioManager/手枪脚步换弹/reload音效 |
| 敌人AI | 88% | 四状态机/射线视线/侧移绕障/方向锁/换弹/翻滚/掉包/爆头/中立对话/三类新敌人 |
| 准心系统 | 90% | 动态扩散/累加衰减/开枪扩散停火恢复 |
| 枪线特效 | 90% | 2px亮金线从枪口瞬间画出/独立GunFX解耦 |
| 声音事件 | 80% | SoundManager全局信号/emit_sound/连锁反应 |
| 对话系统 | 80% | 2秒自动推进/空格跳过/敌人E键对话/面朝主角 |
| 交通系统 | 80% | 车流/行人检测刹车/堵车鸣笛/警车枪声响应/下车警察/y_sort分层 |
| 地图场景 | 75% | 2.5D BeatCop风格街景/street_bc新场景/双向传送 |
| 存档系统 | 85% | 多槽位/场景路径/玩家位置/敌人状态/时间戳 |
| 时间系统 | 70% | 流逝/昼夜滤镜/动态灯光/车头灯/可视滑块 |
| 建筑内部 | 30% | 三个空壳场景 |
| 拾取弹窗 | 85% | 双弹窗(中央大+右下小)/队列管理/首次追踪/品质渐变 |
| 车辆系统 | 85% | 视野外生成/敌人推不动/警车响应 |
| 丢弃交互 | 85% | X 键独立丢弃，E 键保留交互 |
| 剧情/关卡 | 20% | 序章完整剧本设计完成，待实现分支对话和过场 |

**整体约 80%。**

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
| Enemy HeadBox Area2D | 32 | 8 | 头部受击，命中伤害×2 |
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
├── ui/HUD.gd + PauseMenu.gd + DeathScreen.gd + MainMenu.gd + ShopUI.gd +
│         Crosshair.gd + InventoryUI.gd + LootPanel.gd + RareItemPopup.gd +
│         CommonItemPopup.gd
├── managers/NotificationManager.gd + SoundManager.gd + LockOnManager.gd
├── shop/ShopUI.gd + ShopTrigger.gd
└── save/SaveManager.gd + SaveShortcut.gd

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
| `huandan_left/right` | 换弹 |
| `fangun_left/right` | 翻滚 |

8向命名后缀：`up / down / left / right / leftup / leftdown / rightup / rightdown`

## 十一、AI 寻路探索

### 方案一：NavigationAgent2D（失败）

用 NavigationRegion2D + NavBaker.gd 从碰撞体生成 NavMesh，EnemyBase 调 `get_next_path_position()` 寻路。
- `NavigationPolygon.OUTLINE_TYPE_HOLE` / `make_polygons()` 不存在（API 变更）
- `NavigationServer2D.bake_from_source_geometry_data()` 生成 0 个 polygon
- `@tool` 脚本 `_ready()`/`_enter_tree()` 编辑器触发不稳定
- 最终生成了 3 个 polygon，但敌人原地抽搐不移动
- **结论：Godot 4 代码化 NavMesh 不成熟，2D 小场景不值得**

### 方案二：射线视线 + 绕障（当前方案）

- `PhysicsRayQueryParameters2D` 射线到目标 → 能看到开枪，看不到移动
- 前方有障碍 → 侧移绕开，**方向锁 30 帧防抽搐**
- 子弹反弹（没打中人）→ `_on_shot_missed` 强制朝目标移动 0.5 秒

不依赖 NavMesh，纯射线 + 方向锁，简单稳定。

## 十二、背包/装备系统踩坑

### 符号引用
- `ItemData.ItemType.WEAPON` 不能写成 `ItemData.WEAPON`，枚举需完整路径
- `SIZE_EXPAND_FILL` / `HORIZONTAL_ALIGNMENT_CENTER` 在 CanvasLayer 子类不可用，用数字 `3` / `1` 代替

### sed 污染
- `sed a\` 插入代码必出 `t` 前缀脏字符，严格禁止
- 多行修改用 Edit 工具，Edit 失败直接 Write 全量重写

### 武器空弹 + 背包换弹
- 开局 weapon = null，HUD `_ready()` 里 `player.weapon` 为空 → 信号未连接
- 改为监听 `equipment_changed`，装备/卸下时重连弹药信号
- 换弹消耗背包弹药：Pistol 里 `ammo_supplier._take_ammo(needed)` → Player 搜背包扣 AMMO 物品

### 道具占位图标
- InventoryUI 无 icon 时自动生成彩色方块（武器灰蓝、弹药黄铜、食物绿、护甲蓝）
- 用 `Image.create()` + `ImageTexture.create_from_image()` 生成程序化纹理

## 十三、碰撞遮挡 & 渲染层级

- 车遮挡：CoverOcclusion.gd — 角色走进车后方时车变半透明（alpha 0.4）
- 血贴图：`y_sort_enabled = false` + `z_index = -1`，永不参与排序，始终在地面
- 车 y_sort 自动排：删掉 `z_index = 1`，靠 Y 坐标自动判前后
- `offset = Vector2(0, 18)` 下移车贴图使排序点靠车身中心

## 十四、伤害数字系统

- `FloatingDamageNumber.gd/tscn` — Label + Tween，上浮 60px + 淡出 0.6 秒
- `DamageManager.gd` — Autoload，世界坐标→屏幕坐标转换，加到 HUD CanvasLayer
- 坐标坑：`get_screen_center_position()` 受 Camera2D 拖拽边距影响，最终用 `get_canvas_transform()` 一步到位
- GridContainer 里 TextureRect 禁用锚点，手动设 `position` + `size`，否则尺寸被每帧重置

## 十五、护甲/背包/搜刮系统

### 护甲
- ItemData 加 `durability`（耐久），helmet_basic.tres：armor=30, durability=80
- 减伤公式：`actual = ceil(damage * (1 - armor/100))`，耐久扣原始伤害值
- 耐久归零自动碎甲，HUD + InventoryUI 实时显示耐久

### 敌人掉包
- EnemyLootBag.gd 重写：E 键交互，不再自动拾取
- 掉包内容：美元（dollar_UI.png）、手枪、5-30 发子弹
- 帮派/警察用不同背包贴图（bang_bag.png / police_bag.png）
- 美元直接加钱不走背包格子

### LootPanel 搜刮面板
- 新建 `LootPanel.tscn/gd`，不修改 InventoryUI
- 左半边：玩家背包 GridContainer，右半边：战利品格 GridContainer
- 单击战利品→转移，关闭保留未取走物品
- 保留 InventoryUI 风格（深色圆角面板）

### 双击使用物品
- InventoryUI + ContainerUI：0.3 秒内同格双击 + 鼠标移动 <10px → 直接使用
- `_process(delta)` 倒计时，不用 Timer

### 数量选择弹窗（已移除）
- 尝试过 SpinBox + 确定/取消按钮 → 用户要求双击更流畅，已移除

## 十六、跨场景装备保存

- GameState 新增保存/恢复：equipment["weapon"]、current_ammo、player_armor、helmet_durability
- `apply_to_player` 自动调用 `_equip_weapon` 恢复枪械
- 修复了切场景丢枪问题

## 十七、敌人 AI 射线检测系统

### 视线检测

`EnemyBase._has_line_of_sight(dir, dist)` — 用 `PhysicsRayQueryParameters2D` 从敌人位置射到目标。返回 true 表示能直接看到目标。

```
射程内 + can_shoot + can_see → 开枪
射程内 + not can_see → 朝目标移动绕障
射程外 → 导航式追击
```

### 前方障碍检测

`EnemyBase._blocked_ahead(dir)` — 50px 短射线探测前方是否有墙。被挡时切换侧移方向。

### 绕障移动

- 前方有障碍 → 试左侧/右侧 → 都被挡 → 后退
- **方向锁 30 帧**：选定一个侧移方向后锁定 0.5 秒，不每帧翻来翻去
- `_lock_move_dir` + `_lock_move_frames` 实现

### 子弹反弹反馈

子弹打中墙 → `_try_ricochet()` → 通知 `shooter._on_shot_missed()` → `_charge_frames = 30` → 强制朝目标移动，打破"傻打车"循环

## 十八、对话气泡系统

### 架构

```
CivilianNPC (CharacterBody2D)
  └── DialogueBubble (Node2D, z_index=10)
        └── BubbleText (Label)
```

气泡是世界空间节点，挂在 NPC 子节点下，自动跟随 NPC 移动。不暂停游戏。

### DialogueBubble.gd API

| 方法 | 说明 |
|------|------|
| `start(lines: Array, npc: Node2D)` | 启动对话，显示第一句 |
| `advance()` | 推进到下一句，全部播完自动 queue_free |
| `show_line(index)` | 设 label.text，重算气泡尺寸，`queue_redraw()` |

### 视觉效果

- `_draw()` 用 `StyleBoxFlat` 画圆角矩形 + 底部三角箭头
- 文字自动换行，气泡宽 200px，高随内容自适应
- 颜色同 DialogueUI：`Color(0.05, 0.05, 0.1, 0.9)`
- 气泡偏移：`bubble_offset = Vector2(0, -70)`（NPC 头顶上方）

### 交互流程

```
靠近 NPC → InteractionScanner 检测 → 显示名字标签
按 E → CivilianNPC.interact()
  → 首次 E：创建 DialogueBubble，显示第一句
  → 后续 E：bubble.advance() 推下一句
  → 最后一句后：dialogue_finished 信号 → bubble.queue_free()
```

### CivilianNPC 改造

- 移除了旧的 `_process` 按 E 监听（交给 InteractionScanner 统一管理）
- `interact()` 改为状态机：无对话→创建气泡 / 有对话→推进
- `dialogue_lines: Array` 存储 `DialogueData` 资源

### 信号

- `DialogueBubble.dialogue_finished` → NPC 接收后清空 `_bubble` 引用

## 十九、踩坑速查（本轮新坑）

| 坑 | 原因 | 解决 |
|----|------|------|
| `Area2D.has()` 不存在 | Godot 4 没有 `has()` 方法 | 用 `"prop" in object` |
| `Array` 不能赋给 `Array[Dictionary]` | Godot 4 类型严格 | 声明 `Array[Dictionary]` |
| `&&` 不是 GDScript | sed 替换残留 | 改成 `and` |
| GridContainer 内 TextureRect 不显示 | FULL_RECT 锚点每帧重置 size | 去掉锚点，手动设 position+size |
| 改了坐标偏移不生效 | `.tscn`/.gd 修改后 Godot 缓存 | 关 Godot → 删 `.godot` → 重开 |
| @export var 被 GameState 覆盖 | apply_to_player 设了旧值 | 同步更新 GameState 默认值 |
| 子类 _ready() 覆盖 @export | GangEnemy._ready() 写死 damage=1 | 去掉硬编码或同步改 |
| Camera2D 拖拽边距导致坐标偏移 | drag_margin=0.5 导致相机不跟人 | 用 `get_canvas_transform()` 换算 |
| sed 多行插入缩进塌方 | sed `a\` 命令处理 tab 不靠谱 | 严格用 Edit/Write 工具 |

## 二十、动态扩散准心系统

### 架构

```
Player (CharacterBody2D)
  └── Crosshair (Node2D, z_index=100, Crosshair.gd)
        └── Sprite2D (aim_cross.png, centered=true)
```

Node2D 用 `global_position = get_global_mouse_position()` 每帧跟随鼠标，用 `z_index = 100` 保证渲染在最顶层。

### Crosshair.gd API

| 方法 | 说明 |
|------|------|
| `add_spread()` | 开枪时调用，spread 累加 |
| `reset_spread()` | 收枪/开背包时调用，spread 归零 |

### 核心变量（@export 可在编辑器调）

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `spread_increase_per_shot` | 0.2 | 每枪扩散增量 |
| `spread_decay_per_second` | 0.6 | 每秒恢复速度（0.6 = 连射逐枪累积，停火~1.7秒归零） |
| `min_scale` | Vector2(1.0, 1.0) | 准心最小缩放 |
| `max_scale` | Vector2(2.5, 2.5) | 准心最大缩放 |

### 扩散逻辑

```
_process: spread = max(0, spread - decay * delta)  每帧衰减
          sprite.scale = min_scale.lerp(max_scale, spread)

add_spread: spread = min(1.0, spread + spread_increase_per_shot)

Pistol.shoot() → shot_fired signal → Crosshair.add_spread()
```

### 光标切换

- 游戏时：`Input.MOUSE_MODE_HIDDEN` 隐藏系统光标，只显示 Sprite2D
- 开背包/搜刮/暂停：`Input.MOUSE_MODE_VISIBLE` + `CURSOR_ARROW`，隐藏 Sprite2D

### 踩坑

- CanvasLayer 没有 `get_global_mouse_position()`（只有 CanvasItem 有）→ 改用 Node2D + z_index
- `Input.set_default_cursor_shape(Input.CURSOR_CROSS)` 是系统白色十字，不是 Sprite2D → 误以为准心是白色的
- 衰减太快（3.0/s）→ 0.25 增量 0.08s 归零，连射无法累积 → 降到 0.6

## 二十一、敌人头部碰撞体（爆头双倍伤害）

### 实现

在 GangEnemy.tscn / PoliceEnemy.tscn 各加一个 HeadBox：

```
Enemy (CharacterBody2D)
  ├── CollisionShape2D (脚部碰撞，layer=4)
  ├── HurtBox (Area2D, layer=32, 身体受击)
  │     └── CollisionShape2D (Capsule, 16×74)
  └── HeadBox (Area2D, layer=32, 头部受击)
        └── CollisionShape2D (Circle, radius=10, 位置(0,-35))
```

### 伤害判定

Bullet.gd `_on_area_entered`：
```
area.name == "HeadBox" → dmg = damage * 2
area.name == "HurtBox" → dmg = damage
```

### 死亡清理

EnemyBase.die() 同时禁用 `$HurtBox.monitoring=false` + `$HeadBox.monitoring=false`

## 二十二、多槽存档系统

### 架构变更

从单文件 `user://save_data.cfg` 升级为多槽位 `user://saves/save_{时间戳}.cfg`。

### SaveManager API

| 方法 | 说明 |
|------|------|
| `save_game() → String` | 新建存档，返回时间戳 |
| `load_game(path) → bool` | 按路径加载指定存档 |
| `get_save_list() → Array` | 返回所有存档 `[{path, timestamp}]`，按时间倒序 |
| `delete_save(path)` | 删除指定存档 |
| `has_any_save() → bool` | 是否有存档（兼容旧 API） |
| `load_latest_save() → bool` | 加载最新存档（兼容旧 API） |
| `delete_all_saves()` | 删除全部存档 |

### PauseMenu 存档 UI

- "保存游戏"按钮 → 立即存档，刷新列表
- 存档列表每行：时间戳 + [加载] + [删除] 按钮
- 点"删除" → 弹出红色确认面板，"是"/"否"
- ESC 可关闭确认面板或暂停菜单

### 兼容适配

- F5 快速存档 → 新建存档
- F9 快速读档 → `load_latest_save()`
- 死亡界面读档 → `load_latest_save()`
- 主菜单继续 → `load_latest_save()`
- 主菜单新游戏 → 不再删除所有存档

## 二十三、HUD 优化

| 改动 | 说明 |
|------|------|
| 美元图标 | Panel 加 CoinIcon（TextureRect, dollor_UI.png），MoneyLabel 右移 |
| 护甲实时刷新 | `equipment_changed.emit("helmet")` 提到 if 外层，每次受击都刷新 |
| B 键开关背包 | HUD._input 检测 KEY_B，`_open_backpack()` 改为 `_toggle_backpack()` |
| 暂停时响应 | `process_mode = PROCESS_MODE_ALWAYS`，游戏暂停时 B 键仍生效 |
| 暂停菜单鼠标 | open_menu 时 `MOUSE_MODE_VISIBLE`，close_menu 时 `MOUSE_MODE_HIDDEN` |
| 退出→主界面 | PauseMenu/DeathScreen "退出游戏"→"回到主界面"，`change_scene_to_file("MainMenu.tscn")` |

## 二十四、视线射线修复

### Bug

主角靠墙/靠车时，敌人转圈无法检测到主角。

### 原因

`_has_line_of_sight()` 射线 mask 只检测 layer 1（world），不检测 layer 2（player）。主角靠墙时，射线穿过主角命中身后的墙壁 → 误判"看不到"。

### 修复

```gdscript
# Before
PhysicsRayQueryParameters2D.create(..., 1)     # 只检测墙壁
# After
PhysicsRayQueryParameters2D.create(..., 1 | 2) # 检测墙壁+玩家
```

射线先命中玩家 → `result.collider == target` → 正确判定可见。

## 二十五、LootPanel 变量命名冲突

| 警告 | 位置 | 修复 |
|------|------|------|
| `CONFUSABLE_LOCAL_DECLARATION` | `_build_loot_grid` 内层 `var panel` 和外层 `var panel` 同名 | 声明提到 for 顶部，只声明一次 |
| `SHADOWED_VARIABLE_BASE_CLASS` | `_make_slot` 里 `var tr` 与 Godot 内置 `tr()` 冲突 | `tr` → `tex` |

## 二十六、对话系统改进

### 自动推进

DialogueBubble.gd 新增：
- `AUTO_ADVANCE = 2.0` — 每句 2 秒后自动跳到下一句
- `_process(delta)` 倒计时 `_timer`，归零自动 `advance()`
- `_input(event)` 检测空格 / `ui_accept`，手动跳下一句
- `process_mode = PROCESS_MODE_ALWAYS` 保证暂停时也能输入

### 敌人对话

EnemyBase 新增 `dialogue_lines` / `npc_name` @export，中立状态下玩家靠近（60px 内）显示名字标签，按 E 触发 DialogueBubble。对话时面朝主角（`flip_h`），收到枪声切敌对。

## 二十七、迈阿密热线式 AI 状态机

### SoundManager (Autoload)

```
emit_sound(position, range) → sound_heard 信号 → 全图敌人接收
```

### ChaseEnemy 四状态

```
PATROL ──(听到声音)──> INVESTIGATE ──(看到玩家)──> CHASE
   ^                      │                          │
   │                      │(到达,没看到)              │(玩家超出最大范围)
   │                      v                          v
   └──── RETURN ◄────────────────────────────────────┘
```

| 状态 | 行为 |
|------|------|
| PATROL | 随机方向巡逻/偶尔发呆/碰墙回头/离原点太远归位 |
| INVESTIGATE | 1.4 倍速跑向声源/到达等 1.5s 没看到玩家→RETURN/中途看到→CHASE |
| CHASE | 继承 EnemyBase 全部战斗AI/超出 max_chase_range→RETURN |
| RETURN | 走回原点→PATROL |

- `hear_range`: 听到声音的范围（默认 800px）
- `max_chase_range`: 最大追击范围（1200px）
- `is_sentry`: 站岗模式，原地盯人不巡逻
- GangEnemy/PoliceEnemy 改为继承 ChaseEnemy

### 信号链

```
开枪 → Pistol/EnemyBase._broadcast_gunshot()
     → SoundManager.emit_sound()        ← 全局信号
     → hear_gunshot() 直接调用           ← 兼容旧系统
     → ChaseEnemy._on_sound_heard()     ← 状态机路由
```

## 二十八、枪线特效

GunFX.gd — 独立解耦：
- `show_tracer(muzzle_pos, dir)` — 创建 Line2D 从枪口沿射击方向 600px
- 线宽 2px，亮金色 #FFD700，z_index=100，不抗锯齿
- await 0.06 秒后 queue_free
- 连接：`weapon.shot_fired → gun_fx.show_tracer`

### 枪线踩坑

- 初版 1.5px 太细看不见 + Tween `modulate:a` 属性路径不兼容 → 改 2px + await 简单方案
- `shot_fired` 信号加参数后 `crosshair.add_spread()` 参数不匹配 Error 中断信号链 → 加默认值兼容

## 二十九、敌人中立/受击红闪机制

### 中立交互

- 敌人默认 `is_hostile = false`，不主动攻击
- 靠近按 E 对话，面朝主角
- 听到枪声或受击 → 切敌对

### 受击红闪

EnemyBase 新增 `_flash_red()` — sprite.modulate 瞬间变红，Tween 0.15 秒渐回白色。

AnimationController `play_roll` 去掉 `_locked` 检查，翻滚可打断受击动画。

### 受击流程

```
受击 → 判死(死了直接die) → play_hit() + _flash_red() → 60%概率翻滚
```

- 无额外无敌帧，可被连射打死
- 翻滚期间自带 `_invincible = true`

## 三十、CLAUDE.md 规则迭代

新增两条铁律：

| 规则 | 说明 |
|------|------|
| 信号签名严格匹配 | 改信号时 grep 所有 .connect/.emit 调用点对齐参数，不需要的参数加默认值 |
| 初版视觉宁过勿欠 | 新特效参数优先确保肉眼可见，确认功能后再微调，避免排查时完全看不见 |

## 三十一、2.5D BeatCop 风格街景

### 概念

从 2D 斜45度顶视角转为 2.5D 街景正面视角：
- 建筑立面正对画面，等大比例，无透视灭点
- 底部路面 + 人行道，建筑撑满上部
- 看不到天空，顶部是屋檐线
- AI 提示词已更新（docs/ai-prompts.md）

### street_bc.tscn

新场景 1376×768，y_sort_enabled=true 自动深度排序：
- 背景 street_bc.png
- 建筑立面碰撞墙 BuildingWall
- 主角出生人行道 (58, 487)
- 三个警察巡逻
- 双向传送：street_day ↔ street_bc

## 三十二、交通系统

### 架构

```
Traffic (Node2D, TrafficManager.gd)
├── TemplateCar (CharacterBody2D, 编辑器可视调参)
└── 动态生成 TrafficCar 实例
```

### TrafficManager

@export 可调配：
- `lane_y` / `lane_dir` — 3 车道 Y 坐标 + 方向（0=停车/±1=左右）
- `min_interval` ~ `max_interval` — 发车间隔
- `min_speed` ~ `max_speed` — 车速范围
- `acceleration` / `deceleration` / `hard_brake` — 加速/减速/急刹
- `lane_change_speed` — 变道横向速度
- `safe_follow_dist` / `min_stop_dist` — 跟车距离
- `damage_per_speed` / `knockback_per_speed` — 撞人伤害/击退
- `car_collider_size` / `car_scale` — 从模板车自动读取

### TrafficCar

- 物理移动 `move_and_collide()`，撞人/车/墙自然停下
- 加速/减速/急刹平滑过渡
- 跟车逻辑：前车距离 < safe_follow → 减速，< min_stop → 停车
- 变道停车：车道1的车随机拐入车道0，4~12秒后开走
- 停车位检测：已有车停着就跳过，找下一个空位
- 行人碰撞：速度×damage_per_speed 扣血，击退推开
- 碰撞层：layer 1, mask 3 (world+player)
- y_sort 自动处理车辆间深度排序
- 车图：5 种（黑/红/蓝/白/警车），从 wupin 目录加载

### 车辆模板

TemplateCar 节点在编辑器里直接拖 scale、调 CollisionShape2D 大小和偏移，运行后所有生成的车自动抄配置。

### 踩坑

- 边界墙 collision_layer=1 挡住 spawn 在外的车 → 设为 0
- `:=` 类型推断 → 全部显式声明类型
- `modulate` 染色 → 改回用实际车图
- 图层混乱 → y_sort_enabled 代替手动 z_index
- 三元 float/int 不兼容 → cast float()

## 三十三、存档增强

场景切换 `save_player()` 和游戏存档 `save_world()` 分离：
- 场景切换（RegionSwitch）→ 只存角色属性，不碰位置
- 游戏存档（SaveManager.save_game）→ 额外调用 `save_world()` 存场景/位置/敌人

GameState 新增：
- `scene_path` — 存档时场景路径
- `player_position` — 玩家坐标
- `enemy_data` — 所有敌人 faction/health/is_dead/is_hostile/pos
- `apply_to_enemies()` — 读档后按位置+阵营匹配，死掉的 queue_free，活的恢复血量/状态

四个读档入口全部改为 `change_scene_to_file(GameState.scene_path)`。

## 三十四、2.5D 碰撞与图层

### y_sort

street_bc 启用 `y_sort_enabled = true`，所有角色/车辆按 Y 坐标自动深度排序。人在人行道（Y 小）在车后面，车在路面（Y 大）在人在前面，跟 Beat Cop 一致。

### 碰撞层修正

- 车 collision_layer=1 (world), mask=3 (world+player)
- 边界墙 collision_layer=0 防挡车
- 建筑墙保留 layer=1

### Player z_index 修正

street_bc 场景实例覆盖了 Player.tscn 的 z_index，已删除场景中的覆盖值。

## 三十五、车流系统优化

### 行人检测与刹车

- TrafficManager `_check_pedestrians` 检测行人在车前 → `check_pedestrian_ahead()` → 刹车
- Y 容差用碰撞体高度 `car_collider_size.y * 0.6`，不硬编码
- 检测距离 `ped_detect_dist` @export（默认 200px）
- 踩坑：内层 `dist < 60` 硬编码与外层 200 不一致，删掉内层判断

### 堵车鸣笛

- 被前车堵停 2 秒 → 随机 jam1/jam2 鸣笛，冷却 3~8 秒
- 追尾碰撞 → 即时鸣笛，3 秒冷却
- 行人挡车 → 2 秒后鸣笛
- `_honk()` 统一方法

### 撞击

- `move_and_collide` 撞人 → 直接改 `global_position` 推开（velocity 会被玩家输入覆盖）
- 击退距离 = `车速 × knockback_per_speed`

### 车道拥堵控制

- 入口 250px 内有停止车（speed < 10）→ 暂停该车道生成新车
- 堵车清掉自动恢复

### 变道优化

- 进停车道：40% 速继续前行 + 横向滑动
- 出停车道：50% 速前行 + 横向滑动
- 到位后过渡状态

### 其他修正

- 防车被挤到其他车道：正常行驶 Y 锁死在 `_orig_y`
- `safe_follow` / `min_stop` 扩大匹配碰撞体宽度
- `move_and_collide` 替代 `position.x +=`

## 三十六、警车特殊行为

- 警车（`car_type == "police"`）连接 `SoundManager.sound_heard`
- 1 车道警车听到枪声 → 强制 `_force_park` → 变道进 0 车道
- 停稳后 spawn 1~4 个敌对警察（`is_hostile=true, _state=CHASE`）
- 战斗喊话直接弹气泡（不依赖状态机切换）
- 所有警察死后警车永久停在 0 车道（`_police_parked = true`）
- 踩坑：`_ready()` 时 `car_type` 为空 → 移到 `setup()` 后连接

## 三十七、敌人 AI 优化

### 敌人血量统一

GangEnemy 3→100，PoliceEnemy 4→100，与主角相同。

### 避障优化

CHASE 直走被车挡住时，尝试斜上/斜下绕行（`Vector2(dir.x, -abs(dir.x) - 0.5)`），不再卡在车后。

### 巡逻闲聊 & 战斗喊话

ChaseEnemy 新增 `@export patrol_barks` / `combat_bark`：
- 巡逻时每 4~10 秒随机冒一句（DialogueBubble）
- 切换 CHASE 时弹 combat_bark
- PoliceEnemy 已配好台词

## 三十八、对话气泡修复

- 气泡改成向上生长，箭头底部贴着角色不覆盖
- `position.y = OFFSET_Y - bg_height`，多行自动上移
- `OFFSET_X = -100` 水平居中（半宽偏移）
- 战斗喊话没连 `dialogue_finished` 信号 → 已补

## 三十九、音效与环境音

- AudioManager 新增 `jam1`/`jam2`（堵车）/ `street`（街头环境）
- `start_ambient()` 循环播放，`finished` 自连防止中断
- `stop_ambient()` 切场景时停止
- TrafficManager `_exit_tree` 清理环境音

## 四十、杂项修复

- 暂停/死亡回主菜单 → `MOUSE_MODE_VISIBLE` 显示光标
- 场景切换环境音不残留
- CLAUDE.md 新增"不确定就问我"规则、音效表/架构/文件结构更新
- 2.5D 场景描述更新
- 警车下车 BUG：直接 `_state=2` 绕过了 `_switch_state` → 改用 `hear_gunshot()` 走完整状态机

## 四十一、昼夜时间系统

### TimeManager

新增 `time_period_changed(new_period)` 信号，时段切换时自动发射，方便其他节点监听。

时段分布：
- MORNING（早）：360~719（6:00~12:00）
- NOON（中）：720~1079（12:00~18:00）
- EVENING（晚）：1080~1439 + 0~359（18:00~6:00）

### TimeTint 昼夜滤镜

CanvasLayer 全屏 ColorRect，挂在场景中：
- 早晨：暖黄薄纱 `(1, 0.85, 0.6, 0.15)`
- 中午：完全透明
- 夜晚：深蓝半透 `(0.15, 0.15, 0.4, 0.6)`
- 2 秒 Tween 平滑过渡
- 最终采用 CanvasLayer 方案（撤回了 Camera2D 子节点方案）

### 踩坑

- PointLight2D vs Sprite2D 来回切换多次，最终回到 PointLight2D
- CanvasLayer 滤镜（layer=100）盖住灯 → 灯设更高 layer 无效（坐标空间不同）
- 最终方案：PointLight2D + 纹理，脚本只管开关

## 四十二、WindowLight 灯光系统

PointLight2D 自动灯光，挂在场景中：
- 晚 18:00~早 6:00 自动亮
- `pulse = true`：呼吸式亮度变化 `energy * (1 + sin(time * 3) * 0.3)`
- `cycle_colors = true`：RGB 循环变色 `Color.from_hsv(hue, 0.7, 1.0)`
- `base_energy`：基础亮度，Inspector 可调

### TimeSlider 测试工具

CanvasLayer HSlider（layer=200），0~1439 分钟，拖滑条实时调时间，色调整体跟着变。

## 四十三、车头灯

Headlight.gd — Sprite2D 程序化光束纹理（256×64），锥形渐变：
- 中心亮暖黄、边缘透明、远处平方衰减
- 晚亮昼灭（跟 WindowLight 一样的时间范围）
- TrafficCar.setup() 自动生成头灯子节点
- 模板车可视调位置/缩放，TrafficManager._read_template() 读配置
- 左行车 `scale.x` 自动翻转
- 踩坑：头灯方向反转（`scale.x` 翻转逻辑跟图朝向不匹配）

## 四十四、2.5D 场景构建实践

### 瓦片地图尝试

用户尝试了 Godot 4.6 TileMap/TileSet 搭建等距 2.5D 地图，结论：
- Godot 4.6 TileSet UI 界面变化大，文档不匹配，入门成本高
- AI 生图方案更高效，不需要格子拼接
- 过程存档以备将来需要

### 等距 TileSet 要点
- Tile Shape = Isometric
- Tile Size = 64×32
- TileMapLayer 替代旧 TileMap 节点
- y_sort_enabled 自动深度排序

## 四十五、CLAUDE.md 持续迭代

- 新增"不确定就问我，别瞎猜"铁律
- 音效表补充 jam1/jam2/street
- Autoload 列表：SoundManager/DamageManager/LootManager
- 架构图加入车流系统/2.5D 场景/SoundManager

## 四十六、高物件遮挡方案

### 问题

2.5D 场景下单张 Sprite2D 的 y_sort 只有一个排序点，路灯等高物件的上下半截无法分开分层。

### 方案

Area2D + 透明（LampOcclusion.gd）：物件挂 Area2D，CollisionShape2D 从顶部拉到墩子底部以下，踏进检测区就透明，离开就不透明。参考 CoverOcclusion.gd 去掉 Y 判断。

### StreetLight.tscn

- Sprite2D + BaseCollision(layer 17) + PoleCollision(layer 16) + OcclusionZone(LampOcclusion.gd)
- 底座挡人+挡子弹，杆子只挡子弹

### 踩坑

- y_sort/z_index 反复试探两个下午无效
- 脚本缺少 UID 导致 Godot 不加载
- CollisionShape2D 位置差 7px 主角脚踩不进检测区

## 四十七、时间系统视觉优化

### 从三段式改为连续渐变

旧版 TimeTint 只有早/中/晚三个硬切，新版按 `game_minute` 连续插值：
- 8:00~17:00（480~1020）：全透明白天
- 17:00~24:00（1020~1440）：天黑渐变，午夜最暗
- 0:00~6:00（0~360）：深色，向晨光过渡
- 6:00~8:00（360~480）：暖黄消退进白天
- `_process` 里 `.lerp()` 平滑过渡

### WindowLight 午夜开关

新增 `close_at_midnight` 导出变量：店铺灯勾上，午夜 24:00 关。街灯不勾，照常到 6:00。

## 四十八、警察战斗喊话

### 问题演进

- 初始：`combat_bark: String` 单句 → 不支持随机
- 改为 `combat_barks: Array[String]` → 场景警察缓存旧版不加载
- 默认值写 `_ready()` → 场景覆盖
- 默认值写 `@export` → 场景缓存还是空的

### 最终方案

在 `ChaseEnemy._on_sound_heard` 里直接喊话，不依赖状态机切换：
- 听到枪声 → 检查 `combat_barks` → 随机挑一句 → DialogueBubble
- `_bark_cooldown` 3-7 秒冷却，战斗中循环喊
- `_has_barked` 去掉，改成可重复触发

## 四十九、敌人 AI 优化

### 绕障独立冷却

CHASE 状态下被车挡住时，绕障逻辑从共用 `_lock_move_frames` 改为独立 `_detour_frames`。不再和"看不到主角时的侧移"打架。

### 斜向绕行

`_blocked_ahead(dir)` 时尝试 `up_dir` 和 `down_dir`，斜向上/下绕过横车。

## 五十、杂项修复

- Shell 命令/ PowerShell 改代码多次破坏缩进和中文注释 → 严格 Write 全量重写
- 路灯杆子碰撞体 12px 太窄，子弹 1500px/s 一帧跳过 → 加宽到 24px
- 垃圾桶新增 BulletBody（layer 16）拦截高速子弹
- GDScript `Integer Division` 警告 → `int(minute / 60.0)`
- CLAUDE.md 规则补充：高物件遮挡方案、禁止 PowerShell 改代码

## 五十一、AK 武器系统（2026-06-01）

- ✅ AK 持枪行走/开火/换弹/站立 精灵表（4行×5列，5方向手绘+3方向镜像）
- ✅ 26+ 轮 AI 图片生成迭代——脚交替、枪口透视、Gemini 画布规则(1024×1040)
- ✅ `AnimationController` 统一 8 方向镜像（flip_h）+ 近似回退（UP-RIGHT→UP）
- ✅ `WeaponBase` 新增 `anim_prefix` / `is_two_handed` / `bullet_knockback` / `world_texture`
- ✅ `WorldWeapon` 场景——浮动武器+E键拾取+交换+扔地
- ✅ `Pistol.gd` 创建 Muzzle Marker2D + `update_muzzle(dir)` + `get_muzzle_pos()`
- ✅ AK 音效 `AK_fire` / `AK_reload`，按 `anim_prefix` 自动选
- ✅ AK UI 图标 + 弹药图标提示词
- ✅ 所有枪统一世界掉落，按E交换（不直接进背包）

## 五十二、枪口火焰与火光（2026-06-01）

- ✅ `Pistol.gd` Muzzle 下挂 GPUParticles2D（粒子火焰）+ PointLight2D（照亮周围）
- ✅ 火焰贴图按 weapon 类型自动选（pistolFlash / rifleFlash）
- ✅ 参数 @export 化，Inspector 直接调
- ✅ PointLight2D 用代码生成径向渐变贴图，不依赖外部文件
- ✅ 敌人 `EnemyBase._ready()` 也创建火焰+火光，`_shoot()` 触发

## 五十三、战斗反馈系统（2026-06-01）

- ✅ 敌人受击音效 `enemy_hit1/2`，死亡音效 `enemy_death` → AudioManager
- ✅ 主角受击音效 + 死亡音效 `player_death`
- ✅ 主角受击屏幕闪红（DamageFlash ColorRect + Tween 淡出 0.15s）
- ✅ 金钱变动浮动提示（`FloatLabel.gd` `_draw()` 方案）+ `dollorEarn` 音效
- ✅ 数字滚动动画（tween_method 0.3s）
- ✅ 血粒子 GPUParticles2D（`BloodParticles`），受击朝攻击者方向喷
- ✅ 敌人 `take_damage` 重构：ChaseEnemy `super.take_damage()` 继承全部基类逻辑

## 五十四、敌人 AI 优化（2026-06-01）

- ✅ 移动时不能开枪（移动优先→只 walk，站立时才 shoot）
- ✅ 敌人间碰撞 `collision_mask = 1 | 4`，不再叠罗汉
- ✅ 绕障系统：斥力推离（360°扫描→冲出 0.4s）+ 挤压脱困（碰撞≥2→随机传送）
- ✅ 击退+硬直（`knockback_force` 从武器→子弹→敌人）
- ✅ 受击音效 + 击退 + 血雾同步触发
- ✅ 目标锁定优化：`_switch_state(State.CHASE)` 不清空 target

## 五十五、UI/交互（2026-06-01）

- ✅ 背包右键丢弃 + 拖拽丢出→地面（武器 WorldWeapon，杂物 WorldItem）
- ✅ E 键交互范围检测—靠近 NPC/战利品时不丢枪
- ✅ 背包/战利品/容器全部去暂停（金钱浮动可正常动画）
- ✅ 锁定系统 `LockOnManager`—中键锁定敌人，准心跟随
- ✅ 通用掉落物 `WorldItem.gd`—浮动+E键拾回背包

## 五十六、序章剧情设计（2026-06-04）

### 故事概述

主角是退伍老兵（年轻，退役后转业入警），和警察队友在**毒贩中心外**执行任务时发现局长勾结毒贩的机密文件。回警局被局长单独谈话施压，当晚回家遭突击队伏击。第二天幸存后准备好装备直接突袭警察局，在主街陷入激烈巷战，被围困，绝境中被老朋友——商店老板——开直升机救走，逃离主街。

**主角设定关键**：
- 年轻退伍老兵 → 转业警察（战斗能力来源合理，能拉前军队队友）
- 单人独居主街（无家庭，便于剧情推进）
- 不是腐败警察，是不肯同流合污的正直角色

### 人物设定

| 角色 | 身份 | 说明 |
|------|------|------|
| 主角 | 退伍老兵→警察 | 战斗能力来源合理，能拉前军队队友 |
| 队友 | 退伍战友/现警察同事 | 分支选择中陪同回家可合作突围 |
| 局长 | 腐败警察局长 | 与毒贩勾结，幕后反派 |
| 商店老板 | 主角的老朋友（退伍前就认识） | 在主街开店，序章结尾开直升机救主角 |

### 序章六幕结构

#### 第一幕：发现秘密
主角和队友在毒贩中心外执行任务，搜出局长与毒贩交易的**机密文件**（关键词：可操作的目标物品）。

> 队友："这他妈是局长本人。" 主角："收好文件，回局里再说。"

#### 第二幕：内部施压
回警局，被局长单独叫进办公室。

> 局长："有些事，看见了就当没看见。对大家都好。"

主角不表态，离开办公室和队友汇合。

#### 第三幕：分支选择（关键互动）
夜晚，主角准备回家。队友提议陪同。

- **选项A**：让队友陪同 → 回家遭遇突击队，两人合作突围，**存活**。
- **选项B**：独自回家 → 被突击队埋伏扫射，**Game Over**。

实现方式：简单二选一对话，无需复杂UI。这是整个序章最重要的互动——让玩家意识到"选择会改变结果"。

#### 第四幕：准备反击
白天，主角和队友（如果存活）从藏身处拿出武器弹药。

> 主角："他们昨晚没弄死我，今天就轮到他们了。"

#### 第五幕：巷战（核心战斗 / Demo 重点）
突袭警察局途中遭遇激烈抵抗。敌人增多，甚至出现军队。主角和队友被围困在街道上——**Demo 核心战斗部分**。

#### 第六幕：直升机逃亡
巷战打到弹尽粮绝，对面人越来越多甚至出动军队。绝境中，主角的老朋友——主街商店老板——开着直升机出现在头顶。

> 老板："上来！快！"

主角和队友登机，起飞，逃离主街，序章结束。

### 故事弧线

```
发现秘密 → 被威胁 → 被刺杀(分支) → 反击 → 被困 → 获救
```

完整叙事闭环：起因 → 冲突 → 选择 → 高潮 → 结局。

### Demo 最小实现范围

| 需要实现 | 方式 | 预估量 |
|----------|------|--------|
| 机密文件掉落物 | 带名字的特殊 ItemData，某个特定敌人死亡时掉落 | 小 |
| 夜晚分支选择 | 二选一对话，A继续/B→Game Over 画面 | 中 |
| 商店老板直升机 | 静态直升机 Sprite + 靠近登机动画/黑屏字幕 | 小 |
| 巷战核心 | 已有战斗系统，只需配置敌人波次和任务目标 | 已做完 |

## 五十七、队友/招募系统设计（2026-06-04）

### 核心玩法

类似《王国两位君主》：通过载具前往下个城市（岛屿），在每个城市招募人手，最终带队伍杀回主街大决战。

### 招募来源（规划）

| 招募来源 | 条件 | 说明 |
|----------|------|------|
| 分支选择 | 第三幕选择带队友回家 | 初始队友（序章可死） |
| 商店老板 | 老朋友，序章结尾开直升机救援 | 提供装备和情报，后期可招募 |
| 中立敌人 | 特定对话选项说服 | 后期扩展 |
| 幸存平民 | 救援任务奖励 | 后期扩展 |
| 雇佣兵 | 花钱雇 | 后期扩展 |

### 队友行为设计

| 状态 | 行为 |
|------|------|
| 跟随 | 保持主角后方一定距离，自动避障 |
| 战斗 | 自主寻找掩体，向玩家当前目标射击 |
| 受击 | 有独立血量，可被击倒（不死亡） |
| 倒地 | 玩家需靠近按 E 拉起，恢复部分血量 |
| 指令 | 简单指令：跟随/驻守/集火（可选实现） |

### 跨城市转移

- 载具（直升机/战车/坦克）是城市间移动手段
- 可携带已招募的队员前往下一个城市
- 每个城市有独特机制和挑战
- 队员状态通过 GameState 持久化

### 技术要点

- 队友使用与敌人相同的 AI 框架（ChaseEnemy 改），自动战斗和寻路
- 队友子弹不伤主角（同阵营 faction 穿透）
- 队友状态通过 GameState 跨场景保存

---

## 五十八、准心系统重构（2026-06-05）

### 踩坑：六个文件各自控制光标/准心

准心显示/隐藏经历了 10+ 轮修补仍未解决，根因是 Crosshair/Player/InventoryUI/LootPanel/PauseMenu/DeathScreen 六个文件各自独立操作 `Input.set_mouse_mode` 和 `crosshair.visible`。

### 最终方案：集中控制 + 原子化状态切换

- 创建两个统一入口：`enter_ui_mode()` / `enter_game_mode()`，放在 Crosshair.gd 中
- 所有其他脚本只调用这两个方法，禁止直接操作光标和准心
- 状态切换原子化：一次性完成准心可见性 + 系统光标模式 + 计时器状态
- 加 0.1s 过渡锁防止一帧内来回切换

### CLAUDE.md 新增铁律

- **关键系统集中控制、状态切换原子化**：如果一个系统被多个脚本分散控制，必须重构
- **Bug 修复上限**：同一类 Bug 连续修复超过两次 → 果断重写，不继续修补

### 准心首次点击逻辑

重写为极简状态机：`try_show_aim()` 返回 bool
- 首次调用 → 显示准心，返回 false（不射击）
- 后续调用 → 返回 true（射击）
- 10 秒无操作 → 自动隐藏

---

## 五十九、M4A1 武器系统（2026-06-05）

### 资源配置

| 资源 | 路径 |
|------|------|
| 武器配置 | `resources/weapon_m4a1.tres` |
| 弹药类型 | `resources/items/m4a1_ammo.tres`（5.56×45，30发/格） |
| 弹药箱 | `src/level/M4AmmoCrate.tscn` + `.gd` |
| 世界武器 | `src/weapons/WorldWeapon_M4A1.tscn` |
| 音效 | `M4_fire.mp3` / `M4_reload.mp3` |

### 动画命名

- anim_prefix = "M4"
- 手绘 4 方向（DOWN/UP/RIGHT/DOWN-RIGHT），镜像得另外 4 方向
- idle 用 walk 第一帧，换弹在 shoot 基础上改

### 武器数值

| | AK-47 | M4A1 |
|------|:---:|:---:|
| damage | 50 | 45 |
| fire_rate | 0.15 | 0.13（快13%） |
| bullet_speed | 1500 | 1500 |
| bullet_spread | 0.1 | 0.05（更精准） |
| magazine | 30 | 30 |

### 武器脚本加载

- WeaponBase 新增 `script_path` 字段
- `_equip_weapon()` 按 `script_path` 加载脚本，空则默认 Pistol.gd

---

## 六十、霰弹枪武器系统（2026-06-05）

### 核心区别：独立武器脚本

霰弹枪使用独立 `WeaponShotgun.gd`（非 Pistol.gd），因为射击和换弹机制完全不同。

### 资源配置

| 资源 | 路径 |
|------|------|
| 武器配置 | `resources/weapon_shotgun.tres`（script_path 指向 WeaponShotgun.gd） |
| 弹药类型 | `resources/items/shotgun_ammo.tres`（12号，20发/格） |
| 弹药箱 | `src/level/ShotgunAmmoCrate.tscn` + `.gd`（+40发） |
| 世界武器 | `src/weapons/WorldWeapon_Shotgun.tscn` |
| 音效 | `SG_fire.mp3` / `SG_reload.mp3` |

### 射击：粒子+扇形射线

- **不使用实体子弹**。射击时 GPUParticles2D 一次性爆发 10 颗弹丸粒子
- **伤害判定**：`intersect_ray` + `collide_with_areas = true`，检测 HurtBox/HeadBox（layer 32）
- 10 条射线从 -17.5° 到 +17.5° 均匀分布，每条 10 伤害
- **统一结算**：先累计命中数，再一次性 `take_damage(hits × 10)`，避免第一发 kill 后 `is_dying` 挡住后续

### 换弹：逐发装填

- 弹仓 6 发，每 0.7 秒装一发（reload_time = 0.7）
- 每装一发 emit `reload_started` 重播换弹动画
- 弹仓满或备弹耗尽 → `stop_reload()`
- **可打断**：按左键 → `stop_reload()` → 立即开火（已装入的弹药保留）

### 武器数值

| | AK-47 | M4A1 | 霰弹枪 |
|------|:---:|:---:|:---:|
| damage | 50 | 45 | 10×10=100（全中） |
| fire_rate | 0.15 | 0.13 | 0.5 |
| spread | 0.1 | 0.05 | 0.15 + 35°扇形 |
| magazine | 30 | 30 | 6 |
| knockback | 10 | 10 | 20 |
| shake | 1.5 | 1.5 | 3.0 |

### 霰弹枪踩坑总结

| 问题 | 根因 | 解决 |
|------|------|------|
| 命中0条 | 射线只检测 PhysicsBody，敌人脚底胶囊太小 | `collide_with_areas=true` + mask=32（HurtBox/HeadBox） |
| 全中只10伤害 | 每条射线单独 take_damage，第一发 kill 后挡住后续 | 先累计命中数，一次性扣血 |
| 近战打不中 | 射线 spread 用 randf 随机分布，方向集中 | 均匀分布 angle_step = 35/9 |
| 换弹动画不停 | SG 动画 loop=true | SpriteFrames 关 loop，代码每发 emit reload_started |
| 按左键无法打断 | can_shoot 检查在 is_reloading 之前 | 调换顺序 |
| 周围敌人不战斗 | 没广播枪声 | 加 `_broadcast_gunshot()` |
| `:=` 类型推断报错 | `result.collider` 是 Variant | 显式 `var collider: Node2D = result.collider` |

---

## 六十一、弹药箱系统（2026-06-05）

### 统一模板

三种弹药箱共用相同的场景结构和脚本逻辑，仅贴图和弹药类型不同。

| 弹药箱 | 贴图 | 弹药资源 | 拾取量 | 浮动文字 |
|------|------|------|:---:|------|
| AK | AKbullet.png | ak_ammo.tres | 200 | "+200 AK AMMO" |
| M4A1 | M4bullet.png | m4a1_ammo.tres | 200 | "+200 M4A1 AMMO" |
| 霰弹枪 | SGbullet.png | shotgun_ammo.tres | 40 | "+40 SHOTGUN AMMO" |

### 交互逻辑

- StaticBody2D（碰撞体）→ 物理阻挡
- Area2D（InteractArea）→ 检测玩家进入 + E 键拾取
- 拾取动画：闪白 → 淡出 + 缩小 → queue_free
- 浮动文字：上飘 30px + 淡出 0.6s

---

## 六十二、环境溅血系统（2026-06-05）

### 敌人死亡溅血

- 以攻击者→敌人为喷洒主轴，120° 扇形
- 10 条射线检测墙壁/地面，长度 32-72px
- 命中墙壁 → 墙面溅射血迹 Sprite（blood_splatter_wall.png）
- 未命中 → 地面血点（复用 bloodDrop.png 粒子贴图）
- 尸体下方主体血池（blood_pool.png）
- 随机旋转、缩放、透明度，3-6 秒后淡出

### 车辆碰撞/敌人脱困修复

- 车辆 collision_layer 从 1 改为 16（cover 层），与墙壁区分
- 车辆 collision_mask = 22（player|enemy|cars），车车可互撞
- 敌人脱困传送加双重检测（ShapeQuery + Ray），防止穿墙
- 脱困速度从 1.8 降到 1.0

---

## 六十三、武器弹药保留（2026-06-05）

- ItemData 新增 `stored_ammo: int = -1`
- `_unequip` 卸武器时保存 `item.stored_ammo = weapon.current_ammo`
- `_equip_weapon` 装备时恢复 `stored_ammo >= 0 ? 复原 : 默认0`
- 世界武器 `WorldWeapon.saved_ammo` 保存弹药

---

## 六十四、其他修复（2026-06-05）

### 敌人死亡界面光标
- `die()` 中调用 `Input.set_mouse_mode(VISIBLE)` + 隐藏准心

### 角色朝向解耦
- AnimationController `update_facing` 删除 elif aim_dir 分支
- 静止时保持最后移动方向，不再跟随鼠标

### 空仓音效
- 弹尽时播放 `empty_magazine` 音效 + 0.5s 冷却，不锁死 can_shoot

### 换弹无法射击
- `_start_reload` 无备弹时只播放音效 + 冷却，不设 `can_shoot = false`
- `_use_item` 手动装弹后 `weapon.can_shoot = true`

### 子弹反弹概率
- `ricochet_chance = 0.3`，特效始终播放，概率只决定弹还是销毁

### 贴墙射击
- 子弹 `_ready` 临时移除 layer 1|16，0.05s 后恢复

### 枪口火焰 + 火花
- 敌人和武器统一枪口火焰（GPUParticles2D + PointLight2D）
- 子弹碰撞火花：拉丝长条效果，高速弹出 + 强阻尼急刹

### 屏幕震动
- CameraShake.gd：瞬间随机 offset → Tween 归零
- 参数按武器配置：手枪 1.5/0.04，AK 1.5/0.06，M4 1.5/0.06，霰弹 3.0/0.08

### 弹药类型区分
- AK: AMMO_AK（7.62×39）
- M4A1: AMMO_M4A1（5.56×45）
- Shotgun: AMMO_SHOTGUN（12号）
- 背包按弹药类型分开存放，互不干扰

---

## 六十五、物品拾取弹窗系统（2026-06-11）

### 双弹窗设计（艾尔登法环风格）

| 弹窗 | 触发条件 | 位置 | 行为 |
|------|----------|------|------|
| RareItemPopup | 首次获得某物品 | 屏幕中央 | 弹出动画 → 1秒后显示"按E继续" → 按E或5秒自动关闭 |
| CommonItemPopup | 后续获得同类物品 | 右下角偏上 | 淡入 → 停留2秒 → 淡出自动消失 |

### RareItemPopup 特性

- 背景：Shader 渐变从左（品质色深色变体）到右（同色系透明），叠加纯黑底(0,0,0,0.7)
- 品质预设色 `@export`：common(灰)/rare(蓝)/epic(紫)/legend(金)/special(红)，Inspector 面板直接调
- 弹出动画：scale 从 `anim_start_scale`(0.8) 缩放入场 + 淡入，不再硬编码
- "按E继续"带黑色背景，1秒延迟后才出现，防止误触跳过
- 不暂停游戏

### CommonItemPopup 布局

布局顺序：物品名 → ×数量 → 缩小图标（32×32），透明背景无底色

### NotificationManager 队列

- Autoload 单例，管理物品弹窗队列
- `push(name, icon, amount, is_first_time, rarity_color)` 入队
- 一个弹窗关闭（`popup_closed` 信号）后才播下一个
- 防止多个弹窗同时叠加

### GameState seen_items

- 新增 `seen_items: Dictionary`，追踪物品是否首次获得
- `is_item_seen(item_path)` / `mark_item_seen(item_path)`
- 首次→中央大弹窗，后续→右下角小提示

### 踩坑

- `Tween` 在 Godot 4 是 RefCounted 不能当场景子节点 → 删除 tscn 里的 Tween 节点，只用 `create_tween()`
- `SeparatorStyleFlat` 内联语法不支持 → 换 ColorRect
- `Color.darkened()`/`lightened()` 对灰色很难看出变化 → 改 Shader 方案，右端透明而非混白

---

## 六十六、霰弹枪修复（2026-06-11）

### 弹壳贴图

- `_eject_shell()` 中实例化后覆盖 `shell.texture = load("SGshell.png")`
- Shell.tscn 保持不变，其他三把枪不受影响
- 文件不存在时走 TODO 占位

### 空仓不自动换弹 + 音效冷却

- `shoot()` 中 `current_ammo <= 0` 不再调 `start_reload()`
- 播放 `empty_magazine` 音效，`_empty_click_cooldown = 0.3` 秒冷却
- 按住左键不会叠加音效
- 只有按 R 键才触发换弹

### 墙壁/金属撞击特效

- 每条弹丸在原 hurtbox 射线之前追加 body 射线（layer 1|16）
- 命中墙壁/掩体时调用 `_pellet_hit_fx`，照搬 Bullet._play_hit_effects 同款参数
- 金属用 `hit_metal`，墙壁用 `hit_rock`，反弹概率=0

### 踩坑

- Shell.tscn 是共享模板，改了影响所有枪 → 只在 `_eject_shell` 覆盖贴图
- 第一次加特效用自定义粒子参数 → 用户要求用 Bullet 同款
- 特效函数加了两次不同版本 → 最终照搬 Bullet._play_hit_effects 的全部参数和曲线

---

## 六十七、车辆系统修复（2026-06-11）

### 摄像机视野外生成

- 之前：`spawn_x = cam_x ± 400`，车在视野内凭空出现
- 现在：`spawn_x = cam_x ± (viewport 半宽 + 200px 边距)`，确保在屏幕外
- `_lane_blocked` 同步使用相同计算

### 敌人推不动车

- 之前：`collision_mask = 2 | 4 | 16`，车响应敌人(4)碰撞
- 现在：`collision_mask = 2 | 16`，移除敌人层
- 车不再被敌人推动，玩家仍可推车

---

## 六十八、StreetObj 击中特效清理（2026-06-11）

- 移除 `_spawn_sparks` 函数和调用（之前连金属也撒深黄色火花）
- 保留 `AudioManager.play("hit_metal"/"hit_rock")` 音效
- 保留 NM 材质 HP 扣除和摧毁逻辑
- 火花由 Bullet._play_hit_effects 统一负责，不再双打

---

## 六十九、丢弃武器按键 E→X（2026-06-11）

- `project.godot` 新增 `drop_weapon` 动作，绑定 X 键（physical_keycode=88）
- Player.gd 丢弃判断从 `"interact"`(E) 改为 `"drop_weapon"`(X)
- 去掉 `_near_interactable()` 限制，X 键专用于丢弃
- E 键的拾取、对话、交互完全不受影响

---

## 七十、AI 建筑提示词视角修正（2026-06-11）

建筑章节（三十二~三十六）视角统一修正：

| 章节 | 之前 | 之后 |
|------|------|------|
| 三十二·银行立面 | `front view flat no perspective` | 2.5D 正面俯视角 上大下小 |
| 三十三·枪店立面 | 同上 | 同上 |
| 三十四·警察局立面 | 同上 | 同上 |
| 三十五·枪店室内 | `45-degree view` | 2.5D 正面俯视角 正面直视 |
| 三十六·银行室内 | `45-degree view` | 同上 |

中文描述统一为"2.5D正面俯视角——上大下小近大远小无侧面"

## 七十一、车辆系统全面修复（2026-06-14）

### 视野外生成与回收

- **生成**：`TrafficManager._spawn_car()` 动态计算 `cam.global_position ± half_viewport ± 200px`，不再写死坐标
- **回收**：`TrafficCar._physics_process` 末尾统一回收，所有状态（CRUISING/PULLING_IN/PULLING_OUT）驶出视野均 `queue_free()`，不再仅 PULLING_OUT 时回收
- 边距动态计算：`vp_size * 0.5 + max(vp_size * 0.5, 200)`

### 车道Y轴锁定

- 巡航时（`_target_y == 0.0`）每帧 `position.y = _orig_y`，防止物理碰撞导致 Y 轴漂移
- 变道/停车期间仍用 `move_toward` 平滑过渡到目标 Y

### 射线重叠检测

- `TrafficManager._lane_blocked()` 新增 `PhysicsRayQueryParameters2D`：向目标车道前方 200px 发射射线（mask=16 车辆层），命中则跳过生成
- 保留原慢速车检查作为补充

### 已有逻辑确认

- `collision_mask = 2 | 16`，已排除 enemy layer 4，敌人无法推动车辆 ✓
- `collision_layer = 1 | 16`，车辆之间保留碰撞推挤 ✓
- 撞人冷却 `_hit_cooldown = 1.5s`，冷却期内硬刹车禁止加速 ✓

## 七十二、霰弹枪NM物件摧毁（2026-06-14）

### 问题根因

霰弹枪使用 `intersect_ray` 扇形射线检测，而非 Area2D 物理节点。StreetObj 的伤害链路依赖 `HitArea.area_entered → _on_hit`，射线永远无法触发此信号。

两个问题叠加：
1. area ray `collision_mask = 32`（仅 hurtbox），看不到 layer 1 的 HitArea
2. StreetObj 没有 `take_damage()` 方法，即使射线命中也会被 `has_method("take_damage")` 过滤掉

### 修复

1. **mask 补 layer 1**：`1 | 32`，area ray 同时检测 HurtBox 和 HitArea
2. **_hit_street_obj()**：运行时创建带 `var damage: int = 20` 的微型 GDScript，挂到临时 Area2D，调用 `target._on_hit(tmp_area)` 走物件原生伤害链路
3. 兜底：如果运行时 GDScript 编译失败，退化为直接 `hp -= 20` + `_destroy()`

### 伤害链路

```
扇形射线(mask=1|32) → 命中 HitArea(layer 1)
  → get_parent() = StreetObj
  → street_obj_hit 组 或 material_type == "NM"
  → 运行时编译 Area2D(damage=20) → _on_hit()
  → hp -= damage_per_hit(20) → hit_rock 音效
  → hp ≤ 0 → _destroy()
```

其他枪（手枪/步枪）的 Bullet 是 Area2D 物理节点，自带 `damage` 属性，进入 HitArea 自动触发 `area_entered`，不受此问题影响。

## 七十三、三类新敌人（2026-06-16）

### 概述

新增三个敌人类型，各自使用独立手绘精灵表（4×4 网格，4 方向手绘 + 镜像得另外 4 方向）。

| 敌人 | 场景文件 | 阵营 | 武器前缀 | HP | 伤害 | 射程 | 移速 |
|------|----------|------|----------|----|------|------|------|
| 雇佣兵 | `Mercenary.tscn` | police | M4 | 120 | 45 | 1000 | 120 |
| 特警 | `SWAT.tscn` | police | M4 | 150 | 45 | 1000 | 100 |
| 持AK帮派分子 | `GangAK.tscn` | gang | AK | 100 | 50 | 900 | 100 |

### 精灵表来源

```
pixel sprite/actor/mercenary/mercenaryWalk.png   (1024×1040, 4×4)
                            mercenaryShoot.png
                            mercenaryReload.png
pixel sprite/actor/swat/swatWalk.png
                        swatShoot.png
                        swatReload.png
pixel sprite/actor/gangAK/gangWalkAK.png
                         gangShootAK.png
                         gangReloadAK.png
```

每张精灵表 4 行对应 4 个手绘方向：第1行 UP / 第2行 DOWN / 第3行 RIGHT / 第4行 DOWN-RIGHT。

### 动画配置

每个敌人 21 个动画（全部内联 SpriteFrames 在 .tscn 中）：

**带武器前缀的动作（AnimationController weapon_prefix 驱动）：**

| 动画组 | 命名 | 方向数 | 来源精灵表 |
|--------|------|:---:|-----------|
| 行走 | `M4/AKwalk_up/down/right/rightdown` | 4 | walk |
| 射击 | `M4/AKshoot_up/down/right/rightdown` | 4 | shoot |
| 换弹 | `M4/AKreload_up/down/right/rightdown` | 4 | reload |

**通用动作（无前缀）：**

| 动画名 | 帧数 | 来源 |
|--------|:---:|------|
| `be_shot_left/right` | 2 | shoot RIGHT 行 |
| `dead_left/right` | 4 | shoot DOWN 行 |
| `fangun_left/right` | 2 | walk RIGHT 行 |
| `idle` | 1 | walk DOWN 行 1帧 |
| `idle_shoot_left/right` | 1 | shoot RIGHT 行 1帧 |

### 镜像回退

AnimationController 自动处理：
- LEFT → RIGHT + `flip_h = true`
- LEFT-DOWN → RIGHT-DOWN + `flip_h = true`
- LEFT-UP → RIGHT-UP → UP + `flip_h = true`
- RIGHT-UP → UP（近似回退）

### 架构设计

- `.gd` 脚本继承 `ChaseEnemy.gd`，`_ready()` 中设 stats + `weapon_prefix`
- `.tscn` 场景结构与其他敌人完全一致：CharacterBody2D → DropShadow / CollisionShape2D / MuzzleMarker / ShootTimer / AnimatedSprite2D / HurtBox / HeadBox / AnimationController
- 死亡背包由 `EnemyLootBag` 根据 `faction` 自动选择（police→警察包，gang→帮派包）
- `ChaseEnemy._ready()` 自动将 gang/police 阵营设为敌对，寻找敌对阵营目标
- 射击音效沿用 EnemyBase 默认 `AudioManager.play("pistol", ...)`（需修改 EnemyBase 才能切换 M4/AK 专属音效）

### 文件清单（6 个新文件）

```
src/enemies/Mercenary.gd    (827B) — 雇佣兵脚本
src/enemies/Mercenary.tscn  (12KB) — 雇佣兵场景 + SpriteFrames
src/enemies/SWAT.gd         (784B) — 特警脚本
src/enemies/SWAT.tscn       (12KB) — 特警场景 + SpriteFrames
src/enemies/GangAK.gd       (803B) — 持AK帮派脚本
src/enemies/GangAK.tscn     (12KB) — 持AK帮派场景 + SpriteFrames
```

未修改任何现有文件。

### 使用方式

在 `EnemySpawner` 中将 `enemy_scene` 指向对应的 `.tscn` 即可生成：
- `res://src/enemies/Mercenary.tscn`
- `res://src/enemies/SWAT.tscn`
- `res://src/enemies/GangAK.tscn`

## 七十四、分部位护甲系统（2026-06-16）

### 概述

将旧的单一护甲值拆分为头部（head_armor）和身体（body_armor），各自独立减伤和消耗。

### 核心数值

| 部位 | 变量 | 最大值 | 减伤上限 | 满护甲减伤 | 来源装备 |
|------|------|:---:|:---:|:---:|------|
| 头部 | `head_armor` | 30 | 30% | 30% | 头盔 (helmet) |
| 身体 | `body_armor` | 60 | 60% | 60% | 防弹衣 (vest) |

### 减伤公式

```
reduction = (current_armor / max_armor) × reduction_cap
actual_damage = ceil(original × (1.0 - reduction))
armor_consumed = original（原始伤害，不打折）
```

- 头部满护甲 (30/30)：reduction = 1.0 × 0.30 = 30%
- 身体满护甲 (60/60)：reduction = 1.0 × 0.60 = 60%
- 护甲归零 → 自动卸下装备 → 该部位不再减伤

### 伤害判定

- Player.tscn 新增 HeadBox Area2D（碰撞层 32，位置 y=-38）
- HurtBox.area_entered → `_next_hit_is_head = false` → body_armor 减伤
- HeadBox.area_entered → `_next_hit_is_head = true` → head_armor 减伤

### 修改文件

| 文件 | 改动 |
|------|------|
| `Player.gd` | `player_armor`/`helmet_durability` → `head_armor`/`body_armor`/`head_armor_max`/`body_armor_max`；`take_damage()` 分部位减伤；`equipment` 新增 `"vest"`；`_use_item()` ARMOR 按 armor_value 区分头/身；`_unequip()` 新增 vest；开局放防弹衣测试 |
| `Player.tscn` | 新增 HeadBox Area2D + CircleShape2D(radius=10, y=-38) |
| `InventoryUI.gd` | 防弹衣槽位 `VestSlot` + 品质颜色系统（`RARITY_COLORS` + `_rarity_bg()` + `_slot_styles`） |
| `InventoryUI.tscn` | 节点改名 VestSlot/VestEmpty/VestIcon |
| `GameState.gd` | 新增 `head_armor`/`body_armor` 存档字段 + vest 装备持久化 |
| `HUD.gd` | 护甲显示改为 `"头部:%d/%d 身体:%d/%d"` |
| `ItemData.gd` | 新增 `@export var rarity_color: Color = Color.GRAY` |
| `bulletproof_vest_level3.tres` | 新建，armor_value=60，rarity_color=Color.PURPLE |
| `RareItemPopup.gd` | 新增 `color_purple` + `$Bg.show()` 修复 + 紫色字符串匹配 |
| `RareItemPopup.tscn` | Shader `UV.x` → `1.0 - UV.x`（渐变右→左） |

## 七十五、世界物品系统（2026-06-16）

### WorldItem.gd

通用世界拾取脚本，对标 `WorldWeapon.gd`：

- `@export item_data: ItemData` + `item_qty: int`
- `set_process_input(true)` + `_input()` E 键拾取
- 浮动动画（bob_height/bob_speed）
- 逐个 `_try_add_item`，统计成功数
- 首次拾取 → NotificationManager 中央弹窗（品质色）
- 重复拾取 → 右下角小提示
- 背包满 → "Backpack Full" 提示
- 拾取音效

### 测试场景

| 场景 | 物品 | 数量 |
|------|------|:---:|
| `WorldItem_BulletProofVest.tscn` | 3级防弹衣 | 1 |
| `WorldItem_WaterBottle.tscn` | 水瓶 | 3 |
| `WorldItem.tscn` | 通用模板 | — |

### 品质颜色系统

`InventoryUI.gd` 中：

- `RARITY_COLORS` 字典：gray/purple/blue/gold 四种半透明色 (alpha=0.5)
- `_rarity_bg(item)`：根据 `item.rarity_color` 返回对应背景色
- `_slot_styles[]`：每个格子独立 StyleBoxFlat，刷新时设色 + 强制重绘
- `_equip_styles{}`：装备槽同样逻辑，共用 `_rarity_bg()`
- RareItemPopup 弹窗背景渐变方向改为右→左

### 路径修复

- `weapon_ak.tres`：`sound_effect/sprites/` → `sprites/`
- `weapon_pistol.tres`：同上
- 删除 `.godot` 清除 UID 缓存

## 七十六、敌人护甲系统（2026-06-17）

### 概述

为敌人（特警/雇佣兵）添加护甲减伤，和玩家同样的分部位逻辑。

### 新增 @export

| 变量 | 默认值 | 说明 |
|------|:---:|------|
| `body_armor` | 0 | 身体护甲值（减伤用） |
| `body_armor_durability` | 0 | 身体护甲耐久 |
| `head_armor` | 0 | 头部护甲值 |
| `head_armor_durability` | 0 | 头部护甲耐久 |

### 命中检测

- EnemyBase._ready() 连接 HeadBox/HurtBox `area_entered`
- `_next_hit_is_head` 标记头部命中
- take_damage() 中根据标记选择头/身护甲减伤

### 敌人护甲配置

| 敌人 | body_armor | body_durability | head_armor | head_durability |
|------|:---:|:---:|:---:|:---:|
| 特警 | 60 | 200 | 30 | 100 |
| 雇佣兵 | 60 | 200 | 0 | 0 |
| GangAK | 0 | 0 | 0 | 0 |

## 七十七、横向冲刺闪避（2026-06-17）

### 技能规格

- `@export enable_combat_dash: bool` — 启用开关
- 受击时 `dash_chance` 概率触发（跳过硬直/受击动画）
- 随机左/右垂直方向冲刺 `dash_distance` 像素
- 速度 `move_speed × dash_speed_mult`（默认 2.5x）
- 冲刺期间 `_invincible = true`
- 冷却 `dash_cooldown` 秒

### 配置

| 敌人 | enable | chance | 说明 |
|------|:---:|:---:|------|
| 特警 | true | 0.6 | 最精锐 |
| 雇佣兵 | true | 0.5 | |
| 其他 | false | — | 保留翻滚 |

### 实现

- `_process_dash(delta)` 独立方法，EnemyBase._physics_process 和 ChaseEnemy._physics_process 各自调用
- `_start_dash(attacker_pos)` 初始化冲刺方向和计时器
- ChaseEnemy._physics_process 加 `_is_dashing` early return

## 七十八、短连射系统（2026-06-17）

### 技能规格

- `@export burst_chance` — 触发概率（0=仅点射）
- `@export burst_count_min/max` — 连射弹数范围
- `@export burst_fire_rate` — 连射间隔

### 逻辑

```
开火 → randf()<burst_chance? → 连射(burst_count发, burst_fire_rate间隔)
                               → 连射完冷却 shoot_interval×1.5
                      → 单发点射 → 冷却 shoot_interval
```

### 配置

| 敌人 | chance | 弹数 | 射速 | shoot_interval |
|------|:---:|:---:|:---:|:---:|
| 特警 | 0.6 | 3~6 | 0.08s | 0.35s |
| 雇佣兵 | 0.5 | 3~5 | 0.10s | 0.40s |
| GangAK | 0.4 | 2~4 | 0.12s | 0.50s |
| 普通警察/帮派 | 0 | — | — | 0.8~1.0s |

### 动画

连射间隙保持 `play_shoot(dir)` 姿势，不闪回 idle。

## 七十九、敌人死亡掉落 & 阵营系统（2026-06-17）

### 掉落重写

- EnemyLootBag.gd 去掉硬编码手枪，全部由 `loot_pool` 驱动
- GangEnemy/PoliceEnemy 补 `loot_pool`（手枪+子弹）
- 护甲耐久继承：`_cleanup()` 中 ARMOR 物品 `.duplicate()` + 注入 `current_durability`
- ItemData 新增 `current_durability: int = -1`
- Player._use_item() ARMOR：`current_durability >= 0` 则用该值

### 新武器 ItemData

- `m4a1_weapon.tres` / `ak_weapon.tres` — ItemData 包装 WeaponBase

### 雇佣兵独立阵营

- `faction = "faction_mercenary"`
- ChaseEnemy._find_faction_target() 三方互敌：
  - mercenary → gang + police
  - gang → police + mercenary
  - police → gang + mercenary

## 八十、随机死亡音效（2026-06-17）

### 概述

EnemyBase 预加载 5 个死亡音效（enemyDeath01~05.mp3），死亡时随机选一。

### 实现

- `_death_sounds` 数组预加载 5 个 mp3
- `_death_player` (AudioStreamPlayer2D) 代码创建，max_distance=2000
- `die()` 中：随机选音效 + `pitch_scale 0.85~1.15` + `volume_db 0~4dB`
- 替换了原来的 `AudioManager.play("enemy_death")` 硬编码

### 换弹音效修复

- EnemyBase 新增 `@export reload_sound: String = "reload"`
- `_start_reload()` 从硬编码改为 `AudioManager.play(reload_sound, ...)`
- 特警/雇佣兵 → `M4_reload`，GangAK → `AK_reload`，音量 6dB

## 八十一、血贴图整理 + 随机血泊（2026-06-17）

### 路径迁移

所有血贴图统一到 `res://assets/sprites/bloodTexture/`：

| 文件 | 旧路径 | 新路径 |
|------|--------|--------|
| EnemyBase.gd | `sprites/blood_splatter_wall.png` | `sprites/bloodTexture/blood_splatter_wall.png` |
| EnemyBase.gd | `sprites/bloodDrop.png` | `sprites/bloodTexture/bloodDrop.png` |
| BloodParticles.tscn | `sprites/bloodDrop.png` | `sprites/bloodTexture/bloodDrop.png` |

### 随机血泊

- `_blood_pool_textures` 预加载 5 张血泊贴图
- 死亡时内联创建 Sprite2D（不再依赖 BloodDecal.tscn）
- 椭圆贴图（Pool01/04/05）：旋转 `-0.3~0.3`
- 不规则贴图（Pool02/03）：旋转 `0~360°`
- 缩放 `0.7~1.3`，透明度 `0.5~0.8`，50% 概率水平翻转

## 八十二、击退修复（2026-06-17）

### 问题

1. 击退穿墙：`position += dir * force` 无碰撞检测
2. 死亡击退不明显：击退距离仅 5px，瞬间完成

### 修复

- `_get_knockback_target(dir, dist)`：射线检测前方墙壁，命中则停在墙前 5px
- Tween 动画替代瞬间位移：`tween_property(global_position, target, 0.08s)`
- 击退距离 `×3`（默认 5→15px，武器 10→30px）
- 死亡延迟 0.10s（等击退 Tween 0.08s 跑完再播死亡动画）

## 八十三、战斗喊话系统（2026-06-17）

### 配置

| 敌人 | 喊话 |
|------|------|
| 警察 | 别动！/ 放下武器！/ 你被逮捕了！ |
| 帮派成员 | 干死他！/ 搞什么！/ 弄他！ |
| 特警 | 你们这些罪犯，投降吧！/ 开火！/ 清除目标！ |
| 雇佣兵 | 目标锁定！/ 火力压制！/ 掩护我！ |
| 帮派枪手 | 吃子弹吧！/ 这片地盘是我们的！/ 去死！ |

### 修复的警告

- 变量前缀 `_burst_*`/`_fire_timer` 改 `burst_*`/`fire_timer`（子类引用不再报警）
- ChaseEnemy 三元表达式改 if-else
- HUD.tscn / BloodDecal.tscn / BloodParticles.tscn 去掉失效 UID

## 八十四、投掷物系统（2026-06-17）

### 概述

新增四种投掷物：手雷、烟雾弹、闪光弹、燃烧瓶，含完整数据/投掷/特效/装备槽。

### 文件清单

| 文件 | 说明 |
|------|------|
| `ItemData.gd` | 新增 `THROWABLE = 5` + `throwable_scene` 字段 |
| `ThrowableBase.gd` | 投掷物基类：飞行 + 碰墙引爆 + 四种爆炸模式 |
| `FragGrenade.tscn` | 手雷，3秒引信，150范围，80伤害 |
| `SmokeGrenade.tscn` | 烟雾弹，粒子遮蔽 5-8秒 |
| `Flashbang.tscn` | 闪光弹，全屏白闪 0.3秒 |
| `Molotov.tscn` | 燃烧瓶，持续火焰 6秒/0.5秒扣血 |
| `frag_grenade.tres` 等 4 个 | 物品数据 |
| `project.godot` | 新增 `throw_grenade` 动作（G 键） |

### 特效

- 手雷：GPUParticles2D 高速碎片 + PointLight2D + 范围伤害(衰减) + 屏幕震动(3x)
- 烟雾弹：低初速烟雾粒子
- 闪光弹：全屏 ColorRect 白色闪烁
- 燃烧瓶：持续火焰粒子 + Light + 燃烧伤害区(Area2D)

### UI

- InventoryUI：新增 `ThrowableSlot` 装备槽位
- Player：`equipment["throwable"]` + `current_throwable`
- 双击投掷物 → 装到槽位，点槽位 → 卸下，按 G → 投掷

---

## 2026-06-22 更新 — 战斗系统完善

### 卡车系统
- Mack/CashTransport01/CashTransport02 三种卡车，独立 tscn（编辑器可调碰撞）
- HP：马克 500 / 运钞① 1000 / 运钞② 10000
- 马克撞人 10x 伤害，不泊车不变道
- 爆炸：火光+蘑菇云+残骸火焰黑烟+手雷伤害
- 黑烟换 `black_smoke.png`，alpha_grad 末尾淡出
- 生成 margin：普通车 200，马克 400（过大不进视野）

### 可破坏掩体
- CoverDestructible.gd — 血量+爆炸+残骸，复用车辆逻辑
- smoke_tinted 开关支持染色/原色对比

### 阵营声望
- `player_attacked_me` 标记：三阵营互打不主动打玩家，玩家攻击后才敌对

### 主角闪避体力
- 轻按 Shift → 闪避（前半段无敌），按住 → 奔跑
- 体力 100 上限，战斗内冲刺消耗 10/s，战外 3x 恢复
- HUD 血条（三色白/黄/红）+ 体力条（进行中，ColorRect 方案）

### 音效
- breaking_glass 燃烧瓶落点
- 受击音效加音量(-3~0dB)+音调(0.9~1.1)随机

### 数值
- SWAT: dash 0.9, shoot_interval 0.15s, dash_cooldown 1.2s
- frag 伤害 80→200 (@export)
- 闪光弹致盲 10→3 秒
- 敌投掷距离 0.7→0.9, 上限 300→600
- 三精英掉落金币 1~100 随机
- 投掷物 scale 0.1→0.05

### 设施
- ParkObj01-07 + Tree06 加 DropShadow
- LampOcclusion 支持敌人触发透明

## 八十二、HUD 血条体力条重写（2026-06-22）

### 血条
- 三色重叠 ColorRect 方案（白/黄/红），TextureProgressBar 弃用
- 三角洲风格延迟消退：白即时、黄 0.5s、红 1.0s lerp 追赶
- 独立轨道层 BarTrack/StaminaTrack 常驻白灰背景 `(0.82, 0.82, 0.82, 0.45)`
- 边框（1px 深色）+ 高光线（2px 顶部）+ Tween 0.2s 透明度切换
- 死亡退场：黄红残影慢慢缩零
- 编辑器可视化：tscn 节点可拖拽定位/缩放

### 体力条
- 双色交替（白≥30% / 红<30%）
- 架构同血条三层

## 八十三、药品系统 + 负面效果（2026-06-22）

### 药品（5 种 .tres）
- 绷带/止痛药/注射器/医疗包/医疗箱
- 耐久系统：`current_durability` 追踪，用完销毁
- 注射器一次性使用（`instant_use`），满血禁用
- 医疗箱按缺失血量消耗耐久回血（1 秒 10 点）
- 药品品质色（灰/蓝/紫）+ 耐久数字显示

### 负面效果
- 流血/疼痛/骨折三种，枪击 30% 概率触发
- 每 5 秒扣 1HP，骨折移速 ×0.7
- HUD 状态图标：贴图 + 深色背景框 + 顺时针倒计时弧线
- 药品可移除对应负面效果
- 敌人也支持流血/疼痛（无骨折）
- 判定：knockback_force≤5 是枪击，手雷/燃烧瓶不触发

## 八十四、InventoryUI 全面升级（2026-06-22-23）

### 拖拽系统
- 背包格↔背包格交换、背包→装备栏装备、装备栏→背包卸下
- 战利品↔背包转移、战利品→装备栏直接装备
- 双击背包物品使用/装备、单击装备栏卸下
- 预览图标 `EXPAND_IGNORE_SIZE + STRETCH_SCALE` 匹配源格子大小
- 右键丢弃、中键滚轮翻页、ScrollContainer 滚动条

### Tooltip 悬浮
- 鼠标悬停 0.4s 弹出，品质色背景 + 白框
- 物品名 + description，支持装备栏
- 屏幕边界自动翻转

### 品质颜色
- 蓝/紫/金品质色检测（`_rarity_bg`），和 LootPanel 统一

### 其他
- 耐久显示替代数量（药品/护甲）
- instant_use 物品隐藏数字
- 投掷物装备槽完全移除，改用快捷键 1

## 八十五、LootPanel 搜刮面板升级（2026-06-23）

- 装备栏支持：读取 `_player.equipment` 显示图标
- 双击战利品武器/护甲直接装备
- 单击装备栏卸下
- 拖拽：背包↔装备↔战利品
- Tooltip + 品质色 + 耐久显示同步 InventoryUI
- 空标签正确显隐 + `equipment_changed` 信号刷新
- ESC 关闭防穿透

## 八十六、快捷键槽（2026-06-23）

- 血条左侧投掷物框（按 1 装备/取消）、右侧药品框（按 2 使用）
- 箭头切换类型、品质色背景、左上角数量/耐久数字
- 空时隐藏黑框、自动扫描背包
- 投掷物落点 `queue_redraw()` 修复

## 八十七、护甲系统扩展（2026-06-23）

### 9 件新护甲
- 4 件防弹衣：软质(灰30/100)、标准(蓝50/150)、重型(紫70/200)、全甲(金90/500)
- 5 件头盔：基础(灰30/100)、标准(蓝50/150)、高切黑/绿(紫70/200)、全封闭(金90/350)
- 名称区分头盔/防弹衣（`"头盔" in item_name`），不再用 armor_value 误判

### 移速惩罚
- 4 级防弹衣 -10%、4 级头盔 -5%，可叠加最高 -15%
- `_physics_process` 实时检测装备计算

### 敌人装备
- SWAT：helmet_3_highcut_black + vest_3_heavy
- Mercenary：helmet_3_highcut_green + vest_3_heavy（新增头盔）
- GangAK：helmet_1_basic + vest_1_soft（新增护甲）+ HP 100→150

### 其他
- `_equip_from_item` / `_use_item_from_loot` 统一装备逻辑
- `_swap_backpack_slots` 背包交换
- 护甲耐久背包显示

## 八十八、路人 NPC 系统（2026-06-23-24）

### 通用脚本
- `CivilianNPC.gd`：8 方向随机巡逻 + 视野裁剪 + E 对话 + 枪声逃离
- `CivilianWalker.gd`：人行道水平走动 + 休息 + 斥力推离 + 枪声逃离
- `CivilianManager.gd`：生成/回收（枪声 60s 冷却），单模板动态换皮

### AutoSprite.gd
- `@tool` 编辑器预览 + 精灵表自动 4×4 切帧
- `frame_duration` setter 改即重建，Inspector 里调立即生效
- 6 个 NPC 场景：BankWoman, YoungMan, YoungWoman, BlackKTVHostess, WhiteKTVHostess, GangLeader
- DropShadow + CapsuleShape2D 碰撞 + 0.35 scale

### 碰撞与避障
- `collision_layer=4, collision_mask=1|2` 与主角互相阻挡
- 被推时骂人对话（"撞我干嘛？" / "请让一让"）
- 即时避障：碰撞→左/右/上/下绕行→360° 推离→循环
- 所有移动单位相互避让：撞到人 → 侧移 15-25px 错开

## 八十九、交互优化（2026-06-23）

- 背包 B 打开 → ESC 关闭，不弹暂停菜单
- InventoryUI/LootPanel layer=200（HUD=100），不被血条遮挡
- PauseMenu `_unhandled_input` 配合 `set_input_as_handled()` 防穿透
- 主角/敌人/NPC 碰撞层修正（`collision_mask` 互补）
- 卡车 collision_layer 加 layer 1 修复阻挡

## 九十、武器店老板剧情系统（2026-06-25-25）

### 底部对话框 DialogBox
- CanvasLayer 统一管理对话/选项两种模式
- Panel 680×160 深色黑框，屏幕正下方居中
- 对话模式：说话人名字在左（蓝白）/右（金色），中间分隔线，面对面感
- 选择模式：W/S 或 ↑↓ 导航，▶ 箭头高亮选中项，回车确认
- `process_mode = ALWAYS`，physics 暂停后仍响应输入
- 信号驱动：`dialogue_advanced` / `option_selected`

### WeaponShopBoss.gd
- 靠近 60px 显示名字 → 按 E 对话（与 EnemyBase 同模式）
- 对话状态机（NONE → MAIN_MENU → DIALOG_SEQ / SHOP），信号驱动无 await
- 摄像机聚焦/zooom 取消，只做 physics 锁定
- 物品价格数据库写在脚本顶部注释，`_setup_shop_items()` 统一配置

### 商店模式（LootPanel）
- `open_as_shop()` 新增 `shop_name` 参数，标题用 NPC 名字
- 左侧显示主角金钱（绿色），右侧显示商人金钱（金色）
- 左键购买扣钱加背包，右键卖出加钱扣商人钱
- 卖出物品直接进商店货架（无路径物品存 `item_data` 对象本体）
- 耐久物品按当前值比例折算价格，无定价物品默认 $100
- 商人钱不够拒收，购买/卖出播放 `dollor_earn` 音效
- 左右两侧均支持滚轮滚动 + 中键拖拽
- 关闭按钮修复（商店模式 emit `shop_closed`，不卡死）

## 九十一、黑老大/雇佣兵/舞女郎交易NPC（2026-06-25）

### GangBoss.gd → GangLeader
- 首次对话触发任务："和我合作，五五分成" → 接受/拒绝
- 接受：得 $10000 + 音效，拒绝：无事
- 任务后变为纯商店（AK + AK 弹药，大量库存）

### MercenaryInformant.gd → 雇佣兵情报员
- 任务对话："合作的话，三七分成" → 接受/拒绝
- 接受：得三级防弹衣 + 医疗箱 + 首次获得弹窗
- 退出后 NPC 向下走消失
- 商店：药品 ×50 每种 + AK×1 + M4A1×1 + 子弹各 10 叠

### HostessBoss.gd → 黑白 KTV 女郎
- 巡逻 + 对话 + 商店（融合 CivilianNPC 巡逻系统）
- 菜单选项：对话 / 交易 / 离开 → "离开" 改为 "没什么好说的了"
- 商店只有 3 个空水瓶

### 通用改动
- 所有 Boss 菜单"购买装备"→"交易"
- 主角名字统一改为"神秘奇男子"

## 九十二、银行劫案时间线（2026-06-25）

### BankRaidController.gd
- `class_name BankRaidController` + `static var raid_active` 全局标记
- 第 7 天 8:00 初始 → 第 8 天 9:00 开启 6 个出生点 → 10:00 三方开战
- `raid_target = Vector2(4100, 740)` 银行大厅位置

### EnemySpawner 改造
- 新增 `enabled: bool = false`，默认关闭
- `_ready()` 加入 `enemy_spawners` 组，方便控制器查找

### 阵营敌对
- ChaseEnemy._find_faction_target() 每帧检查 `BankRaidController.raid_active`
- 帮派 ↔ 警察+雇佣兵，警察 ↔ 帮派+雇佣兵，雇佣兵 ↔ 帮派+警察
- 玩家第四方中立，主动攻击某阵营才敌对
- 劫案巡逻中每帧扫描敌对阵营，发现目标切 CHASE 追击
- 走向银行速度 100%，SWAT hearing_range=8000 max_chase_range=5000

### 击杀播报
- EnemyBase._hit_by_player 标记（Bullet + ThrowableMechanics 设置）
- die() 中仅 `_hit_by_player` 为真才计数
- HUD 右侧浮动金色文字"杀死了一个XX"，2 秒淡出上飘
- 死亡界面统计玩家亲手击杀数

## 九十三、死亡界面重制（2026-06-25）

- 死亡瞬间 `get_viewport().get_texture().get_image()` 截图存 `GameState.death_screenshot`
- ScreenshotBg（α=0.25 压暗）+ DarkRedOverlay 暗红滤镜
- "横尸街头" 暗红大字 + 黑描边 + 击杀统计
- 渐黑 2 秒 → 停留 → 渐亮显示菜单
- 载入存档 / 回到主界面按钮

## 九十四、主菜单重制（2026-06-25）

- 纯黑背景 ColorRect + CRT 扫描线 Shader
- `title.png` 涂鸦标题 + 呼吸灯光（α 0.9↔1.0 正弦波）+ 随机微抖
- 血迹流淌动画（2 条暗红细线缓慢下流 + 淡出）
- 新游戏正确设置 TimeManager day=7, minute=480

## 九十五、信箱剧情（2026-06-25）

### PostBox
- StaticBody2D + 碰撞 + 阴影 + OcclusionZone + InteractArea
- 靠近自动自言自语："今天有人送信了，会是什么呢？"
- 按 E → 信封大图特写 1.5s → 选项【打开/算了】
- 打开 → 信大图特写 1.5s → 4 句对话 → 获得「信」
- 算了 → 获得「信封」，背包双击信封 → 关闭 UI → 特写 + 对话 → 获得「信」

### LetterPopup
- CanvasLayer 大图特写，layer=240（低于 DialogBox 250，高于游戏画面）

## 九十六、时间与频率调整（2026-06-25）

- TimeManager 初始第 7 天 8:00，`real_seconds_per_game_minute = 1.0`
- CivilianManager 生成间隔 5-12s（可调）
- 路人听到枪声 5 秒后自动消失
