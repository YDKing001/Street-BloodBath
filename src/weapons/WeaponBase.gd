# src/weapons/WeaponBase.gd
extends Resource
class_name WeaponBase

@export var weapon_name: String = "手枪"
@export var damage: int = 30
@export var fire_rate: float = 0.3
@export var magazine_size: int = 7
@export var reload_time: float = 1.0
@export var bullet_speed: float = 1500
@export var bullet_spread: float = 0.0
@export var bullets_per_shot: int = 1
@export var auto_fire: bool = false
@export var anim_prefix: String = ""
@export var is_two_handed: bool = false
@export var bullet_knockback: float = 5.0
@export var shake_intensity: float = 1.0
@export var shake_duration: float = 0.05
@export var ammo_item: ItemData
@export var bullet_texture: Texture2D
@export var script_path: String = ""
@export var world_texture: Texture2D
