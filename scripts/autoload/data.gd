extends Node
## Loads every JSON file in res://data so no number lives in code.

var balance: Dictionary = {}
var matchups: Dictionary = {}
var weapons: Dictionary = {}
var artis: Dictionary = {}
var races: Dictionary = {}
var monsters: Dictionary = {}
var creation: Dictionary = {}
var view: Dictionary = {}

func _ready() -> void:
	balance = load_json("res://data/balance.json")
	matchups = load_json("res://data/matchups.json")
	weapons = load_json("res://data/weapons.json")
	artis = load_json("res://data/artis.json")
	races = load_json("res://data/races.json")
	monsters = load_json("res://data/monsters.json")
	creation = load_json("res://data/character_creation.json")
	view = load_json("res://data/battle_view.json")

func load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Data: cannot open " + path)
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Data: bad JSON in " + path)
		return {}
	return parsed

func b(key: String) -> float:
	return float(balance.get(key, 0.0))
