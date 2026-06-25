# ============================================================
# CivilianManager.gd — 人行道路人生成/回收管理器
#
# 职责：
#   - 按时间间隔在屏幕两侧人行道生成路人，超出视野自动回收
#   - 支持多种路人贴图随机切换
#   - 听到枪声暂停生成 60 秒
#
# Inspector 可调参数：
#   sidewalk_y_min/max  — 人行道 Y 坐标范围（路人生成高度）
#   min_interval         — 最短生成间隔（秒），改小=人多
#   max_interval         — 最长生成间隔（秒），改大=人少
#   walk_speed           — 路人走路速度（像素/秒）
#   flee_speed           — 听到枪声逃跑速度（像素/秒）
#   enabled              — 是否启用人行道行人生成
# ============================================================
extends Node2D

@export var sidewalk_y_min: float = 720.0
@export var sidewalk_y_max: float = 820.0
@export var min_interval: float = 10.0
@export var max_interval: float = 20.0
@export var walk_speed: float = 100.0
@export var flee_speed: float = 130.0
@export var enabled: bool = true

var _spawn_sheets: Array[Dictionary] = []
var _timer: float = 0.0
var _gunshot_timer: float = 0.0
const GUNSHOT_LOCKOUT: float = 60.0
const BASE: String = "res://pixel sprite/actor/"


func _ready() -> void:
	_spawn_sheets = [
		{ "idle": BASE + "bank_woman/bank_woman_idle.png", "walk": BASE + "bank_woman/bank_woman_walk.png" },
		{ "idle": BASE + "young_woman/young_woman_idle.png", "walk": BASE + "young_woman/young_woman_walk.png" },
	]
	_timer = randf_range(0.5, max_interval)
	if not SoundManager.sound_heard.is_connected(_on_gunshot):
		SoundManager.sound_heard.connect(_on_gunshot)


func _on_gunshot(_origin: Vector2, _range: float) -> void:
	_gunshot_timer = GUNSHOT_LOCKOUT


func _process(delta: float) -> void:
	if not enabled: return
	if _gunshot_timer > 0.0:
		_gunshot_timer -= delta
		return
	_timer -= delta
	if _timer <= 0.0:
		_spawn()
		_timer = randf_range(min_interval, max_interval)


func _spawn() -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if not cam: return
	var cam_x: float = cam.global_position.x
	var half_w: float = get_viewport().get_visible_rect().size.x / 2.0

	var idx: int = randi() % _spawn_sheets.size()
	var def: Dictionary = _spawn_sheets[idx]
	var scene: PackedScene = load("res://src/npcs/CivilianWalkerTemplate.tscn") as PackedScene
	var npc: CharacterBody2D = scene.instantiate()

	npc.get_node("IdleSprite").set("sprite_sheet", load(def.idle))
	npc.get_node("WalkSprite").set("sprite_sheet", load(def.walk))

	var from_right: bool = randf() > 0.5
	var spawn_x: float = cam_x + (half_w + 200.0) * (1.0 if from_right else -1.0)
	var spawn_y: float = randf_range(sidewalk_y_min, sidewalk_y_max)
	npc.global_position = Vector2(spawn_x, spawn_y)

	npc.walk_speed = walk_speed + randf_range(-10, 10)
	npc.flee_speed = flee_speed
	npc.sidewalk_y_min = sidewalk_y_min
	npc.sidewalk_y_max = sidewalk_y_max
	npc.despawn_margin = 400.0
	npc.move_dir = -1 if from_right else 1

	get_tree().current_scene.add_child(npc)
