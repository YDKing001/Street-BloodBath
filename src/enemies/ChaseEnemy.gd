# src/enemies/ChaseEnemy.gd — 迈阿密热线式AI状态机
extends "res://src/enemies/EnemyBase.gd"

enum State { PATROL, INVESTIGATE, CHASE, RETURN }

@export var max_chase_range: float = 1200.0
@export var investigate_speed_mult: float = 1.4
@export var is_sentry: bool = false
@export var horizontal_only: bool = false
@export var patrol_range: float = 100.0

@export var patrol_barks: Array = []
@export var combat_barks: Array[String] = ["放下枪！", "放下武器！"]

var _state: int = State.PATROL
var _bark_timer: float = 0.0
var _origin_pos: Vector2
var _investigate_pos: Vector2
var _investigate_wait: float = 0.0
var _patrol_dir: Vector2 = Vector2.RIGHT
var _patrol_timer: float = 0.0
var _detour_frames: int = 0
var _bark_cooldown: float = 0.0


func _ready() -> void:
	super._ready()
	_origin_pos = global_position

	if not SoundManager.sound_heard.is_connected(_on_sound_heard):
		SoundManager.sound_heard.connect(_on_sound_heard)


func hear_gunshot(origin: Vector2) -> void:
	_on_sound_heard(origin, hear_range)


func _physics_process(delta: float) -> void:
	if _bark_cooldown > 0.0:
		_bark_cooldown -= delta

	if is_dying or _rolling or _reloading:
		return

	match _state:
		State.PATROL:
			_patrol_update()
		State.INVESTIGATE:
			_investigate_update(delta)
		State.CHASE:
			_chase_update()
		State.RETURN:
			_return_update()


func _patrol_update() -> void:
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


func _investigate_update(delta: float) -> void:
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
			_switch_state(State.CHASE)
			return

	var dir: Vector2 = (_investigate_pos - global_position).normalized()
	velocity = dir * move_speed * investigate_speed_mult
	anim.update_facing(velocity, dir)
	anim.play_walk(dir)
	move_and_slide()


func _chase_update() -> void:
	target = get_tree().get_first_node_in_group("player")
	if target == null:
		_switch_state(State.RETURN)
		return

	var to_player: float = global_position.distance_to(target.global_position)
	if to_player > max_chase_range:
		_switch_state(State.RETURN)
		return

	var dir: Vector2 = (target.global_position - global_position).normalized()
	anim.update_facing(Vector2.ZERO, dir)
	muzzle_marker.position = dir * muzzle_distance

	var can_see: bool = _can_see_player(target)

	if _blocked_ahead(dir):
		if _detour_frames <= 0:
			var up_dir := Vector2(dir.x, -abs(dir.x) - 0.5)
			var down_dir := Vector2(dir.x, abs(dir.x) + 0.5)
			if not _blocked_ahead(up_dir.normalized()):
				dir = up_dir.normalized()
			elif not _blocked_ahead(down_dir.normalized()):
				dir = down_dir.normalized()
			_detour_frames = 30
		else:
			_detour_frames -= 1

	if _charge_frames > 0:
		_charge_frames -= 1
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif to_player > shoot_range:
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif to_player <= shoot_range and can_shoot and can_see:
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_shoot(dir)
		_shoot()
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


func _return_update() -> void:
	var to_origin: float = global_position.distance_to(_origin_pos)
	if to_origin < 16.0:
		_switch_state(State.PATROL)
		return

	var dir: Vector2 = (_origin_pos - global_position).normalized()
	velocity = dir * move_speed
	anim.update_facing(velocity, dir)
	anim.play_walk(dir)
	move_and_slide()


func _switch_state(new_state: int) -> void:
	_state = new_state
	target = null
	if new_state == State.INVESTIGATE:
		_investigate_wait = 1.5
	if new_state != State.CHASE:
		is_hostile = false
	else:
		is_hostile = true


func _on_sound_heard(sound_pos: Vector2, _sound_range: float) -> void:
	if is_dying:
		return
	var dist: float = global_position.distance_to(sound_pos)
	if dist > hear_range:
		return

	if not combat_barks.is_empty() and _bubble == null and _bark_cooldown <= 0.0:
		var d: DialogueData = DialogueData.new()
		d.speaker_name = npc_name
		d.text = combat_barks[randi() % combat_barks.size()]
		d.next_id = -1
		_bubble = bubble_scene.instantiate()
		add_child(_bubble)
		_bubble.start([d])
		_bubble.dialogue_finished.connect(_on_dialogue_finished)
		_bark_cooldown = randf_range(3.0, 7.0)

	match _state:
		State.PATROL, State.RETURN:
			_investigate_pos = sound_pos
			_switch_state(State.INVESTIGATE)
		State.INVESTIGATE:
			if dist < global_position.distance_to(_investigate_pos):
				_investigate_pos = sound_pos
				_investigate_wait = 1.5


func _can_see_player(player: Node2D) -> bool:
	var dir: Vector2 = (player.global_position - global_position).normalized()
	var dist: float = global_position.distance_to(player.global_position)
	return _has_line_of_sight(dir, dist)


func take_damage(amount: int) -> void:
	if is_dying or _invincible:
		return
	is_hostile = true
	if _state != State.CHASE:
		var p = get_tree().get_first_node_in_group("player")
		if p:
			_investigate_pos = p.global_position
		_switch_state(State.CHASE)
	DamageManager.spawn(amount, global_position)
	health -= amount
	var dir = (target.global_position - global_position).normalized() if target else Vector2(1, 0)

	if health <= 0:
		die()
		return

	anim.play_hit()
	_flash_red()
	if randf() < 0.6 and anim.sprite.sprite_frames.has_animation("fangun_right"):
		_do_roll(dir)
