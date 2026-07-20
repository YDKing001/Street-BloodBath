# ============================================================
# CivilianNPC.gd — 通用路人NPC（中立，不参与战斗）
#
# 职责：
#   - 随机巡逻（idle/walk 状态机）
#   - 视野裁剪（屏幕外停止处理）
#   - 对话气泡（接近按E触发）
#   - 听到枪声加速逃离
#   - 依赖 AutoSprite.gd 自动切帧
#
# 父类：CharacterBody2D
#
# 变量说明（Inspector可调）：
#   move_speed     = 60.0   — 巡逻移动速度（像素/秒）
#   idle_time_min  = 2.0    — 最短休息时间（秒）
#   idle_time_max  = 6.0    — 最长休息时间（秒）
#   walk_time_min  = 3.0    — 最短走动时间（秒）
#   walk_time_max  = 8.0    — 最长走动时间（秒）
#   patrol_radius  = 150.0  — 巡逻范围半径，超出后掉头
#   npc_name       = ""     — NPC名字（对话气泡用）
#   dialogue_lines = []     — 对话内容数组，随机选取一条
#   hearing_range  = 2000.0 — 枪声听力范围（像素）
#   flee_speed     = 120.0  — 听到枪声后逃离速度
#
# 内部变量：
#   _state        — 当前状态：0=休息, 1=走动
#   _timer        — 状态倒计时（秒）
#   _walk_dir     — 走动方向（Vector2）
#   _origin_pos   — 初始位置（巡逻圆心）
#   _is_in_view   — 是否在摄像机视野内
# ============================================================
extends CharacterBody2D

enum State { IDLE, WALKING }

@export var move_speed: float = 60.0
@export var idle_time_min: float = 2.0
@export var idle_time_max: float = 6.0
@export var walk_time_min: float = 3.0
@export var walk_time_max: float = 8.0
@export var patrol_radius: float = 150.0
@export var npc_name: String = ""
@export var dialogue_lines: Array[String] = []
@export var hearing_range: float = 2000.0
@export var flee_speed: float = 120.0
@export var push_cooldown_time: float = 4.0  # 被推后多久再说话（秒）

var _state: int = State.IDLE
var _push_cooldown: float = 0.0
var _pushed_lines: Array[String] = ["撞我干嘛？", "有病吗？", "离我远点。"]
var _blocking_lines: Array[String] = ["别挡路啊。", "请让一让。"]
var _timer: float = 0.0
var _flee_timer: float = 0.0
var _walk_dir: Vector2 = Vector2.ZERO
var _origin_pos: Vector2
var _is_in_view: bool = false

# 斥力推离（即时检测，无冷却：阻塞→绕行→推离→循环）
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
	collision_layer = 4
	collision_mask = 1 | 2
	_origin_pos = global_position
	_stuck_pos = global_position
	add_to_group("civilians")
	_timer = randf_range(idle_time_min, idle_time_max)
	if not SoundManager.sound_heard.is_connected(_on_gunshot):
		SoundManager.sound_heard.connect(_on_gunshot)


func _physics_process(delta: float) -> void:
	# 推离优先
	if _is_pushing:
		_push_timer -= delta
		if _push_timer <= 0.0:
			_is_pushing = false
		else:
			velocity = _push_dir * move_speed * 1.5
			move_and_slide()
			return

	# 夜晚 0:00-6:00 或银行劫案期间，隐藏
	if (TimeManager and TimeManager.game_minute >= 0 and TimeManager.game_minute < 360) or BankRaidController.raid_active:
		hide()
		return

	# 逃离倒计时 → 5秒后消失
	if _flee_timer > 0.0:
		_flee_timer -= delta
		if _flee_timer <= 0.0:
			queue_free()
			return

	# 视野裁剪：只在摄像机视野内激活
	var cam = get_viewport().get_camera_2d()
	_is_in_view = true
	if cam:
		var vs: Vector2 = get_viewport().get_visible_rect().size
		var view_rect: Rect2 = Rect2(cam.global_position - vs * 0.5, vs)
		view_rect = view_rect.grow(200)
		_is_in_view = view_rect.has_point(global_position)
	if not _is_in_view:
		return

	_timer -= delta
	match _state:
		State.IDLE:
			velocity = Vector2.ZERO
			if _timer <= 0:
				_switch_to_walk()
		State.WALKING:
			velocity = _walk_dir * move_speed
			var dist: float = global_position.distance_to(_origin_pos)
			if dist > patrol_radius and _blocked_cooldown <= 0.0:
				_walk_dir = (_origin_pos - global_position).normalized()
			if _timer <= 0:
				_switch_to_idle()

	move_and_slide()
	# 移动单位相互避让（不重置 _stuck_pos，避免误判卡墙→绕行→转圈）
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var other := col.get_collider()
		if not other or not (other.is_in_group("civilians") or other.is_in_group("enemies") or other.is_in_group("player")):
			continue
		var my_dir := _walk_dir if _walk_dir.length() > 0.1 else Vector2.RIGHT
		var my_side := Vector2(-my_dir.y, my_dir.x) * (1.0 if randf() > 0.5 else -1.0)
		global_position += my_side * randf_range(15.0, 25.0)

	# 推撞检测 + 阻力
	_push_cooldown -= delta
	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player and global_position.distance_to(player.global_position) < 40.0:
		# 推回阻力：被推时反方向顶回去
		var push_dir: Vector2 = (global_position - player.global_position).normalized()
		velocity += push_dir * move_speed * 0.5
		move_and_slide()
		# 对话
		if _push_cooldown <= 0.0:
			_push_cooldown = push_cooldown_time
			var text: String
			if _state == State.WALKING:
				text = _blocking_lines[randi() % _blocking_lines.size()]
			else:
				text = _pushed_lines[randi() % _pushed_lines.size()]
			var bubble_scene := load("res://src/dialogue/DialogueBubble.tscn") as PackedScene
			var bubble: Node = bubble_scene.instantiate()
			var d := DialogueData.new()
			d.speaker_name = npc_name
			d.text = text
			d.next_id = -1
			add_child(bubble)
			bubble.start([d])

	# 即时避障：位移不足或碰撞→绕行→推离→循环（带冷却，防止互让→卡墙→绕行→转圈）
	_blocked_cooldown -= delta
	if _state == State.WALKING and not _is_pushing:
		var moved: float = global_position.distance_to(_stuck_pos)
		if moved < 2.0 or get_last_slide_collision():
			_stuck_frames += 1
			if _stuck_frames >= 2 and _blocked_cooldown <= 0.0:
				_handle_blocked()
		else:
			_stuck_frames = 0
		_stuck_pos = global_position

	_update_animation()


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
	var cur_dir := _walk_dir if _walk_dir.length() > 0.1 else Vector2.RIGHT
	var left_dir := Vector2(-cur_dir.y, cur_dir.x)
	var right_dir := Vector2(cur_dir.y, -cur_dir.x)
	if _try_move_dir(left_dir, 30.0):
		_walk_dir = left_dir
		_blocked_cooldown = 0.5
		_stuck_pos = global_position
		return
	if _try_move_dir(right_dir, 30.0):
		_walk_dir = right_dir
		_blocked_cooldown = 0.5
		_stuck_pos = global_position
		return
	_trigger_push()
	_blocked_cooldown = 0.5
	_stuck_pos = global_position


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
	_state = State.WALKING
	_timer = randf_range(walk_time_min, walk_time_max)
	var angles = [0, PI/2.0, PI, PI*3.0/2.0, PI/4.0, PI*3.0/4.0, PI*5.0/4.0, PI*7.0/4.0]
	_walk_dir = Vector2.RIGHT.rotated(angles[randi() % angles.size()])
	_idle_sprite.visible = false
	_walk_sprite.visible = true


func _switch_to_idle() -> void:
	_state = State.IDLE
	_timer = randf_range(idle_time_min, idle_time_max)
	velocity = Vector2.ZERO
	_idle_sprite.visible = true
	_walk_sprite.visible = false


func _update_animation() -> void:
	var dir: String = _get_facing_dir()
	var sprite: AnimatedSprite2D = _idle_sprite
	if _state == State.WALKING:
		sprite = _walk_sprite
	sprite.play(dir)


func _get_facing_dir() -> String:
	if velocity.length() < 5:
		var cur: String = str(_idle_sprite.animation) if _idle_sprite.animation else "down"
		return cur
	var angle: float = velocity.angle()
	if angle > -PI/4.0 and angle <= PI/4.0: return "right"
	elif angle > PI/4.0 and angle <= PI*3.0/4.0: return "down"
	elif angle > PI*3.0/4.0 or angle <= -PI*3.0/4.0: return "left"
	else: return "up"


func _on_gunshot(origin: Vector2, _range: float) -> void:
	if global_position.distance_to(origin) > hearing_range:
		return
	# 朝远离枪声方向加速跑，5 秒后消失
	_flee_timer = 5.0
	var flee_dir: int = -1 if global_position.x < origin.x else 1
	velocity = Vector2(flee_dir * flee_speed, 0)
	_idle_sprite.visible = false
	_walk_sprite.visible = true
	_walk_sprite.speed_scale = 2.0
	_walk_dir = Vector2(flee_dir, 0)
	_state = State.WALKING
	_timer = 5.0


func interact() -> void:
	if dialogue_lines.is_empty():
		return
	var bubble_scene = load("res://src/dialogue/DialogueBubble.tscn")
	var bubble = bubble_scene.instantiate()
	var d := DialogueData.new()
	d.speaker_name = npc_name
	d.text = dialogue_lines[randi() % dialogue_lines.size()]
	d.next_id = -1
	add_child(bubble)
	bubble.start([d])
