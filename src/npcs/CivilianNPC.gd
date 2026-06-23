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

var _state: int = State.IDLE
var _timer: float = 0.0
var _walk_dir: Vector2 = Vector2.ZERO
var _origin_pos: Vector2
var _is_in_view: bool = false

@onready var _idle_sprite: AnimatedSprite2D = $IdleSprite
@onready var _walk_sprite: AnimatedSprite2D = $WalkSprite


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 2
	_origin_pos = global_position
	add_to_group("civilians")
	_timer = randf_range(idle_time_min, idle_time_max)
	if not SoundManager.sound_heard.is_connected(_on_gunshot):
		SoundManager.sound_heard.connect(_on_gunshot)


func _physics_process(delta: float) -> void:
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
			if dist > patrol_radius:
				_walk_dir = (_origin_pos - global_position).normalized()
			if _timer <= 0:
				_switch_to_idle()

	move_and_slide()
	_update_animation()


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
		var cur: String = _idle_sprite.animation if _idle_sprite.animation else "down"
		return cur
	var angle: float = velocity.angle()
	if angle > -PI/4.0 and angle <= PI/4.0: return "right"
	elif angle > PI/4.0 and angle <= PI*3.0/4.0: return "down"
	elif angle > PI*3.0/4.0 or angle <= -PI*3.0/4.0: return "left"
	else: return "up"


func _on_gunshot(origin: Vector2, _range: float) -> void:
	if global_position.distance_to(origin) > hearing_range:
		return
	# 朝远离枪声方向加速跑
	var flee_dir: int = -1 if global_position.x < origin.x else 1
	velocity = Vector2(flee_dir * flee_speed, 0)
	_idle_sprite.visible = false
	_walk_sprite.visible = true
	_walk_sprite.speed_scale = 2.0
	_walk_dir = Vector2(flee_dir, 0)
	_state = State.WALKING
	_timer = 3.0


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
