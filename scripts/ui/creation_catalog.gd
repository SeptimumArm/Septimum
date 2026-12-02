extends RefCounted
## Finds character creation options by scanning the sprite folder.
## File name rule (Art Brief C3): race_layer_NN_animation_facing.png,
## for example ventus_body_02_idle_front_right.png.
## A new option appears as soon as its file is in the folder.

## race -> layer -> option ("01") -> facing -> res:// path
var options: Dictionary = {}
var cfg: Dictionary = {}

func _init(config: Dictionary) -> void:
	cfg = config
	scan(String(cfg.get("sprite_folder", "res://art/characters")))

static func parse_name(file: String) -> Dictionary:
	## Returns {race, layer, option, animation, facing} or {} if the name doesn't follow the rule.
	if file.ends_with(".import"):
		file = file.trim_suffix(".import")   # exported builds list only the .import files
	if not file.ends_with(".png"):
		return {}
	var re := RegEx.new()
	re.compile("^([a-z]+)_([a-z]+)_(\\d+)_([a-z]+)_([a-z_]+)\\.png$")
	var m := re.search(file)
	if m == null:
		return {}
	return {"race": m.get_string(1), "layer": m.get_string(2), "option": m.get_string(3),
		"animation": m.get_string(4), "facing": m.get_string(5)}

func scan(folder: String) -> void:
	options.clear()
	var anim := String(cfg.get("preview_animation", "idle"))
	var layers: Array = cfg.get("layers", ["body"])
	var dir := DirAccess.open(folder)
	if dir == null:
		push_error("Character creation: cannot open " + folder)
		return
	for file in dir.get_files():
		var p := parse_name(file)
		if p.is_empty() or p.animation != anim or not layers.has(p.layer):
			continue
		var path := folder.path_join(String(file).trim_suffix(".import"))
		var by_layer: Dictionary = options.get_or_add(p.race, {})
		var by_option: Dictionary = by_layer.get_or_add(p.layer, {})
		var by_facing: Dictionary = by_option.get_or_add(p.option, {})
		by_facing[p.facing] = path

func option_ids(race: String, layer: String) -> Array:
	var ids: Array = options.get(race, {}).get(layer, {}).keys()
	ids.sort()
	return ids

func has_art(race: String) -> bool:
	return not option_ids(race, "body").is_empty()

func label(race: String, layer: String, option: String) -> String:
	var key := "%s_%s_%s" % [race, layer, option]
	var names: Dictionary = cfg.get("layer_names", {})
	return String(cfg.get("labels", {}).get(key, "%s %s" % [names.get(layer, layer.capitalize()), option]))

func facings(race: String) -> Array:
	## Facings the body can show, in facing_order. A lone front_right also gets a
	## mirrored front_left. Each entry: {facing, mirror}.
	var have := {}
	for opt in option_ids(race, "body"):
		for f in options[race]["body"][opt].keys():
			have[f] = true
	var out: Array = []
	for f in cfg.get("facing_order", []):
		if have.has(f):
			out.append({"facing": f, "mirror": false})
		elif f == "front_left" and have.has("front_right"):
			out.append({"facing": "front_left", "mirror": true})
	for f in have.keys():   # facings not listed in facing_order still show
		if not cfg.get("facing_order", []).has(f):
			out.append({"facing": f, "mirror": false})
	return out

func sprite_path(race: String, layer: String, option: String, facing: Dictionary) -> Dictionary:
	## Path for one layer at one facing: {path, mirror}. Falls back to the mirrored
	## twin, then to any facing, so a layer missing a facing still shows something.
	var by_facing: Dictionary = options.get(race, {}).get(layer, {}).get(option, {})
	if by_facing.is_empty():
		return {}
	var f := String(facing.get("facing", ""))
	if by_facing.has(f) and not facing.get("mirror", false):
		return {"path": by_facing[f], "mirror": false}
	if f == "front_left" and by_facing.has("front_right"):
		return {"path": by_facing["front_right"], "mirror": true}
	if by_facing.has(f):
		return {"path": by_facing[f], "mirror": false}
	return {"path": by_facing.values()[0], "mirror": false}

static func load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		if t != null:
			return t
	# Not imported yet (new file, headless run): read the PNG directly.
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)
