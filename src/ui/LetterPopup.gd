# LetterPopup.gd — 信/信封大图特写（CanvasLayer，屏幕中央）
extends CanvasLayer

signal popup_closed()

var _texture: Texture2D


func show_image(tex_path: String) -> void:
	_texture = load(tex_path) as Texture2D
	if not _texture: return

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var tex := TextureRect.new()
	tex.texture = _texture
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tex)

	show()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		queue_free()
		popup_closed.emit()
