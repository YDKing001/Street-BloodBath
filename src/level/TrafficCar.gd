# src/level/TrafficCar.gd — 行驶车辆（物理移动/跟车/变道停车 + 战斗逻辑）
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

@export var max_hp: float = 1500.0
var hp: float = max_hp
var is_destroyed: bool = false
var is_fleeing: bool = false
var _damage_smoke: GPUParticles2D = null
var flee_timer: float = 0.0
const FLEE_DURATION: float = 3.0
const FLEE_SPEED_MULT: float = 1.8

func _ready() -> void:
	add_to_group("cars")
	add_to_group("cover")


func _on_gunshot(origin: Vector2, _range: float) -> void:
	if state != CarState.CRUISING or lane != 1:
		return
	if global_position.distance_to(origin) < 800.0:
		_force_park = true


func _physics_process(delta: float) -> void:
	if is_destroyed:
		return

	# --- 撞人冷却：冷却期内禁止加速，强制刹车 ---
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta
		if _hit_cooldown <= 0.0:
			target_speed = cruise_speed

	# --- 逃离：不顾一切加速 ---
	if is_fleeing:
		target_speed = cruise_speed * FLEE_SPEED_MULT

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

	# --- 车道回正：所有状态平滑拉回 ---
	var target_lane_y: float = _orig_y
	if _target_y != 0.0:
		target_lane_y = _target_y
	position.y = move_toward(position.y, target_lane_y, _lane_change_spd * delta)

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
				if not is_fleeing and not car_type.begins_with("mack") and not car_type.begins_with("cash"):
					current_speed = 0.0
			elif hit_body.has_method("take_damage") and current_speed > 20.0:
				_apply_car_hit(hit_body)
			elif not is_fleeing:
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

	# 卡车锁定车道Y轴（碰撞之后强制拉回）
	if _orig_y != 0.0 and (car_type.begins_with("mack") or car_type.begins_with("cash")):
		position.y = _orig_y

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
	var dmg_mult: float = 10.0 if car_type == "mack_truck" else 1.0
	var dmg: int = int(current_speed * damage_per_spd * dmg_mult)
	if dmg > 0:
		hit_body.take_damage(dmg)
	var knock: float = current_speed * knockback_per_spd
	hit_body.global_position += Vector2(direction * knock, -knock * 0.3)
	if not is_fleeing:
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
	# 碰撞：玩家(2)、其他车辆(16)、不包含敌人(4)防止敌人推车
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

	# 如果 tscn 自带 Sprite2D 则复用，否则动态创建
	var sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
	if not sprite:
		sprite = Sprite2D.new()
		sprite.texture = tex
		sprite.scale = sc
		sprite.centered = true
		add_child(sprite)
	if direction == 1:
		sprite.scale.x = -abs(sprite.scale.x)

	# 如果 tscn 自带碰撞体则复用，否则动态创建
	if not has_node("CollisionShape2D"):
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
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

	# 卡车血量覆盖
	if car_type.begins_with("mack") or car_type.begins_with("cash"):
		max_hp = 500.0
	hp = max_hp

	# 卡车不进入停车逻辑
	if car_type.begins_with("mack") or car_type.begins_with("cash"):
		_want_park = false
	elif lane == 1 and randf() < 0.3:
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
	if is_fleeing:  # 逃离期间不停车，直接撞过去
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


func take_damage(amount: int, _attacker_pos: Vector2 = Vector2.ZERO, _knockback_force: float = 5.0):
	if is_destroyed:
		return
	hp -= amount
	print("[Car] 受击, HP=", hp)

	if hp <= 0:
		_explode()
		return

	# 半血开始冒黑烟
	if hp <= max_hp * 0.5 and not _damage_smoke:
		_damage_smoke = _make_smoke_particles()
		_damage_smoke.position = Vector2.ZERO
		add_child(_damage_smoke)
		_damage_smoke.emitting = true

	is_fleeing = true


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


func _explode():
	print("[Car] 爆炸!")
	is_destroyed = true
	is_fleeing = false
	collision_layer = 0
	collision_mask = 0

	# 卡车特效放大
	var truck_scl: float = 2.0 if car_type.begins_with("mack") or car_type.begins_with("cash") else 1.0

	# 隐藏车辆贴图
	for child in get_children():
		if child is Sprite2D:
			child.visible = false

	# 停止半血黑烟（爆炸后残骸单独冒烟）
	if _damage_smoke:
		_damage_smoke.emitting = false
		_damage_smoke.queue_free()

	# 火光（一朵，200x200）
	var fire := GPUParticles2D.new()
	fire.amount = 1
	fire.lifetime = 0.5
	fire.one_shot = true
	fire.explosiveness = 1.0
	fire.global_position = global_position
	fire.z_index = 201
	fire.texture = load("res://assets/sprites/Special_effects/fireExplosionBurst.png")
	var fmat := ParticleProcessMaterial.new()
	fmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	fmat.spread = 0.0
	fmat.scale_min = 0.6 * truck_scl
	fmat.scale_max = 0.8 * truck_scl
	fmat.color = Color(1, 0.5, 0.1)
	fmat.gravity = Vector3.ZERO
	fmat.initial_velocity_min = 0.0
	fmat.initial_velocity_max = 0.0
	fire.process_material = fmat
	get_tree().current_scene.add_child(fire)
	fire.emitting = true

	# 蘑菇云（从小到大膨胀 + 逐渐透明消失）
	var cloud_tex := load("res://assets/sprites/Special_effects/grey-blackSmokeCloud.png") as Texture2D
	var cloud := Sprite2D.new()
	cloud.texture = cloud_tex
	cloud.global_position = global_position + Vector2(0, 50)
	cloud.centered = true
	cloud.offset = Vector2(0, -150)
	cloud.z_index = 200
	cloud.scale = Vector2(0.2, 0.2) * truck_scl
	cloud.modulate = Color(0.4, 0.4, 0.4, 0.8)
	get_tree().current_scene.add_child(cloud)
	# 膨胀动画
	var st := cloud.create_tween()
	st.tween_property(cloud, "scale", Vector2(1.5, 1.5) * truck_scl, 3.0)
	# 1秒后开始淡出，2秒内消失
	var ft := cloud.create_tween()
	ft.tween_interval(2.0)
	ft.tween_property(cloud, "modulate:a", 0.0, 2.0)
	ft.tween_callback(cloud.queue_free)

	# 音效
	var snd := AudioStreamPlayer2D.new()
	snd.stream = load("res://assets/sound_effect/explosion.mp3")
	snd.global_position = global_position
	snd.volume_db = 8.0
	snd.pitch_scale = randf_range(0.9, 1.1)
	get_tree().current_scene.add_child(snd)
	snd.play()
	snd.finished.connect(snd.queue_free)

	# 残骸（车辆贴图的黑灰半透明缩小版）
	_spawn_wreckage()

	# 手雷级别的爆炸效果（震动+击退+伤害+音效）
	var mech: Node = load("res://src/effects/throwables/ThrowableMechanics.gd").new()
	mech.setup("frag", global_position, 300.0, self)

	# 残骸动态火焰（复用 FireFX.gd 静态缩放方案）
	var flame_tex = load("res://assets/sprites/Special_effects/brightRed-orangeFlame.png")
	var flame_sprites: Array[Sprite2D] = []
	for i in range(12):
		var angle := randf_range(0, TAU)
		var r := randf_range(0, 25.0)
		var flame := Sprite2D.new()
		flame.texture = flame_tex
		flame.global_position = global_position + Vector2(cos(angle) * r, sin(angle) * r)
		flame.z_index = 50
		flame.scale = Vector2(0.25, 0.25) * truck_scl
		flame.modulate = Color(1, 0.4, 0.1, 0.4)
		get_tree().current_scene.add_child(flame)
		flame_sprites.append(flame)

		var tw := flame.create_tween()
		tw.set_loops()
		tw.tween_property(flame, "scale", Vector2(0.3, 0.35) * truck_scl, randf_range(0.15, 0.3))
		tw.tween_property(flame, "scale", Vector2(0.12, 0.18) * truck_scl, randf_range(0.15, 0.3))

	# 黑烟（复用共享方法）
	var wreck_smoke: GPUParticles2D = _make_smoke_particles()
	wreck_smoke.scale = Vector2(truck_scl, truck_scl)
	get_tree().current_scene.add_child(wreck_smoke)
	wreck_smoke.emitting = true

	# 10秒后停止并清理
	await get_tree().create_timer(10.0).timeout
	wreck_smoke.emitting = false
	await get_tree().create_timer(2.0).timeout
	wreck_smoke.queue_free()
	for flame in flame_sprites:
		if is_instance_valid(flame):
			var tw: Tween = flame.create_tween()
			tw.tween_property(flame, "scale", Vector2.ZERO, 0.3)
			tw.tween_callback(flame.queue_free)
	fire.queue_free()
	queue_free()


func _spawn_wreckage():
	var wreckage := Sprite2D.new()
	for child in get_children():
		if child is Sprite2D and child.texture and child.texture.resource_path != "":
			wreckage.texture = child.texture
			wreckage.scale = Vector2(child.scale.x * 0.9, child.scale.y * 0.7)
			break
	wreckage.global_position = global_position
	wreckage.modulate = Color(0.3, 0.3, 0.3, 0.6)
	wreckage.z_index = -1
	get_tree().current_scene.add_child(wreckage)


func _make_smoke_particles() -> GPUParticles2D:
	var p := GPUParticles2D.new()
	p.amount = 15
	p.lifetime = 3.0
	p.one_shot = false
	p.explosiveness = 0.0
	p.z_index = 50
	var smoke_img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 16:
			var dx := float(x) - 8.0
			var dy := float(y) - 8.0
			var d := sqrt(dx * dx + dy * dy)
			if d < 6.0:
				var a := (6.0 - d) / 6.0
				smoke_img.set_pixel(x, y, Color(0.05, 0.05, 0.05, a))
	p.texture = ImageTexture.create_from_image(smoke_img)
	var mat := ParticleProcessMaterial.new()
	mat.gravity = Vector3.ZERO
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = 25.0
	mat.spread = 30.0
	mat.initial_velocity_min = 40.0
	mat.initial_velocity_max = 80.0
	mat.direction = Vector3(0, -1, 0)
	mat.scale_min = 0.3
	mat.scale_max = 3.0
	mat.color = Color(0.02, 0.02, 0.02, 0.6)
	var scale_curve := Curve.new()
	scale_curve.add_point(Vector2(0, 3.0))
	scale_curve.add_point(Vector2(1, 6.0))
	var scale_tex := CurveTexture.new()
	scale_tex.curve = scale_curve
	mat.scale_curve = scale_tex
	var alpha_grad := Gradient.new()
	alpha_grad.add_point(0.0, Color(0.02, 0.02, 0.02, 1.0))
	alpha_grad.add_point(0.5, Color(0.02, 0.02, 0.02, 0.3))
	alpha_grad.add_point(1.0, Color(0.02, 0.02, 0.02, 0.0))
	var alpha_tex := GradientTexture1D.new()
	alpha_tex.gradient = alpha_grad
	mat.color_ramp = alpha_tex
	p.process_material = mat
	return p
