extends Node3D
## One combatant. Placeholder look: a billboard colored card + name/HP label.

const Rules := preload("res://scripts/battle/rules.gd")

var id := ""
var display_name := ""
var team := "player"            # "player" or "enemy"
var stats: Dictionary = {}       # mind, body, agility, soul, defense, evasion, accuracy, element, physical...
var max_hp := 1
var hp := 1
var move := 5
var sight := 20
var size := "standard"
var footprint := 1
var tier := 1
var weapons: Array = []
var artis_uses: Dictionary = {}  # artis id -> uses left
var essence := 0
var cell := Vector2i.ZERO        # anchor (top-left of footprint)
var bound_turns := 0
var turns_in_deep := 0
var equipped := 0               # index into weapons; one weapon at a time
var swift_left := 1
var potions := 0
var moved := false
var acted := false

var _card: MeshInstance3D
var _label: Label3D

func setup_from_race(race_id: String, r: Dictionary) -> void:
	id = race_id
	display_name = r.name
	team = "player"
	stats = r.duplicate(true)
	max_hp = Rules.hp_for(int(r.body), float(r.hp_mult), String(r.size))
	hp = max_hp
	move = Rules.movement_for(r)
	sight = int(r.sight)
	size = r.size
	footprint = int(r.footprint)
	weapons = r.weapons.duplicate()
	potions = int(r.get("potions", 0))
	for a in r.artis:
		artis_uses[a] = int(Data.artis[a].uses)
	_build_visual(_race_color(race_id))

func setup_from_monster(mon_id: String, m: Dictionary) -> void:
	id = mon_id
	display_name = m.name
	team = "enemy"
	stats = m.duplicate(true)
	max_hp = int(m.hp)
	hp = max_hp
	move = int(m.move)
	sight = int(m.sight)
	size = m.size
	footprint = int(m.footprint)
	tier = int(m.tier)
	weapons = m.weapons.duplicate()
	essence = int(m.get("essence", 0))
	_build_visual(Color(0.35, 0.7, 0.3))

func _race_color(r: String) -> Color:
	match r:
		"human": return Color(0.85, 0.8, 0.7)
		"omoj": return Color(0.55, 0.45, 0.35)
		"agni": return Color(1.0, 0.45, 0.15)
		"ventus": return Color(0.6, 0.85, 1.0)
	return Color.WHITE

func _build_visual(col: Color) -> void:
	var s := 0.7 * footprint if footprint > 1 else (0.5 if size == "small" else 0.7)
	_card = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(s, s * 1.4)
	_card.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_card.material_override = m
	_card.position.y = s * 0.7
	add_child(_card)
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.pixel_size = 0.008
	_label.outline_size = 8
	_label.position.y = s * 1.4 + 0.25
	_label.no_depth_test = true
	add_child(_label)
	refresh_label()

func refresh_label() -> void:
	if _label:
		var tag := "" if team == "player" else ""
		_label.text = "%s%s\n%d / %d" % [tag, display_name, hp, max_hp]
		_label.modulate = Color(0.7, 1.0, 0.7) if team == "player" else Color(1.0, 0.7, 0.7)

func set_selected(on: bool) -> void:
	if _card:
		_card.scale = Vector3.ONE * (1.15 if on else 1.0)

func cells_at(anchor: Vector2i) -> Array:
	var out: Array = []
	for dy in footprint:
		for dx in footprint:
			out.append(anchor + Vector2i(dx, dy))
	return out

func cells() -> Array:
	return cells_at(cell)

func weapon_id() -> String:
	return String(weapons[equipped]) if weapons.size() > 0 else ""

func alive() -> bool:
	return hp > 0

## Stats as Rules.matchup wants them.
func target_info() -> Dictionary:
	return {
		"element": stats.get("element", ""),
		"physical": stats.get("physical", {}),
		"defense": stats.get("defense", 0),
		"absorb_own_full": stats.get("absorb_own_full", false),
	}
