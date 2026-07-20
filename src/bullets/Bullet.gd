# src/bullets/Bullet.gd
extends Area2D

var speed: float = 1500.0
var direction: Vector2 = Vector2.RIGHT
var damage: int = 1
var shooter_faction: String = ""
var shooter: Node2D
var knockback: float = 5.0

var _trail_points: Array[Vector2] = []
var _bounced: bool = false
var ricochet_chance: float = 0.3
const TRAIL_LENGTH: int = 12
const TRAIL_COLOR: Color = Color(0.98, 0.85, 0.2, 0.9)
const RICOCHET_SPREAD: float = 0.4
const SPARK_TEX := preload("res://assets/sprites/hitSpark.png")

@onready var timer: Timer = $Timer

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	timer.timeout.connect(queue_free)
	timer.start(3.0)

	# 贴墙/贴车射击：临时忽略墙壁(1)和掩体(16)层，避免首帧误销毁
	var _saved_mask: int = collision_mask
	collision_mask &= ~(1 | 16)
	await get_tree().create_timer(0.05).timeout
	collision_mask = _saved_mask

func _physics_process(delta: float) -> void:
	_trail_points.push_front(global_position)
	if _trail_points.size() > TRAIL_LENGTH:
		_trail_points.resize(TRAIL_LENGTH)

	position += direction * speed * delta
	queue_redraw()

func _draw() -> void:
	if _trail_points.size() < 2:
		return

	var local_pts: Array[Vector2] = []
	for pt in _trail_points:
		local_pts.append(to_local(pt))

	for i in range(local_pts.size() - 1):
		var alpha: float = 1.0 - float(i) / TRAIL_LENGTH
		var width: float = 3.0 * alpha
		draw_line(local_pts[i], local_pts[i + 1], Color(TRAIL_COLOR, TRAIL_COLOR.a * alpha), width)

func _hit_character(body: Node2D, dmg: int) -> bool:
	if body.get("collision_layer") == 0:
		return false
	if body.get("faction") != shooter_faction:
		var atk_pos: Vector2 = shooter.global_position if shooter else global_position
		# 记录谁打的，让受害者知道该还手打谁
		body.set_meta("last_hit_faction", shooter_faction)
		body.take_damage(dmg, atk_pos, knockback)
		if shooter_faction == "faction_player" and body.is_in_group("enemies"):
			body.set("player_attacked_me", true)
			body.set("_hit_by_player", true)
		return true
	return false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("boundary"):
		_play_hit_effects("rock")  # 特效始终播放
		queue_free()
		return
	if body.is_in_group("cars") and body.has_method("take_damage"):
		_play_hit_effects("metal")  # 特效始终播放
		if _hit_character(body, damage):
			queue_free()
		return
	if body.is_in_group("cover"):
		_play_hit_effects("metal")
		if body.has_method("take_damage"):
			_hit_character(body, damage)
		if randf() <= ricochet_chance:
			_try_ricochet()
		else:
			queue_free()
		return
	if body.get_node_or_null("HurtBox") != null:
		return
	if body.has_method("take_damage"):
		if _hit_character(body, damage):
			queue_free()
		return
	_play_hit_effects("rock")  # 特效始终播放
	if randf() <= ricochet_chance:
		_try_ricochet()
	else:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("cover_hitbox"):
		_play_hit_effects("metal")  # 特效始终播放
		if randf() <= ricochet_chance:
			_try_ricochet()
		else:
			queue_free()
		return
	var parent = area.get_parent()
	if parent and parent.has_method("take_damage"):
		var dmg = damage * 2 if area.name == "HeadBox" else damage
		if _hit_character(parent, dmg):
			queue_free()

func _play_hit_effects(surface: String) -> void:
	var sfx := "hit_metal" if surface == "metal" else "hit_rock"
	AudioManager.play(sfx, global_position, randf_range(-3.0, 0.0), false, randf_range(0.9, 1.1))

	# 生成拉丝长条火花粒子（GPUParticles2D 一次性爆发）
	var spark := GPUParticles2D.new()
	spark.texture = SPARK_TEX
	spark.amount = randi_range(10, 15)
	spark.lifetime = randf_range(0.15, 0.25)
	spark.one_shot = true
	spark.explosiveness = 1.0
	spark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spark.global_position = global_position
	spark.z_index = 11

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	# 沿子弹反方向散射，模拟撞击法线
	mat.direction = Vector3(-direction.x, -direction.y, 0)
	mat.spread = randf_range(20.0, 30.0)
	mat.initial_velocity_min = 500.0
	mat.initial_velocity_max = 900.0
	mat.damping_min = 3.0
	mat.damping_max = 5.0
	mat.gravity = Vector3(0, 0, 0)
	mat.scale_min = 0.2
	mat.scale_max = 1.5
	# 纯白/亮黄，无红色
	mat.color = Color(1, 0.95, 0.8, 1)

	# 颜色渐变：亮黄 → 透明
	var color_ramp := GradientTexture1D.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.95, 0.6, 1))
	grad.set_color(1, Color(1, 0.9, 0.5, 0))
	color_ramp.gradient = grad
	mat.color_ramp = color_ramp

	# 纹理角度锁定：长条方向与运动方向一致
	mat.angle_min = 0.0
	mat.angle_max = 0.0

	# 缩放曲线：出生拉伸 → 快速缩小，增强拉丝感
	var scale_curve := CurveTexture.new()
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(0.15, 1.3))
	curve.add_point(Vector2(1, 0))
	scale_curve.curve = curve
	mat.scale_curve = scale_curve

	spark.process_material = mat

	get_tree().current_scene.add_child(spark)
	spark.emitting = true
	spark.finished.connect(spark.queue_free)

func _try_ricochet() -> void:
	if _bounced:
		queue_free()
		return
	_bounced = true
	if shooter and shooter.has_method("_on_shot_missed"):
		shooter._on_shot_missed()
	_spawn_spark(global_position)
	direction = -direction.rotated(randf_range(-RICOCHET_SPREAD, RICOCHET_SPREAD))
	# 弹头挪回反弹点，避免卡墙里
	position -= direction * 4
	_trail_points.clear()

func _spawn_spark(pos: Vector2) -> void:
	for i in range(5):
		var dot = Sprite2D.new()
		dot.texture = _make_dot_tex()
		dot.global_position = pos + Vector2(randf_range(-4, 4), randf_range(-4, 4))
		dot.z_index = 11
		get_tree().current_scene.add_child(dot)
		var tween = dot.create_tween()
		var angle = randf_range(0, TAU)
		var dist = randf_range(10, 25)
		tween.tween_property(dot, "position", dot.position + Vector2(cos(angle), sin(angle)) * dist, 0.2)
		tween.parallel().tween_property(dot, "modulate:a", 0.0, 0.2)
		tween.tween_callback(dot.queue_free)

var _dot_tex: ImageTexture

func _make_dot_tex() -> ImageTexture:
	if _dot_tex:
		return _dot_tex
	var img = Image.create(3, 3, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 0.85, 0.2, 1))
	_dot_tex = ImageTexture.create_from_image(img)
	return _dot_tex
