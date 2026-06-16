# src/ui/RareItemPopup.gd — 首次获得物品弹窗（艾尔登法环风格）
# 屏幕中央弹出，不暂停游戏，按E或自动关闭
# 品质色在编辑器中选中 RareItemPopup 节点即可手动调整
extends Control

signal popup_closed

# ---- 品质预设色（在编辑器 Inspector 面板直接调） ----
@export var color_common: Color = Color(0.35, 0.35, 0.35)
@export var color_rare: Color = Color(0.3, 0.5, 1.0)
@export var color_epic: Color = Color(0.6, 0.3, 1.0)
@export var color_legend: Color = Color(1.0, 0.85, 0.2)
@export var color_special: Color = Color(1.0, 0.2, 0.2)
@export var color_purple: Color = Color(0.5, 0.0, 0.5)
@export var anim_start_scale: float = 0.8

var _auto_close: float = 5.0
var _active: bool = false


func _ready() -> void:
	z_index = 200
	mouse_filter = MOUSE_FILTER_STOP
	print("[RareItemPopup] _ready")

	var target_scale := scale
	scale = target_scale * anim_start_scale
	modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", target_scale, 0.2)
	tw.tween_property(self, "modulate:a", 1.0, 0.2)

	# 运行时隐藏，编辑器里保持可见方便手动调整位置
	$HintBg.visible = false
	$Hint.visible = false

	$HintDelay.timeout.connect(_show_hint)


func setup(item_name: String, icon: Texture2D, rarity_or_quality = "common") -> void:
	var rarity_color: Color
	if typeof(rarity_or_quality) == TYPE_STRING:
		rarity_color = _get_quality_color(rarity_or_quality)
	else:
		rarity_color = rarity_or_quality
	print("[RareItemPopup] setup: ", item_name, " color=", rarity_color)

	$VBox/ItemName.text = item_name
	$VBox/ItemIcon.texture = icon

	var start_color := rarity_color.darkened(0.3)
	start_color.a = 0.92
	var end_color := Color(rarity_color.r, rarity_color.g, rarity_color.b, 0.0)

	var mat: ShaderMaterial = $Bg.material
	mat.set_shader_parameter("start_color", start_color)
	mat.set_shader_parameter("end_color", end_color)
	$Bg.show()

	# 1秒后才显示"按E继续"，防止误触跳过
	$HintDelay.start()

	_active = true
	_auto_close = 5.0


func _get_quality_color(quality: String) -> Color:
	match quality:
		"rare":    return color_rare
		"epic":    return color_epic
		"legend":  return color_legend
		"special": return color_special
		"purple":  return color_purple
		_:         return color_common


func _process(delta: float) -> void:
	if not _active:
		return
	_auto_close -= delta
	if _auto_close <= 0.0:
		_close()


func _input(event: InputEvent) -> void:
	if _active and $Hint.visible and event.is_action_pressed("interact"):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	print("[RareItemPopup] _close")
	_active = false
	popup_closed.emit()

	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.15)
	tw.tween_callback(queue_free)


func _show_hint() -> void:
	$HintBg.visible = true
	$Hint.visible = true
