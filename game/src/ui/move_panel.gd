## MovePanel — Bottom bar for unit movement.
## Shows selected units, lets player cycle destination, confirms move.
extends PanelContainer

# ─── State ────────────────────────────────────────────────────────────────────
var _from_id: String        = ""
var _selected_units: Array  = []
var _destinations: Array    = []
var _dest_index: int        = 0
var _move_line: Line2D      = null   # reference injected by WorldMap

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _units_label: Label
var _dest_label: Label
var _turns_label: Label
var _prev_btn: Button
var _next_btn: Button
var _cancel_btn: Button
var _move_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top    = -120
	offset_bottom = 0
	add_theme_stylebox_override("panel", UITheme.make_panel_style(
		UITheme.BG_COLOR, UITheme.BORDER_COLOR, 2, 0))
	_build_layout()
	hide()


func _build_layout() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   12)
	margin.add_theme_constant_override("margin_right",  12)
	margin.add_theme_constant_override("margin_top",    10)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 20)
	margin.add_child(hbox)

	# Selected units display
	_units_label = Label.new()
	_units_label.text = "No units selected"
	UITheme.apply_label_style(_units_label, 13, UITheme.TEXT_COLOR)
	_units_label.custom_minimum_size = Vector2(180, 0)
	hbox.add_child(_units_label)

	# Separator
	hbox.add_child(_make_vsep())

	# Destination nav
	var nav_hbox := HBoxContainer.new()
	nav_hbox.add_theme_constant_override("separation", 6)
	hbox.add_child(nav_hbox)

	_prev_btn = Button.new()
	_prev_btn.text = "<"
	_prev_btn.custom_minimum_size = Vector2(32, 40)
	UITheme.apply_button_normal(_prev_btn, UITheme.BTN_COLOR)
	_prev_btn.pressed.connect(_on_prev_dest)
	nav_hbox.add_child(_prev_btn)

	_dest_label = Label.new()
	_dest_label.text = "— No destination —"
	UITheme.apply_label_style(_dest_label, 13, UITheme.ACCENT_COLOR)
	_dest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dest_label.custom_minimum_size = Vector2(160, 0)
	nav_hbox.add_child(_dest_label)

	_next_btn = Button.new()
	_next_btn.text = ">"
	_next_btn.custom_minimum_size = Vector2(32, 40)
	UITheme.apply_button_normal(_next_btn, UITheme.BTN_COLOR)
	_next_btn.pressed.connect(_on_next_dest)
	nav_hbox.add_child(_next_btn)

	# Separator
	hbox.add_child(_make_vsep())

	# Turns info
	_turns_label = Label.new()
	_turns_label.text = "— turns to arrive"
	UITheme.apply_label_style(_turns_label, 12, UITheme.TEXT_COLOR)
	_turns_label.custom_minimum_size = Vector2(120, 0)
	hbox.add_child(_turns_label)

	# Separator
	hbox.add_child(_make_vsep())

	# Action buttons
	_cancel_btn = Button.new()
	_cancel_btn.text = "Cancel"
	_cancel_btn.custom_minimum_size = Vector2(80, 44)
	UITheme.apply_button_normal(_cancel_btn, UITheme.BTN_COLOR)
	_cancel_btn.pressed.connect(_on_cancel)
	hbox.add_child(_cancel_btn)

	_move_btn = Button.new()
	_move_btn.text = "MOVE"
	_move_btn.custom_minimum_size = Vector2(100, 44)
	UITheme.apply_button_normal(_move_btn, UITheme.BTN_COLOR)
	_move_btn.pressed.connect(_on_move_confirm)
	hbox.add_child(_move_btn)


func _make_vsep() -> VSeparator:
	var sep := VSeparator.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UITheme.BORDER_COLOR
	sep.add_theme_stylebox_override("separator", style)
	return sep


# ─── Public API ───────────────────────────────────────────────────────────────

func setup(from_id: String, selected_units: Array, destinations: Array,
		move_line: Line2D) -> void:
	_from_id       = from_id
	_selected_units = selected_units
	_destinations  = destinations
	_dest_index    = 0
	_move_line     = move_line

	_refresh_units_label()
	_refresh_dest()
	show()


func _refresh_units_label() -> void:
	if _selected_units.is_empty():
		_units_label.text = "No units selected"
		return
	var parts: Array = []
	for u in _selected_units:
		parts.append("%s ×%d" % [u.get("type", "?").capitalize(), u.get("count", 1)])
	_units_label.text = "\n".join(parts)


func _refresh_dest() -> void:
	if _destinations.is_empty():
		_dest_label.text  = "No destinations"
		_turns_label.text = "—"
		_move_line_clear()
		return

	var dest_id: String = _destinations[_dest_index]
	# Determine destination display name
	var dest_name: String = dest_id
	if GameState.settlements.has(dest_id):
		dest_name = GameState.settlements[dest_id].get("name", dest_id)
	elif GameState.territories.has(dest_id):
		dest_name = GameState.territories[dest_id].get("name", dest_id)

	_dest_label.text  = dest_name
	_turns_label.text = "%d turn(s) to arrive" % _calc_turns(dest_id)

	_draw_move_line(dest_id)


func _calc_turns(dest_id: String) -> int:
	# Cost = 1 turn per ~800px of map distance, clamped 1-4
	var from_pos := _get_map_pos(_from_id)
	var to_pos   := _get_map_pos(dest_id)
	if from_pos == Vector2.ZERO or to_pos == Vector2.ZERO:
		return 1
	var dist: float = from_pos.distance_to(to_pos)
	return clampi(int(ceil(dist / 800.0)), 1, 4)


func _draw_move_line(dest_id: String) -> void:
	if _move_line == null:
		return
	_move_line.clear_points()

	var from_pos := _get_map_pos(_from_id)
	var to_pos   := _get_map_pos(dest_id)

	if from_pos != Vector2.ZERO and to_pos != Vector2.ZERO:
		_move_line.add_point(from_pos)
		_move_line.add_point(to_pos)
		_move_line.show()


func _move_line_clear() -> void:
	if _move_line:
		_move_line.clear_points()
		_move_line.hide()


func _get_map_pos(node_id: String) -> Vector2:
	if GameState.settlements.has(node_id):
		return GameState.settlements[node_id].get("map_position", Vector2.ZERO)
	if GameState.territories.has(node_id):
		return GameState.territories[node_id].get("map_position", Vector2.ZERO)
	return Vector2.ZERO


# ─── Button handlers ──────────────────────────────────────────────────────────

func _on_prev_dest() -> void:
	if _destinations.is_empty():
		return
	_dest_index = (_dest_index - 1 + _destinations.size()) % _destinations.size()
	_refresh_dest()


func _on_next_dest() -> void:
	if _destinations.is_empty():
		return
	_dest_index = (_dest_index + 1) % _destinations.size()
	_refresh_dest()


func _on_cancel() -> void:
	_move_line_clear()
	hide()


func _on_move_confirm() -> void:
	if _destinations.is_empty() or _selected_units.is_empty():
		EventBus.notification_pushed.emit("Select units and a destination.", "warning")
		return

	var dest_id: String = _destinations[_dest_index]
	var total_count := 0
	for u in _selected_units:
		total_count += u.get("count", 1)

	var turns := _calc_turns(dest_id)
	TurnManager.queue_action({
		"type":            "move_units",
		"from":            _from_id,
		"to":              dest_id,
		"count":           total_count,
		"units":           _selected_units,
		"turns_remaining": turns,
	})

	# Reserve the moving units from the origin so they're not counted as stationed there.
	# Removing them here, then re-adding them at the destination when units_moved fires.
	if GameState.settlements.has(_from_id):
		var src: Dictionary = GameState.settlements[_from_id]
		var src_units: Array = src.get("units", [])
		for moving_u in _selected_units:
			for i in src_units.size():
				if src_units[i].get("type", "") == moving_u.get("type", ""):
					src_units.remove_at(i)
					break
		src["units"] = src_units

	EventBus.notification_pushed.emit("Units moving to %s (%d turn(s))." % [dest_id, turns], "info")
	_move_line_clear()
	hide()
