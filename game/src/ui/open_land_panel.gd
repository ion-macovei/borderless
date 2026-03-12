## OpenLandPanel — Appears when clicking a cleared (formerly enemy) territory.
## Allows the player to found a new settlement there.
extends PanelContainer

const RESOURCE_KEY_MAP := {
	"iron_coins": ResourceManager.ResourceType.IRON_COINS,
	"food":       ResourceManager.ResourceType.FOOD,
	"lumber":     ResourceManager.ResourceType.LUMBER,
	"stone":      ResourceManager.ResourceType.STONE,
	"metal":      ResourceManager.ResourceType.METAL,
	"valor":      ResourceManager.ResourceType.VALOR,
}

# Settlement founding cost
const FOUND_COST := { "iron_coins": 200, "lumber": 100 }
const FOUND_TURNS := 1

# ─── State ────────────────────────────────────────────────────────────────────
var _territory_id: String = ""

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _name_label: Label
var _type_label: Label
var _info_label: Label
var _cost_label: Label
var _build_btn: Button
var _close_btn: Button


func _ready() -> void:
	# Centered panel
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left   = -200
	offset_top    = -175
	offset_right  =  200
	offset_bottom =  175
	add_theme_stylebox_override("panel", UITheme.make_panel_style())
	_build_layout()
	hide()


func _build_layout() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   14)
	margin.add_theme_constant_override("margin_right",  14)
	margin.add_theme_constant_override("margin_top",    14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)
	margin.add_child(root)

	# Header row
	var header := HBoxContainer.new()
	root.add_child(header)

	var badge := Label.new()
	badge.text = "[Lv.0]"
	UITheme.apply_label_style(badge, 11, UITheme.ACCENT_COLOR)
	header.add_child(badge)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(28, 28)
	UITheme.apply_button_normal(_close_btn, UITheme.RED_BTN)
	_close_btn.pressed.connect(hide)
	header.add_child(_close_btn)

	# Name
	_name_label = Label.new()
	_name_label.text = "OPEN LAND"
	UITheme.apply_label_style(_name_label, 20, UITheme.ACCENT_COLOR, true)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_name_label)

	root.add_child(UITheme.make_hsep())

	# Type
	_type_label = Label.new()
	_type_label.text = "HEARTLAND"
	UITheme.apply_label_style(_type_label, 13, UITheme.TEXT_COLOR)
	_type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_type_label)

	# Settlement preview info
	_info_label = Label.new()
	_info_label.text = "Settlement\nStructure slots: 3\nMax Structure Lv: 1"
	UITheme.apply_label_style(_info_label, 12, UITheme.TEXT_COLOR)
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_info_label)

	root.add_child(UITheme.make_hsep())

	# Cost
	_cost_label = Label.new()
	_cost_label.text = "Cost: 1 turn  |  Coins: 200  |  Lumber: 100"
	UITheme.apply_label_style(_cost_label, 12, UITheme.TEXT_COLOR)
	_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_cost_label)

	# Build button
	_build_btn = Button.new()
	_build_btn.text = "BUILD SETTLEMENT"
	_build_btn.custom_minimum_size = Vector2(0, 44)
	UITheme.apply_button_normal(_build_btn, UITheme.BTN_COLOR)
	_build_btn.pressed.connect(_on_build_pressed)
	root.add_child(_build_btn)


# ─── Public API ───────────────────────────────────────────────────────────────

func setup(territory_id: String) -> void:
	_territory_id = territory_id
	var t: Dictionary = GameState.get_territory(territory_id)

	if not t.is_empty():
		_name_label.text  = t.get("name", "Open Land").to_upper()
		_type_label.text  = t.get("type", "heartland").to_upper()

	# Check affordability
	var can_afford := _can_afford(FOUND_COST)
	_build_btn.disabled = not can_afford
	if not can_afford:
		_cost_label.add_theme_color_override("font_color", UITheme.WARN_COLOR)
	else:
		_cost_label.add_theme_color_override("font_color", UITheme.TEXT_COLOR)

	show()


func _can_afford(cost: Dictionary) -> bool:
	for key in cost:
		if RESOURCE_KEY_MAP.has(key):
			var rtype := RESOURCE_KEY_MAP[key] as ResourceManager.ResourceType
			if ResourceManager.get_resource(rtype) < cost[key]:
				return false
	return true


func _on_build_pressed() -> void:
	var typed_cost: Dictionary = {}
	for key in FOUND_COST:
		if RESOURCE_KEY_MAP.has(key):
			typed_cost[RESOURCE_KEY_MAP[key]] = FOUND_COST[key]

	if not ResourceManager.spend(typed_cost):
		EventBus.notification_pushed.emit("Not enough resources to found settlement!", "warning")
		return

	var t: Dictionary = GameState.get_territory(_territory_id)
	var settlement_name: String = t.get("name", "New Settlement")

	TurnManager.queue_action({
		"type": "build_settlement",
		"settlement_data": {
			"territory_id":    _territory_id,
			"settlement_name": settlement_name,
		},
		"turns_remaining": FOUND_TURNS,
	})

	EventBus.notification_pushed.emit(
		"Settlement founding queued — %d turn(s)." % FOUND_TURNS,
		"info"
	)
	hide()
