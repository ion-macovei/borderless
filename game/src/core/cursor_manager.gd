## CursorManager — Replaces the system cursor with the game's custom pixel-art cursor.
## Swaps to a "click" variant while LMB is held.
extends Node

const CURSOR_NORMAL_PATH := "res://assets/sprites/ui-elements/custom-cursor.png"
const CURSOR_CLICK_PATH := "res://assets/sprites/ui-elements/custom-cursor-click.png"

# Hotspot — where the click actually registers within the cursor image (roughly the fingertip).
const HOTSPOT := Vector2(8, 4)

const CLICK_SFX_PATH := "res://assets/audio/click.wav"

var _normal: Texture2D
var _click: Texture2D
var _click_sfx: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # cursor must work in menus & paused game
	if ResourceLoader.exists(CURSOR_NORMAL_PATH):
		_normal = load(CURSOR_NORMAL_PATH)
	if ResourceLoader.exists(CURSOR_CLICK_PATH):
		_click = load(CURSOR_CLICK_PATH)
	_apply(_normal)

	# Global UI click sound.
	if ResourceLoader.exists(CLICK_SFX_PATH):
		_click_sfx = AudioStreamPlayer.new()
		_click_sfx.stream = load(CLICK_SFX_PATH)
		_click_sfx.volume_db = -12.0
		add_child(_click_sfx)


func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		_apply(_click)
		if _click_sfx:
			_click_sfx.play()
	else:
		_apply(_normal)


func _apply(tex: Texture2D) -> void:
	if tex == null:
		return
	# Apply to the shapes the engine actually uses in this game so the OS cursor never
	# slips through (e.g. when hovering buttons Godot auto-asks for CURSOR_POINTING_HAND).
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_ARROW, HOTSPOT)
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_POINTING_HAND, HOTSPOT)
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_IBEAM, HOTSPOT)
