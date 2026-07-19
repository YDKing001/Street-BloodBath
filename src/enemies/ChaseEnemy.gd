# ============================================================
# ChaseEnemy.gd — 迈阿密热线式AI状态机
#
# 职责（本文件管什么）：
#   - 四状态AI：PATROL / INVESTIGATE / CHASE / RETURN
#   - 巡逻：随机方向漫步，闲逛喊话
#   - 调查：听到枪声冲向声源
#   - 追击：追踪目标，进入攻击范围后交给 EnemyBase._shoot()
#   - 斥力推离、卡死脱困、挤压脱困
#   - 投掷物决策（冷却就绪时概率投掷）
#   - 战斗喊话（"放下枪！"）
#
# 不负责：
#   - 射击执行（交给父类 EnemyBase._shoot()）
#   - 受击、死亡、掉落（交给父类）
#   - can_shoot 管理（由父类 ShootLock 仲裁，本文件只读）
#
# 继承：EnemyBase.gd
#
# 重写了父类的：
#   - _ready（增加 AI 初始化 + SoundManager 连接）
#   - _physics_process（完全重写，使用自己的状态机）
#   - take_damage（增加状态切换，然后调用 super()）
#
# ⚠️ 修改注意事项：
#   - _chase_update 中的射击逻辑是本文件的核心，修改前先对照 EnemyBase._physics_process
#   - 不要在本文件中直接设置 can_shoot（它是只读属性，赋值会被忽略）
#   - 投掷物逻辑在 _chase_update 第280-284行
# ============================================================
extends "res://src/enemies/EnemyBase.gd"

enum State { PATROL, INVESTIGATE, CHASE, RETURN }

@export var max_chase_range: float = 1200.0
@export var investigate_speed_mult: float = 1.4
@export var is_sentry: bool = false
@export var horizontal_only: bool = false
@export var patrol_range: float = 100.0
@export var warning_duration: float = 5.0

@export var patrol_barks: Array = []
@export var combat_barks: Array[String] = ["把枪放下！", "放下武器！"]

var _state: int = State.PATROL
var _bark_timer: float = 0.0
var _origin_pos: Vector2
var _investigate_pos: Vector2
var _investigate_wait: float = 0.0
var _patrol_dir: Vector2 = Vector2.RIGHT
var _patrol_timer: float = 0.0
var _bark_cooldown: float = 0.0
var _skip_combat_bark: bool = false
var _throwable_timer: float = 0.0
var _warning_timer: float = 0.0
var _warning_active: bool = false

var _stuck_timer: float = 0.0
var _stuck_pos: Vector2 = Vector2.ZERO
var _stuck_cooldown: float = 0.0
var _push_timer: float = 0.0
var _push_dir: Vector2 = Vector2.ZERO
var _is_pushing: bool = false
var _debug_repl: Vector2 = Vector2.ZERO
var _debug_origin: Vector2 = Vector2.ZERO
var _debug_repl_alpha: float = 0.0
var _squeeze_timer: float = 0.0
const STUCK_WINDOW: float = 0.8
const STUCK_THRESHOLD: float = 8.0
const PUSH_COOLDOWN: float = 10.0
const PUSH_TIME: float = 0.4
const PUSH_SPEED: float = 1.0
const FALLBACK_TIME: float = 0.5
const SQUEEZE_THRESHOLD: float = 1.0
const SCAN_RANGE: float = 30.0
const SCAN_STEP: float = 10.0


func _ready() -> void:
	super._ready()
	_origin_pos = global_position
	_stuck_pos = global_position
	_throwable_timer = throwable_cooldown * 0.5

	if not SoundManager.sound_heard.is_connected(_on_sound_heard):
		SoundManager.sound_heard.connect(_on_sound_heard)

	if faction == "faction_gang" or faction == "faction_police" or faction == "faction_mercenary":
		is_hostile = true
		var t := _find_faction_target()
		if t:
			target = t
			_switch_state(State.CHASE)


func hear_gunshot(origin: Vector2) -> void:
	_on_sound_heard(origin, hear_range)


func _physics_process(delta: float) -> void:
	_process_dash(delta)

	if _throwable_timer > 0.0:
		_throwable_timer -= delta
	if _bark_cooldown > 0.0:
		_bark_cooldown -= delta
	_debug_repl_alpha = max(0.0, _debug_repl_alpha - delta / 2.0)

	if is_dying or _rolling or _reloading or is_stunned or _is_dashing:
		return

	match _state:
		State.PATROL:
			_patrol_update()
		State.INVESTIGATE:
			_investigate_update(delta)
		State.CHASE:
			_chase_update(delta)
		State.RETURN:
			_return_update()

	_check_squeeze(delta)
	queue_redraw()


func _draw() -> void:
	if _debug_origin == Vector2.ZERO:
		return
	var ol := to_local(_debug_origin)
	var c := Color.RED; c.a = _debug_repl_alpha; draw_line(ol, ol + _debug_repl * 60.0, c, 2.0)


# ========== 巡逻 ==========

func _patrol_update() -> void:
	# 劫案时间：走向银行，路上扫描敌对阵营
	if BankRaidController.raid_active and faction != "faction_player":
		var t := _find_faction_target()
		if t:
			target = t
			_switch_state(State.CHASE)
			return
		var dir := (BankRaidController.raid_target - global_position).normalized()
		velocity = dir * move_speed
		anim.update_facing(velocity, dir)
		anim.play_walk(dir)
		move_and_slide()
		return

	if not is_sentry:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			var to_player: float = global_position.distance_to(player.global_position)
			if to_player < detect_range and _can_see_player(player):
				if not ignore_unarmed_player or _player_has_weapon(player):
					_warning_active = true
					_warning_timer = warning_duration
					player_attacked_me = true  # 标记玩家为敌对
					_switch_state(State.CHASE)
					return

	if is_sentry or _bubble:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			anim.sprite.flip_h = player.global_position.x < global_position.x
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()
		return
	anim.sprite.flip_h = false

	if not patrol_barks.is_empty() and not is_sentry:
		_bark_timer -= get_physics_process_delta_time()
		if _bark_timer <= 0.0 and _bubble == null:
			var d: DialogueData = DialogueData.new()
			d.speaker_name = npc_name
			d.text = patrol_barks[randi() % patrol_barks.size()]
			d.next_id = -1
			_bubble = bubble_scene.instantiate()
			add_child(_bubble)
			_bubble.start([d])
			_bubble.dialogue_finished.connect(_on_dialogue_finished)
			_bark_timer = randf_range(4.0, 10.0)

	var to_origin: float = global_position.distance_to(_origin_pos)
	_patrol_timer -= get_physics_process_delta_time()

	if _patrol_timer <= 0.0 or _blocked_ahead(_patrol_dir) or to_origin > patrol_range:
		_pick_patrol_dir(to_origin)

	if _patrol_dir == Vector2.ZERO:
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()
	else:
		velocity = _patrol_dir * move_speed * 0.4
		anim.update_facing(velocity, _patrol_dir)
		anim.play_walk(_patrol_dir)
		move_and_slide()


func _pick_patrol_dir(to_origin: float) -> void:
	if to_origin > patrol_range:
		if horizontal_only:
			_patrol_dir = Vector2.RIGHT if _origin_pos.x > global_position.x else Vector2.LEFT
		else:
			_patrol_dir = (_origin_pos - global_position).normalized()
	else:
		if horizontal_only:
			_patrol_dir = Vector2.RIGHT if randf() > 0.5 else Vector2.LEFT
		else:
			var angles = [-0.785, -0.393, 0.0, 0.393, 0.785, 1.178, 1.571]
			var base = Vector2.RIGHT.rotated(angles[randi() % angles.size()])
			_patrol_dir = base * (1.0 if randf() > 0.5 else -1.0)

	if randf() < 0.2:
		_patrol_dir = Vector2.ZERO
		_patrol_timer = randf_range(0.8, 1.5)
	else:
		_patrol_timer = randf_range(1.5, 3.5)


# ========== 调查 ==========

func _investigate_update(delta: float) -> void:
	if _handle_push(delta):
		return

	var to_target: float = global_position.distance_to(_investigate_pos)
	if to_target < 16.0:
		_investigate_wait -= delta
		if _investigate_wait <= 0.0:
			_switch_state(State.RETURN)
		return

	var player = get_tree().get_first_node_in_group("player")
	if player:
		var to_player: float = global_position.distance_to(player.global_position)
		if to_player < detect_range and _can_see_player(player):
			if not ignore_unarmed_player or _player_has_weapon(player):
				_switch_state(State.CHASE)
				return

	var dir: Vector2 = (_investigate_pos - global_position).normalized()
	velocity = dir * move_speed * investigate_speed_mult
	anim.update_facing(velocity, dir)
	anim.play_walk(dir)
	move_and_slide()
	_check_stuck(delta, dir)


# ========== 追击 ==========

func _chase_update(delta: float) -> void:
	if _handle_push(delta):
		return

	if faction == "faction_gang" or faction == "faction_police" or faction == "faction_mercenary":
		target = _find_faction_target()
		if target == null:
			# 兜底：直接找玩家
			target = get_tree().get_first_node_in_group("player")
			if target == null:
				velocity = Vector2.ZERO
				move_and_slide()
				anim.play_idle()
				return
	else:
		target = get_tree().get_first_node_in_group("player")
		if target == null:
			_switch_state(State.RETURN)
			return
		if ignore_unarmed_player and not _player_has_weapon(target):
			_switch_state(State.PATROL)
			return

	var to_player: float = global_position.distance_to(target.global_position)
	if to_player > max_chase_range:
		_switch_state(State.RETURN)
		return

	if not _skip_combat_bark:
		_try_combat_bark()
	_skip_combat_bark = false

	var dir: Vector2 = (target.global_position - global_position).normalized()
	anim.update_facing(Vector2.ZERO, dir)
	muzzle_marker.position = dir * muzzle_distance

	if _warning_active and not start_hostile:
		var pw = target.get("weapon")
		if not pw or not pw.weapon_data or pw.weapon_data.weapon_name == "手枪":
			_warning_active = false
			_switch_state(State.PATROL)
			return
		_warning_timer -= delta
		if _warning_timer <= 0.0:
			_warning_active = false
		else:
			velocity = Vector2.ZERO
			move_and_slide()
			anim.play_idle()
			return

	var can_see: bool = _can_see_player(target)
	var target_in_smoke: bool = target and target.has_meta("smoke_count") and target.get_meta("smoke_count") > 0
	var smoke_block: bool = _in_smoke or target_in_smoke

	# 烟雾门：敌人在烟外，目标在烟内 → 禁止一切行动（除非被烟内攻击）
	if target and target.is_in_group("player"):
		if not _in_smoke and target_in_smoke and not self._shot_from_smoke:
			velocity = Vector2.ZERO
			move_and_slide()
			anim.play_idle()
			return

	if _charge_frames > 0:
		_charge_frames -= 1
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif to_player > shoot_range:
		# 烟雾中超越视野：原地待命，不追击
		if smoke_block:
			velocity = Vector2.ZERO
			move_and_slide()
			anim.play_idle()
			return
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif to_player <= shoot_range and can_see:
		# 烟雾中视野受限：超出 detect_range 视为看不见
		if smoke_block and to_player > 100.0:
			velocity = Vector2.ZERO
			move_and_slide()
			anim.play_idle()
			return
		# 闪光致盲：禁止射击但保留移动
		if shoot_ctrl.stun_remaining > 0:
			velocity = Vector2.ZERO
			move_and_slide()
			anim.play_idle()
			return
		velocity = Vector2.ZERO
		move_and_slide()

		# 投掷物：冷却就绪时概率投掷，替代本次射击
		if throwable_scene and _throwable_timer <= 0.0 and randf() < throwable_chance:
			if target and global_position.distance_to(target.global_position) < shoot_range * 1.5:
				_throw_grenade()
				_throwable_timer = throwable_cooldown
				shoot_ctrl.fire_timer = shoot_interval

		# 连射中：按 burst 射速连续开火
		if shoot_ctrl.burst_remaining > 0:
			shoot_ctrl.burst_timer -= delta
			if shoot_ctrl.burst_timer <= 0.0:
				shoot_ctrl.burst_timer = shoot_ctrl.burst_fire_rate
				anim.play_shoot(dir)
				_shoot()
				shoot_ctrl.burst_remaining -= 1
				if shoot_ctrl.burst_remaining <= 0:
					shoot_ctrl.fire_timer = shoot_interval * 1.5
				else:
					shoot_ctrl.fire_timer = shoot_ctrl.burst_fire_rate
			else:
				anim.play_shoot(dir)
		elif shoot_ctrl.fire_timer > 0.0:
			shoot_ctrl.fire_timer -= delta
			anim.play_idle()
		else:
			if not shoot_ctrl.windup_active:
				shoot_ctrl.windup_active = true
				shoot_ctrl.windup_remaining = shoot_ctrl.attack_windup
			if shoot_ctrl.windup_remaining > 0.0:
				shoot_ctrl.windup_remaining -= delta
				anim.play_idle()
			else:
				shoot_ctrl.windup_active = false
				if shoot_ctrl.burst_chance > 0.0 and randf() < shoot_ctrl.burst_chance:
					shoot_ctrl.burst_remaining = randi_range(shoot_ctrl.burst_count_min, shoot_ctrl.burst_count_max) - 1
					shoot_ctrl.burst_timer = 0.0
					anim.play_shoot(dir)
					_shoot()
					shoot_ctrl.fire_timer = shoot_ctrl.burst_fire_rate
				else:
					anim.play_shoot(dir)
					_shoot()
					shoot_ctrl.fire_timer = shoot_interval
	elif to_player <= shoot_range and not can_see:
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
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()

	_check_stuck(delta, dir)


# ========== 返回 ==========

func _return_update() -> void:
	if _handle_push(0.0):
		return

	var to_origin: float = global_position.distance_to(_origin_pos)
	if to_origin < 16.0:
		_switch_state(State.PATROL)
		return

	var dir: Vector2 = (_origin_pos - global_position).normalized()
	velocity = dir * move_speed
	anim.update_facing(velocity, dir)
	anim.play_walk(dir)
	move_and_slide()


# ========== 斥力推离 ==========

func _handle_push(delta: float) -> bool:
	if not _is_pushing:
		return false

	_push_timer -= delta
	if _push_timer <= 0.0:
		_is_pushing = false
		return false

	var last_safe := global_position
	velocity = _push_dir * move_speed * PUSH_SPEED
	anim.update_facing(velocity, _push_dir)
	anim.play_walk(_push_dir)
	move_and_slide()
	var space := get_world_2d().direct_space_state
	var sq := PhysicsShapeQueryParameters2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10.0
	sq.shape = shape
	sq.transform = Transform2D(0.0, global_position)
	sq.collision_mask = 1
	sq.exclude = [self]
	if not space.intersect_shape(sq).is_empty():
		global_position = last_safe
	return true


func _try_move_dir(test_dir: Vector2, dist: float) -> bool:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + test_dir * dist, collision_mask)
	query.exclude = [self]
	return space.intersect_ray(query).is_empty()


func _handle_blocked(cur_dir: Vector2) -> void:
	_stuck_timer = 0
	_stuck_pos = global_position
	var left_dir := Vector2(-cur_dir.y, cur_dir.x)
	var right_dir := Vector2(cur_dir.y, -cur_dir.x)
	if _try_move_dir(left_dir, 30.0):
		global_position += left_dir * 30.0
		_stuck_pos = global_position
		return
	if _try_move_dir(right_dir, 30.0):
		global_position += right_dir * 30.0
		_stuck_pos = global_position
		return
	_trigger_push(cur_dir)
	_stuck_pos = global_position


func _check_stuck(delta: float, dir: Vector2) -> void:
	if _stuck_cooldown > 0.0:
		_stuck_timer = 0.0
		return
	var moved: float = global_position.distance_to(_stuck_pos)
	if moved < STUCK_THRESHOLD:
		_stuck_timer += delta
		if _stuck_timer >= STUCK_WINDOW:
			_trigger_push(dir)
	else:
		_stuck_timer = 0.0
	_stuck_pos = global_position
	_throwable_timer = throwable_cooldown * 0.5

func _trigger_push(cur_dir: Vector2) -> void:
	_stuck_cooldown = PUSH_COOLDOWN
	_stuck_timer = 0.0
	_debug_origin = global_position

	var blocked_sum := Vector2.ZERO
	var blocked_count := 0
	var space := get_world_2d().direct_space_state
	for deg in range(0, 360, int(SCAN_STEP)):
		var rad := deg_to_rad(float(deg))
		var scan_dir := Vector2.RIGHT.rotated(rad)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + scan_dir * SCAN_RANGE, 1)
		query.exclude = [self]
		if not space.intersect_ray(query).is_empty():
			blocked_sum += scan_dir
			blocked_count += 1

	if blocked_count > 0:
		_push_dir = -(blocked_sum.normalized())
		_push_dir += Vector2(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2))
		_push_dir = _push_dir.normalized()
		_debug_repl = _push_dir
		_debug_repl_alpha = 1.0
		_push_timer = PUSH_TIME
	else:
		_push_dir = -cur_dir.normalized()
		_push_timer = FALLBACK_TIME

	_is_pushing = true


# ========== 挤压脱困 ==========

func _check_squeeze(delta: float) -> void:
	var count := get_slide_collision_count()
	if count >= 2:
		_squeeze_timer += delta
		if _squeeze_timer >= SQUEEZE_THRESHOLD:
			_squeeze_timer = 0.0
			_try_squeeze_teleport()
	else:
		_squeeze_timer -= delta * 2.0
		if _squeeze_timer < 0.0:
			_squeeze_timer = 0.0


func _try_squeeze_teleport() -> void:
	var space := get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = 8.0

	var radius := 20.0
	while radius <= 200.0:
		for _t in range(8):
			if _try_teleport_pos(space, shape, radius):
				return
		radius += 20.0

	_squeeze_force_push()

	radius = 220.0
	while radius <= 300.0:
		for _t in range(12):
			if _try_teleport_pos(space, shape, radius):
				return
		radius += 20.0


func _try_teleport_pos(space: PhysicsDirectSpaceState2D, shape: CircleShape2D, radius: float) -> bool:
	var angle := randf() * TAU
	var test_pos := global_position + Vector2.RIGHT.rotated(angle) * radius

	var shape_query := PhysicsShapeQueryParameters2D.new()
	shape_query.shape = shape
	shape_query.transform = Transform2D(0.0, test_pos)
	shape_query.collision_mask = 1
	shape_query.exclude = [self]
	if not space.intersect_shape(shape_query).is_empty():
		return false

	var ray_query := PhysicsRayQueryParameters2D.create(global_position, test_pos, 1)
	ray_query.exclude = [self]
	if not space.intersect_ray(ray_query).is_empty():
		return false

	global_position = test_pos
	return true


func _squeeze_force_push() -> void:
	var blocked_sum := Vector2.ZERO
	var blocked_count := 0
	var space := get_world_2d().direct_space_state
	for deg in range(0, 360, int(SCAN_STEP)):
		var rad := deg_to_rad(float(deg))
		var scan_dir := Vector2.RIGHT.rotated(rad)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + scan_dir * SCAN_RANGE, 1)
		query.exclude = [self]
		if not space.intersect_ray(query).is_empty():
			blocked_sum += scan_dir
			blocked_count += 1

	if blocked_count > 0:
		global_position += -(blocked_sum.normalized()) * 30.0
	else:
		global_position += Vector2(0, -50)


# ========== 状态切换 ==========

func _switch_state(new_state: int) -> void:
	if new_state == State.CHASE and _state != State.CHASE:
		var label: String = npc_name
		if label == "":
			label = name
		var tname: String = "null"
		if target:
			tname = target.name
		print("[敌人生成] ", label, " 进入CHASE, target=", tname)
	_state = new_state
	if new_state != State.CHASE:
		target = null
		_warning_active = false
	if new_state == State.INVESTIGATE:
		_investigate_wait = 1.5
	if new_state != State.CHASE:
		is_hostile = false
	else:
		is_hostile = true
	_stuck_timer = 0.0
	_is_pushing = false
	_push_timer = 0.0


# ========== 其余 ==========

func _try_combat_bark() -> void:
	if _skip_combat_bark:
		return
	if combat_barks.is_empty() or _bubble != null or _bark_cooldown > 0.0:
		return
	var d: DialogueData = DialogueData.new()
	d.speaker_name = npc_name
	d.text = combat_barks[randi() % combat_barks.size()]
	d.next_id = -1
	_bubble = bubble_scene.instantiate()
	add_child(_bubble)
	_bubble.start([d])
	_bubble.dialogue_finished.connect(_on_dialogue_finished)
	_bark_cooldown = randf_range(3.0, 7.0)


func _on_sound_heard(sound_pos: Vector2, _sound_range: float) -> void:
	if is_dying:
		return
	var dist: float = global_position.distance_to(sound_pos)
	if dist > hearing_range:
		return
	_skip_combat_bark = true
	_investigate_pos = sound_pos
	if _state != State.CHASE:
		if start_hostile:
			_switch_state(State.CHASE)
		else:
			_switch_state(State.INVESTIGATE)


func _player_has_weapon(player: Node2D) -> bool:
	var pw = player.get("weapon")
	if not pw:
		return false
	return pw.get("weapon_data") != null


func _find_faction_target() -> Node2D:
	var opposing_groups: Array[String] = []
	if player_attacked_me:
		opposing_groups.append("faction_player")
	if BankRaidController.raid_active:
		if faction == "faction_gang":
			opposing_groups.append_array(["faction_police", "faction_mercenary"])
		elif faction == "faction_police":
			opposing_groups.append_array(["faction_gang", "faction_mercenary"])
		elif faction == "faction_mercenary":
			opposing_groups.append_array(["faction_gang", "faction_police"])

	var nearest: Node2D = null
	var nearest_dist: float = hearing_range
	for group_name in opposing_groups:
		for enemy in get_tree().get_nodes_in_group(group_name):
			if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
				continue
			if enemy == self:
				continue
			var d := global_position.distance_to(enemy.global_position)
			if d < nearest_dist:
				nearest_dist = d
				nearest = enemy
	return nearest


func _can_see_player(player: Node2D) -> bool:
	var dist: float = global_position.distance_to(player.global_position)

	# 烟雾截断视线：任一方在烟里，视野一律 100 像素
	var player_in_smoke: bool = player.has_meta("smoke_count") and player.get_meta("smoke_count") > 0
	if (_in_smoke or player_in_smoke) and dist > 100.0:
		return false

	var dir: Vector2 = (player.global_position - global_position).normalized()
	return _has_line_of_sight(dir, dist)


func take_damage(amount: int, attacker_pos: Vector2 = Vector2.ZERO, knockback_force: float = 5.0) -> void:
	is_hostile = true
	player_attacked_me = true  # 标记玩家为敌对
	AudioManager.notify_combat()
	if _state != State.CHASE:
		if attacker_pos != Vector2.ZERO:
			_investigate_pos = attacker_pos
		else:
			var p = get_tree().get_first_node_in_group("player")
			if p:
				_investigate_pos = p.global_position
		_switch_state(State.CHASE)
	super.take_damage(amount, attacker_pos, knockback_force)
