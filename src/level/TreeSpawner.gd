# TreeSpawner.gd — 按摄像机视野动态生成/回收树的工具节点
extends Node2D

# 树的场景文件
@export var tree_scene: PackedScene

# 所有需要生成的树的世界坐标数组
@export var tree_positions: Array[Vector2] = []

# 视野外扩边距 (像素)
@export var view_margin: float = 200.0

# 编辑器调试圆点颜色
@export var debug_dot_color: Color = Color(0, 1, 0, 0.6)

# 用于追踪当前已生成的树 (坐标字符串 -> 树的节点实例)
var _active_trees: Dictionary = {}


func _process(_delta: float) -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if not cam:
		return

	# 1. 计算当前摄像机可见范围的矩形
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var zoom: float = cam.zoom.x if cam.zoom.x > 0 else 1.0
	var half_view: Vector2 = viewport_size / zoom / 2.0
	var view_rect := Rect2(cam.global_position - half_view, half_view * 2.0)
	# 扩展矩形范围，让树在屏幕边缘外提前生成
	view_rect = view_rect.grow(view_margin)

	# 2. 遍历所有需要生成的坐标点
	for pos in tree_positions:
		var in_view: bool = view_rect.has_point(pos)
		var key: String = str(pos)

		# 进入视野 + 该位置尚未生成树 -> 生成树
		if in_view and not _active_trees.has(key):
			var tree: Node2D = tree_scene.instantiate()
			tree.global_position = pos
			add_child(tree)
			_active_trees[key] = tree

		# 离开视野 + 该位置已生成树 -> 回收树
		elif not in_view and _active_trees.has(key):
			var t: Node2D = _active_trees[key]
			if is_instance_valid(t):
				t.queue_free()
			_active_trees.erase(key)


# 可选：在编辑器中用圆点可视化树位
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	for pos in tree_positions:
		# 注意：_draw 的坐标是相对于该节点位置的本地坐标
		draw_circle(pos - global_position, 5.0, debug_dot_color)
