class_name EffectTimerRing
extends Control

var progress: float = 1.0:
	set(v):
		progress = clamp(v, 0.0, 1.0)
		queue_redraw()

@export var ring_bg_color: Color = Color(0, 0, 0, 0.4)
@export var ring_width: float = 1.0

func _ready() -> void:
	set_custom_minimum_size(Vector2(16,16))
	
func _get_gradient_color(t: float) -> Color:
	if t > 0.5:
		var f = (t - 0.5) * 2.0
		return Color(1.0 - f, 1.0, 0.0, 0.9)
	else:
		var f = t * 2.0
		return Color(1.0, f, 0.0, 0.9)
		
func _draw() -> void:
	var center = size / 2.0
	var radius = min(size.x, size.y) / 2.0 - ring_width
	draw_arc(center, radius, 0, TAU, 64, ring_bg_color, ring_width, true)
	if progress > 0.001:
		var end_angle = -PI / 2.0 + TAU * progress
		var ring_color = _get_gradient_color(progress)
		draw_arc(center, radius, -PI / 2.0, end_angle, 64, ring_color, ring_width, true)
