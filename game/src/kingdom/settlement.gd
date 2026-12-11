## Settlement — A clickable settlement on the world map.
## Contains: base ground plot + main building + N satellite slots.
## Slots can be empty (showing ground plot) or filled with a sub-building.
extends Node2D

signal main_clicked(settlement_id: String)
signal slot_clicked(settlement_id: String, slot_index: int)

const SPRITE_DIR := "res://assets/sprites/settlements/"
const GROUND_PLOT_PATH := SPRITE_DIR + "ground_plot_2.png"
const PILL_BANNER_PATH := SPRITE_DIR + "pill_banner.png"
const LEVEL_PILL_PATH := SPRITE_DIR + "level_pill.png"

# Visual scales (multiplied by sprite native size)
const MAIN_BUILDING_SCALE := 1.8
const MAIN_PLOT_SCALE := 1.5  # same family as slot plots — one tile per element
const SLOT_BUILDING_SCALE := 1.2
const SLOT_PLOT_SCALE := 1.4

# Default satellite slot offsets — overridden per-settlement via setup data
const DEFAULT_SLOT_OFFSETS := [
	Vector2(-220, 60),
	Vector2( 220, 60),
	Vector2(-180, 200),
	Vector2( 180, 200),
]

# Per-instance slot offsets, set in setup()
var slot_offsets: Array = []

# Settlement state
var settlement_id: String = ""
var settlement_name: String = ""
var settlement_level: int = 1
var settlement_type: String = "capital"   # "capital" | "town" | "enemy" | "neutral"
var faction: String = "player"               # "player" | "enemy" | "neutral"
var max_slots: int = 4                     # unlocked slot count (4 at L1; grows with level)

# Main building (e.g., "capital", "enemy_tent_1") — used to compose sprite path
var main_building_id: String = "capital"
# Satellite slots: each is { "building": "", "level": 0 } where "" means empty
var slots: Array = []

# Visual nodes
var _base_plot: Sprite2D
var _main_sprite: Sprite2D
var _main_area: Area2D
var _slot_nodes: Array = []                # Array of dictionaries { plot, building, area, index }
var _pills: Dictionary = {}                # pill_name -> PillNode

# Default pill text — set by game state later (build queue, garrisoned troops)
var build_timer_text: String = ""          # e.g. "3 turns"
var troops_count_text: String = ""         # e.g. "12"


func setup(p_id: String, p_data: Dictionary) -> void:
	settlement_id = p_id
	settlement_name = p_data.get("name", "Unnamed")
	settlement_level = p_data.get("level", 1)
	settlement_type = p_data.get("type", "town")
	faction = p_data.get("faction", "player")
	main_building_id = p_data.get("main_building", "capital")
	max_slots = p_data.get("max_slots", 4)
	# duplicate(true): the source arrays come from const dict literals (read-only);
	# we must deep-copy so set_slot() can mutate slots[idx] later.
	slots = (p_data.get("slots", [
		{ "building": "barracks", "level": 1 },
		{ "building": "farm",     "level": 1 },
		{ "building": "",         "level": 0 },
		{ "building": "",         "level": 0 },
	]) as Array).duplicate(true)
	slot_offsets = (p_data.get("slot_offsets", DEFAULT_SLOT_OFFSETS) as Array).duplicate()
	_build_visuals()


func _build_visuals() -> void:
	# Clear existing children if rebuilding
	for c in get_children():
		c.queue_free()
	_slot_nodes.clear()

	# 1. Base ground plot under main building
	_base_plot = Sprite2D.new()
	_base_plot.texture = load(GROUND_PLOT_PATH)
	_base_plot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_base_plot.scale = Vector2(MAIN_PLOT_SCALE, MAIN_PLOT_SCALE)
	_base_plot.position = Vector2(0, 40)
	add_child(_base_plot)

	# 2. Main building sprite
	_main_sprite = Sprite2D.new()
	_main_sprite.texture = _get_main_sprite_texture()
	_main_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_main_sprite.scale = Vector2(MAIN_BUILDING_SCALE, MAIN_BUILDING_SCALE)
	_main_sprite.position = Vector2(0, 0)
	add_child(_main_sprite)

	# 3. Main clickable area
	_main_area = Area2D.new()
	_main_area.input_pickable = true
	var main_shape := CollisionShape2D.new()
	var main_rect := RectangleShape2D.new()
	main_rect.size = Vector2(220, 220) * MAIN_BUILDING_SCALE / 1.8
	main_shape.shape = main_rect
	_main_area.add_child(main_shape)
	_main_area.input_event.connect(_on_main_area_input)
	add_child(_main_area)

	# 4. Satellite slots — only on player-owned settlements
	const PillScript := preload("res://src/kingdom/pill_node.gd")
	if faction == "player":
		_spawn_slot_nodes(PillScript)

	# 5. Settlement-level pills
	_create_settlement_pills(PillScript)


func _spawn_slot_nodes(PillScript) -> void:
	for i in range(slot_offsets.size()):
		var offset: Vector2 = slot_offsets[i]
		var slot_node := Node2D.new()
		slot_node.position = offset
		add_child(slot_node)

		# Slot's small ground plot
		var slot_plot := Sprite2D.new()
		slot_plot.texture = load(GROUND_PLOT_PATH)
		slot_plot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot_plot.scale = Vector2(SLOT_PLOT_SCALE, SLOT_PLOT_SCALE)
		slot_node.add_child(slot_plot)

		# Slot's building sprite (hidden if empty)
		var slot_building := Sprite2D.new()
		slot_building.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot_building.scale = Vector2(SLOT_BUILDING_SCALE, SLOT_BUILDING_SCALE)
		slot_building.position = Vector2(0, -20)
		slot_node.add_child(slot_building)

		# Click area for the slot
		var slot_area := Area2D.new()
		slot_area.input_pickable = true
		var slot_shape := CollisionShape2D.new()
		var slot_rect := RectangleShape2D.new()
		slot_rect.size = Vector2(160, 160)
		slot_shape.shape = slot_rect
		slot_area.add_child(slot_shape)
		var idx := i  # capture
		slot_area.input_event.connect(func(_v, ev, _s): _on_slot_area_input(ev, idx))
		slot_node.add_child(slot_area)

		# Per-slot pills (level + build timer). Styled by UIDesigner via apply_pill_style.
		var slot_level_pill: Node2D = PillScript.new()
		slot_level_pill.name = "Pill_slot_level"
		slot_node.add_child(slot_level_pill)

		var slot_build_timer: Node2D = PillScript.new()
		slot_build_timer.name = "Pill_slot_timer"
		slot_node.add_child(slot_build_timer)

		_slot_nodes.append({
			"node": slot_node,
			"plot": slot_plot,
			"building": slot_building,
			"area": slot_area,
			"index": i,
			"level_pill": slot_level_pill,
			"build_timer": slot_build_timer,
		})

		_refresh_slot(i)


func _create_settlement_pills(PillScript) -> void:
	# Enemy settlements: only the name banner is shown. No level, no build timer, no troops pill.
	_pills.clear()
	var pill_names: Array = ["name_banner"]
	if faction == "player":
		pill_names.append_array(["level_pill", "build_timer", "troops_pill"])

	for pname in pill_names:
		var pill: Node2D = PillScript.new()
		pill.name = "Pill_" + pname
		add_child(pill)
		_pills[pname] = pill

	_pills["name_banner"].set_pill_text(settlement_name.to_upper())
	if _pills.has("level_pill"):
		_pills["level_pill"].set_pill_text("Lv. %d" % settlement_level)
	# Build timer is hidden until something is actually queued (build/train/move).
	if _pills.has("build_timer"):
		_pills["build_timer"].set_pill_text("")
		_pills["build_timer"].visible = false
	# Troops pill shows current stationed count; hidden when zero.
	if _pills.has("troops_pill"):
		update_troops_pill()


func _get_main_sprite_texture() -> Texture2D:
	# Main building paths:
	#   capital_l1.png / capital_l2.png / capital_l3.png — for player capitals
	#   enemy_tent_1.png / enemy_tent_2.png / enemy_cave_1.png / enemy_cave_2.png — for enemy
	var path: String
	if faction == "enemy":
		# Enemy settlements use the main_building_id directly (e.g., "enemy_tent_1")
		path = SPRITE_DIR + main_building_id + ".png"
	else:
		# Player settlements use capital_lN.png based on level
		var lvl := clampi(settlement_level, 1, 3)
		path = SPRITE_DIR + "capital_l%d.png" % lvl
	return load(path)


func _refresh_slot(idx: int) -> void:
	if idx >= _slot_nodes.size() or idx >= slots.size():
		return
	var slot_data: Dictionary = slots[idx]
	var slot_node: Sprite2D = _slot_nodes[idx]["building"]
	var building_id: String = slot_data.get("building", "")
	var lvl: int = slot_data.get("level", 0)
	var slot_level_pill = _slot_nodes[idx].get("level_pill")
	var slot_build_timer = _slot_nodes[idx].get("build_timer")

	if building_id == "" or lvl == 0:
		slot_node.texture = null
		slot_node.visible = false
		# Visual hint: dim the plot so it reads as buildable
		_slot_nodes[idx]["plot"].modulate = Color(1, 1, 1, 0.85)
		# Hide slot pills on empty slots
		if slot_level_pill: slot_level_pill.visible = false
		if slot_build_timer: slot_build_timer.visible = false
	else:
		var path := SPRITE_DIR + "%s_l%d.png" % [building_id, lvl]
		if ResourceLoader.exists(path):
			slot_node.texture = load(path)
			slot_node.visible = true
		else:
			slot_node.texture = null
			slot_node.visible = false
		_slot_nodes[idx]["plot"].modulate = Color(1, 1, 1, 0.0)  # hide plot behind building
		# Show + update slot pills
		if slot_level_pill:
			slot_level_pill.set_pill_text("Lv. %d" % lvl)
			slot_level_pill.visible = true
		if slot_build_timer:
			# Placeholder text until build queue system is wired in
			slot_build_timer.set_pill_text("3 t")
			slot_build_timer.visible = true


func refresh_visuals() -> void:
	# Re-apply main sprite (in case level/faction changed)
	if _main_sprite:
		_main_sprite.texture = _get_main_sprite_texture()
	if _pills.has("level_pill"):
		_pills["level_pill"].set_pill_text("Lv. %d" % settlement_level)
	if _pills.has("name_banner"):
		_pills["name_banner"].set_pill_text(settlement_name.to_upper())
	for i in range(_slot_nodes.size()):
		_refresh_slot(i)


func show_build_timer(on: bool) -> void:
	if _pills.has("build_timer"):
		_pills["build_timer"].visible = on


# Recomputes the troops pill from the units stationed at this settlement in GameState.
func update_troops_pill() -> void:
	if not _pills.has("troops_pill"):
		return
	var total := 0
	if Engine.has_singleton("GameState") or true:
		var s: Dictionary = GameState.get_settlement(settlement_id)
		for u in s.get("units", []):
			total += int(u.get("count", 0))
	var pill = _pills["troops_pill"]
	if total > 0:
		pill.set_pill_text("⚔ %d" % total)
		pill.visible = true
	else:
		pill.set_pill_text("")
		pill.visible = false


func apply_pill_style(pill_name: String, style: Dictionary) -> void:
	# Called by UIDesigner to live-update styling.
	# Settlement-level pills:
	if _pills.has(pill_name):
		_pills[pill_name].apply_style(style)
		return
	# Slot-level pills — applied to every slot.
	if pill_name == "slot_level_pill" or pill_name == "slot_build_timer":
		var key := "level_pill" if pill_name == "slot_level_pill" else "build_timer"
		for i in range(_slot_nodes.size()):
			var s: Dictionary = _slot_nodes[i]
			if not s.has(key):
				continue
			s[key].apply_style(style)
			# Force-hide pill on empty slots regardless of style.visible
			if i < slots.size():
				var b: String = slots[i].get("building", "")
				var lvl: int = slots[i].get("level", 0)
				if b == "" or lvl == 0:
					s[key].visible = false


func set_pill_text(pill_name: String, text: String) -> void:
	if _pills.has(pill_name):
		_pills[pill_name].set_pill_text(text)


func update_slot_offset(idx: int, new_offset: Vector2) -> void:
	# Live-update a slot's position without rebuilding (used by LayoutDesigner)
	if idx < 0 or idx >= _slot_nodes.size():
		return
	slot_offsets[idx] = new_offset
	_slot_nodes[idx]["node"].position = new_offset


func set_slot(idx: int, building_id: String, lvl: int) -> void:
	if idx < 0 or idx >= slots.size():
		return
	slots[idx] = { "building": building_id, "level": lvl }
	_refresh_slot(idx)


func get_state() -> Dictionary:
	return {
		"name": settlement_name,
		"level": settlement_level,
		"type": settlement_type,
		"faction": faction,
		"main_building": main_building_id,
		"max_slots": max_slots,
		"slots": slots.duplicate(true),
		"position": position,
	}


# ─── Input ────────────────────────────────────────────────────────────────────

func _on_main_area_input(_viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		main_clicked.emit(settlement_id)
		get_viewport().set_input_as_handled()


func _on_slot_area_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		slot_clicked.emit(settlement_id, idx)
		get_viewport().set_input_as_handled()
