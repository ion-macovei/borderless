## LayoutDesigner — Drag-and-drop tool to pinpoint settlement + slot positions on the map.
## Press F1 to toggle. Drag markers with left-mouse. Press F2 to print layout to console.
## Once positions are right, paste the printout into world_map.gd's INITIAL_SETTLEMENTS.
extends Node2D

const MARKER_RADIUS_SETTLEMENT := 36.0
const MARKER_RADIUS_SLOT       := 22.0

# Default starting layout — Ion will drag these to desired spots
var layout: Dictionary = {
	"segetuza": {
		"label": "Segetuza (Capital)",
		"color": Color(0.20, 0.60, 1.00),  # blue
		"position": Vector2(900, 950),
		"slot_positions": [
			Vector2(-220,  60),
			Vector2( 220,  60),
			Vector2(-180, 200),
			Vector2( 180, 200),
		],
	},
	"raider_outpost": {
		"label": "Raider Camp",
		"color": Color(0.85, 0.20, 0.20),  # red
		"position": Vector2(1750, 700),
		"slot_positions": [
			Vector2(-220,  60),
			Vector2( 220,  60),
			Vector2(-180, 200),
			Vector2( 180, 200),
		],
	},
	"wolfwood_cave": {
		"label": "Wolfwood Cave",
		"color": Color(0.85, 0.20, 0.20),
		"position": Vector2(2200, 1100),
		"slot_positions": [
			Vector2(-220,  60),
			Vector2( 220,  60),
			Vector2(-180, 200),
			Vector2( 180, 200),
		],
	},
	"north_outpost": {
		"label": "North Outpost",
		"color": Color(0.85, 0.20, 0.20),
		"position": Vector2(1400, 350),
		"slot_positions": [
			Vector2(-220,  60),
			Vector2( 220,  60),
			Vector2(-180, 200),
			Vector2( 180, 200),
		],
	},
}

var _active := false
var _dragging_settlement: String = ""        # if not empty, dragging this settlement's main marker
var _dragging_slot: Vector2i = Vector2i(-1, -1)  # x = settlement_index, y = slot_index (-1 = none)
var _settlement_id_list: Array[String] = []
var _drag_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	_settlement_id_list = []
	for id in layout:
		_settlement_id_list.append(id)
	# Auto-load saved layout if it exists
	_load_layout_if_exists()
	z_index = 100  # draw on top of everything
	visible = false
	set_process_input(true)


func _load_layout_if_exists() -> void:
	var path := "user://layout.json"
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		f.close()
		return
	var data: Dictionary = json.data
	f.close()
	for id in data:
		if not layout.has(id):
			continue
		var entry: Dictionary = data[id]
		var pos_dict: Dictionary = entry.get("position", {})
		if pos_dict.has("x") and pos_dict.has("y"):
			layout[id]["position"] = Vector2(int(pos_dict["x"]), int(pos_dict["y"]))
		var slot_offsets: Array = entry.get("slot_offsets", [])
		var new_slots: Array = []
		for off in slot_offsets:
			new_slots.append(Vector2(int(off.get("x", 0)), int(off.get("y", 0))))
		if not new_slots.is_empty():
			layout[id]["slot_positions"] = new_slots
	print("LayoutDesigner: loaded saved layout from user://layout.json")


func toggle() -> void:
	_active = not _active
	visible = _active
	if _active:
		print("=== LAYOUT DESIGNER ACTIVE ===")
		print("Drag markers to position them. Press F1 to hide. Press F2 to print layout.")
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F1:
			toggle()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F2 and _active:
			_print_layout()
			get_viewport().set_input_as_handled()
			return

	if not _active:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_try_start_drag(get_local_mouse_position())
			else:
				_dragging_settlement = ""
				_dragging_slot = Vector2i(-1, -1)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if _dragging_settlement != "" or _dragging_slot.x >= 0:
			_apply_drag(get_local_mouse_position())
			queue_redraw()


func _try_start_drag(mouse_world: Vector2) -> void:
	# Check slot markers first (smaller, on top of settlement)
	for i in range(_settlement_id_list.size()):
		var sid := _settlement_id_list[i]
		var sdata: Dictionary = layout[sid]
		var spos: Vector2 = sdata["position"]
		for j in range(sdata["slot_positions"].size()):
			var slot_world: Vector2 = spos + sdata["slot_positions"][j]
			if mouse_world.distance_to(slot_world) <= MARKER_RADIUS_SLOT:
				_dragging_slot = Vector2i(i, j)
				_drag_offset = slot_world - mouse_world
				return
	# Then settlement main markers
	for i in range(_settlement_id_list.size()):
		var sid := _settlement_id_list[i]
		var spos: Vector2 = layout[sid]["position"]
		if mouse_world.distance_to(spos) <= MARKER_RADIUS_SETTLEMENT:
			_dragging_settlement = sid
			_drag_offset = spos - mouse_world
			return


func _apply_drag(mouse_world: Vector2) -> void:
	var territories := _get_territories_layer()
	if _dragging_settlement != "":
		var new_pos := mouse_world + _drag_offset
		layout[_dragging_settlement]["position"] = new_pos
		# Live-update the real Settlement sprite
		if territories and territories.has_node(_dragging_settlement):
			territories.get_node(_dragging_settlement).position = new_pos
	elif _dragging_slot.x >= 0:
		var sid: String = _settlement_id_list[_dragging_slot.x]
		var spos: Vector2 = layout[sid]["position"]
		var new_slot_world: Vector2 = mouse_world + _drag_offset
		var new_offset: Vector2 = new_slot_world - spos
		layout[sid]["slot_positions"][_dragging_slot.y] = new_offset
		# Live-update the real Settlement's slot node
		if territories and territories.has_node(sid):
			var settlement = territories.get_node(sid)
			if settlement.has_method("update_slot_offset"):
				settlement.update_slot_offset(_dragging_slot.y, new_offset)


func _get_territories_layer() -> Node2D:
	var parent := get_parent()
	if parent and parent.has_node("Territories"):
		return parent.get_node("Territories")
	return null


func _draw() -> void:
	if not _active:
		return
	var font := ThemeDB.fallback_font
	var fs := 26
	for id in layout:
		var sdata: Dictionary = layout[id]
		var spos: Vector2 = sdata["position"]
		var col: Color = sdata["color"]

		# Settlement marker (large circle)
		draw_circle(spos, MARKER_RADIUS_SETTLEMENT, Color(col.r, col.g, col.b, 0.5))
		draw_arc(spos, MARKER_RADIUS_SETTLEMENT, 0, TAU, 32, Color(col.r, col.g, col.b, 1.0), 4.0, true)

		# Settlement label + coords
		var label_text := "%s\n(%d, %d)" % [sdata["label"], int(spos.x), int(spos.y)]
		draw_string(font, spos + Vector2(45, -10), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)

		# Slot markers
		for j in range(sdata["slot_positions"].size()):
			var slot_world: Vector2 = spos + sdata["slot_positions"][j]
			draw_circle(slot_world, MARKER_RADIUS_SLOT, Color(1.0, 0.9, 0.3, 0.5))
			draw_arc(slot_world, MARKER_RADIUS_SLOT, 0, TAU, 24, Color(1.0, 0.9, 0.3, 1.0), 3.0, true)
			var slot_label := "%d (%d,%d)" % [j, int(slot_world.x), int(slot_world.y)]
			draw_string(font, slot_world + Vector2(28, 8), slot_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 0.8))


func _print_layout() -> void:
	print("\n========================================================")
	print("=== SETTLEMENT LAYOUT — paste into world_map.gd ===")
	print("========================================================\n")
	print("const INITIAL_SETTLEMENTS := {")
	for id in layout:
		var d: Dictionary = layout[id]
		var spos: Vector2 = d["position"]
		print("\t\"%s\": {" % id)
		print("\t\t\"name\": \"%s\"," % d["label"])
		print("\t\t\"position\": Vector2(%d, %d)," % [int(spos.x), int(spos.y)])
		print("\t\t\"slot_offsets\": [")
		for off in d["slot_positions"]:
			print("\t\t\tVector2(%d, %d)," % [int(off.x), int(off.y)])
		print("\t\t],")
		print("\t},")
	print("}\n")
	print("=== END LAYOUT ===\n")

	# Also save to disk
	var json_data: Dictionary = {}
	for id in layout:
		var d: Dictionary = layout[id]
		var slots_arr: Array = []
		for off in d["slot_positions"]:
			slots_arr.append({ "x": int(off.x), "y": int(off.y) })
		json_data[id] = {
			"label": d["label"],
			"position": { "x": int(d["position"].x), "y": int(d["position"].y) },
			"slot_offsets": slots_arr,
		}
	var f := FileAccess.open("user://layout.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(json_data, "\t"))
		f.close()
		print("Saved to user://layout.json")
