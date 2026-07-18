# EnemySpawner.gd — 敌人生成器（定时生成，数量上限+总生成数限制）
extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_interval: float = 6.0
@export var max_alive: int = 5
@export var spawn_rect: Rect2 = Rect2(-250, -200, 500, 400)
@export var spawn_limit: int = 0  # 总生成上限，0=不限
@export var enabled: bool = false

var _timer: float = 0.0
var _spawned: int = 0

func _ready() -> void:
	add_to_group("enemy_spawners")

func _process(delta: float) -> void:
	if not enabled: return
	if spawn_limit > 0 and _spawned >= spawn_limit:
		queue_free()
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = spawn_interval
		_try_spawn()

func _try_spawn() -> void:
	if spawn_limit > 0 and _spawned >= spawn_limit:
		queue_free()
		return
	var count := 0
	for child in get_children():
		if child.is_in_group("enemies") and is_instance_valid(child) and not child.is_queued_for_deletion():
			count += 1
	if count >= max_alive:
		return
	var pos := Vector2(
		randf_range(spawn_rect.position.x, spawn_rect.end.x),
		randf_range(spawn_rect.position.y, spawn_rect.end.y)
	)
	var enemy := enemy_scene.instantiate()
	enemy.global_position = global_position + pos
	enemy.start_hostile = true
	get_tree().current_scene.add_child(enemy)
	_spawned += 1
	BankRaidController.notify_spawned(enemy.get("faction"))
