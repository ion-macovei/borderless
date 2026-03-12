## HUD — Heads-up display overlay.
## Resource bar, objective panel, end-turn button, notification area.
## All children created in code; no sub-scene needed.
extends CanvasLayer

# ─── Internal references ──────────────────────────────────────────────────────
var _coin_label: Label
var _food_label: Label
var _lumber_label: Label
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

	EventBus.resources_changed.connect(_on_resources_changed)
	EventBus.objective_updated.connect(_on_objective_updated)
	EventBus.notification_pushed.connect(_on_notification_pushed)
	EventBus.turn_advanced.connect(_on_turn_advanced)

	# Initial resource display
	_on_resources_changed(ResourceManager.get_all())


# ─── Build helpers ────────────────────────────────────────────────────────────

func _build_resource_bar() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_bottom = 48
	panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(
		UITheme.BG_COLOR, UITheme.BORDER_COLOR, 2, 0))
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 24)
	panel.add_child(hbox)

	_coin_label   = _make_res_label()
	_food_label   = _make_res_label()
	_lumber_label = _make_res_label()
	_valor_label  = _make_res_label()

	hbox.add_child(_make_spacer())
	hbox.add_child(_coin_label)
	hbox.add_child(_make_vsep())
	hbox.add_child(_food_label)
	hbox.add_child(_make_vsep())
	hbox.add_child(_lumber_label)
	hbox.add_child(_make_vsep())
	hbox.add_child(_valor_label)
	hbox.add_child(_make_spacer())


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
	_end_turn_btn = Button.new()
	_end_turn_btn.text = "END TURN\n[10 coins]"
	_end_turn_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_end_turn_btn.offset_left   = -140
	_end_turn_btn.offset_top    = -72
	_end_turn_btn.offset_right  = -8
	_end_turn_btn.offset_bottom = -8
	UITheme.apply_button_normal(_end_turn_btn, UITheme.BTN_COLOR)
	_end_turn_btn.add_theme_font_size_override("font_size", 14)
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	add_child(_end_turn_btn)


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
	var valor  := res.get(RT.VALOR, 0) as int
	var fcap   := ResourceManager.food_capacity

	_coin_label.text   = "Coins: %d" % coins
	_food_label.text   = "Food: %d/%d" % [food, fcap]
	_lumber_label.text = "Lumber: %d" % lumber
	_valor_label.text  = "Valor: %d" % valor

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
