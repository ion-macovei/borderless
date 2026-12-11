## BattleUnit — A single animated fighter on the battlefield.
## Loads idle/walk/attack/death frames, runs a small state machine, draws its HP bar.
## Players face east (right); enemies face west (left) — frames already exist per direction.
extends Node2D

enum State { IDLE, WALK, ATTACK, DEAD }

const CHAR_DIR := "res://assets/sprites/characters/"
const SPRITE_SCALE := 1.05
const ANIM_FPS := 12.0
# Fraction of frame height that is empty padding below the feet (PixelLab frames
# center the character with some ground padding). Used to seat feet on the line.
const FEET_PAD := 0.10

signal died(unit)
signal ranged_fired(shooter, target_unit, damage)   # ranged units emit instead of instant hit

# Identity / stats
var unit_id: String = ""
var sprite_dir: String = ""
var direction: String = "east"     # "east" players, "west" enemies
var is_enemy: bool = false
var role: String = "melee"         # melee | ranged | hero

var max_hp: float = 80.0
var hp: float = 80.0
var attack_power: float = 8.0
var attack_interval: float = 1.0   # seconds between hits
var move_speed: float = 90.0       # px/sec
var attack_range: float = 70.0

# Runtime
var state: int = State.IDLE
var target = null                  # BattleUnit
var _can_fight := false            # gated until intro finishes

# Animation
var _frames: Dictionary = {}       # state -> Array[Texture2D]
var _frame_idx := 0
var _frame_timer := 0.0
var _attack_timer := 0.0
var _death_done := false

var _sprite: Sprite2D


func _ensure_sprite() -> void:
	if _sprite != null:
		return
	_sprite = Sprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	add_child(_sprite)


func configure(p_unit_id: String, p_sprite_dir: String, p_is_enemy: bool, p_role: String,
		p_hp: float, p_attack: float, p_interval: float, p_speed: float) -> void:
	unit_id = p_unit_id
	sprite_dir = p_sprite_dir
	is_enemy = p_is_enemy
	role = p_role
	direction = "west" if p_is_enemy else "east"
	max_hp = p_hp
	hp = p_hp
	attack_power = p_attack
	attack_interval = p_interval
	move_speed = p_speed
	attack_range = 600.0 if role == "ranged" else 72.0
	# Now that direction/sprite_dir are known, build the animation sets.
	_ensure_sprite()
	_load_all_frames()
	_set_state(State.IDLE)
	queue_redraw()


func _load_all_frames() -> void:
	for anim in ["idle", "walk", "attack", "death"]:
		_frames[anim] = _load_frames(anim)


func _load_frames(anim: String) -> Array:
	var arr: Array = []
	var i := 0
	while true:
		var path := CHAR_DIR + "%s/animations/%s/%s/frame_%03d.png" % [sprite_dir, anim, direction, i]
		if not ResourceLoader.exists(path):
			break
		arr.append(load(path))
		i += 1
	return arr


func begin_fighting() -> void:
	_can_fight = true


func is_alive() -> bool:
	return state != State.DEAD


func take_damage(amount: float) -> void:
	if state == State.DEAD:
		return
	hp -= amount
	queue_redraw()
	if hp <= 0.0:
		hp = 0.0
		_set_state(State.DEAD)
		died.emit(self)


func _set_state(new_state: int) -> void:
	if state == new_state and new_state != State.DEAD:
		return
	state = new_state
	_frame_idx = 0
	_frame_timer = 0.0


func _anim_name() -> String:
	match state:
		State.WALK:   return "walk"
		State.ATTACK: return "attack"
		State.DEAD:   return "death"
	return "idle"


func _process(delta: float) -> void:
	_advance_animation(delta)
	if state == State.DEAD:
		return
	if not _can_fight:
		_set_state(State.IDLE)
		return
	_update_combat(delta)


func _advance_animation(delta: float) -> void:
	var frames: Array = _frames.get(_anim_name(), [])
	if frames.is_empty():
		return
	_frame_timer += delta
	if _frame_timer >= 1.0 / ANIM_FPS:
		_frame_timer = 0.0
		if state == State.DEAD:
			# Play once then hold last frame.
			if _frame_idx < frames.size() - 1:
				_frame_idx += 1
			else:
				_death_done = true
		else:
			_frame_idx = (_frame_idx + 1) % frames.size()
	var tex: Texture2D = frames[min(_frame_idx, frames.size() - 1)]
	_sprite.texture = tex
	# Anchor by the feet: shift the sprite up so the character's feet (which sit a
	# little above the frame's bottom edge) land on the node origin / ground line.
	if tex:
		var h: float = tex.get_height()
		_sprite.offset = Vector2(0, -h * (0.5 - FEET_PAD))


func _update_combat(delta: float) -> void:
	if target == null or not target.is_alive():
		return  # battle controller assigns a new target
	var dist: float = global_position.distance_to(target.global_position)
	if dist > attack_range:
		# March toward target (melee). Ranged basically always in range.
		_set_state(State.WALK)
		var dir: Vector2 = (target.global_position - global_position).normalized()
		global_position += dir * move_speed * delta
		_attack_timer = 0.0
	else:
		_set_state(State.ATTACK)
		_attack_timer += delta
		if _attack_timer >= attack_interval:
			_attack_timer = 0.0
			if target and target.is_alive():
				if role == "ranged":
					# Ranged units don't hit instantly — they launch a tracking projectile.
					ranged_fired.emit(self, target, attack_power)
				else:
					target.take_damage(attack_power)


func _draw() -> void:
	# HP bar above the sprite head.
	if state == State.DEAD:
		return
	var bar_w := 34.0
	var bar_h := 4.0
	# Place bar just above the sprite's head (sprite grows upward from the feet origin).
	var sprite_h := 90.0
	if _sprite and _sprite.texture:
		sprite_h = _sprite.texture.get_height() * SPRITE_SCALE * (1.0 - FEET_PAD)
	var y := -sprite_h - 6.0
	var bg := Rect2(-bar_w * 0.5, y, bar_w, bar_h)
	draw_rect(bg, Color(0, 0, 0, 0.6), true)
	var frac: float = clampf(hp / max_hp, 0.0, 1.0)
	var fill_col := Color(0.82, 0.22, 0.20) if is_enemy else Color(0.32, 0.78, 0.34)
	draw_rect(Rect2(-bar_w * 0.5, y, bar_w * frac, bar_h), fill_col, true)
	draw_rect(bg, Color(0.08, 0.06, 0.04), false, 1.0)
