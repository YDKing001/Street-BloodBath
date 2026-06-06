# src/weapons/WorldWeapon.gd
extends Area2D

@export var weapon_resource: WeaponBase
@export var bob_height: float = 4.0
@export var bob_speed: float = 2.0
@export var sprite_scale: float = 0.3

var saved_ammo: int = -1
var _near: bool = false
var _player: Node2D = null
var _base_y: float
var _t: float


func _ready() -> void:
	add_to_group("world_weapons")
	set_process_input(true)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)
	z_index = 10
	if weapon_resource and weapon_resource.world_texture:
		$Sprite2D.texture = weapon_resource.world_texture
		$Sprite2D.scale = Vector2(sprite_scale, sprite_scale)
	if weapon_resource:
		$Label.text = weapon_resource.weapon_name
	_base_y = position.y
	_t = randf() * TAU


func _process(delta: float) -> void:
	_t += delta * bob_speed
	position.y = _base_y + sin(_t) * bob_height


func _on_enter(body: Node2D) -> void:
	if body.is_in_group("player"):
		_near = true
		_player = body


func _on_exit(body: Node2D) -> void:
	if body.is_in_group("player"):
		_near = false
		_player = null


func _input(event: InputEvent) -> void:
	if _near and event.is_action_pressed("interact") and _player:
		_player.pickup_weapon(weapon_resource, saved_ammo)
		queue_free()
