# src/managers/ErrorCapture.gd — 全局错误捕获器（Autoload）
extends Node


func _ready() -> void:
	var count := 0
	var root := get_tree().current_scene
	if root:
		count += _scan_node(root)
	print("[ErrorCapture] 初始化完成, 发现 " + str(count) + " 个问题")


func _scan_node(node: Node) -> int:
	var count := 0

	# 检查节点 script 是否为空
	if node.get_script() == null:
		var path := _build_path(node)
		LogManager.warn("节点脚本为空: " + path)
		count += 1

	# 检查 Sprite2D 贴图是否为空
	if node is Sprite2D:
		var sprite := node as Sprite2D
		if sprite.texture == null:
			var path := _build_path(node)
			LogManager.error("贴图为空: " + path)
			count += 1

	# 递归检查子节点
	for child in node.get_children():
		count += _scan_node(child)

	return count


func _build_path(node: Node) -> String:
	var out := node.name
	var p := node.get_parent()
	while p:
		out = p.name + "/" + out
		p = p.get_parent()
	return out
