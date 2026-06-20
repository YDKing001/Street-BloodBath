# ThrowableBase.gd — 投掷物基类（Tween飞行 + 落地弹跳 + 倒计时爆炸）
extends Node2D

@export var fly_time: float = 0.5
@export var gravity: float = 800.0
@export var bounce_decay: float = 0.3
@export var bounce_speed_factor: float = 0.1
@export var bounce_settle_time: float = 0.1
@export var max_bounces: int = 2
@export var fuse_time: float = 2.0
@export var explosion_scene: PackedScene
@export var grenade_icon: Texture2D
@export var throwable_type: String = "frag"

var _timer: float = 0.0
var _exploded: bool = false
var _timer_ui: Node
var _thrower: Node2D
var _throw_dir: Vector2 = Vector2.ZERO
var _landing_speed: float = 0.0
var _target_pos: Vector2 = Vector2.ZERO
var _from_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	_timer = fuse_time
	if _thrower and _thrower.is_in_group("player"):
		var ui_scene := load("res://src/ui/BombTimerUI.tscn") as PackedScene
		if ui_scene:
			var bomb_ui: Control = ui_scene.instantiate()
			bomb_ui.start_timer(fuse_time, grenade_icon)
			var canvas := CanvasLayer.new()
			canvas.layer = 100
			canvas.add_child(bomb_ui)
			_timer_ui = canvas
			get_tree().root.add_child(canvas)
	_start_flight()


func _process(delta: float) -> void:
	if _exploded:
		return
	_timer -= delta
	if _timer <= 0.0:
		_explode()


func throw_to(from_pos: Vector2, target_pos: Vector2, thrower: Node2D) -> void:
	global_position = from_pos
	_thrower = thrower
	_from_pos = from_pos
	_target_pos = target_pos
	_throw_dir = (target_pos - from_pos).normalized()
	_landing_speed = (target_pos - from_pos).length() / fly_time


func _start_flight() -> void:
	var space_state := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(_from_pos, _target_pos, 1 | 16)
	var result := space_state.intersect_ray(query)
	if result:
		var hit_pos: Vector2 = result["position"]
		var normal: Vector2 = result["normal"]
		var reflect_dir: Vector2 = _throw_dir.bounce(normal)
		var bounce_dist: float = _landing_speed * bounce_speed_factor
		var hit_time: float = fly_time * (hit_pos.distance_to(_from_pos) / max(_target_pos.distance_to(_from_pos), 1.0))
		var tween := create_tween()
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property(self, "global_position", hit_pos, hit_time)
		tween.tween_callback(func():
			var tw := create_tween()
			tw.set_ease(Tween.EASE_OUT)
			tw.tween_property(self, "global_position", hit_pos + reflect_dir * bounce_dist, bounce_settle_time)
			tw.tween_callback(_on_land)
		)
	else:
		var tween := create_tween()
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property(self, "global_position", _target_pos, fly_time)
		tween.tween_callback(_on_land)


func _on_land() -> void:
	if throwable_type == "fire":
		_explode()
		return
	_bounce(1)


func _bounce(n: int) -> void:
	if n > max_bounces:
		return
	var dist: float = _landing_speed * bounce_speed_factor * bounce_decay / float(n)
	var bounce_target: Vector2 = global_position + _throw_dir * dist
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", bounce_target, bounce_settle_time)
	tween.tween_callback(func():
		if n < max_bounces:
			_bounce(n + 1)
	)


func _explode() -> void:
	if _exploded:
		return
	_exploded = true
	print("[ThrowableBase] _explode type=", throwable_type, " scene=", explosion_scene)
	if _timer_ui and is_instance_valid(_timer_ui):
		_timer_ui.queue_free()
	if explosion_scene:
		var fx := explosion_scene.instantiate()
		fx.global_position = global_position
		get_tree().current_scene.add_child(fx)
		print("[ThrowableBase] FX spawned: ", fx.name)
	else:
		print("[ThrowableBase] NULL explosion_scene!")
	queue_free()
