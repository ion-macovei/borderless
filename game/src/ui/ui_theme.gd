## UITheme — Centralized style constants and StyleBox factory helpers.
## Used as a named class (class_name) so any script can access UITheme.X without autoload.
class_name UITheme
extends RefCounted

# ─── Palette ─────────────────────────────────────────────────────────────────
const BG_COLOR      := Color(0.12, 0.10, 0.08, 0.96)
const PANEL_COLOR   := Color(0.18, 0.15, 0.11, 1.0)
const BORDER_COLOR  := Color(0.55, 0.42, 0.18, 1.0)
const TEXT_COLOR    := Color(0.95, 0.90, 0.75, 1.0)
const ACCENT_COLOR  := Color(0.82, 0.67, 0.20, 1.0)
const BTN_COLOR     := Color(0.28, 0.22, 0.14, 1.0)
const BTN_HOVER     := Color(0.38, 0.30, 0.18, 1.0)
const BTN_DISABLED  := Color(0.20, 0.18, 0.14, 0.5)
const RED_BTN       := Color(0.55, 0.12, 0.12, 1.0)
const EMPTY_SLOT    := Color(0.22, 0.20, 0.16, 1.0)
const LOCKED_SLOT   := Color(0.15, 0.13, 0.10, 0.6)
const WARN_COLOR    := Color(0.85, 0.25, 0.15, 1.0)

# ─── StyleBox factories ───────────────────────────────────────────────────────

static func make_panel_style(bg: Color = PANEL_COLOR, border: Color = BORDER_COLOR,
		border_width: int = 2, corner: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(corner)
	return s


static func make_button_style(bg: Color = BTN_COLOR, border: Color = BORDER_COLOR,
		corner: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(corner)
	return s


static func make_slot_style(bg: Color = EMPTY_SLOT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = BORDER_COLOR
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	return s


static func make_separator_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = BORDER_COLOR
	return s


static func apply_label_style(label: Label, size: int = 13, color: Color = TEXT_COLOR,
		bold: bool = false) -> void:
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	if bold:
		label.add_theme_color_override("font_color", ACCENT_COLOR)


static func apply_button_normal(btn: Button, bg: Color = BTN_COLOR) -> void:
	btn.add_theme_stylebox_override("normal",    make_button_style(bg))
	btn.add_theme_stylebox_override("hover",     make_button_style(BTN_HOVER))
	btn.add_theme_stylebox_override("pressed",   make_button_style(bg.darkened(0.2)))
	btn.add_theme_stylebox_override("disabled",  make_button_style(BTN_DISABLED))
	btn.add_theme_color_override("font_color",          TEXT_COLOR)
	btn.add_theme_color_override("font_disabled_color", Color(TEXT_COLOR, 0.4))
	btn.add_theme_font_size_override("font_size", 13)


static func make_hsep() -> HSeparator:
	var sep := HSeparator.new()
	sep.add_theme_stylebox_override("separator", make_separator_style())
	sep.add_theme_constant_override("separation", 2)
	return sep
