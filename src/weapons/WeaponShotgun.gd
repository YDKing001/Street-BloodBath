# src/weapons/WeaponShotgun.gd — 霰弹枪（粒子散射 + 逐发换弹）
extends Node2D

@export var weapon_data: WeaponBase

# 霰弹枪特有参数
@export var pellet_count: int = 10
@export var spread_angle: float = 35.0
@export var pellet_range: float = 200.0

# 枪口火焰参数
@export var flash_amount: int = 15
@export var flash_lifetime: float = 0.12
@export var flash_scale_min: float = 0.2
@export var flash_scale_max: float = 0.6
@export var flash_spread: float = 60.0
@export var flash_speed_min: float = 40.0
@export var flash_speed_max: float = 120.0
@export var flash_color: Color = Color(1, 0.85, 0.1, 1)
@export var flash_modulate: Color = Color(1, 0.9, 0.3, 0.9)
@export var light_energy: float = 0.35
@export var light_scale: float = 2.5

var current_ammo: int = 0
var can_shoot: bool = true
var is_reloading: bool = false
var ammo_supplier: Node2D
var muzzle: Marker2D
var _muzzle_flash: GPUParticles2D
var _muzzle_light: PointLight2D
var _empty_cooldown: float = 0.0
var _empty_click_cooldown: float = 0.0
var _reload_cycle: int = 0
const SHELL_SCENE = preload("res://src/weapons/Shell.tscn")

signal ammo_changed(current: int, max_ammo: int)
signal reload_started(reload_time: float)
signal reload_finished()
signal shot_fired(muzzle_pos: Vector2, dir: Vector2)


func _ready() -> void:
	current_ammo = weapon_data.magazine_size

	muzzle = Marker2D.new()
	muzzle.name = "Muzzle"
	add_child(muzzle)

	_muzzle_flash = GPUParticles2D.new()
	_muzzle_flash.name = "MuzzleFlash"
	_muzzle_flash.amount = flash_amount
	_muzzle_flash.lifetime = flash_lifetime
	_muzzle_flash.one_shot = true
	_muzzle_flash.explosiveness = 1.0
	_muzzle_flash.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_muzzle_flash.emitting = false
	_muzzle_flash.modulate = flash_modulate

	var tex: Texture2D = load("res://assets/sprites/rifleFlash.png")
	if tex:
		_muzzle_flash.texture = tex
	else:
		var fb_img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		fb_img.fill(Color(1, 1, 1, 1))
		_muzzle_flash.texture = ImageTexture.create_from_image(fb_img)

	var flash_mat := ParticleProcessMaterial.new()
	flash_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	flash_mat.direction = Vector3(1, 0, 0)
	flash_mat.spread = flash_spread
	flash_mat.initial_velocity_min = flash_speed_min
	flash_mat.initial_velocity_max = flash_speed_max
	flash_mat.scale_min = flash_scale_min
	flash_mat.scale_max = flash_scale_max
	flash_mat.color = flash_color
	_muzzle_flash.process_material = flash_mat
	muzzle.add_child(_muzzle_flash)

	_muzzle_light = PointLight2D.new()
	_muzzle_light.name = "MuzzleLight"
	_muzzle_light.enabled = false
	_muzzle_light.energy = 0.0
	var light_img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	light_img.fill(Color(0, 0, 0, 0))
	var lc := Color(1, 0.9, 0.4, 1)
	for y in 128:
		for x in 128:
			var dx: float = (float(x) - 64.0) / 64.0
			var dy: float = (float(y) - 64.0) / 64.0
			var d: float = dx * dx + dy * dy
			if d < 1.0:
				var a: float = (1.0 - d) * (1.0 - d)
				light_img.set_pixel(x, y, Color(lc.r, lc.g, lc.b, a))
	_muzzle_light.texture = ImageTexture.create_from_image(light_img)
	_muzzle_light.texture_scale = light_scale
	_muzzle_light.color = Color(1, 0.85, 0.2)
	_muzzle_light.z_index = 100
	muzzle.add_child(_muzzle_light)


func _process(delta: float) -> void:
	if _empty_cooldown > 0.0:
		_empty_cooldown -= delta
	if _empty_click_cooldown > 0.0:
		_empty_click_cooldown -= delta


func update_muzzle(dir: Vector2) -> void:
	if muzzle:
		muzzle.position = dir * 28.0
		muzzle.rotation = dir.angle()


func get_muzzle_pos() -> Vector2:
	if muzzle:
		return muzzle.global_position
	return global_position


# ========== 射击 ==========

func shoot(faction: String, _muzzle_pos: Vector2, dir: Vector2) -> void:
	# 先中断换弹（不 return，继续射击）
	if is_reloading:
		stop_reload()
	if not can_shoot:
		return
	if current_ammo <= 0:
		if _empty_click_cooldown <= 0.0:
			AudioManager.play("empty_magazine", global_position, 0.0, false)
			_empty_click_cooldown = 0.3
		return

	var mpos := get_muzzle_pos()

	_muzzle_flash.restart()
	_muzzle_light.enabled = true
	_muzzle_light.energy = light_energy
	var tw := create_tween()
	tw.tween_property(_muzzle_light, "energy", 0.0, 0.1)
	tw.tween_callback(func(): _muzzle_light.enabled = false)

	_spawn_pellets(mpos, dir)
	_detect_pellet_hits(mpos, dir, faction)
	_eject_shell(mpos, dir)

	AudioManager.play("SG_fire", mpos, 0.0, false)
	shot_fired.emit(mpos, dir)
	_broadcast_gunshot(mpos)

	current_ammo -= 1
	ammo_changed.emit(current_ammo, weapon_data.magazine_size)
	can_shoot = false
	await get_tree().create_timer(weapon_data.fire_rate).timeout
	can_shoot = true


func _spawn_pellets(origin: Vector2, dir: Vector2) -> void:
	if not weapon_data.bullet_texture:
		return
	var pellets := GPUParticles2D.new()
	pellets.texture = weapon_data.bullet_texture
	pellets.amount = pellet_count
	pellets.lifetime = randf_range(0.15, 0.25)
	pellets.one_shot = true
	pellets.explosiveness = 1.0
	pellets.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pellets.global_position = origin
	pellets.z_index = 10

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	mat.direction = Vector3(dir.x, dir.y, 0)
	mat.spread = spread_angle
	mat.initial_velocity_min = weapon_data.bullet_speed * 0.6
	mat.initial_velocity_max = weapon_data.bullet_speed
	mat.damping_min = 5.0
	mat.damping_max = 8.0
	mat.gravity = Vector3(0, 0, 0)
	mat.scale_min = 0.5
	mat.scale_max = 0.5
	mat.color = Color(1, 0.95, 0.6, 1)
	pellets.process_material = mat

	get_tree().current_scene.add_child(pellets)
	pellets.emitting = true
	pellets.finished.connect(pellets.queue_free)


func _detect_pellet_hits(origin: Vector2, dir: Vector2, _faction: String) -> void:
	var space := get_world_2d().direct_space_state
	var half_spread: float = spread_angle / 2.0
	var angle_step: float = spread_angle / float(pellet_count - 1) if pellet_count > 1 else 0.0

	var shooter: Node = get_parent()
	while shooter and not shooter is CharacterBody2D:
		shooter = shooter.get_parent()

	var hits_per_enemy: Dictionary = {}
	for i in range(pellet_count):
		var angle_offset: float = -half_spread + angle_step * float(i)
		var ray_dir := dir.rotated(deg_to_rad(angle_offset))
		var to := origin + ray_dir * pellet_range

		# area ray：HurtBox(layer 32) + 物件 HitArea(layer 1)
		var query := PhysicsRayQueryParameters2D.create(origin, to, 1 | 32)
		query.collide_with_areas = true
		query.collide_with_bodies = false
		if shooter:
			query.exclude = [shooter]

		# 墙壁/掩体撞击特效
		var body_q := PhysicsRayQueryParameters2D.create(origin, to, 1 | 16)
		body_q.collide_with_areas = false
		body_q.collide_with_bodies = true
		if shooter:
			body_q.exclude = [shooter]
		var body_hit := space.intersect_ray(body_q)
		if not body_hit.is_empty():
			var bc: Node = body_hit.collider
			if not bc.get("faction"):
				_pellet_hit_fx(body_hit.position, ray_dir, bc)

		var result := space.intersect_ray(query)
		if result.is_empty():
			continue

		var collider: Node2D = result.collider
		var target: Node2D
		if collider.has_method("take_damage"):
			target = collider
		else:
			target = collider.get_parent() as Node2D

		if not target:
			continue

		# 敌人：累加命中，统一结算
		if target.has_method("take_damage"):
			if target.get("faction") == _faction:
				continue
			var id: int = target.get_instance_id()
			if not hits_per_enemy.has(id):
				hits_per_enemy[id] = { "body": target, "count": 0 }
			hits_per_enemy[id]["count"] += 1
			continue

		# NM物件：street_obj_hit 组 → 通过 _on_hit 触发扣血
		if collider.is_in_group("street_obj_hit") or target.get("material_type") == "NM":
			if target.is_queued_for_deletion():
				continue
			_hit_street_obj(target)

	# 结算敌人伤害
	for entry in hits_per_enemy.values():
		var body: Node2D = entry["body"]
		var hits: int = entry["count"]
		var dmg: int = weapon_data.damage * hits
		body.take_damage(dmg, origin, weapon_data.bullet_knockback)


# ---- NM物件受击 ----

func _hit_street_obj(target: Node2D) -> void:
	# 创建带 damage 属性的模拟 Area2D，调用 _on_hit 走物件原生伤害链路
	var tmp_area := Area2D.new()
	var s := GDScript.new()
	s.source_code = "extends Area2D\nvar damage: int = 20\n"
	var err := s.reload()
	if err == OK:
		tmp_area.set_script(s)
		if target.has_method("_on_hit"):
			target._on_hit(tmp_area)
	else:
		# 运行时编译失败，退化为直接操作 hp
		var cur_hp = target.get("hp")
		cur_hp -= 20
		target.set("hp", cur_hp)
		if cur_hp <= 0 and target.has_method("_destroy"):
			target._destroy()
	tmp_area.free()


# ---- 撞击特效 ----

const SPARK_TEX := preload("res://assets/sprites/hitSpark.png")

func _pellet_hit_fx(hit_pos: Vector2, ray_dir: Vector2, collider: Node) -> void:
	var surface: String = "rock"
	if collider.is_in_group("cover"):
		surface = "metal"
	var mt = collider.get("material_type")
	if mt == "M":
		surface = "metal"

	var sfx := "hit_metal" if surface == "metal" else "hit_rock"
	AudioManager.play(sfx, hit_pos, 0.0, false, randf_range(0.9, 1.1))

	var spark := GPUParticles2D.new()
	spark.texture = SPARK_TEX
	spark.amount = randi_range(10, 15)
	spark.lifetime = randf_range(0.15, 0.25)
	spark.one_shot = true
	spark.explosiveness = 1.0
	spark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spark.global_position = hit_pos
	spark.z_index = 11

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	mat.direction = Vector3(-ray_dir.x, -ray_dir.y, 0)
	mat.spread = randf_range(20.0, 30.0)
	mat.initial_velocity_min = 500.0
	mat.initial_velocity_max = 900.0
	mat.damping_min = 3.0
	mat.damping_max = 5.0
	mat.gravity = Vector3(0, 0, 0)
	mat.scale_min = 0.2
	mat.scale_max = 1.5
	mat.color = Color(1, 0.95, 0.8, 1)

	var color_ramp := GradientTexture1D.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.95, 0.6, 1))
	grad.set_color(1, Color(1, 0.9, 0.5, 0))
	color_ramp.gradient = grad
	mat.color_ramp = color_ramp

	mat.angle_min = 0.0
	mat.angle_max = 0.0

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


func _broadcast_gunshot(origin: Vector2) -> void:
	SoundManager.emit_sound(origin, 800.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.has_method("hear_gunshot"):
			continue
		var d: float = origin.distance_to(enemy.global_position)
		if d <= enemy.hear_range:
			enemy.hear_gunshot(origin)


func _eject_shell(muzzle_pos: Vector2, dir: Vector2) -> void:
	var shell = SHELL_SCENE.instantiate()
	# 霰弹枪用专属弹壳贴图，覆盖 Shell.tscn 的默认贴图
	var sg_tex: Texture2D = load("res://assets/sprites/SGshell.png")
	if sg_tex:
		shell.texture = sg_tex
	else:
		# TODO: 替换为 SGshell.png
		pass
	var eject_pos = muzzle_pos - dir * 12
	shell.global_position = eject_pos + Vector2(randf_range(-4, 4), randf_range(-4, 4))
	shell.z_index = 5
	get_tree().current_scene.add_child(shell)

	var side = Vector2(-dir.y, dir.x) * (1.0 if randf() > 0.5 else -1.0)
	var tween = shell.create_tween()
	tween.set_parallel()
	tween.tween_property(shell, "position", shell.position + side * 20 + Vector2(0, -12), 0.3)
	tween.tween_property(shell, "rotation", randf_range(8, 15) * side.x, 0.5)
	var fade = shell.create_tween()
	fade.tween_interval(0.5)
	fade.tween_property(shell, "modulate:a", 0.0, 0.4)
	fade.tween_callback(shell.queue_free)


# ========== 换弹 ==========

func reload() -> void:
	start_reload()


func start_reload() -> void:
	if is_reloading:
		return
	if current_ammo >= weapon_data.magazine_size:
		return
	var ammo_item: ItemData = weapon_data.ammo_item if weapon_data else null
	if ammo_supplier and ammo_supplier.has_method("_has_reserve_ammo"):
		if not ammo_supplier._has_reserve_ammo(ammo_item):
			if _empty_cooldown <= 0.0:
				AudioManager.play("empty_magazine", global_position, 0.0, false)
				_empty_cooldown = 0.5
			return

	_reload_cycle += 1
	var my_cycle: int = _reload_cycle
	is_reloading = true
	can_shoot = false
	AudioManager.play("SG_reload", global_position, 0.0, false)
	reload_started.emit(weapon_data.reload_time)
	_load_shells(my_cycle)


func _load_shells(my_cycle: int) -> void:
	var ammo_item: ItemData = weapon_data.ammo_item if weapon_data else null
	while current_ammo < weapon_data.magazine_size and is_reloading:
		if my_cycle != _reload_cycle:
			return

		var has_reserve := false
		if ammo_supplier and ammo_supplier.has_method("_has_reserve_ammo"):
			has_reserve = ammo_supplier._has_reserve_ammo(ammo_item)
		if not has_reserve:
			break

		await get_tree().create_timer(weapon_data.reload_time).timeout
		if my_cycle != _reload_cycle:
			return
		if not is_reloading:
			return

		var got := 0
		if ammo_supplier and ammo_supplier.has_method("_take_ammo"):
			got = ammo_supplier._take_ammo(1, ammo_item)
		if got <= 0:
			break

		current_ammo += 1
		ammo_changed.emit(current_ammo, weapon_data.magazine_size)

		if current_ammo < weapon_data.magazine_size and is_reloading:
			reload_started.emit(weapon_data.reload_time)

	if my_cycle == _reload_cycle:
		stop_reload()


func stop_reload() -> void:
	is_reloading = false
	can_shoot = true
	reload_finished.emit()
