# src/ui/PickupUI.gd — 艾尔登法环风格拾取提示
extends CanvasLayer

var _dismiss_timer: float = 2.0
var _active: bool = false

@onready var label: Label = $Panel/Label
@onready var icon: TextureRect = $Panel/Icon


func _ready() -> void:
	layer = 300
	hide()


func show_items(items: Array[Dictionary]) -> void:
	var text: String = ""
	var tex: Texture2D
	for entry in items:
		var item: ItemData = entry["item"]
		var qty: int = entry["qty"]
		text = "Got: " + item.item_name + " x" + str(qty)
		tex = item.icon
	label.text = text
	if tex:
		icon.texture = tex
	show()
	_active = true
	_dismiss_timer = 2.0


func _process(delta: float) -> void:
	if not _active:
		return
	_dismiss_timer -= delta
	if _dismiss_timer <= 0.0 or Input.is_anything_pressed():
		hide()
		_active = false


func _input(_event: InputEvent) -> void:
	if _active:
		hide()
		_active = false
