extends Node3D
## Milestone 1: one fight on the Hearthfield barley field.
## Run with `-- --autotest` (headless) to check the rules and auto-play the fight.

const Rules := preload("res://scripts/battle/rules.gd")
const BattleMapScript := preload("res://scripts/battle/battle_map.gd")
const UnitScript := preload("res://scripts/battle/unit.gd")
const CameraRigScript := preload("res://scripts/battle/camera_rig.gd")
const CreationCatalog := preload("res://scripts/ui/creation_catalog.gd")
const CreationScreen := preload("res://scripts/ui/character_creation.gd")

const COL_MOVE := Color(0.2, 0.5, 1.0, 0.6)
const COL_ATTACK := Color(1.0, 0.25, 0.2, 0.5)
const COL_HEAL := Color(0.3, 1.0, 0.4, 0.5)
const COL_SELF := Color(1.0, 1.0, 0.3, 0.5)

var map
var rig
var units: Array = []
var order: Array = []
var turn_index := -1
var round_no := 0
var current = null
var mode := "idle"             # idle, move, weapon, artis
var mode_arg := ""
var reach_cache: Dictionary = {}
var target_cache: Array = []
var over := false
var party_essence := 0
var auto := false
var rng := RandomNumberGenerator.new()
var _view_yaw := -1            # camera yaw index the unit sprites were last drawn for
var _hover_cell = null         # Vector2i under the mouse, or null

# UI
var ui_turn: Label
var ui_info: Label
var ui_buttons: HBoxContainer
var ui_log: RichTextLabel
var ui_banner: Label
var ui_tip: PanelContainer
var ui_tip_label: Label

func _ready() -> void:
	auto = "--autotest" in OS.get_cmdline_user_args()
	if auto:
		rng.seed = 7
	else:
		rng.randomize()
	_build_world()
	if auto:
		_run_autotest()
		return
	_build_ui()
	_log("[b]Hearthfield.[/b] Mosslings are chewing through the barley. Clear the field.")
	_run_turn(_advance())
	var args := OS.get_cmdline_user_args()
	if "--screenshot" in args:
		_screenshot(args[args.find("--screenshot") + 1] if args.size() > args.find("--screenshot") + 1 else "user://shot.png")

## Dev helper: `-- --screenshot path.png` saves one frame and quits.
## Add `--mode artis:tsuchi` (or weapon:id, move) and `--hover x,y` to capture a hover preview.
func _screenshot(path: String) -> void:
	var args := OS.get_cmdline_user_args()
	for _i in 10:
		await get_tree().process_frame
	if "--mode" in args:
		var m: PackedStringArray = args[args.find("--mode") + 1].split(":")
		_enter_mode(m[0], m[1] if m.size() > 1 else "")
	if "--hover" in args:
		var xy: PackedStringArray = args[args.find("--hover") + 1].split(",")
		var c := Vector2i(int(xy[0]), int(xy[1]))
		_on_hover(c)
		ui_tip.position = rig.camera.unproject_position(map.cell_center(c)) + Vector2(18, 18)
	for _i in 30:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path)
	print("saved " + path)
	get_tree().quit()

# =====================================================================
# World
# =====================================================================

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.72, 0.9)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.8, 0.85)
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.light_energy = 1.1
	add_child(sun)

	map = BattleMapScript.new()
	add_child(map)
	map.load_map("res://data/maps/hearthfield.json")

	rig = CameraRigScript.new()
	add_child(rig)
	rig.position = map.center()

	var md: Dictionary = map.map_data
	for i in md.party.size():
		var rid: String = md.party[i]
		var u = UnitScript.new()
		add_child(u)
		u.setup_from_race(rid, Data.races[rid])
		_place(u, Vector2i(int(md.players[i][0]), int(md.players[i][1])))
		units.append(u)
	var letters := "ABCDEFGH"
	var count := {}
	for en in md.enemies:
		var u = UnitScript.new()
		add_child(u)
		u.setup_from_monster(en.id, Data.monsters[en.id])
		count[en.id] = int(count.get(en.id, 0)) + 1
		u.display_name += " " + letters[count[en.id] - 1]
		u.refresh_label()
		_place(u, Vector2i(int(en.at[0]), int(en.at[1])))
		units.append(u)
	_load_art()
	for u in units:
		var foe = _nearest_foe(u)
		if foe != null:
			face(u, _center(foe, foe.cell))

## Swap the placeholder cards for sprites wherever art/characters has a body for the unit.
func _load_art() -> void:
	var cat = CreationCatalog.new({"sprite_folder": Data.view.get("sprite_folder", "res://art/characters"),
		"preview_animation": Data.view.get("animation", "idle"), "layers": ["body"]})
	for u in units:
		var bodies: Dictionary = cat.options.get(u.id, {}).get("body", {})
		if bodies.is_empty():
			continue
		var opt := String(Data.view.get("body_option", "01"))
		if not bodies.has(opt):
			opt = cat.option_ids(u.id, "body")[0]
		u.set_art(bodies[opt])

func _nearest_foe(u):
	var best = null
	var bd := 9999
	for t in units:
		if t.alive() and t.team != u.team:
			var d := unit_distance(u, u.cell, t)
			if d < bd:
				bd = d
				best = t
	return best

## Turn `u` toward a point on the grid (cell centers are at +0.5) and redraw its sprite.
func face(u, toward: Vector2) -> void:
	u.facing = Rules.face_toward(_center(u, u.cell), toward, u.facing)
	u.show_view(Rules.view_name(u.facing, rig.yaw()))

func _process(_delta: float) -> void:
	if rig and rig.yaw_index != _view_yaw:
		_view_yaw = rig.yaw_index
		for u in units:
			u.show_view(Rules.view_name(u.facing, rig.yaw()))

func _place(u, anchor: Vector2i) -> void:
	u.cell = anchor
	u.position = _anchor_pos(u, anchor)

func _anchor_pos(u, anchor: Vector2i) -> Vector3:
	var p := Vector3.ZERO
	var top := -INF
	for c in u.cells_at(anchor):
		p += Vector3(c.x + 0.5, 0, c.y + 0.5)
		top = max(top, map.top_y(c))
	p /= float(u.footprint * u.footprint)
	p.y = top
	return p

# =====================================================================
# Grid queries
# =====================================================================

func unit_at(c: Vector2i):
	for u in units:
		if u.alive() and c in u.cells():
			return u
	return null

## Height of a unit standing with its anchor at `anchor` (highest cell under it).
func foot_height(u, anchor: Vector2i) -> int:
	var h := 0
	for c in u.cells_at(anchor):
		h = max(h, map.height(c))
	return h

func unit_distance(a, a_anchor: Vector2i, b) -> int:
	var best := 9999
	for ca in a.cells_at(a_anchor):
		for cb in b.cells():
			best = min(best, Rules.grid_distance(ca, cb))
	return best

func _standable(u, anchor: Vector2i, allow_pass: bool) -> bool:
	var lo := 99
	var hi := -1
	var step: float = Rules.step_height(int(u.stats.agility), u.size)
	for c in u.cells_at(anchor):
		if not map.in_bounds(c) or map.terrain(c) == "r":
			return false
		var other = unit_at(c)
		if other != null and other != u:
			if not allow_pass or other.team != u.team:
				return false
		lo = min(lo, map.height(c))
		hi = max(hi, map.height(c))
	return hi - lo <= step

func _enter_cost(u, anchor: Vector2i) -> int:
	var cost := 1
	for c in u.cells_at(anchor):
		var t: String = map.terrain(c)
		if t == "s" or t == "d":
			cost = max(cost, int(Data.b("shallow_water_cost")))
	return cost

## Dijkstra over 4-neighbours. Returns {cell: cost} of places the unit may stop.
func reachable(u) -> Dictionary:
	var budget: int = u.move   # water slows by costing 2 per block (Mechanics.md, Water on the grid)
	var step: float = Rules.step_height(int(u.stats.agility), u.size)
	var dist := {u.cell: 0}
	var frontier := [u.cell]
	while frontier.size() > 0:
		# pop lowest cost
		var bi := 0
		for i in frontier.size():
			if dist[frontier[i]] < dist[frontier[bi]]:
				bi = i
		var cur: Vector2i = frontier[bi]
		frontier.remove_at(bi)
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: Vector2i = cur + d
			if not _standable(u, nx, true):
				continue
			if abs(foot_height(u, nx) - foot_height(u, cur)) > step:
				continue
			var nc: int = dist[cur] + _enter_cost(u, nx)
			if nc > budget:
				continue
			if not dist.has(nx) or nc < dist[nx]:
				dist[nx] = nc
				frontier.append(nx)
	var out := {}
	for c in dist.keys():
		if _standable(u, c, false):
			out[c] = dist[c]
	return out

## Deep water allows only light weapons (Mechanics.md, Water on the grid).
func weapon_usable(u, anchor: Vector2i, wid: String) -> bool:
	if _water_at(u, anchor) == "d" and String(Data.weapons[wid].get("size", "medium")) != "light":
		return false
	return true

## Can `u` standing at `anchor` hit `t` with weapon `wid`?
func can_weapon_hit(u, anchor: Vector2i, wid: String, t) -> bool:
	var w: Dictionary = Data.weapons[wid]
	if not weapon_usable(u, anchor, wid):
		return false
	var d := unit_distance(u, anchor, t)
	if d > u.sight:
		return false
	var ha := foot_height(u, anchor)
	var hd := foot_height(t, t.cell)
	if w.kind == "melee":
		return d <= int(w.range) and Rules.melee_height_ok(ha, hd, bool(w.get("polearm", false)))
	return d <= Rules.ranged_reach(int(w.range), ha, hd) and has_los(u, anchor, t)

# ---------- line of sight ----------

func _eye(u) -> float:
	if u.size == "large" or u.footprint > 1:
		return Data.b("eye_height_large")
	if u.size == "small":
		return Data.b("eye_height_small")
	return Data.b("eye_height")

func _center(u, anchor: Vector2i) -> Vector2:
	var half: float = (u.footprint - 1) * 0.5
	return Vector2(anchor.x + 0.5 + half, anchor.y + 0.5 + half)

## Terrain between two points blocks the line if it rises above it.
## Heights are in blocks; positions in cells (cell centers at +0.5). Units don't block.
func los_clear(a: Vector2, ha: float, b: Vector2, hb: float, skip: Array) -> bool:
	var steps := int(ceil(a.distance_to(b) * 4.0))
	for i in range(1, steps):
		var f := float(i) / steps
		var p := a.lerp(b, f)
		var c := Vector2i(int(floor(p.x)), int(floor(p.y)))
		if c in skip:
			continue
		var line_h: float = lerp(ha, hb, f)
		if map.height(c) > line_h:
			return false
	return true

## Walls and terrain block weapons at range and targeted Artis (Mechanics.md, Obstacles).
func has_los(u, anchor: Vector2i, t) -> bool:
	if unit_distance(u, anchor, t) <= 1:
		return true
	var skip: Array = u.cells_at(anchor) + t.cells()
	return los_clear(_center(u, anchor), foot_height(u, anchor) + _eye(u),
		_center(t, t.cell), foot_height(t, t.cell) + _eye(t) * 0.6, skip)

func weapon_targets(u, anchor: Vector2i, wid: String) -> Array:
	var out := []
	for t in units:
		if t.alive() and t.team != u.team and can_weapon_hit(u, anchor, wid, t):
			out.append(t)
	return out

func artis_targets(u, aid: String) -> Array:
	var a: Dictionary = Data.artis[aid]
	if a.element == "Fire" and _in_water(u) == "d":
		return []   # no Fire Artis in deep water
	var reach := Rules.artis_reach(int(a.reach), int(u.stats.mind), u.sight)
	var out := []
	for t in units:
		if not t.alive():
			continue
		var d := unit_distance(u, u.cell, t)
		if d > reach:
			continue
		if t != u and not has_los(u, u.cell, t):
			continue
		if a.target == "ally":
			if t.team == u.team and t.hp < t.max_hp:
				out.append(t)
		elif t.team != u.team:
			out.append(t)   # no flyers in milestone 1, so "ground" hits everyone
	return out

# =====================================================================
# Actions
# =====================================================================

func do_move(u, dest: Vector2i) -> void:
	var from := _center(u, u.cell)
	u.cell = dest
	u.facing = Rules.face_toward(from, _center(u, dest), u.facing)
	u.show_view(Rules.view_name(u.facing, rig.yaw()))
	u.moved = true
	var p := _anchor_pos(u, dest)
	if auto:
		u.position = p
	else:
		var tw := create_tween()
		tw.tween_property(u, "position", p, 0.3)

## Swift: swap to another carried weapon (Mechanics.md, Turn structure).
func do_swap(u, idx: int) -> void:
	if u.swift_left <= 0 or idx == u.equipped or idx >= u.weapons.size():
		return
	u.swift_left -= 1
	u.equipped = idx
	_log("%s switches to %s." % [u.display_name, Data.weapons[u.weapon_id()].name])

## Swift: drink a potion (Items.md: restores 25 Hit Points).
func do_potion(u) -> void:
	if u.swift_left <= 0 or u.potions <= 0:
		return
	u.swift_left -= 1
	u.potions -= 1
	var heal: int = min(int(Data.b("potion_heal")), u.max_hp - u.hp)
	u.hp += heal
	u.refresh_label()
	_log("%s drinks a Potion: +%d HP." % [u.display_name, heal])
	_float(u, "+%d" % heal, Color(0.4, 1, 0.4))

func do_weapon(u, wid: String, t) -> void:
	var w: Dictionary = Data.weapons[wid]
	u.acted = true
	face(u, _center(t, t.cell))
	var chance := Rules.hit_chance(float(u.stats.get("accuracy", 0)), float(t.stats.get("evasion", 0)))
	if rng.randi_range(1, 100) > chance:
		_log("%s swings at %s with %s, and misses. (%d%% to hit)" % [u.display_name, t.display_name, w.name, chance])
		_float(t, "Miss", Color.WHITE)
		return
	var raw := Rules.weapon_damage(float(w.du), int(u.stats.body))
	var crit := rng.randf() * 100.0 < Rules.crit_chance(float(w.crit_pct), int(u.stats.agility))
	if crit:
		raw *= float(w.crit_mult)   # x material tier; tier 1 = x1 in the slice
	var res := Rules.apply_target(raw, String(w.type), t.target_info())
	_apply_amount(u, t, int(res.amount), String(w.type), String(res.relation), w.name, crit)

func do_artis(u, aid: String, t) -> void:
	var a: Dictionary = Data.artis[aid]
	u.acted = true
	u.artis_uses[aid] = int(u.artis_uses[aid]) - 1
	if t != u:
		face(u, _center(t, t.cell))
	if a.effect == "heal":
		var amount := int(round(t.max_hp * float(a.heal_pct) / 100.0))
		t.hp = min(t.max_hp, t.hp + amount)
		t.refresh_label()
		_log("%s casts %s on %s: +%d HP." % [u.display_name, a.name, t.display_name, amount])
		_float(t, "+%d" % amount, Color(0.4, 1, 0.4))
		return
	# Targeted Artis at enemies roll to hit like weapons (Mechanics.md, Hitting). Area Artis always land.
	if String(a.get("area", "")) == "":
		var chance := Rules.hit_chance(float(u.stats.get("accuracy", 0)), float(t.stats.get("evasion", 0)))
		if rng.randi_range(1, 100) > chance:
			_log("%s casts %s at %s, and misses. (%d%% to hit)" % [u.display_name, a.name, t.display_name, chance])
			_float(t, "Miss", Color.WHITE)
			return
	var raw := Rules.artis_damage(float(a.du), int(u.stats.soul))
	if a.element == "Fire" and _in_water(u) == "s":
		raw *= 1.0 - Data.b("shallow_fire_penalty")   # Fire cast from shallow water: -25%
	var res := Rules.apply_target(raw, String(a.element), t.target_info())
	_apply_amount(u, t, int(res.amount), String(a.element), String(res.relation), a.name, false)
	if a.effect == "damage_bind" and t.alive() and int(res.amount) > 0:
		t.bound_turns = int(a.bind_turns)
		_log("%s is bound by roots and can't move next turn." % t.display_name)

func _apply_amount(u, t, amount: int, dtype: String, relation: String, what: String, crit: bool) -> void:
	var tag := ""
	match relation:
		"weak": tag = " [color=orange](weak!)[/color]"
		"resists": tag = " (resisted)"
		"immune": tag = " (immune)"
	if crit:
		tag += " [color=yellow]Critical![/color]"
	if amount < 0:
		var heal: int = -amount
		t.hp = min(t.max_hp, t.hp + heal)
		_log("%s uses %s on %s, who absorbs it: +%d HP." % [u.display_name, what, t.display_name, heal])
		_float(t, "+%d" % heal, Color(0.4, 1, 0.4))
	else:
		t.hp = max(0, t.hp - amount)
		_log("%s uses %s on %s: %d %s damage%s." % [u.display_name, what, t.display_name, amount, dtype, tag])
		_float(t, str(amount) if amount > 0 else "0", Color(1, 0.9, 0.3) if crit else Color(1, 0.5, 0.4))
	t.refresh_label()
	if not t.alive():
		_on_death(u, t)

func _on_death(killer, t) -> void:
	_log("[b]%s falls.[/b]" % t.display_name)
	if t.team == "enemy":
		party_essence += t.essence
		_log("+%d Essence." % t.essence)
	if auto:
		t.visible = false
	else:
		var tw := create_tween()
		tw.tween_property(t, "scale", Vector3(1, 0.01, 1), 0.35)
		tw.tween_callback(func(): t.visible = false)

# =====================================================================
# Turn flow
# =====================================================================

func _build_order() -> void:
	order = units.filter(func(u): return u.alive())
	order.sort_custom(func(a, b):
		if int(a.stats.mind) != int(b.stats.mind):
			return int(a.stats.mind) > int(b.stats.mind)
		if a.tier != b.tier:
			return a.tier > b.tier
		return a.team == "enemy" and b.team != "enemy")

func _advance():
	for _i in 200:
		turn_index += 1
		if turn_index >= order.size() or order.is_empty():
			round_no += 1
			_build_order()
			turn_index = 0
			_log("[color=gray]— Round %d —[/color]" % round_no)
		var u = order[turn_index]
		if u.alive():
			return u
	return null

func _in_water(u) -> String:
	return _water_at(u, u.cell)

## Deepest water under a unit standing at `anchor`: "d", "s" or "".
func _water_at(u, anchor: Vector2i) -> String:
	var w := ""
	for c in u.cells_at(anchor):
		var t: String = map.terrain(c)
		if t == "d":
			return "d"
		if t == "s":
			w = "s"
	return w

func _start_turn(u) -> void:
	current = u
	# Deep water: 3 turns of breath, then 10% of max HP per turn (Mechanics.md)
	if _in_water(u) == "d":
		u.turns_in_deep += 1
		if u.turns_in_deep > int(Data.b("breath_turns")):
			var loss := int(round(u.max_hp * Data.b("drown_pct")))
			u.hp = max(0, u.hp - loss)
			u.refresh_label()
			_log("%s is drowning: -%d HP." % [u.display_name, loss])
			if not u.alive():
				_on_death(null, u)
				return
	else:
		u.turns_in_deep = 0
	u.moved = false
	u.acted = false
	u.swift_left = Rules.swift_actions(int(u.stats.agility))
	if u.bound_turns > 0:
		u.bound_turns -= 1
		u.moved = true
		_log("%s is bound and can't move." % u.display_name)
	for x in units:
		x.set_selected(x == u)

func _run_turn(u) -> void:
	if u == null or over:
		return
	_start_turn(u)
	if not u.alive():
		_finish_turn()
		return
	_refresh_ui()
	if u.team == "enemy":
		await get_tree().create_timer(0.45).timeout
		ai_take_turn(u)
		await get_tree().create_timer(0.45).timeout
		_finish_turn()
	else:
		if not u.moved:
			_enter_mode("move", "")

func _finish_turn() -> void:
	map.clear_highlights()
	mode = "idle"
	_refresh_hover()
	if _check_over():
		return
	_run_turn(_advance())

func _check_over() -> bool:
	var players := units.filter(func(u): return u.team == "player" and u.alive())
	var enemies := units.filter(func(u): return u.team == "enemy" and u.alive())
	if enemies.is_empty():
		over = true
		_log("[b][color=lime]Victory.[/color][/b] The barley is safe. Essence gained: %d." % party_essence)
		_banner("Victory\nEssence +%d" % party_essence)
	elif players.is_empty():
		over = true
		_log("[b][color=red]Defeat.[/color][/b]")
		_banner("Defeat")
	return over

# =====================================================================
# AI (enemies, and both sides in autotest)
# =====================================================================

func ai_take_turn(u) -> void:
	var foes := units.filter(func(t): return t.alive() and t.team != u.team)
	if foes.is_empty():
		return
	if u.hp < u.max_hp * 0.3 and u.potions > 0 and u.swift_left > 0:
		do_potion(u)
	# Heal first if an ally is hurt badly and we can.
	for aid in u.artis_uses.keys():
		if Data.artis[aid].effect == "heal" and int(u.artis_uses[aid]) > 0:
			for t in artis_targets(u, aid):
				if t.hp < t.max_hp * 0.5:
					do_artis(u, aid, t)
					return
	var target = null
	var best := 9999
	for t in foes:
		var d := unit_distance(u, u.cell, t)
		if d <= u.sight and d < best:
			best = d
			target = t
	if target == null:
		_log("%s doesn't notice anyone." % u.display_name)
		return
	if _ai_try_attack(u, target):
		return
	if not u.moved:
		var spots := reachable(u)
		var best_cell: Vector2i = u.cell
		var best_score := 99999.0
		for c in spots.keys():
			var score: float = unit_distance(u, c, target)
			for wid in u.weapons:
				if can_weapon_hit(u, c, wid, target):
					score -= 1000.0 + (Data.weapons[wid].range if Data.weapons[wid].kind == "ranged" else 0)
					break
			score += spots[c] * 0.01
			if score < best_score:
				best_score = score
				best_cell = c
		if best_cell != u.cell:
			do_move(u, best_cell)
	_ai_try_attack(u, target)

func _ai_try_attack(u, target) -> bool:
	# Damaging Artis first if it is strong against the target.
	for aid in u.artis_uses.keys():
		var a: Dictionary = Data.artis[aid]
		if a.effect != "heal" and int(u.artis_uses[aid]) > 0 and target in artis_targets(u, aid):
			var rel: String = Rules.matchup(String(a.element), target.target_info()).relation
			if rel == "weak" or rel == "neutral":
				do_artis(u, aid, target)
				return true
	if can_weapon_hit(u, u.cell, u.weapon_id(), target):
		do_weapon(u, u.weapon_id(), target)
		return true
	if u.swift_left > 0:
		for i in u.weapons.size():
			if i != u.equipped and can_weapon_hit(u, u.cell, u.weapons[i], target):
				do_swap(u, i)
				do_weapon(u, u.weapon_id(), target)
				return true
	return false

# =====================================================================
# Player input
# =====================================================================

func _enter_mode(m: String, arg: String) -> void:
	mode = m
	mode_arg = arg
	map.clear_highlights()
	target_cache.clear()
	var u = current
	match m:
		"move":
			reach_cache = reachable(u)
			map.highlight(reach_cache.keys(), COL_MOVE)
		"weapon":
			target_cache = weapon_targets(u, u.cell, arg)
			_highlight_units(target_cache, COL_ATTACK)
		"artis":
			target_cache = artis_targets(u, arg)
			_highlight_units(target_cache, COL_HEAL if Data.artis[arg].effect == "heal" else COL_ATTACK)
	_refresh_ui()
	_refresh_hover()

func _highlight_units(list: Array, col: Color) -> void:
	var cells := []
	for t in list:
		cells.append_array(t.cells())
	map.highlight(cells, col)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and not auto:
		var c = _pick_cell(e.position)
		if c != _hover_cell:
			_on_hover(c)
		if ui_tip:
			var vp := get_viewport().get_visible_rect().size
			var at: Vector2 = e.position + Vector2(18, 18)
			ui_tip.position = Vector2(min(at.x, vp.x - ui_tip.size.x - 4), min(at.y, vp.y - ui_tip.size.y - 4))
		return
	if over or current == null or current.team != "player":
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_RIGHT:
			_enter_mode("idle", "")
		elif e.button_index == MOUSE_BUTTON_LEFT:
			var c = _pick_cell(e.position)
			if c != null:
				_on_cell_clicked(c)
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE:
		_finish_turn()

func _pick_cell(screen_pos: Vector2):
	var cam: Camera3D = rig.camera
	var from := cam.project_ray_origin(screen_pos)
	var dir := cam.project_ray_normal(screen_pos)
	var best = null
	var best_d := INF
	for c in map.grid.keys():
		var top: float = map.top_y(c)
		var box := AABB(Vector3(c.x, 0, c.y), Vector3(1, top, 1))
		var hit = box.intersects_ray(from, dir)
		if hit != null:
			var d := from.distance_to(hit)
			if d < best_d:
				best_d = d
				best = c
	return best

func _on_cell_clicked(c: Vector2i) -> void:
	var u = current
	match mode:
		"move":
			if reach_cache.has(c) and c != u.cell:
				do_move(u, c)
				_enter_mode("idle", "")
				if u.acted:
					await get_tree().create_timer(0.4).timeout
					_finish_turn()
		"weapon", "artis":
			var t = unit_at(c)
			if t != null and t in target_cache:
				if mode == "weapon":
					do_weapon(u, mode_arg, t)
				else:
					do_artis(u, mode_arg, t)
				_enter_mode("idle", "")
				if _check_over():
					return
				if u.moved:
					await get_tree().create_timer(0.5).timeout
					_finish_turn()
		_:
			var t = unit_at(c)
			if t != null:
				_show_unit(t)

# =====================================================================
# UI (placeholder, built in code)
# =====================================================================

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(340, 0)
	root.add_child(panel)
	var vb := VBoxContainer.new()
	panel.add_child(vb)
	ui_turn = Label.new()
	ui_turn.add_theme_font_size_override("font_size", 20)
	vb.add_child(ui_turn)
	ui_info = Label.new()
	ui_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(ui_info)

	ui_buttons = HBoxContainer.new()
	ui_buttons.position = Vector2(12, 630)
	root.add_child(ui_buttons)

	var logp := PanelContainer.new()
	logp.position = Vector2(900, 12)
	logp.size = Vector2(368, 240)
	logp.modulate = Color(1, 1, 1, 0.9)
	root.add_child(logp)
	ui_log = RichTextLabel.new()
	ui_log.bbcode_enabled = true
	ui_log.scroll_following = true
	ui_log.custom_minimum_size = Vector2(360, 230)
	logp.add_child(ui_log)

	var help := Label.new()
	help.text = "Hover to preview   Q / E turn view   T top-down   Wheel zoom   Right-click cancel   Space end turn"
	help.position = Vector2(12, 690)
	help.modulate = Color(1, 1, 1, 0.75)
	root.add_child(help)

	ui_banner = Label.new()
	ui_banner.add_theme_font_size_override("font_size", 56)
	ui_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_banner.position = Vector2(340, 260)
	ui_banner.size = Vector2(600, 200)
	ui_banner.visible = false
	root.add_child(ui_banner)

	ui_tip = PanelContainer.new()
	ui_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_tip.visible = false
	root.add_child(ui_tip)
	ui_tip_label = Label.new()
	ui_tip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_tip.add_child(ui_tip_label)

func _refresh_ui() -> void:
	if auto or ui_turn == null:
		return
	var u = current
	if u == null:
		return
	ui_turn.text = "Round %d · %s's turn" % [round_no, u.display_name]
	_show_unit(u)
	for ch in ui_buttons.get_children():
		ch.queue_free()
	if u.team != "player" or over:
		return
	_add_button("Move", not u.moved, func(): _enter_mode("move", ""))
	var wid: String = u.weapon_id()
	var w: Dictionary = Data.weapons[wid]
	var n := weapon_targets(u, u.cell, wid).size()
	_add_button("Attack: %s (%d)" % [w.name, n], not u.acted and n > 0, func(): _enter_mode("weapon", wid))
	for i in u.weapons.size():
		if i != u.equipped:
			var idx: int = i
			_add_button("Swap: %s" % Data.weapons[u.weapons[i]].name, u.swift_left > 0,
				func(): do_swap(u, idx); _refresh_ui())
	if u.potions > 0:
		_add_button("Potion ×%d" % u.potions, u.swift_left > 0 and u.hp < u.max_hp,
			func(): do_potion(u); _refresh_ui())
	for aid in u.artis_uses.keys():
		var a: Dictionary = Data.artis[aid]
		var left: int = u.artis_uses[aid]
		_add_button("%s ×%d" % [a.name, left], not u.acted and left > 0 and artis_targets(u, aid).size() > 0,
			func(): _enter_mode("artis", aid))
	_add_button("End turn", true, func(): _finish_turn())

func _add_button(text: String, enabled: bool, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(110, 40)
	b.pressed.connect(cb)
	ui_buttons.add_child(b)

func _show_unit(u) -> void:
	if ui_info == null:
		return
	var s: Dictionary = u.stats
	var lines := []
	lines.append("%s  (%s)" % [u.display_name, "ally" if u.team == "player" else "enemy"])
	lines.append("HP %d / %d   Movement %d   Sight %d" % [u.hp, u.max_hp, u.move, u.sight])
	if u.weapons.size() > 0:
		lines.append("Weapon: %s   Swift actions left: %d" % [Data.weapons[u.weapon_id()].name, u.swift_left])
	lines.append("Mind %d  Body %d  Agility %d  Soul %d" % [int(s.mind), int(s.body), int(s.agility), int(s.soul)])
	if String(s.get("element", "")) != "":
		lines.append("Element: %s" % s.element)
	var ph: Dictionary = s.get("physical", {})
	if not ph.is_empty():
		var parts := []
		for k in ph.keys():
			parts.append("%s %s" % [k, ph[k]])
		lines.append(", ".join(parts))
	if mode == "weapon" or mode == "artis":
		lines.append("")
		for t in target_cache:
			lines.append("→ " + _preview(current, t))
	ui_info.text = "\n".join(lines)

func _preview(u, t) -> String:
	var p := preview_numbers(u, t, mode, mode_arg)
	if p.heal:
		return "%s: +%d HP" % [t.display_name, -int(p.amount)]
	return "%s: %d%% to hit, %s" % [t.display_name, int(p.hit), _amount_text(p)]

## What an attack would do, without rolling: {hit, amount (negative = heals), dtype,
## relation, crit, heal}. Uses the same formulas as do_weapon / do_artis.
func preview_numbers(u, t, kind: String, arg: String) -> Dictionary:
	if kind == "weapon":
		var w: Dictionary = Data.weapons[arg]
		var res := Rules.apply_target(Rules.weapon_damage(float(w.du), int(u.stats.body)), String(w.type), t.target_info())
		return {"hit": Rules.hit_chance(float(u.stats.get("accuracy", 0)), float(t.stats.get("evasion", 0))),
			"amount": int(res.amount), "dtype": String(w.type), "relation": String(res.relation),
			"crit": Rules.crit_chance(float(w.crit_pct), int(u.stats.agility)), "heal": false}
	var a: Dictionary = Data.artis[arg]
	if a.effect == "heal":
		return {"hit": 100, "amount": -int(round(t.max_hp * float(a.heal_pct) / 100.0)), "dtype": "",
			"relation": "", "crit": 0.0, "heal": true}
	var raw := Rules.artis_damage(float(a.du), int(u.stats.soul))
	if a.element == "Fire" and _in_water(u) == "s":
		raw *= 1.0 - Data.b("shallow_fire_penalty")
	var res2 := Rules.apply_target(raw, String(a.element), t.target_info())
	var hit := 100 if String(a.get("area", "")) != "" else Rules.hit_chance(float(u.stats.get("accuracy", 0)), float(t.stats.get("evasion", 0)))
	return {"hit": hit, "amount": int(res2.amount), "dtype": String(a.element), "relation": String(res2.relation),
		"crit": 0.0, "heal": false}

func _amount_text(p: Dictionary) -> String:
	var amount := int(p.amount)
	if amount < 0:
		return "absorbed: heals %d" % -amount
	var tag := ""
	match String(p.relation):
		"weak": tag = " (weak!)"
		"resists": tag = " (resisted)"
		"immune": tag = " (immune)"
	return "%d %s Damage%s" % [amount, p.dtype, tag]

# ---------- hover preview ----------

## Text for the hover box over cell `c`, and the cells to mark. Pure read, no changes.
## {text, cells: [[cells, color]]}
func hover_info(c: Vector2i) -> Dictionary:
	var marks := []
	var lines := []
	var t = unit_at(c)
	var u = current
	var my_turn: bool = u != null and u.team == "player" and not over and not auto
	if (my_turn or auto) and (mode == "weapon" or mode == "artis") and t != null:
		if t in target_cache:
			var p := preview_numbers(u, t, mode, mode_arg)
			lines.append("%s   HP %d / %d" % [t.display_name, t.hp, t.max_hp])
			if p.heal:
				lines.append("+%d HP  →  %d / %d" % [-int(p.amount), min(t.max_hp, t.hp - int(p.amount)), t.max_hp])
			else:
				lines.append("%d%% to hit · %s" % [int(p.hit), _amount_text(p)])
				if float(p.crit) > 0.0:
					lines.append("Critical %d%%" % int(round(float(p.crit))))
				if int(p.amount) >= t.hp:
					lines.append("Defeats it on a hit")
				elif int(p.amount) > 0:
					lines.append("HP after a hit: %d" % (t.hp - int(p.amount)))
		else:
			lines.append("%s: out of reach" % t.display_name)
		return {"text": "\n".join(lines), "cells": marks}
	if (my_turn or auto) and mode == "move" and reach_cache.has(c) and c != u.cell:
		lines.append("Move here: %d of %d movement" % [int(reach_cache[c]), u.move])
		if not u.acted and u.weapons.size() > 0:
			var hits := weapon_targets(u, c, u.weapon_id())
			if hits.is_empty():
				lines.append("No one in reach of your %s from here" % Data.weapons[u.weapon_id()].name)
			else:
				var names := []
				for h in hits:
					names.append(h.display_name)
					marks.append([h.cells(), COL_ATTACK])
				lines.append("%s reaches: %s" % [Data.weapons[u.weapon_id()].name, ", ".join(names)])
		return {"text": "\n".join(lines), "cells": marks}
	if t != null:
		lines.append("%s   HP %d / %d" % [t.display_name, t.hp, t.max_hp])
		lines.append("Movement %d" % t.move)
		if t != u:
			marks.append([reachable(t).keys(), Color.html(String(Data.view.get("hover_range_color", "#ffffff40")))])
		if my_turn and t.team != u.team and not u.acted and u.weapons.size() > 0:
			var wid: String = u.weapon_id()
			if can_weapon_hit(u, u.cell, wid, t):
				var p2 := preview_numbers(u, t, "weapon", wid)
				lines.append("%s: %d%% to hit · %s" % [Data.weapons[wid].name, int(p2.hit), _amount_text(p2)])
		return {"text": "\n".join(lines), "cells": marks}
	var names2 := {".": "Field", "s": "Shallow water", "d": "Deep water", "r": "Rock"}
	lines.append("%s · Height %d" % [names2.get(map.terrain(c), "Field"), map.height(c)])
	return {"text": "\n".join(lines), "cells": marks}

func _on_hover(c) -> void:
	_hover_cell = c
	_refresh_hover()

func _refresh_hover() -> void:
	if map == null:
		return
	map.clear_hover()
	if ui_tip == null:
		return
	if _hover_cell == null or over:
		ui_tip.visible = false
		return
	var info := hover_info(_hover_cell)
	for m in info.cells:
		map.hover(m[0], m[1])
	map.hover([_hover_cell], Color.html(String(Data.view.get("hover_cell_color", "#fff27a99"))))
	ui_tip_label.text = info.text
	ui_tip.visible = info.text != ""
	ui_tip.reset_size()

func _log(text: String) -> void:
	if auto:
		var plain := RegEx.create_from_string("\\[[^\\]]*\\]").sub(text, "", true)
		print(plain)
	elif ui_log:
		ui_log.append_text(text + "\n")

func _banner(text: String) -> void:
	if ui_banner:
		ui_banner.text = text
		ui_banner.visible = true

func _float(t, text: String, col: Color) -> void:
	if auto:
		return
	var l := Label3D.new()
	l.text = text
	l.modulate = col
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.01
	l.outline_size = 10
	add_child(l)
	l.global_position = t.global_position + Vector3(0, 1.6, 0)
	var tw := create_tween()
	tw.tween_property(l, "global_position", l.global_position + Vector3(0, 0.8, 0), 0.8)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(l.queue_free)

# =====================================================================
# Autotest
# =====================================================================

func _check(name: String, got, want) -> bool:
	var ok: bool = (abs(float(got) - float(want)) < 0.01) if (typeof(got) in [TYPE_INT, TYPE_FLOAT]) else (got == want)
	print("%s  %s: got %s, want %s" % ["PASS" if ok else "FAIL", name, str(got), str(want)])
	return ok

func _run_autotest() -> void:
	print("== Rules ==")
	var ok := true
	ok = _check("distance straight 5", Rules.grid_distance(Vector2i(0, 0), Vector2i(5, 0)), 5) and ok
	ok = _check("distance diagonal 4x4", Rules.grid_distance(Vector2i(0, 0), Vector2i(4, 4)), 6) and ok
	ok = _check("hit 75 base", Rules.hit_chance(0, 0), 75) and ok
	ok = _check("hit clamp 95", Rules.hit_chance(50, 0), 95) and ok
	ok = _check("hit clamp 5", Rules.hit_chance(0, 90), 5) and ok
	ok = _check("Ember 10 DU, Soul 0 = 100", Rules.artis_damage(10, 0), 100) and ok
	ok = _check("Ember, Agni Soul 40 = 120", Rules.artis_damage(10, 40), 120) and ok
	ok = _check("Body cap +70%", Rules.weapon_damage(10, 500), 170) and ok
	ok = _check("Human HP", units[0].max_hp, 280) and ok
	ok = _check("Omoj HP", units[1].max_hp, 770) and ok
	ok = _check("Agni HP", units[2].max_hp, 300) and ok
	ok = _check("Ventus HP", units[3].max_hp, 210) and ok
	ok = _check("Human movement", units[0].move, 8) and ok
	ok = _check("Omoj movement", units[1].move, 5) and ok
	ok = _check("Agni movement", units[2].move, 8) and ok
	ok = _check("Ventus movement", units[3].move, 14) and ok
	ok = _check("Omoj step height", Rules.step_height(20, "large"), 3) and ok
	var bloom := {"element": "Bloom", "physical": {"Slashing": "weak"}, "defense": 0}
	ok = _check("Fire vs Bloom", Rules.matchup("Fire", bloom).relation, "weak") and ok
	ok = _check("Water vs Bloom absorbs", Rules.matchup("Water", bloom).relation, "absorbs") and ok
	ok = _check("Slashing vs Mossling", Rules.matchup("Slashing", bloom).relation, "weak") and ok
	var omoj := {"element": "Earth", "physical": {"Slashing": "immune", "Piercing": "immune", "Bludgeon": "weak"}}
	ok = _check("Slashing vs Omoj", Rules.matchup("Slashing", omoj).relation, "immune") and ok
	ok = _check("Air vs Omoj (Earth immune)", Rules.matchup("Air", omoj).relation, "immune") and ok
	var agni := {"element": "Fire", "absorb_own_full": true, "physical": {}}
	ok = _check("Fire vs Agni absorbs fully", Rules.matchup("Fire", agni).mult, -1.0) and ok
	ok = _check("Melee across 2 blocks blocked", Rules.melee_height_ok(3, 1, false), false) and ok
	ok = _check("Spear across 2 blocks ok", Rules.melee_height_ok(3, 1, true), true) and ok
	ok = _check("Bow from 2 above: 30+2", Rules.ranged_reach(30, 3, 1), 32) and ok
	var r := reachable(units[0])
	ok = _check("Human can move", r.size() > 1, true) and ok
	ok = _check("Swift actions at 25 Agility", Rules.swift_actions(25), 1) and ok
	ok = _check("Swift actions at 100 Agility", Rules.swift_actions(100), 2) and ok
	ok = _check("Hill blocks sight (row 5)", los_clear(Vector2(4.5, 5.5), 1.5, Vector2(15.5, 5.5), 0.9, []), false) and ok
	ok = _check("Open field is clear (row 14)", los_clear(Vector2(1.5, 14.5), 1.5, Vector2(14.5, 14.5), 0.9, []), true) and ok
	ok = _check("From the hilltop you see over", los_clear(Vector2(11.5, 5.5), 5.5, Vector2(2.5, 5.5), 0.9, [Vector2i(11, 5)]), true) and ok
	var pond := Vector2i(3, 10)
	ok = _check("Longsword unusable in deep water", weapon_usable(units[0], pond, "longsword"), false) and ok
	ok = _check("Short sword usable in deep water", weapon_usable(units[3], pond, "short_sword"), true) and ok

	print("== Character creation ==")
	ok = _check_creation() and ok

	print("== Facing and hover preview ==")
	ok = _check_facing() and ok

	print("== Auto battle (both sides AI) ==")
	var turns := 0
	while not over and turns < 400:
		var u = _advance()
		if u == null:
			break
		_start_turn(u)
		if u.alive():
			ai_take_turn(u)
		_check_over()
		turns += 1
	print("Turns: %d  Rounds: %d  Over: %s" % [turns, round_no, str(over)])
	for u in units:
		print("  %s  %d/%d at %s" % [u.display_name, u.hp, u.max_hp, str(u.cell)])
	ok = _check("battle ended", over, true) and ok
	print("AUTOTEST " + ("OK" if ok else "FAILED"))
	get_tree().quit(0 if ok else 1)

func _check_creation() -> bool:
	var ok := true
	var p: Dictionary = CreationCatalog.parse_name("ventus_body_02_idle_front_right.png")
	ok = _check("Sprite name parses option", String(p.get("option", "")), "02") and ok
	ok = _check("Sprite name parses facing", String(p.get("facing", "")), "front_right") and ok
	ok = _check("Exported .import name parses", CreationCatalog.parse_name("omoj_body_01_idle_south.png.import").is_empty(), false) and ok
	ok = _check("Old-style name is ignored", CreationCatalog.parse_name("human_idle_south.png").is_empty(), true) and ok
	ok = _check("12 races to pick from", Data.creation.get("races", []).size(), 12) and ok
	var cat = CreationCatalog.new(Data.creation)
	ok = _check("Quercus body 01 found", cat.option_ids("quercus", "body"), ["01"]) and ok
	ok = _check("Ventus has 2 bodies", cat.option_ids("ventus", "body").size(), 2) and ok
	ok = _check("Human turns 4 ways", cat.facings("human").size(), 4) and ok
	ok = _check("Front-right-only sprite also mirrors", cat.facings("kaze").size(), 2) and ok
	ok = _check("Elf has no art yet", cat.has_art("elf"), false) and ok
	var cc = CreationScreen.new()
	add_child(cc)
	for r in Data.creation.races:
		cc.select_race(String(r.id))
		cc.turn(1)
		cc.step_option("body", 1)
	cc.select_race("ventus")
	cc.step_option("body", 1)
	ok = _check("Screen steps to Ventus body 02", String(cc.choice.get("body", "")), "02") and ok
	cc.select_race("kaze")
	cc.step_color(1)
	ok = _check("Kaze Sapphire hue", is_equal_approx(cc.current_hue(), 0.17), true) and ok
	ok = _check("No name, no save", cc.confirm(), false) and ok
	cc.name_edit.text = "Test"
	ok = _check("Named character saves", cc.confirm(), true) and ok
	cc.select_race("elf")
	ok = _check("Race without art can't be saved", cc.confirm(), false) and ok
	cc.queue_free()
	return ok

func _check_facing() -> bool:
	var ok := true
	ok = _check("Faces mostly-east target", Rules.face_toward(Vector2(0, 0), Vector2(3, 1), Vector2i(0, 1)), Vector2i(1, 0)) and ok
	ok = _check("Faces mostly-north target", Rules.face_toward(Vector2(0, 0), Vector2(1, -3), Vector2i(1, 0)), Vector2i(0, -1)) and ok
	ok = _check("Exact diagonal keeps facing", Rules.face_toward(Vector2(0, 0), Vector2(1, 1), Vector2i(0, 1)), Vector2i(0, 1)) and ok
	ok = _check("Exact diagonal else takes x", Rules.face_toward(Vector2(0, 0), Vector2(1, 1), Vector2i(-1, 0)), Vector2i(1, 0)) and ok
	var y0 := deg_to_rad(45.0)
	ok = _check("+x seen front-right", Rules.view_name(Vector2i(1, 0), y0), "front_right") and ok
	ok = _check("+y seen front-left", Rules.view_name(Vector2i(0, 1), y0), "front_left") and ok
	ok = _check("-x seen back-left", Rules.view_name(Vector2i(-1, 0), y0), "back_left") and ok
	ok = _check("-y seen back-right", Rules.view_name(Vector2i(0, -1), y0), "back_right") and ok
	ok = _check("Turning the camera turns the view", Rules.view_name(Vector2i(1, 0), deg_to_rad(135.0)), "front_left") and ok
	var human: Dictionary = units[0].art
	var omoj: Dictionary = units[1].art
	ok = _check("Human front-right uses east", String(Rules.sprite_for_view(human, "front_right").get("path", "")).get_file(), "human_body_01_idle_east.png") and ok
	ok = _check("Human front-left uses west", String(Rules.sprite_for_view(human, "front_left").get("path", "")).get_file(), "human_body_01_idle_west.png") and ok
	ok = _check("Human from behind uses north", String(Rules.sprite_for_view(human, "back_left").get("path", "")).get_file(), "human_body_01_idle_north.png") and ok
	ok = _check("Omoj front-left mirrors front-right", Rules.sprite_for_view(omoj, "front_left").get("mirror", false), true) and ok
	ok = _check("Omoj from behind still shows", String(Rules.sprite_for_view(omoj, "back_right").get("path", "")).get_file(), "omoj_body_01_idle_front_right.png") and ok
	ok = _check("Sprout keeps its card (no art)", units[4].shown_sprite(), "") and ok
	var h = units[0]
	var keep: Vector2i = h.facing
	face(h, _center(h, h.cell) + Vector2(-3, 0))
	ok = _check("Human turns west", h.facing, Vector2i(-1, 0)) and ok
	ok = _check("Human shows its back", h.shown_sprite(), "human_body_01_idle_north.png") and ok
	face(h, _center(h, h.cell) + Vector2(3, 0))
	ok = _check("Human turns east, shows profile", h.shown_sprite(), "human_body_01_idle_east.png") and ok
	h.facing = keep
	h.show_view(Rules.view_name(keep, rig.yaw()))
	# Preview numbers match the attack formulas: Agni's Ember on a Sprout is 120 x 1.5 (Fire vs Bloom).
	var agni = units[2]
	var sprout = units[4]
	var p := preview_numbers(agni, sprout, "artis", "ember")
	ok = _check("Ember preview Damage", p.amount, 180) and ok
	ok = _check("Ember preview is weak", p.relation, "weak") and ok
	ok = _check("Ember preview hit chance", p.hit, Rules.hit_chance(float(agni.stats.accuracy), float(sprout.stats.evasion))) and ok
	ok = _check("Empty block shows terrain", String(hover_info(Vector2i(0, 15)).text).contains("Height"), true) and ok
	ok = _check("Hovering an enemy shows its range", hover_info(sprout.cell).cells.size() > 0, true) and ok
	current = h
	_enter_mode("move", "")
	var spot = null
	for c in reach_cache.keys():
		if c != h.cell:
			spot = c
			break
	ok = _check("Hovering a reachable block previews the move", String(hover_info(spot).text).begins_with("Move here"), true) and ok
	_enter_mode("idle", "")
	current = null
	return ok
