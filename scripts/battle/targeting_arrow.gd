class_name TargetingArrow
extends Control

# Curved targeting arrow inspired by db0/godot-card-game-framework & Slay the Spire.

var active: bool = false
var start_pos: Vector2 = Vector2.ZERO
var end_pos: Vector2 = Vector2.ZERO
var locked_on: bool = false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100


func show_arrow(from_global: Vector2, to_global: Vector2, is_locked: bool) -> void:
	active = true
	start_pos = from_global - global_position
	end_pos = to_global - global_position
	locked_on = is_locked
	queue_redraw()


func hide_arrow() -> void:
	if active:
		active = false
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var col := Color(1.0, 0.25, 0.22, 0.96) if locked_on else Color(0.95, 0.80, 0.32, 0.90)
	var mid := (start_pos + end_pos) * 0.5
	var ctrl := Vector2(mid.x, minf(start_pos.y, end_pos.y) - 110.0)

	var steps := 18
	var prev := start_pos
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		var p := _quad_bezier(start_pos, ctrl, end_pos, t)
		if i < steps:
			var radius := lerpf(5.0, 8.5, t)
			draw_circle(p, radius, col)
			draw_line(prev, p, col, 3.0, true)
		prev = p

	# Draw arrowhead at end_pos
	var prev_pt := _quad_bezier(start_pos, ctrl, end_pos, 0.92)
	var dir := (end_pos - prev_pt).normalized()
	if dir.length() < 0.01:
		dir = Vector2.UP
	var perp := Vector2(-dir.y, dir.x)
	var tip := end_pos + dir * 10.0
	var left := end_pos - dir * 18.0 + perp * 14.0
	var right := end_pos - dir * 18.0 - perp * 14.0
	draw_colored_polygon(PackedVector2Array([tip, left, right]), col)
	if locked_on:
		draw_arc(end_pos, 26.0, 0.0, TAU, 24, Color(1.0, 0.3, 0.25, 0.85), 3.0, true)


func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return u * u * p0 + 2.0 * u * t * p1 + t * t * p2
