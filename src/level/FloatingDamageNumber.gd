# FloatingDamageNumber.gd — 浮动伤害数字
extends Label

func _ready() -> void:
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	size = Vector2(80, 30)

func set_damage(amount: int, is_crit: bool = false) -> void:
	text = str(amount)
	if is_crit:
		add_theme_color_override("font_color", Color(1, 0.35, 0.1, 1))
		add_theme_font_size_override("font_size", 28)
	else:
		add_theme_color_override("font_color", Color.WHITE)
		add_theme_font_size_override("font_size", 18)

	position += Vector2(randf_range(-15, 15), 0)

	var speed_scale = randf_range(0.9, 1.4)
	var tween = create_tween()
	tween.set_parallel()
	tween.set_speed_scale(speed_scale)
	tween.tween_property(self, "position:y", position.y - 60, 0.6)
	tween.tween_property(self, "modulate:a", 0.0, 0.6)
	if is_crit:
		tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.6).from(Vector2(1.5, 1.5))
	await tween.finished
	queue_free()
