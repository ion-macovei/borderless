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


func replace_structure_at_slot(settlement_id: String, slot_index: int, structure_id: String) -> void:
	if not settlements.has(settlement_id):
		return
	var s: Dictionary = settlements[settlement_id]
	var arr: Array = s.get("structures", [])
	while arr.size() <= slot_index:
		arr.append("")
	arr[slot_index] = structure_id
	s["structures"] = arr


func add_unit_to_settlement(settlement_id: String, unit_type: String, count: int) -> void:
	if not settlements.has(settlement_id):
		return
	var s: Dictionary = settlements[settlement_id]
	var units: Array = s.get("units", [])
	# Merge with existing group of same type
	for u in units:
		if u.get("type", "") == unit_type:
			u["count"] = int(u.get("count", 0)) + count
			s["units"] = units
			return
	units.append({ "type": unit_type, "count": count })
	s["units"] = units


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


## Returns the full data dict for a built structure, parsed from its raw id.
## e.g. "barracks_lv2" → looks up structures.json "barracks" level "2"
func get_structure_data(structure_id: String) -> Dictionary:
	var path := "res://data/structures.json"
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		f.close()
		return {}
	f.close()
	var all_data: Dictionary = json.data

	# Parse "barracks_lv2"
	var parts := structure_id.split("_lv")
	if parts.size() < 2:
		return all_data.get(structure_id, {})
	var base_id: String   = parts[0]
	var level_str: String = parts[1]
	var struct: Dictionary = all_data.get(base_id, {})
	if struct.is_empty():
		return {}
	var level_data: Dictionary = struct.get("levels", {}).get(level_str, {})
	return {
		"id":          structure_id,
		"base_id":     base_id,
		"level":       int(level_str),
		"name":        struct.get("name", base_id),
		"description": struct.get("description", ""),
		"icon":        struct.get("icon", ""),
		"production":  level_data.get("production", {}),
		"cost":        level_data.get("cost", {}),
		"turns":       level_data.get("turns", 1),
	}


## Returns the unit slots array for a settlement.
## Each slot is either a unit dict {type, count} or null for empty.
func get_unit_slots(settlement_id: String) -> Array:
	var s: Dictionary = get_settlement(settlement_id)
	if s.is_empty():
		return []
	var slots: Array = []
	var units: Array = s.get("units", [])
	var total := 8
	for i in total:
		if i < units.size():
			slots.append(units[i])
		else:
			slots.append(null)
	return slots
