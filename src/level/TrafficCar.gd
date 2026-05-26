# src/level/TrafficCar.gd — 行驶车辆（物理移动/跟车/变道停车）
extends CharacterBody2D

enum CarState { CRUISING, PULLING_IN, PARKED, PULLING_OUT }

var car_type: String = ""
var lane: int = 0
var orig_lane: int = 0
var direction: int = -1
var current_speed: float = 0.0
var target_speed: float = 0.0
var cruise_speed: float = 0.0
var acceleration: float = 120.0
var deceleration: float = 200.0
var hard_brake: float = 500.0
var safe_follow: float = 100.0
var min_stop: float = 30.0
var damage_per_spd: float = 0.1
var knockback_per_spd: float = 2.0
var state: int = CarState.CRUISING
var _park_timer: float = 0.0
var _want_park: bool = false
var _lane_change_spd: float = 150.0
var _target_y: float = 0.0
var _park_y: float = 0.0
var _orig_y: float = 0.0

var _car_ahead: Node = null
var _dist_ahead: float = 9999.0

func _ready() -> void:
	add_to_group("cars")

func _physics_process(delta: float) -> void:
	var accel: float = acceleration
	if target_speed < current_speed:
		accel = deceleration
		if target_speed == 0.0:
			accel = hard_brake

	var speed_diff: float = target_speed - current_speed
	var max_change: float = accel * delta
	current_speed += clamp(speed_diff, -max_change, max_change)

	if state == CarState.PARKED:
		current_speed = 0.0
		position.y = _park_y
		_park_timer -= delta
		if _park_timer <= 0.0:
			_start_pulling_out()
		return

	# 变道平滑移动
	if _target_y != 0.0 and abs(position.y - _target_y) > 2.0:
		position.y = move_toward(position.y, _target_y, _lane_change_spd * delta)

	var vel := Vector2(direction * current_speed, 0)
	var col := move_and_collide(vel * delta)
	if col:
		var hit_body: Node2D = col.get_collider()
		if hit_body.has_method("take_damage") and current_speed > 20.0:
			var dmg: int = int(current_speed * damage_per_spd)
			if dmg > 0:
				hit_body.take_damage(dmg)
			if hit_body is CharacterBody2D:
				hit_body.velocity = Vector2(direction * current_speed * knockback_per_spd, -current_speed * 0.5)
		current_speed = 0.0

	if state == CarState.PULLING_IN:
		if current_speed < 5.0 and abs(position.y - _park_y) < 5.0:
			current_speed = 0.0
			target_speed = 0.0
			position.y = _park_y
			state = CarState.PARKED
			_park_timer = randf_range(4.0, 12.0)
	elif state == CarState.PULLING_OUT:
		if current_speed > cruise_speed * 0.7 and abs(position.y - _orig_y) < 5.0:
			state = CarState.CRUISING
			lane = orig_lane
			_target_y = 0.0

	if direction == -1 and position.x < -200 or direction == 1 and position.x > 1600:
		queue_free()


func setup(p_data: Dictionary) -> void:
	car_type = p_data.type
	lane = p_data.lane
	orig_lane = p_data.lane
	direction = p_data.dir
	cruise_speed = p_data.speed
	target_speed = cruise_speed
	current_speed = cruise_speed * 0.6
	collision_layer = 1
	collision_mask = 3

	acceleration = p_data.get("accel", 120.0)
	deceleration = p_data.get("decel", 200.0)
	hard_brake = p_data.get("brake", 500.0)
	safe_follow = p_data.get("follow", 100.0)
	min_stop = p_data.get("stop_dist", 30.0)
	damage_per_spd = p_data.get("dmg_per_spd", 0.1)
	knockback_per_spd = p_data.get("knock_per_spd", 2.0)
	_lane_change_spd = p_data.get("lane_change_spd", 150.0)

	_orig_y = p_data.y
	_park_y = p_data.get("park_y", _orig_y)

	var tex: Texture2D = p_data.texture
	var sc: Vector2 = p_data.get("car_scale", Vector2(1.25, 1.25))
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.scale = sc
	sprite.centered = true
	if direction == 1:
		sprite.scale.x = -sc.x
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = p_data.get("collider_size", Vector2(140, 60))
	shape.shape = rect
	shape.position = p_data.get("collider_offset", Vector2.ZERO)
	add_child(shape)

	z_index = 1
	global_position.x = -200.0 if direction == 1 else 1580.0
	global_position.y = p_data.y

	if lane == 1 and randf() < 0.3:
		_want_park = true


func update_target(car_ahead: Node, dist: float) -> void:
	_car_ahead = car_ahead
	_dist_ahead = dist

	if state != CarState.CRUISING:
		return

	if _want_park and position.x > 250 and position.x < 1200 and randf() < 0.003:
		if not _parking_spot_occupied():
				_start_pulling_in()
		return

	if dist < min_stop and car_ahead != null:
		target_speed = 0.0
	elif dist < safe_follow and car_ahead != null:
		var ahead_speed: float = car_ahead.current_speed if car_ahead.has_method("get_speed") else 0.0
		target_speed = min(cruise_speed, ahead_speed + (dist - min_stop) * 0.5)
	else:
		target_speed = cruise_speed


func check_pedestrian_ahead(dist: float) -> void:
	if state != CarState.CRUISING:
		return
	if dist < 60.0:
		target_speed = 0.0


func _parking_spot_occupied() -> bool:
	for c in get_tree().get_nodes_in_group("cars"):
		if c == self or not is_instance_valid(c):
			continue
		if c.get("lane") == 0 and c.get("state") == CarState.PARKED:
			if abs(c.position.x - position.x) < 200:
				return true
	return false

func get_speed() -> float:
	return current_speed


func _start_pulling_in() -> void:
	state = CarState.PULLING_IN
	_target_y = _park_y
	lane = 0
	target_speed = 0.0
	_want_park = false


func _start_pulling_out() -> void:
	state = CarState.PULLING_OUT
	_target_y = _orig_y
	target_speed = cruise_speed
