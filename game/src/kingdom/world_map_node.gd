## WorldMapNode — A clickable territory/settlement on the world map.
## Handles its own visual drawing and click detection.
## Uses _input() + manual hit-test instead of Area2D (more reliable with Camera2D).
extends Node2D

enum NodeType { CAPITAL, SETTLEMENT, ENEMY, NEUTRAL, OPEN_LAND }

@export var node_id: String = ""
@export var display_name: String = "Territory"
@export var node_type: NodeType = NodeType.NEUTRAL

signal node_clicked(node_id: String, node_type: int)

const RADIUS := 36.0
const LABEL_OFFSET := Vector2(-60.0, 44.0)

# Colors per type
const FILL_COLORS := {
	NodeType.CAPITAL:    Color(1.00, 0.78, 0.15),  # gold
	NodeType.SETTLEMENT: Color(0.25, 0.55, 1.00),  # blue
	NodeType.ENEMY:      Color(0.85, 0.18, 0.18),  # red
	NodeType.NEUTRAL:    Color(0.55, 0.55, 0.55),  # gray
	NodeType.OPEN_LAND:  Color(0.25, 0.75, 0.30),  # green
}
const BORDER_COLORS := {
	NodeType.CAPITAL:    Color(0.80, 0.58, 0.00),
	NodeType.SETTLEMENT: Color(0.10, 0.30, 0.80),
	NodeType.ENEMY:      Color(0.60, 0.05, 0.05),
	NodeType.NEUTRAL:    Color(0.30, 0.30, 0.30),
	NodeType.OPEN_LAND:  Color(0.10, 0.55, 0.15),
}

var _hovered := false
var _label: Label


func _ready() -> void:
	_label = $NameLabel
	_label.text = display_name
	_label.position = LABEL_OFFSET


func setup(id: String, name: String, type: int) -> void:
	node_id = id
	display_name = name
	node_type = type as NodeType
	if _label:
		_label.text = display_name
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var world_pos := _screen_to_world(event.position)
			if world_pos.distance_to(global_position) <= RADIUS:
				node_clicked.emit(node_id, int(node_type))
				get_viewport().set_input_as_handled()

	elif event is InputEventMouseMotion:
		var world_pos := _screen_to_world(event.position)
		var now_hovered := world_pos.distance_to(global_position) <= RADIUS
		if now_hovered != _hovered:
			_hovered = now_hovered
			queue_redraw()


func _screen_to_world(screen_pos: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * screen_pos


func _draw() -> void:
	var fill: Color = FILL_COLORS.get(node_type, Color.WHITE)
	var border: Color = BORDER_COLORS.get(node_type, Color.BLACK)
	var radius := RADIUS * (1.08 if _hovered else 1.0)

	# Shadow
	draw_circle(Vector2(3, 3), radius, Color(0, 0, 0, 0.35))
	# Fill
	draw_circle(Vector2.ZERO, radius, fill)
	# Border
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, border, 3.0, true)

	# Inner icon
	var icon := _get_type_icon()
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-8, 8),
		icon,
		HORIZONTAL_ALIGNMENT_CENTER,
		-1,
		20,
		Color.WHITE
	)


func _get_type_icon() -> String:
	match node_type:
		NodeType.CAPITAL:    return "★"
		NodeType.SETTLEMENT: return "⌂"
		NodeType.ENEMY:      return "☠"
		NodeType.NEUTRAL:    return "?"
		NodeType.OPEN_LAND:  return "+"
	return "?"
