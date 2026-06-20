# ExplosionFX.gd — 手雷爆炸特效（蘑菇云+烟雾+闪光+震动+伤害+击退）
extends Node2D

@export var explosion_radius: float = 300.0
@export var damage: int = 80

var _exploded: bool = false


func _ready() -> void:
	print("[ExplosionFX] _ready STARTED at ", global_position)
	_fire_particles()
	_smoke_particles()
	_center_flash()
	_shake_camera()
	_play_sound()
	_apply_damage()
	await get_tree().create_timer(1.2)
	queue_free()


func _fire_particles() -> void:
	var p := GPUParticles2D.new()
	p.amount = 50
	p.lifetime = 0.6
	p.one_shot = true
	p.explosiveness = 1.0
	p.global_position = global_position
	p.texture = _make_square_tex()
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = explosion_radius
	mat.spread = 180.0
	mat.initial_velocity_min = 300.0
	mat.initial_velocity_max = 600.0
	mat.scale_min = 0.4
	mat.scale_max = 1.2
	mat.color = Color(1, 0.3, 0.0)
	mat.color_ramp = _fire_gradient()
	p.process_material = mat
	get_tree().current_scene.add_child(p)
	p.z_index = 200
	p.z_index = 200
	print("[ExplosionFX] fire particles amount=", p.amount)
	p.emitting = true
	await get_tree().create_timer(0.7).timeout
	if is_instance_valid(p):
		p.queue_free()


func _smoke_particles() -> void:
	var p := GPUParticles2D.new()
	p.amount = 20
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 1.0
	p.global_position = global_position
	p.texture = _make_square_tex()
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = explosion_radius
	mat.spread = 180.0
	mat.initial_velocity_min = 80.0
	mat.initial_velocity_max = 200.0
	mat.scale_min = 0.5
	mat.scale_max = 1.5
	mat.color = Color(0.15, 0.15, 0.15)
	mat.color_ramp = _smoke_gradient()
	p.process_material = mat
	get_tree().current_scene.add_child(p)
	print("[ExplosionFX] smoke particles amount=", p.amount)
	p.z_index = 200
	p.emitting = true
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(p):
		p.queue_free()


func _center_flash() -> void:
	var light := PointLight2D.new()
	light.color = Color(1, 0.6, 0.1)
	light.energy = 8.0
	light.global_position = global_position
	light.z_index = 100
	get_tree().current_scene.add_child(light)
	var tw := light.create_tween()
	tw.tween_property(light, "energy", 0.0, 0.2)
	tw.tween_callback(light.queue_free)


func _shake_camera() -> void:
	var cameras := get_tree().get_nodes_in_group("player_camera")
	if cameras.is_empty():
		var player := get_tree().get_first_node_in_group("player")
		if player and player.has_node("Camera2D"):
			cameras = [player.get_node("Camera2D")]
	for cam in cameras:
		if cam.has_method("apply_shake"):
			cam.apply_shake(9.0, 0.3)


func _play_sound() -> void:
	var snd := AudioStreamPlayer2D.new()
	snd.stream = load("res://assets/sound_effect/explosion.mp3")
	snd.global_position = global_position
	snd.volume_db = 6.0
	snd.pitch_scale = randf_range(0.9, 1.1)
	get_tree().current_scene.add_child(snd)
	snd.play()
	snd.finished.connect(snd.queue_free)


func _apply_damage() -> void:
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
				target.take_damage(int(damage * falloff), global_position, 16.0)


func _fire_gradient() -> GradientTexture1D:
	return null


func _smoke_gradient() -> GradientTexture1D:
	return null


func _make_square_tex() -> ImageTexture:
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	return ImageTexture.create_from_image(img)
