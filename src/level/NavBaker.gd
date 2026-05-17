# NavBaker.gd — F5 启动时自动生成导航网格
extends NavigationRegion2D

func _ready() -> void:
	if navigation_polygon and navigation_polygon.get_polygon_count() > 0:
		return
	_bake()

func _bake() -> void:
	var bp = NavigationPolygon.new()
	var parent = get_parent()
	if not parent:
		return

	var bg = parent.get_node_or_null("Bg") as Sprite2D
	var half := Vector2(1000, 275)
	if bg and bg.texture:
		half = bg.texture.get_size() / 2.0

	var outer := PackedVector2Array([
		half * Vector2(-1, -1), half * Vector2(-1, 1),
		half * Vector2(1, 1), half * Vector2(1, -1),
	])
	bp.add_outline(outer)

	for child in parent.get_children():
		var body = child as StaticBody2D
		if not body or body.is_in_group("boundary"):
			continue
		for shape_node in body.get_children():
			var pts = _get_shape_pts(shape_node)
			if pts.size() >= 3:
				bp.add_outline(pts)

	var src = NavigationMeshSourceGeometryData2D.new()
	src.add_traversable_outline(bp.get_outline(0))
	for i in range(1, bp.get_outline_count()):
		src.add_obstruction_outline(bp.get_outline(i))

	NavigationServer2D.bake_from_source_geometry_data(bp, src)
	navigation_polygon = bp
	print("NavMesh baked: ", navigation_polygon.get_polygon_count(), " polygons")

func _get_shape_pts(node: Node) -> PackedVector2Array:
	var pts = PackedVector2Array()
	var cp = node as CollisionPolygon2D
	if cp:
		for pt in cp.polygon:
			pts.append(cp.to_global(pt))
		return pts
	var cs = node as CollisionShape2D
	if cs and cs.shape is RectangleShape2D:
		var rect = cs.shape as RectangleShape2D
		var h = rect.size / 2.0
		var p = cs.global_position
		pts = PackedVector2Array([
			p + Vector2(-h.x, -h.y), p + Vector2(-h.x, h.y),
			p + Vector2(h.x, h.y), p + Vector2(h.x, -h.y),
		])
	return pts
