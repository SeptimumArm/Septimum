extends RefCounted
## Combat formulas from Stats.md and Mechanics.md. Pure functions, no scene access.
## Every constant comes from data/balance.json through the Data autoload.

const ELEMENTAL := ["Fire", "Water", "Air", "Earth", "Plasma", "Metal", "Blood", "Poison", "Storm", "Bloom", "Light", "Darkness"]
const PHYSICAL := ["Slashing", "Piercing", "Bludgeon"]

# ---------- distance ----------

## Diagonals alternate 1 and 2: d = max + floor(min / 2).
static func grid_distance(a: Vector2i, b: Vector2i) -> int:
	var dx: int = abs(a.x - b.x)
	var dy: int = abs(a.y - b.y)
	return max(dx, dy) + int(min(dx, dy) / 2)

# ---------- derived stats ----------

static func hp_for(body: int, hp_mult: float, size: String = "standard") -> int:
	var steps := {"small": -1, "standard": 0, "large": 1, "huge": 2, "colossal": 3}
	var bonus: float = 1.0 + Data.b("hp_per_size_step") * float(steps.get(size, 0))
	return int(round(body * hp_mult * bonus))

## Movement = base + (Agility/20) x mult, rounded half up, then armor penalty.
static func movement_for(race: Dictionary) -> int:
	var raw: float = float(race.move_base) + (float(race.agility) / 20.0) * float(race.move_mult)
	var mv: int = int(floor(raw + 0.5))
	var armor: Dictionary = race.get("armor", {})
	var penalty: float = float(armor.get("medium", 0)) * Data.b("armor_move_medium_pct") \
		+ float(armor.get("heavy", 0)) * Data.b("armor_move_heavy_pct")
	if penalty > 0.0:
		penalty = min(penalty, Data.b("armor_move_cap_pct"))
		penalty = max(0.0, penalty - floor(float(race.body) / 20.0) * Data.b("armor_move_back_per_20_body"))
		mv = int(floor(mv * (1.0 - penalty / 100.0) + 0.5))
	return max(1, mv)

static func step_height(agility: int, size: String) -> float:
	var s: float = Data.b("step_height_base") + floor(agility / 100.0) * Data.b("step_height_per_100_agility")
	if size == "large":
		s += Data.b("step_height_per_size")
	elif size == "huge":
		s += 2.0 * Data.b("step_height_per_size")
	return s

static func swift_actions(agility: int) -> int:
	return int(Data.b("swift_actions_base") + floor(agility / 100.0) * Data.b("swift_actions_per_100_agility"))

static func artis_reach(base_reach: int, mind: int, sight: int) -> int:
	var r: int = base_reach + int(floor(mind / 20.0) * Data.b("mind_reach_per_20"))
	return min(r, sight)

# ---------- hitting ----------

static func hit_chance(accuracy: float, evasion: float) -> int:
	var c: float = Data.b("hit_base") + accuracy - evasion
	return int(clamp(c, Data.b("hit_min"), Data.b("hit_max")))

static func crit_chance(weapon_crit: float, agility: int) -> float:
	return min(weapon_crit + agility / Data.b("crit_agility_divisor"), Data.b("crit_cap_pct"))

## Melee can't reach across a height gap above 1 block (2 for spear and halberd).
static func melee_height_ok(h_att: float, h_def: float, polearm: bool) -> bool:
	var gap: float = Data.b("polearm_height_gap") if polearm else Data.b("melee_height_gap")
	return abs(h_att - h_def) <= gap

## High ground gives +1 reach per block above the target (-1 per block below).
static func ranged_reach(base_range: int, h_att: float, h_def: float) -> int:
	return max(1, base_range + int(round((h_att - h_def) * Data.b("ranged_reach_per_height"))))

# ---------- damage ----------

static func weapon_damage(du: float, body: int) -> float:
	var bonus: float = min(body * Data.b("body_damage_pct_per_point"), Data.b("body_damage_cap_pct"))
	return du * Data.b("du_to_damage") * (1.0 + bonus / 100.0)

static func artis_damage(du: float, soul: int) -> float:
	var bonus: float = min(floor(soul / 2.0) * Data.b("soul_power_pct_per_2"), Data.b("soul_power_cap_pct"))
	return du * Data.b("du_to_damage") * (1.0 + bonus / 100.0)

static func defense_factor(defense: float) -> float:
	return 1.0 - Data.b("defense_max_block") * defense / (defense + Data.b("defense_k"))

## Returns {"relation": String, "mult": float}. relation is one of
## weak, resists, immune, absorbs, absorbs_full, neutral.
## The relation best for the defender wins when several apply.
static func matchup(dmg_type: String, target: Dictionary) -> Dictionary:
	var rels: Array = []
	var phys: Dictionary = target.get("physical", {})
	if phys.has(dmg_type):
		rels.append(String(phys[dmg_type]))
	var elem: String = String(target.get("element", ""))
	if elem != "" and dmg_type in ELEMENTAL:
		if target.get("absorb_own_full", false) and dmg_type == elem:
			rels.append("absorbs_full")
		var row: Dictionary = Data.matchups.get(elem, {})
		for rel in ["weak", "resists", "immune", "absorbs"]:
			if dmg_type in row.get(rel, []):
				rels.append(rel)
		if row.has("resists_all_elemental_pct") and dmg_type != elem and not (dmg_type in row.get("weak", [])):
			rels.append("resists_light")
	var order := ["absorbs_full", "absorbs", "immune", "resists", "resists_light", "neutral", "weak"]
	var best := "neutral"
	if not rels.is_empty():
		best = rels[0]
	for r in rels:
		if order.find(r) < order.find(best):
			best = r
	match best:
		"weak": return {"relation": "weak", "mult": Data.b("weak_mult")}
		"resists": return {"relation": "resists", "mult": Data.b("resist_mult")}
		"resists_light": return {"relation": "resists", "mult": 0.85}
		"immune": return {"relation": "immune", "mult": 0.0}
		"absorbs": return {"relation": "absorbs", "mult": -Data.b("absorb_heal_pct")}
		"absorbs_full": return {"relation": "absorbs", "mult": -1.0}
	return {"relation": "neutral", "mult": 1.0}

## Final number after matchup and (for physical) Defense. Negative = healing.
static func apply_target(raw: float, dmg_type: String, target: Dictionary) -> Dictionary:
	var m := matchup(dmg_type, target)
	var amount: float = raw * float(m.mult)
	if amount > 0.0 and dmg_type in PHYSICAL:
		amount *= defense_factor(float(target.get("defense", 0)))
	return {"amount": int(round(amount)), "relation": m.relation}

# ---------- facing ----------

## Which of the 4 grid directions points from `from` to `to` (cell centers).
## On an exact diagonal, keep `current` if it is one of the two, else take the x axis.
static func face_toward(from: Vector2, to: Vector2, current: Vector2i) -> Vector2i:
	var d := to - from
	if d.length() < 0.01:
		return current
	var fx := Vector2i(int(sign(d.x)), 0)
	var fy := Vector2i(0, int(sign(d.y)))
	if is_equal_approx(abs(d.x), abs(d.y)):
		return current if current == fy else fx
	return fx if abs(d.x) > abs(d.y) else fy

## How a unit facing grid direction `facing` looks from a camera turned `yaw` radians
## (Godot rotation.y of the camera rig): front_right, front_left, back_right or back_left.
static func view_name(facing: Vector2i, yaw: float) -> String:
	var f := Vector2(facing)
	var to_cam := Vector2(sin(yaw), cos(yaw))
	var cam_right := Vector2(cos(yaw), -sin(yaw))
	var side := "right" if f.dot(cam_right) > 0.0 else "left"
	return ("front_" if f.dot(to_cam) > 0.0 else "back_") + side

## Pick the sprite for `view` from {facing: path}: {path, mirror}, or {} if none.
## Follows Data.view.views; falls back to the other side mirrored.
static func sprite_for_view(by_facing: Dictionary, view: String) -> Dictionary:
	if by_facing.is_empty():
		return {}
	var views: Dictionary = Data.view.get("views", {})
	var other := view.replace("right", "left") if view.ends_with("right") else view.replace("left", "right")
	for f in views.get(view, [view]):
		if by_facing.has(f):
			return {"path": by_facing[f], "mirror": false}
	for f in views.get(other, [other]):
		if by_facing.has(f):
			return {"path": by_facing[f], "mirror": true}
	# Front and back both missing on this side: show the front, mirrored to the right side.
	var front := "front_" + ("right" if view.ends_with("right") else "left")
	if view.begins_with("back"):
		return sprite_for_view(by_facing, front)
	return {"path": by_facing.values()[0], "mirror": false}
