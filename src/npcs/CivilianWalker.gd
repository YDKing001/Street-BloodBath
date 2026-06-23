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

var _state: int = 0
var _timer: float = 0.0

var _stuck_timer: float = 0.0
var _stuck_pos: Vector2 = Vector2.ZERO
var _stuck_cooldown: float = 0.0
var _push_timer: float = 0.0
var _push_dir: Vector2 = Vector2.ZERO
var _is_pushing: bool = false
const STUCK_WINDOW: float = 0.8
const STUCK_THRESHOLD: float = 8.0
const PUSH_COOLDOWN: float = 10.0
const PUSH_TIME: float = 0.4
const PUSH_SPEED: float = 1.0
const FALLBACK_TIME: float = 0.5
const SCAN_RANGE: float = 30.0
const SCAN_STEP: float = 10.0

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
			velocity = _push_dir * walk_speed * PUSH_SPEED
			move_and_slide()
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
	match _state:
		0:
			velocity = Vector2.ZERO
			if _timer <= 0:
				_switch_to_walk()
		1:
			velocity = Vector2(move_dir * walk_speed * 0.4, 0)
			if _timer <= 0:
				_switch_to_idle()
		2:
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

	if _stuck_cooldown > 0.0:
		_stuck_cooldown -= delta
	else:
		var moved: float = global_position.distance_to(_stuck_pos)
		if moved < STUCK_THRESHOLD:
			_stuck_timer += delta
			if _stuck_timer >= STUCK_WINDOW:
				_trigger_push()
		else:
			_stuck_timer = 0.0
		_stuck_pos = global_position


func _trigger_push() -> void:
	_stuck_cooldown = PUSH_COOLDOWN
	_stuck_timer = 0.0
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
		_push_dir = -blocked_sum.normalized()
		_push_dir += Vector2(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2))
		_push_dir = _push_dir.normalized()
		_push_timer = PUSH_TIME
	else:
		_push_dir = -velocity.normalized() if velocity.length() > 0 else Vector2.UP
		_push_timer = FALLBACK_TIME
	_is_pushing = true


func _switch_to_walk() -> void:
	_state = 1
	_timer = randf_range(walk_time_min, walk_time_max)
	_stuck_timer = 0.0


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
