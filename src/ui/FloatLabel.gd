# src/ui/FloatLabel.gd
extends Control

var _font: Font
var _text: String = ""
var _color: Color = Color.WHITE
var _pos: Vector2 = Vector2.ZERO
var _timer: float = 0.6
var _speed: float = 70.0


func setup(font: Font, text: String, color: Color, pos: Vector2) -> void:
	_font = font
	_text = text
	_color = color
	_pos = pos


func _process(delta: float) -> void:
	_timer -= delta
	_pos.y -= delta * _speed
	if _timer <= 0.0:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var alpha: float = _timer / 0.6
	var c := Color(_color, alpha)
	var s := Color(0, 0, 0, alpha)
	for ox in [-1, 1]:
		for oy in [-1, 1]:
			draw_string(_font, _pos + Vector2(ox, oy), _text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, s)
	draw_string(_font, _pos, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, c)
