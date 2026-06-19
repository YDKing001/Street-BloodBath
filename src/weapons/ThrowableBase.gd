# ThrowableBase.gd — 投掷物基类（Tween飞行 + 落地弹跳 + 倒计时爆炸）
extends Node2D

@export var fly_time: float = 0.5
@export var gravity: float = 800.0
@export var bounce_decay: float = 0.3
@export var bounce_speed_factor: float = 0.1
@export var bounce_settle_time: float = 0.1
@export var max_bounces: int = 2
@export var fuse_time: float = 8.0
@export var explosion_radius: float = 200.0
@export var damage: int = 80
@export var grenade_icon: Texture2D
@export var throwable_type: String = "frag"
@export var explosion_sound: AudioStream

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

		# 第一段：飞到碰撞点
		var tween := create_tween()
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property(self, "global_position", hit_pos, hit_time)
		# 第二段：反弹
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
	# 燃烧瓶落地立即引爆
	if throwable_type == "fire":
		_explode()
		return
	# 落地弹跳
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
	if _timer_ui and is_instance_valid(_timer_ui):
		_timer_ui.queue_free()
	_fx()
	_apply_area_damage()
	queue_free()


func _fx() -> void:
	match throwable_type:
		"frag":
			_play_sound()
			_spawn_particles(Color(1, 0.6, 0.1), 40, 300, 0.4, true)
			_spawn_light(Color(1, 0.7, 0.2), 4.0, 0.15)
			_shake_camera(3.0, 0.1)
		"smoke":
			_play_sound()
			_spawn_particles(Color(0.7, 0.7, 0.7, 0.6), 25, 80, 3.0, false)
		"flash":
			_play_sound()
			var flash := ColorRect.new()
			flash.color = Color(1, 1, 1, 1)
			flash.size = DisplayServer.window_get_size()
			flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var root := get_tree().current_scene
			if root:
				root.add_child(flash)
			var tw := flash.create_tween()
			tw.tween_property(flash, "modulate:a", 0.0, 0.3)
			tw.tween_callback(flash.queue_free)
			_spawn_light(Color(1, 1, 1), 10.0, 0.2)
		"fire":
			_play_sound()
			_spawn_particles(Color(1, 0.3, 0.0), 30, 100, 0.8, false)
			_spawn_light(Color(1, 0.4, 0.1), 3.0, 0.0)
			var fire_area := Area2D.new()
			fire_area.collision_layer = 0
			fire_area.collision_mask = 4
			var col := CollisionShape2D.new()
			col.shape = CircleShape2D.new()
			col.shape.radius = explosion_radius * 0.6
			fire_area.add_child(col)
			get_tree().current_scene.add_child(fire_area)
			fire_area.global_position = global_position
			_fire_burn(fire_area)


func _fire_burn(area: Area2D) -> void:
	var elapsed := 0.0
	const BURN_DURATION := 6.0
	while elapsed < BURN_DURATION:
		elapsed += 0.5
		await get_tree().create_timer(0.5).timeout
		if not is_instance_valid(area):
			return
		for body in area.get_overlapping_bodies():
			if body.has_method("take_damage"):
				body.take_damage(15, global_position, 3.0)
	area.queue_free()


func _play_sound() -> void:
	if not explosion_sound:
		return
	var player := AudioStreamPlayer2D.new()
	player.stream = explosion_sound
	player.global_position = global_position
	player.volume_db = 3.0
	player.pitch_scale = randf_range(0.9, 1.1)
	get_tree().current_scene.add_child(player)
	player.play()
	player.finished.connect(player.queue_free)


func _spawn_particles(color: Color, amount: int, vel: float, life: float, with_grav: bool) -> void:
	var particles := GPUParticles2D.new()
	particles.amount = amount
	particles.lifetime = life
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.global_position = global_position
	particles.texture = _make_square_texture()
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.spread = 180.0
	mat.initial_velocity_min = vel * 0.5
	mat.initial_velocity_max = vel
	mat.scale_min = 0.3
	mat.scale_max = 1.0
	mat.color = color
	if with_grav:
		mat.gravity = Vector3(0, 600, 0)
		mat.damping_min = 3.0
		mat.damping_max = 3.0
	particles.process_material = mat
	get_tree().current_scene.add_child(particles)
	particles.emitting = true
	await get_tree().create_timer(life + 0.5).timeout
	if is_instance_valid(particles):
		particles.queue_free()


func _spawn_light(color: Color, energy: float, duration: float) -> void:
	var light := PointLight2D.new()
	light.color = color
	light.energy = energy
	light.global_position = global_position
	light.z_index = 100
	get_tree().current_scene.add_child(light)
	if duration > 0.0:
		var tw := light.create_tween()
		tw.tween_property(light, "energy", 0.0, duration)
		tw.tween_callback(light.queue_free)
	else:
		await get_tree().create_timer(6.0).timeout
		if is_instance_valid(light):
			light.queue_free()


func _apply_area_damage() -> void:
	var space_state := get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = explosion_radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = 2 | 4
	var results := space_state.intersect_shape(query)
	for result in results:
		var target = result.get("collider")
		if target and target.has_method("take_damage"):
			var dist := global_position.distance_to(target.global_position)
			var falloff := 1.0 - (dist / explosion_radius)
			if falloff > 0.0:
				target.take_damage(int(damage * falloff), global_position, 8.0)


func _shake_camera(intensity: float, duration: float) -> void:
	var cameras := get_tree().get_nodes_in_group("player_camera")
	if cameras.is_empty():
		var player := get_tree().get_first_node_in_group("player")
		if player and player.has_node("Camera2D"):
			cameras = [player.get_node("Camera2D")]
	for cam in cameras:
		if cam.has_method("apply_shake"):
			cam.apply_shake(intensity, duration)


func _make_square_texture() -> ImageTexture:
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	return ImageTexture.create_from_image(img)
