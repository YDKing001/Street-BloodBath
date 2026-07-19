# ============================================================
# Player.gd — 主角控制脚本
#
# 职责（本文件管什么）：
#   - 移动（WASD + 冲刺）
#   - 射击（左键开火，配合 Crosshair.gd 的首次显示逻辑）
#   - 换弹（R键，圆形进度条显示）
#   - 投掷物（双击装备→左键捏瞬爆→松手投出，抛物线预瞄）
#   - 装备管理（头盔/防弹衣/武器/投掷物的装备和卸下）
#   - 背包管理（物品拾取、使用、丢弃、数量变更）
#   - 受伤/死亡（分部位护甲减伤、无敌帧、死亡界面）
#   - 场景切换存档（配合 GameState.gd）
#
# 不负责（交给其他脚本）：
#   - 准心显示 → Crosshair.gd
#   - 枪口火焰/枪线 → GunFX.gd
#   - 武器射击执行 → WeaponBase / Pistol / AK / M4 / Shotgun
#   - 动画播放 → AnimationController.gd
#   - 投掷物机制（伤害/致盲等） → ThrowableMechanics.gd
#
# 继承关系：
#   父类：CharacterBody2D
#   子类：无
#
# 关键状态变量（本文件是权威来源）：
#   equipment — 当前装备的物品（helmet/weapon/vest/throwable）
#   is_dead — 是否死亡
#   _is_holding_grenade — 是否正在捏瞬爆
#   _is_aiming_throw — 是否在投掷预瞄状态
#
# ⚠️ 修改注意事项：
#   - 投掷物逻辑集中在 _start_cooking / _throw_cooked / _throw_at 三个函数
#   - 背包物品使用在 _use_item 中，按 ItemType 分支处理
#   - 护甲减伤在 take_damage 中，分 head 和 body 两路计算
#   - 武器拾取/卸下在 pickup_weapon / _unequip 中
#   - 修改任何物品相关逻辑时，注意同步更新 GameState 的存档字段
# ============================================================
extends CharacterBody2D

var faction: String = "faction_player"

@export var move_speed: float = 200.0
var base_move_speed: float = move_speed
@export var sprint_multiplier: float = 1.5
@export var max_health: int = 10000
@export var invincible_time: float = 0.5
@export var muzzle_distance: float = 28.0

var health: int = max_health
var is_invincible: bool = false
var money: int = 1250
var kills_police: int = 0
var kills_gang: int = 0
var kills_mercenary: int = 0

# 负面效果系统
var bleeding_timer: float = 0.0
var pain_timer: float = 0.0
var fracture_timer: float = 0.0
@export var fracture_speed_mult: float = 0.7
var _effect_tick_timer: float = 0.0
var _just_picked_up: bool = false
var is_dead: bool = false
var _walking: bool = false
var _foot_timer: float = 0
var _aim_dir: Vector2 = Vector2(1, 0)
var _shoot_triggered: bool = false
const FOOTSTEP_INTERVAL: float = 0.35

var backpack: Array = []
var equipment: Dictionary = { "helmet": null, "weapon": null, "vest": null, "throwable": null }
var head_armor: int = 0
var head_armor_max: int = 30
var head_armor_durability: int = 0
var body_armor: int = 0
var body_armor_max: int = 60
var body_armor_durability: int = 0
@export var backpack_size: int = 25

var weapon: Node2D

# 换弹进度条
@export var reload_bar_size: Vector2 = Vector2(28, 28)
@export var reload_bar_offset: Vector2 = Vector2(10, -50)
@export var reload_bar_thickness: float = 0.2
var reload_elapsed: float = 0.0
var reload_duration: float = 0.0
var reload_progress: TextureProgressBar

var _next_hit_is_head: bool = false

# 投掷物参数
@export var throw_gravity: float = 800.0
@export var throw_fly_time: float = 0.5

# 投掷物预瞄
var _aim_line: Line2D
var _is_aiming_throw: bool = false
var _aim_target: Vector2 = Vector2.ZERO

# 捏瞬爆
var _is_holding_grenade: bool = false
var _hold_start_time: float = 0.0
var _hold_fuse_timer: float = 0.0
var _hold_fuse_ui: Node = null
var _current_fuse: float = 3.0

# 体力系统
@export var max_stamina: float = 100.0
@export var stamina_drain_dash: float = 25.0
@export var stamina_drain_sprint: float = 10.0
@export var stamina_regen: float = 15.0
var stamina: float = max_stamina

# 闪避
@export var dash_distance: float = 200.0
@export var dash_duration: float = 0.2
@export var dash_afterimage_count: int = 5
@export var dash_afterimage_interval: float = 0.04
@export var dash_ghost_alpha: float = 0.5
@export var dash_player_alpha: float = 0.6
var _is_dashing: bool = false
var _dash_dir: Vector2 = Vector2.ZERO
var _dash_timer: float = 0.0
var _dash_start_pos: Vector2 = Vector2.ZERO

# Shift按键状态
var _shift_held: bool = false
var _shift_press_time: float = 0.0
const SHIFT_HOLD_THRESHOLD: float = 0.2

@onready var anim: AnimationController = $AnimationController
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var hurt_timer: Timer = $HurtTimer
@onready var crosshair: Node2D = $Crosshair
var skill_system: Node
var melee_controller: Node
@onready var gun_fx: Node2D = $GunFX

signal health_changed(current: int, max_hp: int)
signal player_died()
signal money_changed(current: int)
signal backpack_changed(slot_index: int)
signal equipment_changed(slot_type: String)

func _ready() -> void:
	# 技能系统
	var ss_scn: GDScript = load("res://src/player/SkillSystem.gd") as GDScript
	skill_system = ss_scn.new()
	skill_system.name = "SkillSystem"
	add_child(skill_system)

	# 技能视觉特效
	var vfx_scn: GDScript = load("res://src/player/SkillVFX.gd") as GDScript
	var skill_vfx: Node2D = vfx_scn.new()
	skill_vfx.name = "SkillVFX"
	add_child(skill_vfx)

	# 近战手刀
	var mc_scn: GDScript = load("res://src/player/MeleeController.gd") as GDScript
	melee_controller = mc_scn.new()
	melee_controller.name = "MeleeController"
	add_child(melee_controller)

	add_to_group("player")
	add_to_group(faction)
	set_collision_mask_value(1, true)
	set_collision_mask_value(4, true)
	backpack.resize(backpack_size)

	var pistol_item: ItemData = load("res://resources/items/pistol.tres")
	var ammo_item: ItemData = load("res://resources/items/pistol_ammo.tres")
	var helmet_item: ItemData = load("res://resources/items/armor/helmets/helmet_3_highcut_black.tres")
	var vest_item: ItemData = load("res://resources/items/armor/vests/vest_3_heavy.tres")
	var frag_item: ItemData = load("res://resources/items/throwables/frag_grenade.tres")
	var smoke_item: ItemData = load("res://resources/items/throwables/smoke_grenade.tres")
	var flash_item: ItemData = load("res://resources/items/throwables/flashbang.tres")
	var molotov_item: ItemData = load("res://resources/items/throwables/molotov.tres")
	_try_add_item(pistol_item, 1)
	_try_add_item(ammo_item, 30)
	_try_add_item(helmet_item, 1)
	_try_add_item(vest_item, 1)
	_try_add_item(frag_item, 10)
	_try_add_item(smoke_item, 10)
	_try_add_item(flash_item, 10)
	_try_add_item(molotov_item, 10)

	var m4_item: ItemData = load("res://resources/items/m4a1_weapon.tres")
	var m4_ammo: ItemData = load("res://resources/items/m4a1_ammo.tres")
	_try_add_item(m4_item, 1)
	_try_add_item(m4_ammo, 200)

	# 测试药品
	_try_add_item(load("res://resources/items/medicines/bandage.tres"), 1)
	_try_add_item(load("res://resources/items/medicines/painkiller.tres"), 1)
	_try_add_item(load("res://resources/items/medicines/syringe.tres"), 1)
	_try_add_item(load("res://resources/items/medicines/medkit.tres"), 1)
	_try_add_item(load("res://resources/items/medicines/medical_box.tres"), 1)
	# 全套护甲测试
	_try_add_item(load("res://resources/items/armor/vests/vest_1_soft.tres"), 1)
	_try_add_item(load("res://resources/items/armor/vests/vest_2_standard.tres"), 1)
	_try_add_item(load("res://resources/items/armor/vests/vest_4_fullarmor.tres"), 1)
	_try_add_item(load("res://resources/items/armor/helmets/helmet_1_basic.tres"), 1)
	_try_add_item(load("res://resources/items/armor/helmets/helmet_2_standard.tres"), 1)
	_try_add_item(load("res://resources/items/armor/helmets/helmet_3_highcut_green.tres"), 1)
	_try_add_item(load("res://resources/items/armor/helmets/helmet_4_fullface.tres"), 1)

	if GameState:
		GameState.apply_to_player(self)
		call_deferred("_restore_enemies")

	if has_node("HeadBox"):
		$HeadBox.area_entered.connect(_on_headbox_area_entered)
	if has_node("HurtBox"):
		$HurtBox.area_entered.connect(_on_hurtbox_area_entered)

	health_changed.emit(health, max_health)
	money_changed.emit(money)
	_setup_camera_limits()
	_setup_reload_progress()

	_aim_line = Line2D.new()
	_aim_line.name = "AimLine"
	_aim_line.width = 3.0
	_aim_line.default_color = Color(1, 1, 1, 0.5)
	_aim_line.z_index = 100
	_aim_line.visible = false
	add_child(_aim_line)

func _setup_camera_limits() -> void:
	var bg = get_tree().current_scene.get_node_or_null("Bg") as Sprite2D
	if not bg or not bg.texture:
		return
	var half: Vector2 = bg.texture.get_size() / 2.0
	var cam: Camera2D = $Camera2D
	cam.limit_left = bg.global_position.x - half.x
	cam.limit_right = bg.global_position.x + half.x
	cam.limit_top = bg.global_position.y - half.y
	cam.limit_bottom = bg.global_position.y + half.y


func _make_ring_tex(size: int, thickness: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx: float = float(size) / 2.0
	var cy: float = float(size) / 2.0
	var outer_r: float = cx - 1.0
	var inner_r: float = outer_r - float(thickness)
	for y in size:
		for x in size:
			var dx: float = float(x) - cx
			var dy: float = float(y) - cy
			var d: float = sqrt(dx * dx + dy * dy)
			if d <= outer_r and d >= inner_r:
				img.set_pixel(x, y, Color(1, 1, 1, 1))
	return ImageTexture.create_from_image(img)


func _setup_reload_progress() -> void:
	var tex_size: int = max(int(reload_bar_size.x), int(reload_bar_size.y))
	var thickness: int = max(2, int(tex_size * reload_bar_thickness))
	var ring_tex: ImageTexture = _make_ring_tex(tex_size, thickness)
	var rp := TextureProgressBar.new()
	rp.name = "ReloadProgress"
	rp.texture_under = ring_tex
	rp.texture_progress = ring_tex
	rp.tint_under = Color(1, 1, 1, 0.2)
	rp.tint_progress = Color(1, 1, 1, 0.9)
	rp.fill_mode = 4
	rp.radial_initial_angle = 90.0
	rp.nine_patch_stretch = false
	rp.min_value = 0.0
	rp.max_value = 100.0
	rp.value = 0.0
	rp.size = reload_bar_size
	rp.position = reload_bar_offset
	rp.visible = false
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rp.z_index = 50
	add_child(rp)
	reload_progress = rp


func _process(delta: float) -> void:
	if is_dead:
		return

	if _is_holding_grenade:
		_hold_fuse_timer -= delta
		if _hold_fuse_timer <= 0.0:
			_explode_in_hand()
			return
		_draw_trajectory()
		queue_redraw()
	elif equipment["throwable"] != null:
		if _aim_line and not _aim_line.visible:
			_aim_line.visible = true
		_draw_trajectory()
		queue_redraw()
	else:
		if _aim_line and _aim_line.visible:
			_aim_line.visible = false

	if reload_progress and reload_progress.visible:
		reload_elapsed += delta
		var p: float = min(reload_elapsed / reload_duration, 1.0)
		reload_progress.value = p * 100.0

	# 负面效果倒计时
	_effect_tick_timer += delta
	if _effect_tick_timer >= 5.0:
		_effect_tick_timer = 0.0
		if bleeding_timer > 0:
			health -= 1
			bleeding_timer -= 5.0
			health_changed.emit(health, max_health)
			if health <= 0:
				die()
				return
		if pain_timer > 0:
			health -= 1
			pain_timer -= 5.0
			health_changed.emit(health, max_health)
			if health <= 0:
				die()
				return
		if fracture_timer > 0:
			fracture_timer -= 5.0
	# 骨折移速惩罚
	if fracture_timer > 0:
		move_speed = base_move_speed * fracture_speed_mult
	else:
		move_speed = base_move_speed
	# 重型护甲移速惩罚（4级防弹衣-10%，4级头盔-5%，可叠加）
	var _heavy_penalty: float = 0.0
	var _vest: ItemData = equipment["vest"] as ItemData
	if _vest and _vest.armor_value >= 90: _heavy_penalty += 0.10
	var _helm: ItemData = equipment["helmet"] as ItemData
	if _helm and _helm.armor_value >= 90: _heavy_penalty += 0.05
	move_speed *= (1.0 - _heavy_penalty)
	# 血怒加速：最后应用，覆盖所有减速（免疫骨折/护甲惩罚）
	if skill_system and skill_system.is_blood_rush_active():
		move_speed = base_move_speed * 1.35


func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	# Shift按住计时
	if _shift_held:
		_shift_press_time += _delta

	# 奔跑消耗和体力恢复
	if not _is_dashing:
		if _is_in_combat():
			if _shift_held and _shift_press_time >= SHIFT_HOLD_THRESHOLD:
				stamina -= stamina_drain_sprint * _delta
				if stamina <= 0:
					stamina = 0
			else:
				stamina = min(stamina + stamina_regen * _delta, max_stamina)
		else:
			stamina = min(stamina + stamina_regen * 3.0 * _delta, max_stamina)

	# 闪避中
	if _is_dashing:
		_dash_timer -= _delta
		is_invincible = _dash_timer > dash_duration * 0.6
		if _dash_timer <= 0:
			_is_dashing = false
			is_invincible = false
			anim.sprite.modulate.a = 1.0
		else:
			global_position = _dash_start_pos + _dash_dir * dash_distance * (1.0 - _dash_timer / dash_duration)
			return

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed: float = move_speed
	if _shift_held and _shift_press_time >= SHIFT_HOLD_THRESHOLD and stamina > 0:
		speed *= sprint_multiplier
		anim.sprite.speed_scale = 1.5
	else:
		anim.sprite.speed_scale = 1.0
	if not Input.is_action_pressed("shoot") or _is_holding_grenade:
		velocity = input_dir.normalized() * speed
		move_and_slide()

	# 移动单位相互避让
	for i in range(get_slide_collision_count()):
		var col_av := get_slide_collision(i)
		var other_av := col_av.get_collider()
		if not other_av or not (other_av.is_in_group("civilians") or other_av.is_in_group("enemies")):
			continue
		var my_dir := velocity.normalized() if velocity.length() > 0 else Vector2.RIGHT
		var my_side := Vector2(-my_dir.y, my_dir.x) * (1.0 if randf() > 0.5 else -1.0)
		global_position += my_side * randf_range(15.0, 25.0)

	if input_dir.length() > 0.1:
		if not _walking:
			_walking = true
			_foot_timer = 0
		_foot_timer -= _delta
		if _foot_timer <= 0:
			_foot_timer = FOOTSTEP_INTERVAL
			AudioManager.play("footstep", global_position)
	else:
		if _walking:
			_walking = false
			AudioManager.stop("footstep")

	if LockOnManager.locked_target:
		_aim_dir = (LockOnManager.locked_target.global_position - global_position).normalized()
	else:
		_aim_dir = (get_global_mouse_position() - global_position).normalized()
	var aim_dir = _aim_dir

	if weapon and weapon.has_method("update_muzzle"):
		weapon.update_muzzle(aim_dir)

	anim.update_facing(input_dir, aim_dir)

	# 投掷物装备或捏着时跳过射击
	if equipment["throwable"] != null or _is_aiming_throw or _is_holding_grenade:
		if input_dir.length() > 0.1:
			anim.play_walk(input_dir)
		else:
			anim.play_idle()
		if _is_aiming_throw or _is_holding_grenade:
			anim.update_facing(input_dir, _aim_dir)
		return

	if Input.is_action_pressed("shoot") and weapon and not _ui_open():
		var mp: Vector2 = weapon.get_muzzle_pos() if weapon.has_method("get_muzzle_pos") else muzzle_marker.global_position
		if _shoot_triggered:
			weapon.shoot(faction, mp, aim_dir)
			anim.play_shoot(aim_dir)
	else:
		_shoot_triggered = false
	if not Input.is_action_pressed("shoot"):
		if weapon and weapon.is_reloading and input_dir.length() > 0.1:
			if weapon.has_method("stop_reload"):
				weapon.stop_reload()
			anim.cancel_action()
		if input_dir.length() > 0.1:
			anim.play_walk(input_dir)
		else:
			anim.play_idle()

	if Input.is_action_just_pressed("reload") and weapon:
		weapon.reload()


func _is_in_combat() -> bool:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_hostile") and global_position.distance_to(enemy.global_position) < 500.0:
			return true
	return false


func _ui_open() -> bool:
	var qp := get_tree().get_first_node_in_group("quest_panel")
	return get_tree().get_first_node_in_group("inventory_ui") != null or get_tree().get_first_node_in_group("container_ui") != null or (qp and qp.visible)


func _input(event: InputEvent) -> void:
	if is_dead:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_K:
			if skill_system and skill_system.has_method("activate_blood_rush"):
				skill_system.activate_blood_rush()
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("sprint"):
		_shift_held = true
		_shift_press_time = 0.0
	if event.is_action_released("sprint"):
		if _shift_held and _shift_press_time < SHIFT_HOLD_THRESHOLD:
			_try_dash()
		_shift_held = false

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed:
		LockOnManager.try_toggle_lock(get_global_mouse_position())

	# 左键按下：装备投掷物→开始捏瞬爆，否则射击
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _ui_open():
			return
		# 近战优先：贴脸距离左键→手刀
		if melee_controller and melee_controller.has_method("try_melee") and melee_controller.try_melee():
			get_viewport().set_input_as_handled()
			return
		if equipment["throwable"] != null:
			_start_cooking()
			return
		if crosshair.try_show_aim():
			_shoot_triggered = true
		return

	# 左键松开：投掷物出手（带剩余引信）
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _is_holding_grenade:
			_throw_cooked()
			return

	# 右键：取消捏瞬爆（手雷收回，不消耗）
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if _ui_open():
			return
		if _is_holding_grenade:
			_cancel_cooking()
			return
		if equipment["throwable"] != null:
			_return_throwable_to_backpack()
			_unequip_throwable()
			return

	if event.is_action_pressed("drop_weapon") and weapon and weapon.weapon_data:
		if _just_picked_up:
			_just_picked_up = false
			return
		_drop_weapon(weapon.weapon_data, global_position)
		weapon.queue_free()
		weapon = null
		anim.weapon_prefix = ""
		equipment["weapon"] = null
		equipment_changed.emit("weapon")


func _start_cooking() -> void:
	_is_holding_grenade = true
	_hold_start_time = Time.get_ticks_msec() / 1000.0

	var item: ItemData = equipment["throwable"] as ItemData
	if item and item.throwable_scene:
		var probe := item.throwable_scene.instantiate()
		_current_fuse = probe.get("fuse_time") if probe.get("fuse_time") else 8.0
		probe.queue_free()

	_hold_fuse_timer = _current_fuse
	_aim_line.default_color = Color(1, 0.2, 0.2, 0.6)
	_aim_line.visible = true

	if item and not _hold_fuse_ui:
		var ui_scene := load("res://src/ui/BombTimerUI.tscn") as PackedScene
		if ui_scene:
			_hold_fuse_ui = ui_scene.instantiate()
			_hold_fuse_ui.start_timer(_current_fuse, item.icon)
			var canvas := CanvasLayer.new()
			canvas.layer = 100
			canvas.add_child(_hold_fuse_ui)
			_hold_fuse_ui = canvas
			get_tree().root.add_child(canvas)


func _throw_cooked() -> void:
	_is_holding_grenade = false
	_aim_line.clear_points()
	_aim_line.default_color = Color(1, 1, 1, 0.3)
	_aim_line.visible = true

	var elapsed: float = Time.get_ticks_msec() / 1000.0 - _hold_start_time
	var remaining_fuse: float = max(0.1, _current_fuse - elapsed)

	if _hold_fuse_ui:
		_hold_fuse_ui.queue_free()
		_hold_fuse_ui = null

	_throw_at(_aim_target, remaining_fuse)


func _cancel_cooking() -> void:
	_is_holding_grenade = false
	_aim_line.clear_points()
	_aim_line.default_color = Color(1, 1, 1, 0.3)
	_aim_line.visible = true

	if _hold_fuse_ui:
		_hold_fuse_ui.queue_free()
		_hold_fuse_ui = null


func _explode_in_hand() -> void:
	_is_holding_grenade = false
	_aim_line.visible = false
	if _hold_fuse_ui:
		_hold_fuse_ui.queue_free()
		_hold_fuse_ui = null

	# 在玩家位置范围伤害
	var space_state := get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = 200.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = 2 | 4
	var results := space_state.intersect_shape(query)
	for result in results:
		var target = result.get("collider")
		if target and target.has_method("take_damage"):
			var dist := global_position.distance_to(target.global_position)
			var falloff := 1.0 - (dist / 200.0)
			if falloff > 0.0:
				target.take_damage(int(80 * falloff), global_position, 8.0)

	# 特效
	var particles := GPUParticles2D.new()
	particles.amount = 40
	particles.lifetime = 0.4
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.global_position = global_position
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.spread = 180.0
	mat.initial_velocity_min = 150.0
	mat.initial_velocity_max = 300.0
	mat.scale_min = 0.3
	mat.scale_max = 1.0
	mat.color = Color(1, 0.6, 0.1)
	particles.process_material = mat
	get_tree().current_scene.add_child(particles)
	particles.emitting = true
	await get_tree().create_timer(0.9).timeout
	particles.queue_free()

	# 扣除背包
	var throwable_data: ItemData = equipment["throwable"] as ItemData
	if throwable_data:
		_remove_throwable_from_inventory(throwable_data)
		# 优先补同款，没有再找其他
		if not _try_equip_same_throwable(throwable_data):
			if _equip_next_throwable_from_backpack():
				pass
			else:
				_unequip_throwable()


func _near_interactable() -> bool:
	for ww in get_tree().get_nodes_in_group("world_weapons"):
		if ww is Area2D and global_position.distance_to(ww.global_position) < 60:
			return true
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is CharacterBody2D and not enemy.get("is_dying") and not enemy.get("is_hostile"):
			if global_position.distance_to(enemy.global_position) < 60:
				return true
	for obj in get_tree().get_nodes_in_group("interactable"):
		if obj is Node2D and global_position.distance_to(obj.global_position) < 60:
			return true
	return false


func _on_headbox_area_entered(_area: Area2D) -> void:
	_next_hit_is_head = true


func _on_hurtbox_area_entered(_area: Area2D) -> void:
	_next_hit_is_head = false


func take_damage(amount: int, _attacker_pos: Vector2 = Vector2.ZERO, knockback_force: float = 5.0) -> void:
	if is_invincible or is_dead:
		return
	if skill_system and skill_system.has_method("notify_combat"):
		skill_system.notify_combat()
	AudioManager.play("enemy_hit1" if randf() < 0.5 else "enemy_hit2", global_position, 0.0, false)
	var hud: Node = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("flash_damage"):
		hud.flash_damage()

	var is_head: bool = _next_hit_is_head
	_next_hit_is_head = false

	var actual: int = amount
	if is_head:
		if head_armor > 0 and head_armor_durability > 0:
			var reduction_cap: float = 0.30
			var armor_ratio: float = float(head_armor) / float(head_armor_max)
			var reduction: float = armor_ratio * reduction_cap
			actual = int(ceil(float(amount) * (1.0 - reduction)))
			head_armor_durability = max(0, head_armor_durability - amount)
			if head_armor_durability <= 0:
				head_armor_durability = 0
				head_armor = 0
				equipment["helmet"] = null
			equipment_changed.emit("helmet")
	else:
		if body_armor > 0 and body_armor_durability > 0:
			var reduction_cap: float = 0.60
			var armor_ratio: float = float(body_armor) / float(body_armor_max)
			var reduction: float = armor_ratio * reduction_cap
			actual = int(ceil(float(amount) * (1.0 - reduction)))
			body_armor_durability = max(0, body_armor_durability - amount)
			if body_armor_durability <= 0:
				body_armor_durability = 0
				body_armor = 0
				equipment["vest"] = null
			equipment_changed.emit("vest")

	DamageManager.spawn(actual, global_position)
	health -= actual
	is_invincible = true
	hurt_timer.start(invincible_time)

	anim.play_hit()

	# 枪击负面效果判定（击退力<=5为枪击，手雷/燃烧瓶不触发）
	if knockback_force <= 5.0 and randf() < 0.3:
		var effects = ["bleeding", "pain", "fracture"]
		var effect = effects[randi() % effects.size()]
		match effect:
			"bleeding": add_bleeding(300.0)
			"pain": add_pain(300.0)
			"fracture": add_fracture(600.0)

	health_changed.emit(health, max_health)
	if GameState:
		GameState.save_player(self)
	if health <= 0:
		die()

func die() -> void:
	if is_dead:
		return
	# 技能：复活甲
	if skill_system and skill_system.has_method("try_revive") and skill_system.try_revive():
		is_invincible = true
		await get_tree().create_timer(1.5).timeout
		is_invincible = false
		return
	is_dead = true
	AudioManager.play("player_death", global_position, 0.0, false)
	if crosshair and crosshair.has_method("enter_ui_mode"):
		crosshair.enter_ui_mode()
	collision_layer = 0
	collision_mask = 0
	$HurtBox.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	if reload_progress:
		reload_progress.visible = false
		reload_progress.value = 0.0
		reload_elapsed = 0.0
	player_died.emit()
	anim.play_dead()
	call_deferred("_player_cleanup")

func _player_cleanup() -> void:
	set_physics_process(false)
	await get_tree().create_timer(1.5).timeout
	var death_screen: CanvasLayer = get_tree().get_first_node_in_group("death_screen")
	if death_screen:
		death_screen.show_death(kills_police, kills_gang, kills_mercenary)

func show_kill_notification(enemy_name: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("show_kill_notification"):
		hud.show_kill_notification(enemy_name)

func _on_hurt_timer_timeout() -> void:
	is_invincible = false

func heal(amount: int) -> void:
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)
	if GameState:
		GameState.save_player(self)

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)
	if GameState:
		GameState.save_player(self)

func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		if GameState:
			GameState.save_player(self)
		return true
	return false

func get_item(slot_index: int):
	if slot_index < 0 or slot_index >= backpack_size:
		return null
	var slot = backpack[slot_index]
	if slot == null:
		return null
	return { "item": slot.item, "quantity": slot.quantity }

func _notify_quest_collect(item: ItemData) -> void:
	if QuestManager and item.resource_path != "":
		QuestManager.on_item_collected(item.resource_path)

func _try_add_item(item: ItemData, quantity: int = 1) -> bool:
	if quantity <= 0 or not item:
		return false

	if item.stackable:
		for i in range(backpack_size):
			var slot = backpack[i]
			if slot != null and slot.item == item and slot.quantity < item.max_stack:
				var space = item.max_stack - slot.quantity
				var add_qty = min(quantity, space)
				slot.quantity += add_qty
				backpack_changed.emit(i)
				quantity -= add_qty
				if quantity <= 0:
					_notify_quest_collect(item)
					return true

	while quantity > 0:
		var added = false
		for i in range(backpack_size):
			if backpack[i] == null:
				var qty = 1
				if item.stackable:
					qty = min(quantity, item.max_stack)
				var slot_item: ItemData = item
				if not item.stackable:
					slot_item = item.duplicate()
					slot_item.current_durability = slot_item.max_durability
				backpack[i] = { "item": slot_item, "quantity": qty }
				backpack_changed.emit(i)
				quantity -= qty
				added = true
				break
		if not added:
			return false

	_notify_quest_collect(item)
	return true

func _remove_item(slot_index: int, quantity: int = 1) -> bool:
	if slot_index < 0 or slot_index >= backpack_size:
		return false
	var slot = backpack[slot_index]
	if slot == null or quantity <= 0:
		return false
	slot.quantity -= quantity
	if slot.quantity <= 0:
		backpack[slot_index] = null
	backpack_changed.emit(slot_index)
	return true

func _use_item(slot_index: int) -> void:
	var slot = backpack[slot_index]
	if slot == null:
		return
	var item: ItemData = slot.item as ItemData
	if item == null:
		return

	match item.item_type:
		ItemData.ItemType.CONSUMABLE:
			if item.heal_amount > 0 or item.max_durability > 0:
				var actual_heal: int = 0
				var dur: int = item.current_durability
				if dur < 0:
					dur = item.max_durability
				var missing: int = max_health - health

				# 耐久耗尽不能再使用
				if item.max_durability > 0 and dur <= 0:
					return

				if item.instant_use:
					# 一次性物品（注射器）：满血禁用
					if health >= max_health:
						return
					_start_heal_over_time(item.heal_amount, item.use_time)
					_remove_item(slot_index, 1)
					return

				if item.heal_amount == 0 and item.max_durability > 0:
					# 医疗箱：按缺失血量回血，1秒10点
					actual_heal = min(missing, dur)
					dur -= actual_heal
					_start_heal_over_time(actual_heal, float(actual_heal) / 10.0)
				else:
					# 普通药品：按缺血、耐久算实际回血
					actual_heal = min(item.heal_amount, missing)
					if dur > 0:
						actual_heal = min(actual_heal, dur)
						dur -= actual_heal
					var actual_time: float = item.use_time * (float(actual_heal) / float(item.heal_amount))
					_start_heal_over_time(actual_heal, actual_time)

				item.current_durability = dur
				if dur <= 0 and item.max_durability > 0:
					_remove_item(slot_index, 1)

			# 去除负面效果
			if item.removes_bleeding:
				bleeding_timer = 0.0
			if item.removes_pain:
				pain_timer = 0.0
			if item.removes_fracture:
				fracture_timer = 0.0
			if item.removes_all:
				bleeding_timer = 0.0
				pain_timer = 0.0
				fracture_timer = 0.0
		ItemData.ItemType.AMMO:
			if weapon != null and weapon.weapon_data != null:
				var capacity = weapon.weapon_data.magazine_size
				var current = weapon.current_ammo
				if current < capacity:
					weapon.current_ammo += 1
					weapon.can_shoot = true
					weapon.ammo_changed.emit(weapon.current_ammo, capacity)
					_remove_item(slot_index, 1)
		ItemData.ItemType.ARMOR:
			# 用名称区分头盔和防弹衣
			if "头盔" in item.item_name:
				if equipment["helmet"] != null:
					_unequip("helmet")
				equipment["helmet"] = item
				head_armor = item.armor_value
				head_armor_max = item.armor_value
				head_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
				_remove_item(slot_index, 1)
				equipment_changed.emit("helmet")
			else:
				if equipment["vest"] != null:
					_unequip("vest")
				equipment["vest"] = item
				body_armor = item.armor_value
				body_armor_max = item.armor_value
				body_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
				_remove_item(slot_index, 1)
				equipment_changed.emit("vest")
		ItemData.ItemType.THROWABLE:
			if equipment["throwable"] != null:
				_unequip("throwable")
			equipment["throwable"] = item
			_update_throwable_hint()
			_aim_line.visible = true
			equipment_changed.emit("throwable")
		ItemData.ItemType.WEAPON:
			if equipment["weapon"] != null:
				_unequip("weapon")
			_equip_weapon(item)
			_remove_item(slot_index, 1)
			equipment_changed.emit("weapon")
		ItemData.ItemType.KEY_ITEM:
			if item.item_name == "信封":
				_remove_item(slot_index, 1)
				# 切到独立调用栈，避免 UI free 后 await 丢上下文
				call_deferred("_play_envelope_story")

func _close_all_ui() -> void:
	for ui in get_tree().get_nodes_in_group("container_ui"):
		if ui.has_method("close_panel"):
			ui.close_panel()
	for ui in get_tree().get_nodes_in_group("inventory_ui"):
		if ui.has_method("queue_free"):
			ui.queue_free()

var _envelope_story_step: int = 0

func _play_envelope_story() -> void:
	_close_all_ui()
	_envelope_story_step = 0
	var t := Timer.new()
	t.name = "_EnvelopeTimer"
	t.one_shot = true
	add_child(t)
	t.timeout.connect(_on_envelope_tick)
	t.start(0.2)

func _on_envelope_tick() -> void:
	_envelope_story_step += 1
	var t: Timer = get_node_or_null("_EnvelopeTimer") as Timer
	var popup: Node
	var popup_scn: PackedScene
	var old: Node
	match _envelope_story_step:
		1:  # 显示信封
			popup_scn = load("res://src/ui/LetterPopup.tscn") as PackedScene
			popup = popup_scn.instantiate()
			get_tree().root.add_child(popup)
			popup.name = "_EnvPopup"
			popup.show_image("res://assets/sprites/envelope.png")
			t.start(1.5)
		2:  # 换为信
			old = get_tree().root.get_node_or_null("_EnvPopup")
			if old: old.queue_free()
			popup_scn = load("res://src/ui/LetterPopup.tscn") as PackedScene
			popup = popup_scn.instantiate()
			get_tree().root.add_child(popup)
			popup.name = "_EnvPopup"
			popup.show_image("res://assets/sprites/letter.png")
			t.start(1.5)
		3:  # 去掉信图，开始对话
			old = get_tree().root.get_node_or_null("_EnvPopup")
			if old: old.queue_free()
			if t: t.queue_free()
			_envelope_story_step = 0
			_show_envelope_dialog(0)

var _env_dialog_lines: Array[Dictionary] = [
	{ "speaker": "信", "text": "看到这封信的人都会", "is_player": false },
	{ "speaker": "信", "text": "变得心想事成、好运连连、财源滚滚、精力充沛、事业顺利。", "is_player": false },
	{ "speaker": "神秘奇男子", "text": "作为坚定的唯物主义者。", "is_player": true },
	{ "speaker": "神秘奇男子", "text": "那我就勉为其难地相信一下吧。", "is_player": true },
]

var _env_dlg: Node = null

func _show_envelope_dialog(idx: int) -> void:
	# 先杀掉上一个对话框
	if _env_dlg and is_instance_valid(_env_dlg):
		_env_dlg.hide_all()
		_env_dlg.queue_free()
	_env_dlg = null

	if idx >= _env_dialog_lines.size():
		var letter := load("res://resources/items/letter.tres") as ItemData
		if letter:
			_try_add_item(letter, 1)
			NotificationManager.push(letter.item_name, letter.icon, 1, true, letter.rarity_color)
		return

	var line: Dictionary = _env_dialog_lines[idx]
	var dlg_scn := load("res://src/ui/DialogBox.tscn") as PackedScene
	_env_dlg = dlg_scn.instantiate()
	get_tree().root.add_child(_env_dlg)
	_env_dlg.dialogue_advanced.connect(func():
		call_deferred("_show_envelope_dialog", idx + 1)
	)
	_env_dlg.show_dialog(line["speaker"], line["text"], line.get("is_player", false))

func _use_item_qty(slot_index: int, qty: int) -> void:
	var slot = backpack[slot_index]
	if slot == null:
		return
	var item: ItemData = slot.item as ItemData
	if item == null or qty <= 0:
		return
	qty = min(qty, slot.quantity)
	match item.item_type:
		ItemData.ItemType.CONSUMABLE:
			for _n in range(qty):
				if item.heal_amount > 0:
					heal(item.heal_amount)
		ItemData.ItemType.AMMO:
			if weapon != null and weapon.weapon_data != null:
				var capacity = weapon.weapon_data.magazine_size
				var bullet_total = item.restore_ammo * qty
				var need = capacity - weapon.current_ammo
				var bullets_used = min(bullet_total, need)
				var ammo_used = int(ceil(bullets_used / float(item.restore_ammo)))
				weapon.current_ammo += bullets_used
				weapon.can_shoot = true
				weapon.ammo_changed.emit(weapon.current_ammo, capacity)
				qty = ammo_used
	_remove_item(slot_index, qty)

func _use_item_from_loot(item: ItemData) -> void:
	# 战利品界面直接装备，不经过背包
	match item.item_type:
		ItemData.ItemType.WEAPON:
			if equipment["weapon"] != null:
				_unequip("weapon")
			_equip_weapon(item)
			equipment_changed.emit("weapon")
		ItemData.ItemType.ARMOR:
			if "头盔" in item.item_name:
				if equipment["helmet"] != null:
					_unequip("helmet")
				equipment["helmet"] = item
				head_armor = item.armor_value
				head_armor_max = item.armor_value
				head_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
				equipment_changed.emit("helmet")
			else:
				if equipment["vest"] != null:
					_unequip("vest")
				equipment["vest"] = item
				body_armor = item.armor_value
				body_armor_max = item.armor_value
				body_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
				equipment_changed.emit("vest")


func _swap_backpack_slots(from: int, to: int):
	var temp = backpack[from]
	backpack[from] = backpack[to]
	backpack[to] = temp
	backpack_changed.emit(from)
	backpack_changed.emit(to)


func _equip_from_item(item: ItemData, equip_slot: String):
	match equip_slot:
		"helmet":
			if equipment["helmet"] != null:
				_unequip("helmet")
			equipment["helmet"] = item
			head_armor = item.armor_value
			head_armor_max = item.armor_value
			head_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
			equipment_changed.emit("helmet")
		"vest":
			if equipment["vest"] != null:
				_unequip("vest")
			equipment["vest"] = item
			body_armor = item.armor_value
			body_armor_max = item.armor_value
			body_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
			equipment_changed.emit("vest")
		"weapon":
			if equipment["weapon"] != null:
				_unequip("weapon")
			_equip_weapon(item)
			equipment_changed.emit("weapon")
		"throwable":
			if equipment["throwable"] != null:
				_unequip("throwable")
			equipment["throwable"] = item
			equipment_changed.emit("throwable")


func _equip_quick_throwable(item: ItemData):
	if equipment["throwable"] == item:
		_unequip_throwable()
		return
	if equipment["throwable"] != null:
		_unequip_throwable()
	equipment["throwable"] = item
	equipment_changed.emit("throwable")


func _use_item_by_data(item: ItemData):
	for i in range(backpack_size):
		var slot = backpack[i]
		if slot != null and slot.item == item:
			_use_item(i)
			return


func pickup_weapon(data: WeaponBase, saved_ammo: int = -1) -> void:
	if data == null:
		return
	_just_picked_up = true
	if weapon:
		_drop_weapon(weapon.weapon_data, global_position + Vector2(30, 0))
		weapon.queue_free()
		weapon = null
		anim.weapon_prefix = ""
		equipment["weapon"] = null
	var item := ItemData.new()
	item.item_name = data.weapon_name
	item.item_type = ItemData.ItemType.WEAPON
	item.weapon_data = data
	item.icon = data.world_texture
	_equip_weapon(item)
	if saved_ammo >= 0 and weapon:
		weapon.current_ammo = saved_ammo
		weapon.can_shoot = saved_ammo > 0
		weapon.ammo_changed.emit(weapon.current_ammo, weapon.weapon_data.magazine_size)


func _drop_weapon(data: WeaponBase, pos: Vector2) -> void:
	var pickup_tscn: PackedScene = load("res://src/weapons/WorldWeapon.tscn")
	var pickup: Area2D = pickup_tscn.instantiate()
	pickup.weapon_resource = data
	pickup.saved_ammo = weapon.current_ammo if weapon else -1
	pickup.global_position = pos
	get_tree().current_scene.add_child(pickup)


func _equip_weapon(item: ItemData) -> void:
	var script_path: String = item.weapon_data.script_path if item.weapon_data else ""
	weapon = load(script_path if script_path else "res://src/weapons/Pistol.gd").new()
	if item.weapon_data:
		weapon.weapon_data = item.weapon_data
	else:
		weapon.weapon_data = load("res://resources/weapon_pistol.tres")
	add_child(weapon)
	weapon.position = Vector2.ZERO
	weapon.ammo_supplier = self
	weapon.ammo_changed.connect(_on_ammo_changed)
	weapon.reload_started.connect(_on_reload_started)
	weapon.reload_finished.connect(_on_reload_finished)
	weapon.shot_fired.connect(crosshair.add_spread)
	weapon.shot_fired.connect(gun_fx.show_tracer)
	weapon.shot_fired.connect(gun_fx.show_muzzle_flash)
	weapon.shot_fired.connect(_on_shot_shake)
	weapon.current_ammo = item.stored_ammo if item.stored_ammo >= 0 else 0
	equipment["weapon"] = item
	weapon.ammo_changed.emit(0, weapon.weapon_data.magazine_size)
	if weapon.weapon_data:
		anim.weapon_prefix = weapon.weapon_data.anim_prefix
	equipment_changed.emit("weapon")

func _take_ammo(count: int, ammo_item: ItemData = null) -> int:
	var remaining = count
	for i in range(backpack_size):
		if remaining <= 0:
			break
		var slot = backpack[i]
		if slot != null and slot.item is ItemData and slot.item.item_type == ItemData.ItemType.AMMO:
			if ammo_item and slot.item != ammo_item:
				continue
			var take = min(slot.quantity, remaining)
			_remove_item(i, take)
			remaining -= take
	return count - remaining


func _has_reserve_ammo(ammo_item: ItemData = null) -> bool:
	for i in range(backpack_size):
		var slot = backpack[i]
		if slot != null and slot.item is ItemData and slot.item.item_type == ItemData.ItemType.AMMO:
			if ammo_item and slot.item != ammo_item:
				continue
			return true
	return false


func _unequip(slot_type: String) -> void:
	if not equipment.has(slot_type):
		return
	var item: ItemData = equipment[slot_type] as ItemData
	if item == null:
		return
	match slot_type:
		"weapon":
			if weapon:
				if weapon.shot_fired.is_connected(crosshair.add_spread):
					weapon.shot_fired.disconnect(crosshair.add_spread)
				if weapon.shot_fired.is_connected(gun_fx.show_tracer):
					weapon.shot_fired.disconnect(gun_fx.show_tracer)
				if weapon.shot_fired.is_connected(gun_fx.show_muzzle_flash):
					weapon.shot_fired.disconnect(gun_fx.show_muzzle_flash)
				if weapon.shot_fired.is_connected(_on_shot_shake):
					weapon.shot_fired.disconnect(_on_shot_shake)
			item.stored_ammo = weapon.current_ammo
			weapon.queue_free()
			weapon = null
			anim.weapon_prefix = ""
			equipment[slot_type] = null
			equipment_changed.emit(slot_type)
			if _try_add_item(item, 1):
				return
			return
		"helmet":
			item.current_durability = head_armor_durability
			if _try_add_item(item, 1):
				equipment[slot_type] = null
				head_armor = 0
				head_armor_durability = 0
				equipment_changed.emit(slot_type)
		"vest":
			item.current_durability = body_armor_durability
			if _try_add_item(item, 1):
				equipment[slot_type] = null
				body_armor = 0
				body_armor_durability = 0
				equipment_changed.emit(slot_type)
		"throwable":
				_clear_throwable_hint()
				if _aim_line:
					_aim_line.visible = false
				if _try_add_item(item, 1):
					equipment[slot_type] = null
					equipment_changed.emit(slot_type)


func _restore_enemies() -> void:
	GameState.apply_to_enemies()


func _on_shot_shake(_muzzle_pos: Vector2, _dir: Vector2) -> void:
	if weapon and weapon.weapon_data:
		$Camera2D.apply_shake(weapon.weapon_data.shake_intensity, weapon.weapon_data.shake_duration)
	else:
		$Camera2D.apply_shake(1.0, 0.05)


func _on_ammo_changed(_current: int, _max_ammo: int) -> void:
	pass

func _on_reload_started(reload_time: float) -> void:
	AudioManager.play("reload", global_position)
	anim.play_reload(anim.facing_vec())
	reload_duration = reload_time
	reload_elapsed = 0.0
	if reload_progress:
		reload_progress.value = 0.0
		reload_progress.visible = true

func _on_reload_finished() -> void:
	if reload_progress:
		reload_progress.value = 0.0
		reload_progress.visible = false
	reload_elapsed = 0.0


# ========== 投掷物预瞄 ==========

func _draw_trajectory() -> void:
	var start_pos: Vector2 = global_position + Vector2(20, -10)
	var mouse_pos: Vector2 = get_global_mouse_position()
	var disp: Vector2 = mouse_pos - start_pos
	var t: float = throw_fly_time
	var grav: float = throw_gravity

	var vel: Vector2 = Vector2(disp.x / t, (disp.y - 0.5 * grav * t * t) / t)

	var points: Array[Vector2] = []
	var steps := 20
	for i in range(steps + 1):
		var st: float = t * (float(i) / steps)
		var pos: Vector2 = Vector2(
			start_pos.x + vel.x * st,
			start_pos.y + vel.y * st + 0.5 * grav * st * st
		)
		points.append(pos - global_position)
	_aim_line.points = PackedVector2Array(points)
	_aim_target = points[-1] + global_position

	var line_color := Color(1, 0.2, 0.2, 0.8) if _is_holding_grenade else Color(1, 1, 1, 0.5)
	_aim_line.default_color = line_color


func _draw() -> void:
	if equipment["throwable"] == null and not _is_holding_grenade:
		return
	var dot_pos: Vector2 = _aim_target - global_position
	var dot_color := Color(1, 0.2, 0.2, 0.9) if _is_holding_grenade else Color(1, 1, 1, 0.6)
	draw_circle(dot_pos, 12.0, dot_color)


# ========== 投掷物 ==========

func _throw_at(target_pos: Vector2, remaining_fuse: float = 8.0) -> void:
	var throwable_data: ItemData = equipment["throwable"] as ItemData
	if not throwable_data:
		return
	if not throwable_data.throwable_scene:
		return

	var start_pos: Vector2 = global_position + Vector2(20, -10)
	var throwable := throwable_data.throwable_scene.instantiate()
	throwable.fuse_time = remaining_fuse
	throwable.throw_to(start_pos, target_pos, self)
	get_tree().current_scene.add_child(throwable)

	_remove_throwable_from_inventory(throwable_data)
	if not _try_equip_same_throwable(throwable_data):
		if _equip_next_throwable_from_backpack():
			pass
		else:
			_unequip_throwable()


func _remove_throwable_from_inventory(item: ItemData) -> void:
	for i in range(backpack_size):
		var slot = backpack[i]
		if slot != null and slot.item == item:
			_remove_item(i, 1)
			return


func _try_equip_same_throwable(item: ItemData) -> bool:
	for i in range(backpack_size):
		var slot = backpack[i]
		if slot != null and slot.item == item:
			equipment["throwable"] = slot.item
			_update_throwable_hint()
			_aim_line.visible = true
			equipment_changed.emit("throwable")
			return true
	return false


func _count_throwable_in_backpack() -> int:
	var count := 0
	for i in range(backpack_size):
		var slot = backpack[i]
		if slot != null and slot.item is ItemData and slot.item.item_type == ItemData.ItemType.THROWABLE:
			count += 1
	return count


func _equip_next_throwable_from_backpack() -> bool:
	for i in range(backpack_size):
		var slot = backpack[i]
		if slot != null and slot.item is ItemData and slot.item.item_type == ItemData.ItemType.THROWABLE:
			equipment["throwable"] = slot.item
			_update_throwable_hint()
			_aim_line.visible = true
			equipment_changed.emit("throwable")
			return true
	return false


func _unequip_throwable() -> void:
	_clear_throwable_hint()
	equipment["throwable"] = null
	if _aim_line:
		_aim_line.clear_points()
		_aim_line.visible = false
	_is_holding_grenade = false
	queue_redraw()
	equipment_changed.emit("throwable")


func _return_throwable_to_backpack() -> void:
	var item: ItemData = equipment["throwable"] as ItemData
	if not item:
		return
	_try_add_item(item, 1)


# ========== 投掷物准心提示 ==========

func _update_throwable_hint() -> void:
	var item: ItemData = equipment["throwable"] as ItemData
	if crosshair and crosshair.has_method("set_throwable_hint"):
		var qty := _count_throwable_in_backpack()
		crosshair.set_throwable_hint(item.icon, qty)


func _clear_throwable_hint() -> void:
	if crosshair and crosshair.has_method("clear_throwable_hint"):
		crosshair.clear_throwable_hint()


func _try_dash():
	if _is_dashing or is_dead:
		return
	if stamina < stamina_drain_dash:
		return

	stamina -= stamina_drain_dash

	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir.length() > 0.1:
		_dash_dir = input_dir.normalized()
	else:
		_dash_dir = _facing_to_vec(anim._facing_4dir)
	_is_dashing = true
	_dash_timer = dash_duration
	_dash_start_pos = global_position
	anim.sprite.modulate.a = dash_player_alpha
	_spawn_afterimages()


func _facing_to_vec(facing: String) -> Vector2:
	match facing:
		"right": return Vector2(1, 0)
		"left": return Vector2(-1, 0)
		"up": return Vector2(0, -1)
		"down": return Vector2(0, 1)
		"rightup": return Vector2(1, -1).normalized()
		"rightdown": return Vector2(1, 1).normalized()
		"leftup": return Vector2(-1, -1).normalized()
		"leftdown": return Vector2(-1, 1).normalized()
		_: return Vector2(1, 0)


func _spawn_afterimages():
	for i in range(1, dash_afterimage_count + 1):
		await get_tree().create_timer(dash_afterimage_interval).timeout
		if not _is_dashing:
			break
		var ghost := Sprite2D.new()
		var frames := anim.sprite.sprite_frames
		if frames:
			ghost.texture = frames.get_frame_texture(anim.sprite.animation, anim.sprite.frame)
		ghost.global_position = global_position
		ghost.scale = anim.sprite.scale
		ghost.rotation = anim.sprite.rotation
		ghost.flip_h = anim.sprite.flip_h
		ghost.modulate.a = dash_ghost_alpha
		ghost.z_index = -1
		get_tree().current_scene.add_child(ghost)
		var tw := ghost.create_tween()
		tw.tween_property(ghost, "modulate:a", 0.0, 0.2)
		tw.tween_callback(ghost.queue_free)


func _start_heal_over_time(total_heal: int, duration: float):
	var heal_per_sec: float = float(total_heal) / max(duration, 0.1)
	var elapsed: float = 0.0
	var heal_accum: float = 0.0
	while elapsed < duration:
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1
		if is_dead:
			return
		heal_accum += heal_per_sec * 0.1
		var tick_heal: int = int(heal_accum)
		if tick_heal > 0:
			health = min(health + tick_heal, max_health)
			health_changed.emit(health, max_health)
			heal_accum -= float(tick_heal)


func add_bleeding(duration: float = 300.0):
	bleeding_timer = max(bleeding_timer, duration)

func add_pain(duration: float = 300.0):
	pain_timer = max(pain_timer, duration)

func add_fracture(duration: float = 600.0):
	fracture_timer = max(fracture_timer, duration)
