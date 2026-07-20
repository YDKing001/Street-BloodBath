# ============================================================
# MeleeController.gd — 近战手刀 + 暗杀系统
#
# 职责：
#   - 贴脸距离左键手刀连击（50px, 35伤害, 120°扇形）
#   - 背后暗杀：E键瞬移贴背 + 一击必杀 + 大型刀光特效
#   - 白色刀剑残影 VFX
#
# 父类：Node（挂 Player 子节点）
# 信号：无
# ============================================================
extends Node

const MELEE_RANGE: float = 50.0
const MELEE_DAMAGE: int = 35
const MELEE_ARC: float = 120.0
const BASE_COOLDOWN: float = 0.25
const MIN_COOLDOWN: float = 0.12
const COMBO_SPEED_STEP: float = 0.026
const COMBO_RESET_TIME: float = 0.5

# 暗杀参数
const ASSASSIN_RANGE: float = 80.0
const ASSASSIN_DAMAGE: int = 9999

var _player: Node2D
var _cooldown: float = 0.0
var _combo_count: int = 0
var _combo_timer: float = 0.0
var _current_cooldown: float = BASE_COOLDOWN

# 暗杀状态
var _assassin_target: Node2D = null
var _assassin_label: Label = null

const SLASH_ANGLES: Array = [30, -30, 60, -60, 0, 45, -45, 15]


func _ready() -> void:
	_player = get_parent() as Node2D
	# 创建暗杀提示标签
	_assassin_label = Label.new()
	_assassin_label.name = "AssassinPrompt"
	_assassin_label.text = "[E] 刺杀"
	_assassin_label.add_theme_font_size_override("font_size", 18)
	_assassin_label.add_theme_color_override("font_color", Color(1, 0.2, 0.05, 1))
	_assassin_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_assassin_label.add_theme_constant_override("outline_size", 3)
	_assassin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_assassin_label.visible = false
	_assassin_label.z_index = 200
	# 不添加为子节点，动态挂到场景


func _process(delta: float) -> void:
	_cooldown = max(0.0, _cooldown - delta)

	if _combo_count > 0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_reset_combo()

	# 暗杀检测
	_update_assassin_check()

	# 暗杀执行
	if _assassin_target and Input.is_action_just_pressed("interact"):
		_execute_assassination()
		get_viewport().set_input_as_handled()


func try_melee() -> bool:
	if _cooldown > 0.0:
		return false
	if not _player or _player.is_dead:
		return false

	var nearest: Node2D = _find_nearest_enemy()
	if not nearest:
		return false

	var dist: float = _player.global_position.distance_to(nearest.global_position)
	if dist > MELEE_RANGE:
		return false

	_perform_melee(nearest)
	return true


# ============================================================
#  暗杀系统
# ============================================================

func _update_assassin_check() -> void:
	if not _player or _player.is_dead:
		_hide_assassin_prompt()
		return

	var best: Node2D = null
	var best_dist: float = ASSASSIN_RANGE + 1.0

	for enemy in _player.get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dying") or enemy.get("collision_layer") == 0:
			continue
		var dist: float = _player.global_position.distance_to(enemy.global_position)
		if dist > ASSASSIN_RANGE:
			continue
		if enemy.get("target") != null:  # 已发现目标，不能暗杀
			continue
		# 玩家在敌人背后：玩家 X 在敌人朝向的反方向
		if _is_behind_enemy(enemy):
			if dist < best_dist:
				best_dist = dist
				best = enemy

	if best:
		if _assassin_target != best:
			_assassin_target = best
			_show_assassin_prompt(best)
		else:
			_update_prompt_position()
	else:
		_hide_assassin_prompt()


func _is_behind_enemy(enemy: Node2D) -> bool:
	# 通过 sprite flip_h 判断敌人朝向
	# flip_h=false → 朝右 → 玩家在左侧(x更小)算背后
	# flip_h=true  → 朝左 → 玩家在右侧(x更大)算背后
	var sprite: Node2D = null
	if enemy.has_node("AnimatedSprite2D"):
		sprite = enemy.get_node("AnimatedSprite2D")
	elif enemy.has_node("AnimationController"):
		var ac := enemy.get_node("AnimationController")
		if ac.has_node("AnimatedSprite2D"):
			sprite = ac.get_node("AnimatedSprite2D")
		elif ac.get("sprite") != null:
			sprite = ac.sprite
	if not sprite:
		return false

	var facing_right: bool = not sprite.flip_h
	var player_x: float = _player.global_position.x
	var enemy_x: float = enemy.global_position.x

	if facing_right:
		return player_x < enemy_x  # 敌朝右，玩家在左即背后
	else:
		return player_x > enemy_x  # 敌朝左，玩家在右即背后


func _show_assassin_prompt(_enemy: Node2D) -> void:
	if not _assassin_label.get_parent():
		_player.get_tree().current_scene.add_child(_assassin_label)
	_assassin_label.visible = true
	_update_prompt_position()


func _update_prompt_position() -> void:
	if not _assassin_target or not is_instance_valid(_assassin_target):
		return
	# 放在敌人头顶，名字上面 ~15px
	var name_offset: float = -60.0  # 名字通常在 -50~-60 位置
	_assassin_label.global_position = _assassin_target.global_position + Vector2(0, name_offset)


func _hide_assassin_prompt() -> void:
	_assassin_target = null
	if _assassin_label:
		_assassin_label.visible = false


func _execute_assassination() -> void:
	if not _assassin_target or not is_instance_valid(_assassin_target):
		return

	var enemy: Node2D = _assassin_target
	var enemy_pos: Vector2 = enemy.global_position
	var player_pos: Vector2 = _player.global_position

	# 确定瞬移目标位置：敌人背后 25px
	var sprite: Node2D = null
	if enemy.has_node("AnimatedSprite2D"):
		sprite = enemy.get_node("AnimatedSprite2D")
	elif enemy.has_node("AnimationController"):
		var ac := enemy.get_node("AnimationController")
		if ac.has_node("AnimatedSprite2D"):
			sprite = ac.get_node("AnimatedSprite2D")
		elif ac.get("sprite") != null:
			sprite = ac.sprite
	var facing_right: bool = true
	if sprite:
		facing_right = not sprite.flip_h
	var behind_pos: Vector2 = enemy_pos + Vector2(-30 if facing_right else 30, -5)

	# 隐藏提示
	_hide_assassin_prompt()

	# 瞬移 + 暗杀动画
	_play_assassin_animation(enemy, player_pos, behind_pos, facing_right)


func _play_assassin_animation(enemy: Node2D, _from_pos: Vector2, to_pos: Vector2, enemy_faces_right: bool) -> void:
	_player.is_invincible = true

	# 瞬移：快速 Tween
	var tw := _player.create_tween()
	tw.tween_property(_player, "global_position", to_pos, 0.08).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		# 命中
		_spawn_assassin_slash(enemy.global_position, enemy_faces_right)
		if _player.has_node("Camera2D"):
			var cam: Camera2D = _player.get_node("Camera2D")
			if cam.has_method("apply_shake"):
				cam.apply_shake(6.0, 0.2)
		# 秒杀
		if enemy.has_method("take_damage"):
			enemy.set("_hit_by_player", true)
			enemy.take_damage(ASSASSIN_DAMAGE, to_pos, 10.0)
			# 惊动附近同伙
			_alert_witnesses(enemy.global_position)
		# 恢复
		_player.is_invincible = false
		_assassin_target = null
	)


func _spawn_assassin_slash(pos: Vector2, enemy_faces_right: bool) -> void:
	# 大型 X 形刀光
	var slash := Node2D.new()
	slash.name = "AssassinSlash"
	slash.global_position = pos
	slash.z_index = 96

	var slash_dir := Vector2(1 if enemy_faces_right else -1, 0)

	for mult in [-1.0, 1.0]:
		var angle := deg_to_rad(35.0 * mult)
		var start_pos := Vector2.ZERO
		var end_pos := slash_dir.rotated(angle) * 70.0
		var pts := PackedVector2Array([start_pos, end_pos])

		var line := Line2D.new()
		line.points = pts
		line.width = 6.0
		line.default_color = Color(1, 1, 1, 0.95)
		line.z_index = 96
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		slash.add_child(line)

		# 扩散残影
		for _j in range(3):
			var ghost := Line2D.new()
			ghost.points = pts
			ghost.width = 3.0
			ghost.default_color = Color(1, 1, 1, 0.4)
			ghost.z_index = 95
			ghost.joint_mode = Line2D.LINE_JOINT_ROUND
			ghost.position = Vector2(randf_range(-10, 10), randf_range(-10, 10))
			slash.add_child(ghost)

	_player.get_tree().current_scene.add_child(slash)

	var tw := slash.create_tween()
	tw.set_parallel(true)
	for child in slash.get_children():
		if child is Line2D:
			tw.tween_property(child, "default_color", Color(1, 1, 1, 0.0), 0.25)
			tw.tween_property(child, "width", 1.0, 0.25)
	tw.tween_property(slash, "scale", Vector2(1.5, 1.5), 0.25)
	tw.tween_callback(slash.queue_free).set_delay(0.25)

	# 血雾粒子
	var burst := GPUParticles2D.new()
	burst.name = "AssassinBlood"
	burst.amount = 15
	burst.lifetime = 0.3
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.global_position = pos
	burst.z_index = 97
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.spread = 180.0
	mat.initial_velocity_min = 60.0
	mat.initial_velocity_max = 200.0
	mat.scale_min = 0.1
	mat.scale_max = 0.4
	mat.color = Color(1, 0.1, 0.1, 0.9)
	mat.damping_min = 3.0
	mat.damping_max = 6.0
	burst.process_material = mat
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	burst.texture = ImageTexture.create_from_image(img)
	_player.get_tree().current_scene.add_child(burst)
	burst.emitting = true
	_player.get_tree().create_timer(0.6).timeout.connect(burst.queue_free)

	AudioManager.play("enemy_hit1", pos, 0.0)


# ============================================================
#  普通近战
# ============================================================

func _find_nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var nearest_dist: float = MELEE_RANGE + 10.0
	for enemy in _player.get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dying"):
			continue
		var d: float = _player.global_position.distance_to(enemy.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = enemy
	return nearest


func _perform_melee(target: Node2D) -> void:
	var dir: Vector2 = (target.global_position - _player.global_position).normalized()
	var player_pos: Vector2 = _player.global_position

	_combo_count += 1
	_combo_timer = COMBO_RESET_TIME
	_current_cooldown = max(MIN_COOLDOWN, BASE_COOLDOWN - COMBO_SPEED_STEP * (_combo_count - 1))
	_cooldown = _current_cooldown

	for enemy in _player.get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dying"):
			continue
		var to_enemy: Vector2 = enemy.global_position - player_pos
		var enemy_dist: float = to_enemy.length()
		if enemy_dist > MELEE_RANGE:
			continue
		var angle: float = rad_to_deg(dir.angle_to(to_enemy))
		if abs(angle) <= MELEE_ARC / 2.0:
			if enemy.has_method("take_damage"):
				enemy.take_damage(MELEE_DAMAGE, player_pos, 3.0)
				enemy.player_attacked_me = true
				enemy._hit_by_player = true

	var slash_angle: float = _pick_slash_angle()
	_spawn_slash(player_pos, dir, slash_angle)

	if _player.has_node("Camera2D"):
		var cam: Camera2D = _player.get_node("Camera2D")
		if cam.has_method("apply_shake"):
			cam.apply_shake(1.5, 0.06)

	AudioManager.play("enemy_hit1", player_pos, -6.0)


func _pick_slash_angle() -> float:
	var idx: int = (_combo_count - 1) % SLASH_ANGLES.size()
	return deg_to_rad(SLASH_ANGLES[idx])


func _spawn_slash(origin: Vector2, dir: Vector2, offset_angle: float) -> void:
	var slash := Node2D.new()
	slash.name = "MeleeSlash"
	slash.global_position = origin + dir * 20.0
	slash.z_index = 95

	var arc_points := PackedVector2Array()
	var arc_steps := 12
	var arc_half := deg_to_rad(50.0)
	var arc_radius: float = MELEE_RANGE * 0.8

	for i in range(arc_steps + 1):
		var a: float = -arc_half + (arc_half * 2.0) * float(i) / float(arc_steps)
		var base_dir := dir.rotated(offset_angle)
		arc_points.append(base_dir.rotated(a) * arc_radius)

	var line := Line2D.new()
	line.points = arc_points
	line.width = 4.0
	line.default_color = Color(1, 1, 1, 0.7)
	line.z_index = 95
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	slash.add_child(line)

	_player.get_tree().current_scene.add_child(slash)

	var tw := slash.create_tween()
	tw.set_parallel(true)
	tw.tween_property(line, "width", 1.0, 0.15)
	tw.tween_property(line, "default_color", Color(1, 1, 1, 0.0), 0.15)
	tw.tween_property(slash, "scale", Vector2(1.3, 1.3), 0.15)
	tw.tween_callback(slash.queue_free).set_delay(0.15)

	for _i in range(2):
		var ghost := Line2D.new()
		ghost.points = arc_points
		ghost.width = 2.0
		ghost.default_color = Color(1, 1, 1, 0.3)
		ghost.z_index = 94
		ghost.joint_mode = Line2D.LINE_JOINT_ROUND
		ghost.position = Vector2(randf_range(-6, 6), randf_range(-6, 6))
		slash.add_child(ghost)
		var tw2 := slash.create_tween()
		tw2.set_parallel(true)
		tw2.tween_property(ghost, "default_color", Color(1, 1, 1, 0.0), 0.12)
		tw2.tween_property(ghost, "position", ghost.position * 2.0, 0.12)


func _reset_combo() -> void:
	_combo_count = 0
	_current_cooldown = BASE_COOLDOWN


func get_combo_count() -> int:
	return _combo_count


func get_current_cooldown() -> float:
	return _current_cooldown


# ============================================================
#  目击系统：暗杀时附近同伙发现主角会一起攻击
# ============================================================

const WITNESS_RANGE: float = 280.0

func _alert_witnesses(assassin_pos: Vector2) -> void:
	var alerted := 0
	for enemy in _player.get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dying"):
			continue
		var dist: float = enemy.global_position.distance_to(assassin_pos)
		if dist > WITNESS_RANGE:
			continue
		# 视线检测：射线需要能检测到敌人 (layer 3, bit 4)
		# mask = 1|4|16 = world + enemy + cover（障碍物遮挡检测）
		var space_state := _player.get_world_2d().direct_space_state
		var query := PhysicsRayQueryParameters2D.create(assassin_pos, enemy.global_position, 1 | 4 | 16)
		query.exclude = [_player]
		var result := space_state.intersect_ray(query)
		if result.is_empty():
			continue  # 没击中任何碰撞体，跳过
		var collider: Node2D = result.collider
		if collider != enemy:
			continue  # 视线被障碍物遮挡，没看见
		# 同伙目击暗杀！设目标 → _switch_state(CHASE) 统一管理追击
		enemy.player_attacked_me = true
		enemy._switch_state(2)  # ChaseEnemy.State.CHASE
		_spawn_alert_mark(enemy.global_position)
		alerted += 1

	if alerted > 0:
		AudioManager.notify_combat()


func _spawn_alert_mark(pos: Vector2) -> void:
	var mark := Label.new()
	mark.name = "AlertMark"
	mark.text = "!"
	mark.add_theme_font_size_override("font_size", 22)
	mark.add_theme_color_override("font_color", Color(1, 0.85, 0.2, 1))
	mark.add_theme_color_override("font_outline_color", Color(0.8, 0.1, 0.1, 1))
	mark.add_theme_constant_override("outline_size", 3)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.global_position = pos + Vector2(0, -45)
	mark.z_index = 200
	_player.get_tree().current_scene.add_child(mark)

	var tw := mark.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mark, "position", mark.position + Vector2(0, -30), 0.8)
	tw.tween_property(mark, "modulate:a", 0.0, 0.8)
	tw.tween_callback(mark.queue_free).set_delay(0.8)
