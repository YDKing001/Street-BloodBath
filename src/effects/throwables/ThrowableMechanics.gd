# ============================================================
# ThrowableMechanics.gd — 四种投掷物玩法机制（纯逻辑，无粒子特效）
#
# 职责：
#   - 手雷：圆形范围伤害（距离衰减）+ 击退 + 相机偏移
#   - 烟雾弹：区域内玩家半透明 + 敌人视野降低
#   - 闪光弹：区域内敌人致盲10秒（调用 EnemyBase.stun()）
#   - 燃烧瓶：圆形区域持续灼烧伤害
#
# 调用方式：
#   每个特效场景（ExplosionFX/SmokeFX/FlashFX/FireFX）的 _ready() 末尾
#   实例化本脚本并调用 setup()
#
# 不负责：粒子视觉效果、音效（由各 FX 场景自行管理）
# ============================================================
extends Node

@export var frag_base_damage: float = 200.0

func setup(type: String, pos: Vector2, radius: float, scene_ref: Node2D):
	print("[Mechanics] 启动, type=", type, " pos=", pos, " radius=", radius)

	match type:
		"frag":
			_frag(pos, radius, scene_ref)
		"smoke":
			_smoke(pos, scene_ref)
		"flash":
			_flash(pos, radius, scene_ref)
		"molotov":
			pass  # FireFX 自己管灼烧逻辑

# ========== 手雷 ==========
func _frag(pos: Vector2, radius: float, scene_ref: Node2D):
	print("[Frag] 爆炸位置: ", pos, " 半径: ", radius)

	# 遍历玩家
	var player = scene_ref.get_tree().get_first_node_in_group("player")
	if player and pos.distance_to(player.global_position) <= radius:
		_apply_frag_hit(player, pos, radius, scene_ref)

	# 遍历敌人
	for enemy in scene_ref.get_tree().get_nodes_in_group("enemies"):
		if pos.distance_to(enemy.global_position) <= radius:
			_apply_frag_hit(enemy, pos, radius, scene_ref)

	# 遍历车辆
	for car in scene_ref.get_tree().get_nodes_in_group("cars"):
		if pos.distance_to(car.global_position) <= radius:
			_apply_frag_hit(car, pos, radius, scene_ref)

	# 地面爆炸焦痕
	var scorch := Sprite2D.new()
	scorch.texture = preload("res://assets/sprites/Special_effects/explosion_scorch.png")
	scorch.global_position = pos
	scorch.scale = Vector2.ONE * randf_range(0.10, 0.25)
	scorch.modulate.a = randf_range(0.5, 0.7)
	scorch.z_index = -1
	scene_ref.get_tree().current_scene.add_child(scorch)

func _apply_frag_hit(target: Node2D, pos: Vector2, radius: float, scene_ref: Node2D):
	if not target.has_method("take_damage"):
		return
	var dist = pos.distance_to(target.global_position)
	var t = clamp(1.0 - dist / radius, 0.0, 1.0)

	var dmg = int(frag_base_damage * t)
	if dmg > 0:
		if target.is_in_group("enemies"):
			target.set("_hit_by_player", true)
		target.take_damage(dmg, pos)
		print("[Frag] 伤害: ", target.name, " dmg=", dmg)

	# 车辆不击退
	if not target.is_in_group("cars"):
		var knock = 100.0 * t
		if knock > 0:
			var dir = (target.global_position - pos).normalized()
			target.global_position += dir * knock
			print("[Frag] 击退: ", target.name, " dist=", knock)

	if target.is_in_group("player"):
		_camera_kick(150.0 * t, scene_ref)

func _camera_kick(amount: float, scene_ref: Node2D):
	var player = scene_ref.get_tree().get_first_node_in_group("player")
	if not player:
		return
	var cam = player.find_child("Camera2D", true, false)
	if not cam:
		print("[Camera] 未找到玩家相机")
		return
	var dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var original = cam.offset
	cam.offset = original + dir * amount
	print("[Camera] 相机偏移: ", amount)
	var tw = cam.create_tween()
	tw.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tw.tween_property(cam, "offset", original, 0.8)

# ========== 烟雾弹 ==========
func _smoke(pos: Vector2, scene_ref: Node2D):
	var area := Area2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(200, 200)
	var shape := CollisionShape2D.new()
	shape.shape = rect
	area.add_child(shape)
	area.collision_layer = 0
	area.collision_mask = 2 | 4
	area.global_position = pos
	scene_ref.get_tree().current_scene.add_child(area)
	print("[Smoke] 烟雾区域创建, pos=", pos)

	# 玩家进入/离开烟雾
	area.body_entered.connect(func(b):
		if b.is_in_group("player"):
			var count = b.get_meta("smoke_count", 0) + 1
			b.set_meta("smoke_count", count)
			b.modulate.a = 0.3
			if not b.has_meta("smoke_outline"):
				var outline = Node2D.new()
				outline.name = "SmokeOutline"
				outline.z_index = 999
				outline.draw.connect(_make_outline_drawer(outline))
				outline.queue_redraw()
				b.add_child(outline)
				b.set_meta("smoke_outline", outline)
			b.get_meta("smoke_outline").visible = true
			print("[Smoke] 玩家进入烟雾, count=", count)
	)
	area.body_exited.connect(func(b):
		if b.is_in_group("player"):
			var count = max(0, b.get_meta("smoke_count", 1) - 1)
			b.set_meta("smoke_count", count)
			if count <= 0:
				b.modulate.a = 1.0
				b.set_meta("smoke_count", 0)
				if b.has_meta("smoke_outline"):
					b.get_meta("smoke_outline").visible = false
			print("[Smoke] 玩家离开烟雾, count=", count)
	)

	# 敌人视野降低
	area.body_entered.connect(func(b):
		if b.is_in_group("enemies") and b.has_method("set_detect_range"):
			b.set_detect_range(100.0)
			print("[Smoke] 敌人进入烟雾: ", b.name)
	)
	area.body_exited.connect(func(b):
		if b.is_in_group("enemies") and b.has_method("reset_detect_range"):
			b.reset_detect_range()
			print("[Smoke] 敌人离开烟雾: ", b.name)
	)

	# 初始检测：只在烟雾范围内的敌人（玩家由 body_entered 处理，避免双计数）
	for enemy in scene_ref.get_tree().get_nodes_in_group("enemies"):
		if pos.distance_to(enemy.global_position) <= 200.0:
			if enemy.has_method("set_detect_range"):
				enemy.set_detect_range(100.0)
				print("[Smoke] 敌人初始在烟雾中: ", enemy.name)

	await scene_ref.get_tree().create_timer(16.0).timeout
	area.queue_free()

func _make_outline_drawer(outline: Node2D) -> Callable:
	return func():
		outline.draw_rect(Rect2(-4, -20, 8, 8), Color.RED, false, 1.5)
		outline.draw_rect(Rect2(-5, -12, 10, 14), Color.RED, false, 1.5)
		outline.draw_rect(Rect2(-10, -10, 5, 12), Color.RED, false, 1.5)
		outline.draw_rect(Rect2(5, -10, 5, 12), Color.RED, false, 1.5)
		outline.draw_rect(Rect2(-5, 2, 4, 10), Color.RED, false, 1.5)
		outline.draw_rect(Rect2(1, 2, 4, 10), Color.RED, false, 1.5)

# ========== 闪光弹 ==========
func _flash(pos: Vector2, radius: float, scene_ref: Node2D):
	var enemies = scene_ref.get_tree().get_nodes_in_group("enemies")
	print("[Flash] 范围内敌人数: ", enemies.size())

	# 直接遍历敌人组 + 距离判断，不依赖 intersect_shape
	for enemy in enemies:
		var dist = pos.distance_to(enemy.global_position)
		if dist <= radius:
			if enemy.has_method("stun"):
				enemy.stun(3.0)
				print("[Flash] 致盲: ", enemy.name, " dist=", dist)
			else:
				print("[Flash] 敌人无 stun 方法: ", enemy.name)
		else:
			print("[Flash] 距离太远: ", enemy.name, " dist=", dist)

	# Area2D 捕获后续走进来的敌人
	var area := Area2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	var shape := CollisionShape2D.new()
	shape.shape = circle
	area.add_child(shape)
	area.collision_layer = 0
	area.collision_mask = 4
	area.global_position = pos
	scene_ref.get_tree().current_scene.add_child(area)

	area.body_entered.connect(func(b):
		if b.has_method("stun"):
			b.stun(3.0)
			print("[Flash] 致盲(走进): ", b.name)
	)

	await scene_ref.get_tree().create_timer(1.2).timeout
	area.queue_free()

# ========== 燃烧瓶 ==========
func _molotov(pos: Vector2, radius: float, scene_ref: Node2D):
	var area := Area2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	var shape := CollisionShape2D.new()
	shape.shape = circle
	area.add_child(shape)
	area.collision_layer = 0
	area.collision_mask = 2 | 4
	area.global_position = pos
	scene_ref.get_tree().current_scene.add_child(area)

	var burn_targets: Array = []
	area.body_entered.connect(func(b):
		if b.has_method("take_damage"):
			burn_targets.append(b)
			print("[Fire] 目标进入火焰区: ", b.name)
	)
	area.body_exited.connect(func(b):
		burn_targets.erase(b)
	)

	# 5秒灼烧
	for i in range(16):
		await scene_ref.get_tree().create_timer(0.3).timeout
		for target in burn_targets:
			if is_instance_valid(target) and target.has_method("take_damage"):
				if target.is_in_group("enemies"):
					target.set("_hit_by_player", true)
				target.take_damage(15, pos)
		print("[Fire] 灼烧伤害, 目标数=", burn_targets.size())

	area.queue_free()
