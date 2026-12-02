extends Node3D
## Block-column battlefield. Grid is Vector2i -> {"h": int, "t": String}.
## t: "." field, "s" shallow water, "d" deep water, "r" rock (impassable).

const BLOCK := 1.0          # block width
const LAYER := 0.5          # visual height of one height step

var size := Vector2i(16, 16)
var grid: Dictionary = {}
var map_data: Dictionary = {}
var _highlights: Array = []
var _hover: Array = []          # hover preview layer, drawn just above the highlights
var _mats: Dictionary = {}

func load_map(path: String) -> void:
	map_data = Data.load_json(path)
	size = Vector2i(int(map_data.size[0]), int(map_data.size[1]))
	grid.clear()
	for y in size.y:
		var hrow: String = map_data.heights[y]
		var trow: String = map_data.terrain[y]
		for x in size.x:
			grid[Vector2i(x, y)] = {"h": int(hrow[x]), "t": trow[x]}
	_build_meshes()

func in_bounds(c: Vector2i) -> bool:
	return grid.has(c)

func height(c: Vector2i) -> int:
	return int(grid[c].h) if grid.has(c) else 0

func terrain(c: Vector2i) -> String:
	return String(grid[c].t) if grid.has(c) else "r"

func top_y(c: Vector2i) -> float:
	var y := (height(c) + 1) * LAYER
	if terrain(c) == "s":
		y -= LAYER * 0.4
	elif terrain(c) == "d":
		y -= LAYER * 0.8
	return y

func cell_center(c: Vector2i) -> Vector3:
	return Vector3(c.x * BLOCK + BLOCK * 0.5, top_y(c), c.y * BLOCK + BLOCK * 0.5)

func center() -> Vector3:
	return Vector3(size.x * BLOCK * 0.5, 1.0, size.y * BLOCK * 0.5)

func _mat(key: String, col: Color) -> StandardMaterial3D:
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		if col.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mats[key] = m
	return _mats[key]

func _build_meshes() -> void:
	for ch in get_children():
		ch.queue_free()
	for c in grid.keys():
		var h: int = grid[c].h
		var t: String = grid[c].t
		var col_h := (h + 1) * LAYER
		var depth := 0.0
		if t == "s":
			depth = LAYER * 0.4
		elif t == "d":
			depth = LAYER * 0.8
		col_h -= depth
		var mesh := BoxMesh.new()
		mesh.size = Vector3(BLOCK * 0.98, col_h, BLOCK * 0.98)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.position = Vector3(c.x * BLOCK + 0.5, col_h * 0.5, c.y * BLOCK + 0.5)
		# Placeholder palette: barley gold, stepping to hill green-brown with height.
		var land := Color(0.72, 0.62, 0.30).lerp(Color(0.38, 0.48, 0.25), clamp(h / 4.0, 0.0, 1.0))
		if (c.x + c.y) % 2 == 0:
			land = land.darkened(0.06)
		mi.material_override = _mat("land%d_%d" % [h, (c.x + c.y) % 2], land)
		add_child(mi)
		if t == "s" or t == "d":
			var water := MeshInstance3D.new()
			var wm := BoxMesh.new()
			wm.size = Vector3(BLOCK, depth * 0.7, BLOCK)
			water.mesh = wm
			water.position = Vector3(c.x * BLOCK + 0.5, col_h + depth * 0.35, c.y * BLOCK + 0.5)
			var wc := Color(0.35, 0.6, 0.85, 0.75) if t == "s" else Color(0.12, 0.25, 0.6, 0.85)
			water.material_override = _mat("water_" + t, wc)
			add_child(water)
		# Picking body
		var body := StaticBody3D.new()
		body.set_meta("cell", c)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = mesh.size
		shape.shape = box
		body.position = mi.position
		body.add_child(shape)
		add_child(body)

# ---------- highlights ----------

func clear_highlights() -> void:
	for n in _highlights:
		if is_instance_valid(n):
			n.queue_free()
	_highlights.clear()

func highlight(cells: Array, col: Color) -> void:
	_add_marks(cells, col, _highlights, 0.03)

func clear_hover() -> void:
	for n in _hover:
		if is_instance_valid(n):
			n.queue_free()
	_hover.clear()

func hover(cells: Array, col: Color) -> void:
	_add_marks(cells, col, _hover, 0.05)

func _add_marks(cells: Array, col: Color, into: Array, lift: float) -> void:
	var key := "hl_%s" % col.to_html()
	for c in cells:
		var q := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(BLOCK * 0.9, BLOCK * 0.9)
		q.mesh = pm
		q.material_override = _mat(key, col)
		# Sit on the water surface, not under it (water is 70% of the dip, see _build_meshes).
		var wet := 0.0
		if terrain(c) == "s":
			wet = LAYER * 0.4 * 0.7
		elif terrain(c) == "d":
			wet = LAYER * 0.8 * 0.7
		q.position = cell_center(c) + Vector3(0, lift + wet, 0)
		add_child(q)
		into.append(q)
