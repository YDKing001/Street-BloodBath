# FireFX.gd — 静态缩放火海
extends Node2D

func _ready() -> void:
	var snd := AudioStreamPlayer2D.new()
	snd.stream = load("res://assets/sound_effect/fireWindsSwoosh.mp3")
	snd.global_position = global_position
	snd.volume_db = 3.0
	get_tree().current_scene.add_child(snd)
	snd.play()
	snd.finished.connect(snd.queue_free)

	var light := PointLight2D.new()
	light.color = Color(1, 0.4, 0.1)
	light.energy = 5.0
	light.enabled = true
	light.global_position = global_position
	light.z_index = 200
	get_tree().current_scene.add_child(light)

	var tex := load("res://assets/sprites/Special_effects/brightRed-orangeFlame.png")
	var flames: Array = []

	# 圆形区域内随机分布火焰
	for i in range(30):
		var angle := randf_range(0, TAU)
		var r := randf_range(0, 100.0)
		var flame := Sprite2D.new()
		flame.texture = tex
		flame.global_position = global_position + Vector2(cos(angle) * r, sin(angle) * r)
		flame.z_index = 200
		flame.scale = Vector2(0.3, 0.3)
		flame.modulate = Color(1, 0.5, 0.1, 0.45)
		get_tree().current_scene.add_child(flame)
		flames.append(flame)

		var tw := flame.create_tween()
		tw.set_loops()
		tw.tween_property(flame, "scale", Vector2(0.35, 0.40), randf_range(0.15, 0.3))
		tw.tween_property(flame, "scale", Vector2(0.15, 0.20), randf_range(0.15, 0.3))

	AudioManager.play("breaking_glass", global_position, 1.0, false)

	var area := Area2D.new()
	var col := CollisionShape2D.new()
	col.shape = CircleShape2D.new()
	col.shape.radius = 100.0
	area.add_child(col)
	area.collision_layer = 0
	area.collision_mask = 4
	area.global_position = global_position
	get_tree().current_scene.add_child(area)

	var burn_targets: Array = []
	area.body_entered.connect(func(b: Node2D): burn_targets.append(b))
	area.body_exited.connect(func(b: Node2D): burn_targets.erase(b))

	for i in range(16):
		await get_tree().create_timer(0.3).timeout
		for target in burn_targets:
			if is_instance_valid(target) and target.has_method("take_damage"):
				target.take_damage(15, global_position)

	for flame: Sprite2D in flames:
		if is_instance_valid(flame):
			var tw := flame.create_tween()
			tw.tween_property(flame, "scale", Vector2.ZERO, 0.3)
			tw.tween_callback(flame.queue_free)

	await get_tree().create_timer(0.3).timeout
	light.queue_free()
	queue_free()
