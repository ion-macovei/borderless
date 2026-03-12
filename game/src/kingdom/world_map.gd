## WorldMap — Manages the world map scene.
## Spawns territory nodes, handles camera, routes clicks to UI panels,
## manages per-turn resource production from structures.
extends Node2D

const WorldMapNodeScene := preload("res://scenes/shared/world_map_node.tscn")

# Panel scenes loaded at runtime
const HUDScene               := preload("res://scenes/shared/hud.tscn")
const SettlementPanelScene   := preload("res://scenes/kingdom/settlement_panel.tscn")
const BuildPanelScene        := preload("res://scenes/kingdom/build_panel.tscn")
const EnemyTerritoryScene    := preload("res://scenes/kingdom/enemy_territory_panel.tscn")
const OpenLandPanelScene     := preload("res://scenes/kingdom/open_land_panel.tscn")
const MovePanelScene         := preload("res://scenes/shared/move_panel.tscn")
const AutoBattleScene        := preload("res://scenes/war/auto_battle.tscn")

# Camera settings
const ZOOM_MIN  := Vector2(0.4, 0.4)
const ZOOM_MAX  := Vector2(2.5, 2.5)
const ZOOM_STEP := 0.1
const PAN_SPEED := 1.0

# Territory layout — positions on the 1280×720 canvas
const TERRITORY_LAYOUT := {
	"border_town": {
		"name": "Ashwall",
		"type": 0,  # CAPITAL
		"pos": Vector2(300, 350),
		"connects_to": ["vaskasia_ruins", "northern_pass"],
	},
	"vaskasia_ruins": {
		"name": "Vaskasia",
		"type": 2,  # ENEMY
		"pos": Vector2(550, 300),
		"connects_to": ["border_town"],
	},
	"northern_pass": {
		"name": "Northern Pass",
		"type": 3,  # NEUTRAL
		"pos": Vector2(250, 180),
		"connects_to": ["border_town"],
	},
	"old_mill": {
		"name": "Old Mill",
		"type": 3,  # NEUTRAL
		"pos": Vector2(680, 480),
		"connects_to": ["vaskasia_ruins"],
	},
}

@onready var _camera: Camera2D       = $Camera2D
@onready var _connections_layer: Node2D = $Connections
@onready var _territories_layer: Node2D = $Territories
@onready var _ui_layer: CanvasLayer     = $UI

var _nodes: Dictionary = {}        # id -> WorldMapNode
var _is_panning := false
var _pan_start  := Vector2.ZERO
var _cam_start  := Vector2.ZERO

# ─── Panel references ─────────────────────────────────────────────────────────
var _hud: CanvasLayer
var _settlement_panel: PanelContainer
var _build_panel: PanelContainer
var _enemy_panel: PanelContainer
var _open_land_panel: PanelContainer
var _move_panel: PanelContainer
var _auto_battle: CanvasLayer

# Movement arrow line drawn on the map
var _move_arrow: Line2D

# Structures data cache
var _structures_data: Dictionary = {}

# Resource key → ResourceType mapping
const RESOURCE_KEY_MAP := {
	"iron_coins": ResourceManager.ResourceType.IRON_COINS,
	"food":       ResourceManager.ResourceType.FOOD,
	"lumber":     ResourceManager.ResourceType.LUMBER,
	"stone":      ResourceManager.ResourceType.STONE,
	"metal":      ResourceManager.ResourceType.METAL,
	"valor":      ResourceManager.ResourceType.VALOR,
}


func _ready() -> void:
	_load_structures_data()
	_spawn_nodes()
	_draw_connections()
	_setup_move_arrow()
	_instantiate_panels()

	EventBus.panel_open_requested.connect(_on_panel_open)
	EventBus.panel_close_requested.connect(_on_panel_close)
	EventBus.settlement_built.connect(_on_settlement_built)
	EventBus.battle_ended.connect(_on_battle_ended)
	EventBus.turn_advanced.connect(_on_turn_advanced)
	EventBus.structure_built.connect(_on_structure_built_in_state)

	# Kick off tutorial objective
	EventBus.objective_updated.emit("Chapter I", "Secure Ashwall and capture Vaskasia.")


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


# ─── Map setup ───────────────────────────────────────────────────────────────

func _spawn_nodes() -> void:
	for id in TERRITORY_LAYOUT:
		var data: Dictionary = TERRITORY_LAYOUT[id]
		var node: Node2D = WorldMapNodeScene.instantiate()
		node.position = data["pos"]
		_territories_layer.add_child(node)
		node.setup(id, data["name"], data["type"])
		node.node_clicked.connect(_on_node_clicked)
		_nodes[id] = node


func _draw_connections() -> void:
	for id in TERRITORY_LAYOUT:
		var data: Dictionary = TERRITORY_LAYOUT[id]
		var from_pos: Vector2 = data["pos"]
		for target_id in data["connects_to"]:
			if TERRITORY_LAYOUT.has(target_id):
				var to_pos: Vector2 = TERRITORY_LAYOUT[target_id]["pos"]
				if id < target_id:
					var line := Line2D.new()
					line.add_point(from_pos)
					line.add_point(to_pos)
					line.width = 4.0
					line.default_color = Color(0.45, 0.35, 0.20, 0.85)
					line.begin_cap_mode = Line2D.LINE_CAP_ROUND
					line.end_cap_mode   = Line2D.LINE_CAP_ROUND
					_connections_layer.add_child(line)


func _setup_move_arrow() -> void:
	_move_arrow = Line2D.new()
	_move_arrow.width = 5.0
	_move_arrow.default_color = Color(0.25, 0.65, 1.0, 0.9)
	_move_arrow.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_move_arrow.end_cap_mode   = Line2D.LINE_CAP_ROUND
	_move_arrow.hide()
	_connections_layer.add_child(_move_arrow)


# ─── Panel instantiation ─────────────────────────────────────────────────────

func _instantiate_panels() -> void:
	# HUD — added directly (it is its own CanvasLayer)
	_hud = HUDScene.instantiate()
	add_child(_hud)

	# All panels go inside the UI CanvasLayer so they draw above the world map
	_settlement_panel = SettlementPanelScene.instantiate()
	_ui_layer.add_child(_settlement_panel)

	_build_panel = BuildPanelScene.instantiate()
	_ui_layer.add_child(_build_panel)

	_enemy_panel = EnemyTerritoryScene.instantiate()
	_ui_layer.add_child(_enemy_panel)

	_open_land_panel = OpenLandPanelScene.instantiate()
	_ui_layer.add_child(_open_land_panel)

	_move_panel = MovePanelScene.instantiate()
	_ui_layer.add_child(_move_panel)

	# AutoBattle is a CanvasLayer — add to scene root
	_auto_battle = AutoBattleScene.instantiate()
	add_child(_auto_battle)


# ─── Panel management ─────────────────────────────────────────────────────────

func _hide_all_panels() -> void:
	_settlement_panel.hide()
	_build_panel.hide()
	_enemy_panel.hide()
	_open_land_panel.hide()
	_move_panel.hide()


func _on_panel_open(panel_type: String, data: Dictionary) -> void:
	match panel_type:
		"settlement":
			_hide_all_panels()
			_settlement_panel.setup(data.get("id", ""))
		"build_structure":
			# Build panel slides in on top, keep settlement panel open
			_build_panel.setup(data.get("settlement_id", ""), data.get("slot_index", 0))
		"enemy_territory":
			_hide_all_panels()
			_enemy_panel.setup(data.get("id", ""))
		"open_land":
			_hide_all_panels()
			_open_land_panel.setup(data.get("id", ""))
		"neutral_territory":
			# Treat as open land for now
			_hide_all_panels()
			_open_land_panel.setup(data.get("id", ""))
		"move_units":
			var from_id: String      = data.get("settlement_id", "")
			var selected: Array      = data.get("selected_units", [])
			var destinations: Array  = _get_destinations_for(from_id)
			if data.has("destination"):
				# Pre-set destination from enemy panel
				var dest: String = data.get("destination", "")
				if not destinations.has(dest):
					destinations.append(dest)
			_move_panel.setup(from_id, selected, destinations, _move_arrow)


func _on_panel_close(panel_type: String) -> void:
	match panel_type:
		"settlement":       _settlement_panel.hide()
		"build_structure":  _build_panel.hide()
		"enemy_territory":  _enemy_panel.hide()
		"open_land":        _open_land_panel.hide()
		"move_units":       _move_panel.hide()


func _get_destinations_for(from_id: String) -> Array:
	# Return connected territories as valid move destinations
	var destinations: Array = []
	if TERRITORY_LAYOUT.has(from_id):
		for dest in TERRITORY_LAYOUT[from_id]["connects_to"]:
			destinations.append(dest)
	return destinations


# ─── Input ────────────────────────────────────────────────────────────────────

func _unhandled_input(event: InputEvent) -> void:
	# Close any open panel when clicking on empty map space.
	# Fires only if no node or panel button consumed the click first.
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_hide_all_panels()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_camera.zoom = (_camera.zoom + Vector2(ZOOM_STEP, ZOOM_STEP)).clamp(ZOOM_MIN, ZOOM_MAX)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_camera.zoom = (_camera.zoom - Vector2(ZOOM_STEP, ZOOM_STEP)).clamp(ZOOM_MIN, ZOOM_MAX)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_is_panning = event.pressed
			if _is_panning:
				_pan_start = event.position
				_cam_start = _camera.position

	if event is InputEventMouseMotion and _is_panning:
		var delta: Vector2 = (event.position - _pan_start) * PAN_SPEED / _camera.zoom.x
		_camera.position = _cam_start - delta


# ─── Node click routing ───────────────────────────────────────────────────────

func _on_node_clicked(node_id: String, node_type: int) -> void:
	print("Clicked: ", node_id, " (type: ", node_type, ")")
	match node_type:
		0, 1:  # CAPITAL, SETTLEMENT
			EventBus.panel_open_requested.emit("settlement", { "id": node_id })
		2:     # ENEMY
			EventBus.panel_open_requested.emit("enemy_territory", { "id": node_id })
		3:     # NEUTRAL
			EventBus.panel_open_requested.emit("neutral_territory", { "id": node_id })
		4:     # OPEN_LAND
			EventBus.panel_open_requested.emit("open_land", { "id": node_id })


# ─── EventBus handlers ────────────────────────────────────────────────────────

func _on_settlement_built(settlement_data: Dictionary) -> void:
	var territory_id: String = settlement_data.get("territory_id", "")
	var name_str: String     = settlement_data.get("settlement_name", "Settlement")

	# Actually found the settlement in GameState
	GameState.found_settlement(territory_id, name_str)

	# Refresh node type
	if _nodes.has(territory_id):
		_nodes[territory_id].setup(territory_id + "_settlement", name_str, 1)  # SETTLEMENT

	EventBus.notification_pushed.emit("%s founded!" % name_str, "info")


func _on_battle_ended(result: Dictionary) -> void:
	var territory_id: String = result.get("territory_id", "")
	var player_won: bool     = result.get("player_won", false)

	if _nodes.has(territory_id) and player_won:
		_nodes[territory_id].node_type = 4  # OPEN_LAND
		_nodes[territory_id].queue_redraw()
		# Offer to build settlement
		EventBus.panel_open_requested.emit("open_land", { "id": territory_id })

	# Reset Engine time_scale in case speed button was used
	Engine.time_scale = 1.0


func _on_structure_built_in_state(settlement_id: String, structure_id: String) -> void:
	# Persist in GameState
	GameState.add_structure_to_settlement(settlement_id, structure_id)
	EventBus.notification_pushed.emit("Structure complete: %s" % structure_id, "info")


# ─── Per-turn production ──────────────────────────────────────────────────────

func _on_turn_advanced(_turn: int) -> void:
	for sid in GameState.settlements:
		var s: Dictionary = GameState.settlements[sid]
		if s.get("owner", "") != "player":
			continue
		for raw_structure in s.get("structures", []):
			if raw_structure == "" or raw_structure == null:
				continue
			_apply_structure_production(raw_structure)


func _apply_structure_production(raw_structure: String) -> void:
	# Parse "lumberyard_lv1" → base_id="lumberyard", level=1
	var parts := raw_structure.split("_lv")
	if parts.size() < 2:
		return
	var base_id: String = parts[0]
	var level_str: String = parts[1]

	if not _structures_data.has(base_id):
		return

	var struct_data: Dictionary = _structures_data[base_id]
	var level_data: Dictionary  = struct_data.get("levels", {}).get(level_str, {})
	var production: Dictionary  = level_data.get("production", {})

	for key in production:
		var amount: int = production[key]
		if key == "food_capacity":
			# Food capacity is cumulative — add to total cap
			ResourceManager.food_capacity += amount
		elif RESOURCE_KEY_MAP.has(key):
			ResourceManager.add(RESOURCE_KEY_MAP[key], amount)
