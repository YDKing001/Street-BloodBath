# src/weapons/Pistol.gd
extends Node2D

@export var weapon_data: WeaponBase

# 枪口火焰参数（Inspector 可调）
@export var flash_amount: int = 10
@export var flash_lifetime: float = 0.12
@export var flash_scale_min: float = 0.2
@export var flash_scale_max: float = 0.6
@export var flash_spread: float = 60.0
@export var flash_speed_min: float = 40.0
@export var flash_speed_max: float = 120.0
@export var flash_color: Color = Color(1, 0.85, 0.1, 1)
@export var flash_modulate: Color = Color(1, 0.9, 0.3, 0.9)
@export var light_energy: float = 0.2
@export var light_scale: float = 2.0

var current_ammo: int = 0
var can_shoot: bool = true
var is_reloading: bool = false
var ammo_supplier: Node2D
var muzzle: Marker2D
var _muzzle_flash: GPUParticles2D
var _muzzle_light: PointLight2D
var _empty_cooldown: float = 0.0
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

	# 枪口火焰粒子（贴图）
	_muzzle_flash = GPUParticles2D.new()
	_muzzle_flash.name = "MuzzleFlash"
	_muzzle_flash.amount = flash_amount
	_muzzle_flash.lifetime = flash_lifetime
	_muzzle_flash.one_shot = true
	_muzzle_flash.explosiveness = 1.0
	_muzzle_flash.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_muzzle_flash.emitting = false
	_muzzle_flash.modulate = flash_modulate

	var tex: Texture2D
	if weapon_data.anim_prefix == "AK":
		tex = load("res://assets/sprites/rifleFlash.png")
	else:
		tex = load("res://assets/sprites/pistolFlash.png")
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

	# 枪口火光（照亮周围）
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


func update_muzzle(dir: Vector2) -> void:
	if muzzle:
		muzzle.position = dir * 28.0
		muzzle.rotation = dir.angle()


func get_muzzle_pos() -> Vector2:
	if muzzle:
		return muzzle.global_position
	return global_position


func shoot(faction: String, _muzzle_pos: Vector2, dir: Vector2) -> void:
	if not can_shoot or is_reloading:
		return
	if current_ammo <= 0:
		_start_reload()
		return

	var mpos := get_muzzle_pos()

	_muzzle_flash.restart()
	_muzzle_light.enabled = true
	_muzzle_light.energy = light_energy
	var tw := create_tween()
	tw.tween_property(_muzzle_light, "energy", 0.0, 0.1)
	tw.tween_callback(func(): _muzzle_light.enabled = false)

	var bullet: Area2D = preload("res://src/bullets/Bullet.tscn").instantiate()
	bullet.position = mpos
	bullet.direction = dir
	bullet.damage = weapon_data.damage
	bullet.shooter_faction = faction
	bullet.shooter = get_parent()
	bullet.knockback = weapon_data.bullet_knockback
	if weapon_data.bullet_texture:
		bullet.get_node("Sprite2D").texture = weapon_data.bullet_texture
	bullet.get_node("Sprite2D").rotation = dir.angle()

	if weapon_data.bullet_spread > 0:
		var spread_rad: float = deg_to_rad(weapon_data.bullet_spread)
		bullet.direction = dir.rotated(randf_range(-spread_rad, spread_rad))

	get_tree().current_scene.add_child(bullet)
	_eject_shell(mpos, dir)
	var fire_sfx: String = "pistol"
	if weapon_data.anim_prefix != "" and weapon_data.anim_prefix != "PS":
		fire_sfx = weapon_data.anim_prefix + "_fire"
	AudioManager.play(fire_sfx, mpos, 0.0, false)
	shot_fired.emit(mpos, dir)
	_broadcast_gunshot(mpos)

	current_ammo -= 1
	ammo_changed.emit(current_ammo, weapon_data.magazine_size)
	can_shoot = false
	await get_tree().create_timer(weapon_data.fire_rate).timeout
	can_shoot = true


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


func reload() -> void:
	_start_reload()


func stop_reload() -> void:
	if not is_reloading:
		return
	_reload_cycle += 1
	is_reloading = false
	can_shoot = current_ammo > 0
	reload_finished.emit()


func _start_reload() -> void:
	if is_reloading or current_ammo == weapon_data.magazine_size:
		return
	var ammo_item: ItemData = weapon_data.ammo_item if weapon_data else null
	# 无后备弹药：播放空仓音效（有冷却），不锁死 can_shoot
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
	var reload_sfx: String = "reload"
	if weapon_data.anim_prefix != "" and weapon_data.anim_prefix != "PS":
		reload_sfx = weapon_data.anim_prefix + "_reload"
	AudioManager.play(reload_sfx, global_position, 0.0, false)
	reload_started.emit(weapon_data.reload_time)
	await get_tree().create_timer(weapon_data.reload_time).timeout
	if my_cycle != _reload_cycle:
		return
	var capacity = weapon_data.magazine_size
	var needed = capacity - current_ammo
	var got = 0
	if ammo_supplier and ammo_supplier.has_method("_take_ammo"):
		got = ammo_supplier._take_ammo(needed, ammo_item)
	current_ammo += got
	is_reloading = false
	can_shoot = current_ammo > 0
	ammo_changed.emit(current_ammo, capacity)
	reload_finished.emit()
