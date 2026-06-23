# AutoSprite.gd — 自动从精灵表切帧（@tool 支持编辑器预览）
@tool
extends AnimatedSprite2D

var _sheet: Texture2D
@export var sprite_sheet: Texture2D:
	get: return _sheet
	set(v): _sheet = v; _refresh_frames()

var _rows: int = 4
@export var rows: int = 4:
	get: return _rows
	set(v): _rows = v; _refresh_frames()

var _cols: int = 4
@export var cols: int = 4:
	get: return _cols
	set(v): _cols = v; _refresh_frames()

var _frame_dur: float = 2.0
@export var frame_duration: float = 2.0:
	get: return _frame_dur
	set(v):
		_frame_dur = v
		_apply_frame_duration()

@export var auto_frames: bool = true

var _direction_names: Array[String] = ["down", "up", "right", "left"]


func _ready() -> void:
	if Engine.is_editor_hint():
		call_deferred("_refresh_frames")
	else:
		_refresh_frames()


func _refresh_frames() -> void:
	if not _sheet:
		return
	var frames := SpriteFrames.new()
	var tw: float = _sheet.get_width() / float(_cols)
	var th: float = _sheet.get_height() / float(_rows)
	for row in range(_rows):
		var dir_name: String = _direction_names[row] if row < _direction_names.size() else "dir_" + str(row)
		frames.add_animation(dir_name)
		frames.set_animation_loop(dir_name, true)
		frames.set_animation_speed(dir_name, 4.0)
		for col in range(_cols):
			var atlas := AtlasTexture.new()
			atlas.atlas = _sheet
			atlas.region = Rect2(col * tw, row * th, tw, th)
			frames.add_frame(dir_name, atlas, _frame_dur)
	self.sprite_frames = frames
	play("down")


func _apply_frame_duration() -> void:
	_refresh_frames()
