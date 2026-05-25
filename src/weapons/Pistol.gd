# src/weapons/Pistol.gd
extends Node2D

@export var weapon_data: WeaponBase

var current_ammo: int = 0
var can_shoot: bool = true
var is_reloading: bool = false
var ammo_supplier: Node2D
const SHELL_SCENE = preload("res://src/weapons/Shell.tscn")

signal ammo_changed(current: int, max_ammo: int)
signal reload_started(reload_time: float)
signal reload_finished()
signal shot_fired(muzzle_pos: Vector2, dir: Vector2)

func _ready() -> void:
	current_ammo = weapon_data.magazine_size

func shoot(faction: String, muzzle_pos: Vector2, dir: Vector2) -> void:
	if not can_shoot or is_reloading:
		return
	if current_ammo <= 0:
		_start_reload()
		return

	var bullet: Area2D = preload("res://src/bullets/Bullet.tscn").instantiate()
	bullet.position = muzzle_pos
	bullet.direction = dir
	bullet.damage = weapon_data.damage
	bullet.shooter_faction = faction

	if weapon_data.bullet_spread > 0:
		var spread_rad: float = deg_to_rad(weapon_data.bullet_spread)
		bullet.direction = dir.rotated(randf_range(-spread_rad, spread_rad))

	get_tree().current_scene.add_child(bullet)
	_eject_shell(muzzle_pos, dir)
	AudioManager.play("pistol", muzzle_pos, 0.0, false)
	shot_fired.emit(muzzle_pos, dir)
	_broadcast_gunshot(muzzle_pos)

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
	if is_reloading or current_ammo == weapon_data.magazine_size:
		return
	_start_reload()

func _start_reload() -> void:
	is_reloading = true
	can_shoot = false
	reload_started.emit(weapon_data.reload_time)
	await get_tree().create_timer(weapon_data.reload_time).timeout
	var capacity = weapon_data.magazine_size
	var needed = capacity - current_ammo
	var got = 0
	if ammo_supplier and ammo_supplier.has_method("_take_ammo"):
		got = ammo_supplier._take_ammo(needed)
	current_ammo += got
	is_reloading = false
	can_shoot = true
	ammo_changed.emit(current_ammo, capacity)
	reload_finished.emit()
