# EnemySpawner.gd — 敌人生成器（定时生成，数量上限+总生成数限制）
extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_interval: float = 6.0
@export var max_alive: int = 5
@export var spawn_rect: Rect2 = Rect2(-250, -200, 500, 400)
@export var spawn_limit: int = 0  # 总生成上限，0=不限
@export var enabled: bool = false
@export var night_spawn: bool = false  # 夜晚0-6点自动生成

var _timer: float = 0.0
var _spawned: int = 0

func _ready() -> void:
	add_to_group("enemy_spawners")
	# 从脚本路径判断阵营（不能靠 _ready，因为没进树不执行）
	if not night_spawn and enemy_scene:
		var spath: String = enemy_scene.resource_path.to_lower()
		if "gang" in spath:
			night_spawn = true

func _process(delta: float) -> void:
	if TimeManager and not BankRaidController.raid_active:
		var mn := TimeManager.game_minute
		if mn >= 0 and mn < 360:
			# 夜晚：只开帮派生成器，其余强制关
			enabled = night_spawn
			if enabled and _timer <= 0.0:
				_timer = 2.0
		else:
			# 白天：关掉夜晚帮派生成器
			if night_spawn:
				enabled = false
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
