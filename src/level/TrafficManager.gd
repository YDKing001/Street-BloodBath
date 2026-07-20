# src/level/TrafficManager.gd — 车流管理（3车道/跟车/停车/行人碰撞）
extends Node2D

# 车道
@export var lane_y: Array[float] = [850.0, 920.0, 1060.0]
@export var lane_dir: Array[int] = [0, -1, 1]
# 车流
@export var min_interval: float = 1.5
@export var max_interval: float = 4.5
@export var night_traffic_mult: float = 3.0  # 夜晚车流间隔倍数
@export var min_speed: float = 120.0
@export var max_speed: float = 200.0
# 物理
@export var acceleration: float = 120.0
@export var deceleration: float = 200.0
@export var hard_brake: float = 500.0
# 跟车
@export var safe_follow_dist: float = 180.0
@export var min_stop_dist: float = 120.0
# 行人
@export var ped_detect_dist: float = 200.0
# 碰撞
@export var damage_per_speed: float = 0.1
@export var knockback_per_speed: float = 2.0
@export var lane_change_speed: float = 80.0
# 模板
@export var car_scale: Vector2 = Vector2(1.25, 1.25)
@export var car_collider_size: Vector2 = Vector2(188, 57)
@export var car_collider_offset: Vector2 = Vector2(-5, 5.5)
var car_headlight_offset: Vector2 = Vector2(80, 0)
var car_headlight_scale: Vector2 = Vector2(1, 1)
@export var enabled: bool = true

var _car_defs: Array[Dictionary] = []
var _timer: float = 0.0


func _ready() -> void:
	_setup_car_defs()
	_read_template()
	_timer = randf_range(0.5, max_interval)
	AudioManager.start_ambient("street")

func _exit_tree() -> void:
	AudioManager.stop_ambient()

func _read_template() -> void:
	var tpl: Node = $TemplateCar
	if not tpl:
		return
	var sprite: Sprite2D = tpl.get_node_or_null("Sprite2D")
	if sprite:
		car_scale = Vector2(abs(sprite.scale.x), sprite.scale.y)
	var col: CollisionShape2D = tpl.get_node_or_null("CollisionShape2D")
	if col and col.shape is RectangleShape2D:
		car_collider_size = (col.shape as RectangleShape2D).size
		car_collider_offset = col.position
	var hl: Node2D = tpl.get_node_or_null("Headlight")
	if hl:
		car_headlight_offset = hl.position
		car_headlight_scale = hl.scale
	tpl.hide()


func _get_camera_x() -> float:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam:
		return cam.global_position.x
	return 688.0


func _get_viewport_half_width() -> float:
	return get_viewport().get_visible_rect().size.x / 2.0


func _setup_car_defs() -> void:
	var base: String = "res://pixel sprite/vehicle/"
	_car_defs = [
		{ "type": "black", "texture": load(base + "black_car.png"), "speed_mul": 1.0 },
		{ "type": "red", "texture": load(base + "red_car.png"), "speed_mul": 1.1 },
		{ "type": "blue", "texture": load(base + "blue_car.png"), "speed_mul": 0.95 },
		{ "type": "white", "texture": load(base + "while_car.png"), "speed_mul": 1.05 },
		{ "type": "police", "texture": load(base + "police_car.png"), "speed_mul": 1.2 },
		{ "type": "mack_truck", "texture": load(base + "mack_truck.png"), "speed_mul": 1.0 },
		{ "type": "cash_transport_truck01", "texture": load(base + "cash_transport_truck01.png"), "speed_mul": 1.0 },
		{ "type": "cash_transport_truck02", "texture": load(base + "cash_transport_truck02.png"), "speed_mul": 1.0 },
	]


func _process(delta: float) -> void:
	if not enabled:
		return

	_timer -= delta
	if _timer <= 0.0:
		_spawn_car()
		_timer = randf_range(min_interval, max_interval * (night_traffic_mult if _is_night() else 1.0))

	_update_car_following()
	_check_pedestrians()


func _is_night() -> bool:
	return TimeManager and TimeManager.game_minute >= 0 and TimeManager.game_minute < 360

func _spawn_car() -> void:
	# 加权随机：20%概率出卡车
	var def: Dictionary
	var roll := randf()
	if roll < 0.2:
		var trucks: Array[Dictionary] = []
		for d in _car_defs:
			if d.type.begins_with("mack") or d.type.begins_with("cash"):
				trucks.append(d)
		def = trucks[randi() % trucks.size()]
	else:
		var normal: Array[Dictionary] = []
		for d in _car_defs:
			if not d.type.begins_with("mack") and not d.type.begins_with("cash"):
				normal.append(d)
		def = normal[randi() % normal.size()]

	var is_truck: bool = def.type.begins_with("mack") or def.type.begins_with("cash")
	var ln: int
	if is_truck:
		ln = 1 if randf() > 0.5 else 2
	else:
		ln = randi_range(1, lane_y.size() - 1)
	var dir: int = lane_dir[ln] if ln < lane_dir.size() else 0

	if _lane_blocked(ln, dir):
		return
	var spd: float = randf_range(min_speed, max_speed) * def.speed_mul

	var cam: Camera2D = get_viewport().get_camera_2d()
	var cam_x: float = cam.global_position.x if cam else 688.0
	var half_w: float = _get_viewport_half_width()
	var spawn_x: float
	var margin: float = 200.0
	if def.type == "mack_truck":
		margin = 400.0  # 马克卡车更长，但不能太远否则不进视野
	spawn_x = cam_x - half_w - margin if dir == 1 else cam_x + half_w + margin
	var z: int = ln

	var tscn_path: String = "res://src/level/TrafficCar.tscn"
	if def.type == "mack_truck":
		tscn_path = "res://src/level/MackTruck.tscn"
	elif def.type == "cash_transport_truck01":
		tscn_path = "res://src/level/CashTransportTruck01.tscn"
	elif def.type == "cash_transport_truck02":
		tscn_path = "res://src/level/CashTransportTruck02.tscn"
	var car_tscn: PackedScene = load(tscn_path)
	var car: CharacterBody2D = car_tscn.instantiate() as CharacterBody2D

	get_tree().current_scene.add_child(car)
	var car_data: Dictionary = {
		"type": def.type,
		"texture": def.texture,
		"dir": dir,
		"speed": spd,
		"lane": ln,
		"y": lane_y[ln],
		"spawn_x": spawn_x,
		"z": z,
		"accel": acceleration,
		"decel": deceleration,
		"brake": hard_brake,
		"follow": safe_follow_dist,
		"stop_dist": min_stop_dist,
		"dmg_per_spd": damage_per_speed,
		"knock_per_spd": knockback_per_speed,
		"headlight_offset": car_headlight_offset,
		"headlight_scale": car_headlight_scale,
		"park_y": lane_y[0] if lane_y.size() > 0 else float(ln),
		"lane_change_spd": lane_change_speed,
		"car_scale": car_scale,
	}
	# 普通车辆用固定碰撞体，卡车自适应贴图大小
	if not is_truck:
		car_data["collider_size"] = car_collider_size
		car_data["collider_offset"] = car_collider_offset
	car.setup(car_data)


func _lane_blocked(ln: int, dir: int) -> bool:
	# 动态计算生成点坐标
	var cam: Camera2D = get_viewport().get_camera_2d()
	var half_w: float = _get_viewport_half_width()
	var margin: float = 200.0
	var cam_x: float = cam.global_position.x if cam else 688.0
	var spawn_x: float = cam_x - half_w - margin if dir == 1 else cam_x + half_w + margin
	var spawn_y: float = lane_y[ln]

	# 射线检测：向目标车道前方 200px 检测是否已有车辆（layer 16）
	var space := get_world_2d().direct_space_state
	var ray_from := Vector2(spawn_x, spawn_y)
	var ray_to := Vector2(spawn_x + dir * 200.0, spawn_y)
	var query := PhysicsRayQueryParameters2D.create(ray_from, ray_to, 16)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		return true

	# 补充检查：附近是否有静止车辆
	for c in get_tree().get_nodes_in_group("cars"):
		if not is_instance_valid(c) or c.is_queued_for_deletion():
			continue
		if c.get("lane") == ln and c.get_speed() < 10.0:
			if dir == 1 and c.position.x < spawn_x + 250:
				return true
			elif dir == -1 and c.position.x > spawn_x - 250:
				return true
	return false

func _update_car_following() -> void:
	var lanes: Array[Array] = []
	for _i in lane_y.size():
		lanes.append([])

	for car in get_tree().get_nodes_in_group("cars"):
		if not is_instance_valid(car) or car.is_queued_for_deletion():
			continue
		var ln := car.get("lane") as int
		if ln >= 0 and ln < lanes.size():
			lanes[ln].append(car)

	for ln in lanes.size():
		var cars: Array = lanes[ln]
		var rightward: Array = []
		var leftward: Array = []
		for c in cars:
			if c.get("direction") == 1:
				rightward.append(c)
			else:
				leftward.append(c)

		rightward.sort_custom(func(a, b): return a.position.x < b.position.x)
		for i in rightward.size():
			var ahead: Node = rightward[i + 1] if i + 1 < rightward.size() else null
			var dist: float = ahead.position.x - rightward[i].position.x if ahead else 9999.0
			rightward[i].update_target(ahead, dist)

		leftward.sort_custom(func(a, b): return a.position.x > b.position.x)
		for i in leftward.size():
			var ahead: Node = leftward[i + 1] if i + 1 < leftward.size() else null
			var dist: float = leftward[i].position.x - ahead.position.x if ahead else 9999.0
			leftward[i].update_target(ahead, dist)


func _check_pedestrians() -> void:
	for ped in get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("faction_player"):
		_check_car_vs_pedestrian(ped)

	for ef in ["faction_gang", "faction_police"]:
		for ped in get_tree().get_nodes_in_group(ef):
			_check_car_vs_pedestrian(ped)


func _check_car_vs_pedestrian(ped: Node2D) -> void:
	if not is_instance_valid(ped):
		return

	for car in get_tree().get_nodes_in_group("cars"):
		if not is_instance_valid(car) or car.is_queued_for_deletion():
			continue
		var dir := car.get("direction") as int
		var cpos: Vector2 = car.position
		var ppos: Vector2 = ped.global_position
		var y_tol: float = car_collider_size.y * 0.6

		if dir == 1 and ppos.x > cpos.x - 20 and ppos.x < cpos.x + ped_detect_dist and abs(ppos.y - cpos.y) < y_tol:
			car.check_pedestrian_ahead(ppos.x - cpos.x)
		elif dir == -1 and ppos.x < cpos.x + 20 and ppos.x > cpos.x - ped_detect_dist and abs(ppos.y - cpos.y) < y_tol:
			car.check_pedestrian_ahead(cpos.x - ppos.x)
