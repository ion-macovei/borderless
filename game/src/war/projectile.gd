## Projectile — A homing arrow/stone fired by ranged units on a parabolic arc.
## Tracks the target's current position (re-aims each frame), rises and falls in an
## arc, deals damage on impact, and fizzles if the target dies mid-flight.
extends Node2D

var target = null              # BattleUnit
var damage: float = 6.0
var kind: String = "arrow"     # "arrow" | "stone"

var _start: Vector2 = Vector2.ZERO
var _elapsed: float = 0.0
var _flight_time: float = 0.5
var _arc_peak: float = 70.0
var _prev_pos: Vector2 = Vector2.ZERO
const AIM_HEIGHT := 46.0       # aim at the target's torso, not feet
const SPEED := 640.0


func setup(p_target, p_damage: float, p_kind: String, p_start: Vector2) -> void:
	target = p_target
	damage = p_damage
	kind = p_kind
	_start = p_start
	global_position = p_start
	_prev_pos = p_start
	if target != null and is_instance_valid(target):
		var dist: float = _start.distance_to(target.global_position)
		_flight_time = clampf(dist / SPEED, 0.28, 1.1)
		_arc_peak = clampf(dist * 0.22, 36.0, 120.0)


func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target) or not target.is_alive():
		queue_free()
		return

	_elapsed += delta
	var t: float = clampf(_elapsed / _flight_time, 0.0, 1.0)
	var aim: Vector2 = target.global_position + Vector2(0, -AIM_HEIGHT)
	var base: Vector2 = _start.lerp(aim, t)
	var arc: float = _arc_peak * sin(PI * t)
	var new_pos: Vector2 = base - Vector2(0, arc)

	rotation = (new_pos - _prev_pos).angle()
	_prev_pos = new_pos
	global_position = new_pos
	queue_redraw()

	if t >= 1.0:
		if target and is_instance_valid(target) and target.is_alive():
			target.take_damage(damage)
		queue_free()


func _draw() -> void:
	if kind == "stone":
		draw_circle(Vector2.ZERO, 5.0, Color(0.62, 0.58, 0.52))
		draw_circle(Vector2.ZERO, 5.0, Color(0.34, 0.31, 0.27))
		draw_circle(Vector2(-1, -1), 2.0, Color(0.75, 0.72, 0.66))
	else:
		# Arrow drawn along local +X; rotation aims it along the arc tangent.
		draw_line(Vector2(-18, 0), Vector2(10, 0), Color(0.42, 0.28, 0.14), 3.0)
		var head := PackedVector2Array([Vector2(10, 0), Vector2(2, -5), Vector2(2, 5)])
		draw_colored_polygon(head, Color(0.88, 0.88, 0.92))
		draw_line(Vector2(-18, 0), Vector2(-22, -4), Color(0.85, 0.85, 0.85), 2.0)
		draw_line(Vector2(-18, 0), Vector2(-22, 4), Color(0.85, 0.85, 0.85), 2.0)
