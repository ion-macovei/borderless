## WorldMap — Manages the world map scene.
## Spawns territory nodes from GameState, handles camera pan/zoom,
## draws connection paths, and routes node clicks to the UI.
extends Node2D

const WorldMapNodeScene := preload("res://scenes/shared/world_map_node.tscn")

# Camera settings
const ZOOM_MIN := Vector2(0.4, 0.4)
const ZOOM_MAX := Vector2(2.5, 2.5)
const ZOOM_STEP := 0.1
const PAN_SPEED := 1.0

# Territory layout — positions on the 1280×720 canvas
# These will eventually come from world_map.json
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

@onready var _camera: Camera2D = $Camera2D
@onready var _connections_layer: Node2D = $Connections
@onready var _territories_layer: Node2D = $Territories

var _nodes: Dictionary = {}  # id -> WorldMapNode
var _is_panning := false
var _pan_start := Vector2.ZERO
var _cam_start := Vector2.ZERO


func _ready() -> void:
	_spawn_nodes()
	_draw_connections()
	EventBus.settlement_built.connect(_on_settlement_built)
	EventBus.battle_ended.connect(_on_battle_ended)


func _spawn_nodes() -> void:
	for id in TERRITORY_LAYOUT:
		var data: Dictionary = TERRITORY_LAYOUT[id]
		var node: Node2D = WorldMapNodeScene.instantiate()
		node.position = data["pos"]
		_territories_layer.add_child(node)
		node.setup(id, data["name"], data["type"] as int)
		node.node_clicked.connect(_on_node_clicked)
		_nodes[id] = node


func _draw_connections() -> void:
	# Connections are drawn in the Connections node's _draw via a script
	for id in TERRITORY_LAYOUT:
		var data: Dictionary = TERRITORY_LAYOUT[id]
		var from_pos: Vector2 = data["pos"]
		for target_id in data["connects_to"]:
			if TERRITORY_LAYOUT.has(target_id):
				var to_pos: Vector2 = TERRITORY_LAYOUT[target_id]["pos"]
				# Only draw each connection once (from lower to higher id alphabetically)
				if id < target_id:
					var line := Line2D.new()
					line.add_point(from_pos)
					line.add_point(to_pos)
					line.width = 4.0
					line.default_color = Color(0.45, 0.35, 0.20, 0.85)
					line.begin_cap_mode = Line2D.LINE_CAP_ROUND
					line.end_cap_mode = Line2D.LINE_CAP_ROUND
					_connections_layer.add_child(line)


func _input(event: InputEvent) -> void:
	# Zoom with scroll wheel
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

	# Pan with right mouse drag
	if event is InputEventMouseMotion and _is_panning:
		var delta: Vector2 = (event.position - _pan_start) * PAN_SPEED / _camera.zoom.x
		_camera.position = _cam_start - delta


func _on_node_clicked(node_id: String, node_type: int) -> void:
	print("Clicked: ", node_id, " (type: ", node_type, ")")
	match node_type:
		0, 1:  # CAPITAL, SETTLEMENT
			EventBus.panel_open_requested.emit("settlement", { "id": node_id })
		2:  # ENEMY
			EventBus.panel_open_requested.emit("enemy_territory", { "id": node_id })
		3:  # NEUTRAL
			EventBus.panel_open_requested.emit("neutral_territory", { "id": node_id })
		4:  # OPEN_LAND
			EventBus.panel_open_requested.emit("open_land", { "id": node_id })


func _on_settlement_built(settlement_data: Dictionary) -> void:
	# Refresh node type after a settlement is founded
	var id: String = settlement_data.get("id", "")
	if _nodes.has(id):
		_nodes[id].node_type = 1  # SETTLEMENT
		_nodes[id].queue_redraw()


func _on_battle_ended(result: Dictionary) -> void:
	var territory_id: String = result.get("territory_id", "")
	if _nodes.has(territory_id) and result.get("player_won", false):
		_nodes[territory_id].node_type = 4  # OPEN_LAND
		_nodes[territory_id].display_name = _nodes[territory_id].display_name
		_nodes[territory_id].queue_redraw()
