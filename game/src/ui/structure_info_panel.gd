## StructureInfoPanel — Opens when clicking a built structure (e.g. Barracks Lv.1).
## Shows building sprite, current production/effect, and an UPGRADE button with cost.
extends PanelContainer

const SETTLE_SPRITE_DIR := "res://assets/sprites/settlements/"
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
var _slot_index: int       = 0
var _structure_id: String  = ""   # full id, e.g. "barracks_lv1"
var _base_id: String       = ""   # e.g. "barracks"
var _current_level: int    = 1
var _structures_data: Dictionary = {}

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _title: Label
var _sprite: TextureRect
var _level_label: Label
var _desc: Label
var _effect_label: Label
var _upgrade_btn: Button
var _upgrade_cost: HBoxContainer
var _close_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left   = -300
	offset_top    = -240
	offset_right  =  300
	offset_bottom =  240
	add_theme_stylebox_override("panel", UITheme.make_panel_style())
	_load_structures_data()
	_build_layout()
	hide()


func _load_structures_data() -> void:
	var path := "res://data/structures.json"
	if not FileAccess.file_exists(path):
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
	margin.add_theme_constant_override("margin_left",   14)
	margin.add_theme_constant_override("margin_right",  14)
	margin.add_theme_constant_override("margin_top",    12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)
	margin.add_child(root)

	# Header
	var header := HBoxContainer.new()
	root.add_child(header)
	_title = Label.new()
	_title.text = "STRUCTURE"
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

	# Sprite preview
	_sprite = TextureRect.new()
	_sprite.custom_minimum_size = Vector2(0, 160)
	_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(_sprite)

	_level_label = Label.new()
	_level_label.text = "Lv. 1"
	UITheme.apply_label_style(_level_label, 14, UITheme.ACCENT_COLOR, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_level_label)

	_desc = Label.new()
	_desc.text = ""
	UITheme.apply_label_style(_desc, 12, UITheme.TEXT_COLOR)
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_desc)

	_effect_label = Label.new()
	_effect_label.text = ""
	UITheme.apply_label_style(_effect_label, 12, UITheme.ACCENT_COLOR, true)
	_effect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_effect_label)

	root.add_child(UITheme.make_hsep())

	_upgrade_btn = Button.new()
	_upgrade_btn.text = "UPGRADE"
	_upgrade_btn.custom_minimum_size = Vector2(0, 40)
	UITheme.apply_button_normal(_upgrade_btn, UITheme.BTN_COLOR)
	_upgrade_btn.pressed.connect(_on_upgrade_pressed)
	root.add_child(_upgrade_btn)

	_upgrade_cost = HBoxContainer.new()
	_upgrade_cost.alignment = BoxContainer.ALIGNMENT_CENTER
	_upgrade_cost.add_theme_constant_override("separation", 10)
	root.add_child(_upgrade_cost)


# ─── Public API ───────────────────────────────────────────────────────────────

func setup(settlement_id: String, slot_index: int, structure_id: String) -> void:
	_settlement_id = settlement_id
	_slot_index = slot_index
	_structure_id = structure_id

	# Parse "barracks_lv1" → base "barracks", level 1
	var parts := structure_id.split("_lv")
	if parts.size() < 2:
		_base_id = structure_id
		_current_level = 1
	else:
		_base_id = parts[0]
		_current_level = int(parts[1])

	var data: Dictionary = _structures_data.get(_base_id, {})
	_title.text = data.get("name", _base_id.capitalize()).to_upper()
	_level_label.text = "Level %d" % _current_level
	_desc.text = data.get("description", "")

	# Load sprite
	var sprite_path := SETTLE_SPRITE_DIR + "%s_l%d.png" % [_base_id, _current_level]
	if ResourceLoader.exists(sprite_path):
		_sprite.texture = load(sprite_path)
	else:
		_sprite.texture = null

	# Current-level effect text
	var cur_level_data: Dictionary = data.get("levels", {}).get(str(_current_level), {})
	_effect_label.text = _format_effect(cur_level_data)

	# Upgrade options
	_clear_box(_upgrade_cost)
	var next_level: int = _current_level + 1
	var next_data: Dictionary = data.get("levels", {}).get(str(next_level), {})
	if next_data.is_empty():
		_upgrade_btn.text = "MAX LEVEL"
		_upgrade_btn.disabled = true
		UITheme.apply_button_normal(_upgrade_btn, UITheme.BTN_DISABLED)
	else:
		_upgrade_btn.text = "UPGRADE → Lv.%d" % next_level
		var cost: Dictionary = next_data.get("cost", {})
		var turns: int = int(next_data.get("turns", 1))
		_add_turn_chip(turns)
		for key in cost:
			if int(cost[key]) > 0:
				_add_cost_chip(key, int(cost[key]))
		var can_afford := _can_afford(cost)
		_upgrade_btn.disabled = not can_afford
		UITheme.apply_button_normal(_upgrade_btn, UITheme.BTN_COLOR if can_afford else UITheme.BTN_DISABLED)

	show()


func _format_effect(level_data: Dictionary) -> String:
	if level_data.is_empty():
		return ""
	var prod: Dictionary = level_data.get("production", {})
	if not prod.is_empty():
		var parts: Array = []
		for k in prod:
			parts.append("+%d %s/turn" % [int(prod[k]), k.replace("_", " ")])
		return " · ".join(parts)
	var unlocks: Array = level_data.get("unlocks_units", [])
	if not unlocks.is_empty():
		return "Trains: " + ", ".join(unlocks)
	return ""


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
	_upgrade_cost.add_child(chip)


func _add_turn_chip(turns: int) -> void:
	var chip := Label.new()
	chip.text = "Turns: %d" % turns
	UITheme.apply_label_style(chip, 12, UITheme.ACCENT_COLOR, true)
	_upgrade_cost.add_child(chip)


func _can_afford(cost: Dictionary) -> bool:
	for key in cost:
		if RESOURCE_KEY_MAP.has(key):
			if ResourceManager.get_resource(RESOURCE_KEY_MAP[key]) < int(cost[key]):
				return false
	return true


func _clear_box(box: HBoxContainer) -> void:
	for c in box.get_children():
		c.queue_free()


# ─── Upgrade action ───────────────────────────────────────────────────────────

func _on_upgrade_pressed() -> void:
	var data: Dictionary = _structures_data.get(_base_id, {})
	var next_level: int = _current_level + 1
	var next_data: Dictionary = data.get("levels", {}).get(str(next_level), {})
	if next_data.is_empty():
		return

	var cost: Dictionary = next_data.get("cost", {})
	var turns: int = int(next_data.get("turns", 1))
	var typed_cost: Dictionary = {}
	for key in cost:
		if RESOURCE_KEY_MAP.has(key):
			typed_cost[RESOURCE_KEY_MAP[key]] = int(cost[key])

	if not ResourceManager.spend(typed_cost):
		EventBus.notification_pushed.emit("Not enough resources!", "warning")
		return

	TurnManager.queue_action({
		"type":            "upgrade_structure",
		"settlement_id":   _settlement_id,
		"slot_index":      _slot_index,
		"base_id":         _base_id,
		"target_level":    next_level,
		"turns_remaining": turns,
	})

	EventBus.notification_pushed.emit(
		"%s upgrading to Lv.%d — %d turn(s)." % [data.get("name", _base_id), next_level, turns],
		"info"
	)
	hide()
