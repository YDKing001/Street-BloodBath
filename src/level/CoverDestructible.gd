# CoverDestructible.gd — 可破坏掩体（完全复用车辆已验证逻辑）
extends StaticBody2D

@export var max_hp: float = 1000.0
@export var smoke_tinted: bool = false
var hp: float = max_hp
var is_destroyed: bool = false
var _damage_smoke: GPUParticles2D = null

func take_damage(amount: int, _attacker_pos: Vector2 = Vector2.ZERO, _knockback_force: float = 5.0):
	if is_destroyed:
		return
	hp -= amount
	#print("[Cover] 受击, HP=", hp)

	if hp <= max_hp * 0.5 and not _damage_smoke:
		_damage_smoke = _make_smoke_particles()
		_damage_smoke.position = Vector2.ZERO
		add_child(_damage_smoke)
		_damage_smoke.emitting = true

	if hp <= 0:
		_explode()


# ========== 以下完全复制 TrafficCar.gd 已验证代码 ==========

func _make_smoke_particles() -> GPUParticles2D:
	var p := GPUParticles2D.new()
	p.amount = 15
	p.lifetime = 6.0
	p.one_shot = false
	p.explosiveness = 0.0
	p.z_index = 50
	p.texture = load("res://assets/sprites/Special_effects/black_smoke.png")
	var wsmat := ParticleProcessMaterial.new()
	wsmat.gravity = Vector3.ZERO
	wsmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	wsmat.emission_sphere_radius = 25.0
	wsmat.spread = 30.0
	wsmat.initial_velocity_min = 40.0
	wsmat.initial_velocity_max = 80.0
	wsmat.direction = Vector3(0, -1, 0)
	wsmat.scale_min = 0.1
	wsmat.scale_max = 3.0
	if smoke_tinted:
		wsmat.color = Color(0.02, 0.02, 0.02, 0.6)
	else:
		wsmat.color = Color(1, 1, 1, 1)
	var scale_curve := Curve.new()
	scale_curve.add_point(Vector2(0, 0.3))
	scale_curve.add_point(Vector2(1, 3.0))
	var scale_tex := CurveTexture.new()
	scale_tex.curve = scale_curve
	wsmat.scale_curve = scale_tex
	var alpha_grad := Gradient.new()
	if smoke_tinted:
		alpha_grad.add_point(0.0, Color(0.02, 0.02, 0.02, 0.6))
		alpha_grad.add_point(0.8, Color(0.02, 0.02, 0.02, 0.5))
		alpha_grad.add_point(1.0, Color(0.02, 0.02, 0.02, 0.0))
	else:
		alpha_grad.add_point(0.0, Color(1, 1, 1, 0.6))
		alpha_grad.add_point(0.8, Color(1, 1, 1, 0.5))
		alpha_grad.add_point(1.0, Color(1, 1, 1, 0.0))
	var alpha_tex := GradientTexture1D.new()
	alpha_tex.gradient = alpha_grad
	wsmat.color_ramp = alpha_tex
	p.process_material = wsmat
	return p


func _explode():
	is_destroyed = true
	collision_layer = 0
	collision_mask = 0

	# 停止半血黑烟
	if _damage_smoke:
		_damage_smoke.emitting = false
		_damage_smoke.queue_free()

	# 隐藏贴图
	for child in get_children():
		if child is Sprite2D:
			child.visible = false

	# 火光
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
	fmat.scale_min = 0.6
	fmat.scale_max = 0.8
	fmat.color = Color(1, 0.5, 0.1)
	fmat.gravity = Vector3.ZERO
	fmat.initial_velocity_min = 0.0
	fmat.initial_velocity_max = 0.0
	fire.process_material = fmat
	get_tree().current_scene.add_child(fire)
	fire.emitting = true

	# 蘑菇云
	var cloud_tex := load("res://assets/sprites/Special_effects/grey-blackSmokeCloud.png") as Texture2D
	var cloud := Sprite2D.new()
	cloud.texture = cloud_tex
	cloud.global_position = global_position + Vector2(0, 50)
	cloud.centered = true
	cloud.offset = Vector2(0, -150)
	cloud.z_index = 200
	cloud.scale = Vector2(0.2, 0.2)
	cloud.modulate = Color(0.4, 0.4, 0.4, 0.8)
	get_tree().current_scene.add_child(cloud)
	var st := cloud.create_tween()
	st.tween_property(cloud, "scale", Vector2(1.5, 1.5), 3.0)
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

	# 残骸（复用车辆 _spawn_wreckage 逻辑）
	_spawn_wreckage()

	# 手雷级别爆炸伤害
	var mech: Node = load("res://src/effects/throwables/ThrowableMechanics.gd").new()
	mech.setup("frag", global_position, 300.0, self)

	# 动态火焰
	var flame_tex = load("res://assets/sprites/Special_effects/brightRed-orangeFlame.png")
	var flame_sprites: Array[Sprite2D] = []
	for i in range(12):
		var angle := randf_range(0, TAU)
		var r := randf_range(0, 25.0)
		var flame := Sprite2D.new()
		flame.texture = flame_tex
		flame.global_position = global_position + Vector2(cos(angle) * r, sin(angle) * r)
		flame.z_index = 50
		flame.scale = Vector2(0.25, 0.25)
		flame.modulate = Color(1, 0.4, 0.1, 0.4)
		get_tree().current_scene.add_child(flame)
		flame_sprites.append(flame)

		var tw := flame.create_tween()
		tw.set_loops()
		tw.tween_property(flame, "scale", Vector2(0.3, 0.35), randf_range(0.15, 0.3))
		tw.tween_property(flame, "scale", Vector2(0.12, 0.18), randf_range(0.15, 0.3))

	# 黑烟（复用共享方法，与车辆完全一致）
	var wreck_smoke: GPUParticles2D = _make_smoke_particles()
	wreck_smoke.position = Vector2.ZERO
	add_child(wreck_smoke)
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
