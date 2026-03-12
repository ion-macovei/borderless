## GameState — Single source of truth for all world data.
## Holds settlements, territories, units, and game flags.
extends Node

# Settlement data structure:
# {
#   id: String,
#   name: String,
#   type: String,         # "capital", "heartland", "mountain", "forest", "coastal", "borderland"
#   level: int,           # 0 = open land, 1-3 = settled
#   owner: String,        # "player", "enemy", "neutral", "empty"
#   structures: Array,    # Array of structure_ids (max 6 slots at Lv.1-3)
#   units: Array,         # Array of { type, count }
#   map_position: Vector2,
# }

var settlements: Dictionary = {}       # id -> settlement dict
var territories: Dictionary = {}       # id -> territory dict (enemy/neutral land)
var world_map_data: Dictionary = {}    # loaded from data/world_map.json

var is_game_started: bool = false


func _ready() -> void:
	_load_world_map()
	_init_starting_state()


func _load_world_map() -> void:
	var file_path := "res://data/world_map.json"
	if not FileAccess.file_exists(file_path):
		push_warning("GameState: world_map.json not found, using defaults.")
		return
	var file := FileAccess.open(file_path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(file.get_as_text()) == OK:
		world_map_data = json.data
	file.close()


func _init_starting_state() -> void:
	# Starting capital — The Border Town (our Zeffira equivalent)
	settlements["border_town"] = {
		"id": "border_town",
		"name": "Ashwall",
		"type": "capital",
		"level": 1,
		"owner": "player",
		"structures": ["barracks_lv2", "lumberyard_lv1", "farm_lv1", ""],
		"units": [],
		"map_position": Vector2(300, 400),
	}

	# First enemy territory (tutorial target)
	territories["vaskasia_ruins"] = {
		"id": "vaskasia_ruins",
		"name": "Vaskasia Ruins",
		"type": "heartland",
		"owner": "enemy",
		"enemy_units": [{ "type": "drakehound", "count": 3 }],
		"rewards": { "valor": 5, "lumber": 50 },
		"map_position": Vector2(520, 400),
	}

	is_game_started = true


func get_settlement(id: String) -> Dictionary:
	return settlements.get(id, {})


func get_territory(id: String) -> Dictionary:
	return territories.get(id, {})


func add_structure_to_settlement(settlement_id: String, structure_id: String) -> void:
	if not settlements.has(settlement_id):
		return
	var s: Dictionary = settlements[settlement_id]
	for i in s["structures"].size():
		if s["structures"][i] == "":
			s["structures"][i] = structure_id
			return
	push_warning("GameState: No empty slot in " + settlement_id)


func convert_territory_to_open_land(territory_id: String) -> void:
	if not territories.has(territory_id):
		return
	var t: Dictionary = territories[territory_id]
	t["owner"] = "empty"
	t["enemy_units"] = []


func found_settlement(territory_id: String, settlement_name: String) -> void:
	if not territories.has(territory_id):
		return
	var t: Dictionary = territories[territory_id]
	var new_id := territory_id + "_settlement"
	settlements[new_id] = {
		"id": new_id,
		"name": settlement_name,
		"type": t.get("type", "heartland"),
		"level": 1,
		"owner": "player",
		"structures": ["", "", ""],
		"units": [],
		"map_position": t["map_position"],
	}
	territories.erase(territory_id)
