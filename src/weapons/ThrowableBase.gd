# ThrowableBase.gd — 投掷物基类（手雷/烟雾弹/闪光弹/燃烧瓶）
extends Area2D

@export var throw_speed: float = 300.0
@export var fuse_time: float = 3.0
@export var explosion_radius: float = 150.0
@export var damage: int = 80
@export var explosion_sound: AudioStream
@export var throwable_type: String = "frag"

var _direction: Vector2 = Vector2.RIGHT
var _timer: float = 0.0
var _exploded: bool = false


func _ready() -> void:
	_timer = fuse_time
	collision_layer = 8
	collision_mask = 1 | 2 | 4
	body_entered.connect(_on_hit_wall)


func _physics_process(delta: float) -> void:
	if _exploded:
		return
	_timer -= delta
	if _timer <= 0.0:
		_explode()
		return
	global_position += _direction * throw_speed * delta


func throw(from_pos: Vector2, dir: Vector2) -> void:
	global_position = from_pos
	_direction = dir.normalized()


func _on_hit_wall(_body: Node2D) -> void:
	# 碰到墙立刻爆炸
	_explode()


func _explode() -> void:
	if _exploded:
		return
	_exploded = true

	match throwable_type:
		"frag":
			_frag_explode()
		"smoke":
			_smoke_explode()
		"flash":
			_flash_explode()
		"fire":
			_fire_explode()

	queue_free()


func _frag_explode() -> void:
	# 手雷：范围伤害 + 粒子 + 光 + 音效
	_play_sound()
	_spawn_particles(Color(1, 0.6, 0.1), 40, 300, 0.4, true)
	_spawn_light(Color(1, 0.7, 0.2), 4.0, 0.15)
	_apply_area_damage()
	_shake_camera(3.0, 0.1)


func _smoke_explode() -> void:
	# 烟雾弹：烟雾粒子 + 音效
	_play_sound()
	_spawn_particles(Color(0.7, 0.7, 0.7, 0.6), 25, 80, 3.0, false)


func _flash_explode() -> void:
	# 闪光弹：全屏白闪 + 音效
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


func _fire_explode() -> void:
	# 燃烧瓶：火焰粒子 + 光 + 持续伤害区 + 音效
	_play_sound()
	_spawn_particles(Color(1, 0.3, 0.0), 30, 100, 0.8, false)
	_spawn_light(Color(1, 0.4, 0.1), 3.0, 0.0)
	# 持续伤害区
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


func _spawn_particles(color: Color, amount: int, vel: float, life: float, with_gravity: bool) -> void:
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
	if with_gravity:
		mat.gravity = Vector3(0, 600, 0)
		mat.damping = 3.0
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
	query.collision_mask = 4 | 16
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
