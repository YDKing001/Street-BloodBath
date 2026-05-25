# src/weapons/GunFX.gd — 枪线特效
extends Node2D

const TRACER_WIDTH: float = 2.0
const TRACER_COLOR: Color = Color(1.0, 0.84, 0.0, 0.9)
const MAX_DIST: float = 600.0
const DURATION: float = 0.06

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
