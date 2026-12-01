extends Control
## Character creation: pick a race, then a body (and any other layer that has
## sprites), a color, a facing and a name. Everything comes from
## data/character_creation.json and the sprites in art/characters, so a new
## option is just a new file named race_layer_NN_idle_facing.png.

const Rules := preload("res://scripts/battle/rules.gd")
const Catalog := preload("res://scripts/ui/creation_catalog.gd")
const HueShader := preload("res://shaders/hue_shift.gdshader")

var cfg: Dictionary = {}
var catalog
var race_id := ""
var choice: Dictionary = {}     # layer -> option id ("01")
var color_index := 0
var facing_index := 0

# UI
var race_buttons: Dictionary = {}
var preview_box: Control
var preview_layers: Dictionary = {}   # layer -> TextureRect
var placeholder: ColorRect
var placeholder_label: Label
var facing_label: Label
var title_label: Label
var info_label: RichTextLabel
var stats_label: RichTextLabel
var rows_box: VBoxContainer
var name_edit: LineEdit
var status_label: Label

func _ready() -> void:
	cfg = Data.creation
	catalog = Catalog.new(cfg)
	_build_ui()
	var first := ""
	for r in cfg.get("races", []):
		if catalog.has_art(r.id):
			first = r.id
			break
	select_race(first if first != "" else String(cfg.races[0].id))
	var args := OS.get_cmdline_user_args()
	if "--screenshot" in args:
		_screenshot(args)

## Dev helper: `-- --screenshot out.png [--race=omoj]` saves one frame and quits.
func _screenshot(args: Array) -> void:
	var i := args.find("--screenshot")
	var path: String = args[i + 1] if args.size() > i + 1 else "user://creation.png"
	for a in args:
		if String(a).begins_with("--race="):
			select_race(String(a).trim_prefix("--race="))
		if String(a).begins_with("--name="):
			name_edit.text = String(a).trim_prefix("--name=")
	for _i in 20:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path)
	print("saved " + path)
	get_tree().quit()

# =====================================================================
# State (the autotest drives these directly)
# =====================================================================

func race_data(id: String) -> Dictionary:
	for r in cfg.get("races", []):
		if r.id == id:
			return r
	return {}

func select_race(id: String) -> void:
	race_id = id
	choice.clear()
	for layer in cfg.get("layers", []):
		var ids: Array = catalog.option_ids(id, layer)
		if not ids.is_empty():
			choice[layer] = ids[0]
	color_index = 0
	facing_index = 0
	_refresh()

func step_option(layer: String, delta: int) -> void:
	var ids: Array = catalog.option_ids(race_id, layer)
	if ids.size() < 2:
		return
	var i := ids.find(choice.get(layer, ids[0]))
	choice[layer] = ids[posmod(i + delta, ids.size())]
	_refresh()

func step_color(delta: int) -> void:
	var colors: Array = race_data(race_id).get("colors", [])
	if colors.size() < 2:
		return
	color_index = posmod(color_index + delta, colors.size())
	_refresh()

func turn(delta: int) -> void:
	var f: Array = catalog.facings(race_id)
	if f.size() < 2:
		return
	facing_index = posmod(facing_index + delta, f.size())
	_refresh()

func current_facing() -> Dictionary:
	var f: Array = catalog.facings(race_id)
	return f[facing_index] if facing_index < f.size() else {}

func current_hue() -> float:
	var colors: Array = race_data(race_id).get("colors", [])
	return float(colors[color_index].hue) if color_index < colors.size() else 0.0

func character() -> Dictionary:
	## What gets saved: enough to rebuild the sprite and pick the race preset.
	var colors: Array = race_data(race_id).get("colors", [])
	return {
		"name": name_edit.text.strip_edges() if name_edit else "",
		"race": race_id,
		"layers": choice.duplicate(),
		"color": String(colors[color_index].name) if color_index < colors.size() else "",
		"hue_shift": current_hue(),
		"facing": String(current_facing().get("facing", "")),
	}

func confirm() -> bool:
	var c := character()
	if c.name == "":
		status_label.text = "Give your character a name first."
		return false
	if not catalog.has_art(race_id):
		status_label.text = "%s has no sprite yet. Pick a race with art for now." % race_data(race_id).name
		return false
	var f := FileAccess.open(String(cfg.get("save_path", "user://character.json")), FileAccess.WRITE)
	if f == null:
		status_label.text = "Could not save the character."
		return false
	f.store_string(JSON.stringify(c, "  "))
	status_label.text = "Saved %s the %s." % [c.name, race_data(race_id).name]
	print("Character created: ", JSON.stringify(c))
	return true

# =====================================================================
# UI
# =====================================================================

func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.06, 0.09)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var header := Label.new()
	header.text = "Create your character"
	header.add_theme_font_size_override("font_size", 28)
	root.add_child(header)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 24)
	root.add_child(cols)

	# --- Left: races
	var races_col := VBoxContainer.new()
	races_col.custom_minimum_size = Vector2(180, 0)
	cols.add_child(races_col)
	var races_title := Label.new()
	races_title.text = "Race"
	races_col.add_child(races_title)
	var group := ButtonGroup.new()
	for r in cfg.get("races", []):
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = group
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = r.name if catalog.has_art(r.id) else "%s  (no art)" % r.name
		b.add_theme_color_override("font_color", _element_color(r.element).lightened(0.35))
		b.pressed.connect(select_race.bind(String(r.id)))
		races_col.add_child(b)
		race_buttons[r.id] = b

	# --- Center: preview
	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	cols.add_child(center)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 22)
	center.add_child(title_label)

	var box_px := float(cfg.get("preview_box", 360))
	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center.add_child(frame)
	preview_box = Control.new()
	preview_box.custom_minimum_size = Vector2(box_px, box_px)
	frame.add_child(preview_box)

	placeholder = ColorRect.new()
	preview_box.add_child(placeholder)
	placeholder_label = Label.new()
	placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	placeholder_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	preview_box.add_child(placeholder_label)
	for layer in cfg.get("layers", []):
		var tr := TextureRect.new()
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		var mat := ShaderMaterial.new()
		mat.shader = HueShader
		mat.set_shader_parameter("min_saturation", float(cfg.get("color_min_saturation", 0.25)))
		tr.material = mat
		preview_box.add_child(tr)
		preview_layers[layer] = tr

	var turn_row := HBoxContainer.new()
	turn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(turn_row)
	turn_row.add_child(_small_button("◀", turn.bind(-1)))
	facing_label = Label.new()
	facing_label.custom_minimum_size = Vector2(160, 0)
	facing_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_row.add_child(facing_label)
	turn_row.add_child(_small_button("▶", turn.bind(1)))

	# --- Right: name, options, info
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(400, 0)
	right.add_theme_constant_override("separation", 10)
	cols.add_child(right)
	var name_title := Label.new()
	name_title.text = "Name"
	right.add_child(name_title)
	name_edit = LineEdit.new()
	name_edit.max_length = int(cfg.get("name_max_length", 16))
	name_edit.placeholder_text = "Your name"
	right.add_child(name_edit)
	rows_box = VBoxContainer.new()
	right.add_child(rows_box)
	info_label = RichTextLabel.new()
	info_label.bbcode_enabled = true
	info_label.fit_content = true
	right.add_child(info_label)
	stats_label = RichTextLabel.new()
	stats_label.bbcode_enabled = true
	stats_label.fit_content = true
	right.add_child(stats_label)

	# --- Bottom
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	root.add_child(bottom)
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(status_label)
	var create := Button.new()
	create.text = "Create character"
	create.custom_minimum_size = Vector2(200, 40)
	create.pressed.connect(confirm)
	bottom.add_child(create)

func _small_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(36, 32)
	b.pressed.connect(cb)
	return b

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not name_edit.has_focus():
		if event.keycode == KEY_Q:
			turn(-1)
		elif event.keycode == KEY_E:
			turn(1)

func _element_color(element: String) -> Color:
	return Color.from_string(String(cfg.get("element_colors", {}).get(element, "#888888")), Color.GRAY)

func _refresh() -> void:
	if preview_box == null:
		return
	var r := race_data(race_id)
	if race_buttons.has(race_id):
		race_buttons[race_id].button_pressed = true
	title_label.text = String(r.get("name", race_id))
	_refresh_preview(r)
	_refresh_rows(r)
	_refresh_info(r)

func _refresh_preview(r: Dictionary) -> void:
	var box := preview_box.custom_minimum_size
	var facing := current_facing()
	var has_art: bool = catalog.has_art(race_id)
	placeholder.visible = not has_art
	placeholder_label.visible = not has_art
	if not has_art:
		# Placeholder silhouette in the element color, Large races twice as wide.
		var large := String(r.get("size", "")).begins_with("Large")
		var s := Vector2(box.x * (0.7 if large else 0.35), box.y * 0.7)
		placeholder.size = s
		placeholder.position = Vector2((box.x - s.x) / 2.0, box.y - s.y - 12.0)
		placeholder.color = _element_color(String(r.get("element", ""))).darkened(0.3)
		placeholder_label.text = "%s\nno sprite yet" % r.get("name", race_id)
		facing_label.text = ""
	else:
		facing_label.text = String(facing.get("facing", "")).replace("_", " ")
	# Every layer shares one canvas size and pivot (Art Brief), so the body sets the scale.
	var scale := 1
	for layer in preview_layers:
		var tr: TextureRect = preview_layers[layer]
		var sp: Dictionary = {}
		if has_art and choice.has(layer):
			sp = catalog.sprite_path(race_id, layer, choice[layer], facing)
		tr.visible = not sp.is_empty()
		if sp.is_empty():
			continue
		var tex: Texture2D = Catalog.load_texture(sp.path)
		tr.texture = tex
		tr.flip_h = sp.mirror
		(tr.material as ShaderMaterial).set_shader_parameter("hue_shift", current_hue())
		if tex == null:
			continue
		if layer == "body" or scale == 1:
			# One fixed scale so Large races look bigger; shrink only if it won't fit.
			var fit := int(floor(min(box.x / tex.get_width(), box.y / tex.get_height())))
			scale = max(1, min(int(cfg.get("preview_scale", 3)), fit))
		tr.size = tex.get_size() * scale
		tr.position = Vector2((box.x - tr.size.x) / 2.0, box.y - tr.size.y)

func _refresh_rows(r: Dictionary) -> void:
	for c in rows_box.get_children():
		rows_box.remove_child(c)
		c.queue_free()
	var names: Dictionary = cfg.get("layer_names", {})
	for layer in cfg.get("layers", []):
		var ids: Array = catalog.option_ids(race_id, layer)
		if ids.is_empty():
			continue
		var i := ids.find(choice.get(layer, ids[0]))
		_add_row(String(names.get(layer, layer.capitalize())),
			"%s  (%d/%d)" % [catalog.label(race_id, layer, ids[i]), i + 1, ids.size()],
			step_option.bind(layer, -1), step_option.bind(layer, 1), ids.size() > 1)
	var colors: Array = r.get("colors", [])
	if catalog.has_art(race_id) and colors.size() > 1:
		_add_row("Color", "%s  (%d/%d)" % [colors[color_index].name, color_index + 1, colors.size()],
			step_color.bind(-1), step_color.bind(1), true)

func _add_row(title: String, value: String, prev: Callable, next: Callable, enabled: bool) -> void:
	var row := HBoxContainer.new()
	var t := Label.new()
	t.text = title
	t.custom_minimum_size = Vector2(100, 0)
	row.add_child(t)
	var a := _small_button("◀", prev)
	a.disabled = not enabled
	row.add_child(a)
	var v := Label.new()
	v.text = value
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(v)
	var b := _small_button("▶", next)
	b.disabled = not enabled
	row.add_child(b)
	rows_box.add_child(row)

func _refresh_info(r: Dictionary) -> void:
	var col := _element_color(String(r.get("element", ""))).lightened(0.3).to_html(false)
	info_label.text = "[color=#%s]%s[/color] · %s\n%s" % [col, r.get("element", ""), r.get("size", ""), r.get("look", "")]
	var preset: Dictionary = Data.races.get(race_id, {})
	if preset.is_empty():
		stats_label.text = "[i]Not in the slice yet: no stats to show.[/i]"
		return
	var hp := Rules.hp_for(int(preset.body), float(preset.hp_mult), String(preset.size))
	stats_label.text = "[b]Slice preset[/b]\nHP %d   Movement %d\nMind %d   Body %d   Agility %d   Soul %d" % [
		hp, Rules.movement_for(preset), int(preset.mind), int(preset.body), int(preset.agility), int(preset.soul)]
