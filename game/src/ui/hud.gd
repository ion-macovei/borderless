## HUD — Heads-up display overlay.
## Resource bar, objective panel, end-turn button, notification area.
## All children created in code; no sub-scene needed.
extends CanvasLayer

# ─── Internal references ──────────────────────────────────────────────────────
var _coin_label: Label
var _food_label: Label
var _lumber_label: Label
var _stone_label: Label
var _metal_label: Label
var _valor_label: Label
var _obj_title: Label
var _obj_text: Label
var _end_turn_btn: Button
var _notif_label: Label
var _notif_tween: Tween


func _ready() -> void:
	layer = 10
	_build_resource_bar()
	_build_objective_panel()
	_build_end_turn_button()
	_build_notification_area()

	_build_turn_transition()

	EventBus.resources_changed.connect(_on_resources_changed)
	EventBus.objective_updated.connect(_on_objective_updated)
	EventBus.notification_pushed.connect(_on_notification_pushed)
	EventBus.turn_advanced.connect(_on_turn_advanced)
	EventBus.turn_ended.connect(_on_turn_ended)

	# Initial resource display
	_on_resources_changed(ResourceManager.get_all())


# ─── Build helpers ────────────────────────────────────────────────────────────

const ICON_DIR := "res://assets/sprites/ui-elements/"

func _build_resource_bar() -> void:
	# DR-style: a centered rounded banner with icon + value per resource.
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_bottom = 52
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.11, 0.06, 0.96)
	sb.set_border_width_all(2)
	sb.border_color = Color(0.62, 0.44, 0.16)
	sb.border_width_top = 0
	sb.border_width_left = 0
	sb.border_width_right = 0
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 28)
	panel.add_child(hbox)

	_coin_label   = _make_res_label()
	_food_label   = _make_res_label()
	_lumber_label = _make_res_label()
	_stone_label  = _make_res_label()
	_metal_label  = _make_res_label()
	_valor_label  = _make_res_label()

	hbox.add_child(_make_spacer())
	hbox.add_child(_make_res_entry("coins.png", _coin_label))
	hbox.add_child(_make_res_entry("bread.png", _food_label))
	hbox.add_child(_make_res_entry("wood.png", _lumber_label))
	hbox.add_child(_make_res_entry("stone.png", _stone_label))
	hbox.add_child(_make_res_entry("metal.png", _metal_label))
	hbox.add_child(_make_res_entry("valor.png", _valor_label))
	hbox.add_child(_make_spacer())


func _make_res_entry(icon_file: String, value_label: Label) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var icon := TextureRect.new()
	var path := ICON_DIR + icon_file
	if ResourceLoader.exists(path):
		icon.texture = load(path)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2(30, 30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)
	row.add_child(value_label)
	return row


func _build_objective_panel() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left   = -290
	panel.offset_top    = 56
	panel.offset_right  = -8
	panel.offset_bottom = 144
	panel.add_theme_stylebox_override("panel", UITheme.make_panel_style())
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	_obj_title = Label.new()
	_obj_title.text = "Chapter I"
	UITheme.apply_label_style(_obj_title, 11, UITheme.ACCENT_COLOR, true)
	_obj_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_obj_title)

	vbox.add_child(UITheme.make_hsep())

	_obj_text = Label.new()
	_obj_text.text = "Secure the frontier."
	UITheme.apply_label_style(_obj_text, 12, UITheme.TEXT_COLOR)
	_obj_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_obj_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_obj_text)


func _build_end_turn_button() -> void:
	# DR-style radial compass: a large round END-TURN button bottom-right with a
	# turn-cost pill, flanked by small round secondary buttons (quests/army/rewards).
	var radial := Control.new()
	radial.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	radial.offset_left = -188
	radial.offset_top = -188
	radial.offset_right = 0
	radial.offset_bottom = 0
	add_child(radial)

	# Central round button
	_end_turn_btn = Button.new()
	_end_turn_btn.text = "END\nTURN"
	_end_turn_btn.custom_minimum_size = Vector2(120, 120)
	_end_turn_btn.position = Vector2(40, 40)
	_end_turn_btn.add_theme_font_size_override("font_size", 18)
	var round_sb := StyleBoxFlat.new()
	round_sb.bg_color = Color(0.20, 0.14, 0.06, 0.98)
	round_sb.set_corner_radius_all(60)
	round_sb.set_border_width_all(4)
	round_sb.border_color = Color(0.78, 0.60, 0.22)
	var round_hover := round_sb.duplicate()
	round_hover.bg_color = Color(0.28, 0.20, 0.09, 0.98)
	_end_turn_btn.add_theme_stylebox_override("normal", round_sb)
	_end_turn_btn.add_theme_stylebox_override("hover", round_hover)
	_end_turn_btn.add_theme_stylebox_override("pressed", round_hover)
	_end_turn_btn.add_theme_stylebox_override("focus", round_sb)
	_end_turn_btn.add_theme_color_override("font_color", Color(0.96, 0.86, 0.55))
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	radial.add_child(_end_turn_btn)

	# Turn-cost pill below center
	var cost_pill := PanelContainer.new()
	cost_pill.position = Vector2(64, 156)
	cost_pill.custom_minimum_size = Vector2(72, 26)
	var pill_sb := StyleBoxFlat.new()
	pill_sb.bg_color = Color(0.12, 0.08, 0.04, 0.98)
	pill_sb.set_corner_radius_all(13)
	pill_sb.set_border_width_all(2)
	pill_sb.border_color = Color(0.62, 0.44, 0.16)
	cost_pill.add_theme_stylebox_override("panel", pill_sb)
	radial.add_child(cost_pill)

	var cost_row := HBoxContainer.new()
	cost_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cost_row.add_theme_constant_override("separation", 4)
	cost_pill.add_child(cost_row)
	var coin_icon := TextureRect.new()
	if ResourceLoader.exists(ICON_DIR + "coins.png"):
		coin_icon.texture = load(ICON_DIR + "coins.png")
	coin_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coin_icon.custom_minimum_size = Vector2(18, 18)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cost_row.add_child(coin_icon)
	var cost_lbl := Label.new()
	cost_lbl.text = str(ResourceManager.TURN_COST)
	UITheme.apply_label_style(cost_lbl, 14, UITheme.ACCENT_COLOR, true)
	cost_row.add_child(cost_lbl)


var _turn_veil: ColorRect
var _turn_label: Label

func _build_turn_transition() -> void:
	_turn_veil = ColorRect.new()
	_turn_veil.color = Color(0.02, 0.02, 0.04, 0.0)
	_turn_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_turn_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Drawn on top of everything in the HUD layer.
	add_child(_turn_veil)

	_turn_label = Label.new()
	_turn_label.text = ""
	UITheme.apply_label_style(_turn_label, 30, UITheme.ACCENT_COLOR, true)
	_turn_label.set_anchors_preset(Control.PRESET_CENTER)
	_turn_label.offset_left = -200
	_turn_label.offset_right = 200
	_turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn_label.modulate.a = 0.0
	_turn_veil.add_child(_turn_label)


func _on_turn_ended(turn_number: int) -> void:
	# Dark clouds sweep in then out so the turn boundary is unmistakable.
	_turn_label.text = "Day %d" % (turn_number + 1)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_turn_veil, "color:a", 0.72, 0.35)
	tw.tween_property(_turn_label, "modulate:a", 1.0, 0.35)
	tw.set_parallel(false)
	tw.tween_interval(0.5)
	tw.set_parallel(true)
	tw.tween_property(_turn_veil, "color:a", 0.0, 0.45)
	tw.tween_property(_turn_label, "modulate:a", 0.0, 0.45)


func _build_notification_area() -> void:
	_notif_label = Label.new()
	_notif_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_notif_label.offset_top    = 52
	_notif_label.offset_bottom = 80
	UITheme.apply_label_style(_notif_label, 14, UITheme.ACCENT_COLOR)
	_notif_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notif_label.modulate.a = 0.0
	add_child(_notif_label)


# ─── Widget factories ─────────────────────────────────────────────────────────

func _make_res_label() -> Label:
	var l := Label.new()
	UITheme.apply_label_style(l, 14, UITheme.TEXT_COLOR)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func _make_spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


func _make_vsep() -> VSeparator:
	var sep := VSeparator.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UITheme.BORDER_COLOR
	sep.add_theme_stylebox_override("separator", style)
	sep.add_theme_constant_override("separation", 1)
	return sep


# ─── Signal handlers ──────────────────────────────────────────────────────────

func _on_resources_changed(res: Dictionary) -> void:
	var RT := ResourceManager.ResourceType
	var coins  := res.get(RT.IRON_COINS, 0) as int
	var food   := res.get(RT.FOOD, 0) as int
	var lumber := res.get(RT.LUMBER, 0) as int
	var stone  := res.get(RT.STONE, 0) as int
	var metal  := res.get(RT.METAL, 0) as int
	var valor  := res.get(RT.VALOR, 0) as int
	var fcap   := ResourceManager.food_capacity

	_coin_label.text   = "%d" % coins
	_food_label.text   = "%d/%d" % [food, fcap]
	_lumber_label.text = "%d" % lumber
	_stone_label.text  = "%d" % stone
	_metal_label.text  = "%d" % metal
	_valor_label.text  = "%d" % valor

	_end_turn_btn.disabled = not ResourceManager.can_advance_turn()


func _on_objective_updated(title: String, text: String) -> void:
	_obj_title.text = title
	_obj_text.text  = text


func _on_notification_pushed(message: String, _type: String) -> void:
	_notif_label.text = message

	if _notif_tween:
		_notif_tween.kill()

	_notif_label.modulate.a = 0.0
	_notif_tween = create_tween()
	_notif_tween.tween_property(_notif_label, "modulate:a", 1.0, 0.3)
	_notif_tween.tween_interval(1.4)
	_notif_tween.tween_property(_notif_label, "modulate:a", 0.0, 0.3)


func _on_turn_advanced(_turn: int) -> void:
	_on_resources_changed(ResourceManager.get_all())


func _on_end_turn_pressed() -> void:
	TurnManager.advance_turn()
