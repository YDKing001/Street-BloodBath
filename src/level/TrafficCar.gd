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
var safe_follow: float = 180.0
var min_stop: float = 120.0
var damage_per_spd: float = 0.1
var knockback_per_spd: float = 2.0
var state: int = CarState.CRUISING
var _park_timer: float = 0.0
var _want_park: bool = false
var _force_park: bool = false
var _police_parked: bool = false
var _spawned_cops: Array = []
var _lane_change_spd: float = 150.0
var _target_y: float = 0.0
var _park_y: float = 0.0
var _orig_y: float = 0.0
var _jam_timer: float = 0.0
var _car_ahead: Node = null
var _dist_ahead: float = 9999.0
var _hit_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("cars")
	add_to_group("cover")


func _on_gunshot(origin: Vector2, _range: float) -> void:
	if state != CarState.CRUISING or lane != 1:
		return
	if global_position.distance_to(origin) < 800.0:
		_force_park = true


func _physics_process(delta: float) -> void:
	# --- 撞人冷却：冷却期内禁止加速，强制刹车 ---
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta
		if _hit_cooldown <= 0.0:
			target_speed = cruise_speed

	var accel: float = acceleration
	if _hit_cooldown > 0.0:
		accel = hard_brake
		target_speed = 0.0
	elif target_speed < current_speed:
		accel = deceleration
		if target_speed == 0.0:
			accel = hard_brake

	var speed_diff: float = target_speed - current_speed
	var max_change: float = accel * delta
	current_speed += clamp(speed_diff, -max_change, max_change)

	# --- 停车状态（完全锁定，不参与物理移动） ---
	if state == CarState.PARKED:
		current_speed = 0.0
		position.y = _park_y
		if not _police_parked:
			_park_timer -= delta
			if _park_timer <= 0.0:
				_start_pulling_out()
		else:
			var all_dead: bool = true
			for cop in _spawned_cops:
				if is_instance_valid(cop) and not cop.is_queued_for_deletion() and not cop.get("is_dying"):
					all_dead = false
					break
			if all_dead:
				_spawned_cops.clear()
		return

	# --- 堵车鸣笛 ---
	if _jam_timer > 0.0:
		var was: float = _jam_timer
		_jam_timer -= delta
		if was > 0.0 and _jam_timer <= 0.0:
			_honk()
			_jam_timer = randf_range(3.0, 8.0)

	# --- 车道Y轴锁定：变道时平滑过渡，巡航时锁定到初始车道 ---
	if _target_y != 0.0 and abs(position.y - _target_y) > 2.0:
		position.y = move_toward(position.y, _target_y, _lane_change_spd * delta)
	elif _target_y == 0.0:
		position.y = _orig_y

	# --- 物理移动 + 碰撞检测 ---
	if _hit_cooldown <= 0.0:
		var vel := Vector2(direction * current_speed, 0)
		var col := move_and_collide(vel * delta)
		if col:
			var hit_body: Node2D = col.get_collider()
			if hit_body.is_in_group("cars"):
				if _jam_timer <= 0.0:
					_honk()
					_jam_timer = 3.0
				current_speed = 0.0
			elif hit_body.has_method("take_damage") and current_speed > 20.0:
				_apply_car_hit(hit_body)
			else:
				current_speed = 0.0

	# --- 变道/停车状态转换 ---
	if state == CarState.PULLING_IN:
		if abs(position.y - _park_y) < 5.0:
			current_speed = 0.0
			target_speed = 0.0
			position.y = _park_y
			state = CarState.PARKED
			if _force_park:
				_spawn_police()
				_force_park = false
				_police_parked = true
				_park_timer = randf_range(8.0, 16.0)
			else:
				_park_timer = randf_range(4.0, 12.0)
	elif state == CarState.PULLING_OUT:
		if abs(position.y - _orig_y) < 5.0:
			state = CarState.CRUISING
			lane = orig_lane
			_target_y = 0.0
			target_speed = cruise_speed

	# --- 视野外回收：动态获取摄像机范围，驶出后 queue_free ---
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam:
		var vp_size: Vector2 = get_viewport().get_visible_rect().size
		var margin: float = max(vp_size.x * 0.5, 200.0)
		var limit_left: float = cam.global_position.x - vp_size.x * 0.5 - margin
		var limit_right: float = cam.global_position.x + vp_size.x * 0.5 + margin
		if position.x < limit_left or position.x > limit_right:
			queue_free()
			return


func _apply_car_hit(hit_body: Node2D) -> void:
	var dmg: int = int(current_speed * damage_per_spd)
	if dmg > 0:
		hit_body.take_damage(dmg)
	var knock: float = current_speed * knockback_per_spd
	hit_body.global_position += Vector2(direction * knock, -knock * 0.3)
	current_speed = 0.0
	target_speed = 0.0
	_hit_cooldown = 1.5


func _spawn_police() -> void:
	var police_tscn: PackedScene = load("res://src/enemies/PoliceEnemy.tscn")
	var count: int = randi_range(1, 4)
	for i in count:
		var cop: CharacterBody2D = police_tscn.instantiate() as CharacterBody2D
		cop.global_position = global_position + Vector2(-30 + i * 25, -60)
		cop.set("is_hostile", true)
		get_tree().current_scene.add_child(cop)
		cop.hear_gunshot(global_position)
		var barks: Array = cop.get("combat_barks") if "combat_barks" in cop else []
		var cb: String = barks[randi() % barks.size()] if not barks.is_empty() else ""
		if cb != "":
			var bubble: Node2D = load("res://src/dialogue/DialogueBubble.tscn").instantiate()
			var d: DialogueData = DialogueData.new()
			d.speaker_name = cop.get("npc_name")
			d.text = cb
			d.next_id = -1
			cop.add_child(bubble)
			bubble.start([d])
		_spawned_cops.append(cop)


func setup(p_data: Dictionary) -> void:
	car_type = p_data.type

	if car_type == "police":
		if not SoundManager.sound_heard.is_connected(_on_gunshot):
			SoundManager.sound_heard.connect(_on_gunshot)
	lane = p_data.lane
	orig_lane = p_data.lane
	direction = p_data.dir
	cruise_speed = p_data.speed
	target_speed = cruise_speed
	current_speed = cruise_speed * 0.6
	# 车辆同时存在于世界层(1)和覆盖层(16)，确保玩家(mask=1)能碰撞到车辆
	collision_layer = 1 | 16
	# 碰撞：玩家(2)、其他车辆(16)
	# 不包含敌人(4)，防止敌人推动车辆
	collision_mask = 2 | 16

	acceleration = p_data.get("accel", 120.0)
	deceleration = p_data.get("decel", 200.0)
	hard_brake = p_data.get("brake", 500.0)
	safe_follow = p_data.get("follow", 180.0)
	min_stop = p_data.get("stop_dist", 120.0)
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
	# 碰撞体尺寸跟随 Sprite2D 视觉大小，未指定 collider_size 时自动匹配
	var visual_size := tex.get_size() * sc
	rect.size = p_data.get("collider_size", visual_size)
	shape.shape = rect
	shape.position = p_data.get("collider_offset", Vector2.ZERO)
	add_child(shape)

	var shadow_tscn: PackedScene = load("res://src/effects/DropShadow.tscn")
	var shadow: Sprite2D = shadow_tscn.instantiate()
	shadow.shadow_width = 240
	shadow.shadow_height = 80
	shadow.shadow_alpha = 0.6
	shadow.y_offset = 30
	add_child(shadow)

	var headlight := Sprite2D.new()
	var hl_script: Script = load("res://src/level/Headlight.gd")
	headlight.set_script(hl_script)
	var hl_offset: Vector2 = p_data.get("headlight_offset", Vector2(80, 0))
	var hl_scale: Vector2 = p_data.get("headlight_scale", Vector2(1, 1))
	headlight.position = Vector2(-hl_offset.x, hl_offset.y) if direction == 1 else hl_offset
	headlight.scale = hl_scale
	if direction == 1:
		headlight.scale.x = -hl_scale.x
	add_child(headlight)

	z_index = 0
	global_position.x = p_data.get("spawn_x", -200.0 if direction == 1 else 1580.0)
	global_position.y = p_data.y

	if lane == 1 and randf() < 0.3:
		_want_park = true


func update_target(car_ahead: Node, dist: float) -> void:
	_car_ahead = car_ahead
	_dist_ahead = dist

	if state != CarState.CRUISING:
		return

	if (_want_park and position.x > 250 and position.x < 1200 and randf() < 0.003) or _force_park:
		if not _parking_spot_occupied():
			_start_pulling_in()
		return

	if dist < min_stop and car_ahead != null:
		target_speed = 0.0
		if current_speed < 5.0 and _jam_timer <= 0.0:
			_jam_timer = 2.0
	elif dist < safe_follow and car_ahead != null:
		var ahead_speed: float = car_ahead.current_speed if car_ahead.has_method("get_speed") else 0.0
		target_speed = min(cruise_speed, ahead_speed + (dist - min_stop) * 0.5)
	else:
		target_speed = cruise_speed


func check_pedestrian_ahead(_dist: float) -> void:
	if state != CarState.CRUISING:
		return
	target_speed = 0.0
	if _jam_timer <= 0.0:
		_jam_timer = 2.0


func _honk() -> void:
	var sfx: String = "jam1" if randf() > 0.5 else "jam2"
	AudioManager.play(sfx, global_position, -6.0, false)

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
	target_speed = cruise_speed * 0.4
	_want_park = false


func _start_pulling_out() -> void:
	state = CarState.PULLING_OUT
	_target_y = _orig_y
	target_speed = cruise_speed * 0.5
