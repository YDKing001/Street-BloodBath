# src/enemies/EnemyBase.gd
extends CharacterBody2D

@export var max_health: int = 3
@export var move_speed: float = 100.0
@export var detect_range: float = 400.0
@export var shoot_range: float = 400.0
@export var shoot_interval: float = 1.0
@export var damage: int = 1
@export var faction: String = "faction_gang"
@export var money_drop: int = 10
@export var muzzle_distance: float = 28.0

var health: int = max_health
var can_shoot: bool = true
var target: Node2D = null
var is_dying: bool = false
var _rolling: bool = false
var _invincible: bool = false
var _ammo: int = 7
var _reloading: bool = false

@onready var anim: AnimationController = $AnimationController
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var shoot_timer: Timer = $ShootTimer

var bullet_scene: PackedScene = preload("res://src/bullets/Bullet.tscn")
var shell_scene: PackedScene = preload("res://src/weapons/Shell.tscn")
var loot_scene: PackedScene = preload("res://src/level/LootDrop.tscn")
var blood_scene: PackedScene = preload("res://src/level/BloodDecal.tscn")

signal enemy_died()

func _ready() -> void:
	add_to_group(faction)
	shoot_timer.wait_time = shoot_interval

func _physics_process(_delta: float) -> void:
	if is_dying or _rolling or _reloading:
		return

	if target == null:
		_find_target()
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()
		return

	var dist: float = global_position.distance_to(target.global_position)
	var dir: Vector2 = (target.global_position - global_position).normalized()
	anim.update_facing(Vector2.ZERO, dir)
	muzzle_marker.position = dir * muzzle_distance

	if dist > shoot_range:
		velocity = dir * move_speed
	elif dist < shoot_range * 0.5:
		velocity = -dir * move_speed * 0.5
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	if dist <= shoot_range and can_shoot:
		anim.play_shoot(dir)
		_shoot()
	elif velocity.length() < 0.5:
		anim.play_idle()
	else:
		anim.play_walk(dir)

func _find_target() -> void:
	var nearest_dist: float = detect_range
	var nearest_target: Node2D = null

	for ef in ["faction_player", "faction_police", "faction_gang"]:
		if ef == faction:
			continue
		for enemy in get_tree().get_nodes_in_group(ef):
			if enemy == self:
				continue
			var d: float = global_position.distance_to(enemy.global_position)
			if d < nearest_dist:
				nearest_dist = d
				nearest_target = enemy
	target = nearest_target

func _shoot() -> void:
	can_shoot = false
	_ammo -= 1
	var bullet: Area2D = bullet_scene.instantiate()
	bullet.position = muzzle_marker.global_position
	if target:
		bullet.direction = (target.global_position - muzzle_marker.global_position).normalized()
	else:
		bullet.direction = Vector2(1, 0)
	bullet.damage = damage
	bullet.shooter_faction = faction
	get_tree().current_scene.add_child(bullet)
	_eject_shell()
	AudioManager.play("pistol", muzzle_marker.global_position, 0.0, false)

	if _ammo <= 0:
		_start_reload()
	else:
		shoot_timer.start()
		await shoot_timer.timeout
		can_shoot = true

func _eject_shell() -> void:
	var dir: Vector2 = (target.global_position - global_position).normalized() if target else Vector2(1, 0)
	var shell = shell_scene.instantiate()
	var eject_pos = muzzle_marker.global_position - dir * 12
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

func _start_reload() -> void:
	_reloading = true
	var dir = (target.global_position - global_position).normalized() if target else Vector2(1, 0)
	anim.play_reload(dir)
	await get_tree().create_timer(1.0).timeout
	_ammo = 7
	_reloading = false
	can_shoot = true

func take_damage(amount: int) -> void:
	if is_dying or _invincible:
		return
	health -= amount
	var dir = (target.global_position - global_position).normalized() if target else Vector2(1, 0)

	if randf() < 0.8 and anim.sprite.sprite_frames.has_animation("fangun_right"):
		_do_roll(dir)
	else:
		anim.play_hit()

	if health <= 0:
		die()

func _do_roll(dir: Vector2) -> void:
	_rolling = true
	_invincible = true
	anim.play_roll(dir)
	var elapsed: float = 0
	const ROLL_TIME: float = 0.45
	const ROLL_SPEED: float = 180.0
	while elapsed < ROLL_TIME:
		var step = dir * ROLL_SPEED * get_physics_process_delta_time()
		move_and_collide(step)
		elapsed += get_physics_process_delta_time()
		await get_tree().physics_frame
	_rolling = false
	_invincible = false

func die() -> void:
	is_dying = true
	collision_layer = 0
	collision_mask = 0
	$HurtBox.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	enemy_died.emit()
	anim.play_dead()
	call_deferred("_cleanup")

func _cleanup() -> void:
	set_physics_process(false)

	var blood: Sprite2D = blood_scene.instantiate()
	blood.global_position = global_position
	get_tree().current_scene.add_child(blood)

	var loot: Area2D = loot_scene.instantiate()
	loot.global_position = global_position
	loot.money_amount = money_drop
	get_tree().current_scene.add_child(loot)

	await get_tree().create_timer(2.0).timeout
	queue_free()
