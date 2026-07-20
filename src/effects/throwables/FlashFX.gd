# FlashFX.gd — 闪光弹特效（区域闪白+敌人停射+玩家全屏闪白）
extends Node2D

@export var explosion_radius: float = 200.0

func _ready() -> void:
	var mech = load("res://src/effects/throwables/ThrowableMechanics.gd").new()
	mech.setup("flash", global_position, 200.0, self)
	add_child(mech)
	#print("[FlashFX] _ready STARTED at ", global_position)
	_play_sound()
	_area_flash()
	_check_player()
	await get_tree().create_timer(3.0).timeout
	queue_free()


func _play_sound() -> void:
	var snd := AudioStreamPlayer2D.new()
	snd.stream = load("res://assets/sound_effect/flash.mp3")
	snd.global_position = global_position
	snd.volume_db = 6.0
	get_tree().current_scene.add_child(snd)
	snd.play()
	snd.finished.connect(snd.queue_free)


func _area_flash() -> void:
	var size := int(explosion_radius * 2)
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in size:
		for x in size:
			var dx := float(x) - explosion_radius
			var dy := float(y) - explosion_radius
			if sqrt(dx * dx + dy * dy) <= explosion_radius:
				img.set_pixel(x, y, Color(1, 1, 1, 1))
	var tex := ImageTexture.create_from_image(img)

	var flash := Sprite2D.new()
	flash.texture = tex
	flash.modulate = Color(1, 1, 1, 1)
	flash.global_position = global_position
	flash.z_index = 200
	flash.centered = true
	get_tree().current_scene.add_child(flash)
	var tw := flash.create_tween()
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(flash, "modulate:a", 0.0, 1.2)
	tw.tween_callback(flash.queue_free)


func _check_player() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not player:
		return
	var dist := global_position.distance_to(player.global_position)
	if dist <= explosion_radius:
		var canvas := CanvasLayer.new()
		canvas.layer = 200
		var flash := ColorRect.new()
		flash.color = Color(1, 1, 1, 1)
		flash.size = DisplayServer.window_get_size()
		flash.position = Vector2.ZERO
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(flash)
		get_tree().root.add_child(canvas)
		var tw := flash.create_tween()
		tw.tween_property(flash, "modulate:a", 0.0, 1.2)
		tw.tween_callback(func():
			flash.queue_free()
			canvas.queue_free()
		)
