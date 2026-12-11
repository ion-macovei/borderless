## PillNode — Single styleable pill that renders either:
##   - "sprite" mode: a Sprite2D texture (used for name banner, level pill)
##   - "programmatic" mode: a colored rounded rect with border (used for build timer, troop count)
## Style is applied via apply_style() and can be hot-reloaded by UIDesigner.
class_name PillNode
extends Node2D

const DEFAULTS := {
	"mode": "sprite",
	"sprite_path": "",
	"scale": 1.0,
	"offset": Vector2.ZERO,
	"size": Vector2(80, 24),
	"font_size": 14,
	"text_color": Color(0.18, 0.10, 0.04, 1.0),
	"bg_color": Color(0.92, 0.85, 0.70, 1.0),
	"border_color": Color(0.40, 0.25, 0.10, 1.0),
	"border_width": 2.0,
	"corner_radius": 6.0,
	"visible": true,
}

var style: Dictionary = DEFAULTS.duplicate(true)
var pill_text: String = ""

var _sprite: Sprite2D
var _label: Label


func _init() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = true
	add_child(_sprite)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.clip_text = true
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)


func set_pill_text(t: String) -> void:
	pill_text = t
	if _label:
		_label.text = t
		queue_redraw()


func apply_style(s: Dictionary) -> void:
	for k in s:
		style[k] = s[k]
	_refresh()


func _refresh() -> void:
	if _label == null or _sprite == null:
		return
	position = style.get("offset", Vector2.ZERO)
	visible = bool(style.get("visible", true))

	var mode: String = str(style.get("mode", "sprite"))
	var box_size: Vector2 = style.get("size", Vector2(80, 24))

	if mode == "sprite":
		var p: String = str(style.get("sprite_path", ""))
		if p != "" and ResourceLoader.exists(p):
			_sprite.texture = load(p)
		_sprite.visible = true
		var sc: float = float(style.get("scale", 1.0))
		_sprite.scale = Vector2(sc, sc)
		if _sprite.texture:
			box_size = _sprite.texture.get_size() * sc
	else:
		_sprite.visible = false

	_label.size = box_size
	_label.position = -box_size * 0.5
	_label.text = pill_text
	_label.add_theme_color_override("font_color", style.get("text_color", Color.BLACK))
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	_label.add_theme_constant_override("shadow_offset_x", 1)
	_label.add_theme_constant_override("shadow_offset_y", 1)
	_label.add_theme_font_size_override("font_size", int(style.get("font_size", 14)))
	queue_redraw()


func _draw() -> void:
	if str(style.get("mode", "sprite")) != "programmatic":
		return
	var sz: Vector2 = style.get("size", Vector2(80, 24))
	var rect := Rect2(-sz * 0.5, sz)
	var bg: Color = style.get("bg_color", Color.WHITE)
	var border: Color = style.get("border_color", Color.BLACK)
	var bw: float = float(style.get("border_width", 2.0))
	draw_rect(rect, bg, true)
	if bw > 0.0:
		draw_rect(rect, border, false, bw)
