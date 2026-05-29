# src/level/Headlight.gd — 车头灯，晚上自动亮
extends Sprite2D


func _ready() -> void:
	visible = false
	centered = true
	z_index = 50
	if texture == null:
		texture = load("res://assets/sprites/lightCar_UI.png")
	if modulate.a > 0.99:
		modulate = Color(1, 0.95, 0.7, 0.4)
	_update(TimeManager.game_minute)
	if not TimeManager.time_changed.is_connected(_on_time_changed):
		TimeManager.time_changed.connect(_on_time_changed)


func _on_time_changed(_day: int, _tod: int, minute: int) -> void:
	_update(minute)


func _update(minute: int) -> void:
	visible = (minute >= 1080 or minute < 360)


func _make_beam_tex() -> ImageTexture:
	var w: int = 256
	var h: int = 64
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	for y in range(h):
		for x in range(w):
			var center_dist: float = abs(y - h / 2.0) / (h / 2.0)
			var edge_fade: float = 1.0 - center_dist
			edge_fade = clamp(edge_fade * 1.5, 0.0, 1.0)

			var length_fade: float = 1.0 - float(x) / float(w)
			length_fade = length_fade * length_fade

			var alpha: float = edge_fade * length_fade * 0.5
			img.set_pixel(x, y, Color(1, 0.95, 0.7, alpha))

	var tex := ImageTexture.create_from_image(img)
	return tex
