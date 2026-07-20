# ============================================================
# EnemyBase.gd — 敌人基类
#
# 职责（本文件管什么）：
#   - 受击、扣血、护甲减伤、击退（Tween平滑位移 + 穿墙检测）
#   - 死亡流程、掉落背包、环境溅血（墙壁+地面血点）、血池贴图
#   - 射击执行（_shoot）：生成子弹、弹壳、枪口火焰、枪声广播
#   - 换弹（弹匣式，一次性补满）、受击硬直、闪避冲刺
#   - can_shoot 的位掩码仲裁（ShootLock 枚举）
#
# 不负责（交给子类）：
#   - AI行为（巡逻/追踪/攻击/调查/返回）
#   - 喊话、卡死脱困、斥力推离、挤压脱困
#
# 继承关系：
#   父类：CharacterBody2D
#   子类：ChaseEnemy.gd（重写了 _ready / _physics_process / take_damage）
#
# 关键状态变量（权威来源）：
#   is_hostile — 本文件是权威
#   is_dying   — 本文件是权威
#   can_shoot  — 本文件仲裁（位掩码），子类只读，禁止直接赋值
#
# 已知耦合点：
#   - EnemyBase._physics_process 包含基本的追踪+射击逻辑，
#     但 ChaseEnemy 类型的敌人完全不走它（被子类 _chase_update 替代）
#   - take_damage 被子类重写，修改时注意子类是否调用了 super()
#   - 新增致盲/冰冻等机制时，在 ShootLock 中加新位即可，不动其他代码
# ============================================================
extends CharacterBody2D

@export var max_health: int = 100
@export var move_speed: float = 100.0
@export var detect_range: float = 400.0
@export var shoot_range: float = 400.0
@export var shoot_interval: float = 1.0
@export var damage: int = 10
@export var faction: String = "faction_gang"
@export var money_drop: int = 10
@export var muzzle_distance: float = 28.0
@export var loot_pool: Array[Dictionary] = []
@export var is_hostile: bool = false
@export var start_hostile: bool = false
@export var ignore_unarmed_player: bool = true
@export var hear_range: float = 5000.0
@export var hearing_range: float = 5000.0
@export var dialogue_lines: Array = []
@export var npc_name: String = ""
@export var knockback_distance: float = 25.0
@export var hit_stun_duration: float = 0.15
@export var attack_windup: float = 0.25
@export var hit_sounds: Array[AudioStream] = []
@export var shoot_sound: String = "pistol"
@export var reload_sound: String = "reload"
@export var muzzle_flash_texture: Texture2D
@export var body_armor: int = 0
@export var body_armor_durability: int = 0
@export var head_armor: int = 0
@export var head_armor_durability: int = 0
@export var enable_combat_dash: bool = false
@export var dash_chance: float = 0.6
@export var dash_distance: float = 120.0
@export var dash_speed_mult: float = 2.5
@export var dash_cooldown: float = 3.0
@export var burst_chance: float = 0.0
@export var burst_count_min: int = 3
@export var burst_count_max: int = 6
@export var burst_fire_rate: float = 0.1
@export var throwable_scene: PackedScene
@export var throwable_scene_alt: PackedScene
@export var throwable_cooldown: float = 10.0
@export var throwable_chance: float = 0.3

enum ShootLock {
	STUNNED = 1,
	RELOADING = 2,
	FIRING = 4,
	HIT_STUNNED = 8,
	DASHING = 16,
	DYING = 32,
}

var health: int = max_health
var bleeding_timer: float = 0.0
var pain_timer: float = 0.0
var _effect_tick_timer: float = 0.0
var shoot_ctrl: ShootController
var _can_shoot_bits: int = 0
var can_shoot: bool:
	get: return _can_shoot_bits == 0
	set(value): pass

var target: Node2D = null
var is_dying: bool = false
var is_stunned: bool = false
var _rolling: bool = false
var _invincible: bool = false
var _ammo: int = 7
var _reloading: bool = false
var _strafe_dir: int = 1
var _charge_frames: int = 0
var _lock_move_dir: Vector2 = Vector2.ZERO
var _lock_move_frames: int = 0
var _bubble: Node2D = null
var _name_label: Label
var _has_barked: bool = false
var _mflash: GPUParticles2D
var _mlight: PointLight2D
var _hit_player: AudioStreamPlayer2D
var _death_player: AudioStreamPlayer2D
var _stun_timer: Timer
var _last_attacker_pos: Vector2 = Vector2.ZERO
var _next_hit_is_head: bool = false
var _hit_by_player: bool = false
var _is_dashing: bool = false
var _dash_dir: Vector2 = Vector2.ZERO
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _original_detect_range: float = 0.0
var _in_smoke: bool = false
var _smoke_count: int = 0
var _shot_from_smoke: bool = false
var player_attacked_me: bool = false
var _killed_by_player: bool = false  # 玩家是否参与了击杀（用于 die() 奖励）
var _debug_timer: float = 0.0

@onready var anim: AnimationController = $AnimationController
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var shoot_timer: Timer = $ShootTimer

var bullet_scene: PackedScene = preload("res://src/bullets/Bullet.tscn")
var shell_scene: PackedScene = preload("res://src/weapons/Shell.tscn")
var loot_bag_scene: PackedScene = preload("res://src/level/EnemyLootBag.tscn")
const WALL_BLOOD_TEX := preload("res://assets/sprites/bloodTexture/blood_splatter_wall.png")
var _blood_pool_textures: Array = [
	preload("res://assets/sprites/bloodTexture/bloodPool01.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool02.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool03.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool04.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool05.png"),
]
const DROP_BLOOD_TEX := preload("res://assets/sprites/bloodTexture/bloodDrop.png")
var blood_particles_scene: PackedScene = preload("res://src/effects/BloodParticles.tscn")
var bubble_scene: PackedScene = preload("res://src/dialogue/DialogueBubble.tscn")

var _death_sounds: Array = [
	preload("res://assets/sound_effect/enemyDeath01.mp3"),
	preload("res://assets/sound_effect/enemyDeath02.mp3"),
	preload("res://assets/sound_effect/enemyDeath03.mp3"),
	preload("res://assets/sound_effect/enemyDeath04.mp3"),
	preload("res://assets/sound_effect/enemyDeath05.mp3"),
]

signal enemy_died()

func _on_time_changed(_day: int, _tod: int, _minute: int) -> void:
	var is_night := (TimeManager.game_minute >= 0 and TimeManager.game_minute < 360)
	if start_hostile:
		# 生成器产出的帮派：白天清除
		if not is_night and faction == "faction_gang":
			queue_free()
		return
	match faction:
		"faction_police", "faction_mercenary", "faction_gang":
			if is_night:
				_disable_node()
			else:
				_enable_node()

func _disable_node() -> void:
	visible = false
	set_physics_process(false)
	set_process(false)
	collision_layer = 0
	collision_mask = 0
	remove_from_group("enemies")

func _enable_node() -> void:
	visible = true
	set_physics_process(true)
	set_process(true)
	collision_layer = 3  # enemy layer
	collision_mask = 1 | 2 | 4  # world + player + enemy
	add_to_group("enemies")

func _lock_shoot(lock: int):
	_can_shoot_bits |= lock

func _unlock_shoot(lock: int):
	_can_shoot_bits &= ~lock

func _ready() -> void:
	add_to_group(faction)
	add_to_group("enemies")
	# 昼夜切换：预置巡逻兵夜晚/白天开关
	if not start_hostile:
		if TimeManager.time_changed.is_connected(_on_time_changed):
			TimeManager.time_changed.disconnect(_on_time_changed)
		TimeManager.time_changed.connect(_on_time_changed)
		# 加载时立即同步当前时间状态
		_on_time_changed(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)
	collision_mask = 1 | 2 | 4
	LockOnManager.register_enemy(self)
	shoot_timer.wait_time = shoot_interval

	# 射击控制器
	shoot_ctrl = ShootController.new()
	shoot_ctrl.fire_rate = shoot_interval
	shoot_ctrl.burst_chance = burst_chance
	shoot_ctrl.burst_count_min = burst_count_min
	shoot_ctrl.burst_count_max = burst_count_max
	shoot_ctrl.burst_fire_rate = burst_fire_rate
	shoot_ctrl.attack_windup = attack_windup
	shoot_ctrl.stun_ended.connect(_on_stun_ended)
	add_child(shoot_ctrl)

	var bp: GPUParticles2D = blood_particles_scene.instantiate()
	bp.name = "BloodParticles"
	add_child(bp)

	_mflash = GPUParticles2D.new()
	_mflash.name = "MuzzleFlash"
	_mflash.amount = 8
	_mflash.lifetime = 0.1
	_mflash.one_shot = true
	_mflash.explosiveness = 1.0
	_mflash.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mflash.emitting = false
	if muzzle_flash_texture:
		_mflash.texture = muzzle_flash_texture
	else:
		var ftex := load("res://assets/sprites/pistolFlash.png")
		if ftex:
			_mflash.texture = ftex
	var fmat := ParticleProcessMaterial.new()
	fmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	fmat.direction = Vector3(1, 0, 0)
	fmat.spread = 60.0
	fmat.initial_velocity_min = 40.0
	fmat.initial_velocity_max = 120.0
	fmat.scale_min = 0.2
	fmat.scale_max = 0.6
	fmat.color = Color(1, 0.85, 0.1, 1)
	_mflash.process_material = fmat
	add_child(_mflash)

	_mlight = PointLight2D.new()
	_mlight.name = "MuzzleLight"
	_mlight.enabled = false
	_mlight.energy = 0.0
	var limg := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	limg.fill(Color(0, 0, 0, 0))
	var lc := Color(1, 0.9, 0.4, 1)
	for y in 64:
		for x in 64:
			var dx: float = (float(x) - 32.0) / 32.0
			var dy: float = (float(y) - 32.0) / 32.0
			var d: float = dx * dx + dy * dy
			if d < 1.0:
				var a: float = (1.0 - d) * (1.0 - d)
				limg.set_pixel(x, y, Color(lc.r, lc.g, lc.b, a))
	_mlight.texture = ImageTexture.create_from_image(limg)
	_mlight.texture_scale = 2.0
	_mlight.color = Color(1, 0.85, 0.2)
	_mlight.z_index = 100
	add_child(_mlight)

	_stun_timer = Timer.new()
	_stun_timer.one_shot = true
	_stun_timer.wait_time = hit_stun_duration
	_stun_timer.timeout.connect(_on_stun_end)
	add_child(_stun_timer)

	_hit_player = AudioStreamPlayer2D.new()
	_hit_player.name = "HitSound"
	_hit_player.max_distance = 1000
	_hit_player.volume_db = -5.0
	add_child(_hit_player)

	_death_player = AudioStreamPlayer2D.new()
	_death_player.name = "DeathSound"
	_death_player.max_distance = 2000
	add_child(_death_player)

	if npc_name != "":
		_name_label = Label.new()
		_name_label.text = npc_name
		_name_label.size = Vector2(100, 20)
		_name_label.position = Vector2(-50, -80)
		_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name = str(get_instance_id())
		call_deferred("add_child", _name_label)
		_name_label.hide()

	if has_node("HeadBox") and $HeadBox.area_entered.is_connected(_on_headbox_hit):
		pass
	else:
		if has_node("HeadBox"):
			$HeadBox.area_entered.connect(_on_headbox_hit)
	if has_node("HurtBox") and $HurtBox.area_entered.is_connected(_on_hurtbox_hit):
		pass
	else:
		if has_node("HurtBox"):
			$HurtBox.area_entered.connect(_on_hurtbox_hit)

	is_hostile = true

func _on_headbox_hit(_area: Area2D) -> void:
	_next_hit_is_head = true

func _on_hurtbox_hit(_area: Area2D) -> void:
	_next_hit_is_head = false

func _on_stun_end() -> void:
	is_stunned = false
	_unlock_shoot(ShootLock.HIT_STUNNED)

func _on_stun_ended() -> void:
	_unlock_shoot(ShootLock.STUNNED)
	#print("[EnemyBase] 致盲结束: ", name)

func _process(delta: float) -> void:
	# 负面效果倒计时
	_effect_tick_timer += delta
	if _effect_tick_timer >= 5.0:
		_effect_tick_timer = 0.0
		if bleeding_timer > 0:
			health -= 1
			bleeding_timer -= 5.0
			if health <= 0 and not is_dying:
				die()
				return
		if pain_timer > 0:
			health -= 1
			pain_timer -= 5.0
			if health <= 0 and not is_dying:
				die()
				return

	_debug_timer += delta
	if _debug_timer > 3.0:
		_debug_timer = 0.0
		# print("[视野] ", name, " 当前 detect_range=", detect_range, " smoke_count=", _smoke_count, " original=", _original_detect_range)

	if is_dying or is_hostile:
		if _name_label:
			_name_label.hide()
		return

	var player: Node = get_tree().get_first_node_in_group("player")
	if not player:
		return
	var dist: float = global_position.distance_to(player.global_position)
	if dist < 60:
		if _name_label:
			_name_label.show()
		if Input.is_action_just_pressed("interact"):
			interact()
	else:
		if _name_label:
			_name_label.hide()

func _physics_process(delta: float) -> void:
	_process_dash(delta)
	if _is_dashing:
		return

	if is_dying or _rolling or _reloading or is_stunned:
		return

	if not is_hostile:
		velocity = Vector2.ZERO
		move_and_slide()
		var p = get_tree().get_first_node_in_group("player")
		if p:
			anim.sprite.flip_h = p.global_position.x < global_position.x
		anim.play_idle()
		return

	if target == null:
		_find_target()
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()
		return

	var dist: float = global_position.distance_to(target.global_position)
	var dir: Vector2 = (target.global_position - global_position).normalized()
	anim.update_facing(Vector2.ZERO, dir)
	muzzle_marker.position = dir * muzzle_distance

	var can_see: bool = _has_line_of_sight(dir, dist)

	if _charge_frames > 0:
		_charge_frames -= 1
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif dist > shoot_range:
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif dist <= shoot_range and can_shoot and can_see:
		velocity = Vector2.ZERO
		move_and_slide()
		if not shoot_ctrl.windup_active:
			shoot_ctrl.windup_active = true
			shoot_ctrl.windup_remaining = attack_windup
		if shoot_ctrl.windup_remaining > 0.0:
			shoot_ctrl.windup_remaining -= get_physics_process_delta_time()
			anim.play_idle()
		else:
			shoot_ctrl.windup_active = false
			anim.play_shoot(dir)
			_shoot()
	elif dist <= shoot_range and not can_see:
		if _lock_move_frames <= 0:
			var flank = Vector2(-dir.y, dir.x) * _strafe_dir
			if _blocked_ahead(dir):
				if not _blocked_ahead(flank):
					_lock_move_dir = flank
				elif not _blocked_ahead(-flank):
					_strafe_dir *= -1
					_lock_move_dir = -flank
				else:
					_lock_move_dir = -dir
			else:
				_lock_move_dir = dir
			_lock_move_frames = 30
		_lock_move_frames -= 1
		velocity = _lock_move_dir * move_speed
		move_and_slide()
		anim.play_walk(_lock_move_dir)
	elif dist < shoot_range * 0.5:
		velocity = -dir * move_speed * 0.5
		move_and_slide()
		anim.play_walk(dir)
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()

func _blocked_ahead(dir: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + dir * 50, 1)
	query.exclude = [self]
	return not space_state.intersect_ray(query).is_empty()

func _has_line_of_sight(dir: Vector2, dist: float) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + dir * dist, 1 | 2)
	query.exclude = [self]
	var result = space_state.intersect_ray(query)
	if result.is_empty():
		return true
	var collider = result.collider
	return collider == target

func _find_target() -> void:
	var nearest_dist: float = detect_range
	var nearest_target: Node2D = null

	for ef in ["faction_player", "faction_police", "faction_gang"]:
		if ef == faction:
			continue
		for enemy in get_tree().get_nodes_in_group(ef):
			if enemy == self:
				continue
			var d: float = global_position.distance_to(enemy.global_position)
			if d < nearest_dist:
				nearest_dist = d
				nearest_target = enemy
	target = nearest_target

func _shoot() -> void:
	_lock_shoot(ShootLock.FIRING)
	_ammo -= 1
	var bullet: Area2D = bullet_scene.instantiate()
	bullet.position = muzzle_marker.global_position
	if target:
		bullet.direction = (target.global_position - muzzle_marker.global_position).normalized()
	else:
		bullet.direction = Vector2(1, 0)
	bullet.damage = damage
	bullet.shooter_faction = faction
	bullet.shooter = self
	get_tree().current_scene.add_child(bullet)
	_eject_shell()

	_mflash.global_position = muzzle_marker.global_position
	_mflash.rotation = bullet.direction.angle()
	_mflash.restart()
	_mlight.global_position = muzzle_marker.global_position
	_mlight.enabled = true
	_mlight.energy = 0.2
	var ltw := create_tween()
	ltw.tween_property(_mlight, "energy", 0.0, 0.1)
	ltw.tween_callback(func(): _mlight.enabled = false)

	AudioManager.play(shoot_sound, muzzle_marker.global_position, 0.0, false)
	_broadcast_gunshot(muzzle_marker.global_position)

	if not _has_barked:
		_has_barked = true
		var barks: Array = get("combat_barks") if "combat_barks" in self else []
		if not barks.is_empty() and _bubble == null:
			var d: DialogueData = DialogueData.new()
			d.speaker_name = npc_name
			d.text = barks[randi() % barks.size()]
			d.next_id = -1
			_bubble = bubble_scene.instantiate()
			add_child(_bubble)
			_bubble.start([d])
			_bubble.dialogue_finished.connect(_on_dialogue_finished)

	if _ammo <= 0:
		_start_reload()
	else:
		shoot_timer.start()
		await shoot_timer.timeout
		_unlock_shoot(ShootLock.FIRING)

func _broadcast_gunshot(origin: Vector2) -> void:
	SoundManager.emit_sound(origin, 800.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == self or not enemy.has_method("hear_gunshot"):
			continue
		var d: float = origin.distance_to(enemy.global_position)
		if d <= enemy.hear_range:
			enemy.hear_gunshot(origin)

func hear_gunshot(_origin: Vector2) -> void:
	if is_hostile or is_dying:
		return
	is_hostile = true
	if _bubble:
		_bubble.queue_free()
		_bubble = null
	if _name_label:
		_name_label.hide()

func _eject_shell() -> void:
	var dir: Vector2 = (target.global_position - global_position).normalized() if target else Vector2(1, 0)
	var shell = shell_scene.instantiate()
	var eject_pos = muzzle_marker.global_position - dir * 12
	shell.global_position = eject_pos + Vector2(randf_range(-4, 4), randf_range(-4, 4))
	shell.z_index = 5
	get_tree().current_scene.add_child(shell)

	var side = Vector2(-dir.y, dir.x) * (1.0 if randf() > 0.5 else -1.0)
	var tween = shell.create_tween()
	tween.set_parallel()
	tween.tween_property(shell, "position", shell.position + side * 20 + Vector2(0, -12), 0.3)
	tween.tween_property(shell, "rotation", randf_range(8, 15) * side.x, 0.5)
	var fade = shell.create_tween()
	fade.tween_interval(0.5)
	fade.tween_property(shell, "modulate:a", 0.0, 0.4)
	fade.tween_callback(shell.queue_free)

func _on_shot_missed() -> void:
	_charge_frames = 30

func _start_reload() -> void:
	_lock_shoot(ShootLock.RELOADING)
	_reloading = true
	var dir = (target.global_position - global_position).normalized() if target else Vector2(1, 0)
	AudioManager.play(reload_sound, global_position, 6.0)
	anim.play_reload(dir)
	await get_tree().create_timer(1.0).timeout
	_ammo = 7
	_reloading = false
	_unlock_shoot(ShootLock.RELOADING)

func interact() -> void:
	if is_dying or is_hostile:
		return
	if _bubble != null:
		_bubble.advance()
		return

	var lines: Array = dialogue_lines
	if lines.is_empty():
		var fallback: DialogueData = DialogueData.new()
		fallback.speaker_name = npc_name
		fallback.text = "..."
		fallback.next_id = -1
		lines = [fallback]

	_bubble = bubble_scene.instantiate()
	add_child(_bubble)
	_bubble.start(lines)
	_bubble.dialogue_finished.connect(_on_dialogue_finished)

func _on_dialogue_finished() -> void:
	_bubble = null

func take_damage(amount: int, attacker_pos: Vector2 = Vector2.ZERO, knockback_force: float = 5.0) -> void:
	if is_dying or _invincible:
		return
	is_hostile = true
	if _hit_by_player:
		player_attacked_me = true
		# 同阵营目击：通知附近同伙玩家是敌人
		_alert_faction_witnesses()
	_killed_by_player = _hit_by_player  # 只记最后一击是否是玩家
	_hit_by_player = false
	AudioManager.notify_combat()

	# 被烟雾中的玩家攻击 → 允许还击
	if not _in_smoke:
		var player = get_tree().get_first_node_in_group("player")
		if player and player.has_meta("smoke_count") and player.get_meta("smoke_count") > 0:
			_shot_from_smoke = true

	# 护甲减伤
	var actual: int = amount
	var is_head: bool = _next_hit_is_head
	_next_hit_is_head = false
	if is_head and head_armor > 0 and head_armor_durability > 0:
		var ratio: float = float(head_armor) / 30.0
		actual = int(ceil(float(amount) * (1.0 - ratio * 0.30)))
		head_armor_durability = max(0, head_armor_durability - amount)
		if head_armor_durability <= 0:
			head_armor_durability = 0
			head_armor = 0
	elif not is_head and body_armor > 0 and body_armor_durability > 0:
		var ratio: float = float(body_armor) / 60.0
		actual = int(ceil(float(amount) * (1.0 - ratio * 0.60)))
		body_armor_durability = max(0, body_armor_durability - amount)
		if body_armor_durability <= 0:
			body_armor_durability = 0
			body_armor = 0

	DamageManager.spawn(actual, global_position)
	health -= actual

	AudioManager.play("enemy_hit1" if randf() < 0.5 else "enemy_hit2", global_position, 0.0, false)

	var kb_dir: Vector2 = Vector2.ZERO
	if attacker_pos != Vector2.ZERO:
		kb_dir = (global_position - attacker_pos).normalized()
		_last_attacker_pos = attacker_pos

	# 击退（穿墙检测 + Tween 平滑位移）
	if kb_dir != Vector2.ZERO and knockback_force > 0.0:
		var target_pos: Vector2 = _get_knockback_target(kb_dir, knockback_force * 3.0)
		var tw := create_tween()
		tw.tween_property(self, "global_position", target_pos, 0.08)
		velocity = Vector2.ZERO
		is_stunned = true
		_lock_shoot(ShootLock.HIT_STUNNED)
		shoot_ctrl.windup_active = false
		shoot_ctrl.windup_remaining = 0.0
		_stun_timer.start(hit_stun_duration)

	$BloodParticles.spray(kb_dir if kb_dir != Vector2.ZERO else Vector2(1, 0))

	if health <= 0:
		await get_tree().create_timer(0.10).timeout
		die()
		return

	# 横向冲刺闪避（特警/雇佣兵）
	if enable_combat_dash and _dash_cooldown_timer <= 0.0 and randf() < dash_chance:
		_start_dash(attacker_pos)
		return

	# 枪击负面效果（敌人无骨折，只流血/疼痛）
	if knockback_force <= 5.0 and randf() < 0.3:
		if randf() < 0.5:
			add_bleeding(300.0)
		else:
			add_pain(300.0)

	anim.play_hit()
	_flash_red()
	if randf() < 0.6 and anim.sprite.sprite_frames.has_animation("fangun_right"):
		_do_roll(kb_dir if kb_dir != Vector2.ZERO else Vector2(1, 0))


func _process_dash(delta: float) -> void:
	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer = max(0.0, _dash_cooldown_timer - delta)

	if not _is_dashing:
		return

	_dash_timer -= delta
	if _dash_timer <= 0.0:
		_is_dashing = false
		_invincible = false
		velocity = Vector2.ZERO
		_dash_cooldown_timer = dash_cooldown
		_unlock_shoot(ShootLock.DASHING)
	else:
		velocity = _dash_dir * move_speed * dash_speed_mult
		move_and_slide()
		anim.play_walk(_dash_dir)


func _start_dash(attacker_pos: Vector2) -> void:
	_is_dashing = true
	_invincible = true
	is_stunned = false
	_lock_shoot(ShootLock.DASHING)
	shoot_ctrl.windup_active = false
	shoot_ctrl.windup_remaining = 0.0

	var dir: Vector2 = Vector2.RIGHT
	if attacker_pos != Vector2.ZERO:
		dir = (global_position - attacker_pos).normalized()

	var side := Vector2(-dir.y, dir.x) if randf() < 0.5 else Vector2(dir.y, -dir.x)
	_dash_dir = side
	_dash_timer = dash_distance / (move_speed * dash_speed_mult)
	_dash_cooldown_timer = 0.0



func _get_knockback_target(dir: Vector2, dist: float) -> Vector2:
	var space_state := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + dir * dist, collision_mask)
	query.exclude = [self]
	var result := space_state.intersect_ray(query)
	if result:
		return result.position - dir * 5.0
	else:
		return global_position + dir * dist


func _flash_red() -> void:
	anim.sprite.modulate = Color.RED
	var t := create_tween()
	t.tween_property(anim.sprite, "modulate", Color.WHITE, 0.80)

func _do_roll(dir: Vector2) -> void:
	_rolling = true
	_invincible = true
	anim.play_roll(dir)
	var elapsed: float = 0
	const ROLL_TIME: float = 0.45
	const ROLL_SPEED: float = 180.0
	while elapsed < ROLL_TIME:
		if is_queued_for_deletion() or not is_inside_tree():
			return
		var step = dir * ROLL_SPEED * get_physics_process_delta_time()
		move_and_collide(step)
		elapsed += get_physics_process_delta_time()
		await get_tree().physics_frame
	_rolling = false
	_invincible = false

# 同阵营目击传播：当本敌人被玩家攻击，通知附近同阵营敌人
func _alert_faction_witnesses() -> void:
	const WITNESS_RANGE: float = 500.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == self or not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dying"):
			continue
		if enemy.get("faction") != faction:
			continue  # 不同阵营不管
		if enemy.get("player_attacked_me"):
			continue  # 已经知道玩家是敌人
		var d := global_position.distance_to(enemy.global_position)
		if d <= WITNESS_RANGE:
			enemy.set("player_attacked_me", true)
			enemy.set("is_hostile", true)
			if enemy.has_method("_switch_state"):
				enemy._switch_state(2)  # ChaseEnemy.State.CHASE

func die() -> void:
	_lock_shoot(ShootLock.DYING)
	is_dying = true
	var death_sfx = _death_sounds[randi() % _death_sounds.size()]
	_death_player.stream = death_sfx
	_death_player.pitch_scale = randf_range(0.85, 1.15)
	_death_player.volume_db = randf_range(0.0, 10.0)
	_death_player.play()
	LockOnManager.unregister_enemy(self)
	collision_layer = 0
	collision_mask = 0
	$HurtBox.set_deferred("monitoring", false)
	$HeadBox.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	enemy_died.emit()
	# 击杀计数 + 通知（仅玩家击杀的）
	if _killed_by_player:
		var p := get_tree().get_first_node_in_group("player")
		if p:
			var name_str: String = ""
			match faction:
				"faction_police":
					p.kills_police += 1; name_str = "特警" if npc_name == "特警" else "警察"
				"faction_gang":
					p.kills_gang += 1; name_str = "帮派成员"
				"faction_mercenary":
					p.kills_mercenary += 1; name_str = "雇佣兵"
			p.show_kill_notification(name_str)
		# 任务系统：击杀进度
		if QuestManager:
			QuestManager.on_enemy_killed(faction)
			# 银行劫案：通知击杀
			# 升级系统：击杀经验（少量）
			if p and p.has_node("SkillSystem"):
				var ss := p.get_node("SkillSystem")
				if ss and ss.has_method("add_xp"):
					var xp_amount: int = randi_range(10, 30)
					ss.add_xp(xp_amount)
					# 血怒击杀：延长技能时间 + 回血
					if ss.has_method("on_blood_rush_kill"):
						ss.on_blood_rush_kill()
	# 银行劫案：通知击杀（所有人死了都算，不限于玩家击杀）
	BankRaidController.notify_raid_enemy_killed(faction)
	anim.play_dead()
	call_deferred("_cleanup")

func _cleanup() -> void:
	set_physics_process(false)

	var blood := Sprite2D.new()
	var idx := randi() % _blood_pool_textures.size()
	blood.texture = _blood_pool_textures[idx]
	blood.global_position = global_position
	if idx in [0, 3, 4]:
		blood.rotation = randf_range(-0.3, 0.3)
	else:
		blood.rotation = randf_range(0, TAU)
	blood.scale = Vector2(1, 1) * randf_range(0.7, 1.3)
	if randf() > 0.5:
		blood.scale.x *= -1
	blood.modulate.a = randf_range(0.5, 0.8)
	blood.z_index = -1
	get_tree().current_scene.add_child(blood)

	_spawn_environment_blood()

	var bag: Area2D = loot_bag_scene.instantiate()
	bag.global_position = global_position
	bag.money_amount = money_drop
	bag.faction = faction

	for entry in loot_pool:
		if randf() < entry.get("chance", 1.0):
			var qty: int = randi_range(entry.get("min_qty", 1), entry.get("max_qty", 1))
			if qty > 0:
				var item: ItemData = entry.get("item")
				var bag_entry: Dictionary = { "item": item, "quantity": qty }
				# 防弹衣/头盔继承敌人当前护甲耐久
				if item and item.item_type == ItemData.ItemType.ARMOR:
					var dur: int = -1
					if item.armor_value <= 30:
						dur = head_armor_durability
					else:
						dur = body_armor_durability
					if dur > 0:
						var dup_item: ItemData = item.duplicate(true)
						dup_item.current_durability = dur
						bag_entry["item"] = dup_item
				bag.loot_items.append(bag_entry)

	get_tree().current_scene.add_child(bag)

	await get_tree().create_timer(2.0).timeout
	queue_free()


# ========== 环境溅血 ==========

func _spawn_environment_blood() -> void:
	var dir := Vector2.RIGHT
	if _last_attacker_pos != Vector2.ZERO:
		dir = (global_position - _last_attacker_pos).normalized()
	else:
		dir = Vector2.RIGHT.rotated(randf() * TAU)

	var base_angle := dir.angle()
	var cone_half := deg_to_rad(60.0)
	var space := get_world_2d().direct_space_state
	var scene := get_tree().current_scene

	# 墙壁血迹射线 12~16 条，长度 40~72
	var wall_count := randi_range(12, 16)
	for _i in range(wall_count):
		var a := base_angle + randf_range(-cone_half, cone_half)
		var ray_dir := Vector2.RIGHT.rotated(a)
		var length := randf_range(40.0, 72.0)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + ray_dir * length, 1)
		query.exclude = [self]
		var result := space.intersect_ray(query)
		if result.is_empty():
			continue

		var sprite := Sprite2D.new()
		sprite.global_position = result.position
		sprite.texture = WALL_BLOOD_TEX
		sprite.scale = Vector2.ONE * randf_range(0.2, 0.5)
		sprite.rotation = randf_range(0, TAU)
		sprite.modulate.a = randf_range(0.7, 0.9)
		sprite.z_index = 10
		scene.add_child(sprite)

		var tw := sprite.create_tween()
		tw.tween_interval(randf_range(3.0, 6.0))
		tw.tween_property(sprite, "modulate:a", 0.0, 2.0)
		tw.tween_callback(sprite.queue_free)

	# 地面小血点 10~16 个，散布 ±40
	var drop_count := randi_range(10, 16)
	for _i in range(drop_count):
		var a := base_angle + randf_range(-cone_half, cone_half)
		var ray_dir := Vector2.RIGHT.rotated(a)
		var dist := randf_range(24.0, 48.0)
		var pos := global_position + ray_dir * dist + Vector2(randf_range(-40, 40), randf_range(-40, 40))

		var sprite := Sprite2D.new()
		sprite.global_position = pos
		sprite.texture = DROP_BLOOD_TEX
		sprite.scale = Vector2.ONE * randf_range(0.15, 0.4)
		sprite.rotation = randf_range(0, TAU)
		sprite.modulate.a = randf_range(0.7, 0.9)
		sprite.z_index = -1
		scene.add_child(sprite)

		var tw := sprite.create_tween()
		tw.tween_interval(randf_range(3.0, 6.0))
		tw.tween_property(sprite, "modulate:a", 0.0, 2.0)
		tw.tween_callback(sprite.queue_free)


# ========== 投掷物 ==========

func set_detect_range(r: float):
	if _smoke_count == 0:
		_original_detect_range = detect_range
	_smoke_count += 1
	detect_range = r
	_in_smoke = true
	_shot_from_smoke = false
	# print("[视野] ", name, " detect_range: ", _original_detect_range, " → ", r, " count=", _smoke_count)

func reset_detect_range():
	_smoke_count -= 1
	# print("[视野] ", name, " detect_range: ", detect_range, " → ", _original_detect_range, " count=", _smoke_count)
	if _smoke_count <= 0:
		_smoke_count = 0
		_in_smoke = false
		detect_range = _original_detect_range

func stun(duration: float):
	shoot_ctrl.stun(duration)
	_lock_shoot(ShootLock.STUNNED)
	shoot_timer.stop()
	_reloading = false
	#print("[EnemyBase] 被致盲: ", name, " duration=", duration)

func _throw_grenade() -> void:
	var scene = throwable_scene
	if throwable_scene_alt and randf() > 0.5:
		scene = throwable_scene_alt
	if not scene:
		return
	if not is_instance_valid(target):
		return
	var throwable = scene.instantiate()
	var dir: Vector2 = (target.global_position - global_position).normalized()
	var dist: float = min(global_position.distance_to(target.global_position) * 0.9, 600.0)
	var target_pos: Vector2 = global_position + dir * dist
	throwable.throw_to(global_position, target_pos, self)
	get_tree().current_scene.add_child(throwable)


func add_bleeding(duration: float = 300.0):
	bleeding_timer = max(bleeding_timer, duration)

func add_pain(duration: float = 300.0):
	pain_timer = max(pain_timer, duration)
