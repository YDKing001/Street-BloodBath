# ============================================================
# SkillVFX.gd — 技能视觉效果
#
# 职责：
#   - 升级光圈+翅膀闪烁（传奇风格）
#   - 自动回血红色气泡上浮（王国风格）
#   - 血怒白色爆气特效 + 移动拖尾（红狼大招风格）
#   - 复活甲白色光圈（购买后出现，触发后爆开消失）
#
# 父类：Node2D（挂 Player 子节点）
# 信号：无（内部使用）
# ============================================================
extends Node2D

var _player: Node2D
var _skill_system: Node

# 血怒特效节点
var _blood_rush_particles: GPUParticles2D
var _blood_rush_light: PointLight2D

# 血怒移动拖尾
var _trail_timer: float = 0.0
const TRAIL_INTERVAL: float = 0.04

# 复活甲光圈
var _revival_ring: Sprite2D


func _ready() -> void:
	_player = get_parent() as Node2D
	z_index = 50

	# 找到 SkillSystem 并连接信号
	for child in _player.get_children():
		if child is Node and child.get_script() != null:
			var path: String = child.get_script().resource_path
			if path.ends_with("SkillSystem.gd"):
				_skill_system = child
				break

	if _skill_system:
		if _skill_system.has_signal("level_up_effect"):
			_skill_system.level_up_effect.connect(_on_level_up)
		if _skill_system.has_signal("regen_tick"):
			_skill_system.regen_tick.connect(_on_regen_tick)
		if _skill_system.has_signal("blood_rush_started"):
			_skill_system.blood_rush_started.connect(_start_blood_rush_vfx)
		if _skill_system.has_signal("blood_rush_ended"):
			_skill_system.blood_rush_ended.connect(_stop_blood_rush_vfx)
		if _skill_system.has_signal("revival_triggered"):
			_skill_system.revival_triggered.connect(_on_revival_used)
		if _skill_system.has_signal("skill_purchased"):
			_skill_system.skill_purchased.connect(_on_skill_purchased)

	# 检查已购买技能（从存档恢复时）
	call_deferred("_check_existing_skills")


func _check_existing_skills() -> void:
	if not _skill_system:
		return
	if _skill_system.has_revival:
		_show_revival_ring()


func _on_skill_purchased(skill_id: String) -> void:
	if skill_id == "revival":
		_show_revival_ring()


func _process(delta: float) -> void:
	if not _skill_system:
		return

	# 血怒移动拖尾
	if _skill_system.is_blood_rush_active() and _player.velocity.length() > 50.0:
		_trail_timer -= delta
		if _trail_timer <= 0.0:
			_trail_timer = TRAIL_INTERVAL
			_spawn_move_trail()


# ============================================================
#  升级效果 — 金色光圈扩散 + 翅膀闪烁
# ============================================================

func _on_level_up() -> void:
	var ring := _make_expanding_ring(Color(1, 0.85, 0.2, 0.9), 120.0, 0.6)
	add_child(ring)
	_spawn_wing_burst()
	_spawn_screen_flash(Color(1, 0.9, 0.3, 0.3), 0.3)


func _make_expanding_ring(color: Color, max_radius: float, duration: float) -> Node2D:
	var ring := Node2D.new()
	ring.name = "LevelUpRing"

	var steps := 60
	var points := PackedVector2Array()
	for i in range(steps):
		var angle: float = TAU * float(i) / float(steps)
		points.append(Vector2(cos(angle), sin(angle)) * 8.0)

	var line := Line2D.new()
	line.points = points
	line.width = 6.0
	line.default_color = color
	line.z_index = 100
	line.closed = true
	ring.add_child(line)

	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(line, "width", 2.0, duration)
	tw.tween_property(line, "default_color", Color(color, 0.0), duration)
	tw.tween_property(line, "scale", Vector2(max_radius / 8.0, max_radius / 8.0), duration).set_ease(Tween.EASE_OUT)
	tw.tween_callback(ring.queue_free).set_delay(duration)

	return ring


func _spawn_wing_burst() -> void:
	for side in [-1, 1]:
		var particles := GPUParticles2D.new()
		particles.name = "WingBurst_%d" % side
		particles.amount = 20
		particles.lifetime = 0.5
		particles.one_shot = true
		particles.explosiveness = 1.0
		particles.position = Vector2(side * 30, 0)
		particles.z_index = 99

		var mat := ParticleProcessMaterial.new()
		mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		mat.spread = 60.0
		mat.direction = Vector3(side, -0.5, 0)
		mat.initial_velocity_min = 60.0
		mat.initial_velocity_max = 180.0
		mat.scale_min = 0.1
		mat.scale_max = 0.5
		mat.color = Color(1, 0.9, 0.3, 0.9)
		mat.gravity = Vector3(0, -20, 0)
		particles.process_material = mat

		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(Color(1, 1, 1, 1))
		particles.texture = ImageTexture.create_from_image(img)
		particles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		add_child(particles)
		particles.emitting = true
		await get_tree().create_timer(1.0).timeout
		if is_instance_valid(particles):
			particles.queue_free()


func _spawn_screen_flash(color: Color, duration: float) -> void:
	var flash := ColorRect.new()
	flash.name = "SkillScreenFlash"
	flash.size = get_viewport().get_visible_rect().size
	flash.color = color
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.z_index = 200

	var canvas := CanvasLayer.new()
	canvas.layer = 200
	canvas.add_child(flash)
	get_tree().root.add_child(canvas)

	var tw := flash.create_tween()
	tw.tween_property(flash, "color", Color(color, 0.0), duration)
	tw.tween_callback(canvas.queue_free)


# ============================================================
#  回血气泡 — 红色小气泡从主角下半身上浮（王国风格）
# ============================================================

func _on_regen_tick(amount: int) -> void:
	var bubble_count: int = clampi(amount, 1, 5)
	for _i in range(bubble_count):
		_spawn_regen_bubble()


func _spawn_regen_bubble() -> void:
	var bubble := Sprite2D.new()
	bubble.name = "RegenBubble"

	var size := randi_range(4, 8)
	var img := Image.create(size * 2, size * 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(size * 2):
		for x in range(size * 2):
			var dx: float = float(x) - float(size)
			var dy: float = float(y) - float(size)
			var d: float = sqrt(dx * dx + dy * dy)
			if d < float(size):
				var a: float = (1.0 - d / float(size)) * 0.8
				img.set_pixel(x, y, Color(1, 0.2, 0.2, a))
	bubble.texture = ImageTexture.create_from_image(img)
	bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	# 从主角下半身（脚部区域）往上冒，覆盖整个角色
	bubble.position = Vector2(randf_range(-22, 22), randf_range(-5, 25))
	bubble.z_index = 60
	add_child(bubble)

	var tw := bubble.create_tween()
	tw.set_parallel(true)
	var rise_y: float = -randf_range(50, 100)
	var drift_x: float = randf_range(-20, 20)
	tw.tween_property(bubble, "position", bubble.position + Vector2(drift_x, rise_y), randf_range(0.8, 1.5)).set_ease(Tween.EASE_OUT)
	tw.tween_property(bubble, "modulate:a", 0.0, randf_range(0.6, 1.2))
	tw.tween_callback(bubble.queue_free).set_delay(1.5)


# ============================================================
#  血怒 — 白色爆气 + 移动拖尾（红狼大招风格）
# ============================================================

func _start_blood_rush_vfx() -> void:
	_spawn_blood_rush_burst()
	_create_blood_rush_aura()


func _spawn_blood_rush_burst() -> void:
	var burst := GPUParticles2D.new()
	burst.name = "BloodRushBurst"
	burst.amount = 80
	burst.lifetime = 0.8
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.z_index = 95

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.spread = 180.0
	mat.initial_velocity_min = 150.0
	mat.initial_velocity_max = 500.0
	mat.scale_min = 0.15
	mat.scale_max = 0.9
	mat.color = Color(1, 1, 1, 0.9)
	mat.damping_min = 2.0
	mat.damping_max = 4.0
	burst.process_material = mat

	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	burst.texture = ImageTexture.create_from_image(img)

	add_child(burst)
	burst.emitting = true

	if _player and _player.has_node("Camera2D"):
		var cam: Camera2D = _player.get_node("Camera2D")
		if cam.has_method("apply_shake"):
			cam.apply_shake(4.0, 0.2)

	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(burst):
		burst.queue_free()


func _create_blood_rush_aura() -> void:
	if _blood_rush_particles and is_instance_valid(_blood_rush_particles):
		_blood_rush_particles.queue_free()

	_blood_rush_particles = GPUParticles2D.new()
	_blood_rush_particles.name = "BloodRushAura"
	_blood_rush_particles.amount = 30
	_blood_rush_particles.lifetime = 0.4
	_blood_rush_particles.one_shot = false
	_blood_rush_particles.explosiveness = 0.3
	_blood_rush_particles.z_index = 90

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.spread = 30.0
	mat.initial_velocity_min = 20.0
	mat.initial_velocity_max = 80.0
	mat.scale_min = 0.05
	mat.scale_max = 0.3
	mat.color = Color(1, 1, 1, 0.7)
	mat.gravity = Vector3(0, -30, 0)
	mat.damping_min = 1.0
	mat.damping_max = 2.0
	_blood_rush_particles.process_material = mat

	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	_blood_rush_particles.texture = ImageTexture.create_from_image(img)

	add_child(_blood_rush_particles)
	_blood_rush_particles.emitting = true

	_blood_rush_light = PointLight2D.new()
	_blood_rush_light.name = "BloodRushLight"
	_blood_rush_light.enabled = true
	_blood_rush_light.energy = 0.4
	_blood_rush_light.color = Color(1, 0.95, 0.8)
	_blood_rush_light.texture_scale = 3.0
	_blood_rush_light.z_index = 89
	add_child(_blood_rush_light)


func _stop_blood_rush_vfx() -> void:
	if _blood_rush_particles and is_instance_valid(_blood_rush_particles):
		_blood_rush_particles.emitting = false
		await get_tree().create_timer(0.5).timeout
		if is_instance_valid(_blood_rush_particles):
			_blood_rush_particles.queue_free()
		_blood_rush_particles = null

	if _blood_rush_light and is_instance_valid(_blood_rush_light):
		_blood_rush_light.queue_free()
		_blood_rush_light = null


# ============================================================
#  血怒移动拖尾 — 白色气流粒子
# ============================================================

func _spawn_move_trail() -> void:
	var trail := GPUParticles2D.new()
	trail.name = "BloodRushTrail"
	trail.amount = 6
	trail.lifetime = 0.6
	trail.one_shot = true
	trail.explosiveness = 1.0
	trail.position = Vector2(randf_range(-18, 18), randf_range(-5, 25))
	trail.z_index = 88

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.spread = 45.0
	mat.direction = Vector3(0, 1, 0)
	mat.initial_velocity_min = 30.0
	mat.initial_velocity_max = 100.0
	mat.scale_min = 0.12
	mat.scale_max = 0.6
	mat.color = Color(1, 1, 1, 0.8)
	mat.damping_min = 1.5
	mat.damping_max = 3.0
	mat.gravity = Vector3(0, -10, 0)
	trail.process_material = mat

	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	trail.texture = ImageTexture.create_from_image(img)

	add_child(trail)
	trail.emitting = true
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(trail):
		trail.queue_free()


# ============================================================
#  复活甲 — 白色光圈（购买后出现，触发后爆开消失）
# ============================================================

func _show_revival_ring() -> void:
	if _revival_ring and is_instance_valid(_revival_ring):
		return

	_revival_ring = Sprite2D.new()
	_revival_ring.name = "RevivalRing"

	var ring_size := 90
	var img := Image.create(ring_size, ring_size, false, Image.FORMAT_RGBA8)
	var cx: float = float(ring_size) / 2.0
	var cy: float = float(ring_size) / 2.0
	var outer_r: float = cx - 4.0
	var inner_r: float = outer_r - 5.0
	img.fill(Color(0, 0, 0, 0))
	for y in range(ring_size):
		for x in range(ring_size):
			var dx: float = float(x) - cx
			var dy: float = float(y) - cy
			var d: float = sqrt(dx * dx + dy * dy)
			if d <= outer_r and d >= inner_r:
				var a: float = 0.9
				if d < inner_r + 1.5 or d > outer_r - 1.5:
					a = 0.5
				img.set_pixel(x, y, Color(1, 1, 1, a))

	_revival_ring.texture = ImageTexture.create_from_image(img)
	_revival_ring.z_index = 80
	_revival_ring.position = Vector2(0, -10)
	add_child(_revival_ring)

	# 出现时缩放动画
	_revival_ring.scale = Vector2(0.3, 0.3)
	var tw_in := _revival_ring.create_tween()
	tw_in.tween_property(_revival_ring, "scale", Vector2(1.0, 1.0), 0.3).set_ease(Tween.EASE_OUT)

	# 持续旋转
	var tw := _revival_ring.create_tween()
	tw.set_loops()
	tw.tween_property(_revival_ring, "rotation", TAU, 3.0).as_relative()


func _on_revival_used() -> void:
	# 光圈爆开消失
	if _revival_ring and is_instance_valid(_revival_ring):
		var tw := _revival_ring.create_tween()
		tw.set_parallel(true)
		tw.tween_property(_revival_ring, "scale", Vector2(3.0, 3.0), 0.4).set_ease(Tween.EASE_OUT)
		tw.tween_property(_revival_ring, "modulate:a", 0.0, 0.4)
		tw.tween_callback(_revival_ring.queue_free)
		_revival_ring = null

	# 大型爆发粒子覆盖全身
	var burst := GPUParticles2D.new()
	burst.name = "RevivalBurst"
	burst.amount = 80
	burst.lifetime = 0.7
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.z_index = 95
	burst.position = Vector2(0, 5)

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.spread = 180.0
	mat.initial_velocity_min = 80.0
	mat.initial_velocity_max = 500.0
	mat.scale_min = 0.2
	mat.scale_max = 1.2
	mat.color = Color(1, 1, 1, 0.85)
	mat.damping_min = 1.5
	mat.damping_max = 3.0
	mat.gravity = Vector3(0, -20, 0)
	burst.process_material = mat

	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	burst.texture = ImageTexture.create_from_image(img)

	add_child(burst)
	burst.emitting = true

	if _player and _player.has_node("Camera2D"):
		var cam: Camera2D = _player.get_node("Camera2D")
		if cam.has_method("apply_shake"):
			cam.apply_shake(3.0, 0.15)

	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(burst):
		burst.queue_free()
