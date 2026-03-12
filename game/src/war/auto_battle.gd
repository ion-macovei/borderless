## AutoBattle — Full-screen overlay that plays out a battle.
## Receives attacker/defender data, simulates combat, animates result.
extends CanvasLayer

# ─── State ────────────────────────────────────────────────────────────────────
var _attacker_data: Dictionary = {}
var _defender_data: Dictionary = {}
var _territory_id: String = ""

# ─── Animation state ──────────────────────────────────────────────────────────
var _player_circles: Array[Control] = []
var _enemy_circles:  Array[Control] = []
var _tween: Tween

# ─── Widgets ──────────────────────────────────────────────────────────────────
var _root_panel: PanelContainer
var _banner_label: Label
var _result_label: Label
var _player_hp_bar: ProgressBar
var _enemy_hp_bar: ProgressBar
var _player_units_container: HBoxContainer
var _enemy_units_container: HBoxContainer
var _speed_btn: Button


func _ready() -> void:
	layer = 20  # above HUD
	_build_layout()
	hide()
	EventBus.battle_started.connect(_on_battle_started)


func _build_layout() -> void:
	_root_panel = PanelContainer.new()
	_root_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_panel.add_theme_stylebox_override("panel",
		UITheme.make_panel_style(Color(0.06, 0.05, 0.04, 0.97), UITheme.BORDER_COLOR))
	add_child(_root_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   24)
	margin.add_theme_constant_override("margin_right",  24)
	margin.add_theme_constant_override("margin_top",    24)
	margin.add_theme_constant_override("margin_bottom", 24)
	_root_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Enemy HP bar (top)
	_enemy_hp_bar = _make_hp_bar(Color(0.75, 0.15, 0.15, 1.0))
	vbox.add_child(_enemy_hp_bar)

	# Banner
	_banner_label = Label.new()
	_banner_label.text = "PREPARE FOR BATTLE!"
	UITheme.apply_label_style(_banner_label, 28, UITheme.ACCENT_COLOR, true)
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_banner_label)

	# Battle field — player left, enemy right
	var field := HBoxContainer.new()
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field.add_theme_constant_override("separation", 40)
	vbox.add_child(field)

	# Player units
	var player_col := VBoxContainer.new()
	player_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_col.alignment = BoxContainer.ALIGNMENT_END
	field.add_child(player_col)

	var player_title := Label.new()
	player_title.text = "YOUR FORCES"
	UITheme.apply_label_style(player_title, 13, UITheme.ACCENT_COLOR, true)
	player_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_col.add_child(player_title)

	_player_units_container = HBoxContainer.new()
	_player_units_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_player_units_container.add_theme_constant_override("separation", 12)
	player_col.add_child(_player_units_container)

	# VS divider
	var vs_label := Label.new()
	vs_label.text = "VS"
	UITheme.apply_label_style(vs_label, 32, UITheme.BORDER_COLOR, true)
	vs_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	field.add_child(vs_label)

	# Enemy units
	var enemy_col := VBoxContainer.new()
	enemy_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_col.alignment = BoxContainer.ALIGNMENT_BEGIN
	field.add_child(enemy_col)

	var enemy_title := Label.new()
	enemy_title.text = "ENEMIES"
	UITheme.apply_label_style(enemy_title, 13, Color(1.0, 0.4, 0.4, 1.0), true)
	enemy_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_col.add_child(enemy_title)

	_enemy_units_container = HBoxContainer.new()
	_enemy_units_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_enemy_units_container.add_theme_constant_override("separation", 12)
	enemy_col.add_child(_enemy_units_container)

	# Result label (hidden until battle ends)
	_result_label = Label.new()
	_result_label.text = ""
	UITheme.apply_label_style(_result_label, 36, UITheme.ACCENT_COLOR, true)
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.hide()
	vbox.add_child(_result_label)

	# Player HP bar (bottom)
	_player_hp_bar = _make_hp_bar(Color(0.15, 0.55, 0.25, 1.0))
	vbox.add_child(_player_hp_bar)

	# Speed button
	_speed_btn = Button.new()
	_speed_btn.text = "1x speed"
	_speed_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_speed_btn.offset_left   = -120
	_speed_btn.offset_top    = -44
	_speed_btn.offset_right  = -8
	_speed_btn.offset_bottom = -8
	UITheme.apply_button_normal(_speed_btn, UITheme.BTN_COLOR)
	_speed_btn.pressed.connect(_on_speed_toggle)
	_root_panel.add_child(_speed_btn)


func _make_hp_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value     = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 24)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.10, 0.08, 1.0)
	bg.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", bg)
	return bar


# ─── Battle logic ─────────────────────────────────────────────────────────────

func _on_battle_started(attacker_data: Dictionary, defender_data: Dictionary) -> void:
	_attacker_data = attacker_data
	_defender_data = defender_data
	_territory_id  = defender_data.get("territory_id", "")
	_start_battle()


func start_with_data(attacker_data: Dictionary, defender_data: Dictionary) -> void:
	_attacker_data = attacker_data
	_defender_data = defender_data
	_territory_id  = defender_data.get("territory_id", "")
	_start_battle()


func _start_battle() -> void:
	show()
	_result_label.hide()
	_banner_label.show()
	_banner_label.modulate.a = 1.0

	_build_unit_circles()

	# Fade banner after 1s
	var tween := create_tween()
	tween.tween_interval(1.0)
	tween.tween_property(_banner_label, "modulate:a", 0.0, 0.4)
	tween.tween_callback(_run_battle_animation)


func _build_unit_circles() -> void:
	_player_circles.clear()
	_enemy_circles.clear()

	for child in _player_units_container.get_children():
		child.queue_free()
	for child in _enemy_units_container.get_children():
		child.queue_free()

	for u in _attacker_data.get("units", []):
		var circle := _make_unit_circle(u.get("type", "unit"), Color(0.25, 0.55, 1.0))
		_player_units_container.add_child(circle)
		_player_circles.append(circle)

	for u in _defender_data.get("units", []):
		var circle := _make_unit_circle(u.get("type", "enemy"), Color(0.85, 0.18, 0.18))
		_enemy_units_container.add_child(circle)
		_enemy_circles.append(circle)


func _make_unit_circle(unit_name: String, color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(80, 80)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(40)
	style.border_color = UITheme.BORDER_COLOR
	style.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", style)

	var lbl := Label.new()
	lbl.text = unit_name.left(3).to_upper()
	UITheme.apply_label_style(lbl, 12, Color.WHITE, true)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(lbl)
	return panel


func _run_battle_animation() -> void:
	# Simulate: player circles move right, enemy circles move left
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.set_parallel(true)

	for circle in _player_circles:
		_tween.tween_property(circle, "position:x", 80.0, 0.8)
	for circle in _enemy_circles:
		_tween.tween_property(circle, "position:x", -80.0, 0.8)

	_tween.set_parallel(false)
	_tween.tween_interval(0.3)
	_tween.tween_callback(_flash_and_resolve)


func _flash_and_resolve() -> void:
	# Flash all circles
	var flash := create_tween()
	flash.set_parallel(true)
	for circle in _player_circles + _enemy_circles:
		flash.tween_property(circle, "modulate", Color.WHITE * 2.0, 0.1)
	flash.set_parallel(false)
	flash.tween_interval(0.1)
	flash.set_parallel(true)
	for circle in _player_circles + _enemy_circles:
		flash.tween_property(circle, "modulate", Color.WHITE, 0.1)
	flash.set_parallel(false)
	flash.tween_callback(_resolve_outcome)


func _resolve_outcome() -> void:
	var player_power := _calculate_power(_attacker_data.get("units", []))
	var enemy_power  := _calculate_power(_defender_data.get("units", []))
	var player_won   := player_power >= enemy_power

	# Hide losers
	var losers := _enemy_circles if player_won else _player_circles
	var fade := create_tween()
	fade.set_parallel(true)
	for circle in losers:
		fade.tween_property(circle, "modulate:a", 0.0, 0.6)
	fade.set_parallel(false)
	fade.tween_callback(func(): _show_result(player_won))


func _calculate_power(units: Array) -> float:
	var total := 0.0
	for u in units:
		var unit_id: String = u.get("type", "")
		total += _get_unit_attack(unit_id) * u.get("count", 1)
	return total


func _get_unit_attack(unit_id: String) -> float:
	var path := "res://data/units.json"
	if not FileAccess.file_exists(path):
		return 10.0
	var f := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		f.close()
		return 10.0
	f.close()
	var data: Dictionary = json.data
	return float(data.get(unit_id, {}).get("stats", {}).get("attack", 10))


func _show_result(player_won: bool) -> void:
	_result_label.text = "VICTORY!" if player_won else "DEFEAT!"
	_result_label.add_theme_color_override("font_color",
		UITheme.ACCENT_COLOR if player_won else UITheme.WARN_COLOR)
	_result_label.modulate.a = 0.0
	_result_label.show()

	var t := create_tween()
	t.tween_property(_result_label, "modulate:a", 1.0, 0.5)
	t.tween_interval(2.0)
	t.tween_callback(func(): _finish_battle(player_won))


func _finish_battle(player_won: bool) -> void:
	var rewards: Dictionary = {}
	if player_won:
		rewards = _defender_data.get("rewards", {})
		# Apply rewards
		var RT := ResourceManager.ResourceType
		var key_map := {
			"valor":  RT.VALOR,
			"lumber": RT.LUMBER,
			"stone":  RT.STONE,
			"metal":  RT.METAL,
			"food":   RT.FOOD,
			"iron_coins": RT.IRON_COINS,
		}
		for key in rewards:
			if key_map.has(key):
				ResourceManager.add(key_map[key], rewards[key])

		if not _territory_id.is_empty():
			GameState.convert_territory_to_open_land(_territory_id)

	EventBus.battle_ended.emit({
		"player_won":   player_won,
		"territory_id": _territory_id,
		"rewards":      rewards,
	})

	var fade := create_tween()
	fade.tween_property(_root_panel, "modulate:a", 0.0, 0.5)
	fade.tween_callback(func():
		_root_panel.modulate.a = 1.0
		hide()
	)


# ─── Speed toggle ─────────────────────────────────────────────────────────────

var _speed_multiplier := 1.0

func _on_speed_toggle() -> void:
	_speed_multiplier = 3.0 if _speed_multiplier == 1.0 else 1.0
	Engine.time_scale   = _speed_multiplier
	_speed_btn.text     = "%dx speed" % int(_speed_multiplier)
