# src/weapons/GunFX.gd — 枪线 + 枪口闪光
extends Node2D

const TRACER_WIDTH: float = 2.0
const TRACER_COLOR: Color = Color(1.0, 0.84, 0.0, 0.9)
const MAX_DIST: float = 600.0
const DURATION: float = 0.06
const FLASH_SIZE: float = 24.0
const FLASH_COLOR: Color = Color(1.0, 0.9, 0.3, 0.8)
const FLASH_DURATION: float = 0.05

func show_tracer(muzzle_pos: Vector2, dir: Vector2) -> void:
	var line := Line2D.new()
	line.width = TRACER_WIDTH
	line.default_color = TRACER_COLOR
	line.antialiased = false
	line.z_index = 100

	var end := muzzle_pos + dir * MAX_DIST
	line.add_point(muzzle_pos)
	line.add_point(end)

	get_tree().current_scene.add_child(line)

	await get_tree().create_timer(DURATION).timeout
	if is_instance_valid(line):
		line.queue_free()

func show_muzzle_flash(muzzle_pos: Vector2, _dir: Vector2 = Vector2.ZERO) -> void:
	var flash := Sprite2D.new()
	flash.position = muzzle_pos
	flash.z_index = 100
	flash.centered = true
	flash.scale = Vector2(FLASH_SIZE / 16.0, FLASH_SIZE / 16.0)
	flash.modulate = FLASH_COLOR

	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	flash.texture = ImageTexture.create_from_image(img)

	get_tree().current_scene.add_child(flash)

	var tween := flash.create_tween()
	tween.set_parallel()
	tween.tween_property(flash, "scale", Vector2.ZERO, FLASH_DURATION)
	tween.tween_property(flash, "modulate:a", 0.0, FLASH_DURATION)
	tween.tween_callback(flash.queue_free)
