# SmokeFX.gd — 分层膨胀烟雾（Sprite2D + Tween）
extends Node2D

func _ready() -> void:
	var snd := AudioStreamPlayer2D.new()
	var mech = load("res://src/effects/throwables/ThrowableMechanics.gd").new()
	mech.setup("smoke", global_position, 0.0, self)
	add_child(mech)
	snd.stream = load("res://assets/sound_effect/smoke.mp3")
	snd.global_position = global_position
	snd.volume_db = 3.0
	get_tree().current_scene.add_child(snd)
	snd.play()
	snd.finished.connect(snd.queue_free)

	var tex := load("res://assets/sprites/Special_effects/whiteSmokePuff.png")
	var puffs: Array = []

	# 每0.6秒释放一波，每波8个烟雾精灵，共13波
	for wave in range(13):
		for n in range(8):
			var puff := Sprite2D.new()
			puff.texture = tex
			puff.global_position = global_position + Vector2(randf_range(-100, 100), randf_range(-100, 100))
			puff.z_index = 200
			puff.scale = Vector2(0.2, 0.2)
			puff.modulate = Color(1, 1, 1, 0.4)
			get_tree().current_scene.add_child(puff)
			puffs.append(puff)

			# 在粒子生命周期内从0.2膨胀到5.0
			var tw := puff.create_tween()
			tw.tween_property(puff, "scale", Vector2(1.0, 1.0), 8.0)

		await get_tree().create_timer(0.6).timeout

	# 等所有粒子膨胀完成（最后一波需要完整的8秒）
	await get_tree().create_timer(8.0).timeout

	# 渐隐：所有烟雾粒子 2 秒内淡出
	for puff: Sprite2D in puffs:
		if is_instance_valid(puff):
			var tw_fade := puff.create_tween()
			tw_fade.tween_property(puff, "modulate:a", 0.0, 2.0)
			tw_fade.tween_callback(puff.queue_free)

	# 自身渐隐后移除
	var tw_self := create_tween()
	tw_self.tween_property(self, "modulate:a", 0.0, 2.0)
	tw_self.tween_callback(queue_free)
