## WorldMap — Manages the world map scene.
## Spawns Settlement nodes, handles camera, routes clicks to UI panels,
## manages per-turn resource production from structures.
extends Node2D

const SettlementScene := preload("res://src/kingdom/settlement.gd")

# Panel scenes loaded at runtime
const HUDScene               := preload("res://scenes/shared/hud.tscn")
const SettlementPanelScene   := preload("res://scenes/kingdom/settlement_panel.tscn")
const BuildPanelScene        := preload("res://scenes/kingdom/build_panel.tscn")
const BarracksPanelScene     := preload("res://scenes/kingdom/barracks_panel.tscn")
const StructureInfoScene     := preload("res://scenes/kingdom/structure_info_panel.tscn")
const EnemyTerritoryScene    := preload("res://scenes/kingdom/enemy_territory_panel.tscn")
const OpenLandPanelScene     := preload("res://scenes/kingdom/open_land_panel.tscn")
const MovePanelScene         := preload("res://scenes/shared/move_panel.tscn")
const AutoBattleScene        := preload("res://scenes/war/auto_battle.tscn")

# Initial settlement layout on the 2752×1536 painted map canvas
# Positions pinpointed via LayoutDesigner (F1 in-game).
const INITIAL_SETTLEMENTS := {
	"segetuza": {
		"name": "Segetuza",
		"level": 1,
		"type": "capital",
		"faction": "player",
		"main_building": "capital",
		"max_slots": 4,
		"slots": [
			{ "building": "barracks", "level": 1 },
			{ "building": "farm",     "level": 1 },
			{ "building": "",         "level": 0 },
			{ "building": "",         "level": 0 },
		],
		"slot_offsets": [
			Vector2(-162, -45),
			Vector2( 184, -39),
			Vector2(-200,  92),
			Vector2( 191, 119),
		],
		"position": Vector2(1112, 1243),
	},
	"raider_outpost": {
		"name": "Raider Camp",
		"level": 1,
		"type": "enemy",
		"faction": "enemy",
		"main_building": "enemy_tent_1",
		"max_slots": 4,  # unlocks when conquered
		"slots": [],
		"slot_offsets": [
			Vector2(-155, -64),
			Vector2( 109, -98),
			Vector2(-187, 103),
			Vector2( 130, 119),
		],
		"position": Vector2(1949, 1142),
		"enemy_units": [
			{ "type": "enemy_legionary", "count": 2 },
			{ "type": "enemy_slinger",   "count": 1 },
		],
		"rewards": { "valor": 5, "lumber": 80, "stone": 20 },
	},
}

# Linear conquest chain. Conquering one enemy settlement spawns the next.
# Difficulty + rewards scale up gently across the three MVP battles.
const ENEMY_CHAIN := ["raider_outpost", "north_outpost", "wolfwood_cave"]

# Names a captured enemy site takes once it joins Segetuza.
const CONQUERED_NAMES := {
	"raider_outpost": "Wolfwatch",
	"north_outpost":  "Northgate Hold",
	"wolfwood_cave":  "Wolfden Keep",
}

const ENEMY_DEFS := {
	"north_outpost": {
		"name": "North Outpost",
		"level": 1,
		"type": "enemy",
		"faction": "enemy",
		"main_building": "enemy_tent_2",
		"max_slots": 4,
		"slots": [],
		"slot_offsets": [
			Vector2(-150, -62), Vector2(156, 113), Vector2(-176, 97), Vector2(-9, 195),
		],
		"position": Vector2(1542, 806),
		"enemy_units": [
			{ "type": "enemy_legionary", "count": 3 },
			{ "type": "enemy_slinger",   "count": 1 },
			{ "type": "enemy_dire_wolf", "count": 1 },
		],
		"rewards": { "valor": 8, "lumber": 120, "stone": 40, "metal": 20 },
		"objective": ["Chapter I", "Push north — take the Aetorian Outpost."],
	},
	"wolfwood_cave": {
		"name": "Wolfwood Cave",
		"level": 1,
		"type": "enemy",
		"faction": "enemy",
		"main_building": "enemy_cave_1",
		"max_slots": 4,
		"slots": [],
		"slot_offsets": [
			Vector2(-118, -78), Vector2(222, 38), Vector2(-194, 52), Vector2(83, 153),
		],
		"position": Vector2(2155, 643),
		"enemy_units": [
			{ "type": "enemy_dire_wolf", "count": 3 },
			{ "type": "enemy_legionary", "count": 2 },
			{ "type": "enemy_slinger",   "count": 2 },
		],
		"rewards": { "valor": 12, "lumber": 180, "stone": 80, "metal": 40 },
		"objective": ["Chapter I", "Clear the den — conquer Wolfwood Cave."],
	},
}

# Resource key → ResourceType mapping
const RESOURCE_KEY_MAP := {
	"iron_coins": ResourceManager.ResourceType.IRON_COINS,
	"food":       ResourceManager.ResourceType.FOOD,
	"lumber":     ResourceManager.ResourceType.LUMBER,
	"stone":      ResourceManager.ResourceType.STONE,
	"metal":      ResourceManager.ResourceType.METAL,
	"valor":      ResourceManager.ResourceType.VALOR,
}

@onready var _territories_layer: Node2D = $Territories
@onready var _ui_layer: CanvasLayer     = $UI

var _settlements: Dictionary = {}        # id -> Settlement Node
var _structures_data: Dictionary = {}

# Panel refs
var _hud: CanvasLayer
var _settlement_panel: PanelContainer
var _build_panel: PanelContainer
var _barracks_panel: PanelContainer
var _structure_info_panel: PanelContainer
var _enemy_panel: PanelContainer
var _open_land_panel: PanelContainer
var _move_panel: PanelContainer
var _auto_battle: CanvasLayer


func _ready() -> void:
	_load_structures_data()
	_spawn_settlements()
	_instantiate_panels()
	_setup_background_music()
	# Re-broadcast pill styles after settlements are spawned (UIDesigner._ready fires
	# before world_map._ready since it's a child node).
	var designer := get_node_or_null("UIDesigner")
	if designer and designer.has_method("broadcast_all"):
		designer.broadcast_all()

	# Now that GameState is populated, show correct troop counts.
	_refresh_all_troop_pills()

	EventBus.panel_open_requested.connect(_on_panel_open)
	EventBus.panel_close_requested.connect(_on_panel_close)
	EventBus.settlement_built.connect(_on_settlement_built)
	EventBus.battle_ended.connect(_on_battle_ended)
	EventBus.turn_advanced.connect(_on_turn_advanced)
	EventBus.structure_built.connect(_on_structure_built_in_state)
	EventBus.unit_trained.connect(_on_unit_trained_visual)
	EventBus.units_moved.connect(_on_units_moved)
	EventBus.action_queued.connect(_refresh_build_pills)

	EventBus.objective_updated.emit("Chapter I", "Secure Segetuza and conquer the Raider Camp.")


func _setup_background_music() -> void:
	# Force loop the background music by replaying on finished signal.
	# Godot's WAV loop_mode flag is unreliable; this guarantees seamless looping.
	var music: AudioStreamPlayer = get_node_or_null("BackgroundMusic")
	if music == null:
		return
	if not music.finished.is_connected(_on_music_finished):
		music.finished.connect(_on_music_finished)


func _on_music_finished() -> void:
	var music: AudioStreamPlayer = get_node_or_null("BackgroundMusic")
	if music != null:
		music.play()


func _load_structures_data() -> void:
	var path := "res://data/structures.json"
	if not FileAccess.file_exists(path):
		push_warning("WorldMap: structures.json not found")
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(f.get_as_text()) == OK:
		_structures_data = json.data
	f.close()


# ─── Settlement spawning ─────────────────────────────────────────────────────

func _spawn_settlements() -> void:
	# Spawn the capital + only the FIRST enemy in the chain. The rest spawn on conquest.
	for id in INITIAL_SETTLEMENTS:
		_spawn_one(id, INITIAL_SETTLEMENTS[id])


func _spawn_one(id: String, data: Dictionary) -> void:
	var settlement: Node2D = Node2D.new()
	settlement.set_script(SettlementScene)
	settlement.name = id
	settlement.position = data["position"]
	_territories_layer.add_child(settlement)
	settlement.setup(id, data)
	settlement.main_clicked.connect(_on_settlement_main_clicked)
	settlement.slot_clicked.connect(_on_settlement_slot_clicked)
	_settlements[id] = settlement
	_sync_settlement_to_gamestate(id, settlement)


func _def_for(id: String) -> Dictionary:
	if INITIAL_SETTLEMENTS.has(id):
		return INITIAL_SETTLEMENTS[id]
	if ENEMY_DEFS.has(id):
		return ENEMY_DEFS[id]
	return {}


# Spawn the next enemy settlement in the chain after one is conquered.
func _spawn_next_enemy(conquered_id: String) -> void:
	var idx := ENEMY_CHAIN.find(conquered_id)
	if idx == -1 or idx + 1 >= ENEMY_CHAIN.size():
		EventBus.objective_updated.emit("Chapter I", "All enemies defeated. The frontier is yours!")
		return
	var next_id: String = ENEMY_CHAIN[idx + 1]
	if _settlements.has(next_id):
		return  # already spawned
	var def: Dictionary = ENEMY_DEFS.get(next_id, {})
	if def.is_empty():
		return
	_spawn_one(next_id, def)
	# Re-apply pill styling to the freshly spawned enemy.
	var designer := get_node_or_null("UIDesigner")
	if designer and designer.has_method("broadcast_all"):
		designer.broadcast_all()
	var obj: Array = def.get("objective", ["Chapter I", "A new enemy appears."])
	EventBus.objective_updated.emit(obj[0], obj[1])
	EventBus.notification_pushed.emit("%s has appeared!" % def.get("name", next_id), "warning")


func _sync_settlement_to_gamestate(id: String, settlement: Node) -> void:
	var state: Dictionary = settlement.get_state()
	# Convert slots to structures array (e.g., "barracks_lv1")
	var structures: Array = []
	for slot in state.get("slots", []):
		var b: String = slot.get("building", "")
		var lvl: int = slot.get("level", 0)
		if b != "" and lvl > 0:
			structures.append("%s_lv%d" % [b, lvl])
	var data: Dictionary = _def_for(id)
	# Preserve units across re-syncs (building/upgrading must NOT wipe the garrison).
	# Only seed the capital's starting squad on first creation.
	var units: Array = []
	if GameState.settlements.has(id):
		units = GameState.settlements[id].get("units", [])
	elif id == "segetuza":
		units = [{ "type": "warrior", "count": 3 }]
	GameState.settlements[id] = {
		"name": state["name"],
		"level": state["level"],
		"type": state["type"],
		"owner": state["faction"],
		"structures": structures,
		"units": units,
		"enemy_units": data.get("enemy_units", []),
		"rewards": data.get("rewards", {}),
		"map_position": data.get("position", Vector2.ZERO),
	}


# ─── Click routing ────────────────────────────────────────────────────────────

func _on_settlement_main_clicked(settlement_id: String) -> void:
	var settlement: Node = _settlements.get(settlement_id)
	if settlement == null:
		return
	if settlement.faction == "enemy":
		EventBus.panel_open_requested.emit("enemy_territory", { "id": settlement_id })
	else:
		EventBus.panel_open_requested.emit("settlement", { "id": settlement_id })


func _on_settlement_slot_clicked(settlement_id: String, slot_index: int) -> void:
	var settlement: Node = _settlements.get(settlement_id)
	if settlement == null:
		return
	if settlement.faction != "player":
		return  # can't build on enemy slots
	var slot_data: Dictionary = settlement.slots[slot_index]
	if slot_data.get("building", "") == "":
		# Empty slot — open build menu
		EventBus.panel_open_requested.emit("build_structure", {
			"settlement_id": settlement_id,
			"slot_index": slot_index,
		})
	else:
		# Filled — show structure info / upgrade
		EventBus.panel_open_requested.emit("settlement", { "id": settlement_id })


# ─── Panel instantiation ─────────────────────────────────────────────────────

func _instantiate_panels() -> void:
	_hud = HUDScene.instantiate()
	add_child(_hud)

	_settlement_panel = SettlementPanelScene.instantiate()
	_ui_layer.add_child(_settlement_panel)

	_build_panel = BuildPanelScene.instantiate()
	_ui_layer.add_child(_build_panel)

	_barracks_panel = BarracksPanelScene.instantiate()
	_ui_layer.add_child(_barracks_panel)

	_structure_info_panel = StructureInfoScene.instantiate()
	_ui_layer.add_child(_structure_info_panel)

	_enemy_panel = EnemyTerritoryScene.instantiate()
	_ui_layer.add_child(_enemy_panel)

	_open_land_panel = OpenLandPanelScene.instantiate()
	_ui_layer.add_child(_open_land_panel)

	_move_panel = MovePanelScene.instantiate()
	_ui_layer.add_child(_move_panel)

	_auto_battle = AutoBattleScene.instantiate()
	add_child(_auto_battle)


func _hide_all_panels() -> void:
	_settlement_panel.hide()
	_build_panel.hide()
	_barracks_panel.hide()
	_structure_info_panel.hide()
	_enemy_panel.hide()
	_open_land_panel.hide()
	_move_panel.hide()


func _on_panel_open(panel_type: String, data: Dictionary) -> void:
	# Only one panel visible at a time — close every other before opening the requested one.
	_hide_all_panels()
	match panel_type:
		"settlement":
			_settlement_panel.setup(data.get("id", ""))
		"build_structure":
			_build_panel.setup(data.get("settlement_id", ""), data.get("slot_index", 0))
		"train_units", "barracks":
			_barracks_panel.setup(data.get("settlement_id", ""), int(data.get("barracks_level", -1)))
		"structure_info":
			_structure_info_panel.setup(
				data.get("settlement_id", ""),
				int(data.get("slot_index", 0)),
				str(data.get("structure_id", ""))
			)
		"move_units":
			_open_move_units(data)
		"enemy_territory":
			_enemy_panel.setup(data.get("id", ""))
		"open_land", "neutral_territory":
			_open_land_panel.setup(data.get("id", ""))


func _open_move_units(data: Dictionary) -> void:
	var from_id: String = data.get("settlement_id", "")
	var selected_units: Array = data.get("selected_units", [])
	# Make sure the from-settlement gets its map_position populated so move_panel can read it.
	if _settlements.has(from_id) and GameState.settlements.has(from_id):
		GameState.settlements[from_id]["map_position"] = _settlements[from_id].position
	# Build destination list: all OTHER settlements + enemy territories.
	var dests: Array = []
	for sid in _settlements:
		if sid == from_id:
			continue
		# Populate map_position for the destination too
		if GameState.settlements.has(sid):
			GameState.settlements[sid]["map_position"] = _settlements[sid].position
		dests.append(sid)
	if dests.is_empty():
		EventBus.notification_pushed.emit("No destinations available.", "warning")
		return
	# Optional override destination from caller
	var forced_dest: String = data.get("destination", "")
	if forced_dest != "" and not dests.has(forced_dest):
		dests.append(forced_dest)
	_move_panel.setup(from_id, selected_units, dests, null)


func _on_panel_close(panel_type: String) -> void:
	match panel_type:
		"settlement":       _settlement_panel.hide()
		"build_structure":  _build_panel.hide()
		"enemy_territory":  _enemy_panel.hide()
		"open_land":        _open_land_panel.hide()
		"move_units":       _move_panel.hide()


# ─── Background click closes panels ──────────────────────────────────────────

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_hide_all_panels()


# ─── EventBus handlers ────────────────────────────────────────────────────────

func _on_settlement_built(settlement_data: Dictionary) -> void:
	var territory_id: String = settlement_data.get("territory_id", "")
	var name_str: String     = settlement_data.get("settlement_name", "Settlement")
	GameState.found_settlement(territory_id, name_str)
	EventBus.notification_pushed.emit("%s founded!" % name_str, "info")


func _on_battle_ended(result: Dictionary) -> void:
	var territory_id: String = result.get("territory_id", "")
	var player_won: bool     = result.get("player_won", false)
	if player_won and _settlements.has(territory_id):
		# Garrison set by the battle (surviving attackers) — preserve across the rebuild.
		var garrison: Array = GameState.settlements.get(territory_id, {}).get("units", [])
		# Rename the captured site to its Segetuza-faction name.
		var conquered_name: String = CONQUERED_NAMES.get(territory_id, "New Holding")

		# Convert enemy settlement to player-owned town
		var settlement: Node = _settlements[territory_id]
		settlement.faction = "player"
		settlement.settlement_type = "town"
		settlement.main_building_id = "capital"
		settlement.settlement_level = 1
		settlement.max_slots = 4
		settlement.settlement_name = conquered_name
		# All 4 slots visible as empty ground; only 2 buildable at L1 (panel enforces).
		settlement.slots = [
			{ "building": "", "level": 0 },
			{ "building": "", "level": 0 },
			{ "building": "", "level": 0 },
			{ "building": "", "level": 0 },
		]
		# Rebuild because slot count changed from 0 to 4 + faction changed to player.
		settlement._build_visuals()
		# Reconnect signals (rebuild clears them)
		settlement.main_clicked.connect(_on_settlement_main_clicked)
		settlement.slot_clicked.connect(_on_settlement_slot_clicked)
		_sync_settlement_to_gamestate(territory_id, settlement)
		# Restore garrison + mark no longer enemy.
		GameState.settlements[territory_id]["units"] = garrison
		GameState.settlements[territory_id]["enemy_units"] = []
		GameState.settlements[territory_id]["owner"] = "player"
		# Re-apply pill styles since _build_visuals freed the old pill nodes.
		var designer := get_node_or_null("UIDesigner")
		if designer and designer.has_method("broadcast_all"):
			designer.broadcast_all()
		settlement.update_troops_pill()
		EventBus.notification_pushed.emit("%s conquered!" % conquered_name, "info")
		# Linear progression — reveal the next enemy stronghold.
		_spawn_next_enemy(territory_id)
	Engine.time_scale = 1.0


func _on_structure_built_in_state(settlement_id: String, structure_id: String) -> void:
	# Parse "barracks_lv2" → base + level
	var parts := structure_id.split("_lv")
	if parts.size() < 2:
		return
	var base_id: String = parts[0]
	var lvl: int = parts[1].to_int()

	var settlement: Node = _settlements.get(settlement_id)
	if settlement == null:
		return

	# If this base building already exists (an UPGRADE), bump it in place;
	# otherwise place the new building in the first empty slot.
	var existing_slot := -1
	var empty_slot := -1
	for i in range(settlement.slots.size()):
		var b: String = settlement.slots[i].get("building", "")
		if b == base_id and existing_slot == -1:
			existing_slot = i
		elif b == "" and empty_slot == -1:
			empty_slot = i
	var target_slot := existing_slot if existing_slot != -1 else empty_slot
	if target_slot != -1:
		settlement.set_slot(target_slot, base_id, lvl)

	_sync_settlement_to_gamestate(settlement_id, settlement)
	# Clearing the build pill is handled by _refresh_build_pills on the next queue/turn tick.
	_refresh_build_pills()
	settlement.update_troops_pill()
	EventBus.notification_pushed.emit("%s Lv.%d ready." % [base_id.capitalize(), lvl], "info")


# ─── Per-turn production ──────────────────────────────────────────────────────

const BASE_FOOD_CAPACITY := 3

func _on_turn_advanced(_turn: int) -> void:
	var coin_income: int = 0
	# Food capacity is RECOMPUTED from scratch each turn (base + all farms),
	# never incremented in place — otherwise it would grow every turn.
	var food_capacity: int = BASE_FOOD_CAPACITY
	var per_turn_gains: Dictionary = {}  # ResourceType -> amount

	for sid in GameState.settlements:
		var s: Dictionary = GameState.settlements[sid]
		if s.get("owner", "") != "player":
			continue
		# Base income: 10 coins per settlement, +10 per level.
		coin_income += 10 * int(s.get("level", 1))
		for raw_structure in s.get("structures", []):
			if raw_structure == "" or raw_structure == null:
				continue
			food_capacity += _collect_structure_production(raw_structure, per_turn_gains)

	# Apply recomputed food capacity, then per-turn resource gains.
	ResourceManager.food_capacity = food_capacity
	for rt in per_turn_gains:
		ResourceManager.add(rt, per_turn_gains[rt])
	if coin_income > 0:
		ResourceManager.add(ResourceManager.ResourceType.IRON_COINS, coin_income)

	var summary := "Treasury +%d coins" % coin_income
	if per_turn_gains.has(ResourceManager.ResourceType.FOOD):
		summary += ", +%d food" % per_turn_gains[ResourceManager.ResourceType.FOOD]
	EventBus.notification_pushed.emit(summary + ".", "info")

	# Update build-timer pills on settlements to reflect remaining queued turns.
	_refresh_build_pills()
	_refresh_all_troop_pills()

	# Refresh open panels so newly arrived units/resources show up.
	if _settlement_panel and _settlement_panel.visible:
		_settlement_panel._refresh()
	if _enemy_panel and _enemy_panel.visible and _enemy_panel.has_method("_refresh"):
		_enemy_panel._refresh()


func _on_unit_trained_visual(settlement_id: String, unit_type: String) -> void:
	EventBus.notification_pushed.emit("%s ready in %s." % [unit_type.capitalize(), settlement_id], "info")


func _on_units_moved(_from_id: String, to_id: String, _count: int) -> void:
	# TurnManager already moved the unit dicts into GameState.settlements[to_id].
	# Refresh any open enemy/settlement panels so they re-read the new stationed units.
	var dst_name := to_id
	if GameState.settlements.has(to_id):
		dst_name = GameState.settlements[to_id].get("name", to_id)
	EventBus.notification_pushed.emit("Units arrived at %s." % dst_name, "info")
	_refresh_all_troop_pills()
	if _enemy_panel and _enemy_panel.visible and _enemy_panel.has_method("setup"):
		_enemy_panel.setup(to_id)
	if _settlement_panel and _settlement_panel.visible:
		_settlement_panel._refresh()


# Accumulates this structure's per-turn resource production into `gains`
# and returns the food-capacity contribution (added to total, never per-turn).
func _collect_structure_production(raw_structure: String, gains: Dictionary) -> int:
	var parts := raw_structure.split("_lv")
	if parts.size() < 2:
		return 0
	var base_id: String = parts[0]
	var level_str: String = parts[1]
	if not _structures_data.has(base_id):
		return 0
	var struct_data: Dictionary = _structures_data[base_id]
	var level_data: Dictionary  = struct_data.get("levels", {}).get(level_str, {})
	var production: Dictionary  = level_data.get("production", {})
	var cap_bonus: int = 0
	for key in production:
		var amount: int = int(production[key])
		if key == "food_capacity":
			cap_bonus += amount
		elif RESOURCE_KEY_MAP.has(key):
			var rt = RESOURCE_KEY_MAP[key]
			gains[rt] = int(gains.get(rt, 0)) + amount
	return cap_bonus


func _refresh_all_troop_pills() -> void:
	for sid in _settlements:
		var node: Node = _settlements[sid]
		if node.has_method("update_troops_pill"):
			node.update_troops_pill()


# Updates each settlement's build_timer pill to show remaining turns of its earliest queued build.
func _refresh_build_pills() -> void:
	# Map settlement_id -> min turns_remaining of any build/upgrade action.
	var pending: Dictionary = {}
	for action in TurnManager.get_queued_actions():
		var t: String = action.get("type", "")
		if t == "build_structure" or t == "upgrade_structure" or t == "train_unit":
			var sid: String = action.get("settlement_id", "")
			var tr: int = int(action.get("turns_remaining", 0))
			if sid != "" and (not pending.has(sid) or tr < pending[sid]):
				pending[sid] = tr
	for sid in _settlements:
		var node: Node = _settlements[sid]
		if not node.has_method("set_pill_text"):
			continue
		if pending.has(sid):
			node.set_pill_text("build_timer", "%d turns" % pending[sid])
			if node.has_method("show_build_timer"):
				node.show_build_timer(true)
		else:
			if node.has_method("show_build_timer"):
				node.show_build_timer(false)
