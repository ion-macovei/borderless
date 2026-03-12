## BuildPanel — Structure selection popup.
## Lists all buildable structures, previews the selected one, and queues the build.
extends PanelContainer

const RESOURCE_KEY_MAP := {
	"iron_coins": ResourceManager.ResourceType.IRON_COINS,
	"food":       ResourceManager.ResourceType.FOOD,
	"lumber":     ResourceManager.ResourceType.LUMBER,
	"stone":      ResourceManager.ResourceType.STONE,
	"metal":      ResourceManager.ResourceType.METAL,
	"valor":      ResourceManager.ResourceType.VALOR,
}

# ─── State ────────────────────────────────────────────────────────────────────
var _settlement_id: String = ""
var _slot_index: int = 0
var _selected_id: String = ""
var _structures_data: Dictionary = {}

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _list_vbox: VBoxContainer
var _preview_name: Label
var _preview_desc: Label
var _preview_cost: Label
var _build_btn: Button
var _close_btn: Button


func _ready() -> void:
	# Center-right placement
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left   = -340
	offset_top    = -250
	offset_right  =  340
	offset_bottom =  250
	add_theme_stylebox_override("panel", UITheme.make_panel_style())
	_load_structures_data()
	_build_layout()
	hide()


func _load_structures_data() -> void:
	var path := "res://data/structures.json"
	if not FileAccess.file_exists(path):
		push_warning("BuildPanel: structures.json not found")
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(f.get_as_text()) == OK:
		_structures_data = json.data
	f.close()


func _build_layout() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   12)
	margin.add_theme_constant_override("margin_right",  12)
	margin.add_theme_constant_override("margin_top",    12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)
	margin.add_child(root)

	# Title row
	var title_row := HBoxContainer.new()
	root.add_child(title_row)

	var title := Label.new()
	title.text = "STRUCTURES"
	UITheme.apply_label_style(title, 16, UITheme.ACCENT_COLOR, true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)

	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(28, 28)
	UITheme.apply_button_normal(_close_btn, UITheme.RED_BTN)
	_close_btn.pressed.connect(hide)
	title_row.add_child(_close_btn)

	root.add_child(UITheme.make_hsep())

	# Main content: list | preview
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(hbox)

	# Left: scrollable list
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(220, 0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbox.add_child(scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.add_theme_constant_override("separation", 4)
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list_vbox)

	# Vertical separator
	var vsep := VSeparator.new()
	var vsep_style := StyleBoxFlat.new()
	vsep_style.bg_color = UITheme.BORDER_COLOR
	vsep.add_theme_stylebox_override("separator", vsep_style)
	hbox.add_child(vsep)

	# Right: preview
	var preview_vbox := VBoxContainer.new()
	preview_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_vbox.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	preview_vbox.add_theme_constant_override("separation", 8)
	hbox.add_child(preview_vbox)

	_preview_name = Label.new()
	_preview_name.text = "Select a structure"
	UITheme.apply_label_style(_preview_name, 15, UITheme.ACCENT_COLOR, true)
	preview_vbox.add_child(_preview_name)

	_preview_desc = Label.new()
	_preview_desc.text = ""
	UITheme.apply_label_style(_preview_desc, 12, UITheme.TEXT_COLOR)
	_preview_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_vbox.add_child(_preview_desc)

	_preview_cost = Label.new()
	_preview_cost.text = ""
	UITheme.apply_label_style(_preview_cost, 12, UITheme.TEXT_COLOR)
	preview_vbox.add_child(_preview_cost)

	preview_vbox.add_child(UITheme.make_hsep())

	_build_btn = Button.new()
	_build_btn.text = "BUILD"
	_build_btn.custom_minimum_size = Vector2(0, 40)
	UITheme.apply_button_normal(_build_btn, UITheme.BTN_COLOR)
	_build_btn.disabled = true
	_build_btn.pressed.connect(_on_build_pressed)
	preview_vbox.add_child(_build_btn)


# ─── Public API ───────────────────────────────────────────────────────────────

func setup(settlement_id: String, slot_index: int) -> void:
	_settlement_id = settlement_id
	_slot_index    = slot_index
	_selected_id   = ""
	_build_btn.disabled = true
	_preview_name.text = "Select a structure"
	_preview_desc.text = ""
	_preview_cost.text = ""
	_populate_list()
	show()


func _populate_list() -> void:
	for child in _list_vbox.get_children():
		child.queue_free()

	var s: Dictionary = GameState.get_settlement(_settlement_id)
	var built: Array = s.get("structures", [])
	var barracks_level := _get_barracks_level(built)

	for struct_id in _structures_data:
		# Skip already-built (first level only for now)
		var already_built := false
		for b in built:
			if b != "" and b.begins_with(struct_id):
				already_built = true
				break
		if already_built:
			continue

		var btn := Button.new()
		btn.text = _structures_data[struct_id].get("name", struct_id)
		btn.custom_minimum_size = Vector2(0, 36)
		UITheme.apply_button_normal(btn, UITheme.BTN_COLOR)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var sid: String = struct_id
		btn.pressed.connect(func(): _select_structure(sid))
		_list_vbox.add_child(btn)


func _select_structure(struct_id: String) -> void:
	_selected_id = struct_id
	var data: Dictionary = _structures_data.get(struct_id, {})
	var level_data: Dictionary = data.get("levels", {}).get("1", {})

	_preview_name.text = data.get("name", struct_id)
	_preview_desc.text = data.get("description", "")

	var cost: Dictionary = level_data.get("cost", {})
	var turns: int       = level_data.get("turns", 1)
	_preview_cost.text  = _format_cost(cost, turns)

	# Check affordability
	var can_afford := _can_afford(cost)
	_build_btn.disabled = not can_afford
	if can_afford:
		UITheme.apply_button_normal(_build_btn, UITheme.BTN_COLOR)
	else:
		UITheme.apply_button_normal(_build_btn, UITheme.BTN_DISABLED)
		_preview_cost.add_theme_color_override("font_color", UITheme.WARN_COLOR)


func _format_cost(cost: Dictionary, turns: int) -> String:
	var parts: Array = []
	parts.append("Turns: %d" % turns)
	for key in cost:
		if cost[key] > 0:
			parts.append("%s: %d" % [key.capitalize(), cost[key]])
	return "Cost: " + " | ".join(parts)


func _can_afford(cost: Dictionary) -> bool:
	for key in cost:
		if RESOURCE_KEY_MAP.has(key):
			var rtype := RESOURCE_KEY_MAP[key] as ResourceManager.ResourceType
			if ResourceManager.get_resource(rtype) < cost[key]:
				return false
	return true


func _get_barracks_level(built: Array) -> int:
	for b in built:
		if b.begins_with("barracks_lv"):
			return int(b.split("lv")[1])
	return 0


# ─── Build action ─────────────────────────────────────────────────────────────

func _on_build_pressed() -> void:
	if _selected_id == "":
		return
	var data: Dictionary = _structures_data.get(_selected_id, {})
	var level_data: Dictionary = data.get("levels", {}).get("1", {})
	var cost: Dictionary = level_data.get("cost", {})
	var turns: int       = level_data.get("turns", 1)

	# Convert string keys to ResourceType
	var typed_cost: Dictionary = {}
	for key in cost:
		if RESOURCE_KEY_MAP.has(key):
			typed_cost[RESOURCE_KEY_MAP[key]] = cost[key]

	if not ResourceManager.spend(typed_cost):
		EventBus.notification_pushed.emit("Not enough resources!", "warning")
		return

	var structure_id := "%s_lv1" % _selected_id
	TurnManager.queue_action({
		"type":          "build_structure",
		"settlement_id": _settlement_id,
		"structure_id":  structure_id,
		"turns_remaining": turns,
	})

	EventBus.notification_pushed.emit(
		"%s queued — %d turn(s) to complete." % [data.get("name", _selected_id), turns],
		"info"
	)
	hide()
