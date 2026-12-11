## BarracksPanel — Opens when clicking a built Barracks in the settlement panel.
## Lists trainable units (filtered by barracks level), shows portrait + stats + cost,
## and queues a training action when TRAIN is pressed.
extends PanelContainer

const CHAR_DIR := "res://assets/sprites/characters/"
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
var _barracks_level: int   = 1
var _selected_unit_id: String = ""
var _units_data: Dictionary = {}

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _title: Label
var _list_vbox: VBoxContainer
var _portrait: TextureRect
var _preview_name: Label
var _preview_role: Label
var _preview_desc: Label
var _stats_box: HBoxContainer
var _cost_box: HBoxContainer
var _train_btn: Button
var _close_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left   = -380
	offset_top    = -260
	offset_right  =  380
	offset_bottom =  260
	add_theme_stylebox_override("panel", UITheme.make_panel_style())
	_load_units_data()
	_build_layout()
	hide()


func _load_units_data() -> void:
	var path := "res://data/units.json"
	if not FileAccess.file_exists(path):
		push_warning("BarracksPanel: units.json not found")
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(f.get_as_text()) == OK:
		_units_data = json.data
	f.close()


func _build_layout() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   14)
	margin.add_theme_constant_override("margin_right",  14)
	margin.add_theme_constant_override("margin_top",    12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)
	margin.add_child(root)

	# Header row
	var header := HBoxContainer.new()
	root.add_child(header)
	_title = Label.new()
	_title.text = "UNITS"
	UITheme.apply_label_style(_title, 18, UITheme.ACCENT_COLOR, true)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(28, 28)
	UITheme.apply_button_normal(_close_btn, UITheme.RED_BTN)
	_close_btn.pressed.connect(hide)
	header.add_child(_close_btn)
	root.add_child(UITheme.make_hsep())

	# Body: list | preview
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)

	# Left list
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(180, 0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	_list_vbox = VBoxContainer.new()
	_list_vbox.add_theme_constant_override("separation", 4)
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list_vbox)

	# Right preview
	var preview := VBoxContainer.new()
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	preview.add_theme_constant_override("separation", 6)
	body.add_child(preview)

	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(0, 180)
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.add_child(_portrait)

	_preview_name = Label.new()
	_preview_name.text = "Select a unit"
	UITheme.apply_label_style(_preview_name, 16, UITheme.ACCENT_COLOR, true)
	_preview_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview.add_child(_preview_name)

	_preview_role = Label.new()
	_preview_role.text = ""
	UITheme.apply_label_style(_preview_role, 11, UITheme.TEXT_COLOR)
	_preview_role.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview.add_child(_preview_role)

	_preview_desc = Label.new()
	_preview_desc.text = ""
	UITheme.apply_label_style(_preview_desc, 11, UITheme.TEXT_COLOR)
	_preview_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview.add_child(_preview_desc)

	# Stats (dots)
	_stats_box = HBoxContainer.new()
	_stats_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_stats_box.add_theme_constant_override("separation", 14)
	preview.add_child(_stats_box)

	preview.add_child(UITheme.make_hsep())

	_train_btn = Button.new()
	_train_btn.text = "TRAIN"
	_train_btn.custom_minimum_size = Vector2(0, 40)
	UITheme.apply_button_normal(_train_btn, UITheme.BTN_COLOR)
	_train_btn.disabled = true
	_train_btn.pressed.connect(_on_train_pressed)
	preview.add_child(_train_btn)

	# Cost row
	_cost_box = HBoxContainer.new()
	_cost_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_cost_box.add_theme_constant_override("separation", 10)
	preview.add_child(_cost_box)


# ─── Public API ───────────────────────────────────────────────────────────────

func setup(settlement_id: String, barracks_level: int = -1) -> void:
	_settlement_id = settlement_id
	if barracks_level < 0:
		barracks_level = _derive_barracks_level(settlement_id)
	_barracks_level = barracks_level
	_selected_unit_id = ""
	if barracks_level <= 0:
		_title.text = "UNITS — Build a Barracks first"
	else:
		_title.text = "UNITS — Barracks Lv.%d" % barracks_level
	_portrait.texture = null
	_preview_name.text = "Select a unit"
	_preview_role.text = ""
	_preview_desc.text = ""
	_train_btn.disabled = true
	_clear_box(_stats_box)
	_clear_box(_cost_box)
	_populate_list()
	show()


func _populate_list() -> void:
	for child in _list_vbox.get_children():
		child.queue_free()

	for uid in _units_data:
		var data: Dictionary = _units_data[uid]
		if data.get("faction", "") == "enemy":
			continue
		var req_lvl: int = int(data.get("requires_barracks_level", 1))
		var btn := Button.new()
		var unlocked: bool = req_lvl <= _barracks_level
		btn.text = data.get("name", uid) if unlocked else "%s (Lv.%d)" % [data.get("name", uid), req_lvl]
		btn.custom_minimum_size = Vector2(0, 36)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.disabled = not unlocked
		if unlocked:
			UITheme.apply_button_normal(btn, UITheme.BTN_COLOR)
			var u_id: String = uid
			btn.pressed.connect(func() -> void: _select_unit(u_id))
		else:
			UITheme.apply_button_normal(btn, UITheme.LOCKED_SLOT)
		_list_vbox.add_child(btn)


func _select_unit(uid: String) -> void:
	_selected_unit_id = uid
	var d: Dictionary = _units_data.get(uid, {})
	if d.is_empty():
		return
	_preview_name.text = "%s (×%d)" % [d.get("name", uid), int(d.get("stats", {}).get("count", 1))]
	_preview_role.text = d.get("type", "melee").to_upper()
	_preview_desc.text = d.get("description", "")

	# Portrait — use idle frame_000 east
	var sprite_dir: String = d.get("sprite_dir", uid)
	var portrait_path := CHAR_DIR + sprite_dir + "/animations/idle/east/frame_000.png"
	if ResourceLoader.exists(portrait_path):
		_portrait.texture = load(portrait_path)
	else:
		_portrait.texture = null

	# Build stat dots
	_clear_box(_stats_box)
	var stats: Dictionary = d.get("stats", {})
	_add_stat_dots("ATK", int(stats.get("attack", 1)))
	_add_stat_dots("SPD", int(stats.get("speed", 1)))
	_add_stat_dots("HP", int(stats.get("health", 1)))

	# Build cost row
	_clear_box(_cost_box)
	var turns: int = int(d.get("turns", 1))
	_add_turn_chip(turns)
	# Each unit takes 1 troop slot of the settlement cap.
	_add_text_chip("Slot", 1)
	var cost: Dictionary = d.get("cost", {})
	for key in cost:
		if int(cost[key]) > 0:
			_add_cost_chip(key, int(cost[key]))

	var can_afford: bool = _can_afford(cost)
	_train_btn.disabled = not can_afford
	UITheme.apply_button_normal(_train_btn, UITheme.BTN_COLOR if can_afford else UITheme.BTN_DISABLED)


func _add_stat_dots(label: String, value: int) -> void:
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 2)
	_stats_box.add_child(col)

	var dots := HBoxContainer.new()
	dots.alignment = BoxContainer.ALIGNMENT_CENTER
	dots.add_theme_constant_override("separation", 3)
	col.add_child(dots)
	for i in 3:
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(10, 10)
		var sb := StyleBoxFlat.new()
		sb.bg_color = UITheme.ACCENT_COLOR if i < value else Color(0.30, 0.25, 0.18, 1.0)
		sb.set_corner_radius_all(5)
		dot.add_theme_stylebox_override("panel", sb)
		dots.add_child(dot)

	var caption := Label.new()
	caption.text = label
	UITheme.apply_label_style(caption, 10, UITheme.TEXT_COLOR, true)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(caption)


const ICON_DIR := "res://assets/sprites/ui-elements/"
const ICON_MAP := {
	"food": "bread.png", "lumber": "wood.png", "stone": "stone.png",
	"metal": "metal.png", "valor": "valor.png", "iron_coins": "coins.png",
}

func _add_cost_chip(key: String, amount: int) -> void:
	var chip := HBoxContainer.new()
	chip.add_theme_constant_override("separation", 3)
	var icon := TextureRect.new()
	var path := ICON_DIR + str(ICON_MAP.get(key, "coins.png"))
	if ResourceLoader.exists(path):
		icon.texture = load(path)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2(22, 22)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	chip.add_child(icon)
	var lbl := Label.new()
	lbl.text = str(amount)
	UITheme.apply_label_style(lbl, 13, UITheme.TEXT_COLOR, true)
	chip.add_child(lbl)
	_cost_box.add_child(chip)


func _add_turn_chip(turns: int) -> void:
	_add_text_chip("Turns", turns)


func _add_text_chip(label: String, amount: int) -> void:
	var chip := Label.new()
	chip.text = "%s: %d" % [label, amount]
	UITheme.apply_label_style(chip, 12, UITheme.ACCENT_COLOR, true)
	_cost_box.add_child(chip)


func _can_afford(cost: Dictionary) -> bool:
	for key in cost:
		if RESOURCE_KEY_MAP.has(key):
			if ResourceManager.get_resource(RESOURCE_KEY_MAP[key]) < int(cost[key]):
				return false
	return true


func _clear_box(box: HBoxContainer) -> void:
	for c in box.get_children():
		c.queue_free()


# ─── Train action ─────────────────────────────────────────────────────────────

func _on_train_pressed() -> void:
	if _selected_unit_id == "":
		return
	var d: Dictionary = _units_data.get(_selected_unit_id, {})
	var cost: Dictionary = d.get("cost", {})
	var turns: int = int(d.get("turns", 1))

	# Check unit cap on settlement
	var s: Dictionary = GameState.get_settlement(_settlement_id)
	var cap: int = _calculate_unit_cap(s)
	if int(s.get("units", []).size()) >= cap:
		EventBus.notification_pushed.emit("Unit cap reached (%d/%d). Build/upgrade barracks for more." % [s.get("units", []).size(), cap], "warning")
		return

	var typed_cost: Dictionary = {}
	for key in cost:
		if RESOURCE_KEY_MAP.has(key):
			typed_cost[RESOURCE_KEY_MAP[key]] = int(cost[key])

	if not ResourceManager.spend(typed_cost):
		EventBus.notification_pushed.emit("Not enough resources!", "warning")
		return

	TurnManager.queue_action({
		"type":            "train_unit",
		"settlement_id":   _settlement_id,
		"unit_id":         _selected_unit_id,
		"count":           int(d.get("stats", {}).get("count", 1)),
		"turns_remaining": turns,
	})

	EventBus.notification_pushed.emit(
		"%s training — %d turn(s) to complete." % [d.get("name", _selected_unit_id), turns],
		"info"
	)
	hide()


# Unit cap = capital level + sum of all barracks levels in this settlement.
func _calculate_unit_cap(s: Dictionary) -> int:
	var base: int = int(s.get("level", 1))
	var bonus: int = 0
	for raw in s.get("structures", []):
		if typeof(raw) == TYPE_STRING and raw.begins_with("barracks_lv"):
			bonus += int(raw.split("lv")[1])
	return base + bonus


func _derive_barracks_level(sid: String) -> int:
	var s: Dictionary = GameState.get_settlement(sid)
	var best: int = 0
	for raw in s.get("structures", []):
		if typeof(raw) == TYPE_STRING and raw.begins_with("barracks_lv"):
			best = max(best, int(raw.split("lv")[1]))
	return best
