extends Node3D
## Throne Room look test. Builds the room from data/maps/throne_room.json and lights it the HD-2D way:
## starfield sky shader, bloom, volumetric fog, depth of field, one light per Sigil Stone, the glow as a light.
## Keys: Q / E turn, T top-down, wheel zoom (camera rig from the battle), D dream mood, F final-fight mood,
## X sever the next element (stone goes dark, its two arcs drift away, stars dim), R reset.
## Run with `-- --shots=<folder>` to save a set of screenshots and quit.

const CameraRig := preload("res://scripts/battle/camera_rig.gd")
const BLOCK_SHADER := preload("res://shaders/throne_block.gdshader")
const SKY_SHADER := preload("res://shaders/throne_starfield.gdshader")
const GLOW_SHADER := preload("res://shaders/throne_glow.gdshader")
const LAYER := 0.5
const SPRITE_PX := 1.0 / 32.0
const THRONE_PX := 1.0 / 34.0
const SEVER_ORDER_STEP := 5   # demo order: Fire first, then every 5th element round the circle

var cfg: Dictionary = {}
var center := Vector2.ZERO
var env: Environment
var cam_attr: CameraAttributesPractical
var sky_mat: ShaderMaterial
var sun: DirectionalLight3D
var rig: Node3D
var box_mesh := BoxMesh.new()
var dais_mat: ShaderMaterial
var step_mat: ShaderMaterial
var ring_mats: Array = []      # one per element
var arcs: Dictionary = {}      # element index -> Array of Node3D
var sigils: Array = []         # [{quad, light, lit, dark, color}]
var thrones: Array = []        # [{quad, front, back, facing}]
var glow_light: OmniLight3D
var severed := 0
var mood := "dream"

func _ready() -> void:
	cfg = _load_json("res://data/maps/throne_room.json")
	center = Vector2(cfg.center[0], cfg.center[1])
	box_mesh.size = Vector3(1.0, 1.0, 1.0)
	_build_environment()
	_build_materials()
	_build_grid()
	_build_sigils()
	_build_thrones()
	_build_motes()
	rig = CameraRig.new()
	rig.distance = 26.0
	rig.position = Vector3(center.x, 0.8, center.y)
	add_child(rig)
	apply_mood("dream")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			_take_shots(a.trim_prefix("--shots="))

# ---------- loading ----------

func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text()) if f else null
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _img(path: String) -> Image:
	if ResourceLoader.exists(path):
		return (load(path) as Texture2D).get_image()
	return Image.load_from_file(ProjectSettings.globalize_path(path))

func _tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return ImageTexture.create_from_image(_img(path))

## Emission texture: the saturated (element-colored) pixels at full strength, the rest at `base`
## (a little self-light keeps sprites readable from every camera angle).
func _glyph_mask(img: Image, base := 0.0) -> Texture2D:
	var m := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and c.s > 0.45 and c.v > 0.3:
				m.set_pixel(x, y, Color(c.r, c.g, c.b, 1))
			else:
				m.set_pixel(x, y, Color(c.r, c.g, c.b, 1) * base)
	return ImageTexture.create_from_image(m)

# ---------- environment ----------

func _build_environment() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = SKY_SHADER
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 0.85
	env.glow_bloom = 0.04
	for i in 7:
		env.set_glow_level(i, 1.0 if i in [1, 2, 3, 4] else 0.0)
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.volumetric_fog_enabled = true
	env.volumetric_fog_length = 48.0
	env.volumetric_fog_anisotropy = 0.3
	env.volumetric_fog_emission_energy = 0.0
	env.fog_enabled = true
	env.fog_sky_affect = 0.0
	env.fog_density = 0.006
	env.adjustment_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	cam_attr = CameraAttributesPractical.new()
	cam_attr.dof_blur_far_enabled = true
	cam_attr.dof_blur_far_distance = 34.0
	cam_attr.dof_blur_far_transition = 10.0
	cam_attr.dof_blur_near_enabled = true
	cam_attr.dof_blur_near_distance = 14.0
	cam_attr.dof_blur_near_transition = 6.0
	cam_attr.dof_blur_amount = 0.06
	we.camera_attributes = cam_attr
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	sun.light_angular_distance = 2.0
	add_child(sun)
	# soft light from the top left of the starting view
	sun.look_at_from_position(Vector3(-0.2, 1.6, 1.3), Vector3.ZERO)

func apply_mood(name: String) -> void:
	mood = name
	var m: Dictionary = cfg.moods[name]
	env.ambient_light_color = Color(m.ambient)
	env.ambient_light_energy = m.ambient_energy * (1.0 - 0.04 * severed)
	sun.light_color = Color(m.moon)
	sun.light_energy = m.moon_energy
	env.volumetric_fog_density = m.fog_density
	env.volumetric_fog_albedo = Color(m.fog_color)
	env.fog_light_color = Color(m.fog_color).darkened(0.5)
	env.glow_intensity = m.glow_intensity
	env.adjustment_contrast = m.contrast
	env.adjustment_saturation = m.saturation
	for s in sigils:
		if not s.severed:
			s.light.light_energy = m.sigil_light_energy
			s.light.omni_range = m.sigil_light_range
	for mat in ring_mats:
		mat.set_shader_parameter("vein_glow", m.vein_glow)
	sky_mat.set_shader_parameter("star_level", m.star_level * (1.0 - 0.07 * severed))

# ---------- terrain ----------

func _block_mat(top: String, side: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = BLOCK_SHADER
	m.set_shader_parameter("top_tex", _tex(top))
	m.set_shader_parameter("side_tex", _tex(side))
	return m

func _build_materials() -> void:
	dais_mat = _block_mat("res://art/terrain/throne_dais_top.png", "res://art/terrain/throne_dais_side.png")
	dais_mat.set_shader_parameter("rings", 0.12)
	dais_mat.set_shader_parameter("ring_center", center)
	step_mat = _block_mat("res://art/terrain/throne_step_top.png", "res://art/terrain/throne_step_side.png")
	for e in cfg.elements:
		ring_mats.append(_block_mat("res://art/terrain/stepping_stone_%s_top.png" % e.id,
				"res://art/terrain/stepping_stone_%s_side.png" % e.id))

func _block(x: float, z: float, y0: float, y1: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = box_mesh
	mi.scale = Vector3(1, y1 - y0, 1)
	mi.position = Vector3(x, (y0 + y1) * 0.5, z)
	mi.material_override = mat
	return mi

func _underside(x: float, z: float, y_top: float, radius: float, depth: float, mat: Material, seed_v: int) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius * 0.12
	cm.height = depth
	cm.radial_segments = 6
	cm.rings = 1
	cm.cap_top = false
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = Vector3(x, y_top - depth * 0.5, z)
	mi.rotation.y = float(seed_v % 7) * 0.9
	return mi

func _top(h: int) -> float:
	return (h + 1) * LAYER

func _build_grid() -> void:
	var n: int = int(cfg.size)
	var ts: Dictionary = cfg.throne_step
	var inner: Dictionary = cfg.inner_ring
	var outer: Dictionary = cfg.outer_ring
	var arc_half := (TAU / 24.0) * float(cfg.arc_fill)
	for k in 12:
		arcs[k] = []
	for z in n:
		for x in n:
			var p := Vector2(x + 0.5, z + 0.5)
			var d := p - center
			var r := d.length()
			var ang := fposmod(atan2(d.x, -d.y), TAU)   # clockwise from north (-z)
			var k := int(round(ang / (TAU / 12.0))) % 12
			var in_arc := absf(wrapf(ang - k * TAU / 12.0, -PI, PI)) < arc_half
			if r <= float(cfg.dais_radius):
				add_child(_block(p.x, p.y, -0.5, _top(0), dais_mat))
				if x == int(ts.x) and z >= int(ts.z_from) and z <= int(ts.z_to):
					add_child(_block(p.x, p.y, _top(0), _top(int(ts.height)), step_mat))
				elif x == int(ts.x) and (z == int(ts.z_from) - 1 or z == int(ts.z_to) + 1):
					add_child(_block(p.x, p.y, _top(0), _top(int(ts.stairs_height)), step_mat))
			elif in_arc and r >= float(inner.r_min) and r <= float(inner.r_max):
				_stepping_stone(p, int(inner.heights[k % 2]), k, x * 31 + z)
			elif in_arc and r >= float(outer.r_min) and r <= float(outer.r_max):
				_stepping_stone(p, int(outer.heights[(k + 1) % 2]), k, x * 17 + z * 5)
	# the rock the dais floats on
	var under := _underside(center.x, center.y, -0.5, float(cfg.dais_radius) - 0.2, 4.5, dais_mat, 0)
	(under.mesh as CylinderMesh).radial_segments = 20
	add_child(under)

func _stepping_stone(p: Vector2, h: int, k: int, seed_v: int) -> void:
	var holder := Node3D.new()
	add_child(holder)
	var mat: Material = ring_mats[k]
	holder.add_child(_block(p.x, p.y, _top(h) - LAYER, _top(h), mat))
	holder.add_child(_underside(p.x, p.y, _top(h) - LAYER, 0.62, 0.7 + float(seed_v % 5) * 0.12, mat, seed_v))
	arcs[k].append(holder)

# ---------- set pieces ----------

func _sprite_quad(tex: Texture2D, px: float, lit_mask: Texture2D = null, emit_energy := 2.0) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(tex.get_width(), tex.get_height()) * px
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.billboard_keep_scale = true
	m.roughness = 0.9
	if lit_mask:
		m.emission_enabled = true
		m.emission_texture = lit_mask
		m.emission = Color.BLACK   # emission comes from the texture only (the operator adds)
		m.emission_energy_multiplier = emit_energy
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	return mi

func _build_sigils() -> void:
	var radius := float(cfg.sigil_radius)
	var ped_top := _top(int(cfg.sigil_height))
	for k in 12:
		var e: Dictionary = cfg.elements[k]
		var a := k * TAU / 12.0
		var pos := center + Vector2(sin(a), -cos(a)) * radius
		add_child(_block(pos.x, pos.y, ped_top - 0.4, ped_top, dais_mat))
		add_child(_underside(pos.x, pos.y, ped_top - 0.4, 0.62, 1.2, dais_mat, k))
		var lit_img := _img("res://art/props/sigil_stone_%s_lit.png" % e.id)
		var lit := ImageTexture.create_from_image(lit_img)
		var quad := _sprite_quad(lit, SPRITE_PX, _glyph_mask(lit_img, 0.12))
		quad.position = Vector3(pos.x, ped_top + lit_img.get_height() * SPRITE_PX * 0.5 - 0.06, pos.y)
		add_child(quad)
		var light := OmniLight3D.new()
		light.light_color = Color(e.color)
		light.omni_attenuation = 1.4
		light.light_volumetric_fog_energy = 1.6
		# a little toward the dais, so the light falls on the room
		var inward := (center - pos).normalized() * 1.3
		light.position = Vector3(pos.x + inward.x, ped_top + 1.2, pos.y + inward.y)
		add_child(light)
		sigils.append({"quad": quad, "light": light, "lit": lit, "dark": _tex("res://art/props/sigil_stone_%s_dark.png" % e.id),
				"color": Color(e.color), "severed": false})

func _build_thrones() -> void:
	var ts: Dictionary = cfg.throne_step
	var y := _top(int(ts.height))
	var his_front := _tex("res://art/props/throne_seat_his_front.png")
	var front := _tex("res://art/props/throne_seat_front.png")
	var back := _tex("res://art/props/throne_seat_back.png")
	var spots := [
		{"z": float(cfg.his_throne_z) + 0.5, "front": his_front, "facing": Vector3(0, 0, 1)},
		{"z": float(cfg.second_throne_z) + 0.5, "front": front, "facing": Vector3(0, 0, -1)},
	]
	for s in spots:
		var q := _sprite_quad(s.front, THRONE_PX, _glyph_mask(s.front.get_image(), 0.4), 1.0)
		q.position = Vector3(float(ts.x) + 0.5, y + s.front.get_height() * THRONE_PX * 0.5 - 0.05, s.z)
		add_child(q)
		thrones.append({"quad": q, "front": s.front, "back": back, "facing": s.facing,
				"front_emit": q.material_override.emission_texture, "back_emit": _glyph_mask(back.get_image(), 0.4)})
	# the shapeless glow on the second throne, and his formless dark mirror of it (a guess)
	var gtex := _tex("res://art/vfx/shapeless_glow_idle.png")
	for i in 2:
		var s: Dictionary = spots[1 - i]
		var q := QuadMesh.new()
		q.size = Vector2(gtex.get_width(), gtex.get_height()) * THRONE_PX
		var m := ShaderMaterial.new()
		m.shader = GLOW_SHADER
		m.set_shader_parameter("tex", gtex)
		m.set_shader_parameter("tex_size", Vector2(gtex.get_width(), gtex.get_height()))
		m.set_shader_parameter("dark", i == 1)
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(float(ts.x) + 0.5, y + 0.4 + q.size.y * 0.5, s.z) + s.facing * 0.4
		add_child(mi)
	glow_light = OmniLight3D.new()
	glow_light.light_color = Color(0.86, 0.9, 1.0)
	glow_light.light_energy = 1.2
	glow_light.omni_range = 4.5
	glow_light.light_volumetric_fog_energy = 2.0
	glow_light.position = Vector3(float(ts.x) + 0.5, y + 1.2, spots[1].z - 0.6)
	add_child(glow_light)

func _build_motes() -> void:
	var p := CPUParticles3D.new()
	p.amount = 70
	p.lifetime = 14.0
	p.preprocess = 14.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(12, 3, 12)
	p.position = Vector3(center.x, 1.5, center.y)
	p.direction = Vector3(0, 1, 0)
	p.spread = 60.0
	p.gravity = Vector3(0, 0.02, 0)
	p.initial_velocity_min = 0.03
	p.initial_velocity_max = 0.12
	var q := QuadMesh.new()
	q.size = Vector2(0.03, 0.03)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(0.85, 0.9, 1.0)
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = m
	p.mesh = q
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.3, Color(1.1, 1.15, 1.3, 0.7))
	g.add_point(0.7, Color(1.1, 1.15, 1.3, 0.7))
	p.color_ramp = g
	add_child(p)

# ---------- per frame ----------

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for t in thrones:
		var v: Vector3 = cam.global_position - t.quad.global_position
		var tex: Texture2D = t.front if v.dot(t.facing) >= 0.0 else t.back
		var m: StandardMaterial3D = t.quad.material_override
		if m.albedo_texture != tex:
			m.albedo_texture = tex
			m.emission_texture = t.front_emit if tex == t.front else t.back_emit
	# keep the focus band on the dais at any zoom
	cam_attr.dof_blur_far_distance = rig.distance + 8.0
	cam_attr.dof_blur_near_distance = maxf(2.0, rig.distance - 12.0)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_D: apply_mood("dream")
			KEY_F: apply_mood("final_fight")
			KEY_X: sever_next(true)
			KEY_R: get_tree().reload_current_scene()

## The Core Summoning result: the stone goes dark, its two arcs crack and drift away, stars dim.
func sever_next(animate: bool) -> void:
	if severed >= 12:
		return
	var k := (2 + severed * SEVER_ORDER_STEP) % 12
	severed += 1
	var s: Dictionary = sigils[k]
	s.severed = true
	var m: StandardMaterial3D = s.quad.material_override
	m.albedo_texture = s.dark
	m.emission_enabled = false
	var stars: float = cfg.moods[mood].star_level * (1.0 - 0.07 * severed)
	env.ambient_light_energy = cfg.moods[mood].ambient_energy * (1.0 - 0.04 * severed)
	if not animate:
		s.light.light_energy = 0.0
		for a in arcs[k]:
			a.visible = false
		sky_mat.set_shader_parameter("star_level", stars)
		return
	var tw := create_tween()
	tw.tween_property(s.light, "light_energy", 9.0, 0.15)
	tw.tween_property(s.light, "light_energy", 0.0, 1.2)
	tw.parallel().tween_method(func(v): sky_mat.set_shader_parameter("star_level", v),
			sky_mat.get_shader_parameter("star_level"), stars, 2.0)
	for a in arcs[k]:
		var t2 := create_tween()
		t2.tween_interval(0.6 + randf() * 0.6)
		t2.tween_property(a, "position:y", a.position.y - 14.0, 4.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t2.parallel().tween_property(a, "rotation:z", randf_range(-0.6, 0.6), 4.0)
		t2.tween_callback(a.hide)

# ---------- screenshots ----------

func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame

func _shot(dir: String, name: String) -> void:
	await _wait(2)
	var img := get_viewport().get_texture().get_image()
	img.save_png(dir.path_join(name + ".png"))
	print("SHOT ", name)

func _take_shots(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(60)
	await _shot(dir, "01_dream_view1")
	rig.rotate_view(2)
	await _wait(40)
	await _shot(dir, "02_dream_view3_facing_him")
	rig.distance = 13.0
	rig._apply(false)
	await _wait(40)
	await _shot(dir, "03_dream_closeup_thrones")
	rig.rotate_view(1)
	rig.distance = 26.0
	rig._apply(false)
	await _wait(40)
	await _shot(dir, "04_dream_view4")
	rig.toggle_top()
	await _wait(40)
	await _shot(dir, "05_dream_topdown")
	rig.toggle_top()
	await _wait(30)
	rig.yaw_index = 0
	rig._apply(false)
	apply_mood("final_fight")
	await _wait(40)
	await _shot(dir, "06_final_fight_start")
	for i in 4:
		sever_next(false)
	print("severed ", severed)
	await _wait(40)
	await _shot(dir, "07_final_fight_4_severed")
	get_tree().quit()
