# CivilianWalker.gd — 人行道单向走动 + 休息 + 推离 + 枪声逃离
extends CharacterBody2D

@export var walk_speed: float = 100.0
@export var flee_speed: float = 130.0
@export var idle_time_min: float = 1.0
@export var idle_time_max: float = 3.0
@export var walk_time_min: float = 4.0
@export var walk_time_max: float = 10.0
@export var sidewalk_y_min: float = 720.0
@export var sidewalk_y_max: float = 820.0
@export var hearing_range: float = 2000.0
@export var despawn_margin: float = 400.0
@export var move_dir: int = 1
@export var flee_boundary_top: float = -9999.0
@export var flee_up_escape: bool = false
@export var push_cooldown_time: float = 4.0

var _state: int = 0
var _timer: float = 0.0
var _flee_timer: float = 0.0
var _push_cooldown: float = 0.0
var _pushed_lines: Array[String] = ["撞我干嘛？", "有病吗？", "离我远点。"]
var _blocking_lines: Array[String] = ["别挡路啊。", "请让一让。"]

var _detour_dir: float = 0.0
var _stuck_pos: Vector2 = Vector2.ZERO
var _stuck_frames: int = 0
var _push_dir: Vector2 = Vector2.ZERO
var _is_pushing: bool = false
var _push_timer: float = 0.0
var _blocked_cooldown: float = 0.0  # _handle_blocked 冷却（秒），防止互让→卡墙→绕行→转圈
const PUSH_TIME: float = 0.2
const SCAN_RANGE: float = 30.0
const SCAN_STEP: float = 15.0

@onready var _idle_sprite: AnimatedSprite2D = $IdleSprite
@onready var _walk_sprite: AnimatedSprite2D = $WalkSprite


func _ready() -> void:
	add_to_group("civilians")
	_timer = randf_range(idle_time_min, idle_time_max)
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	_stuck_pos = global_position
	var shadow_scene := load("res://src/effects/DropShadow.tscn") as PackedScene
	add_child(shadow_scene.instantiate())
	if not SoundManager.sound_heard.is_connected(_on_gunshot):
		SoundManager.sound_heard.connect(_on_gunshot)


func _physics_process(delta: float) -> void:
	if _is_pushing:
		_push_timer -= delta
		if _push_timer <= 0.0:
			_is_pushing = false
		else:
			velocity = _push_dir * walk_speed * 1.5
			move_and_slide()
			return

	# 夜晚 0:00-6:00 或银行劫案期间，隐藏
	if (TimeManager and TimeManager.game_minute >= 0 and TimeManager.game_minute < 360) or BankRaidController.raid_active:
		hide()
		return

	var cam = get_viewport().get_camera_2d()
	if not cam:
		return
	var cam_x: float = cam.global_position.x
	var half_w: float = get_viewport().get_visible_rect().size.x / 2.0

	var dist_from_cam: float = abs(global_position.x - cam_x)
	if _state != 2 and dist_from_cam > half_w + despawn_margin:
		queue_free()
		return

	_timer -= delta
	_detour_dir = move_toward(_detour_dir, 0.0, delta * 3.0)
	match _state:
		0:
			velocity = Vector2.ZERO
			if _timer <= 0:
				_switch_to_walk()
		1:
			velocity = Vector2(move_dir * walk_speed * 0.4, _detour_dir * walk_speed * 0.6)
			if _timer <= 0:
				_switch_to_idle()
		2:
			_flee_timer -= delta
			if _flee_timer <= 0.0:
				queue_free()
				return
			if flee_up_escape:
				velocity = Vector2(0, -flee_speed)
				if global_position.y <= flee_boundary_top:
					queue_free()
					return
			else:
				velocity = Vector2(move_dir * flee_speed, 0)
				if dist_from_cam > half_w + 600.0:
					queue_free()
					return

	global_position.y = clamp(global_position.y, sidewalk_y_min, sidewalk_y_max)
	move_and_slide()
	# 移动单位相互避让（不重置 _stuck_pos，避免误判卡墙→绕行→转圈）
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var other := col.get_collider()
		if not other or not (other.is_in_group("civilians") or other.is_in_group("enemies") or other.is_in_group("player")):
			continue
		var my_dir := Vector2.RIGHT * move_dir
		var my_side := Vector2(-my_dir.y, my_dir.x) * (1.0 if randf() > 0.5 else -1.0)
		global_position += my_side * randf_range(15.0, 25.0)

	# 推撞对话
	_push_cooldown -= delta
	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player and global_position.distance_to(player.global_position) < 40.0:
		if _push_cooldown <= 0.0:
			_push_cooldown = push_cooldown_time
			var text: String
			if _state == 1:
				text = _blocking_lines[randi() % _blocking_lines.size()]
			else:
				text = _pushed_lines[randi() % _pushed_lines.size()]
			var bubble_scene := load("res://src/dialogue/DialogueBubble.tscn") as PackedScene
			var bubble: Node = bubble_scene.instantiate()
			var d := DialogueData.new()
			d.speaker_name = ""
			d.text = text
			d.next_id = -1
			add_child(bubble)
			bubble.start([d])

	if _state == 0:
		_idle_sprite.visible = true
		_walk_sprite.visible = false
		var a: String = "right" if move_dir == 1 else "left"
		if _idle_sprite.sprite_frames and _idle_sprite.sprite_frames.has_animation(a):
			_idle_sprite.play(a)
	else:
		_idle_sprite.visible = false
		_walk_sprite.visible = true
		var a: String = "right" if move_dir == 1 else "left"
		if _walk_sprite.sprite_frames and _walk_sprite.sprite_frames.has_animation(a):
			_walk_sprite.play(a)

	# 即时避障：位移不足或碰撞→绕行→推离→循环（带冷却，防止互让→卡墙→绕行→转圈）
	_blocked_cooldown -= delta
	if _state == 1 and not _is_pushing:
		var moved: float = global_position.distance_to(_stuck_pos)
		if moved < 2.0 or get_last_slide_collision():
			_stuck_frames += 1
			if _stuck_frames >= 2 and _blocked_cooldown <= 0.0:
				_handle_blocked()
		else:
			_stuck_frames = 0
		_stuck_pos = global_position


func _try_move_dir(test_dir: Vector2, dist: float) -> bool:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + test_dir * dist, collision_mask)
	query.exclude = [self]
	return space.intersect_ray(query).is_empty()


func _handle_blocked() -> void:
	if _blocked_cooldown > 0.0:
		return
	_stuck_frames = 0
	_stuck_pos = global_position
	if _try_move_dir(Vector2.UP, 30.0):
		_detour_dir = -1.0
		_blocked_cooldown = 0.5
		return
	if _try_move_dir(Vector2.DOWN, 30.0):
		_detour_dir = 1.0
		_blocked_cooldown = 0.5
		return
	_trigger_push()
	_blocked_cooldown = 0.5


func _trigger_push() -> void:
	var space := get_world_2d().direct_space_state
	var blocked_sum := Vector2.ZERO
	var blocked_count := 0
	for deg in range(0, 360, int(SCAN_STEP)):
		var rad := deg_to_rad(float(deg))
		var scan_dir := Vector2.RIGHT.rotated(rad)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + scan_dir * SCAN_RANGE, 1)
		query.exclude = [self]
		if not space.intersect_ray(query).is_empty():
			blocked_sum += scan_dir
			blocked_count += 1
	if blocked_count > 0:
		_push_dir = -blocked_sum.normalized()
		_push_dir += Vector2(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2))
		_push_dir = _push_dir.normalized()
	else:
		_push_dir = -velocity.normalized() if velocity.length() > 0 else Vector2.UP
	_push_timer = PUSH_TIME
	_is_pushing = true


func _switch_to_walk() -> void:
	_state = 1
	_timer = randf_range(walk_time_min, walk_time_max)


func _switch_to_idle() -> void:
	_state = 0
	_timer = randf_range(idle_time_min, idle_time_max)
	velocity = Vector2.ZERO


func _on_gunshot(origin: Vector2, _range: float) -> void:
	if _state == 2: return
	if global_position.distance_to(origin) > hearing_range: return
	_state = 2
	move_dir = -1 if global_position.x < origin.x else 1
	_walk_sprite.speed_scale = 2.0
	_flee_timer = 5.0


func interact() -> void:
	pass
