# src/effects/DropShadow.gd — 脚底接触阴影（程序化椭圆纹理）
extends Sprite2D

@export var shadow_width: int = 56
@export var shadow_height: int = 20
@export var shadow_alpha: float = 0.5
@export var y_offset: float = 30.0


func _ready() -> void:
	z_index = -1
	z_as_relative = true
	centered = true
	position = Vector2(0, y_offset)
	if texture == null:
		_generate_shadow()


func _generate_shadow() -> void:
	var img := Image.create(shadow_width, shadow_height, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var cx: float = shadow_width / 2.0
	var cy: float = shadow_height / 2.0
	var rx: float = cx - 1.0
	var ry: float = cy - 1.0

	for y in shadow_height:
		for x in shadow_width:
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			var d: float = dx * dx + dy * dy
			if d < 1.0:
				var a: float = (1.0 - d) * (1.0 - d) * shadow_alpha
				a = clampf(a, 0.0, shadow_alpha)
				img.set_pixel(x, y, Color(0, 0, 0, a))

	texture = ImageTexture.create_from_image(img)
