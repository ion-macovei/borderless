## AutoBattle — Real-time side-scroll battle overlay.
## Players spawn left (face east), enemies right (face west). Melee march to clash,
## ranged stay back and fire homing projectiles, hero charges an ability bar.
## Battle runs until one side is wiped, then VICTORY/DEFEAT and rewards.
extends CanvasLayer

const BattleUnit := preload("res://src/war/battle_unit.gd")
const Projectile := preload("res://src/war/projectile.gd")

# Base viewport is 1280x720 (project setting). GROUND_Y is the FEET line — units are
# anchored by their feet, so this keeps them standing on the dirt band lower in frame.
const GROUND_Y := 600.0
const PLAYER_MELEE_X := 420.0
const PLAYER_RANGED_X := 270.0
const ENEMY_MELEE_X := 860.0
const ENEMY_RANGED_X := 1020.0
const INTRO_TIME := 2.0

# ─── State ────────────────────────────────────────────────────────────────────
var _attacker_data: Dictionary = {}
var _defender_data: Dictionary = {}
var _territory_id: String = ""
var _units_data: Dictionary = {}

var _player_units: Array = []   # BattleUnit
var _enemy_units: Array = []
var _battle_active := false
var _intro_timer := 0.0
var _ended := false

# Hero ability
var _hero_unit = null
var _ability_charge := 0.0
const ABILITY_TIME := 8.0

# ─── Nodes ────────────────────────────────────────────────────────────────────
var _bg: TextureRect
var _field: Node2D                  # holds battle unit sprites + projectiles
var _banner_label: Label
var _result_label: Label
var _enemy_hp_bar: ProgressBar
var _player_hp_bar: ProgressBar
var _ability_bar: ProgressBar
var _ability_label: Label
var _speed_btn: Button
var _music: AudioStreamPlayer
var _result_music: AudioStreamPlayer
var _result_overlay: ColorRect
var _result_modal_label: Label
var _result_sub_label: Label
var _continue_btn: Button
var _pending_player_won := false
var _speed_multiplier := 1.0


func _ready() -> void:
	layer = 20
	_load_units_data()
	_build_layout()
	hide()
	EventBus.battle_started.connect(_on_battle_started)
	set_process(true)


func _load_units_data() -> void:
	var path := "res://data/units.json"
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(f.get_as_text()) == OK:
		_units_data = json.data
	f.close()


func _build_layout() -> void:
	# Backdrop
	_bg = TextureRect.new()
	var battlemap := "res://assets/maps/battle-map.png"
	if ResourceLoader.exists(battlemap):
		_bg.texture = load(battlemap)
	_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	# Field layer for Node2D sprites/projectiles
	_field = Node2D.new()
	add_child(_field)

	# Enemy combined HP bar (top)
	_enemy_hp_bar = _make_hp_bar(Color(0.80, 0.18, 0.16))
	_enemy_hp_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_enemy_hp_bar.offset_left = 40
	_enemy_hp_bar.offset_right = -40
	_enemy_hp_bar.offset_top = 24
	_enemy_hp_bar.offset_bottom = 48
	add_child(_enemy_hp_bar)

	var enemy_tag := Label.new()
	enemy_tag.text = "ENEMY FORCES"
	UITheme.apply_label_style(enemy_tag, 12, Color(1, 0.7, 0.7), true)
	enemy_tag.set_anchors_preset(Control.PRESET_TOP_WIDE)
	enemy_tag.offset_top = 50
	enemy_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(enemy_tag)

	# Banner
	_banner_label = Label.new()
	_banner_label.text = "PREPARE FOR BATTLE!"
	UITheme.apply_label_style(_banner_label, 40, UITheme.ACCENT_COLOR, true)
	_banner_label.set_anchors_preset(Control.PRESET_CENTER)
	_banner_label.offset_left = -300
	_banner_label.offset_right = 300
	_banner_label.offset_top = -120
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_banner_label)

	# Result label
	_result_label = Label.new()
	_result_label.text = ""
	UITheme.apply_label_style(_result_label, 52, UITheme.ACCENT_COLOR, true)
	_result_label.set_anchors_preset(Control.PRESET_CENTER)
	_result_label.offset_left = -300
	_result_label.offset_right = 300
	_result_label.offset_top = -40
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.hide()
	add_child(_result_label)

	# Hero ability bar (bottom center)
	_ability_label = Label.new()
	_ability_label.text = "WOLF HOWL"
	UITheme.apply_label_style(_ability_label, 12, UITheme.ACCENT_COLOR, true)
	_ability_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_ability_label.offset_top = -64
	_ability_label.offset_bottom = -48
	_ability_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ability_label.hide()
	add_child(_ability_label)

	_ability_bar = _make_hp_bar(Color(0.95, 0.78, 0.25))
	_ability_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_ability_bar.offset_left = 440
	_ability_bar.offset_right = -440
	_ability_bar.offset_top = -46
	_ability_bar.offset_bottom = -30
	_ability_bar.max_value = 100
	_ability_bar.value = 0
	_ability_bar.hide()
	add_child(_ability_bar)

	# Player combined HP bar (bottom)
	_player_hp_bar = _make_hp_bar(Color(0.30, 0.72, 0.32))
	_player_hp_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_player_hp_bar.offset_left = 40
	_player_hp_bar.offset_right = -40
	_player_hp_bar.offset_top = -26
	_player_hp_bar.offset_bottom = -6
	add_child(_player_hp_bar)

	# Speed toggle
	_speed_btn = Button.new()
	_speed_btn.text = "1x"
	_speed_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_speed_btn.offset_left = -72
	_speed_btn.offset_top = 8
	_speed_btn.offset_right = -8
	_speed_btn.offset_bottom = 40
	UITheme.apply_button_normal(_speed_btn, UITheme.BTN_COLOR)
	_speed_btn.pressed.connect(_on_speed_toggle)
	add_child(_speed_btn)

	# Battle music
	_music = AudioStreamPlayer.new()
	var battle_music := "res://assets/audio/battle_loop.mp3"
	if ResourceLoader.exists(battle_music):
		var stream := load(battle_music)
		if stream is AudioStreamMP3:
			stream.loop = true
		_music.stream = stream
	_music.volume_db = -6.0
	add_child(_music)

	# Result music (victory/defeat), looped until dismissed.
	_result_music = AudioStreamPlayer.new()
	_result_music.volume_db = -5.0
	add_child(_result_music)

	# Result modal — dim veil + centered panel with outcome + Continue.
	_result_overlay = ColorRect.new()
	_result_overlay.color = Color(0, 0, 0, 0.55)
	_result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.hide()
	add_child(_result_overlay)

	var rp := PanelContainer.new()
	rp.set_anchors_preset(Control.PRESET_CENTER)
	rp.offset_left = -220
	rp.offset_top = -130
	rp.offset_right = 220
	rp.offset_bottom = 130
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color(0.14, 0.10, 0.05, 0.98)
	rsb.set_border_width_all(3)
	rsb.border_color = Color(0.70, 0.52, 0.20)
	rsb.set_corner_radius_all(10)
	rsb.content_margin_left = 28
	rsb.content_margin_right = 28
	rsb.content_margin_top = 22
	rsb.content_margin_bottom = 22
	rp.add_theme_stylebox_override("panel", rsb)
	_result_overlay.add_child(rp)

	var rvb := VBoxContainer.new()
	rvb.alignment = BoxContainer.ALIGNMENT_CENTER
	rvb.add_theme_constant_override("separation", 18)
	rp.add_child(rvb)

	_result_modal_label = Label.new()
	_result_modal_label.text = "VICTORY!"
	UITheme.apply_label_style(_result_modal_label, 44, UITheme.ACCENT_COLOR, true)
	_result_modal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rvb.add_child(_result_modal_label)

	_result_sub_label = Label.new()
	_result_sub_label.text = ""
	UITheme.apply_label_style(_result_sub_label, 14, UITheme.TEXT_COLOR)
	_result_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rvb.add_child(_result_sub_label)

	_continue_btn = Button.new()
	_continue_btn.text = "CONTINUE"
	_continue_btn.custom_minimum_size = Vector2(200, 48)
	_continue_btn.add_theme_font_size_override("font_size", 20)
	UITheme.apply_button_normal(_continue_btn, UITheme.BTN_COLOR)
	_continue_btn.pressed.connect(_on_continue_pressed)
	rvb.add_child(_continue_btn)


func _make_hp_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 22)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.08, 0.06, 0.9)
	bg.set_corner_radius_all(3)
	bg.set_border_width_all(2)
	bg.border_color = Color(0.45, 0.32, 0.12)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", bg)
	return bar


# ─── Battle entry ─────────────────────────────────────────────────────────────

func _on_battle_started(attacker_data: Dictionary, defender_data: Dictionary) -> void:
	_attacker_data = attacker_data
	_defender_data = defender_data
	_territory_id = defender_data.get("territory_id", "")
	_start_battle()


func start_with_data(attacker_data: Dictionary, defender_data: Dictionary) -> void:
	_on_battle_started(attacker_data, defender_data)


func _start_battle() -> void:
	show()
	_ended = false
	_battle_active = false
	_intro_timer = 0.0
	_ability_charge = 0.0
	_hero_unit = null
	_result_label.hide()
	_banner_label.show()
	_banner_label.modulate.a = 1.0
	Engine.time_scale = 1.0
	_speed_multiplier = 1.0
	_speed_btn.text = "1x"

	_clear_field()
	_spawn_side(_attacker_data.get("units", []), false)
	_spawn_side(_defender_data.get("units", []), true)

	# Show hero ability bar if a hero is present
	if _hero_unit != null:
		_ability_bar.show()
		_ability_label.show()
		_ability_bar.value = 0
	else:
		_ability_bar.hide()
		_ability_label.hide()

	_update_hp_bars()

	if _music.stream:
		_music.play()

	# Fade banner, then start fighting
	var tw := create_tween()
	tw.tween_interval(INTRO_TIME * 0.6)
	tw.tween_property(_banner_label, "modulate:a", 0.0, 0.4)


func _clear_field() -> void:
	for c in _field.get_children():
		c.queue_free()
	_player_units.clear()
	_enemy_units.clear()


func _spawn_side(unit_groups: Array, is_enemy: bool) -> void:
	# Expand each group's count into individual fighters; split formation by role.
	var melee_idx := 0
	var ranged_idx := 0
	for group in unit_groups:
		var uid: String = group.get("type", "warrior")
		var count: int = int(group.get("count", 1))
		var def: Dictionary = _units_data.get(uid, {})
		var stats: Dictionary = def.get("stats", {})
		var role: String = def.get("role", "melee")
		var sprite_dir: String = def.get("sprite_dir", uid)

		# Stat → battle values. Stats are 1-3 dots.
		var hp_val: float = max(1, int(stats.get("health", 1))) * 42.0
		var atk_val: float = max(1, int(stats.get("attack", 1))) * 7.0
		var spd: int = max(1, int(stats.get("speed", 1)))
		var interval: float = clampf(1.3 - spd * 0.22, 0.5, 1.2)
		var movespeed: float = 70.0 + spd * 22.0

		for n in count:
			var unit = BattleUnit.new()
			_field.add_child(unit)
			unit.configure(uid, sprite_dir, is_enemy, role, hp_val, atk_val, interval, movespeed)

			# Formation position
			var pos := _formation_pos(is_enemy, role, melee_idx, ranged_idx)
			unit.global_position = pos
			if role == "ranged":
				ranged_idx += 1
			else:
				melee_idx += 1

			unit.died.connect(_on_unit_died)
			if role == "ranged":
				unit.ranged_fired.connect(_on_ranged_fired)

			if is_enemy:
				_enemy_units.append(unit)
			else:
				_player_units.append(unit)
				if role == "hero":
					_hero_unit = unit


func _formation_pos(is_enemy: bool, role: String, melee_i: int, ranged_i: int) -> Vector2:
	var x: float
	var idx: int
	if role == "ranged":
		x = ENEMY_RANGED_X if is_enemy else PLAYER_RANGED_X
		idx = ranged_i
	else:
		x = ENEMY_MELEE_X if is_enemy else PLAYER_MELEE_X
		idx = melee_i
	# Stagger feet along a shallow ground band so they don't overlap exactly.
	var y := GROUND_Y - 22.0 + (idx % 3) * 24.0
	var x_jitter := float(idx / 3) * (20.0 if is_enemy else -20.0)
	return Vector2(x + x_jitter, y)


# ─── Main loop ────────────────────────────────────────────────────────────────

func _process(delta: float) -> void:
	if not visible or _ended:
		return

	# Intro countdown
	if not _battle_active:
		_intro_timer += delta
		if _intro_timer >= INTRO_TIME:
			_battle_active = true
			for u in _player_units + _enemy_units:
				u.begin_fighting()
		return

	# Assign targets
	_assign_targets(_player_units, _enemy_units)
	_assign_targets(_enemy_units, _player_units)

	# Hero ability charge
	if _hero_unit != null and _hero_unit.is_alive():
		_ability_charge += delta
		_ability_bar.value = clampf(_ability_charge / ABILITY_TIME * 100.0, 0, 100)
		if _ability_charge >= ABILITY_TIME:
			_ability_charge = 0.0
			_trigger_hero_ability()

	_update_hp_bars()
	_check_end()


func _assign_targets(side: Array, foes: Array) -> void:
	for u in side:
		if not u.is_alive():
			continue
		if u.target != null and u.target.is_alive():
			continue
		u.target = _nearest_alive(u, foes)


func _nearest_alive(unit, foes: Array):
	var best = null
	var best_d := INF
	for f in foes:
		if not f.is_alive():
			continue
		var d: float = unit.global_position.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best


func _on_ranged_fired(shooter, target_unit, damage: float) -> void:
	var proj = Projectile.new()
	_field.add_child(proj)
	# Launch from bow/sling height, biased toward the enemy side.
	var forward := 14.0 if not shooter.is_enemy else -14.0
	var spawn_pos: Vector2 = shooter.global_position + Vector2(forward, -58.0)
	var kind := "stone" if shooter.unit_id == "enemy_slinger" else "arrow"
	proj.setup(target_unit, damage, kind, spawn_pos)


func _trigger_hero_ability() -> void:
	# Wolf Howl — AoE burst to all living enemies + screen flash.
	_ability_label.text = "WOLF HOWL!"
	for e in _enemy_units:
		if e.is_alive():
			e.take_damage(30.0)
	var flash := ColorRect.new()
	flash.color = Color(1, 0.95, 0.6, 0.0)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.45, 0.12)
	tw.tween_property(flash, "color:a", 0.0, 0.35)
	tw.tween_callback(flash.queue_free)
	tw.tween_callback(func(): _ability_label.text = "WOLF HOWL")


func _update_hp_bars() -> void:
	_enemy_hp_bar.value = _hp_fraction(_enemy_units) * 100.0
	_player_hp_bar.value = _hp_fraction(_player_units) * 100.0


func _hp_fraction(units: Array) -> float:
	var cur := 0.0
	var maxv := 0.0
	for u in units:
		maxv += u.max_hp
		cur += u.hp
	if maxv <= 0.0:
		return 0.0
	return cur / maxv


func _on_unit_died(_unit) -> void:
	# Targets get reassigned next frame; nothing else needed here.
	pass


func _surviving_player_groups() -> Array:
	# Re-group living player fighters back into {type, count} entries.
	var counts: Dictionary = {}
	for u in _player_units:
		if u.is_alive():
			counts[u.unit_id] = int(counts.get(u.unit_id, 0)) + 1
	var groups: Array = []
	for uid in counts:
		groups.append({ "type": uid, "count": counts[uid] })
	return groups


func _alive_count(units: Array) -> int:
	var n := 0
	for u in units:
		if u.is_alive():
			n += 1
	return n


func _check_end() -> void:
	var players_alive := _alive_count(_player_units)
	var enemies_alive := _alive_count(_enemy_units)
	if enemies_alive == 0:
		_finish(true)
	elif players_alive == 0:
		_finish(false)


# ─── Resolution ───────────────────────────────────────────────────────────────

func _finish(player_won: bool) -> void:
	if _ended:
		return
	_ended = true
	_battle_active = false
	_pending_player_won = player_won
	Engine.time_scale = 1.0
	_speed_multiplier = 1.0
	_speed_btn.text = "1x"

	# Swap battle loop for the victory/defeat track (looped under the modal).
	_music.stop()
	var track := "res://assets/audio/victory.ogg" if player_won else "res://assets/audio/defeat.ogg"
	if ResourceLoader.exists(track):
		var stream := load(track)
		if stream is AudioStreamMP3:
			stream.loop = true
		elif stream is AudioStreamOggVorbis:
			stream.loop = true
		_result_music.stream = stream
		_result_music.play()

	# Populate + show the modal; wait for the player to press CONTINUE.
	_result_modal_label.text = "VICTORY!" if player_won else "DEFEAT!"
	_result_modal_label.add_theme_color_override("font_color",
		UITheme.ACCENT_COLOR if player_won else UITheme.WARN_COLOR)
	if player_won:
		var rw: Dictionary = _defender_data.get("rewards", {})
		var parts: Array = []
		for k in rw:
			parts.append("+%d %s" % [rw[k], k.replace("_", " ")])
		_result_sub_label.text = "Spoils: " + ", ".join(parts) if not parts.is_empty() else "The enemy is broken."
	else:
		_result_sub_label.text = "Your warband was wiped out."
	_result_overlay.modulate.a = 0.0
	_result_overlay.show()
	var t := create_tween()
	t.tween_property(_result_overlay, "modulate:a", 1.0, 0.4)


func _on_continue_pressed() -> void:
	_result_overlay.hide()
	_result_music.stop()
	_apply_result(_pending_player_won)


func _apply_result(player_won: bool) -> void:
	var rewards: Dictionary = {}
	if player_won:
		rewards = _defender_data.get("rewards", {})
		var RT := ResourceManager.ResourceType
		var key_map := {
			"valor":  RT.VALOR, "lumber": RT.LUMBER, "stone": RT.STONE,
			"metal":  RT.METAL, "food":   RT.FOOD,   "iron_coins": RT.IRON_COINS,
		}
		for key in rewards:
			if key_map.has(key):
				ResourceManager.add(key_map[key], rewards[key])

	# Surviving attacker units garrison the contested settlement; on defeat they're lost.
	if not _territory_id.is_empty() and GameState.settlements.has(_territory_id):
		if player_won:
			GameState.settlements[_territory_id]["units"] = _surviving_player_groups()
		else:
			GameState.settlements[_territory_id]["units"] = []

	EventBus.battle_ended.emit({
		"player_won":   player_won,
		"territory_id": _territory_id,
		"rewards":      rewards,
	})

	Engine.time_scale = 1.0
	_music.stop()
	_result_music.stop()
	hide()


# ─── Speed toggle ─────────────────────────────────────────────────────────────

func _on_speed_toggle() -> void:
	_speed_multiplier = 2.0 if _speed_multiplier == 1.0 else 1.0
	Engine.time_scale = _speed_multiplier
	_speed_btn.text = "%dx" % int(_speed_multiplier)
