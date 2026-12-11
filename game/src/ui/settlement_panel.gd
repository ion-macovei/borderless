## SettlementPanel — Left sidebar showing settlement details.
## Shows structure slots, unit slots, and action buttons.
## All children built in code via _ready().
extends PanelContainer

const TOTAL_STRUCTURE_SLOTS := 6
const TOTAL_UNIT_SLOTS      := 8
const PANEL_WIDTH           := 380

# ─── State ────────────────────────────────────────────────────────────────────
var _settlement_id: String = ""
var _selected_unit_indices: Array[int] = []

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _badge_label: Label
var _name_label: Label
var _type_label: Label
var _upgrade_btn: Button
var _structure_grid: GridContainer
var _unit_grid: GridContainer
var _move_btn: Button
var _close_btn: Button


func _ready() -> void:
	# Panel geometry — left side, full height
	set_anchors_preset(Control.PRESET_LEFT_WIDE)
	offset_right   = PANEL_WIDTH
	offset_bottom  = 0
	add_theme_stylebox_override("panel", UITheme.make_panel_style(
		UITheme.BG_COLOR, UITheme.BORDER_COLOR, 2, 0))

	_build_layout()
	hide()

	EventBus.structure_built.connect(_on_structure_built)
	EventBus.unit_trained.connect(_on_unit_trained)


func _build_layout() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	# Margin padding
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   12)
	margin.add_theme_constant_override("margin_right",  12)
	margin.add_theme_constant_override("margin_top",    12)
	margin.add_theme_constant_override("margin_bottom", 12)
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(margin)
	margin.add_child(root)

	# ── Header ────────────────────────────────────────────────────────────────
	var header := HBoxContainer.new()
	root.add_child(header)

	# Close button
	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(28, 28)
	UITheme.apply_button_normal(_close_btn, UITheme.RED_BTN)
	_close_btn.pressed.connect(hide)
	header.add_child(_close_btn)

	var spacer1 := Control.new()
	spacer1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer1)

	_badge_label = Label.new()
	_badge_label.text = "[Lv.1]"
	UITheme.apply_label_style(_badge_label, 12, UITheme.ACCENT_COLOR, true)
	header.add_child(_badge_label)

	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer2)

	_upgrade_btn = Button.new()
	_upgrade_btn.text = "Upgrade"
	_upgrade_btn.custom_minimum_size = Vector2(70, 28)
	UITheme.apply_button_normal(_upgrade_btn, UITheme.BTN_COLOR)
	_upgrade_btn.pressed.connect(_on_upgrade_pressed)
	header.add_child(_upgrade_btn)

	# Settlement name
	_name_label = Label.new()
	_name_label.text = "SETTLEMENT"
	UITheme.apply_label_style(_name_label, 22, UITheme.ACCENT_COLOR, true)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_name_label)

	root.add_child(UITheme.make_hsep())

	# Type row
	var type_row := HBoxContainer.new()
	root.add_child(type_row)

	_type_label = Label.new()
	_type_label.text = "CAPITAL"
	UITheme.apply_label_style(_type_label, 12, UITheme.TEXT_COLOR)
	type_row.add_child(_type_label)

	root.add_child(UITheme.make_hsep())

	# ── Structures ────────────────────────────────────────────────────────────
	var struct_label := Label.new()
	struct_label.text = "STRUCTURES"
	UITheme.apply_label_style(struct_label, 13, UITheme.ACCENT_COLOR, true)
	root.add_child(struct_label)

	_structure_grid = GridContainer.new()
	_structure_grid.columns = 2
	_structure_grid.add_theme_constant_override("h_separation", 6)
	_structure_grid.add_theme_constant_override("v_separation", 6)
	root.add_child(_structure_grid)

	root.add_child(UITheme.make_hsep())

	# ── Units ─────────────────────────────────────────────────────────────────
	var unit_label := Label.new()
	unit_label.text = "UNITS"
	UITheme.apply_label_style(unit_label, 13, UITheme.ACCENT_COLOR, true)
	root.add_child(unit_label)

	_unit_grid = GridContainer.new()
	_unit_grid.columns = 4
	_unit_grid.add_theme_constant_override("h_separation", 6)
	_unit_grid.add_theme_constant_override("v_separation", 6)
	root.add_child(_unit_grid)

	root.add_child(UITheme.make_hsep())

	# ── Move button ───────────────────────────────────────────────────────────
	_move_btn = Button.new()
	_move_btn.text = "MOVE UNITS"
	_move_btn.custom_minimum_size = Vector2(0, 38)
	UITheme.apply_button_normal(_move_btn, UITheme.BTN_COLOR)
	_move_btn.pressed.connect(_on_move_pressed)
	root.add_child(_move_btn)


# ─── Public API ───────────────────────────────────────────────────────────────

func setup(settlement_id: String) -> void:
	_settlement_id = settlement_id
	_selected_unit_indices.clear()
	_refresh()
	show()


func _refresh() -> void:
	var s: Dictionary = GameState.get_settlement(_settlement_id)
	if s.is_empty():
		return

	var level: int = s.get("level", 1)
	_badge_label.text = "[Lv.%d]" % level
	_name_label.text  = s.get("name", "Unknown").to_upper()
	_type_label.text  = s.get("type", "settlement").to_upper()

	# Structure slots unlock: Lv1=2, Lv2=3, Lv3=4, Lv4=4
	var unlocked_slots: int = clampi(level + 1, 2, 4)
	_rebuild_structure_slots(s, unlocked_slots)
	_rebuild_unit_slots(s, level)


func _rebuild_structure_slots(s: Dictionary, unlocked: int) -> void:
	for child in _structure_grid.get_children():
		child.queue_free()

	var structures: Array = s.get("structures", [])
	# Pad to TOTAL_STRUCTURE_SLOTS
	while structures.size() < TOTAL_STRUCTURE_SLOTS:
		structures.append("")

	for i in TOTAL_STRUCTURE_SLOTS:
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(160, 52)

		if i >= unlocked:
			# Locked slot
			slot_btn.text = "🔒"
			slot_btn.disabled = true
			slot_btn.add_theme_stylebox_override("normal", UITheme.make_slot_style(UITheme.LOCKED_SLOT))
			slot_btn.add_theme_stylebox_override("disabled", UITheme.make_slot_style(UITheme.LOCKED_SLOT))
		elif structures[i] == "" or structures[i] == null:
			# Empty buildable slot
			slot_btn.text = "+ EMPTY"
			UITheme.apply_button_normal(slot_btn, UITheme.EMPTY_SLOT)
			var slot_idx := i
			slot_btn.pressed.connect(func():
				EventBus.panel_open_requested.emit("build_structure", {
					"settlement_id": _settlement_id,
					"slot_index": slot_idx
				})
			)
		else:
			# Filled slot — parse "barracks_lv2" → "Barracks Lv.2"
			var raw: String = structures[i]
			var display := _format_structure_id(raw)
			slot_btn.text = display
			UITheme.apply_button_normal(slot_btn, UITheme.PANEL_COLOR)
			# Filled-slot click opens Structure Info panel (sprite, stats, UPGRADE).
			var slot_idx_filled := i
			var raw_id := raw
			slot_btn.pressed.connect(func() -> void:
				EventBus.panel_open_requested.emit("structure_info", {
					"settlement_id": _settlement_id,
					"slot_index":    slot_idx_filled,
					"structure_id":  raw_id,
				})
			)

		slot_btn.add_theme_font_size_override("font_size", 12)
		_structure_grid.add_child(slot_btn)


func _rebuild_unit_slots(s: Dictionary, level: int) -> void:
	for child in _unit_grid.get_children():
		child.queue_free()

	var units: Array = s.get("units", [])
	# Unit cap = capital level + sum of barracks levels (matches BarracksPanel cap rule).
	var barracks_total: int = 0
	for raw in s.get("structures", []):
		if typeof(raw) == TYPE_STRING and raw.begins_with("barracks_lv"):
			barracks_total += int(raw.split("lv")[1])
	var unlocked_unit_slots: int = clampi(level + barracks_total, 2, TOTAL_UNIT_SLOTS)

	# Flatten units array into a per-slot list
	var flat_units: Array = []
	for u in units:
		flat_units.append(u)

	for i in TOTAL_UNIT_SLOTS:
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(76, 52)

		if i >= unlocked_unit_slots:
			slot_btn.text = "🔒"
			slot_btn.disabled = true
			slot_btn.add_theme_stylebox_override("normal", UITheme.make_slot_style(UITheme.LOCKED_SLOT))
			slot_btn.add_theme_stylebox_override("disabled", UITheme.make_slot_style(UITheme.LOCKED_SLOT))
		elif i < flat_units.size():
			var u: Dictionary = flat_units[i]
			slot_btn.text = "%s\n×%d" % [u.get("type", "?").capitalize(), u.get("count", 1)]
			var is_selected := _selected_unit_indices.has(i)
			var bg := UITheme.ACCENT_COLOR.darkened(0.3) if is_selected else UITheme.PANEL_COLOR
			UITheme.apply_button_normal(slot_btn, bg)
			var slot_idx := i
			slot_btn.pressed.connect(func(): _toggle_unit_selection(slot_idx))
		else:
			# Empty unit slot — click to train a unit
			slot_btn.text = "+"
			UITheme.apply_button_normal(slot_btn, UITheme.EMPTY_SLOT)
			slot_btn.pressed.connect(func() -> void:
				EventBus.panel_open_requested.emit("train_units", {
					"settlement_id": _settlement_id,
				})
			)

		slot_btn.add_theme_font_size_override("font_size", 11)
		_unit_grid.add_child(slot_btn)


func _toggle_unit_selection(idx: int) -> void:
	if _selected_unit_indices.has(idx):
		_selected_unit_indices.erase(idx)
	else:
		_selected_unit_indices.append(idx)
	var s: Dictionary = GameState.get_settlement(_settlement_id)
	_rebuild_unit_slots(s, s.get("level", 1))


func _format_structure_id(raw: String) -> String:
	# "barracks_lv2" → "Barracks\nLv.2"
	var parts := raw.split("_lv")
	if parts.size() == 2:
		return "%s\nLv.%s" % [parts[0].capitalize(), parts[1]]
	return raw.capitalize()


# ─── Button handlers ──────────────────────────────────────────────────────────

func _on_upgrade_pressed() -> void:
	EventBus.notification_pushed.emit("Upgrade not yet implemented.", "info")


func _on_move_pressed() -> void:
	var s: Dictionary = GameState.get_settlement(_settlement_id)
	var units: Array = s.get("units", [])
	var selected_units: Array = []
	for idx in _selected_unit_indices:
		if idx < units.size():
			selected_units.append(units[idx])

	if selected_units.is_empty():
		EventBus.notification_pushed.emit("Select units to move first.", "warning")
		return

	EventBus.panel_open_requested.emit("move_units", {
		"settlement_id": _settlement_id,
		"selected_units": selected_units,
	})


# ─── EventBus listeners ───────────────────────────────────────────────────────

func _on_structure_built(settlement_id: String, _structure_id: String) -> void:
	if settlement_id == _settlement_id and visible:
		_refresh()


func _on_unit_trained(settlement_id: String, _unit_type: String) -> void:
	if settlement_id == _settlement_id and visible:
		_refresh()
