## UIDesigner — Live editor for settlement pill UI (banner, level, build timer, troops).
## Toggle with F3. Press F4 to print all current styles + save to user://pill_styles.json.
## All changes apply in real time to every settlement on the map.
extends CanvasLayer

const SPRITE_DIR := "res://assets/sprites/settlements/"
const SAVE_PATH := "user://pill_styles.json"

const PILL_ORDER := ["name_banner", "level_pill", "build_timer", "troops_pill", "slot_level_pill", "slot_build_timer"]

# Default styles — also the fallback if the saved JSON is missing.
# Values reflect the user-tuned positions from the last F4 print.
var pill_styles: Dictionary = {
	"name_banner": {
		"mode": "sprite",
		"sprite_path": SPRITE_DIR + "pill_banner.png",
		"scale": 1.4,
		"offset": Vector2(6, -110),
		"font_size": 12,
		"text_color": Color(0.18, 0.10, 0.04, 1.0),
		"visible": true,
	},
	"level_pill": {
		"mode": "sprite",
		"sprite_path": SPRITE_DIR + "level_pill.png",
		"scale": 0.5,
		"offset": Vector2(0, 100),
		"font_size": 12,
		"text_color": Color(0.18, 0.10, 0.04, 1.0),
		"visible": true,
	},
	"build_timer": {
		"mode": "programmatic",
		"size": Vector2(80, 26),
		"offset": Vector2(0, -68),
		"font_size": 12,
		"text_color": Color(0.95, 0.85, 0.55, 1.0),
		"bg_color": Color(0.18, 0.11, 0.05, 0.92),
		"border_color": Color(0.65, 0.45, 0.15, 1.0),
		"border_width": 2.0,
		"visible": true,
	},
	"troops_pill": {
		"mode": "programmatic",
		"size": Vector2(70, 26),
		"offset": Vector2(0, 46),
		"font_size": 12,
		"text_color": Color(0.85, 0.95, 0.65, 1.0),
		"bg_color": Color(0.18, 0.11, 0.05, 0.92),
		"border_color": Color(0.40, 0.65, 0.30, 1.0),
		"border_width": 2.0,
		"visible": true,
	},
	# Per-slot pills (one of each per filled slot). Same style family, smaller.
	"slot_level_pill": {
		"mode": "sprite",
		"sprite_path": SPRITE_DIR + "level_pill.png",
		"scale": 0.30,
		"offset": Vector2(0, 50),
		"font_size": 9,
		"text_color": Color(0.18, 0.10, 0.04, 1.0),
		"visible": true,
	},
	"slot_build_timer": {
		"mode": "programmatic",
		"size": Vector2(54, 18),
		"offset": Vector2(0, -45),
		"font_size": 10,
		"text_color": Color(0.95, 0.85, 0.55, 1.0),
		"bg_color": Color(0.18, 0.11, 0.05, 0.92),
		"border_color": Color(0.65, 0.45, 0.15, 1.0),
		"border_width": 2.0,
		"visible": true,
	},
}

var _active := false
var _root: Control
var _controls: Dictionary = {}  # "pill:key" -> Control


func _ready() -> void:
	layer = 100
	visible = false
	_build_ui()
	_load_styles_if_exists()
	set_process_input(true)
	# Wait one frame so settlements are spawned by world_map before we broadcast
	call_deferred("broadcast_all")


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed:
		return
	if event.keycode == KEY_F3:
		_toggle()
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_F4 and _active:
		_print_and_save()
		get_viewport().set_input_as_handled()


func _toggle() -> void:
	_active = not _active
	visible = _active
	if _active:
		print("=== UI DESIGNER ACTIVE — drag sliders, F4 to print, F3 to hide ===")


# ─── UI construction ─────────────────────────────────────────────────────────

func _build_ui() -> void:
	_root = Control.new()
	_root.anchor_left = 1.0
	_root.anchor_top = 0.0
	_root.anchor_right = 1.0
	_root.anchor_bottom = 1.0
	_root.offset_left = -400
	_root.offset_right = -10
	_root.offset_top = 60
	_root.offset_bottom = -10
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var bg := PanelContainer.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.04, 0.03, 0.94)
	sb.set_border_width_all(2)
	sb.border_color = Color(0.55, 0.38, 0.15)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	bg.add_theme_stylebox_override("panel", sb)
	_root.add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bg.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	scroll.add_child(vb)

	var title := Label.new()
	title.text = "UI PILL DESIGNER"
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	title.add_theme_font_size_override("font_size", 18)
	vb.add_child(title)

	var hint := Label.new()
	hint.text = "F3 toggle  ·  F4 print + save"
	hint.add_theme_color_override("font_color", Color(0.70, 0.65, 0.55))
	hint.add_theme_font_size_override("font_size", 11)
	vb.add_child(hint)

	for pname in PILL_ORDER:
		_build_section(vb, pname)

	var print_btn := Button.new()
	print_btn.text = "Print + Save (F4)"
	print_btn.pressed.connect(_print_and_save)
	vb.add_child(print_btn)


func _build_section(parent: VBoxContainer, pill_name: String) -> void:
	var sep := HSeparator.new()
	parent.add_child(sep)

	var header := Label.new()
	header.text = pill_name.to_upper().replace("_", " ")
	header.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
	header.add_theme_font_size_override("font_size", 15)
	parent.add_child(header)

	var st: Dictionary = pill_styles[pill_name]

	_add_checkbox(parent, pill_name, "visible")
	_add_spinbox(parent, pill_name, "offset.x", -500.0, 500.0, 1.0)
	_add_spinbox(parent, pill_name, "offset.y", -500.0, 500.0, 1.0)
	if str(st.get("mode", "")) == "sprite":
		_add_spinbox(parent, pill_name, "scale", 0.05, 3.0, 0.01)
	else:
		_add_spinbox(parent, pill_name, "size.x", 10.0, 400.0, 1.0)
		_add_spinbox(parent, pill_name, "size.y", 8.0, 100.0, 1.0)
	_add_spinbox(parent, pill_name, "font_size", 6.0, 40.0, 1.0)
	_add_color(parent, pill_name, "text_color")
	if str(st.get("mode", "")) == "programmatic":
		_add_color(parent, pill_name, "bg_color")
		_add_color(parent, pill_name, "border_color")
		_add_spinbox(parent, pill_name, "border_width", 0.0, 8.0, 0.5)


func _row(parent: VBoxContainer, label_text: String) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lab := Label.new()
	lab.text = label_text
	lab.custom_minimum_size.x = 100
	lab.add_theme_color_override("font_color", Color(0.80, 0.74, 0.62))
	lab.add_theme_font_size_override("font_size", 12)
	hb.add_child(lab)
	parent.add_child(hb)
	return hb


func _add_spinbox(parent: VBoxContainer, pill: String, key: String, mn: float, mx: float, step: float) -> void:
	var hb := _row(parent, key)
	var sb := SpinBox.new()
	sb.min_value = mn
	sb.max_value = mx
	sb.step = step
	sb.allow_greater = false
	sb.allow_lesser = false
	sb.value = float(_get_val(pill, key))
	sb.custom_minimum_size.x = 120
	sb.value_changed.connect(func(v: float) -> void: _set_val(pill, key, v))
	hb.add_child(sb)
	_controls[pill + ":" + key] = sb


func _add_color(parent: VBoxContainer, pill: String, key: String) -> void:
	var hb := _row(parent, key)
	var cb := ColorPickerButton.new()
	cb.color = pill_styles[pill].get(key, Color.WHITE)
	cb.custom_minimum_size = Vector2(120, 26)
	cb.color_changed.connect(func(c: Color) -> void: _set_val(pill, key, c))
	hb.add_child(cb)
	_controls[pill + ":" + key] = cb


func _add_checkbox(parent: VBoxContainer, pill: String, key: String) -> void:
	var hb := _row(parent, key)
	var cb := CheckBox.new()
	cb.button_pressed = bool(pill_styles[pill].get(key, true))
	cb.toggled.connect(func(p: bool) -> void: _set_val(pill, key, p))
	hb.add_child(cb)
	_controls[pill + ":" + key] = cb


# ─── Style read / write ──────────────────────────────────────────────────────

func _get_val(pill: String, key: String) -> float:
	var st: Dictionary = pill_styles.get(pill, {})
	if key == "offset.x":
		return float(st.get("offset", Vector2.ZERO).x)
	if key == "offset.y":
		return float(st.get("offset", Vector2.ZERO).y)
	if key == "size.x":
		return float(st.get("size", Vector2(80, 24)).x)
	if key == "size.y":
		return float(st.get("size", Vector2(80, 24)).y)
	var v = st.get(key, 0)
	if v is float or v is int:
		return float(v)
	return 0.0


func _set_val(pill: String, key: String, value) -> void:
	if not pill_styles.has(pill):
		return
	var st: Dictionary = pill_styles[pill]
	if key == "offset.x":
		var o: Vector2 = st.get("offset", Vector2.ZERO)
		st["offset"] = Vector2(float(value), o.y)
	elif key == "offset.y":
		var o2: Vector2 = st.get("offset", Vector2.ZERO)
		st["offset"] = Vector2(o2.x, float(value))
	elif key == "size.x":
		var s: Vector2 = st.get("size", Vector2(80, 24))
		st["size"] = Vector2(float(value), s.y)
	elif key == "size.y":
		var s2: Vector2 = st.get("size", Vector2(80, 24))
		st["size"] = Vector2(s2.x, float(value))
	else:
		st[key] = value
	pill_styles[pill] = st
	_broadcast_pill(pill)


# ─── Broadcast to settlements ────────────────────────────────────────────────

func broadcast_all() -> void:
	for p in PILL_ORDER:
		_broadcast_pill(p)


func _broadcast_pill(pill: String) -> void:
	var terr := _get_territories()
	if terr == null:
		return
	var st: Dictionary = pill_styles.get(pill, {})
	for child in terr.get_children():
		if child.has_method("apply_pill_style"):
			child.apply_pill_style(pill, st)


func _get_territories() -> Node:
	var parent := get_parent()
	if parent == null:
		return null
	if parent.has_node("Territories"):
		return parent.get_node("Territories")
	return null


# ─── Print + save ────────────────────────────────────────────────────────────

func _print_and_save() -> void:
	print("\n============================================================")
	print("=== PILL STYLES — paste into ui_designer.gd default block ===")
	print("============================================================\n")
	print("var pill_styles: Dictionary = {")
	for p in PILL_ORDER:
		var st: Dictionary = pill_styles[p]
		print("\t\"%s\": {" % p)
		for k in st:
			var v = st[k]
			var rendered := ""
			if v is Vector2:
				rendered = "Vector2(%s, %s)" % [_fmt(v.x), _fmt(v.y)]
			elif v is Color:
				rendered = "Color(%s, %s, %s, %s)" % [_fmt(v.r), _fmt(v.g), _fmt(v.b), _fmt(v.a)]
			elif v is String:
				rendered = "\"%s\"" % v
			elif v is bool:
				rendered = "true" if v else "false"
			else:
				rendered = _fmt(v)
			print("\t\t\"%s\": %s," % [k, rendered])
		print("\t},")
	print("}\n")

	# Save JSON
	var data := {}
	for p in PILL_ORDER:
		data[p] = _to_json_safe(pill_styles[p])
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()
		print("Saved to %s" % SAVE_PATH)


func _fmt(v) -> String:
	if v is float:
		return "%.3f" % v
	return str(v)


func _to_json_safe(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		var v = d[k]
		if v is Vector2:
			out[k] = { "_t": "Vector2", "x": v.x, "y": v.y }
		elif v is Color:
			out[k] = { "_t": "Color", "r": v.r, "g": v.g, "b": v.b, "a": v.a }
		else:
			out[k] = v
	return out


func _load_styles_if_exists() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		f.close()
		return
	var data: Dictionary = json.data
	f.close()
	for p in data:
		if not pill_styles.has(p):
			continue
		var loaded: Dictionary = data[p]
		var merged: Dictionary = pill_styles[p]
		for k in loaded:
			var v = loaded[k]
			if v is Dictionary and v.has("_t"):
				if v["_t"] == "Vector2":
					merged[k] = Vector2(float(v.get("x", 0)), float(v.get("y", 0)))
				elif v["_t"] == "Color":
					merged[k] = Color(float(v.get("r", 1)), float(v.get("g", 1)), float(v.get("b", 1)), float(v.get("a", 1)))
			else:
				merged[k] = v
		pill_styles[p] = merged
	# Refresh UI control values to match loaded data
	for key in _controls:
		var key_str: String = str(key)
		var parts: PackedStringArray = key_str.split(":")
		if parts.size() < 2:
			continue
		var p: String = parts[0]
		var k: String = parts[1]
		var ctrl = _controls[key]
		if ctrl is SpinBox:
			ctrl.value = _get_val(p, k)
		elif ctrl is ColorPickerButton:
			ctrl.color = pill_styles[p].get(k, Color.WHITE)
		elif ctrl is CheckBox:
			ctrl.button_pressed = bool(pill_styles[p].get(k, true))
	print("UIDesigner: loaded saved pill styles from %s" % SAVE_PATH)
