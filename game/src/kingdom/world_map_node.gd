## WorldMapNode — A clickable territory/settlement on the world map.
## Handles its own visual drawing and click detection.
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

	$Area2D.input_pickable = true
	$Area2D.mouse_entered.connect(_on_hover_enter)
	$Area2D.mouse_exited.connect(_on_hover_exit)
	$Area2D.input_event.connect(_on_input_event)


func setup(id: String, name: String, type: NodeType) -> void:
	node_id = id
	display_name = name
	node_type = type
	if _label:
		_label.text = display_name
	queue_redraw()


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

	# Inner icon placeholder (first letter of type)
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


func _on_hover_enter() -> void:
	_hovered = true
	queue_redraw()


func _on_hover_exit() -> void:
	_hovered = false
	queue_redraw()


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			node_clicked.emit(node_id, node_type)


func _get_type_icon() -> String:
	match node_type:
		NodeType.CAPITAL:    return "★"
		NodeType.SETTLEMENT: return "⌂"
		NodeType.ENEMY:      return "☠"
		NodeType.NEUTRAL:    return "?"
		NodeType.OPEN_LAND:  return "+"
	return "?"
