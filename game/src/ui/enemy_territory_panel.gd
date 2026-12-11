## EnemyTerritoryPanel — Left sidebar for enemy territory nodes.
## Shows enemies, stationed units, rewards, and battle/move actions.
extends PanelContainer

const PANEL_WIDTH       := 340
const TOTAL_UNIT_SLOTS  := 8

# ─── State ────────────────────────────────────────────────────────────────────
var _territory_id: String = ""
var _selected_unit_indices: Array[int] = []

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _header_label: Label
var _name_label: Label
var _enemy_vbox: VBoxContainer
var _unit_grid: GridContainer
var _rewards_label: Label
var _info_popup: Label
var _battle_btn: Button
var _move_btn: Button
var _close_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_LEFT_WIDE)
	offset_right  = PANEL_WIDTH
	offset_bottom = 0
	add_theme_stylebox_override("panel", UITheme.make_panel_style(
		UITheme.BG_COLOR, UITheme.BORDER_COLOR, 2, 0))
	_build_layout()
	hide()


func _build_layout() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   12)
	margin.add_theme_constant_override("margin_right",  12)
	margin.add_theme_constant_override("margin_top",    12)
	margin.add_theme_constant_override("margin_bottom", 12)
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(margin)
	margin.add_child(root)

	# Header (red-tinted)
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel",
		UITheme.make_panel_style(Color(0.35, 0.08, 0.08, 1.0), UITheme.BORDER_COLOR))
	root.add_child(header_panel)

	var header_hbox := HBoxContainer.new()
	header_panel.add_child(header_hbox)

	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(28, 28)
	UITheme.apply_button_normal(_close_btn, UITheme.RED_BTN)
	_close_btn.pressed.connect(hide)
	header_hbox.add_child(_close_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(spacer)

	_header_label = Label.new()
	_header_label.text = "ENEMY TERRITORY"
	UITheme.apply_label_style(_header_label, 14, Color(1.0, 0.55, 0.55, 1.0), true)
	header_hbox.add_child(_header_label)

	# Name
	_name_label = Label.new()
	_name_label.text = "Territory"
	UITheme.apply_label_style(_name_label, 18, UITheme.TEXT_COLOR, true)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_name_label)

	root.add_child(UITheme.make_hsep())

	# Enemies section
	var enemies_title := Label.new()
	enemies_title.text = "ENEMIES"
	UITheme.apply_label_style(enemies_title, 12, UITheme.ACCENT_COLOR, true)
	root.add_child(enemies_title)

	_enemy_vbox = VBoxContainer.new()
	_enemy_vbox.add_theme_constant_override("separation", 4)
	root.add_child(_enemy_vbox)

	# Info popup (hidden by default, shows on enemy click)
	_info_popup = Label.new()
	_info_popup.text = ""
	UITheme.apply_label_style(_info_popup, 11, UITheme.TEXT_COLOR)
	_info_popup.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_popup.hide()
	root.add_child(_info_popup)

	root.add_child(UITheme.make_hsep())

	# Stationed units
	var units_title := Label.new()
	units_title.text = "STATIONED UNITS"
	UITheme.apply_label_style(units_title, 12, UITheme.ACCENT_COLOR, true)
	root.add_child(units_title)

	_unit_grid = GridContainer.new()
	_unit_grid.columns = 4
	_unit_grid.add_theme_constant_override("h_separation", 6)
	_unit_grid.add_theme_constant_override("v_separation", 6)
	root.add_child(_unit_grid)

	root.add_child(UITheme.make_hsep())

	# Rewards
	_rewards_label = Label.new()
	_rewards_label.text = "REWARDS: —"
	UITheme.apply_label_style(_rewards_label, 13, UITheme.ACCENT_COLOR)
	root.add_child(_rewards_label)

	root.add_child(UITheme.make_hsep())

	# Action buttons
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	root.add_child(btn_row)

	_move_btn = Button.new()
	_move_btn.text = "MOVE"
	_move_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_move_btn.custom_minimum_size = Vector2(0, 40)
	UITheme.apply_button_normal(_move_btn, UITheme.BTN_COLOR)
	_move_btn.pressed.connect(_on_move_pressed)
	btn_row.add_child(_move_btn)

	_battle_btn = Button.new()
	_battle_btn.text = "BATTLE"
	_battle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_battle_btn.custom_minimum_size = Vector2(0, 40)
	UITheme.apply_button_normal(_battle_btn, UITheme.RED_BTN)
	_battle_btn.pressed.connect(_on_battle_pressed)
	btn_row.add_child(_battle_btn)


# ─── Public API ───────────────────────────────────────────────────────────────

func setup(territory_id: String) -> void:
	_territory_id = territory_id
	_selected_unit_indices.clear()
	_info_popup.hide()
	_refresh()
	show()


func _refresh() -> void:
	var t: Dictionary = GameState.get_territory(_territory_id)
	if t.is_empty():
		# Fall back to settlements (enemy settlements live there in current build)
		t = GameState.get_settlement(_territory_id)
	if t.is_empty():
		return

	_name_label.text = t.get("name", "Unknown").to_upper()
	_rebuild_enemy_list(t)
	_rebuild_unit_slots()
	_rebuild_rewards(t)


func _rebuild_enemy_list(t: Dictionary) -> void:
	for child in _enemy_vbox.get_children():
		child.queue_free()

	var enemy_units: Array = t.get("enemy_units", [])
	for u in enemy_units:
		var unit_type: String = u.get("type", "unknown")
		var count: int        = u.get("count", 1)
		var btn := Button.new()
		btn.text = "☠ %s  ×%d" % [unit_type.capitalize(), count]
		btn.custom_minimum_size = Vector2(0, 36)
		UITheme.apply_button_normal(btn, Color(0.30, 0.10, 0.10, 1.0))
		var utype := unit_type
		btn.pressed.connect(func(): _show_enemy_info(utype))
		_enemy_vbox.add_child(btn)


func _rebuild_unit_slots() -> void:
	for child in _unit_grid.get_children():
		child.queue_free()

	# Read stationed units from settlement entry (raider_outpost etc.)
	var stationed: Array = []
	if GameState.settlements.has(_territory_id):
		stationed = GameState.settlements[_territory_id].get("units", [])

	for i in TOTAL_UNIT_SLOTS:
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(64, 48)

		if i < stationed.size():
			var u: Dictionary = stationed[i]
			slot_btn.text = "%s\n×%d" % [u.get("type", "?").capitalize(), int(u.get("count", 1))]
			UITheme.apply_button_normal(slot_btn, UITheme.PANEL_COLOR)
		elif i >= 4:
			slot_btn.text = "🔒"
			slot_btn.disabled = true
			slot_btn.add_theme_stylebox_override("normal", UITheme.make_slot_style(UITheme.LOCKED_SLOT))
			slot_btn.add_theme_stylebox_override("disabled", UITheme.make_slot_style(UITheme.LOCKED_SLOT))
		else:
			slot_btn.text = "—"
			slot_btn.disabled = true
			slot_btn.add_theme_stylebox_override("normal", UITheme.make_slot_style(UITheme.EMPTY_SLOT))
			slot_btn.add_theme_stylebox_override("disabled", UITheme.make_slot_style(UITheme.EMPTY_SLOT))

		slot_btn.add_theme_font_size_override("font_size", 11)
		_unit_grid.add_child(slot_btn)


func _rebuild_rewards(t: Dictionary) -> void:
	var rewards: Dictionary = t.get("rewards", {})
	if rewards.is_empty():
		_rewards_label.text = "REWARDS: None"
		return
	var parts: Array = []
	for key in rewards:
		parts.append("%s: %d" % [key.capitalize(), rewards[key]])
	_rewards_label.text = "REWARDS: " + "  |  ".join(parts)


func _show_enemy_info(unit_type: String) -> void:
	# Load from units.json
	var path := "res://data/units.json"
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		f.close()
		return
	f.close()
	var units_data: Dictionary = json.data
	var u: Dictionary = units_data.get(unit_type, {})
	if u.is_empty():
		return
	_info_popup.text = "%s\n%s\nATK:%d  DEF:%d  SPD:%d" % [
		u.get("name", unit_type),
		u.get("description", ""),
		u.get("stats", {}).get("attack", 0),
		u.get("stats", {}).get("defense", 0),
		u.get("stats", {}).get("speed", 0),
	]
	_info_popup.show()


# ─── Button handlers ──────────────────────────────────────────────────────────

func _on_battle_pressed() -> void:
	var t: Dictionary = GameState.get_territory(_territory_id)
	if t.is_empty():
		t = GameState.get_settlement(_territory_id)

	# Use units stationed AT this enemy territory only (they have to march here first).
	var player_units: Array = []
	if GameState.settlements.has(_territory_id):
		player_units = GameState.settlements[_territory_id].get("units", []).duplicate(true)

	if player_units.is_empty():
		EventBus.notification_pushed.emit("Move units here before attacking.", "warning")
		return

	var attacker := {
		"settlement_id": "player",
		"units": player_units,
	}
	var defender := {
		"territory_id": _territory_id,
		"units": t.get("enemy_units", []),
		"rewards": t.get("rewards", {}),
	}

	# Start battle immediately
	EventBus.battle_started.emit(attacker, defender)
	hide()


func _on_move_pressed() -> void:
	EventBus.panel_open_requested.emit("move_units", {
		"settlement_id": "border_town",
		"selected_units": [],
		"destination": _territory_id,
	})
	hide()
