# src/player/Player.gd
extends CharacterBody2D

var faction: String = "faction_player"

@export var move_speed: float = 200.0
@export var sprint_multiplier: float = 2.0
@export var max_health: int = 5
@export var invincible_time: float = 0.5
@export var muzzle_distance: float = 28.0

var health: int = max_health
var is_invincible: bool = false
var money: int = 0
var is_dead: bool = false
var _walking: bool = false
var _foot_timer: float = 0
var _aim_dir: Vector2 = Vector2(1, 0)
const FOOTSTEP_INTERVAL: float = 0.35

var weapon: Node2D

@onready var anim: AnimationController = $AnimationController
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var hurt_timer: Timer = $HurtTimer

signal health_changed(current: int, max_hp: int)
signal player_died()
signal money_changed(current: int)

func _ready() -> void:
	add_to_group("player")
	add_to_group(faction)

	var PistolClass = load("res://src/weapons/Pistol.gd")
	weapon = PistolClass.new()
	var pistol_data: WeaponBase = load("res://resources/weapon_pistol.tres")
	weapon.weapon_data = pistol_data
	add_child(weapon)
	weapon.position = Vector2.ZERO

	weapon.ammo_changed.connect(_on_ammo_changed)
	weapon.reload_started.connect(_on_reload_started)
	weapon.reload_finished.connect(_on_reload_finished)

	if GameState:
		GameState.apply_to_player(self)

	health_changed.emit(health, max_health)
	weapon.ammo_changed.emit(weapon.current_ammo, weapon.weapon_data.magazine_size)
	money_changed.emit(money)
	_setup_camera_limits()

func _setup_camera_limits() -> void:
	var bg = get_tree().current_scene.get_node_or_null("Bg") as Sprite2D
	if not bg or not bg.texture:
		return
	var half: Vector2 = bg.texture.get_size() / 2.0
	var cam: Camera2D = $Camera2D
	cam.limit_left = bg.global_position.x - half.x
	cam.limit_right = bg.global_position.x + half.x
	cam.limit_top = bg.global_position.y - half.y
	cam.limit_bottom = bg.global_position.y + half.y

func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed: float = move_speed
	if Input.is_action_pressed("sprint"):
		speed *= sprint_multiplier
	velocity = input_dir.normalized() * speed
	move_and_slide()

	if input_dir.length() > 0.1:
		if not _walking:
			_walking = true
			_foot_timer = 0
		_foot_timer -= _delta
		if _foot_timer <= 0:
			_foot_timer = FOOTSTEP_INTERVAL
			AudioManager.play("footstep", global_position)
	else:
		if _walking:
			_walking = false
			AudioManager.stop("footstep")

	_aim_dir = (get_global_mouse_position() - global_position).normalized()
	var aim_dir = _aim_dir
	muzzle_marker.position = aim_dir * muzzle_distance

	anim.update_facing(input_dir, aim_dir)

	if Input.is_action_pressed("shoot"):
		anim.play_shoot(aim_dir)
		weapon.shoot(faction, muzzle_marker.global_position, aim_dir)
	elif input_dir.length() > 0.1:
		anim.play_walk(input_dir)
	else:
		anim.play_idle()

	if Input.is_action_just_pressed("reload"):
		weapon.reload()

func take_damage(amount: int) -> void:
	if is_invincible or is_dead:
		return
	health -= amount
	is_invincible = true
	hurt_timer.start(invincible_time)

	anim.play_hit()

	health_changed.emit(health, max_health)
	if GameState:
		GameState.save_player(self)
	if health <= 0:
		die()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	collision_layer = 0
	collision_mask = 0
	$HurtBox.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	player_died.emit()
	anim.play_dead()
	call_deferred("_player_cleanup")

func _player_cleanup() -> void:
	set_physics_process(false)
	await get_tree().create_timer(1.5).timeout
	var death_screen: CanvasLayer = get_tree().get_first_node_in_group("death_screen")
	if death_screen:
		death_screen.show_death()

func _on_hurt_timer_timeout() -> void:
	is_invincible = false

func heal(amount: int) -> void:
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)
	if GameState:
		GameState.save_player(self)

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)
	if GameState:
		GameState.save_player(self)

func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		if GameState:
			GameState.save_player(self)
		return true
	return false

func _on_ammo_changed(_current: int, _max_ammo: int) -> void:
	pass

func _on_reload_started(_reload_time: float) -> void:
	anim.play_reload(_aim_dir)

func _on_reload_finished() -> void:
	pass
